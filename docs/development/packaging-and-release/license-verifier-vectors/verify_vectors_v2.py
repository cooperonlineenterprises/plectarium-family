#!/usr/bin/env python3
"""Verify the v2 (ML-DSA-87 / NIST FIPS 204) offline license conformance vectors.

Uses stdlib Python plus OpenSSL >= 3.5 (with FIPS 204 ML-DSA-87 support) for
primitive signature verification. Performs no signing, package installation,
wall-clock reads, or network calls.
"""
from __future__ import annotations

import base64
import binascii
import calendar
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

SCHEMA_V2 = "plectarium.offline-license.v2"
VECTORS_SCHEMA_V2 = "plectarium.offline-license-vectors.v2"
ALGORITHM = "ML-DSA-87"
CONTEXT = "plectarium.offline-license.v2"
MAX_ENVELOPE_BYTES = 16_384
PUBKEY_LEN = 2592
SIG_LEN = 4627
SPKI_PREFIX = bytes.fromhex("30820a32300b060960864801650304031303820a2100")

EXPECTED_VECTOR_COUNT = 86
EXPECTED_SIG_CHECK_COUNT = 23

ID_RE = re.compile(r"^[a-z0-9][a-z0-9._-]{0,63}\Z")
UTC_RE = re.compile(r"^([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})Z\Z")
B64U_RE = re.compile(r"^[A-Za-z0-9_-]+\Z")

ENVELOPE_KEYS = frozenset({"schema_version", "algorithm", "payload", "signature"})
PAYLOAD_KEYS = frozenset({
    "schema_version", "algorithm", "license_id", "issuer_id", "key_id", "subject",
    "product", "entitlements", "issued_at", "not_before", "expires_at", "offline_validity",
})
VECTOR_KEYS = frozenset({"id", "expected", "token", "request", "raw_envelope_json", "raw_envelope_hex", "pin_override", "signature_checks"})


class Rejected(Exception):
    def __init__(self, code: str) -> None:
        super().__init__(code)
        self.code = code


def strict_json_loads(raw_text: str, *, allow_zero_only: bool = False):
    def no_dupes(pairs):
        obj = {}
        for k, v in pairs:
            if k in obj:
                raise ValueError(f"duplicate key: {k}")
            obj[k] = v
        return obj

    def bad_const(token):
        raise ValueError(f"disallowed constant: {token}")

    def parse_float(token):
        raise ValueError(f"disallowed float: {token}")

    def parse_int(token):
        if allow_zero_only:
            if token != "0":
                raise ValueError(f"only literal 0 permitted, got {token!r}")
            return 0
        return int(token)

    dec = json.JSONDecoder(
        object_pairs_hook=no_dupes,
        parse_constant=bad_const,
        parse_float=parse_float,
        parse_int=parse_int,
    )
    value, end = dec.raw_decode(raw_text.lstrip(" \t\r\n"))
    if raw_text.lstrip(" \t\r\n")[end:].strip(" \t\r\n"):
        raise ValueError("trailing JSON data")
    return value


def b64u_decode_strict(encoded: str) -> bytes:
    if not isinstance(encoded, str) or not encoded or not B64U_RE.match(encoded):
        raise ValueError("invalid base64url characters")
    if len(encoded) % 4 == 1:
        raise ValueError("invalid base64url length")
    padded = encoded + ("=" * ((4 - len(encoded) % 4) % 4))
    raw = base64.urlsafe_b64decode(padded)
    reencoded = base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")
    if reencoded != encoded:
        raise ValueError("noncanonical base64url encoding")
    return raw


def canonical_json_bytes(obj) -> bytes:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def parse_utc(text: str) -> int:
    if not isinstance(text, str):
        raise Rejected("ERR_INVALID_VALIDITY_WINDOW")
    m = UTC_RE.match(text)
    if not m:
        raise Rejected("ERR_INVALID_VALIDITY_WINDOW")
    year, month, day, hour, minute, second = (int(g) for g in m.groups())
    if year < 1 or not (1 <= month <= 12) or not (0 <= hour <= 23) or not (0 <= minute <= 59) or not (0 <= second <= 59):
        raise Rejected("ERR_INVALID_VALIDITY_WINDOW")
    max_day = calendar.monthrange(year, month)[1]
    if not (1 <= day <= max_day):
        raise Rejected("ERR_INVALID_VALIDITY_WINDOW")
    return int(calendar.timegm((year, month, day, hour, minute, second, 0, 0, 0)))


def check_id(val) -> bool:
    return type(val) is str and bool(ID_RE.match(val))


def check_product_shape(prod) -> bool:
    if type(prod) is not dict or len(prod) != 2:
        return False
    keys = set(prod)
    if keys not in ({"family_id", "capability_id"}, {"ecosystem", "capability_id"}):
        return False
    return all(check_id(v) for v in prod.values())


def openssl_mldsa87_verify(raw_key: bytes, message: bytes, signature: bytes, context: str = CONTEXT) -> bool:
    if len(raw_key) != PUBKEY_LEN or len(signature) != SIG_LEN:
        return False
    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        pub_path = td_path / "pub.der"
        msg_path = td_path / "msg.bin"
        sig_path = td_path / "sig.bin"
        pub_path.write_bytes(SPKI_PREFIX + raw_key)
        msg_path.write_bytes(message)
        sig_path.write_bytes(signature)
        cmd = [
            "openssl", "pkeyutl", "-verify", "-rawin", "-pubin", "-keyform", "DER",
            "-inkey", str(pub_path), "-in", str(msg_path), "-sigfile", str(sig_path),
        ]
        if context:
            cmd.extend(["-pkeyopt", f"context-string:{context}"])
        proc = subprocess.run(cmd, capture_output=True)
        if proc.returncode == 0:
            return True
        stderr = proc.stderr.decode("utf-8", errors="replace")
        stdout = proc.stdout.decode("utf-8", errors="replace")
        if "Signature Verification Failure" in stdout or "Signature Verification Failure" in stderr or proc.returncode == 1:
            return False
        raise RuntimeError(f"OpenSSL ML-DSA-87 error (rc={proc.returncode}): {stderr or stdout}")


def verify_license_v2(wire: bytes, pins: dict[tuple[str, str], tuple[str, bytes]], req: dict) -> tuple[bool, str | None]:
    try:
        # Step 1: size bound, UTF-8 without BOM, outer object shape
        if len(wire) > MAX_ENVELOPE_BYTES or wire.startswith(b"\xef\xbb\xbf"):
            raise Rejected("ERR_MALFORMED_ENVELOPE")
        try:
            text = wire.decode("utf-8", errors="strict")
            outer = strict_json_loads(text)
        except (UnicodeDecodeError, ValueError):
            raise Rejected("ERR_MALFORMED_ENVELOPE") from None
        if type(outer) is not dict or set(outer) != ENVELOPE_KEYS or not all(type(outer[k]) is str for k in ENVELOPE_KEYS):
            raise Rejected("ERR_MALFORMED_ENVELOPE")

        # Step 2: outer schema
        if outer["schema_version"] != SCHEMA_V2:
            raise Rejected("ERR_UNSUPPORTED_SCHEMA")

        # Step 3: outer algorithm
        if outer["algorithm"] != ALGORITHM:
            raise Rejected("ERR_UNSUPPORTED_ALGORITHM")

        # Step 4: decode payload, strict parse, structure checks
        try:
            payload_bytes = b64u_decode_strict(outer["payload"])
            payload_text = payload_bytes.decode("utf-8", errors="strict")
            claims = strict_json_loads(payload_text, allow_zero_only=True)
        except (UnicodeDecodeError, ValueError, binascii.Error):
            raise Rejected("ERR_MALFORMED_ENVELOPE") from None
        if type(claims) is not dict or set(claims) != PAYLOAD_KEYS:
            raise Rejected("ERR_MALFORMED_ENVELOPE")
        if not all(type(claims[k]) is str for k in ("schema_version", "algorithm", "issued_at", "not_before", "expires_at")):
            raise Rejected("ERR_MALFORMED_ENVELOPE")
        if not all(check_id(claims[k]) for k in ("license_id", "issuer_id", "key_id", "subject")):
            raise Rejected("ERR_MALFORMED_ENVELOPE")
        if not check_product_shape(claims["product"]):
            raise Rejected("ERR_MALFORMED_ENVELOPE")
        ents = claims["entitlements"]
        if (type(ents) is not list or not (1 <= len(ents) <= 32)
                or not all(check_id(e) for e in ents)
                or any(ents[i] >= ents[i + 1] for i in range(len(ents) - 1))):
            raise Rejected("ERR_MALFORMED_ENVELOPE")
        ov = claims["offline_validity"]
        if type(ov) is not dict or set(ov) != {"max_clock_skew_seconds"} or type(ov["max_clock_skew_seconds"]) is not int or ov["max_clock_skew_seconds"] != 0:
            raise Rejected("ERR_MALFORMED_ENVELOPE")

        # Step 5: inner schema
        if claims["schema_version"] != SCHEMA_V2:
            raise Rejected("ERR_UNSUPPORTED_SCHEMA")

        # Step 6: inner algorithm
        if claims["algorithm"] != ALGORITHM:
            raise Rejected("ERR_UNSUPPORTED_ALGORITHM")

        # Step 7: canonical payload check
        if canonical_json_bytes(claims) != payload_bytes:
            raise Rejected("ERR_ALTERED_OR_NONCANONICAL_PAYLOAD")

        # Step 8: independent pin lookup
        pair = (claims["issuer_id"], claims["key_id"])
        if pair not in pins:
            raise Rejected("ERR_UNKNOWN_ISSUER_OR_KEY")
        pin_alg, pin_key = pins[pair]

        # Step 9: signature decode, pin check, ML-DSA-87 verification
        try:
            sig_bytes = b64u_decode_strict(outer["signature"])
        except (ValueError, binascii.Error):
            raise Rejected("ERR_INVALID_SIGNATURE") from None
        if pin_alg != ALGORITHM or len(pin_key) != PUBKEY_LEN or len(sig_bytes) != SIG_LEN:
            raise Rejected("ERR_INVALID_SIGNATURE")
        if not openssl_mldsa87_verify(pin_key, payload_bytes, sig_bytes, CONTEXT):
            raise Rejected("ERR_INVALID_SIGNATURE")

        # Step 10: product scope
        if claims["product"] != req["product"]:
            raise Rejected("ERR_WRONG_PRODUCT")

        # Step 11: entitlement membership
        if req["entitlement"] not in claims["entitlements"]:
            raise Rejected("ERR_MISSING_ENTITLEMENT")

        # Step 12: strict UTC timestamps & window validity
        issued = parse_utc(claims["issued_at"])
        start = parse_utc(claims["not_before"])
        end = parse_utc(claims["expires_at"])
        now = parse_utc(req["now_utc"])
        if start > end or issued > end:
            raise Rejected("ERR_INVALID_VALIDITY_WINDOW")

        # Step 13 & 14: activation & expiry
        if now < start:
            raise Rejected("ERR_NOT_YET_VALID")
        if now > end:
            raise Rejected("ERR_EXPIRED")

        return True, None
    except Rejected as exc:
        return False, exc.code


def build_wire(default_token: dict, vec: dict) -> bytes:
    if "raw_envelope_hex" in vec:
        return bytes.fromhex(vec["raw_envelope_hex"])
    if "raw_envelope_json" in vec:
        return vec["raw_envelope_json"].encode("utf-8")
    tok = dict(default_token)
    tok.update(vec.get("token", {}))
    env = {
        "schema_version": tok["schema_version"],
        "algorithm": tok["algorithm"],
        "payload": base64.urlsafe_b64encode(tok["raw_payload_json"].encode("utf-8")).decode("ascii").rstrip("="),
        "signature": tok["signature"],
    }
    return json.dumps(env, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def main() -> int:
    # Verify OpenSSL ML-DSA-87 availability up front
    probe = subprocess.run(["openssl", "list", "-signature-algorithms"], capture_output=True, text=True)
    if probe.returncode != 0 or "ML-DSA-87" not in probe.stdout:
        print("ERROR: OpenSSL with FIPS 204 ML-DSA-87 support (>= 3.5) is required on PATH.", file=sys.stderr)
        return 2

    vectors_path = Path(__file__).resolve().parent / "vectors.v2.json"
    doc = strict_json_loads(vectors_path.read_text(encoding="utf-8"))
    if doc.get("schema_version") != VECTORS_SCHEMA_V2 or doc.get("algorithm") != ALGORITHM or doc.get("fixture_only") is not True:
        print("ERROR: Invalid vectors.v2.json header.", file=sys.stderr)
        return 2

    pub_keys = {k: bytes.fromhex(v) for k, v in doc["public_keys"].items()}
    base_pins: dict[tuple[str, str], tuple[str, bytes]] = {}
    for row in doc["trusted_pins"]:
        pair = (row["issuer_id"], row["key_id"])
        if pair in base_pins:
            print(f"ERROR: Duplicate pin {pair}", file=sys.stderr)
            return 2
        base_pins[pair] = (row["algorithm"], pub_keys[row["fixture_key"]])

    vectors = doc["vectors"]
    if len(vectors) != EXPECTED_VECTOR_COUNT:
        print(f"ERROR: Expected {EXPECTED_VECTOR_COUNT} vectors, found {len(vectors)}", file=sys.stderr)
        return 2

    failures = []
    seen_ids = set()
    sig_checks_run = 0
    for vec in vectors:
        unknown = set(vec) - VECTOR_KEYS
        if unknown:
            failures.append(f"{vec.get('id')}: unknown keys {sorted(unknown)}")
            continue
        vid = vec["id"]
        if vid in seen_ids:
            failures.append(f"duplicate vector id {vid}")
            continue
        seen_ids.add(vid)

        wire = build_wire(doc["default_token"], vec)
        pins = dict(base_pins)
        if "pin_override" in vec:
            ov = vec["pin_override"]
            pins[(ov["issuer_id"], ov["key_id"])] = (ov["algorithm"], pub_keys[ov["fixture_key"]])
        req = dict(doc["default_request"])
        req.update(vec.get("request", {}))

        got_valid, got_code = verify_license_v2(wire, pins, req)
        exp = vec["expected"]
        if (got_valid, got_code) != (exp["valid"], exp["error_code"]):
            failures.append(f"{vid}: expected ({exp['valid']}, {exp['error_code']}), got ({got_valid}, {got_code})")

        for chk in vec.get("signature_checks", []):
            sig_checks_run += 1
            outer = strict_json_loads(wire.decode("utf-8"))
            payload_bytes = b64u_decode_strict(outer["payload"])
            sig_bytes = b64u_decode_strict(outer["signature"])
            ctx = chk.get("context", CONTEXT)
            actual = openssl_mldsa87_verify(pub_keys[chk["fixture_key"]], payload_bytes, sig_bytes, ctx)
            if actual is not chk["valid"]:
                failures.append(f"{vid} sig_check({chk['fixture_key']}, ctx={ctx!r}): expected {chk['valid']}, got {actual}")

    if sig_checks_run != EXPECTED_SIG_CHECK_COUNT:
        failures.append(f"expected {EXPECTED_SIG_CHECK_COUNT} explicit signature checks, ran {sig_checks_run}")

    if failures:
        for f in failures:
            print("FAIL:", f, file=sys.stderr)
        return 1

    print(f"{len(vectors)}/{EXPECTED_VECTOR_COUNT} v2 ML-DSA-87 license vectors passed; {sig_checks_run}/{EXPECTED_SIG_CHECK_COUNT} raw ML-DSA-87 signature checks passed (OpenSSL FIPS 204).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
