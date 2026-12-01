# Family Open Questions

<!-- decision-pass-2026-09-26:routing -->
Current question routing is maintained by the bounded 2026-09-26 architecture
pass. Original question text, original OPEN QUESTION labels and required evidence
below are preserved as the baseline; dated dispositions identify the current
answer. Accepted interim rules do not close outstanding implementation,
stabilization, review or external-owner gates. No normative schema or consumer
pin is changed by these navigation updates.

Complete register: `external:plectarium:docs/architecture/2026-09-26/question-register.md`.
The repository-root README provides clickable navigation; packet-local link
confinement is preserved.
<!-- /decision-pass-2026-09-26:routing -->

**Authority:** Governance record

<a id="FQ-001"></a>
## FQ-001 — Shared manifest stabilization threshold

<!-- decision-pass-2026-09-26:FQ-001 -->
**Current disposition (2026-09-26): Deferred for evidence.** Use the production Verity/Titra/Ortha evidence gate; retain v0 and no SDK extraction now.

Owning decision: `repo:.agent/decisions/DEC-0007-contract-evolution-and-evidence-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-001`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-08`.
<!-- /decision-pass-2026-09-26:FQ-001 -->

**Status:** `OPEN QUESTION`  
**Why open:** The exact number and maturity of capabilities required before `standalone-capability-manifest.v0` may become v1 is unresolved.  
**Decision affected:** Affects compatibility promises and potential SDK extraction.  
**Evidence required:** Evidence from production UCA, Verification Assurance, and Specification Conformance integrations.  
**Decision owner:** Family Architecture Lead with maintainers of the first three capabilities.  
**May implementation proceed?** Yes; use v0 with explicit provisional status.

<a id="FQ-002"></a>
## FQ-002 — Shared result-envelope field set

<!-- decision-pass-2026-09-26:FQ-002 -->
**Current disposition (2026-09-26): Deferred for evidence.** Prefer a narrow routing/integrity envelope with producer-owned payloads and explicit consumer profiles; final field set awaits implemented use.

Owning decision: `repo:.agent/decisions/DEC-0007-contract-evolution-and-evidence-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-002`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-03`.
<!-- /decision-pass-2026-09-26:FQ-002 -->

**Status:** `OPEN QUESTION`  
**Why open:** It is not yet proven which envelope fields are truly common versus UCA-derived.  
**Decision affected:** Affects cross-capability verification and Release Assurance.  
**Evidence required:** Two non-UCA bundle implementations and at least one aggregator consumer.  
**Decision owner:** Evidence Systems Lead.  
**May implementation proceed?** Yes; capability-specific bundles may include the v0 envelope.

<a id="FQ-003"></a>
## FQ-003 — Capability discovery transport

<!-- decision-pass-2026-09-26:FQ-003 -->
**Current disposition (2026-09-26): Provisional.** Use static manifests first, explicit CLI confirmation, and digest-bound OCI/registry/host projections.

Owning decision: `repo:.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-003`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-04`.
<!-- /decision-pass-2026-09-26:FQ-003 -->

**Status:** `OPEN QUESTION`  
**Why open:** Filesystem manifests, CLI discovery, OCI labels, and registry metadata may all be needed.  
**Decision affected:** Affects installation and harness discovery.  
**Evidence required:** Real local, OCI, and Octon integrations across two capabilities.  
**Decision owner:** Interface Lead.  
**May implementation proceed?** Yes; seed projects implement CLI discovery and static manifest first.

<a id="FQ-004"></a>
## FQ-004 — CLI, package, image, skill, and protocol naming conventions

<!-- decision-pass-2026-09-26:FQ-004 -->
**Current disposition (2026-09-26): Proposed.** Prefer descriptive technical identity and explicit character mapping with publisher-scoped distribution; actual public names await owner review.

Owning decision: `repo:.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-004`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-07`.
<!-- /decision-pass-2026-09-26:FQ-004 -->

**Status:** `OPEN QUESTION`  
**Why open:** Canonical character and repository identities are established, but CLI, package, image, schema, skill, and protocol identifiers remain separate and provisional.  
**Decision affected:** Affects installation, discovery, routing, compatibility, and package names without reopening character or repository identity.  
**Evidence required:** Collision research, routing tests, ecosystem/package availability, and interface review.  
**Decision owner:** Capability Product Owner per project.  
**May implementation proceed?** Yes; use the character and repository identities in their canonical maps and preserve explicit descriptive machine identifiers until separately decided.

<a id="FQ-005"></a>
## FQ-005 — Result signing policy

<!-- decision-pass-2026-09-26:FQ-005 -->
**Current disposition (2026-09-26): Proposed.** Prefer consumer trust tiers: useful local signature absence and authenticated organizational evidence, using standard portable signing.

Owning decision: `repo:.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-005`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-05`; Independent verification corrections: `external:plectarium:docs/architecture/2026-09-26/verification/design-corrections.md`.
<!-- /decision-pass-2026-09-26:FQ-005 -->

**Status:** `OPEN QUESTION`  
**Why open:** Local development results and release/organizational results may require different signing expectations.  
**Decision affected:** Affects result trust and Release Assurance.  
**Evidence required:** Threat modeling plus real CI/Octon result flows.  
**Decision owner:** Security and Provenance Leads.  
**May implementation proceed?** Yes; checksums/provenance are required, signing remains capability policy.

<a id="FQ-006"></a>
## FQ-006 — Production read-only observation

<!-- decision-pass-2026-09-26:FQ-006 -->
**Current disposition (2026-09-26): Deferred for evidence.** Keep production denied; target exact domain observation profiles after least-privilege pilots, preferring supplied snapshots first.

Owning decision: `repo:.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-006`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-05`.
<!-- /decision-pass-2026-09-26:FQ-006 -->

**Status:** `OPEN QUESTION`  
**Why open:** Runtime, UI, infrastructure, and migration capabilities may need tightly controlled production reads.  
**Decision affected:** Affects authority vocabulary and sandboxing.  
**Evidence required:** Capability-specific threat models and pilot use under least privilege.  
**Decision owner:** Security Lead plus domain owner.  
**May implementation proceed?** Yes; production access remains denied by default.

<a id="FQ-007"></a>
## FQ-007 — Cross-capability evidence freshness

<!-- decision-pass-2026-09-26:FQ-007 -->
**Current disposition (2026-09-26): Provisional.** Use producer material-change dependencies and consumer applicability policy; keep freshness, compatibility and availability separate.

Owning decision: `repo:.agent/decisions/DEC-0007-contract-evolution-and-evidence-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-007`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-06`.
<!-- /decision-pass-2026-09-26:FQ-007 -->

**Status:** `OPEN QUESTION`  
**Why open:** Different evidence types age according to different material changes.  
**Decision affected:** Affects aggregation and caching.  
**Evidence required:** Real release-assurance experiments and per-capability reuse policies.  
**Decision owner:** Evidence Systems Lead.  
**May implementation proceed?** Yes; consumers must preserve source freshness semantics rather than invent a universal TTL.

<a id="FQ-008"></a>
## FQ-008 — Common completion extensions

<!-- decision-pass-2026-09-26:FQ-008 -->
**Current disposition (2026-09-26): Accepted.** Retain five top-level completion meanings with versioned domain details; stabilize no new common extension yet.

Owning decision: `repo:.agent/decisions/DEC-0007-contract-evolution-and-evidence-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-008`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-06`.
<!-- /decision-pass-2026-09-26:FQ-008 -->

**Status:** `OPEN QUESTION`  
**Why open:** The five common top-level states may be sufficient, but domain-specific substatus needs are unproven.  
**Decision affected:** Affects result envelope and generic harness UI.  
**Evidence required:** At least three implemented capability completion models.  
**Decision owner:** Family Architecture Lead.  
**May implementation proceed?** Yes; top-level common states plus capability payload details.

<a id="FQ-009"></a>
## FQ-009 — Project implementation language defaults

<!-- decision-pass-2026-09-26:FQ-009 -->
**Current disposition (2026-09-26): Accepted.** Use capability-owned language choices under common external and operational tests; no family-wide language default.

Owning decision: `repo:.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-009`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-02`.
<!-- /decision-pass-2026-09-26:FQ-009 -->

**Status:** `OPEN QUESTION`  
**Why open:** Rust is strong for orchestration, while browser/scientific/runtime domains may need other languages.  
**Decision affected:** Affects repository scaffolding and shared tooling.  
**Evidence required:** Architecture spikes and ecosystem compatibility studies.  
**Decision owner:** Capability Architecture Lead.  
**May implementation proceed?** Yes; stable external contracts take precedence over language uniformity.

<a id="FQ-010"></a>
## FQ-010 — Generic harness provider contract version

<!-- decision-pass-2026-09-26:FQ-010 -->
**Current disposition (2026-09-26): Deferred for evidence.** Prefer thin class-sensitive versioned provider profiles; do not reuse read-only contracts for hidden execution or select a common version prematurely.

Owning decision: `repo:.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-010`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-04`; Independent verification corrections: `external:plectarium:docs/architecture/2026-09-26/verification/design-corrections.md`.
<!-- /decision-pass-2026-09-26:FQ-010 -->

**Status:** `OPEN QUESTION`  
**Why open:** Octon’s read-only evidence-provider contract may not fit execution-heavy capabilities unchanged.  
**Decision affected:** Affects Octon and other harness integrations.  
**Evidence required:** UCA plus Verification and UI/Runtime provider pilots.  
**Decision owner:** Octon Integration Lead and capability maintainers.  
**May implementation proceed?** Yes; use provider classes and explicit permissions provisionally.

<a id="FQ-011"></a>
## FQ-011 — Common Agent Skill packaging generator

<!-- decision-pass-2026-09-26:FQ-011 -->
**Current disposition (2026-09-26): Deferred for evidence.** Retain canonical skill sources with deterministic minimal host adapters; defer common-generator extraction.

Owning decision: `repo:.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-011`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-07`.
<!-- /decision-pass-2026-09-26:FQ-011 -->

**Status:** `OPEN QUESTION`  
**Why open:** The Agent Skills standard is useful, but host-specific metadata continues to evolve.  
**Decision affected:** Affects portability and drift.  
**Evidence required:** Install/routing tests in at least four agent hosts.  
**Decision owner:** Agent Interface Lead.  
**May implementation proceed?** Yes; canonical sources plus generated adapters remain the policy.

<a id="FQ-012"></a>
## FQ-012 — Family packet licensing

<!-- decision-pass-2026-09-26:FQ-012 -->
**Current disposition (2026-09-26): External decision required.** Recommend Apache-2.0 for owned packet/seeds with explicit exceptions; existing licensing remains unchanged.

Owning decision: `repo:.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md`; Options/evidence: `repo:docs/architecture/2026-09-26/family-options.md#FQ-012`; Next action/acceptance: `repo:docs/architecture/2026-09-26/backlog.md#FB-10`.
<!-- /decision-pass-2026-09-26:FQ-012 -->

**Status:** `OPEN QUESTION`  
**Why open:** The eventual license for this family specification and generated seeds has not been selected.  
**Decision affected:** Affects redistribution and contributions.  
**Evidence required:** Owner decision after legal/IP review.  
**Decision owner:** Project Owner.  
**May implementation proceed?** Yes; source licensing observations are documented, and copied third-party text is avoided.
