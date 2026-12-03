---
{
  "schema_version": "harness.task.v1",
  "id": "TASK-0020",
  "title": "Codify CLI-first interface, two-language core, and zero-runtime-setup packaging guidance",
  "status": "completed",
  "previous_status": "review",
  "authority_basis": "The operator's December 3, 2026 Phase 1 direction covers local family engineering guidance, its decision record, and family and workspace navigation.",
  "owner": "plectarium-family",
  "created_at": "2026-12-03",
  "updated_at": "2026-12-03",
  "dependencies": [],
  "supersedes": null,
  "closure_evidence": [
    "EVD-0029"
  ],
  "external_effects": "Local documentation, work records, navigation and designated harness integrity refresh only.",
  "limitations": [
    "Capability owners retain authority over implementation, migration and release. Existing family packet and consumer pins remain in force.",
    "No verifier specification, test vector, release template, signing root, license selection, public namespace reservation, commit or push was created.",
    "Pre-existing uncommitted TASK-0019/DEC-0013 work was preserved intact, including the pre-existing EVD-0028:17 identity-note digest discrepancy noted in EVD-0029."
  ]
}
---

## Scope

Record the family default of a deterministic CLI, structured JSON and a thin agent skill. For visual work, document CLI-generated artifacts and owner-protected human confirmation binding decision, scope, verdict and exact reviewed bytes, with an optional read-only one-shot review page bound to `127.0.0.1` whose nonce and listener expire on use, timeout or cancellation. A native GUI requires validated user demand and a separate decision.

Document, as release targets this task does not itself implement, the four language and packaging rules and a checklist for new capabilities in the [interface, language, and packaging guidelines](../../docs/development/interface-language-and-packaging-guidelines.md). Record local adoption under [DEC-0014](../decisions/DEC-0014-cli-first-language-tiers-and-packaging.md).

1. Target Rust for new compiled work, retain Go for Daedala, and target Python `>=3.12,<3.15` for the dynamic tier (with published `requires-python` matching qualified versions, exact build pins in lockfiles, and documented FQ-009 owner exceptions preserved).
2. Target zero-runtime-setup installations through self-contained native executables or self-contained Python bundles (with third-party rights inventory and notices), plus Homebrew and pinned OCI distribution.
3. Describe a common outer release archive (including complete `SHA256SUMS`, archive-level authentication when required, and third-party notices), baseline CLI discovery/diagnostics, and a planned optional Ed25519 offline license verifier with shared positive and negative test vectors.
4. Describe two planned reusable CI release pipelines, one for compiled binaries and one for bundled Python.

Route readers from the family README, repository and harness instructions, and the family home's `WORKSPACE.md`. Phase 1 ends at local documentation and verification: this task writes no verifier specification, test vector, release template, formula, image or binary. Capability adoption and implementation belong to the independent repositories.

## Acceptance criteria

- Verify each new relative link from its containing file. Confirm all four navigation entry points reach the maintained guideline.
- Obtain independent review of the guideline, decision and routing. Record findings and their disposition in REV-0014.
- Run the configured read-only packet validator and verify packet bytes and existing pins against the starting checkout. Verify preservation of the uncommitted DEC-0013, TASK-0019, EVD-0028 and Bozzetta identity changes, including their existing README and current-state wording.
- After source edits and review, run the designated harness refresh, the read-only harness check and the existing `.agent/tests` suite. Record results, limits and external effects in EVD-0029 before task closure.

## Closure

Scoped guideline, DEC-0014 decision record and family/workspace navigation saved, independently cross-reviewed and rechecked under [REV-0014](../reviews/REV-0014-cli-first-language-tiers-and-packaging.md), and verified under [EVD-0029](../evidence/EVD-0029-cli-first-language-tiers-and-packaging.md). Final designated integrity refresh, read-only validation and test suite outcomes are receipted project-locally after source freeze. No child-repository modification, release template, verifier specification, license selection, signing root, commit or push was created.
