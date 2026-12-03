---
{
  "schema_version": "harness.evidence.v1",
  "id": "EVD-0030",
  "title": "Verify Phase 3 release templates, archive/CLI contract and offline license verifier specification",
  "task": "TASK-0021",
  "recorded_at": "2026-12-03",
  "result": "local_scope_verified",
  "subject_revision_or_fingerprint": "Family baseline d6d062cecf65911cf6b5b7c4c8be42cf1f2a31ea plus 13 Phase 3 files under docs/development/packaging-and-release/ (README bd983bd6a170, contract ca445c4c80cd, verifier spec d07e9934b6c6, vectors 718bfc8401a5, template-a d30a49312a2e, template-b cfc99c91aa4e, archive verifier f676e9197eb3) and DEC-0015 / TASK-0021 / REV-0015 governance updates."
}
---

## Subject and pinned file digests

| Artifact | SHA-256 |
| --- | --- |
| [packaging-and-release/README.md](../../docs/development/packaging-and-release/README.md) | `bd983bd6a170f8d1cac440fbafbff95dd3f48153fbf1275d9e4bdf01ab55d449` |
| [archive-and-cli-contract.md](../../docs/development/packaging-and-release/archive-and-cli-contract.md) | `ca445c4c80cdffaa0dcf13d77df4573395d2aa20d6adf2737726e3cc17f07950` |
| [offline-license-verifier-spec.md](../../docs/development/packaging-and-release/offline-license-verifier-spec.md) | `d07e9934b6c648a65b0a1bf605e2f10aeba282d633b0248dd846752d7d5e3f59` |
| [license-verifier-vectors/README.md](../../docs/development/packaging-and-release/license-verifier-vectors/README.md) | `660feb71e4fdf1da76e46d8b19663a803e7449711a83d16de76ea2cd158a5be6` |
| [license-verifier-vectors/vectors.v1.json](../../docs/development/packaging-and-release/license-verifier-vectors/vectors.v1.json) | `718bfc8401a5a738349a83df1f0e0f57fd7c8686c8d4c768ae75f6af8f8ae5cb` |
| [license-verifier-vectors/verify_vectors.py](../../docs/development/packaging-and-release/license-verifier-vectors/verify_vectors.py) | `2b62f2aaf243c5ff46c04a8e231b3244b260d43c9bba0d5fd6fe0b376e3c3e99` |
| [templates/template-a-compiled-release.yml](../../docs/development/packaging-and-release/templates/template-a-compiled-release.yml) | `d30a49312a2e3df659f443d812d4157b1bb7c3056d4fceefb4e3ed49045f04f4` |
| [templates/template-b-python-bundle-release.yml](../../docs/development/packaging-and-release/templates/template-b-python-bundle-release.yml) | `cfc99c91aa4e1502d9ac523801586a8f93c191c52bd160ce56d47e433f5cacf0` |
| [templates/homebrew-formula-compiled.rb.tmpl](../../docs/development/packaging-and-release/templates/homebrew-formula-compiled.rb.tmpl) | `d0b041163325aee71b76e590374545a9341fb1c21e25a726b2f61bddf8fbe605` |
| [templates/homebrew-formula-python.rb.tmpl](../../docs/development/packaging-and-release/templates/homebrew-formula-python.rb.tmpl) | `6b03c8acc4c095605e8ee8609db920ef177e8ef79af629334120b8ce06ede0aa` |
| [templates/Containerfile.compiled.tmpl](../../docs/development/packaging-and-release/templates/Containerfile.compiled.tmpl) | `dfd06b2eeda5b6ccfbce3695ef064ac93da19787f62bd55dffb317c036192c06` |
| [templates/Containerfile.python.tmpl](../../docs/development/packaging-and-release/templates/Containerfile.python.tmpl) | `60a8c535dc978af973b5a85311de1ba61ec57a258ad8b3e98843a9f52ec0c456` |
| [templates/verify-release-archive.sh](../../docs/development/packaging-and-release/templates/verify-release-archive.sh) | `f676e9197eb30e6ddc6c9974fec9679ed20ef568f833c464a105c2b9bc48f691` |

Adopted locally alongside [DEC-0015](../decisions/DEC-0015-release-templates-archive-contract-and-license-verifier.md), [TASK-0021](../tasks/TASK-0021-release-templates-and-offline-license-verifier.md), [REV-0015](../reviews/REV-0015-release-templates-and-offline-license-verifier.md), updated [interface-language-and-packaging-guidelines.md](../../docs/development/interface-language-and-packaging-guidelines.md), and family routing (`AGENTS.md`, `README.md`, `.agent/START_HERE.md`, `.agent/state/current.json`).

## Direct verification executed

- **Independent cross-model review and rechecks ([REV-0015](../reviews/REV-0015-release-templates-and-offline-license-verifier.md)):** Astra 6.2 (`xhigh`) reviewed Workstream B (`REV15-A1`–`A16` + wrapper check) and Fable 5.2 (`xhigh`) reviewed Workstream A (`REV15-F1`–`F14`). After remediation, both independent rechecks returned **`ready`** with all findings `CLOSED`.
- **Offline license verifier conformance suite:** Ran `python3 -I -B docs/development/packaging-and-release/license-verifier-vectors/verify_vectors.py` and `--openssl` (Python 3.14.0, OpenSSL 4.1.0): `100/100 license vectors passed; 88 raw signature checks (pure Python + OpenSSL); 14/14 strict point decoding checks passed.`
- **Workflow templates & shell syntax:** Parsed both YAML workflows with PyYAML 6.0.3 (`template-a`: 12 jobs, 22 `run:` blocks; `template-b`: 11 jobs, 24 `run:` blocks), confirmed `0` `${{ ... }}` interpolations inside `run:` blocks, confirmed `46/46` `run:` blocks pass `bash -n`, and confirmed `verify-release-archive.sh` passes `sh -n` and `dash -n`.
- **Offline archive verifier & Homebrew formulas:** Exercised positive and adversarial fixtures against `verify-release-archive.sh` (family manifest + `permission-set.v0`, ecosystem manifest + disclaimer, wrapper directory naming, `.cmd` rejection, invalid-option stderr, Unicode case-fold/NFD/NFC collisions, post-smoke tree/hardlink/set-id rechecks) and verified both rendered Homebrew formulas pass `ruby -c`.
- **Guardrails & links:** Confirmed `0` unresolved placeholder (double-brace uppercase tokens) matches, `0` secret-assignment matches, and `0` broken relative Markdown links across all Phase 3 and updated family routing documents.
- **Packet preservation & harness closure:** Read-only `standalone-capability-family-packet-v1/scripts/validate-packet.py` passed with zero modifications to `standalone-capability-family-packet-v1/`. Post-freeze designated harness refresh (`refresh.py --refresh`), read-only `validate.py --check`, and `.agent/tests` suite results are receipted without recursive fingerprints in `projects/plectarium-family/local/dec-0015-phase3-2026-12-03/closure-receipt.json`.

## Limits

These checks establish local specification consistency, cryptographic vector accuracy, template syntax/logic verification under local stand-ins, packet preservation and harness integrity only. They do not exercise hosted GitHub Actions runs, Windows runners, real Rust/Go compilers or `python-build-standalone` downloads, real Homebrew `brew install`, real signing keys or live registry/release publication. All external gates (`FQ-004`, `FQ-005`, `FQ-012`, `future-shared-sdk-policy.md` Deferred) remain closed and under their named owners.
