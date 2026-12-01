---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0009",
  "status": "accepted",
  "previous_status": "proposed",
  "title": "Record trust-profile and licensing recommendations with retained external gates",
  "created_at": "2026-09-26",
  "authority_source": "Current operator architecture decision-pass request; bounded local design adoption only; explicit production, maintainer, host, legal and external gates retained.",
  "supersedes": null,
  "successor": null
}
---

## Problem and compared choices

Authentication of evidence, production observation and redistribution need
specific authority/evidence beyond a structural packet. Independence, secret
confinement, no downstream action and current production-denied defaults apply.

| Question | Credible options | Selected direction and principal tradeoff |
|---|---|---|
| FQ-005 signing | Digests everywhere; mandatory connected public signing; consumer-selected trust tiers | Trust tiers keep local unsigned results useful and permit authenticated organizational evidence, at the cost of key/trust-root lifecycle and policy qualification |
| FQ-006 production reads | Permanent prohibition; generic read-only approval; exact domain profiles after pilots | Exact bounded profiles preserve legitimate mature evidence use, with high enforcement/pilot cost; generic labels are ineligible |
| FQ-012 license | Apache-2.0; CC BY prose plus Apache code; retain restrictions | Recommend Apache-2.0 for owned packet/seeds with explicit exceptions, avoiding mixed-file bookkeeping; legal/IP and owner choice remain mandatory |

Detailed comparisons, primary sources, examples, assumptions and test cases are
in [family-options](../../docs/architecture/2026-09-26/family-options.md) FQ-005,
FQ-006 and FQ-012. No cryptography, license or rights conclusion follows from
agent agreement or a source document.

## Decision and adoption boundary

Accept this local decision record as the disposition of the design investigation
and reaffirm existing checksums/provenance, capability signing-policy ownership,
production-denied defaults and unselected licensing. The **recommendations
remain unadopted** where their named gate is missing:

- FQ-005 **Proposed**: consumer trust profiles; use standard portable signing
  tooling, independently provisioned roots and explicit absent/untrusted/invalid
  states. Required threat/security/provenance and actual CI/Octon evidence precede
  a family-wide policy; no signer or credential is provisioned.
- FQ-006 **Deferred for evidence**: prefer supplied sanitized snapshots, then
  exact least-privilege observation profiles only after domain threat models,
  enforced limits, an authorized pilot and domain/security acceptance.
- FQ-012 **External decision required**: Project Owner and qualified legal/IP
  reviewer choose outbound/contribution/generated-output terms after rights and
  provenance inventory. Existing redistribution posture remains unchanged.

This record changes no normative permission, evidence, production profile,
license file or downstream authority. A changed shared meaning requires the
family ADR/security process; no accepted prior record is superseded here.

## Examples, acceptance and next action

An unsigned local Titra bundle remains inspectable, while an organizational
consumer may refuse it for lack of admitted producer authentication. A valid
signature over stale evidence cannot confer freshness or correctness. Offline
verification needs a provisioned trust snapshot and explicit expiry/revocation
limits; a public log/network dependency cannot become mandatory local operation.

A supposedly read-only browser/SQL observation can have effects or leak data.
FB-05 requires scope-escape, credential/egress, query/load, cancellation and
recovery cases and a real authorized domain pilot before permitting that profile.
No production access is undertaken in this pass.

FB-10 requires per-source rights/notices and explicit owner/legal review before
any license change. A parent LICENSE cannot relicense unowned copied content.
Reconsider trust choices on offline/confidentiality or key-management evidence,
production direction on failed enforceability, and license recommendation on
rights/business constraints. Each exact gate and owner is retained in the
question register and family backlog.
