#!/usr/bin/env python3
"""Offline conformance runner. The variable-time group arithmetic is fixture code."""
import argparse
import base64
import hashlib
import json
import re
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path
from unittest.mock import patch

SCHEMA = "plectarium.offline-license.v1"
DOMAIN = (SCHEMA + "\n").encode("ascii")
WARNING = "PUBLIC TEST FIXTURE KEYS ONLY - NEVER USE FOR PRODUCTION SIGNING"
MALFORMED = "ERR_MALFORMED_ENVELOPE"
BAD_SIGNATURE = "ERR_INVALID_SIGNATURE"
BAD_WINDOW = "ERR_INVALID_VALIDITY_WINDOW"
MAX_ENVELOPE = 16384
EXPECTED_TOTALS = (100, 88, 14)  # license vectors, raw signature checks, point checks
ID = re.compile(r"[a-z0-9][a-z0-9._-]{0,63}")
UTC = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z")
TIMES = ("issued_at", "not_before", "expires_at")
IDS = ("license_id", "issuer_id", "key_id", "subject")
FIELDS = {"schema_version", "product", "entitlements", "offline_validity", *IDS, *TIMES}


def unique_object(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("duplicate JSON member")
    return result


def reject_number(value):
    raise ValueError(f"unsupported JSON number: {value}")


def parse_json(data):
    value = json.loads(data.decode("utf-8"), object_pairs_hook=unique_object,
                       parse_int=lambda s: 0 if s == "0" else reject_number(s),
                       parse_constant=reject_number, parse_float=reject_number)
    # A JSON escape can introduce an unpaired surrogate even in valid UTF-8 input.
    json.dumps(value, ensure_ascii=False).encode("utf-8")
    return value


def canonical(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False,
                      separators=(",", ":")).encode("utf-8")


class Rejected(Exception):
    """A deterministic v1 token rejection."""


def require(condition, code=MALFORMED):
    if not condition:
        raise Rejected(code)


def read_object(raw):
    try:
        value = parse_json(raw)
    except (ValueError, RecursionError):
        raise Rejected(MALFORMED) from None
    require(isinstance(value, dict))
    return value


def b64(raw):
    return base64.urlsafe_b64encode(raw).rstrip(b"=").decode("ascii")


def decode_b64(value, code):
    require(re.fullmatch(r"[A-Za-z0-9_-]*", value) is not None, code)
    try:
        raw = base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))
    except ValueError:
        raise Rejected(code) from None
    require(b64(raw) == value, code)
    return raw


# Extended Edwards coordinates (X,Y,Z,T), with x=X/Z, y=Y/Z and XY=ZT.
P = 2**255 - 19
L = 2**252 + 27742317777372353535851937790883648493
D = -121665 * pow(121666, -1, P) % P
SQRT_MINUS_ONE = pow(2, (P - 1) // 4, P)
IDENTITY = (0, 1, 1, 0)


def point_from_bytes(raw):
    if len(raw) != 32:
        return None
    encoded = int.from_bytes(raw, "little")
    sign, y = divmod(encoded, 2**255)
    if y >= P:
        return None
    yy = y * y % P
    denominator = (D * yy + 1) % P
    if not denominator:
        return None
    xx = (yy - 1) * pow(denominator, -1, P) % P
    x = pow(xx, (P + 3) // 8, P)
    if x * x % P != xx:
        x = x * SQRT_MINUS_ONE % P
    if x * x % P != xx or (x == 0 and sign):
        return None
    if (x & 1) != sign:
        x = P - x
    return x, y, 1, x * y % P


def add_points(p, q):
    x, y, z, t = p
    u, v, w, s = q
    a = (y - x) * (v - u) % P
    b = (y + x) * (v + u) % P
    c = 2 * D * t * s % P
    d = 2 * z * w % P
    e, f, g, h = b - a, d - c, d + c, b + a
    return e * f % P, g * h % P, f * g % P, e * h % P


def scalar_mult(scalar, point):
    result = IDENTITY
    while scalar:
        if scalar & 1:
            result = add_points(result, point)
        point = add_points(point, point)
        scalar >>= 1
    return result


def same_point(p, q):
    return ((p[0] * q[2] - q[0] * p[2]) % P == 0
            and (p[1] * q[2] - q[1] * p[2]) % P == 0)


def strict_point(raw):
    point = point_from_bytes(raw)
    if point is None or same_point(point, IDENTITY):
        return None
    return point if same_point(scalar_mult(L, point), IDENTITY) else None


BASE = point_from_bytes(bytes.fromhex("58" + "66" * 31))


def verify_ed25519(key, message, signature):
    if len(signature) != 64:
        return False
    r_bytes = signature[:32]
    s = int.from_bytes(signature[32:], "little")
    if s >= L:
        return False
    a, r = strict_point(key), strict_point(r_bytes)
    if a is None or r is None:
        return False
    digest = hashlib.sha512(r_bytes + key + message).digest()
    k = int.from_bytes(digest, "little") % L
    return same_point(scalar_mult(s, BASE), add_points(r, scalar_mult(k, a)))


def valid_id(value):
    return isinstance(value, str) and ID.fullmatch(value) is not None


def read_payload(raw):
    p = read_object(raw)
    require(p.keys() == FIELDS)
    product, offline, grants = p["product"], p["offline_validity"], p["entitlements"]
    require(isinstance(product, dict) and product.keys() in (
        {"family_id", "capability_id"}, {"ecosystem", "capability_id"}))
    require(isinstance(offline, dict) and offline.keys() == {"max_clock_skew_seconds"})
    require(type(offline["max_clock_skew_seconds"]) is int and offline["max_clock_skew_seconds"] == 0)
    require(all(valid_id(p[k]) for k in IDS) and all(map(valid_id, product.values())))
    require(isinstance(grants, list) and 1 <= len(grants) <= 32 and all(map(valid_id, grants)))
    require(grants == sorted(set(grants)))
    require(all(isinstance(p[k], str) for k in (*TIMES, "schema_version")))
    require(p["schema_version"] == SCHEMA, "ERR_UNSUPPORTED_SCHEMA")
    require(raw == canonical(p), "ERR_ALTERED_OR_NONCANONICAL_PAYLOAD")
    return p


def timestamp(value):
    require(isinstance(value, str) and UTC.fullmatch(value), BAD_WINDOW)
    try:
        return datetime.strptime(value, "%Y-%m-%dT%H:%M:%SZ")
    except ValueError:
        raise Rejected(BAD_WINDOW) from None


def verify_token(wire, pins, request):
    require(len(wire) <= MAX_ENVELOPE)
    outer = read_object(wire)
    require(outer.keys() == {"schema_version", "payload", "signature"})
    require(all(isinstance(v, str) for v in outer.values()))
    require(outer["schema_version"] == SCHEMA, "ERR_UNSUPPORTED_SCHEMA")
    raw = decode_b64(outer["payload"], MALFORMED)
    p = read_payload(raw)
    key = pins.get((p["issuer_id"], p["key_id"]))
    require(key is not None, "ERR_UNKNOWN_ISSUER_OR_KEY")
    signature = decode_b64(outer["signature"], BAD_SIGNATURE)
    require(verify_ed25519(key, DOMAIN + raw, signature), BAD_SIGNATURE)
    require(p["product"] == request["product"], "ERR_WRONG_PRODUCT")
    require(request["entitlement"] in p["entitlements"], "ERR_MISSING_ENTITLEMENT")
    issued, start, end = (timestamp(p[k]) for k in TIMES)
    now = timestamp(request["now_utc"])
    require(start <= end and issued <= end, BAD_WINDOW)
    require(start <= now, "ERR_NOT_YET_VALID")
    require(now <= end, "ERR_EXPIRED")


def openssl_verify(key, message, signature):
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        # RFC 8410 SubjectPublicKeyInfo for id-Ed25519, absent parameters.
        (folder / "key.der").write_bytes(bytes.fromhex("302a300506032b6570032100") + key)
        (folder / "message").write_bytes(message)
        (folder / "signature").write_bytes(signature)
        check = subprocess.run(
            ["openssl", "pkeyutl", "-verify", "-rawin", "-pubin", "-keyform", "DER",
             "-inkey", "key.der", "-in", "message", "-sigfile", "signature"],
            cwd=folder, capture_output=True, timeout=10)
        if check.returncode == 0:
            return True
        if check.returncode == 1 and b"Signature Verification Failure" in check.stdout + check.stderr:
            return False
        raise RuntimeError(f"OpenSSL could not check signature: {check.stderr.decode(errors='replace')}")


def token_bytes(case, defaults):
    if "raw_envelope_hex" in case:
        return bytes.fromhex(case["raw_envelope_hex"])
    if "raw_envelope_json" in case:
        return case["raw_envelope_json"].encode("utf-8")
    token = defaults | case.get("token", {})
    return canonical({"schema_version": token["schema_version"],
                      "payload": b64(token["raw_payload_json"].encode("utf-8")),
                      "signature": token["signature"]})


def check_keys(label, obj, required, optional=frozenset()):
    if not isinstance(obj, dict):
        raise ValueError(f"{label} must be an object")
    missing = required - obj.keys()
    extra = obj.keys() - (required | optional)
    if missing or extra:
        raise ValueError(f"{label}: missing keys {sorted(missing)}, unexpected keys {sorted(extra)}")


def validate_fixture(suite):
    check_keys("suite", suite, {"schema_version", "fixture_only", "warning", "public_keys",
                                "trusted_pins", "default_token", "default_request", "point_checks", "vectors"})
    pin_keys = {"issuer_id", "key_id", "fixture_key"}
    token_keys = {"schema_version", "raw_payload_json", "signature"}
    request_keys = {"product", "entitlement", "now_utc"}
    check_keys("default_token", suite["default_token"], token_keys)
    check_keys("default_request", suite["default_request"], request_keys)
    for field in ("trusted_pins", "point_checks", "vectors"):
        if not isinstance(suite[field], list):
            raise ValueError(f"{field} must be an array")
    for pin in suite["trusted_pins"]:
        check_keys("trusted pin", pin, pin_keys)
    for point in suite["point_checks"]:
        check_keys("point check", point, {"id", "point_hex", "admissible"})
        if type(point["admissible"]) is not bool:
            raise ValueError(f"{point['id']}: admissible must be boolean")

    signature_count = 0
    for case in suite["vectors"]:
        check_keys("vector", case, {"id", "expected"},
                   {"token", "raw_envelope_hex", "raw_envelope_json", "request", "pin_override", "signature_checks"})
        label = case["id"]
        if len(case.keys() & {"token", "raw_envelope_hex", "raw_envelope_json"}) > 1:
            raise ValueError(f"{label}: conflicting token representations")
        if "token" in case:
            check_keys(f"{label}.token", case["token"], set(), token_keys)
        if "request" in case:
            check_keys(f"{label}.request", case["request"], set(), request_keys)
        if "pin_override" in case:
            check_keys(f"{label}.pin_override", case["pin_override"], pin_keys)
        expected = case["expected"]
        check_keys(f"{label}.expected", expected, {"valid", "error_code"})
        if type(expected["valid"]) is not bool or expected["valid"] != (expected["error_code"] is None):
            raise ValueError(f"{label}: inconsistent expected result")
        if not expected["valid"] and not isinstance(expected["error_code"], str):
            raise ValueError(f"{label}: expected a string error code")
        checks = case.get("signature_checks", [])
        if not isinstance(checks, list):
            raise ValueError(f"{label}.signature_checks must be an array")
        for check in checks:
            check_keys(f"{label}.signature_checks", check, {"fixture_key", "valid"}, {"prefix", "openssl_valid"})
            if type(check["valid"]) is not bool or type(check.get("openssl_valid", check["valid"])) is not bool:
                raise ValueError(f"{label}: raw signature expectations must be boolean")
        signature_count += len(checks)

    totals = (len(suite["vectors"]), signature_count, len(suite["point_checks"]))
    if totals != EXPECTED_TOTALS:
        raise ValueError(f"license, raw signature and point totals: expected {EXPECTED_TOTALS}, found {totals}")
    for field in ("vectors", "point_checks"):
        if len({row["id"] for row in suite[field]}) != len(suite[field]):
            raise ValueError(f"duplicate id in {field}")


def check_points(suite, primary_key):
    token = suite["default_token"]
    message = DOMAIN + token["raw_payload_json"].encode("utf-8")
    signature = decode_b64(token["signature"], BAD_SIGNATURE)
    failures = 0
    for check in suite["point_checks"]:
        raw = bytes.fromhex(check["point_hex"])
        admissible = strict_point(raw) is not None
        if admissible is not check["admissible"]:
            print(f"FAIL point {check['id']}: admissible={admissible}", file=sys.stderr)
            failures += 1
        elif not admissible and len(raw) == 32:
            # A bad point must stop this verifier before it hashes a challenge.
            # Exercise both inputs with the other point from a known-good signature.
            with patch.object(hashlib, "sha512", wraps=hashlib.sha512) as challenge:
                key_accepted = verify_ed25519(raw, message, signature)
                r_accepted = verify_ed25519(primary_key, message, raw + signature[32:])
            if key_accepted or r_accepted or challenge.called:
                print(f"FAIL point {check['id']}: expected rejection before the equation", file=sys.stderr)
                failures += 1
    return failures


def run(with_openssl):
    suite = parse_json(Path(__file__).with_name("vectors.v1.json").read_bytes())
    validate_fixture(suite)
    if (suite["schema_version"] != "plectarium.offline-license-vectors.v1"
            or suite["fixture_only"] is not True or suite["warning"] != WARNING):
        raise ValueError("expected a v1 public fixture suite")
    keys = {name: bytes.fromhex(public_hex) for name, public_hex in suite["public_keys"].items()}
    pins = {}
    for pin in suite["trusted_pins"]:
        pair = (pin["issuer_id"], pin["key_id"])
        if pair in pins:
            raise ValueError(f"duplicate fixture pin: {pair}")
        pins[pair] = keys[pin["fixture_key"]]
    point_failures = check_points(suite, keys["primary"])
    passed = signatures = 0
    for case in suite["vectors"]:
        name = case["id"]
        wire = token_bytes(case, suite["default_token"])
        request = suite["default_request"] | case.get("request", {})
        case_pins = pins
        if "pin_override" in case:
            test_pin = case["pin_override"]
            case_pins = pins | {(test_pin["issuer_id"], test_pin["key_id"]): keys[test_pin["fixture_key"]]}
        try:
            verify_token(wire, case_pins, request)
            code = None
        except Rejected as exc:
            code = str(exc)
        failures = []
        expected = case["expected"]
        if expected["valid"] is not (code is None) or code != expected["error_code"]:
            failures.append(f"expected {expected}, got valid={code is None}, error_code={code}")
        # Independent raw-signature cases include rogue keys and correctly signed malformed payloads.
        # Use the same wire bytes as the token check, even if that check rejected them before crypto.
        for check in case.get("signature_checks", []):
            outer = read_object(wire)
            prefix = check.get("prefix", DOMAIN.decode("ascii")).encode("ascii")
            message = prefix + decode_b64(outer["payload"], MALFORMED)
            signature = decode_b64(outer["signature"], BAD_SIGNATURE)
            key = keys[check["fixture_key"]]
            if verify_ed25519(key, message, signature) is not check["valid"]:
                failures.append("pure-Python raw signature disagrees with fixture")
            openssl_expected = check.get("openssl_valid", check["valid"])
            if with_openssl and openssl_verify(key, message, signature) is not openssl_expected:
                failures.append("OpenSSL raw signature disagrees with fixture")
            signatures += 1
        if failures:
            print(f"FAIL {name}: {', '.join(failures)}", file=sys.stderr)
        else:
            passed += 1
    backend = "pure Python + OpenSSL" if with_openssl else "pure Python"
    vector_count = len(suite["vectors"])
    print(f"{passed}/{vector_count} license vectors passed; {signatures} raw signature checks ({backend}).")
    count = len(suite["point_checks"])
    print(f"{count - point_failures}/{count} strict point decoding checks passed.")
    return int(passed != vector_count or point_failures != 0)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--openssl", action="store_true", help="independently verify raw signature cases")
    try:
        sys.exit(run(parser.parse_args().openssl))
    except (OSError, ValueError, KeyError, TypeError, RuntimeError, Rejected, subprocess.SubprocessError) as exc:
        sys.exit(f"Fixture verification failed: {exc}")
