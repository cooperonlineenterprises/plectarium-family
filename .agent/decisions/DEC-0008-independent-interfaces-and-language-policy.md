---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0008",
  "status": "accepted",
  "previous_status": "proposed",
  "title": "Adopt bounded discovery and implementation autonomy",
  "created_at": "2026-09-26",
  "authority_source": "Current operator architecture decision-pass request; bounded local design adoption only; explicit production, maintainer, host, legal and external gates retained.",
  "supersedes": null,
  "successor": null
}
---

## Problem and option comparison

Independent products must be discoverable and operable without a mandatory suite,
registry, language or agent host. Family ADR-001..003/005/008/012/013 and explicit
FQ evidence/owner gates are mandatory.

| Alternative | Benefit | Cost / selection |
|---|---|---|
| CLI-only discovery | Runtime facts from one command | Runs untrusted code during inspection and cannot describe missing installations |
| Registry/OCI as mandatory source | Central inventory and distribution | Ineligible for offline/independent use as a mandatory dependency |
| Static manifest plus explicit CLI confirmation and digest-bound transport projections | Safe offline discovery, exact runtime verification, future transport fit | Requires projection/conformance checks; selected provisional design |
| One implementation language for the family | Common tooling | Domain adapter/packaging cost and unnecessary engine migrations |
| Capability-owned language choice with external conformance and operational tests | Fits specialist ecosystems while preserving one engine | Multiple toolchains; selected and reaffirmed |

Naming, harness provider and skill-generator alternatives are separately compared
in [family-options](../../docs/architecture/2026-09-26/family-options.md) FQ-004,
FQ-010 and FQ-011. They are not hidden within a language choice.

## Adopted scope and withheld commitments

FQ-003 is **Provisional**: bounded static inspection first; explicitly authorized
CLI confirmation; OCI/registry/Octon metadata as projections bound to the same
manifest and executable digests. No manifest execution, hidden install or trust
from a tag or basename. Qualification still requires two real capabilities in
local/OCI/Octon flows.

FQ-009 is **Accepted**: no mandatory family implementation language. Owners
select one principal semantic implementation against domain tooling, supported
platforms, packaging, safety, workload and maintenance criteria, retaining
current owner decisions until evidence warrants a successor.

FQ-004 is **Proposed** for public names: preferred descriptive technical identity
plus explicit character mapping and publisher-scoped distribution; actual CLI,
package/image/skill/protocol names require per-capability collision/routing and
owner review. No public availability or reservation is asserted.

FQ-010 and FQ-011 remain **Deferred for evidence** for common provider version
and generator. Prefer class-sensitive thin adapters and canonical skill sources
with deterministic host metadata. Retain local implementations until required
provider pilots/four-host tests and extraction reviews exist. No public provider
API, shared generator or host support is adopted by this record.

## Acceptance, examples and consequences

A PATH collision or stale OCI label cannot substitute another executable. Static
discovery works with execution/network disabled. Missing tools produce the same
bounded diagnostic directly and through suite adapters. Interfaces preserve
native completion and never broaden rights. Host tool metadata is not permission.
A language choice must demonstrate clean-host/offline installation, exact
contracts, cancellation/confinement, declared platforms and dependency upkeep.
Primary research and direct-source limitations are in family-sources.json.

Owner: Interface Lead plus capability Product/Architecture owners; Octon and
other hosts own their adapter contracts. The tradeoff is maintaining explicit
projections and multiple toolchains instead of mandatory runtime coupling.
FB-04 and FB-07 identify exact qualification/name/host work; FB-09 gates any
shared extraction. Reconsider on actual collisions, material host divergence,
measured packaging/security/performance burdens or repeated implemented common
needs. Additive refinement only; no canonical identity, schema or pin changes.
