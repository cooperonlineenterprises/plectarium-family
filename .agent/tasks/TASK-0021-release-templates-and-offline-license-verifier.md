---
{
  "schema_version": "harness.task.v1",
  "id": "TASK-0021",
  "title": "Author Phase 3 release templates, uniform archive/CLI contract and optional offline license verifier specification",
  "status": "completed",
  "previous_status": "review",
  "authority_basis": "The operator's December 3, 2026 Phase 3 instruction authorizes authoring the release templates, archive/CLI contract and optional Ed25519 offline license verifier specification and public test vectors in plectarium-family using cross-model delegation and independent review.",
  "owner": "plectarium-family",
  "created_at": "2026-12-03",
  "updated_at": "2026-12-03",
  "dependencies": [
    "TASK-0020"
  ],
  "supersedes": null,
  "closure_evidence": [
    "EVD-0030"
  ],
  "external_effects": "Local documentation, template, conformance fixture, work record and designated harness integrity refresh only during authoring; Git commit and push follow explicit operator sync direction.",
  "limitations": [
    "Hosted GitHub Actions execution, Windows runners, real compilers, real python-build-standalone archives, Homebrew tap installation and live signing/publication were not exercised; adopting owners must qualify first dry runs in their own repositories.",
    "Template B defers windows-x86_64 until a qualified native .exe launcher exists.",
    "No normative family packet byte, schema, consumer pin, real signing key, public namespace reservation, legal license selection or child-repository change was created."
  ]
}
---

## Scope

Implement the Phase 3 deliverables planned under [DEC-0014](../decisions/DEC-0014-cli-first-language-tiers-and-packaging.md) in `docs/development/packaging-and-release/` and adopt them locally under [DEC-0015](../decisions/DEC-0015-release-templates-archive-contract-and-license-verifier.md):

1. **Workstream A (assigned to Astra 6.2 `xhigh`):** Author [offline-license-verifier-spec.md](../../docs/development/packaging-and-release/offline-license-verifier-spec.md), deterministic public Ed25519 conformance vectors and zero-dependency + OpenSSL >= 3.0 runner under [license-verifier-vectors/](../../docs/development/packaging-and-release/license-verifier-vectors/README.md), and [archive-and-cli-contract.md](../../docs/development/packaging-and-release/archive-and-cli-contract.md).
2. **Workstream B (assigned to Fable 5.2 `xhigh`):** Author [README.md](../../docs/development/packaging-and-release/README.md), reusable GitHub Actions release templates (`template-a-compiled-release.yml`, `template-b-python-bundle-release.yml`), draft Homebrew formulas (`homebrew-formula-compiled.rb.tmpl`, `homebrew-formula-python.rb.tmpl`), digest-pinned OCI `Containerfile` templates (`Containerfile.compiled.tmpl`, `Containerfile.python.tmpl`), and portable POSIX offline verifier `verify-release-archive.sh`.
3. **Cross-review, remediation and closure:** Perform fresh read-only cross-model reviews (`REV-0015`: Astra reviewing Workstream B, Fable reviewing Workstream A), remediate all 30 findings (`REV15-A1`–`A16`, wrapper check, `REV15-F1`–`F14`), obtain independent `ready` recheck sign-offs on both workstreams, update [interface-language-and-packaging-guidelines.md](../../docs/development/interface-language-and-packaging-guidelines.md) and family routing files (`AGENTS.md`, `README.md`, `.agent/START_HERE.md`, `.agent/state/current.json`), and run the full family packet and harness validation sequence.

## Acceptance criteria

- All 100 license conformance vectors, 88 raw signature checks (pure Python + OpenSSL 4.1.0) and 14 strict point checks pass with exit `0`.
- Both workflow YAML templates parse cleanly with PyYAML, contain zero `${{ ... }}` interpolations inside `run:` blocks, and pass `bash -n` across all 46 `run:` blocks.
- `verify-release-archive.sh` passes `sh -n` and `dash -n` and passes positive and adversarial offline verification tests; both Homebrew formula templates pass `ruby -c`.
- Independent cross-model review and rechecks in [REV-0015](../reviews/REV-0015-release-templates-and-offline-license-verifier.md) verify all findings `CLOSED` with verdict `ready`.
- Read-only family packet validation (`validate-packet.py`) passes with zero packet byte changes, all relative Markdown links resolve, zero placeholder or secret-assignment matches appear, and designated harness refresh + read-only `validate.py --check` + `.agent/tests` pass under [EVD-0030](../evidence/EVD-0030-release-templates-and-offline-license-verifier.md).

## Closure

All 13 Phase 3 specifications, conformance fixtures and templates are saved under `docs/development/packaging-and-release/`, adopted locally under [DEC-0015](../decisions/DEC-0015-release-templates-archive-contract-and-license-verifier.md), independently cross-reviewed and rechecked `ready` under [REV-0015](../reviews/REV-0015-release-templates-and-offline-license-verifier.md), and verified under [EVD-0030](../evidence/EVD-0030-release-templates-and-offline-license-verifier.md). Normative family packet bytes and all retained external gates (`FQ-004`, `FQ-005`, `FQ-012`, `future-shared-sdk-policy.md` Deferred) remain intact.
