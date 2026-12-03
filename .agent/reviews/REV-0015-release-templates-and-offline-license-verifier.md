---
{
  "schema_version": "harness.review.v1",
  "id": "REV-0015",
  "title": "Independent cross-model review of Phase 3 release templates, archive/CLI contract and offline license verifier",
  "task": "TASK-0021",
  "review_mode": "fresh_independent_cross_model_technical_review",
  "status": "closed",
  "recorded_at": "2026-12-03",
  "subject_sha256": "bd983bd6a170f8d1cac440fbafbff95dd3f48153fbf1275d9e4bdf01ab55d449"
}
---

## Scope and independence

Two fresh read-only cross-model reviewers audited the Phase 3 deliverables on family baseline `d6d062cecf65911cf6b5b7c4c8be42cf1f2a31ea`:

- **Part A — Astra 6.2 (`gpt-6.2-astra`, `xhigh`)** reviewed Fable-authored Workstream B (`README.md`, `template-a-compiled-release.yml`, `template-b-python-bundle-release.yml`, `homebrew-formula-compiled.rb.tmpl`, `homebrew-formula-python.rb.tmpl`, `Containerfile.compiled.tmpl`, `Containerfile.python.tmpl`, `verify-release-archive.sh`) for CI/shell/container security, archive-contract fidelity and gate preservation.
- **Part B — Fable 5.2 (`claude-fable-5-2`, `xhigh`)** reviewed Astra-authored Workstream A (`offline-license-verifier-spec.md`, `license-verifier-vectors/README.md`, `license-verifier-vectors/vectors.v1.json`, `license-verifier-vectors/verify_vectors.py`, `archive-and-cli-contract.md`) for cryptographic vector coverage, three-tier implementability, parser strictness and cross-document alignment.

Technical review is verification evidence, not affected-owner approval for any child repository adoption, hosted release, license selection or signing root.

## Part A findings and verified dispositions (Workstream B)

| ID | Severity | Finding summary | Disposition |
| --- | --- | --- | --- |
| `REV15-A1` | High | OCI image jobs could run or push before signing succeeded; signing accepted empty key refs or unverified outputs. | **CLOSED.** Ordered `oci-image`, `oci-push`, `oci-index` and `publish` after `sign`; required non-empty `SIGNING_KEY_REF`, `RELEASE-IDENTITY.txt` and `sign_verify_command` with two negative controls (altered commit and altered `ARCHIVES.sha256`). |
| `REV15-A2` | High | `github.event.pull_request == null` matched non-release events (`issue_comment`); tag-to-commit equality was unverified on signing-only runs or with `gh release create --verify-tag` alone. | **CLOSED.** Added `release-gate` positive allowlist (`workflow_dispatch`, tag push, `release`; never PR) and required remote peeled tag SHA (`git ls-remote`) to equal `SOURCE_COMMIT` on every signing, push and release run. |
| `REV15-A3` | High | Template B merged `archive-*` wildcards; Template A used one aggregate artifact instead of per-platform artifacts. | **CLOSED.** Eliminated all wildcard/merge downloads; both templates upload and download per-platform `archive-<platform>` artifacts, require one regular file per platform and verify digests against per-platform receipts before assembling `release-archives`. |
| `REV15-A4` | High | Template B interpreter/native archive inspection accepted duplicate `./` or directory entries and skipped `terminfo` before collision/link checks. | **CLOSED.** Inspects typed tar headers before execution, tracks `seen_root` and rejects all duplicate members (including directories and `./`), validates collisions and link targets across all members prior to `terminfo` emission skip, and writes regular files exclusively. |
| `REV15-A5` | High | Assembly followed links (`cp -RL`), newline-split filenames and pruned paths before checking `runtime/` for symlinks. | **CLOSED.** Removed `cp -RL` and link dereferencing; uses NUL-delimited deterministic Python archive writing; scans `runtime/` for symlinks both before and after pruning and rejects symlinks in `remove()`. |
| `REV15-A6` | High | Verifier masked `tar`/`find` exit codes, folded only ASCII case aliases and lacked pre-extraction set-equality and `--dir` root hygiene. | **CLOSED.** Preserves `tar` and `find` exit codes; validates typed tar members and compares pre-extraction file set to `SHA256SUMS`; adds Unicode NFD/NFC + `casefold()` collision detection via `python3 -I -B`; checks symlinked `--dir`, hardlinks and set-id dirs. |
| `REV15-A7` | High | Template B enabled nonconforming Windows `.cmd` by default and verifier accepted `--allow-cmd-launcher` or `.cmd`-suffixed `--tool`. | **CLOSED.** Removed Windows from Template B defaults, rejected `windows-x86_64` at preflight, removed `--allow-cmd-launcher`, rejected `.cmd`/`.bat`/`.ps1`/`.exe` in `--tool` and rejected `.cmd`/`.bat`/`.ps1` in `bin/`. |
| `REV15-A8` | High | Verifier under-enforced `--version --json`, 6-field `doctor --json`, full `standalone-capability-manifest.v0` + `permission-set.v0`, ecosystem disclaimer, single captured `discover --json` equality and invalid-option stderr. | **CLOSED.** Implemented all five baseline probes, full closed family manifest + `permission-set.v0` + boolean `planning_required` checks, ecosystem verbatim disclaimer check, single captured canonical `discover --json` comparison and non-empty stderr assertion on exit `2`. |
| `REV15-A9` | Medium | Post-smoke check trusted writable `SHA256SUMS` and omitted post-run hardlink/set-id checks. | **CLOSED.** Saves `SHA256SUMS` outside payload before `--run-cli`, compares bytes, tree entries, types, modes, hardlink counts and set-id bits post-smoke and re-verifies all digests against the external copy. |
| `REV15-A10` | Medium | Offline claim conflated stripped-PATH smoke tests with network-denied runs; linkage audits borrowed unrelated executable rpaths and skipped Windows PE imports/delay-imports. | **CLOSED.** Tracked `network_denied_verification` (`all`/`partial`/`none`) with `require_network_denied_verify`; built per-executable Mach-O/ELF reachability graphs in Template B; added PE32/PE32+ import and delay-import directory OS-DLL audit in Template A. |
| `REV15-A11` | Medium | Shell list inputs underwent unquoted word splitting / flag injection. | **CLOSED.** Per-item allowlist validation and controlled array expansion across all 46 `run:` blocks (`0` `${{ }}` expressions in `run:`, `46/46` pass `bash -n`). |
| `REV15-A12` | Medium | Template pin could omit executing workflow or fall back to caller's `GITHUB_WORKFLOW_REF`. | **CLOSED.** Required executing workflow record in `TEMPLATES.sha256` (`workflow_path`) and failed closed on `GITHUB_ACTIONS=true` when `job.workflow_file_path` is absent (removed `GITHUB_WORKFLOW_REF` fallback). |
| `REV15-A13` | Medium | Skill drift check ran only on the first matrix platform. | **CLOSED.** Runs on every shipped platform and requires a passing drift receipt for every planned platform. |
| `REV15-A14` | Medium | README `--ignore-missing` did not bind the selected archive; Containerfiles did not read `ARCHIVES.sha256`. | **CLOSED.** README enforces exact single-record `ARCHIVES.sha256` match; both Containerfiles copy `ARCHIVES.sha256` and verify exact single-line match for `<tool>-<version>-<platform>.tar.gz` == `ARCHIVE_SHA256` == actual archive bytes. |
| `REV15-A15` | Medium | Homebrew formulas skipped inner `SHA256SUMS`, pruned `.brew_home` unconditionally, skipped directory/root set-id checks and advised stripping required native tools. | **CLOSED.** Added inline Ruby two-way `SHA256SUMS` check in `def install` checking `File.lstat(".")` and all child dirs for set-id bits, gating `.brew_home` pruning strictly on `ENV["HOME"]`, and preserving self-contained standalone archives. |
| `REV15-A16` | Low | `license_spdx` allowed compound or arbitrary strings on formula or OCI-only runs. | **CLOSED.** Enforced canonical single-SPDX allowlist (plus `LicenseRef-<id>`) across every non-empty `license_spdx` (both formula and OCI) while preserving the empty slot and documenting Homebrew Ruby DSL for compound terms. |
| `REV15-A17` | Medium (recheck) | Verifier accepted an arbitrary single wrapper directory name (`unrelated-wrapper/`). | **CLOSED.** Enforced `<tool>-<version>-<platform>` wrapper directory naming in `check_manifest`. |

## Part B findings and verified dispositions (Workstream A)

| ID | Severity | Finding summary | Disposition |
| --- | --- | --- | --- |
| `REV15-F1` | High | No license vector isolated strict-point rules against an equation-satisfying signature. | **CLOSED.** Added three deterministic RFC 8032 equation-satisfying strict-point vectors (`identity_public_key_equation_valid`, `identity_r_equation_valid`, `mixed_order_public_key_equation_valid` with `openssl_valid: true` and `valid: false` / `ERR_INVALID_SIGNATURE`), added `4L`/`8L`/`2L` mixed-order `point_checks`, added `openssl_valid` support and pre-hash rejection checks in `verify_vectors.py`. |
| `REV15-F2` | Medium | `-0` was unpinned between Step 3 and Step 5 across language tiers. | **CLOSED.** Pinned `0` as the sole valid v1 JSON number token at Step 3 (`ERR_MALFORMED_ENVELOPE`), added `parse_int` guard to `verify_vectors.py` and added `negative_zero_clock_skew` vector. |
| `REV15-F3` | Medium | Strict-parsing rules lacked discriminating vectors (BOM, size limit, pretty outer, trailing data, surrogates, raw `0xFF`, wrong case, escaped duplicates, `<`/`>` HTML escaping). | **CLOSED.** Added all 10 discriminating strict-parsing vectors to `vectors.v1.json`. |
| `REV15-F4` | Medium | Only 3 step precedences were pinned by vectors. | **CLOSED.** Added 8 two-fault vectors covering every adjacent pair from Step 2/3 through Step 10/11. |
| `REV15-F5` | Medium | Field-rule boundaries lacked vectors (64/65-char IDs, 32/33 entitlements, extra `offline_validity` key, prefix entitlement, timestamp boundaries/leap day/issuance order). | **CLOSED.** Added all 15 field-boundary vectors to `vectors.v1.json`. |
| `REV15-F6` | Medium | PyNaCl qualification lacked an actionable version floor, behavioral self-check and `UnavailableError` handling. | **CLOSED.** Specified PyNaCl `>= 1.6.2` bundled libsodium (or patched system libsodium), mandatory startup self-check rejecting `mixed_order` (`9599…99`), and `UnavailableError` fail-closed mapping. |
| `REV15-F7` | Medium | Contract did not explain why script launchers (`.cmd`/`.bat`/`.ps1`) fail direct argv. | **CLOSED.** Added explicit rule and rationale in `archive-and-cli-contract.md` alongside Template B removal of `.cmd`. |
| `REV15-F8` | Medium | Contract did not explicitly require `status: "ok"` on clean-host qualification or align all five baseline probes with verifier checks. | **CLOSED.** Required `status: "ok"` (exit `0`), exact 6 fields, ordered unique `checks`, `--version --json`, single captured `discover --json` equality and invalid-option exit `2` probe. |
| `REV15-F9` | Low | Discovery disclaimer verbatim rule was implicit. | **CLOSED.** Required verbatim disclaimer in family `limitations` and ecosystem owner-declared metadata, enforced by `verify-release-archive.sh`. |
| `REV15-F10` | Low | Closed top-level layout, single-wrapper grammar, tool-name regex and pathname/mode rules were omitted from contract text. | **CLOSED.** Documented all four explicitly in `archive-and-cli-contract.md`. |
| `REV15-F11` | Low | `{"ecosystem":"plectarium"}` could read as normative or namespace-reserving. | **CLOSED.** Clarified illustrative owner-assigned namespace values and FQ-004 non-reservation. |
| `REV15-F12` | Low | Needed explicit 64-char ID cap note, whole-second UTC truncation rule, named `VerifyingKey::verify_strict` and versioned library links. | **CLOSED.** Added all four precisions and pinned crate/package versions in `offline-license-verifier-spec.md`. |
| `REV15-F13` | Low | Vector runner ignored unknown keys and did not pin exact totals; README needed OpenSSL `>= 3.0` / LibreSSL note. | **CLOSED.** Added closed key-set validation and pinned `(100, 88, 14)` totals in `verify_vectors.py`; updated vector README. |
| `REV15-F14` | Low | Guideline still stated spec/vectors/templates were unwritten and Phase 3 governance records were absent prior to closure. | **CLOSED.** Updated `interface-language-and-packaging-guidelines.md`, authored `DEC-0015`, `TASK-0021`, `REV-0015` and `EVD-0030`, updated routing and ran designated refresh/validation. |

## Independent rechecks

- **Workstream A recheck (Fable 5.2 `xhigh`):** Verdict **`ready`** — confirmed `REV15-F1`–`REV15-F13` `CLOSED` with zero regressions, `100/100` license vectors, `88` raw signature checks (pure Python + OpenSSL 4.1.0), `14/14` strict point checks, `32/32` seeded faults detected and `70/70` unmodified signatures reproduced from public seeds.
- **Workstream B rechecks (Astra 6.2 `xhigh`, v2 + v3 closure pass):** Verdict **`ready`** — confirmed all 16 findings (`REV15-A1`–`A16`) plus the wrapper-name check `CLOSED` at final file digests (`template-a` `d30a49312a2e`, `template-b` `cfc99c91aa4e`, `verify-release-archive.sh` `f676e9197eb3`, `homebrew-formula-compiled.rb.tmpl` `d0b041163325`, `homebrew-formula-python.rb.tmpl` `6b03c8acc4c0`, `Containerfile.compiled.tmpl` `dfd06b2eeda5`, `Containerfile.python.tmpl` `60a8c535dc97`, `README.md` `bd983bd6a170`).

Neither reviewer modified repository files, ran `refresh.py`, or committed/pushed changes during review or recheck.
