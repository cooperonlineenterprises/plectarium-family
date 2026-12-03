# Offline license verifier vectors

**PUBLIC TEST FIXTURE KEYS ONLY - NEVER USE FOR PRODUCTION SIGNING**

This suite exercises the optional v1 verifier with public, reproducible test identities, fixed UTC readings and exact expected results. The fixture pin map belongs exclusively to the tests. Each owner provisions its own issuer trust separately. [Verifier specification](../offline-license-verifier-spec.md) · [Vector data](./vectors.v1.json) · [Fixture runner](./verify_vectors.py)

## Run the suite

From this directory, run either command with Python 3.11 or newer.

```sh
python3 -I -B verify_vectors.py
python3 -I -B verify_vectors.py --openssl
```

The first command uses the same pure-Python verifier for license decisions and raw-signature checks. It also tests the strict point predicate. The second command repeats these checks and independently verifies each raw-signature case with `openssl pkeyutl -verify -rawin`. It requires an Ed25519-capable OpenSSL CLI version 3.0 or newer on `PATH`. Stock macOS LibreSSL lacks the required command support. OpenSSL uses temporary files that the runner deletes after each call. An unavailable backend, unexpected tool error or mismatch makes the run fail. Neither mode signs data, installs packages, reads the wall clock for license decisions or needs network access. The variable-time Python curve arithmetic is for public test inputs.

## Reading a vector

The runner checks the fixture member names and pins exact totals of 100 license vectors, 88 raw-signature checks and 14 point checks. An unknown member in a vector or check, or a truncated list of cases, fails the run before verification. The top-level object has `schema_version: "plectarium.offline-license-vectors.v1"`, `fixture_only: true`, the warning above, and the following data.

| Field | How to consume it |
| --- | --- |
| `public_keys` | Maps fixture labels to 32-byte public values in hex. Labels include negative-test points. Presence in this map confers no trust. |
| `point_checks` | Individual compressed Edwards encodings with an expected `admissible` boolean. Exercise the actual strict point predicate on these inputs, including mixed-order points. A signature with a changed point can already fail the equation for unrelated reasons. |
| `trusted_pins` | The two default `issuer_id`, `key_id`, `fixture_key` rows select the primary and rotated keys. |
| `default_token` | Holds the outer `schema_version`, exact `raw_payload_json` string and already encoded `signature`. |
| `default_request` | Independently supplied `product`, one `entitlement` and `now_utc`. |
| `vectors` | Each has a unique `id` and an `expected` object with an exact `valid` boolean and `error_code` (string, or JSON null on success). |

Start each vector with fresh copies of the defaults. Apply its optional `token` and `request` as **shallow** member replacements. A replacement product replaces the entire tagged product. Encode the resulting `raw_payload_json` string as UTF-8 without parsing, formatting or appending a newline. Put the unpadded base64url of those bytes into the envelope's `payload` member and copy `schema_version` and `signature` into the envelope. This preserves duplicate members, escapes and alternate formatting in adversarial inputs while the fixture file itself remains strict JSON.

A `raw_envelope_json` string or `raw_envelope_hex` string supplies the complete wire bytes instead of the token-building step. A `pin_override` replaces exactly one pair in that case's pin map with a deliberately inadmissible public point. Never carry overrides between cases.

Optional `signature_checks` are separate primitive checks on the wire payload bytes and detached signature. Each names a `fixture_key` and a `valid` boolean for the strict verifier. An optional `openssl_valid` boolean gives the expected result for the OpenSSL primitive alone. It defaults to `valid`. Use the spec's domain prefix unless a `prefix` string supplies the exact ASCII bytes for that check. This lets a consumer establish, for example, that a rogue issuer produced a genuine signature while the license decision still rejects the issuer. It also tests an incorrect domain under both prefixes. In `--openssl` mode, the runner compares each backend with its own expected result. The token's own decision always uses the mandated domain and only its local pins.

## Coverage

| Scenario | Fixture evidence | Expected license outcome |
| --- | --- | --- |
| Valid grants | Standard, sorted multi-entitlement, second pinned key, both inclusive boundaries, ecosystem-tagged product, 64-character subject, 32 entitlements, leap day and issuance after activation and the supplied clock | Valid |
| Wrong issuer or key | Rogue signer and unpinned pair, wrong issuer with a known key ID, unknown key for a known issuer | `ERR_UNKNOWN_ISSUER_OR_KEY` |
| Impersonation | Rogue signer uses a trusted pair's labels. Both public keys are checked separately. | `ERR_INVALID_SIGNATURE` |
| Wrong product or grant | Wrong capability, wrong family, matching namespace value with the wrong member name, missing requested entitlement or prefix-only match | `ERR_WRONG_PRODUCT` or `ERR_MISSING_ENTITLEMENT` |
| Clock boundaries | One second before activation or after expiry | `ERR_NOT_YET_VALID` or `ERR_EXPIRED` |
| Invalid time window | Reversed bounds, issuance after expiry, February 30, leap second, year zero, lowercase time, missing clock suffix, numeric offset, fractional seconds and a signed timestamp containing literal angle brackets | `ERR_INVALID_VALIDITY_WINDOW` |
| Offline policy | Positive tolerance, negative zero, JSON false or an extra offline-policy member | `ERR_MALFORMED_ENVELOPE` |
| Changed signed bytes | Subject mutation after signing, incorrect domain prefix, corrupted signature byte | `ERR_INVALID_SIGNATURE` |
| Noncanonical signed payload | Genuine signatures over added whitespace, reordered keys or a needless JSON escape | `ERR_ALTERED_OR_NONCANONICAL_PAYLOAD` |
| Signature encoding and scalar | Truncation, padding, nonzero unused base64 bits, `S + L` and `S = L` | `ERR_INVALID_SIGNATURE` |
| Point validity | Direct predicate checks include points of orders 2L, 4L and 8L, plus three equation-satisfying license vectors (identity key, identity commitment `R` and derived 2L mixed-order key `primary + order_two` with even challenge `k`) that OpenSSL's plain verifier accepts while the strict verifier rejects with `ERR_INVALID_SIGNATURE`. For each inadmissible 32-byte encoding, the Python runner also substitutes it into each point position and checks that rejection precedes challenge hashing. | `ERR_INVALID_SIGNATURE` |
| Schema dispatch | Wrong envelope or signed payload version | `ERR_UNSUPPORTED_SCHEMA` |
| Envelope bytes | A reordered, pretty-printed envelope and a valid envelope padded to 16,384 bytes pass. A BOM, a trailing object or padding to 16,385 bytes fails. | Valid or `ERR_MALFORMED_ENVELOPE` |
| Strict parsing | Missing, unknown, wrong-case or duplicate fields (including escaped duplicates), ambiguous product, lone surrogate or invalid UTF-8 inside an otherwise well-shaped payload, noncanonical payload base64, floats and NaN | `ERR_MALFORMED_ENVELOPE` |
| Entitlement shape | Empty, duplicate, unsorted or 33-element list | `ERR_MALFORMED_ENVELOPE` |
| ID boundaries | Uppercase, a leading dot, a trailing LF or 65 characters in `subject` | `ERR_MALFORMED_ENVELOPE` |
| Outcome precedence | Two-fault cases cover each adjacent pair from outer schema versus payload decoding (Steps 2/3) through invalid window versus activation (Steps 10/11). Earlier cases also pair product and entitlement failures with expiry. | First error in the spec's ordered table |

## Fixture provenance

The three signing fixtures use the exact 32-byte SHA-256 digest of the ASCII string `PUBLIC TEST FIXTURE plectarium.offline-license.v1/<label>` (no LF), where `<label>` is `primary`, `rotated` or `rogue`. Anyone can recreate these keypairs. Checked-in data contains public points and signatures. The identity and mixed-order points are adverse inputs, with no issuer role.

OpenSSL 4.1.0 generated the deterministic Ed25519 signatures from these public test seeds and the specified input bytes. To reproduce an unmodified signature, use the raw 32-byte digest as the Ed25519 seed, sign the prefix followed by the exact decoded payload bytes (including the deliberate invalid UTF-8 case) with pure Ed25519, and encode the 64 bytes in unpadded base64url. Signed noncanonical cases use their supplied raw bytes. The checked-in altered signatures, mutated claims and wrong-prefix cases exercise specific rejection paths. [RFC 8032 signing](https://www.rfc-editor.org/rfc/rfc8032#section-5.1.6) · [OpenSSL pkeyutl](https://docs.openssl.org/3.0/man1/openssl-pkeyutl/)
