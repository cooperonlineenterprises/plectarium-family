---
{
  "schema_version": "harness.review.v1",
  "id": "REV-0014",
  "title": "Independent cross-model review of DEC-0014 interface, language and packaging guidance",
  "task": "TASK-0020",
  "review_mode": "fresh_independent_cross_model_technical_review",
  "status": "closed",
  "recorded_at": "2026-12-03",
  "subject_sha256": "c08627994e8f0656121d0fd6c0170576030c6f6b4b45b680953b317762808c8b"
}
---

## Scope and independence

Two fresh read-only cross-model reviewers executed the repository `change-review` workflow over the Phase 1 documentation set on family baseline `10c39767c15c9b952d25f4008c1dac7556a7f647` plus uncommitted `TASK-0019` records:

- **Astra 6.2 (`gpt-6.2-astra`, `xhigh`)** reviewed Fable-authored [interface-language-and-packaging-guidelines.md](../../docs/development/interface-language-and-packaging-guidelines.md) and [DEC-0014](../decisions/DEC-0014-cli-first-language-tiers-and-packaging.md) for constitutional fidelity, security and packaging edge cases, schema validity and factual accuracy.
- **Fable 5.2 (`claude-fable-5-2`, `xhigh`)** reviewed Astra-authored [TASK-0020](../tasks/TASK-0020-cli-first-language-tiers-and-packaging.md), [AGENTS.md](../../AGENTS.md), [README.md](../../README.md), [START_HERE.md](../START_HERE.md), [current.json](../state/current.json) and root `WORKSPACE.md` for consistency, authority qualifiers, strict JSON, links and preservation of unrelated uncommitted `DEC-0013`/`TASK-0019` work.

Technical review is verification evidence, not affected-owner approval for any child repository migration, license, signing root or release.

## Findings and verified dispositions

| ID | Severity | Finding summary | Disposition |
| --- | --- | --- | --- |
| `REV14-A1` | High | Digest check alone cannot prove human approval authority or bind scope/verdict; loopback view lifecycle and Tavola host-refusal control needed explicit bounds. | **CLOSED.** Required owner-protected confirmation path binding decision, scope, verdict and exact bytes; constrained `127.0.0.1` view to read-only single proof with expiring nonce/listener; carried Tavola host-refusal control into port qualification. |
| `REV14-A2` | High | Binary-only signing left `manifest.json`, `SKILL.md`, modules and helpers unauthenticated; archive layout omitted private runtime payloads. | **CLOSED.** Separated public entries from optional `lib/` or `runtime/` payloads; covered every other shipped file in `SHA256SUMS`; required independently trusted archive-digest or complete-inventory authentication when required, retaining FQ-005 for capability results. |
| `REV14-A3` | Medium | Literal static-binary wording lacked a supported macOS implementation (Apple QA1118). | **CLOSED.** Changed to signed, self-contained native executables using only supported OS libraries with no separately installed runtime (full static linkage where target OS supports it). |
| `REV14-A4` | Medium | Day-one checklist and DEC-0014 summary excluded FQ-009 documented owner exceptions permitted in Rule 1. | **CLOSED.** Aligned Rule 1, day-one checklist, DEC-0014 and TASK-0020 to accept either a preferred tier or a documented FQ-009 owner exception. |
| `REV14-A5` | Medium | Archive `LICENSE` slot omitted third-party redistribution notices required by DEC-0009 for bundled runtimes, wheels and tools (e.g. Poppler). | **CLOSED.** Added `THIRD_PARTY_NOTICES/` alongside `LICENSE` and gated third-party bundling on a completed per-source rights inventory and notices under DEC-0009 (FQ-012). |
| `REV14-A6` | Medium | Planned Ed25519 offline license seam lacked issuer trust-root, product/entitlement scope, offline validity limits and negative test vectors. | **CLOSED.** Labeled planned and optional throughout; required exact signed payload, product scope, independently provisioned issuer root, offline validity limits and wrong-issuer, wrong-product, expired/invalid and altered-payload negative vectors. |
| `REV14-A7` | Medium | Python checklist risked advertising `>=3.12,<3.15` ahead of qualification (e.g. Titra `cp314` wheel). | **CLOSED.** Framed `>=3.12,<3.15` as the engineering target and required published `requires-python` to match only qualified versions, with exact pins in release lockfiles/bundles. |
| `REV14-F1` | Low | `TASK-0020` scope bullets read as deliverables implemented by Phase 1 rather than documented targets. | **CLOSED.** Reframed Rules 1–4 as documented targets not implemented by this task and explicitly excluded writing any verifier specification, vector, template, formula, image or binary. |
| `REV14-F2` | Low | `START_HERE.md` and `current.json` lacked per-entry DEC-0014 authority qualifiers and a matching limitation entry. | **CLOSED.** Added `(local family engineering guidance; grants no authority)` in `START_HERE.md`, owner-decision scoping in `current.json`, and a matching DEC-0014 limitation item. |
| `REV14-O1` | Info (pre-existing) | `EVD-0028:17` records a stale pre-TASK-0020 hash (`89c870db…`) for `BOZZETTA_IDENTITY.md` vs. the 2026-12-02 `TASK-0019` manifest (`b3cc0cc6…`). | **Preserved untouched** per TASK-0020 preservation scope; recorded in `EVD-0029` for the TASK-0019 owner/operator. |

## Independent recheck

A fresh read-only Astra 6.2 (`xhigh`) recheck inspected the remediated files at their pinned digests (`a3b8da43…` for the guideline, `335430aa…` for `DEC-0014`, `57cb3e6a…` for `TASK-0020`, `8103c8fc…` for `START_HERE.md`, `f4665418…` for `current.json`), confirmed all nine findings `CLOSED`, and noted one remaining minor wording ambiguity on `SHA256SUMS` self-exclusion. The coordinator applied that one-line clarification in the guideline (producing final digest `c08627994e8f0656121d0fd6c0170576030c6f6b4b45b680953b317762808c8b`) and completed closure edits prior to designated refresh and read-only validation.

Neither reviewer modified files, executed sibling product code, ran `refresh.py`, or committed/pushed changes.
