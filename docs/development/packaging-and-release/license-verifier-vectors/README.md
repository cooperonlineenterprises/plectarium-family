# Offline license verifier vectors

**PUBLIC TEST FIXTURE KEYS ONLY - NEVER USE FOR PRODUCTION SIGNING**

This directory holds the **active v2 (`ML-DSA-87` / NIST FIPS 204 / CNSA 2.0)** conformance suite adopted under [DEC-0016](../../../../.agent/decisions/DEC-0016-post-quantum-cryptography-transition.md), alongside the deprecated legacy v1 (`Ed25519`) archive retained for `EVD-0030` historical traceability. [Verifier specification](../offline-license-verifier-spec.md) · [Active v2 vector data](./vectors.v2.json) · [Active v2 runner](./verify_vectors_v2.py)

## Run the active v2 (ML-DSA-87) suite

From this directory, run with Python 3.11+ and OpenSSL `>= 3.5` (FIPS 204 `ML-DSA-87` support; verified locally with OpenSSL 4.1.0 and cross-checked with `cryptography 50.0.1`):

```sh
python3 -I -B verify_vectors_v2.py
```

The runner pins exact totals of **86 license vectors** and **23 raw `ML-DSA-87` signature checks**, verifying every wire-format rule, algorithm-downgrade rejection (`Ed25519`, `RS256`, `ML-DSA-65`, wrong case), FIPS 204 context-string domain separation (`plectarium.offline-license.v2`), pin length and pin-algorithm checks, canonical JSON enforcement, UTC bounds, and all adjacent-step precedence pairs (Steps 1–14). It performs no signing, package installation, wall-clock reads, or network access.

## Reading a v2 vector

The top-level object in [vectors.v2.json](./vectors.v2.json) has `schema_version: "plectarium.offline-license-vectors.v2"`, `algorithm: "ML-DSA-87"`, `context_string: "plectarium.offline-license.v2"`, `fixture_only: true`, the warning above, and:

| Field | How to consume it |
| --- | --- |
| `public_keys` | Maps fixture labels (`primary`, `rotated`, `rogue`) to 2,592-byte raw FIPS 204 `ML-DSA-87` public keys in hex, plus `wrong_length_32` (negative length fixture). Presence in this map confers no trust. |
| `trusted_pins` | Maps `(issuer_id, key_id)` to `(algorithm, fixture_key)` for `primary` and `rotated`. |
| `default_token` | Holds outer `schema_version`, outer `algorithm`, exact `raw_payload_json`, and unpadded base64url `signature` (4,627 bytes decoded). |
| `default_request` | Independently supplied `product`, `entitlement`, and `now_utc`. |
| `vectors` | 86 test cases with unique `id` and exact expected `{"valid": bool, "error_code": string | null}`. |

## v2 fixture provenance

The three public test keypairs (`primary`, `rotated`, `rogue`) are deterministically generated from the 32-byte SHA-256 digest of the ASCII string `PUBLIC TEST FIXTURE plectarium.offline-license.v2/<label>` (no LF) via OpenSSL 4.1.0:

```sh
openssl genpkey -algorithm ML-DSA-87 -pkeyopt "hexseed:<seed_hex>"
openssl pkeyutl -sign -inkey <pem> -rawin -in <payload> \
  -pkeyopt context-string:plectarium.offline-license.v2 -pkeyopt deterministic:1
```

Raw public keys are the final 2,592 bytes of the 2,614-byte SubjectPublicKeyInfo DER encoding (fixed 22-byte OID `2.16.840.1.101.3.4.3.19` header `30820a32300b060960864801650304031303820a2100` followed by 2,592 raw key bytes).

## Deprecated legacy v1 (`Ed25519`) archive

[vectors.v1.json](./vectors.v1.json) and [verify_vectors.py](./verify_vectors.py) exercise the superseded classical `Ed25519` v1 design from `DEC-0015` / `EVD-0030`. Do not adopt `v1` for new implementations; it is quantum-vulnerable under Shor's algorithm and retained strictly as archived historical conformance evidence.
