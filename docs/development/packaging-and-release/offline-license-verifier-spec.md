# Offline license verifier v2 (ML-DSA-87 / NIST FIPS 204)

> **Post-quantum upgrade (`DEC-0016`):** This v2 specification supersedes the legacy classical `Ed25519` v1 design adopted under `DEC-0015`, aligning the optional offline license seam with **NIST FIPS 204 (`ML-DSA-87`)** and **NSA CNSA 2.0** immediate post-quantum transition guidance. Classical `Ed25519`, `ECDSA`, and `RSA` tokens are rejected at Steps 2, 3, 5, and 6.

This optional local engineering mechanism checks whether an independently pinned issuer's post-quantum signed grant covers the caller's exact product and requested entitlement at a supplied UTC instant. An independent capability owner decides whether to implement or enforce it. A successful check carries no authority to invoke an operation, widen permissions or trust a capability result. FQ-005 still governs result trust and real signing roots, FQ-012 leaves legal license selection with the owner and legal/IP reviewer, and FQ-004 retains public-name review. This specification provisions no real key, trust root or public name. [DEC-0014 Rule 3](../interface-language-and-packaging-guidelines.md#rule-3-uniform-outer-shell-independent-engines) · [DEC-0016](../../../.agent/decisions/DEC-0016-post-quantum-cryptography-transition.md) · [DEC-0009](../../../.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md) · [DEC-0008](../../../.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md)

Rust, Go and Python owners implement the same wire contract locally against the shared fixtures. There is no shared verifier library, family runtime or cross-tier FFI. Each tier may use its own qualified FIPS 204 cryptographic dependencies. The packet's shared SDK/framework policy stays **Deferred**. [Shared SDK policy](../../../standalone-capability-family-packet-v1/docs/future-shared-sdk-policy.md) · [Executable vectors](./license-verifier-vectors/README.md)

## Bytes on disk and bytes signed

The file is at most 16,384 bytes (`16 KiB`). It contains exactly one strict UTF-8 JSON object, without a BOM. JSON whitespace and member order are free in the outer envelope. All objects at every depth have unique member names after JSON unescaping. Reject invalid UTF-8, lone surrogate escapes, trailing data, floats, exponents and non-JSON numbers. Keys are case-sensitive. The envelope contains exactly these four string members.

| Member | Meaning |
| --- | --- |
| `schema_version` | Literal `plectarium.offline-license.v2`. |
| `algorithm` | Literal `ML-DSA-87` (NIST FIPS 204 parameter set, CNSA 2.0 compliant). |
| `payload` | Canonical, unpadded base64url of the original UTF-8 payload bytes. |
| `signature` | Canonical, unpadded base64url of exactly **4,627** raw FIPS 204 `ML-DSA-87` signature bytes. |

For base64url use the URL-safe alphabet, zero unused trailing bits and no padding, whitespace or alternate alphabet. Decode and compare with an unpadded re-encoding.

For signing and verification, use **pure NIST FIPS 204 `ML-DSA-87`** (not HashML-DSA / prehash) with the exact 29-byte ASCII FIPS 204 Section 5.2 context string:

```python
context = b"plectarium.offline-license.v2"
message = original_payload_bytes
```

No BOM, NUL, trailing LF or external prehash is added to `message`.

The payload is one JSON object. Sort member names in every object by ascending UTF-8 bytes, use `,` and `:` as the separators and omit all whitespace outside strings. Preserve array order. The only valid JSON number token in a v2 document is the single character `0`, in the payload's clock-skew field. At Step 4, reject `-0`, `0.0`, `0e0` and every other payload number token with `ERR_MALFORMED_ENVELOPE` before any numeric conversion or canonical comparison. Write Unicode scalar values directly in UTF-8 except for double quote, backslash and U+0000–001F. Escape quote and backslash with a backslash, use the short JSON escapes for backspace, tab, LF, form feed and CR, and use lowercase four-digit `\u` escapes for the remaining controls. Write slash, `<`, `>` and `&` literally. Preserve the original Unicode scalar values without normalization. All strings in an accepted grant are ASCII. Reject differences between the decoded bytes and the canonical encoding, even if the issuer signed that alternate encoding. Always verify over the original bytes.

## Signed fields

Every row is required. There are no optional members, extension points or implicit defaults in v2. An **ID** matches the complete ASCII expression `[a-z0-9][a-z0-9._-]{0,63}`. The limit is 64 ASCII characters, including the first. Compare license IDs byte for byte. [Manifest schema](../../../standalone-capability-family-packet-v1/spec/schemas/standalone-capability-manifest.v0.schema.json)

| Payload member | Value and meaning |
| --- | --- |
| `schema_version` | String with the same `plectarium.offline-license.v2` literal as the envelope. The signed payload identifies its own interpretation. |
| `algorithm` | String with the same `ML-DSA-87` literal as the envelope. Cryptographically binds the algorithm identifier inside the signed claims to prevent downgrade substitution. |
| `license_id` | ID assigned by the issuer to this grant. |
| `issuer_id`, `key_id` | Two IDs selecting a single pin in the independent local configuration. |
| `subject` | Opaque, non-PII licensee or organization ID. It identifies the grant holder. Binding that ID to the local caller requires a separate owner-controlled source of identity. |
| `product` | Object with precisely two IDs. Use either `{"family_id":"standalone-capability-family","capability_id":"fixture-inspector"}` for that family, or `{"ecosystem":"plectarium","capability_id":"fixture-inspector"}` for an ecosystem-scoped product. Namespace values are owner-assigned. The ecosystem value `plectarium` is illustrative here. The `plectarium.*` literals are local engineering identifiers and reserve no public name under FQ-004. The namespace member **name** participates in equality. |
| `entitlements` | Array of 1–32 IDs, strictly increasing in ASCII byte order, without duplicates. Membership is exact. There are no wildcards or implied grants. |
| `issued_at` | Issuance time, no later than expiry. The activation field is `not_before`. |
| `not_before`, `expires_at` | First and last eligible UTC seconds, both inclusive. |
| `offline_validity` | Exactly `{"max_clock_skew_seconds":0}`. Integer zero fixes clock-skew tolerance at zero in both directions. A boolean, float or other integer is invalid. |

All three timestamp strings and the caller's `now_utc` use exactly `YYYY-MM-DDTHH:MM:SSZ`, with ASCII digits, years 0001–9999 and real Gregorian dates. Hours are 00–23, minutes and seconds 00–59. Fractional seconds, leap seconds and numeric offsets fail. The caller takes one trustworthy UTC reading per check, independently of token content. With a sub-second clock, floor the instant to its containing whole UTC second before formatting `now_utc`. The token covers the closed interval from `not_before` through `expires_at`. It cannot detect clock rollback, online revocation or a key removed from a newer pin snapshot.

## Independent pin configuration

The verifier takes a local, authenticated snapshot mapping the ordered pair `(issuer_id, key_id)` to `(algorithm, raw_public_key)` where `algorithm` is `"ML-DSA-87"` and `raw_public_key` is exactly **2,592** raw FIPS 204 `ML-DSA-87` public-key bytes (or SubjectPublicKeyInfo DER consisting of the fixed 22-byte ASN.1 OID `2.16.840.1.101.3.4.3.19` prefix `30820a32300b060960864801650304031303820a2100` followed by those 2,592 bytes). Reject duplicate pair definitions when loading configuration. An empty snapshot trusts no issuer. Never take pins, URLs, algorithms or policy overrides from a license. The verifier does no network lookup, key discovery or trust-on-first-use. Keep production private keys outside binaries and repositories.

Rotation uses distinct key IDs. Provision the new `ML-DSA-87` public key independently, allow old and new pins to overlap, issue new grants under the new ID, then retire the old pin by distributing a replacement snapshot. Validate each selected pin's algorithm and exact byte length at Step 9 even when the configuration loader already checked it.

## Verification order and errors

Use a read-only call with envelope bytes, pins, expected tagged product, one required entitlement and `now_utc`. The caller supplies the expected scope independently. Return exactly `{"valid":true,"error_code":null}` on success, or `{"valid":false,"error_code":"…"}` at the first failing step. A product or time failure is meaningful only after authenticating its claims.

| Step | Condition checked, in order | First failure |
| --- | --- | --- |
| 1 | Check the 16,384-byte size bound, reject BOM, and parse the outer UTF-8 JSON object. Check exact 4-member set (`schema_version`, `algorithm`, `payload`, `signature`) and string types. | `ERR_MALFORMED_ENVELOPE` |
| 2 | Compare outer `schema_version == "plectarium.offline-license.v2"`. | `ERR_UNSUPPORTED_SCHEMA` |
| 3 | Compare outer `algorithm == "ML-DSA-87"`. | `ERR_UNSUPPORTED_ALGORITHM` |
| 4 | Decode `payload` (canonical unpadded base64url). Parse strict UTF-8 JSON and reject any number token except literal `0`. Check exact 12-member set, types, ID grammar, ordered entitlements and fixed `offline_validity`. | `ERR_MALFORMED_ENVELOPE` |
| 5 | Compare inner `schema_version == "plectarium.offline-license.v2"`. | `ERR_UNSUPPORTED_SCHEMA` |
| 6 | Compare inner `algorithm == "ML-DSA-87"`. | `ERR_UNSUPPORTED_ALGORITHM` |
| 7 | Compare original decoded payload bytes with their canonical JSON serialization. | `ERR_ALTERED_OR_NONCANONICAL_PAYLOAD` |
| 8 | Look up `(issuer_id, key_id)` in the independent pin snapshot. | `ERR_UNKNOWN_ISSUER_OR_KEY` |
| 9 | Decode `signature` (canonical unpadded base64url), require `len(signature) == 4627`, require pin `algorithm == "ML-DSA-87"` and `len(public_key) == 2592`, and verify pure FIPS 204 `ML-DSA-87` over `original_payload_bytes` with `context = b"plectarium.offline-license.v2"`. | `ERR_INVALID_SIGNATURE` |
| 10 | Compare both product member names and both values with the caller's expected product. | `ERR_WRONG_PRODUCT` |
| 11 | Look up the requested entitlement in the signed list. | `ERR_MISSING_ENTITLEMENT` |
| 12 | Parse the three dates and `now_utc`. Check `not_before <= expires_at` and `issued_at <= expires_at`. | `ERR_INVALID_VALIDITY_WINDOW` |
| 13 | Check `now_utc >= not_before`. | `ERR_NOT_YET_VALID` |
| 14 | Check `now_utc <= expires_at`. | `ERR_EXPIRED` |

Unlike classical Ed25519 (which suffered from cofactor/small-order/mixed-order curve-point malleability across permissive verifiers), NIST FIPS 204 `ML-DSA-87` provides strong existential unforgeability (SUF-CMA) at NIST security Level 5 (CNSA 2.0) and deterministic FIPS 204 encoding validation (`Verify_internal` rejects out-of-range hint/norm encodings automatically).

## Native implementation sketches

Target roughly 50 lines of local orchestration per tier, excluding strict parsing, data types and qualified FIPS 204 primitives. The sketches use local adapters for steps 1–8 and 10–14 above. Their names describe responsibilities, not a shared API.

### Rust

Use typed, required fields with `serde(deny_unknown_fields)` and no defaulted members, plus a FIPS 204 `ML-DSA-87` crate (such as `fips204` or `ml-dsa` from RustCrypto) verified against [vectors.v2.json](./license-verifier-vectors/vectors.v2.json).

```rust
use fips204::ml_dsa_87::{PublicKey, PK_LEN, SIG_LEN};
use fips204::traits::{SerDes, Verifier};

const CONTEXT: &[u8] = b"plectarium.offline-license.v2";

fn verify(wire: &[u8], pins: &Pins, req: &Request) -> Result<(), Code> {
    // Steps 1–7 retain unmodified payload bytes and enforce schema, algorithm and canonicality.
    let (claims, raw, encoded_sig) = parse_canonical_v2(wire)?;
    let pin = pins.get(&(claims.issuer_id.clone(), claims.key_id.clone()))
        .ok_or(Code::UnknownIssuerOrKey)?;
    let sig: [u8; SIG_LEN] = signature_bytes(&encoded_sig)?;
    if pin.algorithm != "ML-DSA-87" || pin.public_key.len() != PK_LEN {
        return Err(Code::InvalidSignature);
    }
    let pk_bytes: [u8; PK_LEN] = pin.public_key.as_slice().try_into()
        .map_err(|_| Code::InvalidSignature)?;
    let pk = PublicKey::try_from_bytes(pk_bytes).map_err(|_| Code::InvalidSignature)?;
    if !pk.verify(&raw, &sig, CONTEXT) {
        return Err(Code::InvalidSignature);
    }

    if claims.product != req.product { return Err(Code::WrongProduct); }
    if !claims.entitlements.contains(&req.entitlement) { return Err(Code::MissingEntitlement); }
    check_utc_window(&claims, &req.now_utc)
}
```

### Go

Use a strict JSON token reader rejecting duplicate keys, case-insensitive matches, trailing data, invalid UTF-8 and lone surrogates, paired with a FIPS 204 `ML-DSA-87` verifier (such as `github.com/cloudflare/circl/sign/mldsa/mldsa87`, verified against `vectors.v2.json`).

```go
const contextV2 = "plectarium.offline-license.v2"

func verify(wire []byte, pins Pins, req Request) error {
    claims, raw, encodedSig, err := parseCanonicalV2(wire)
    if err != nil {
        return err
    }
    pin, ok := pins[Pair{claims.IssuerID, claims.KeyID}]
    if !ok {
        return ErrUnknownIssuerOrKey
    }
    sig, err := signatureBytes(encodedSig)
    if err != nil || pin.Algorithm != "ML-DSA-87" || len(pin.PublicKey) != mldsa87.PublicKeySize || len(sig) != mldsa87.SignatureSize {
        return ErrInvalidSignature
    }
    var pk mldsa87.PublicKey
    if err := pk.UnmarshalBinary(pin.PublicKey); err != nil {
        return ErrInvalidSignature
    }
    if !mldsa87.Verify(&pk, raw, []byte(contextV2), sig) {
        return ErrInvalidSignature
    }
    if claims.Product != req.Product {
        return ErrWrongProduct
    }
    if !slices.Contains(claims.Entitlements, req.Entitlement) {
        return ErrMissingEntitlement
    }
    return checkUTCWindow(claims, req.NowUTC)
}
```

### Python

Use strict UTF-8 decoding and `json.loads` with duplicate-rejecting `object_pairs_hook`, `parse_int` accepting only `"0"`, and **`cryptography >= 50.0.1`** backed by OpenSSL `>= 3.5` / `4.x` (`MLDSA87PublicKey.from_public_bytes` and `verify(sig, raw, context=CONTEXT)`).

```python
from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.mldsa import MLDSA87PublicKey

CONTEXT = b"plectarium.offline-license.v2"

def verify(wire: bytes, pins: dict, req: dict) -> bool:
    claims, raw, encoded_sig = parse_canonical_v2(wire)
    pair = (claims["issuer_id"], claims["key_id"])
    if pair not in pins:
        raise Rejected("ERR_UNKNOWN_ISSUER_OR_KEY")
    pin_alg, key = pins[pair]
    sig = signature_bytes(encoded_sig)  # strict base64url, errors map to ERR_INVALID_SIGNATURE
    if pin_alg != "ML-DSA-87" or len(key) != 2592 or len(sig) != 4627:
        raise Rejected("ERR_INVALID_SIGNATURE")
    try:
        MLDSA87PublicKey.from_public_bytes(key).verify(sig, raw, context=CONTEXT)
    except (InvalidSignature, ValueError):
        raise Rejected("ERR_INVALID_SIGNATURE") from None

    if claims["product"] != req["product"]:
        raise Rejected("ERR_WRONG_PRODUCT")
    if req["entitlement"] not in claims["entitlements"]:
        raise Rejected("ERR_MISSING_ENTITLEMENT")
    issued, start, end = (strict_utc(claims[k]) for k in ("issued_at", "not_before", "expires_at"))
    now = strict_utc(req["now_utc"])
    if start > end or issued > end:
        raise Rejected("ERR_INVALID_VALIDITY_WINDOW")
    if now < start:
        raise Rejected("ERR_NOT_YET_VALID")
    if now > end:
        raise Rejected("ERR_EXPIRED")
    return True
```

## Legacy v1 deprecation note

The prior v1 specification (`plectarium.offline-license.v1`, classical `Ed25519`, recorded in `DEC-0015` / `EVD-0030`) is **deprecated** and must not be adopted for new implementations. Its historical fixture files (`vectors.v1.json` and `verify_vectors.py`) remain in `license-verifier-vectors/` solely as archived `EVD-0030` traceability records.
