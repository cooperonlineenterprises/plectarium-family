---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0007",
  "status": "accepted",
  "previous_status": "proposed",
  "title": "Retain independent contracts and adopt evidence-led evolution criteria",
  "created_at": "2026-09-26",
  "authority_source": "Current operator architecture decision-pass request; bounded local design adoption only; explicit production, maintainer, host, legal and external gates retained.",
  "supersedes": null,
  "successor": null
}
---

## Problem, constraints and comparison

The family needs reliable composition while real producer schemas, evidence models
and implementations still differ. Independence, producer ownership, exact identity,
truthful completion and the existing no-promotion gate are eligibility requirements.

| Eligible approach | Value | Cost / reason for selection |
|---|---|---|
| Preserve pinned v0 profiles indefinitely with ad hoc imports | Maximum local freedom and minimal common governance | Ongoing untested compatibility and avoidable integration drift; viable interim only |
| Narrow envelope plus producer-owned payloads, qualified consumer imports, material-change freshness and explicit stabilization evidence | Preserves domain meaning and independently releasable engines; tests actual common needs | Requires compatibility/profile ownership; selected as the target direction |
| Stabilize only after every specialist matures | Broadest possible domain sample | Unnecessary coupling of useful shared contracts to unrelated product schedules |

A universal UCA-shaped result or document-only v1 promotion is ineligible under
family invariants and DEC-0002. Detailed field, freshness and completion options,
examples and evidence are in [family-options](../../docs/architecture/2026-09-26/family-options.md)
FQ-001, FQ-002, FQ-007, FQ-008 and A06.

## Adopted scope

Reaffirm ADR-001..004, ADR-006, ADR-009..013 and the continuing no-promotion scope
of DEC-0002..0004. Retain the five completion meanings with independently
versioned domain detail. Adopt the qualification and material-change assessment
plans as bounded local design guidance. Preserve original producer bytes,
fully qualified schema coordinates, explicit consumer transformations and
independent producer/family/suite release lifecycles. No universal TTL.

FQ-001/002 remain **Deferred for evidence** for stabilization. FQ-007 is
**Provisional** for the assessment design, pending real release-assurance reuse
experiments. FQ-008 is **Accepted** for the retained five-state design; any new
common extension remains evidence-gated. A06's no-extraction rule is reaffirmed.
No schema field, shared enum, family ID, permission meaning, pin or shared runtime
is changed. This additive decision does not supersede accepted intent.

## Evidence, assumptions and acceptance

Use production Verity/Titra/Ortha manifest integrations for FQ-001; two non-UCA
bundles and an aggregator for FQ-002; three implemented completion models for
extension stabilization; real domain reuse policies/aggregation for FQ-007.
Neither packet similarity nor this review satisfies those gates. See source
fingerprints and primary-source claims in family-sources.json.

Acceptance examples include a Titra denied test remaining partial through an
Ortha import and a new advisory snapshot invalidating Genea evidence despite
unchanged source. Changed schema/profile/subject, missing provenance, unknown
domain detail and conflicting conclusions must remain visible and must not be
coerced into compatibility. Suite job completion stays separate.

## Ownership, consequences and follow-up

Family Architecture/Evidence Leads own shared evolution; producer maintainers
own native contracts and the consumer owns import/reuse policy. The cost is
explicit profiles and migration tests rather than a synchronized engine release.
Work packages FB-02, FB-03, FB-06, FB-08 and FB-09 in the owning backlog specify
implementation, production receipts, approval and completion criteria.

Reconsider when real integrations demonstrate semantic loss or a smaller common
contract with lower lifetime cost. SDK extraction additionally needs three real
implementations, non-Octon consumption, independent version/owner, migrations,
measured total-complexity reduction and the accepted family ADR. Reversal or
material change requires a successor; existing historical bytes stay preserved.
