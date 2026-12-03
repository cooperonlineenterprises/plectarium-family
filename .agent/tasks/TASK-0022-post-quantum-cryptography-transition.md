---
{
  "schema_version": "harness.task.v1",
  "id": "TASK-0022",
  "title": "Upgrade family offline license verifier to ML-DSA-87 (FIPS 204) and align release templates with CNSA 2.0",
  "status": "completed",
  "previous_status": "review",
  "authority_basis": "The operator's December 3, 2026 directive authorizes remediating P0-P3 quantum-vulnerable cryptography across the codebase before Phase 4 without delegating to other models.",
  "owner": "plectarium-family",
  "created_at": "2026-12-03",
  "updated_at": "2026-12-03",
  "dependencies": [
    "TASK-0021"
  ],
  "supersedes": null,
  "closure_evidence": [
    "EVD-0031"
  ],
  "external_effects": "Local specification, conformance vector, release template, governance record, and designated harness integrity refresh; Git commit and push follow explicit operator direction.",
  "limitations": [
    "Verifies v2 ML-DSA-87 conformance vectors locally against OpenSSL 4.1.0 and Python cryptography 50.0.1; Rust and Go crate sketches remain for adopting owners to execute in their own repositories.",
    "Hosted GitHub Actions execution and live release signing/publication remain owner-gated and unexecuted.",
    "No normative family packet byte, schema, consumer pin, real signing key, public namespace reservation, or legal license selection was created."
  ]
}
---

## Completed deliverables

- Upgraded [offline-license-verifier-spec.md](../../docs/development/packaging-and-release/offline-license-verifier-spec.md) to `v2` (`ML-DSA-87`, NIST FIPS 204 / CNSA 2.0) and marked legacy `v1` (`Ed25519`) deprecated.
- Authored deterministic public test vectors [vectors.v2.json](../../docs/development/packaging-and-release/license-verifier-vectors/vectors.v2.json) (86 vectors, 23 explicit raw signature checks) and executable runner [verify_vectors_v2.py](../../docs/development/packaging-and-release/license-verifier-vectors/verify_vectors_v2.py).
- Hardened [template-a-compiled-release.yml](../../docs/development/packaging-and-release/templates/template-a-compiled-release.yml) and [template-b-python-bundle-release.yml](../../docs/development/packaging-and-release/templates/template-b-python-bundle-release.yml) for 40/64-hex Git commits, `--tlsv1.3` curl fetches, and CNSA 2.0 `FQ-005` signing guidance.
- Adopted [DEC-0016](../decisions/DEC-0016-post-quantum-cryptography-transition.md), recorded direct evidence in [EVD-0031](../evidence/EVD-0031-post-quantum-cryptography-transition.md), and updated family routing (`AGENTS.md`, `README.md`, `.agent/START_HERE.md`, `.agent/state/current.json`, `interface-language-and-packaging-guidelines.md`, `packaging-and-release/README.md`).
