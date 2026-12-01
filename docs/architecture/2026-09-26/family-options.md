# Family architecture decision analysis, 2026-09-26

**Role:** Supporting analysis for TASK-0015 and the coordinating lead's adoption records. This document does not itself promote a contract, grant execution permission, adopt a public name or license, or satisfy an owner review. Dispositions below are recommendations for the final question register. All twelve source questions are preserved.

## Governing baseline and evidence limits

The [family charter](../../../standalone-capability-family-packet-v1/FAMILY-CHARTER.md), [invariants](../../../standalone-capability-family-packet-v1/spec/family-invariants.md), [architecture](../../../standalone-capability-family-packet-v1/ARCHITECTURE.md), [release criteria](../../../standalone-capability-family-packet-v1/RELEASE-CRITERIA.md), and [roadmap](../../../standalone-capability-family-packet-v1/ROADMAP.md) establish independently installed, independently versioned specialists with one semantic engine each. Thin interfaces carry requests, accepted plans, permissions, completion, and durable results. Humans or external harnesses own project meaning and downstream authority. Plectarium coordinates the suite without owning specialist conclusions. The minimum complete architecture is a milestone within the mature target, not a replacement for it.

[DEC-0002](../../../.agent/decisions/DEC-0002-three-capability-no-promotion.md) remains controlling for no-promotion and SDK/runtime deferral. [DEC-0003](../../../.agent/decisions/DEC-0003-successor-sequencing-profile.md) changed only second-wave sequencing; [DEC-0004](../../../.agent/decisions/DEC-0004-checkpoint-lock-erratum.md) corrected the immutable lock. The [v3 divergence register](../../../project-dossier/conformance/three-capability-conventions-v3/DIVERGENCES.json) retains seven stabilization blockers. These include packet-specific manifest shapes, legacy Verity qualification, qualified schema identity, unimplemented import compatibility, consumer-specific permission/evidence mapping, domain completion refinements, and repository-specific writers. Agent agreement does not remove these blockers.

[Family change control](../../../standalone-capability-family-packet-v1/agent/change-control.md) requires a family ADR and architecture plus security review for changes to shared semantic contracts, promotion, provider-class semantics, or extraction. This pass can select bounded implementation directions and prepare reviews. It cannot replace explicitly required production integrations, pilots, host tests, legal review, or independently owned capability decisions.

Direct inspection on 2026-09-26 found Verity foundation Rust sources, Titra's bounded local Python execution implementation, an Ortha Python foundation skeleton that refuses analysis, and Genea's synthetic foundation. Sibyl has no `src/` implementation. These observations are not acceptance or production claims. In particular, Ortha's state record says no product implementation while its current source contains a minimal version CLI. The source is the more precise observation. The old roadmap's label “ESTABLISHED REFERENCE IMPLEMENTATION” for Verity must not be used as proof of a production implementation or satisfied promotion gate.

There is a second material distinction: [result-envelope.md](../../../standalone-capability-family-packet-v1/spec/result-envelope.md) lists conceptual requirements, while the [v0 schema](../../../standalone-capability-family-packet-v1/spec/schemas/result-envelope.v0.schema.json) makes `request_ref`, `plan_ref`, `execution_environment`, `content_id`, `tool_versions`, and `timestamps` optional. Schema acceptance alone cannot establish the evidence required by a particular suite workflow. A consumer may apply a documented stricter acceptance profile; it may not silently claim those additional fields are required by the family schema or rewrite a producer's original result.

Evidence references, retrieval dates, local fingerprints, and bounded claims are in [family-sources.json](family-sources.json). No product tests or production/provider/host pilots were executed by this investigation. Source inspection and JSON parsing were executed. Web material is primary-source documentation, not locally reproduced product assurance.

Option rankings, expected costs and operational benefits below are **design judgments**, not measurements. Acceptance conditions are **proposed validation requirements** unless an existing governing source already mandates them. No latency, throughput, cost, accuracy, security or cross-host performance measurements are asserted. The material sensitivity tests are stated as reconsideration conditions: a different domain requirement, actual interoperability failure or measured lifecycle cost can change a selection.

## Shared scenarios and decision dependencies

These are deliberately small. The complete suite paths are **design scenarios**, even where a specialist has a local implementation. The coordinating report may map these identifiers to its global scenario set.

| Scenario | Actors and trace | Useful result and mandatory failure treatment |
| --- | --- | --- |
| FS1 — Independent verification | A developer supplies an exact Titra test subject and explicit claim. CLI discovery reports a pinned capability identity. The same engine plans declared project execution and output writes. A human accepts the exact plan; supported confinement runs it. The capability writes an inspectable checksummed bundle, completion, tool/environment identities, and limitations. | The developer can inspect and export evidence without Plectarium, Octon, AI, or an account. Missing runtime or unavailable hard quota is diagnosed or refused before execution; no silent installation or unsandboxed fallback. Local Titra fixtures inform the case; clean-host distribution and broader platforms remain unqualified. |
| FS2 — Change assessment through Plectarium | A maintainer supplies one immutable repository snapshot, configuration, acceptance criteria, and explicit permissions. A user-approved workflow obtains Verity evidence and Titra verification. Ortha consumes compatible immutable results plus supplied authority sources. Plectarium records approvals, coordinates jobs, and displays original and derived results. | A reviewer sees coverage, limitations, conflicts, and missing work together. A different revision, hidden dirty file, unsupported schema profile, denied test, or unavailable artifact cannot become a clean assessment. Ortha's conclusions remain Ortha's; Plectarium does not invent a unified domain verdict. No Sibyl dependency is introduced before its accepted sequencing gate. |
| FS3 — Later release evidence reuse | A release owner supplies pinned upstream results to Sibyl, including Genea advisory evidence and optionally Echo observations for an explicitly scoped environment/time window. Sibyl evaluates source freshness and compatibility under its policy and records derived reasoning. | Old but still applicable static evidence may be reused; new advisory snapshots or changed deployment/configuration can invalidate evidence even when source revision is unchanged. Missing production authority means no live collection. A completed aggregation still exposes incomplete upstream evidence and cannot publish or deploy. |

For every scenario, bind the producer artifact/version, exact request and accepted plan, subject revision/content, scope, relevant configuration/toolchain/environment, permission acceptance, and upstream evidence identities. These are profile requirements to evaluate, not additions to the unchanged v0 schemas. Domain contracts decide which dimensions are material; a suite job ID or repository path alone is insufficient subject identity.

The dependency order is: ownership and authority → FS1/FS2 semantics and evidence → qualified producer/import profiles and freshness → supported transport/version combinations → security and operational qualification → stabilization/extraction. Naming, language feasibility, signing, and skill packaging may be investigated concurrently, but their adoption cannot bypass the earlier contracts or the question-specific gates.

For A02, equivalent behavior means equivalent domain results, completion, evidence classes, provenance, and limits for equivalent capability versions, subject/input bytes, policies, accepted permissions, tool/data versions, and relevant environments. Normalize only declared nonsemantic differences such as timestamps or transport receipts during testing; do not discard inconvenient findings or completion differences. Presentation, suite coordination receipts, queue delay, storage packaging, and orchestration overhead may differ. Both paths need explicit installation, offline inspect/export, the same diagnostic codes, and an inspectable doctor report. A failed suite upload is a reporting failure; it does not negate a locally durable completed bundle.

For A04/A05, a result's integrity, producer authenticity, subject applicability, freshness, semantic compatibility, and consumer policy acceptance are distinct checks. Preserve the original bundle and attach consumer-owned assessments or transformations. Unsupported versions become incompatible/unknown; no silent upgrade. Family packet pins, capability versions, payload schema versions, and Plectarium's tested combination catalog evolve independently. Retain the old producer/consumer artifacts and original bundles through migrations; rollback must not erase later evidence or blindly replay effectful work. [Semantic Versioning](https://semver.org/) is useful release intent, but major-zero versions may change incompatibly and version numbers are not an interoperability test.

<a id="FQ-001"></a>
## FQ-001 — Shared manifest stabilization threshold

**Existing answer / remaining issue:** v0 is explicitly provisional. FAM-021/028, ADR-010, DEC-0002, and the roadmap prohibit premature extraction. The unresolved question is the necessary maturity and diversity for v1, not whether three generated packets suffice.

**Required outcome and criteria:** Discovery must accurately describe independently useful capabilities without importing UCA assumptions or forcing a suite dependency. Eligibility requires family independence and authority invariants; selection weighs demonstrated semantic fit, migration cost, coverage of real execution and aggregation, and long-term maintenance.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Promote after three schema-valid packets or one common implementation | Fastest stable-looking interface; less short-term consumer branching. | Ineligible under explicit production-integration evidence and accepted no-promotion decision; shared authoring can reproduce the same error without exercising real semantics. |
| Evidence gate across production Verity, Titra, and Ortha, with recorded consumer/migration outcomes | Exercises static, execution, and imported/authority evidence; directly meets the named source requirement. | Later v1; consumers maintain pinned provisional profiles and explicit adapters meanwhile. |
| Require all ten production capabilities before any shared v1 | Broadest domain exposure and fewer late omissions. | Delays independently valuable interoperability behind unrelated products; no evidence this additional breadth is necessary. |

**Selection:** The second option is preferred. Three is the minimum required domain set, not an automatic threshold. The candidate manifest needs field-by-field demonstrated producer and consumer use, extension behavior, unsupported-version refusal, clean-host discovery, at least one upgrade and rollback rehearsal, and unresolved divergence disposition. Production evidence is required for the three named integrations; packet or synthetic evidence can prepare the review but cannot substitute for it. Do not impose an arbitrary elapsed-time requirement that the evidence does not justify.

**Disposition recommendation:** **Deferred for evidence** for v1 stabilization; reaffirm the accepted no-promotion rule. Production maturity is absent. This local pass may adopt the qualification plan, not v1.

**Owner and dependency:** Family Architecture Lead plus Verity/Titra/Ortha maintainers; family repository owns the eventual contract ADR. Depends on FS1/FS2 implemented integration and FQ-002/003/008 evidence. Example: Titra must express denied project execution without pretending to be a static analyzer. Counterexample: a common generator produces three manifests that all hide tool installation.

**Acceptance / next action:** Create a three-producer manifest qualification matrix, collect exact production artifacts and consumer receipts, classify every v3 blocker, test one known incompatible version, then obtain architecture/security and named-maintainer review through a successor ADR. **Reconsideration:** a real domain cannot fit without semantic loss, or evidence shows a narrower separately versioned contract can stabilize earlier without weakening the gate. A SDK remains a separate decision even if the manifest qualifies.

<a id="FQ-002"></a>
## FQ-002 — Shared result-envelope field set

**Existing answer / remaining issue:** Conceptual preservation rules are established; exact shared fields and evidence-class tokens are provisional. v0 accepts objects that do not contain all conceptual identity/provenance dimensions needed by FS2. The final common field set must be proven with two non-UCA bundle implementations and an aggregator.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Standardize a rich UCA-like universal result model | One generic UI and validator; many fields readily available from the reference packet. | Ineligible when it forces unrelated claims, graphs, scope, or conclusion semantics into UCA's shape; increases adapters and false equivalence. |
| Narrow common routing/integrity envelope plus versioned capability payloads and explicit consumer profiles | Preserves independent conclusions, allows heterogeneous domain evidence, makes compatibility testable. | Consumers need payload-aware views and qualified imports; some fields appear in both original records and verified projections. |
| Only exchange opaque blobs with checksums | Minimal shared schema; easiest producer autonomy. | Checksums alone do not preserve completion, producer identity, scope, freshness, or limitations; fails family interoperability requirements. |

**Selection:** Narrow envelope and capability payloads. Candidate common concepts are qualified producer/result/schema identities, subject/scope binding or references, completion, evidence inventory, immutable payload references, integrity, provenance, and material limitations. Request/plan/permission/environment/tool/time details must be present or referenced when material to an operation; absence is explicit, never an empty claim of completeness. Retain domain conclusion graphs and domain freshness semantics in producer-owned payloads. Do not yet prescribe every candidate as a new required v1 field.

**Disposition recommendation:** **Deferred for evidence** for the final field set. Existing narrow-envelope direction is reaffirmed; suite acceptance profiles can be locally designed without changing family contracts.

**Owner / evidence:** Evidence Systems Lead; Titra and Ortha supply the required two non-UCA bundle implementations; Ortha's actual aggregator path can test early imports, with Sibyl the later release-assurance consumer. Packet comparison is evidence of differences, not working import compatibility. The [in-toto statement specification](https://github.com/in-toto/attestation/blob/main/spec/v1/statement.md) demonstrates the useful separation between digest-bound subjects and a typed predicate; it is a design reference, not proof that in-toto replaces the family envelope.

**Example / failure:** Titra execution evidence and Ortha traceability can share a producer/result reference while keeping distinct completion details. A suite showing “complete” solely because an imported JSON file validates loses the upstream `partial` status and is unacceptable.

**Acceptance / next action:** Build native-to-import transformations in the consuming repository; pin schema repository+commit+packet+path+digest; test corrupted/missing payloads, conflicting subjects, unsupported evidence tokens, preserved completion, and re-export fidelity. Document field consumers and removable unused fields before proposing the schema successor. **Reconsideration:** two implemented producers cannot populate a common field truthfully, or a supposedly domain field is repeatedly essential to all independent consumers. Depends on FQ-001/007/008 and A02/A04.

<a id="FQ-003"></a>
## FQ-003 — Capability discovery transport

**Existing answer / remaining issue:** Static manifests and CLI discovery are the authorized seed baseline. The remaining issue is whether local, OCI, and Octon contexts need one transport or consistent representations of one identity.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| CLI-only discovery | Reports installed runtime capabilities directly. | Executes potentially untrusted code merely to inspect it; cannot describe an unavailable installation or offline catalog safely. |
| Registry/OCI metadata as canonical discovery | Convenient remote catalogs and image distribution. | Mandatory registry/network/container dependency violates standalone/offline goals; tags and metadata can drift from executable content. |
| Static manifest as safe initial description; opt-in CLI runtime confirmation; OCI/registry/Octon projections | Supports offline inspection and every intended transport without running unknown binaries; separates identity from operational readiness. | Requires digest binding and consistency tests for several projections. |

**Selection:** The third option. Discovery reads a bounded static manifest before any executable runs. An authorized CLI discovery/doctor call confirms actual installed identity, supported operations and environment. OCI and registry metadata point to the same versioned manifest/digest and are indexing projections; the executable/image digest is separately pinned. Conflicting projections fail closed for execution and remain visible for diagnosis. Discovery never installs, pulls, trusts, accepts permissions, or executes a plan.

**Disposition recommendation:** **Provisional** for this bounded transport design; the exact interoperable manifest/adapter contract remains provisional pending real local, OCI and Octon integrations across two capabilities. This extends the implementation plan without claiming contract promotion.

**Owner / evidence:** Interface Lead, producer maintainers, suite catalog owner, Octon integration owner. [OCI annotations](https://github.com/opencontainers/image-spec/blob/main/annotations.md) support string metadata and recommend namespaced keys; they are not a typed family manifest or trust mechanism. No image pull or live Octon integration was performed.

**Example / failure:** An offline Titra archive is inspected through its static manifest, then its explicitly selected installed CLI is checked. If `PATH` resolves a different version or an OCI label names a stale digest, refuse execution and report both identities.

**Acceptance / next action:** Implement projection-equivalence tests and malicious-manifest/path tests; validate static discovery with execution/network disabled; run the named local/OCI/Octon matrix using at least two real capabilities. **Reconsideration:** measured installed-runtime divergence cannot be represented by a safe static description or a transport needs materially new semantics. Depends on FQ-001/004 and A09; no family registry is introduced.

<a id="FQ-004"></a>
## FQ-004 — CLI, package, image, skill, and protocol naming

**Existing answer / remaining issue:** Character/repository identities and the `(family_id, capability_id, capability_version)` tuple are established. Machine surface names remain separate project decisions; some local implementations already have deliberately local names. No availability, trademark, or reservation evidence is implied by these names.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Bare character names on every surface | Short, memorable, uniform with product presentation. | Collision-prone; obscures technical purpose; cannot assume package/CLI ownership. The existing external [Ariga Atlas](https://atlasgo.io/) demonstrates why display identity is not executable identity. |
| Descriptive technical identifiers with explicit character mapping and publisher-scoped distribution coordinates | Explains function, preserves current identity decisions, supports multiple families and independent installs. | Longer identifiers and mapping records; publisher namespaces still need availability and owner checks. |
| Require `plectarium <character>` as the sole canonical invocation | Cohesive suite experience and one CLI install. | Ineligible as standalone baseline because capabilities would depend on the suite. It may remain an optional suite facade. |

**Selection:** Descriptive canonical technical IDs with explicit character display mapping. Keep the exact accepted repository names. Capability owners select a stable independent CLI name; packaging records the actual publisher namespace, package/image coordinates, entry point, schema profile, and skill ID. Plectarium resolves identity from verified records, not a command basename. Qualified schema references stay repository+immutable revision+path+digest until a separately reviewed public namespace exists. Local names remain local; do not rename working implementations to manufacture family-wide uniformity.

**Disposition recommendation:** **Proposed** for final public naming: the convention is selected and decision-ready, but each capability Product Owner must review its specific cross-ecosystem names and migration. Existing identity and local-routing rules are accepted and reaffirmed.

**Owner / evidence:** Each capability Product Owner; family owns the identity map only. Current Titra/Ortha/Genea decisions explicitly distinguish local command/package identities from unreserved public names. [Agent Skills naming rules](https://agentskills.io/specification) constrain skill format but do not establish availability or routing quality.

**Example / failure:** Display “Atlas — Infrastructure Assurance,” while its manifest contains `infrastructure-assurance` and a separately reviewed command coordinate. A preexisting `atlas` on `PATH` must not be invoked merely because its basename matches the character.

**Acceptance / next action:** For each releasable capability, record publisher ownership, current package/image availability, executable collisions on supported hosts, character/descriptive-name routing tests, and upgrade/alias policy; obtain that project's owner decision. No public reservation is authorized in this pass. **Reconsideration:** an actual collision or independently governed package migration; character identity changes still require the explicit successor identity process. Depends on FQ-003/011 and A05.

<a id="FQ-005"></a>
## FQ-005 — Result signing policy

**Existing answer / remaining issue:** Checksums and provenance are mandatory expectations; signing remains capability policy. The unresolved family policy concerns the trust needs of local experiments versus organizational decisions and release evidence.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Checksums only everywhere | Works offline, no key lifecycle, lowest implementation cost. | Detects changed bytes but cannot authenticate a malicious substitute; inadequate across organizational trust boundaries. |
| Mandatory public keyless signing for every result | Strong uniform identity workflow for supported public CI. | Account/network/transparency-log dependency harms offline independent use and can expose metadata; does not fit every organization. |
| Consumer-selected trust profiles with portable signed evidence for elevated trust | Local unsigned results remain useful; organizations can require authenticated producer identity and reviewed issuers; offline key-based or bundled verification remains possible. | More policy states, key/trust-root lifecycle, and recovery qualification; valid signatures still cannot prove truthful analysis. |

**Selection:** Tiered consumer trust profiles. Preserve checksummed local results without signatures and label their absence using the owning verification contract (for example suite `signature=not_present`); “unsigned” is presentation terminology, not a new shared enum; require verified signer identity and content binding when a consumer's organizational/release policy requires authentication. Prefer standard signing/attestation tooling over new cryptography. Evaluate Sigstore bundles for connected CI and public-key/private-PKI verification for isolated organizations. Carry result content identity plus transport integrity; protect trust roots independently from the untrusted result. Signing or upload is an explicit separately authorized effect. Never treat authenticity as accuracy, permission, applicability, or release approval.

**Disposition recommendation:** **Proposed** for a family-wide policy. Security and Provenance Leads must accept the threat model and actual CI/Octon flow evidence; this pass does not mandate a signer or grant key/log/network access. Existing capability-specific policy continues.

**Evidence / limitation:** [Cosign verification](https://docs.sigstore.dev/cosign/verifying/verify/) documents issuer/identity and artifact checks; [Sigstore bundles](https://docs.sigstore.dev/about/bundle/) package verification material and signatures. These support portability, but an offline trust-root provisioning, expiry/revocation, recovery, or private deployment is not demonstrated by reading them.

**Example / failure:** A user can inspect unsigned local Titra output. A release policy rejects that same output as insufficiently authenticated. A valid signature over stale evidence, or a signature from an unapproved issuer, never upgrades the conclusion.

**Acceptance / next action:** Exercise signature absence, verification, untrusted/invalid signatures and unverifiable material using the existing owner-defined states; altered payloads, substituted roots, signer mismatch, expired credentials, unavailable network, rotated/revoked keys, and re-exported bundles. Decide required trust per consumer and document incident/recovery handling; complete real CI and Octon tests before policy adoption. **Reconsideration:** confidentiality or offline needs rule out the preferred public infrastructure, or observed key-management costs exceed its benefit. Depends on A04/A07/A09 and FQ-002/010.

<a id="FQ-006"></a>
## FQ-006 — Production read-only observation

**Existing answer / remaining issue:** Production is denied by default. Production mutation remains unsupported for evidence capabilities. “Read only” is not by itself a safe permission profile: queries, browsers and diagnostic APIs may expose secrets, impose load, or trigger remote side effects.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Never permit production observation | Simplest isolation and least accidental live impact. | Excludes legitimate Echo/Atlas/Iris/Janus evidence that cannot be obtained from offline data; may make the mature target less useful. |
| Allow any operation labeled read only after a generic approval | Easy to implement and broad access. | Ineligible: labels do not prove resource scope, absence of effects, bounded load, or credential confinement. |
| Domain-specific bounded observation profiles after explicit authorization and pilot | Preserves mature use cases with least privilege, short-lived scoped credentials and enforceable limits. | Highest qualification cost; some providers cannot support sufficiently narrow permissions and must remain unavailable. |

**Selection:** The third option is the target direction; deny production until each exact profile qualifies. Prefer supplied sanitized snapshots, replicas or read-only telemetry exports before direct access. Each profile fixes destination/resource/tenant, permitted operation/query/origin, data categories, credential reference, time window, rate/volume/resource bounds, redaction, retention, and emergency stop. Security controls must exist below the potentially faulty capability: runner egress/filesystem/process isolation plus tool/provider IAM. Unsupported enforcement means refusal. Product conclusions never authorize a later apply, migration, deployment or live observation.

**Disposition recommendation:** **Deferred for evidence**; production access stays denied. The domain-specific threat models, least-privilege pilots and explicit environment-owner authorization required by FQ-006 are absent. Adoption of the investigation plan is not adoption of a production profile.

**Owner:** Security Lead plus each domain owner; environment/tenant owner authorizes actual access. Example: Echo can analyze supplied trace artifacts without a production connection; a later approved read API is a different plan. Failure: a nominally read-only browser page submits analytics or fetches arbitrary URLs, or a diagnostic SQL operation invokes a side-effecting function. Calling it read only does not qualify it.

**Acceptance / next action:** Threat-model and test a single least-privilege profile in a nonproduction replica, including hostile redirects, credential leakage, scope escape, data export, query amplification, cancellation, provider errors and refusal when controls are unavailable. Obtain a bounded production pilot and domain/security review. Record actual observed effects and limitations before permitting that exact profile. **Reconsideration:** required evidence cannot be safely collected, or observed provider behavior defeats the proposed boundary. Depends on A07/A08/A09; no live production work is authorized here.

<a id="FQ-007"></a>
## FQ-007 — Cross-capability evidence freshness

**Existing answer / remaining issue:** Preserve producer freshness semantics; no universal TTL. The unresolved issue is reusable per-capability policies exercised by real release assurance, including changing external facts under unchanged code.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| One family TTL | Simple cache and UI policy. | Ineligible as a semantic replacement: minutes may be too long for runtime state and needlessly invalidate unchanged static evidence. |
| Never reuse results | Easy conservative story; fewer cache invalidation paths. | Repeats expensive or effectful work, defeats offline review, and still does not guarantee new execution has enough evidence. |
| Producer-declared material-change dependencies plus explicit consumer acceptance | Correctly separates stable code evidence from changing advisories/environments; preserves evidence and permits bounded reuse. | Needs domain policies and richer compatibility assessment; unknown applicability remains unresolved. |

**Selection:** Third option. Record the relevant subject/content/revision, accepted scope, configuration, environment, tool/provider/advisory versions, policy/authority sources and observation window. Compare those dependencies with the current request under the producer's documented reuse policy; the consumer may be stricter but cannot erase upstream limitations. Use TTL only when a domain policy explicitly justifies time decay. Keep freshness/applicability, semantic compatibility, artifact availability, integrity/authenticity and the producer's completion as separate assessments. For example, stale evidence can remain available and schema-compatible; missing bytes do not prove semantic incompatibility. Reuse each owning contract's states, and propose any missing metadata field through its versioned change-control process rather than introducing a shared enum here. A changed nonmaterial file may be reusable only with a documented scope/dependency proof. Conflicts stay visible; no last-writer-wins replacement of evidence.

**Disposition recommendation:** **Provisional** for the assessment design; final family contract fields and release-assurance reuse policies await FQ-007's real experiments. It reaffirms established producer semantics without promoting v0.

**Owner / example:** Evidence Systems Lead; each capability owns its reuse policy, consuming capabilities own applicability decisions, Plectarium owns indexes/projections. FS3: unchanged lockfile plus a newer Genea advisory snapshot can change conclusions; an old source-only Verity result cannot stand in for a newer runtime environment. Failure: same repository URL is treated as the same subject despite different dirty content or dependencies.

**Acceptance / next action:** Build a material-change matrix per producer, then FS2/FS3 experiments for changed revision, configuration, tools, environment, advisory snapshot, authority source, scope and missing metadata. Show exact invalidation reasons and preserved original evidence. **Reconsideration:** a domain cannot state useful dependency boundaries or the false-reuse/needless-recompute rate proves the policy wrong. No precision rate is claimed yet; measure against domain-labeled cases. Depends on A04/A05 and FQ-002.

<a id="FQ-008"></a>
## FQ-008 — Common completion extensions

**Existing answer / remaining issue:** The five top-level meanings are established; schema and domain extension needs are not. Three implemented completion models are required before common extensions can stabilize.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Add every domain substatus to a common enum | Generic UI can render all current details. | Couples every release to family-wide vocabulary; loses domain nuance or balloons the enum. |
| Preserve five states and versioned domain substatus/details | Stable broad meaning with independently evolving explanations; direct and suite behavior can agree. | Generic UI must preserve unfamiliar details and expose specialist views. |
| Reduce to success/failure | Easiest process integration. | Ineligible: hides denied, stale, partial, cancelled and qualified outcomes. |

**Selection:** Keep the five meanings unchanged and domain details in independently versioned payloads. A consumer shows the top-level state plus unaltered producer reasons, known node outcomes, uncovered scope and unfamiliar substatus. Execution/job status and effect/reporting uncertainty belong in coordination records and must not silently redefine domain completion. For example, a runner can lose contact after a valid complete bundle exists; that is not proof that the capability failed or did nothing.

**Disposition recommendation:** **Accepted** for reaffirming established five-state semantics and legitimate domain details; **common extension stabilization remains deferred for evidence**, explicitly recorded as next work rather than an adopted enum change. The coverage register should use Accepted for the present design answer and preserve this qualification.

**Owner / evidence:** Family Architecture Lead plus producer maintainers. v3 records completion refinements as a stabilization blocker; no three implemented, qualified models were demonstrated. Example: an Ortha aggregation can finish processing while still reporting missing upstream evidence as material incompleteness. Failure: Plectarium translates process exit 0 into “all requested work complete.”

**Acceptance / next action:** For Verity/Titra/Ortha, map each accepted plan node and missing/denied/timed-out/stale/cancelled case to completion with semantic tests; round-trip unknown domain details through the suite. Propose a family extension only for a repeated meaning that cannot be represented truthfully in the five-state model. **Reconsideration:** the three implemented models identify a material state that cannot be represented without contradiction. Depends on A02/A08 and FQ-002; no schema token changes here.

<a id="FQ-009"></a>
## FQ-009 — Project implementation language defaults

**Existing answer / remaining issue:** Stable external contracts take precedence over language uniformity. Current local choices vary; this is not grounds to mandate them elsewhere. The remaining family decision is whether a preferred scaffolding language improves outcomes sufficiently to outweigh domain/ecosystem costs.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Rust default everywhere | Native deployment, explicit ownership and strong systems ecosystem can suit parsers and constrained workers. | A family-wide preference can add foreign-language tool bridges, build/packaging work, or recruitment costs without domain value. Compiler support is not proof of product portability. |
| Python or TypeScript default everywhere | Convenient domain libraries, rapid adapter construction, strong scientific/browser ecosystems respectively. | Runtime/dependency distribution and resource predictability need work; one language is not equally suited to all specialist workloads. |
| Capability-owned language selection under common external and operational tests | Uses native domain/tool ecosystems and independently deployable runtimes; preserves one engine per capability. | Multiple toolchains increase family release/evaluation maintenance; interoperability must be tested at boundaries. |

**Selection / disposition recommendation:** **Accepted**: no family-wide implementation language default; use the third option and preserve owner-scoped existing decisions. For a new project, compare native compiled options and domain-native runtime options against actual workload, installation, confinement, diagnostics, dependency closure, maintainers and supported platforms. Choose one main semantic implementation; use narrow subprocess adapters when they reduce domain/operational cost. Do not create a universal language-neutral runtime to enforce uniformity.

**Evidence / limitation:** Current Titra and Genea accepted local Python decisions and Verity Rust foundation show heterogeneous feasibility, not comparative benchmarks. Ortha's skeleton is a current source observation with independently owned review gates. [Rust target documentation](https://doc.rust-lang.org/rustc/platform-support.html) distinguishes testing/build guarantees by tier. [Playwright's language documentation](https://playwright.dev/docs/languages) illustrates why browser-domain language and testing ecosystem fit deserves explicit evaluation. Neither source establishes Plectarium-family performance or portability.

**Owner / example / failure:** Capability Architecture Lead in each repository. Iris may select a Playwright-native ecosystem while Verity retains Rust. Rewriting a working specialist solely to share serializers adds migration risk without satisfying an unmet domain need.

**Acceptance / next action:** Each language decision names representative workloads, clean-host/offline install, exact support matrix, strict schema/identity behavior, cancellation/resource limits, dependency-update policy, maintainers, and a measured spike only where leading alternatives remain close. No product-wide measurements are claimed here. **Reconsideration:** measured packaging, security, performance or staffing costs materially change the comparison. Depends on A10; consumer pins and existing engines remain unchanged.

<a id="FQ-010"></a>
## FQ-010 — Generic harness provider contract version

**Existing answer / remaining issue:** Octon governs trust/invocation/downstream authority; capabilities remain external producers. Provider classes and permissions are provisional. A read-only UCA provider contract cannot silently stand for execution-heavy Titra, browser Iris or runtime Echo.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Reuse a read-only provider contract unchanged | Lowest adapter cost and one consumer path. | Ineligible if it omits execution, credential, environment, cancellation or resource needs and therefore hides effects. |
| One generic powerful tool/RPC or shell provider | Maximum apparent flexibility and few adapters. | Ineligible when it bypasses typed plans or grants arbitrary effect authority; creates exactly the hidden runtime coupling the family rejects. |
| Thin versioned provider profiles with explicit classes, typed operations and permission requirements | Preserves capability engine contracts while allowing different harness policies and controlled environments. | Requires adapter qualification and explicit unsupported cases; class vocabulary is not itself enforcement. |

**Selection:** Third option, with existing read-only contract retained only for operations it truthfully represents. A provider adapter carries qualified identity, discover/plan/execute/inspect contracts, exact plan and accepted permission bindings, durable result references, completion/diagnostics, cancellation and recovery receipts. Unknown classes or required controls are rejected. The harness owns any task/decision record and approval; the producer does not import harness state or autonomously chain privileged steps. A consumer of evidence does not inherit the upstream producer's permissions.

**Disposition recommendation:** **Deferred for evidence** for a common provider contract version. The direction is decision-ready, but actual Octon compatibility and version selection require the named UCA + Verification + UI/Runtime provider pilots and Octon owner review. No Octon repository/API compatibility was verified in this bounded investigation.

**Owner / example / failure:** Octon Integration Lead and capability maintainers; Plectarium maintains its own adapter consuming the same standalone contracts. A Titra plan requesting tests cannot fit a profile promising static-only reads; refuse or select an explicitly qualified execution profile. A provider must not inherit full CI credentials because CI launched it.

**Acceptance / next action:** Inventory the exact current Octon provider contract and successor policy; create one read-only, one execution and one UI/runtime pilot with denied effects, unsupported controls, cancellation, duplicate/recovery reporting and imported untrusted output cases. Include at least one non-Octon consumer before any shared abstraction claim. Obtain architecture/security review for changed provider semantics. **Reconsideration:** actual host contracts prove profile reuse impossible or needless; retain separate adapters when that is simpler. Depends on A03/A07/A08, FQ-003/006, and implemented producers.

<a id="FQ-011"></a>
## FQ-011 — Common Agent Skill packaging generator

**Existing answer / remaining issue:** FAM-025 and skill conventions accept canonical sources plus generated thin adapters. The open issue is a common generator and host interoperability, not whether to allow host-specific semantic forks. Four-host install/routing evidence is required; shared extraction also remains under DEC-0002/FAM-028.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Hand-maintained full skill copy per host | Easy first installation; maximum host customization. | High drift and inconsistent permission/completion meaning; conflicts with established canonical-source policy. |
| One unadapted package everywhere | Minimal build tooling and no source duplication. | A format specification does not prove host installation/routing behavior or identical metadata support. |
| Canonical portable skill plus generated minimal host metadata and conformance checks | Preserves invariant content, allows supported host differences, reproducible release assets. | Requires host-version test matrix and generator maintenance; a shared generator is premature before repeated real use. |

**Selection:** Third option, using repository-local deterministic generation until common code is justified. One primary skill per capability remains the default; extra skills need distinct routing evidence. Do not put engines, credentials, installs, or downstream authority into skills. Generator outputs retain source/version/digest provenance; host-specific metadata may narrow tools but cannot grant authority absent from the actual host/task policy.

**Disposition recommendation:** **Deferred for evidence** for a common generator; accepted canonical-source/generated-adapter design is reaffirmed. The four-host evidence gate and extraction ADR remain unsatisfied.

**Evidence / owner:** Agent Interface Lead with capability maintainers. The [Agent Skills specification](https://agentskills.io/specification) defines format and marks `allowed-tools` experimental with host variation. Format conformance alone is weaker than installing, routing and behaving correctly in real hosts. No four-host tests were run.

**Example / failure:** Verity's canonical skill recognizes both “Verity” and its descriptive purpose and invokes the same independent CLI; each tested host gets only needed package metadata. A host's permissive tool metadata must not turn a partial result into completion or install a missing binary under pressure.

**Acceptance / next action:** Select four actual supported hosts/versions with owners; record installation, positive/negative/collision routing, no-skill baseline, exact invocation, denied permissions, missing tools, partial completion, no-alias, nonmutation and handoff tests. Regenerate twice and compare invariant content digests; retain failing hosts as unsupported. Only then propose common-generator extraction with measured duplication and lower total maintenance. **Reconsideration:** host divergence forces semantic duplication or measured local generators show repeated stable common needs. Depends on FQ-004, A02/A06, implemented interfaces; host names alone are not test evidence.

<a id="FQ-012"></a>
## FQ-012 — Family packet licensing

**Existing answer / remaining issue:** Source licensing observations do not license the family packet. The current source explicitly requires Project Owner choice after legal/IP review. This task grants no public redistribution or license-change authority.

| Option | Advantages | Disadvantages / target fit |
| --- | --- | --- |
| Apache-2.0 for independently owned packet prose, schemas, seeds and future permitted tooling | One permissive policy for implementations and generated material; explicit patent and notice terms support reuse. | Owner must establish rights and contributor policy; inherited third-party material may require distinct treatment. |
| CC BY 4.0 for prose plus Apache-2.0 for code/schemas | Familiar documentation license with explicit attribution, and software-specific terms for code. | Mixed seed files create boundary and attribution bookkeeping; no demonstrated need for two licensing regimes. |
| Keep redistribution unavailable pending owner review | Correct interim posture; avoids granting rights the project may not own. | Prevents the desired ecosystem contribution/reuse model and is not a mature public-distribution answer. |

**Selection / disposition recommendation:** **External decision required.** Prefer a single Apache-2.0 license for independently authored, owned family content and generated seeds, with explicit exceptions/NOTICE inventory for material that cannot be licensed that way. Keep current distribution restrictions until the Project Owner and qualified legal/IP reviewer decide. This is an architectural recommendation for reuse and operational simplicity, not a legal determination or license adoption.

**Evidence / limitation:** The [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0) and [CC BY 4.0 legal code](https://creativecommons.org/licenses/by/4.0/legalcode.en) were inspected as primary terms; neither proves this repository's chain of title, copyright ownership, compatibility of copied material, or intended commercial policy. The family [licensing register](../../../standalone-capability-family-packet-v1/research/licensing.md) already requires source-specific review.

**Owner / example / failure:** Project Owner with qualified legal/IP review. Generated independently authored JSON schemas and starter scripts should have a clear reusable license. Relabeling copied share-alike prose or third-party fixtures as Apache-2.0 would be invalid without a rights basis; a parent LICENSE cannot erase such obligations.

**Acceptance / next action:** Inventory each source/import/fixture/seed and provenance, identify author/contributor rights and external notices, select outbound license plus contribution policy and generated-output markings, obtain explicit owner/legal decision, then make the scoped license/NOTICE change in the owning repository. No license file is added here. **Reconsideration:** rights review or business policy requires a split scheme or excluded assets. This is the exact external decision; technical design work need not wait for it.

<a id="A06"></a>
## A06 — What permits stabilization or extraction

Stabilization and extraction have different claims. A schema can stabilize when real producers and consumers demonstrate durable semantics and migrations, without any shared executable package. Conversely, duplicated serialization code is not proof that shared domain meaning is stable.

Retain independent implementations as the baseline. Prefer a conformance corpus and explicit compatibility profiles before a runtime. A small library for deterministic identity or validation may later be viable; a universal lifecycle/permission runtime is ineligible until it independently satisfies the accepted extraction gate and does not move authority or domain semantics. Extraction must show repeated implementation in at least three real capabilities, an independently versioned API and owner, capability-specific extension support, a non-Octon consumer, upgrade/rollback tests, measurable reduction in total maintenance (including bindings, packaging, vulnerability response and migration), architecture/security review, and an accepted family ADR. No arbitrary line-count saving establishes that case. The three named production integrations remain the FQ-001 gate; do not replace them with three toy adapters.

The counterfactual test is whether removing the shared package would leave each capability's contract and domain meaning intelligible and independently releasable. If extracting a helper requires synchronized engine releases or a mandatory suite service, it fails the intended target even if it removes code duplication. Reconsider after implemented multi-capability evidence changes the accepted no-promotion comparison, not merely after documentation convergence.

## Dependency-ordered family handoff

These are work packages for the owning repositories, not authorization to execute effects. The coordinating lead should route these into the integrated backlog rather than create duplicate execution programs.

| Work | Owner / dependencies | Completion criterion |
| --- | --- | --- |
| FB-01 — Record and adopt bounded design decisions | Family lead; TASK-0015 baseline | Final per-question disposition, required review limits and integrated cross-repository references; no altered schema pins. |
| FB-02 — Implement independent producer foundations | Verity/Titra/Ortha owners; their existing accepted task/review processes | Real usable direct CLI/CI operations, inspect/export/doctor, truthful denied/unavailable completion, qualified installation and isolation; production maturity separately established. |
| FB-03 — Native result imports and semantic equivalence corpus | Evidence Systems Lead and consumer owners; FB-02 | Two non-UCA bundle implementations plus aggregator exercise immutable binding, original evidence preservation, stale/conflicting/missing data and direct/suite equivalence. |
| FB-04 — Discovery and provider pilots | Interface/Octon leads and suite catalog; FB-02, bounded names | Two-capability local/OCI/Octon transport results; UCA+Verification+UI/Runtime provider cases; all controls/refusals explicit. |
| FB-05 — Signing and production-observation qualification | Security/Provenance and domain owners; threat models, explicit pilot authorization | Real CI/Octon signing flows and verified offline trust recovery; each production read profile separately threat-modeled, pilot-tested and accepted. |
| FB-06 — Freshness and completion study | Evidence Systems Lead / Family Architecture; FB-03 | Per-capability material-change policies and three implemented completion models; later Sibyl release experiments follow accepted sequencing. |
| FB-07 — Public names, packaging and four-host skills | Capability Product/Interface owners; stable independent interfaces | Current collision/ownership evidence, owner-selected public coordinates, four actual host install/routing/behavior receipts and deterministic generator outputs. |
| FB-08 — Stabilization ADR | Family Architecture + Security + first three maintainers; FB-02 through relevant FB-07 evidence | Production Verity/Titra/Ortha integration evidence, every v3 divergence disposition, compatible profile/migration/rollback corpus and specific approval; v1 only after acceptance. |
| FB-09 — SDK/common-generator extraction evaluation | Family Architecture; stable semantics and repeated implemented need | Demonstrated reduction in total complexity, non-Octon consumer, independent version/owner/migration plan and accepted extraction ADR; rejection remains a valid outcome. |
| FB-10 — Owner licensing decision | Project Owner/legal; source and rights inventory; independent of product build | Explicit outbound/contribution/generated-output terms and scoped license/NOTICE adoption before intended redistribution. |

## Integrity and claims at handoff

The investigator wrote only this analysis and its source register. All normative contracts, checksum pins, packet ADRs, capability implementations and historical comparison artifacts remain unchanged by these edits. The coordinator owns task/decision/routing/integrity updates and final validation. JSON source parsing and relative-link checks can validate document structure; neither proves implementation behavior, interoperability, production security, signing trust, public-name availability or legal clearance.

Executed on 2026-09-26: a local structural check verified all twelve unique ordered FQ headings, every question's option table/selection/acceptance/reconsideration fields, all relative links, JSON source-register parsing and unique source IDs. `git diff --check` passed. These checks did not run the repository's full integrity refresh/validator; that remains the coordinating lead's responsibility after integration and source freeze.
