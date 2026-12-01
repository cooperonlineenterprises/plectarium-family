---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0010",
  "status": "accepted",
  "title": "Adopt descriptive reuse and responsibility-boundary engineering guidance",
  "created_at": "2026-10-06",
  "authority_source": "Current operator documentation-adoption request, bounded to local guidance and appropriate discoverability/instruction links.",
  "supersedes": null,
  "successor": null,
  "previous_status": "proposed",
  "accepted_at": "2026-10-06",
  "acceptance_evidence": [
    "EVD-0026"
  ],
  "review": "REV-0013"
}
---

## Problem and alternatives

The October 6 review identifies implementation reuse, operational components and domain-result handoffs with different ownership and adoption requirements. Leaving these distinctions only in a dated review makes future proposals harder to evaluate. Duplicating rules into every specialist risks drift and unapproved owner changes. A normative packet taxonomy would unnecessarily alter shared classes/contracts and consumer pins.

## Accepted local adoption

Maintain [reuse-and-boundary-guidelines](../../docs/development/reuse-and-boundary-guidelines.md) as local family engineering guidance. Route family contributors through AGENTS.md, START_HERE and README; workspace/root navigation links point to the same source. It describes roles, not new normative classes. Existing accepted family decisions and packet authority/change-control remain superior. Other repositories retain their own adoption and substantive contract authority.

Helper/module packaging does not establish domain outcome or operational authority. Components own coherent interfaces/lifecycles; capabilities own useful native domain results. Handoffs preserve responsibility transfer; import profiles are consumer-owned admission/transformation preserving original evidence. Evaluate actual reuse, native differences, optionality, versioning, security, failure, migration/rollback and net complexity before sharing. PWC is accepted component work; validator helpers, Genea/Verity and research adapters remain proposals.

## Retained gates and consequences

This additive decision changes no prior accepted record or packet/schema/identity/source-ownership contract. SDK/runtime/framework extraction still requires the existing three-implemented-capability and accepted-family-ADR gate. No mandatory runtime/control plane, lockstep release, new extraction, pilot, consumer cutover, sibling instruction adoption, approval or external authority is created. New normative meaning would require the existing architecture/security/owner process.

Owner: family engineering documentation; affected owners govern actual interfaces and migrations. Reconsider when implemented reuse, accumulated helper state/authority, stronger guarantees or measured packaging/security cost changes the boundary. Keep dated readiness and priorities in their owning records.
