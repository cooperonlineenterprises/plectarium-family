---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0016",
  "title": "Adopt post-quantum cryptographic transition guidance (ML-DSA-87, ML-KEM, AES-256) and supersede offline license verifier v1",
  "status": "accepted",
  "previous_status": "proposed",
  "created_at": "2026-12-03",
  "authority_source": "Project owner December 3, 2026 directive to remediate quantum-vulnerable cryptography (RSA, ECC, DH, SHA-1, MD5, AES-128) across P0-P3 before Phase 4 in alignment with NSA CNSA 2.0 immediate post-quantum transition guidance (Article 4662430); bounded to local family engineering templates, specifications and public test fixtures with all packet and external gates retained.",
  "supersedes": null,
  "successor": null
}
---

## Problem and alternatives

[DEC-0015](DEC-0015-release-templates-archive-contract-and-license-verifier.md) specified `plectarium.offline-license.v1` using classical `Ed25519` (ECC), which is vulnerable to Shor's algorithm and incompatible with NSA CNSA 2.0 immediate post-quantum transition guidance (`ML-KEM`, `ML-DSA-87`, `SLH-DSA`/`LMS`, `AES-256`, `SHA-384`/`SHA-512`). Because no capability repository has implemented the offline license seam yet, upgrading the family specification and conformance vectors before Phase 4 avoids deploying classical ECC trust roots into new offline binaries.

| Alternative | Benefit | Cost / selection |
|---|---|---|
| Retain classical `Ed25519` v1 as the active offline license verifier | Smaller 64-byte signatures | Leaves distributed offline binaries anchored on quantum-vulnerable ECC public keys; rejected |
| Adopt hybrid `Ed25519 + ML-DSA-87` composite envelopes | Backwards compatibility with legacy verifiers | Adds unnecessary classical curve complexity and non-strictness surface when zero consumers have deployed v1; rejected |
| Adopt pure **NIST FIPS 204 `ML-DSA-87`** (`plectarium.offline-license.v2`) with explicit `"algorithm"` agility, harden release templates (`--tlsv1.3`, 40/64-hex Git SHA support, CNSA 2.0 `FQ-005` signing guidance), and archive v1 as deprecated | Immediate CNSA 2.0 compliance, SUF-CMA resistance, and zero deployed-key migration debt | Larger 4,627-byte signatures (comfortably within the 16,384-byte envelope limit); selected |

## Accepted local adoption

1. **Offline license verifier v2 (`ML-DSA-87`):** [offline-license-verifier-spec.md](../../docs/development/packaging-and-release/offline-license-verifier-spec.md) is upgraded to `plectarium.offline-license.v2` using pure NIST FIPS 204 **`ML-DSA-87`** (`2,592`-byte public key, `4,627`-byte signature, 29-byte FIPS 204 context string `plectarium.offline-license.v2`, explicit `"algorithm": "ML-DSA-87"` envelope and signed payload fields, and 14-step deterministic error precedence). Legacy classical `Ed25519` v1 fixtures remain archived in `license-verifier-vectors/` strictly for historical `EVD-0030` traceability and must not be adopted for new code.
2. **Public conformance vectors v2:** [vectors.v2.json](../../docs/development/packaging-and-release/license-verifier-vectors/vectors.v2.json) and [verify_vectors_v2.py](../../docs/development/packaging-and-release/license-verifier-vectors/verify_vectors_v2.py) provide 86 deterministic `ML-DSA-87` license vectors and 23 raw signature checks verified against OpenSSL 4.1.0 and cross-verified with `cryptography 50.0.1`.
3. **Release template and transport alignment:** [template-a-compiled-release.yml](../../docs/development/packaging-and-release/templates/template-a-compiled-release.yml) and [template-b-python-bundle-release.yml](../../docs/development/packaging-and-release/templates/template-b-python-bundle-release.yml) accept both 40-hex SHA-1 and 64-hex SHA-256 Git commit SHAs for `templates_source_commit`, `template-b` enforces `--tlsv1.3` on input fetches, and both templates direct owners opening `FQ-005` to target `ML-DSA-87`, `SLH-DSA`, or `LMS`/`XMSS` rather than relying solely on classical ECC/RSA.
4. **Retained gates:** Zero bytes, schemas, or pins of `standalone-capability-family-packet-v1/` are altered. `future-shared-sdk-policy.md` stays **Deferred**. `FQ-004`, `FQ-005`, and `FQ-012` remain closed under their named owners.
