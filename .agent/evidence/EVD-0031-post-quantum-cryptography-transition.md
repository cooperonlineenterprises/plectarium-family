---
{
  "schema_version": "harness.evidence.v1",
  "id": "EVD-0031",
  "title": "Verify DEC-0016 ML-DSA-87 v2 license verifier conformance suite and CNSA 2.0 template updates",
  "task": "TASK-0022",
  "recorded_at": "2026-12-03",
  "result": "local_scope_verified",
  "subject_revision_or_fingerprint": "Family baseline bf1ea740e264f0994e78493109b0fcb767879369 plus DEC-0016 ML-DSA-87 v2 license verifier spec (f3a273613356), vectors.v2.json (3601ab4db58e), verify_vectors_v2.py (7e1d4ff94763), template-a (6653139824fa), template-b (2e1e7c37c13a), and updated family guidance/routing."
}
---

## Subject and pinned file digests

| Artifact | SHA-256 |
| --- | --- |
| [packaging-and-release/README.md](../../docs/development/packaging-and-release/README.md) | `1a89b8dda0cf6f2df09502263a31446627271b0b1b1e12e1f02730feb87d4591` |
| [offline-license-verifier-spec.md](../../docs/development/packaging-and-release/offline-license-verifier-spec.md) | `f3a2736133567928be2a4b0265e5e0497fb05e97316f645d0fe98ba832868710` |
| [license-verifier-vectors/README.md](../../docs/development/packaging-and-release/license-verifier-vectors/README.md) | `81a5542e3b8f2dd315b84ecd49fe9640398e71b5af03df55a8bcc46d0e6caad5` |
| [license-verifier-vectors/vectors.v2.json](../../docs/development/packaging-and-release/license-verifier-vectors/vectors.v2.json) | `3601ab4db58ecbe460cb601b7aa02137cf6d3ca757babb3be313176ac501d7a3` |
| [license-verifier-vectors/verify_vectors_v2.py](../../docs/development/packaging-and-release/license-verifier-vectors/verify_vectors_v2.py) | `7e1d4ff9476399d4d98ff6f74654a414f657a37ddbde69293cf53d5b76321a8a` |
| [templates/template-a-compiled-release.yml](../../docs/development/packaging-and-release/templates/template-a-compiled-release.yml) | `6653139824fa1e663b23a65ac2a373381b82aefa1e9b643089f9512d46025280` |
| [templates/template-b-python-bundle-release.yml](../../docs/development/packaging-and-release/templates/template-b-python-bundle-release.yml) | `2e1e7c37c13a45035e6b3f977b482929c1f55df45760333583e56598fa3e3d69` |

## Direct verification executed

- **ML-DSA-87 conformance runner (`verify_vectors_v2.py`):** Executed with Python 3.14.0 and OpenSSL 4.1.0: `86/86 v2 ML-DSA-87 license vectors passed; 23/23 raw ML-DSA-87 signature checks passed (OpenSSL FIPS 204).`
- **Cross-implementation verification:** Independently verified all 23 raw `ML-DSA-87` signature checks in `vectors.v2.json` using Python `cryptography 50.0.1` (`MLDSA87PublicKey.from_public_bytes(...).verify(..., context=...)`): `23/23` exact match. Also confirmed Swift `CryptoKit.MLDSA87` (macOS 26.6.2) verifies byte-for-byte against OpenSSL 4.1.0 with the same 22-byte SPKI OID header and FIPS 204 context string.
- **Release workflow syntax:** Parsed updated `template-a-compiled-release.yml` (12 jobs, 22 `run:` blocks) and `template-b-python-bundle-release.yml` (11 jobs, 24 `run:` blocks) with PyYAML, confirmed `0` expression interpolations in `run:` blocks, and confirmed `46/46` `bash -n` syntax checks pass.
- **Packet preservation & harness closure:** Read-only `validate-packet.py` passed (`0 errors, 0 warnings`) with `standalone-capability-family-packet-v1/` untouched, designated harness `refresh.py --refresh`, `validate.py --check`, and `.agent/tests` (15/15) passed.

## Limits

These checks validate local specification consistency, FIPS 204 `ML-DSA-87` vector interoperability across OpenSSL 4.1.0 / `cryptography 50.0.1` / Apple `CryptoKit`, workflow YAML/shell syntax, packet preservation, and harness integrity only. Rust and Go verifier crate sketches, hosted GitHub Actions runs, and real release signing roots remain for adopting owners to qualify separately.
