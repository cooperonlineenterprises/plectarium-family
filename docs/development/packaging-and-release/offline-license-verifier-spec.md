# Offline license verifier v1

This optional local engineering mechanism checks whether an independently pinned issuer's signed grant covers the caller's exact product and requested entitlement at a supplied UTC instant. An independent capability owner decides whether to implement or enforce it. A successful check carries no authority to invoke an operation, widen permissions or trust a capability result. FQ-005 still governs result trust and real signing roots, FQ-012 leaves legal license selection with the owner and legal/IP reviewer, and FQ-004 retains public-name review. This specification provisions no real key, trust root or public name. [DEC-0014 Rule 3](../interface-language-and-packaging-guidelines.md#rule-3-uniform-outer-shell-independent-engines) · [REV14-A6](../../../.agent/reviews/REV-0014-cli-first-language-tiers-and-packaging.md) · [DEC-0009](../../../.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md) · [DEC-0008](../../../.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md)

Rust, Go and Python owners implement the same wire contract locally against the shared fixtures. There is no shared verifier library, family runtime or cross-tier FFI. Each tier may use its own qualified cryptographic dependencies. The packet's shared SDK/framework policy stays **Deferred**. [Shared SDK policy](../../../standalone-capability-family-packet-v1/docs/future-shared-sdk-policy.md) · [Executable vectors](./license-verifier-vectors/README.md)

## Bytes on disk and bytes signed

The file is at most 16,384 bytes. It contains exactly one strict UTF-8 JSON object, without a BOM. JSON whitespace and member order are free in the outer envelope. All objects at every depth have unique member names after JSON unescaping. Reject invalid UTF-8, lone surrogate escapes, trailing data, floats, exponents and non-JSON numbers. Keys are case-sensitive. The envelope contains exactly these three string members.

| Member | Meaning |
| --- | --- |
| `schema_version` | Literal `plectarium.offline-license.v1`. |
| `payload` | Canonical, unpadded base64url of the original UTF-8 payload bytes. |
| `signature` | Canonical, unpadded base64url of exactly 64 signature bytes in `R || S` order. |

For base64url use the URL-safe alphabet, zero unused trailing bits and no padding, whitespace or alternate alphabet. Decode and compare with an unpadded re-encoding. For signing, concatenate these exact bytes. LF is one byte, hex `0a`. No BOM, NUL, trailing LF, prehash, Ed25519ctx or Ed25519ph is involved.

```python
message = b"plectarium.offline-license.v1\n" + original_payload_bytes
```

The payload is one JSON object. Sort member names in every object by ascending UTF-8 bytes, use `,` and `:` as the separators and omit all whitespace outside strings. Preserve array order. The only valid JSON number token in a v1 document is the single character `0`, in the payload's clock-skew field. At Step 3, reject `-0`, `0.0`, `0e0` and every other payload number token with `ERR_MALFORMED_ENVELOPE` before any numeric conversion or canonical comparison. Write Unicode scalar values directly in UTF-8 except for double quote, backslash and U+0000–001F. Escape quote and backslash with a backslash, use the short JSON escapes for backspace, tab, LF, form feed and CR, and use lowercase four-digit `\u` escapes for the remaining controls. Write slash, `<`, `>` and `&` literally. Preserve the original Unicode scalar values without normalization. All strings in an accepted grant are ASCII. Reject differences between the decoded bytes and the canonical encoding, even if the issuer signed that alternate encoding. Always verify over the original bytes.

## Signed fields

Every row is required. There are no optional members, extension points or implicit defaults in v1. An **ID** matches the complete ASCII expression `[a-z0-9][a-z0-9._-]{0,63}`. The limit is 64 ASCII characters, including the first. The provisional manifest's `capability_id` pattern has no length cap and has its own character rules. Compare license IDs byte for byte. [Manifest schema](../../../standalone-capability-family-packet-v1/spec/schemas/standalone-capability-manifest.v0.schema.json)

| Payload member | Value and meaning |
| --- | --- |
| `schema_version` | String with the same v1 literal as the envelope. The signed payload identifies its own interpretation. |
| `license_id` | ID assigned by the issuer to this grant. |
| `issuer_id`, `key_id` | Two IDs selecting a single pin in the independent local configuration. |
| `subject` | Opaque, non-PII licensee or organization ID. It identifies the grant holder. Binding that ID to the local caller requires a separate owner-controlled source of identity. |
| `product` | Object with precisely two IDs. Use either `{"family_id":"standalone-capability-family","capability_id":"fixture-inspector"}` for that family, or `{"ecosystem":"plectarium","capability_id":"fixture-inspector"}` for an ecosystem-scoped product. Namespace values are owner-assigned. The ecosystem value `plectarium` is illustrative here. The `plectarium.*` literals are local engineering identifiers and reserve no public name under FQ-004. Other family IDs denote different namespaces. The namespace member **name** participates in equality. |
| `entitlements` | Array of 1–32 IDs, strictly increasing in ASCII byte order, without duplicates. Membership is exact. There are no wildcards or implied grants. |
| `issued_at` | Issuance time, no later than expiry. The activation field is `not_before`. |
| `not_before`, `expires_at` | First and last eligible UTC seconds, both inclusive. |
| `offline_validity` | Exactly `{"max_clock_skew_seconds":0}`. Integer zero fixes clock-skew tolerance at zero in both directions. A boolean, float or other integer is invalid. |

All three timestamp strings and the caller's `now_utc` use exactly `YYYY-MM-DDTHH:MM:SSZ`, with ASCII digits, years 0001–9999 and real Gregorian dates. Hours are 00–23, minutes and seconds 00–59. Fractional seconds, leap seconds and numeric offsets fail. The caller takes one trustworthy UTC reading per check, independently of token content. With a sub-second clock, floor the instant to its containing whole UTC second by truncating the fractional part of the calendar second toward zero before formatting `now_utc`. For example, format `12:00:59.999Z` as `12:00:59Z`. The verifier rejects fractional seconds in supplied strings. The token covers the closed interval from `not_before` through `expires_at`. It cannot detect clock rollback, online revocation or a key removed from a newer pin snapshot. V1 imposes no shorter maximum lifetime or refresh interval. Owners choose grant lifetimes and how to distribute fresh trusted snapshots to offline machines.

## Independent pin configuration

The verifier takes a local, authenticated snapshot mapping the ordered pair `(issuer_id, key_id)` to exactly 32 raw Ed25519 public-key bytes. Reject duplicate pair definitions when loading configuration. An empty snapshot trusts no issuer. Never take pins, URLs, algorithms or policy overrides from a license. The verifier does no network lookup, key discovery or trust-on-first-use. Keep production private keys outside binaries and repositories.

Rotation uses distinct key IDs. Provision the new public key independently, allow old and new pins to overlap, issue new grants under the new ID, then retire the old pin by distributing a replacement snapshot. Retirement affects an offline machine only when that machine receives the update. A missing pair fails closed. Validate each selected key even when the configuration loader already checked it.

## Verification order and errors

Use a read-only call with envelope bytes, pins, expected tagged product, one required entitlement and `now_utc`. The caller supplies the expected scope independently. Return exactly `{"valid":true,"error_code":null}` on success, or `{"valid":false,"error_code":"…"}` at the first failing step. A product or time failure is meaningful only after authenticating its claims.

| Step | Condition checked, in order | First failure |
| --- | --- | --- |
| 1 | Check the size bound and parse the outer object. Check exact member set and string types. | `ERR_MALFORMED_ENVELOPE` |
| 2 | Compare outer schema. | `ERR_UNSUPPORTED_SCHEMA` |
| 3 | Decode `payload`. Parse strict UTF-8 JSON and reject any number token except literal `0`. Check all member sets, types, ID grammar, ordered grants and fixed offline policy. At this point the times and inner schema must be strings. | `ERR_MALFORMED_ENVELOPE` |
| 4 | Compare inner schema. | `ERR_UNSUPPORTED_SCHEMA` |
| 5 | Compare original payload bytes with their canonical serialization. | `ERR_ALTERED_OR_NONCANONICAL_PAYLOAD` |
| 6 | Look up exactly the signed issuer/key pair. | `ERR_UNKNOWN_ISSUER_OR_KEY` |
| 7 | Decode signature, check length, validate the selected key, scalar and points, and verify the signed message below. | `ERR_INVALID_SIGNATURE` |
| 8 | Compare both product member names and both values with the caller's expected product. | `ERR_WRONG_PRODUCT` |
| 9 | Look up the requested entitlement in the signed list. | `ERR_MISSING_ENTITLEMENT` |
| 10 | Parse the three dates and the supplied clock. Check `not_before <= expires_at` and `issued_at <= expires_at`. | `ERR_INVALID_VALIDITY_WINDOW` |
| 11 | Check `now_utc >= not_before`. | `ERR_NOT_YET_VALID` |
| 12 | Check `now_utc <= expires_at`. | `ERR_EXPIRED` |

A change to a canonical field after signing yields `ERR_INVALID_SIGNATURE` at step 7 if preceding checks pass. Cryptography cannot distinguish changed content from a changed signature. Step 5 specifically identifies alternate byte encodings, including a correctly signed payload with rearranged members.

Use pure RFC 8032 Ed25519 with SHA-512 internally. Interpret `S` as little-endian and require `S < L`, where `L = 2^252 + 27742317777372353535851937790883648493`. For both the public key `A` and commitment `R`, require a canonical, decodable Edwards25519 point (including `y < 2^255−19` and no negative zero). Require a nonidentity point in the prime-order subgroup: `[L]P = identity` and `P != identity`. This also rejects every small-order or mixed-order point. With `k = LE(SHA512(R_bytes || A_bytes || message)) mod L`, verify the uncofactored equation `[S]B = R + [k]A`. Never reduce a supplied out-of-range scalar into range. [RFC 8032 §§5.1.3, 5.1.7](https://www.rfc-editor.org/rfc/rfc8032#section-5.1.7)

## Native implementation sketches

Target roughly 50 lines of local orchestration per tier, excluding strict parsing, data types and qualified crypto primitives. The sketches use local adapters for steps 1–6 and 8–12 above. Those adapters must return the table's errors in order. Their names describe responsibilities, not a shared API. The executable fixture runner includes a complete stdlib translation for conformance testing.

### Rust

Use typed, required fields with `serde(deny_unknown_fields)` and no defaulted members. Derived struct deserialization rejects duplicate known fields. A first pass through a generic JSON map would lose duplicates. Use exact product variants, a sorted encoding at each object level, and a base64url decode/re-encode check. Check both point encodings and subgroup membership with `curve25519-dalek` 5.1.0, then call `VerifyingKey::verify_strict` from `ed25519-dalek` 3.0.0. [ed25519-dalek 3.0.0 strict verification](https://docs.rs/ed25519-dalek/3.0.0/ed25519_dalek/struct.VerifyingKey.html#method.verify_strict) · [curve25519-dalek 5.1.0 point predicates](https://docs.rs/curve25519-dalek/5.1.0/curve25519_dalek/edwards/struct.EdwardsPoint.html#method.is_torsion_free)

```rust
use curve25519_dalek::{edwards::CompressedEdwardsY, scalar::Scalar};
use ed25519_dalek::{Signature, VerifyingKey};

fn point_ok(raw: [u8; 32]) -> bool {
    let Some(p) = CompressedEdwardsY(raw).decompress() else {
        return false;
    };
    p.compress().to_bytes() == raw && !p.is_small_order() && p.is_torsion_free()
}

fn verify(wire: &[u8], pins: &Pins, req: &Request) -> Result<(), Code> {
    // Steps 1–5 retain the unmodified payload and defer signature decoding.
    let (claims, raw, encoded_sig) = parse_canonical_v1(wire)?;
    let key: &[u8; 32] = pins.get(&(claims.issuer_id.clone(), claims.key_id.clone()))
        .ok_or(Code::UnknownIssuerOrKey)?;
    let bytes: [u8; 64] = signature_bytes(&encoded_sig)?;
    // Both slices have statically established lengths.
    let r = bytes[..32].try_into().unwrap();
    let s = bytes[32..].try_into().unwrap();
    if !point_ok(*key) || !point_ok(r) || !bool::from(Scalar::from_canonical_bytes(s).is_some()) {
        return Err(Code::InvalidSignature);
    }
    let vk = VerifyingKey::from_bytes(key).map_err(|_| Code::InvalidSignature)?;
    let message = [b"plectarium.offline-license.v1\n".as_slice(), &raw].concat();
    vk.verify_strict(&message, &Signature::from_bytes(&bytes))
        .map_err(|_| Code::InvalidSignature)?;

    if claims.product != req.product { return Err(Code::WrongProduct); }
    if !claims.entitlements.contains(&req.entitlement) { return Err(Code::MissingEntitlement); }
    check_utc_window(&claims, &req.now_utc)
}
```

### Go

Use a strict JSON token reader that detects duplicate members at every depth, case-sensitive keys, trailing data, invalid UTF-8 and lone surrogate escapes. The standard struct decoder alone can merge duplicate fields, match keys case-insensitively and replace invalid characters. Guard against the standard encoder's HTML/Unicode escaping and trailing LF when comparing payload bytes. The sketch uses `filippo.io/edwards25519` v1.2.0 for its canonicality and subgroup checks, followed by the Go standard library's `crypto/ed25519.Verify`. [Go JSON behavior](https://pkg.go.dev/encoding/json@go1.25.0) · [Go 1.25.0 crypto/ed25519](https://pkg.go.dev/crypto/ed25519@go1.25.0#Verify) · [edwards25519 v1.2.0](https://pkg.go.dev/filippo.io/edwards25519@v1.2.0)

```go
// ed is filippo.io/edwards25519. lMinusOne is the canonical scalar L−1,
// initialized once from its 32 little-endian bytes with SetCanonicalBytes.
func pointOK(raw []byte) bool {
    p, err := new(ed.Point).SetBytes(raw)
    if err != nil || !bytes.Equal(raw, p.Bytes()) || p.Equal(ed.NewIdentityPoint()) == 1 {
        return false
    }
    // [L−1]P + P = [L]P, including on mixed-order inputs.
    q := new(ed.Point).ScalarMult(lMinusOne, p)
    return q.Add(q, p).Equal(ed.NewIdentityPoint()) == 1
}

func verify(wire []byte, pins Pins, req Request) error {
    claims, raw, encodedSig, err := parseCanonicalV1(wire)
    if err != nil {
        return err
    }
    key, ok := pins[Pair{claims.IssuerID, claims.KeyID}]
    if !ok {
        return ErrUnknownIssuerOrKey
    }
    sig, err := signatureBytes(encodedSig)
    if err != nil || len(sig) != ed25519.SignatureSize || len(key) != ed25519.PublicKeySize {
        return ErrInvalidSignature
    }
    if _, err = new(ed.Scalar).SetCanonicalBytes(sig[32:]); err != nil {
        return ErrInvalidSignature
    }
    if !pointOK(key) || !pointOK(sig[:32]) {
        return ErrInvalidSignature
    }
    msg := append([]byte("plectarium.offline-license.v1\n"), raw...)
    if !ed25519.Verify(key, msg, sig) {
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

Use strict UTF-8 decoding and `json.loads` with duplicate-rejecting `object_pairs_hook`, and a `parse_int` callback that accepts only the token `0`. Reject floats, invalid constants and lone surrogates. Compare original bytes with sorted compact JSON encoded in UTF-8. Check integer fields with `type(value) is int` to exclude booleans. Use PyNaCl >= 1.6.2 with its bundled libsodium, or a system libsodium build containing the prime-subgroup point-validation fix. Qualify the loaded backend by checking that `crypto_core_ed25519_is_valid_point` rejects the exact `mixed_order` encoding in `point_checks`. An accepted fixture point or an unavailable point predicate fails closed at Step 7 with `ERR_INVALID_SIGNATURE`. The sketch runs the self-check inline. An owner may cache the result for the lifetime of the same loaded backend. [PyNaCl 1.6.2 release notes](https://github.com/pyca/pynacl/blob/1.6.2/CHANGELOG.rst) · [PyNaCl 1.6.2 point binding](https://github.com/pyca/pynacl/blob/1.6.2/src/nacl/bindings/crypto_core.py) · [libsodium point validation](https://doc.libsodium.org/advanced/point-arithmetic) · [Point fixtures](./license-verifier-vectors/vectors.v1.json)

```python
from nacl.bindings import crypto_core_ed25519_is_valid_point
from nacl.exceptions import BadSignatureError, UnavailableError
from nacl.signing import VerifyKey

DOMAIN = b"plectarium.offline-license.v1\n"
L = 2**252 + 27742317777372353535851937790883648493
MIXED_ORDER = bytes.fromhex("95" + "99" * 31)  # point_checks ID mixed_order

def verify(wire, pins, req):
    claims, raw, encoded_sig = parse_canonical_v1(wire)
    pair = (claims["issuer_id"], claims["key_id"])
    if pair not in pins:
        raise Rejected("ERR_UNKNOWN_ISSUER_OR_KEY")
    key = pins[pair]
    sig = signature_bytes(encoded_sig)  # strict base64url, errors as ERR_INVALID_SIGNATURE
    if len(key) != 32 or len(sig) != 64:
        raise Rejected("ERR_INVALID_SIGNATURE")
    if int.from_bytes(sig[32:], "little") >= L:
        raise Rejected("ERR_INVALID_SIGNATURE")
    try:
        if crypto_core_ed25519_is_valid_point(MIXED_ORDER):
            raise Rejected("ERR_INVALID_SIGNATURE")
        if not all(crypto_core_ed25519_is_valid_point(p) for p in (key, sig[:32])):
            raise Rejected("ERR_INVALID_SIGNATURE")
        VerifyKey(key).verify(DOMAIN + raw, sig)
    except (BadSignatureError, UnavailableError):
        raise Rejected("ERR_INVALID_SIGNATURE") from None

    if claims["product"] != req.product:
        raise Rejected("ERR_WRONG_PRODUCT")
    if req.entitlement not in claims["entitlements"]:
        raise Rejected("ERR_MISSING_ENTITLEMENT")
    issued, start, end = (strict_utc(claims[k]) for k in ("issued_at", "not_before", "expires_at"))
    now = strict_utc(req.now_utc)  # parsing failures map to ERR_INVALID_VALIDITY_WINDOW
    if start > end or issued > end:
        raise Rejected("ERR_INVALID_VALIDITY_WINDOW")
    if now < start:
        raise Rejected("ERR_NOT_YET_VALID")
    if now > end:
        raise Rejected("ERR_EXPIRED")
    return True
```
