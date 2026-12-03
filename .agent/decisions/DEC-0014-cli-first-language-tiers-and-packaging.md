---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0014",
  "title": "Adopt a CLI-first default interface, two language tiers and zero-runtime-setup packaging as family engineering guidance",
  "status": "accepted",
  "previous_status": "proposed",
  "created_at": "2026-12-03",
  "authority_source": "Project owner decisions of December 3, 2026 adopting a CLI + structured JSON + thin Agent Skill default, two language tiers, zero-runtime-setup packaging and two release templates; bounded to local family engineering guidance, with licensing, namespace, signing and child-repository gates retained.",
  "supersedes": null,
  "successor": null
}
---

## Problem and alternatives

DEC-0008 accepted FQ-009 with no mandatory family language and left each owner to choose. Source observed on 2026-12-03 spans Rust, Go, Python and Swift, with a native GUI pilot, an internal MCP bridge and host wrappers beside the CLIs, single-patch interpreter pins such as `==3.14.0`, and a Poppler binary the user must supply. Each added toolchain or surface multiplies packaging, signing and support work without adding domain value.

| Alternative | Benefit | Cost / selection |
|---|---|---|
| Leave FQ-009 fully open | No change for owners | Toolchains, surfaces and release machinery keep multiplying; not selected |
| Mandate one language | One toolchain | Forces engine rewrites and loses domain libraries; already declined by FQ-009 and not reopened |
| Unify through a shared runtime or SDK | Common code | Fails the deferred extraction gate (three implemented capabilities and an accepted family ADR); not selected |
| Two preferred tiers, one default interface, a uniform outer shell and two release templates | Bounded toolchains and predictable installs while engines stay independent | Owners carry bounded alignment tasks; selected |

## Accepted local adoption

Maintain [interface, language and packaging guidelines](../../docs/development/interface-language-and-packaging-guidelines.md) as local family engineering guidance. It records four owner decisions:

1. **Default interface.** Deterministic CLI + structured JSON + thin Agent Skill for initial and mature releases. MCP servers, hosted APIs, standalone language SDKs and native desktop/OS GUIs are deferred until concrete, demonstrated user demand supports a separate owner decision. A skill documents only implemented, verified CLI operations. Importing an engine that is already a clean Python or Go package remains a side effect, not an SDK product line.
2. **Visual and approval workflows.** Self-contained CLI-generated HTML, PNG, PDF and WAV artifacts, plus human confirmation through the owner's protected `confirm`, `review` or `verdict` path binding decision, scope, verdict and exact reviewed bytes, optionally with a read-only, one-shot `127.0.0.1` review page whose nonce and listener expire on use, timeout or cancellation. No native GUI applications.
3. **Four rules.** Rust for new compiled work (Go retained for Daedala) and Python targeting `>=3.12,<3.15` where domain libraries justify it (with published `requires-python` matching qualified versions, exact pins in release lockfiles/bundles, and documented FQ-009 owner exceptions preserved when neither tier fits). Releases deliver self-contained native executables or bundled Python runtimes needing no manual runtime setup, with complete-inventory `SHA256SUMS`, required third-party notices and archive-level authentication when required. Engines stay independent behind one outer archive layout, one baseline CLI and a planned, optional Ed25519 offline license-verifier specification defining signed payload, product scope, independently provisioned issuer key, offline validity limits and negative vectors. Two release templates replace per-repository release machinery.
4. **Adoption.** New capabilities follow the day-one checklist. Active code-bearing repositories adopt through lightweight `AGENTS.md` or dossier pointers and bounded owner tasks. Packet-only seeds stay untouched until code-bearing implementation begins.

The guideline also records, as dated intent and not as implemented state, the owner direction for Tavola (retire the macOS Swift/AppKit pilot GUI; port its compact core to a Rust CLI with a proof-board generator, read-only loopback review view and retained host-refusal confirmation control) and Bozzetta (retire `hosts/` and `bozzie_mcp.py` in favor of the `bozzetta` CLI and `skill/SKILL.md` in the user's own harness). Both remain owner-repository work.

## Retained gates and consequences

This additive local decision refines FQ-009 from open selection to two preferred tiers; it supersedes no accepted record. It changes no normative family packet byte, schema, consumer pin or invariant, and no extraction gate of the [shared SDK/framework policy](../../standalone-capability-family-packet-v1/docs/future-shared-sdk-policy.md): the outer shell is a contract with per-tier native implementations, not a shared runtime. FAM-032, standalone local-first operation and no transport privilege are preserved.

It creates no permission to modify a child repository without an owner-scoped task, and no release, publication, signing key, tap, image or template. Licensing selection ([DEC-0009](DEC-0009-trust-production-and-licensing-gates.md) FQ-012), signing trust roots (DEC-0009 FQ-005) and public namespace reservation ([DEC-0008](DEC-0008-independent-interfaces-and-language-policy.md) FQ-004) remain retained gates; the license-verifier seam is mechanism, not license policy. Acceptance evidence, review and harness validation are recorded by the owning task, not asserted here.

Owner: family engineering documentation; capability owners govern their tier choice, interfaces and migrations. Reconsider when demonstrated demand justifies a deferred surface, a domain fits neither tier, or measured bundling and signing cost outweighs the setup it removes.
