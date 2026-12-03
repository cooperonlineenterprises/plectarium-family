---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0015",
  "title": "Adopt local release templates, uniform archive/CLI contract and optional offline license verifier specification",
  "status": "accepted",
  "previous_status": "proposed",
  "created_at": "2026-12-03",
  "authority_source": "Project owner Phase 3 direction of December 3, 2026 authoring the uniform release archive/CLI contract, optional Ed25519 offline license verifier specification and public conformance vectors, and Template A/B release engineering kit; bounded to local family engineering assets with all packet, child-repository, licensing, signing, namespace and publication gates retained.",
  "supersedes": null,
  "successor": null
}
---

## Problem and alternatives

[DEC-0014](DEC-0014-cli-first-language-tiers-and-packaging.md) established the CLI + structured JSON + thin Agent Skill default, two preferred language tiers, uniform outer shell, optional offline Ed25519 license seam and two reusable release templates, while deferring authoring those artifacts to separate scoped work. Without concrete specifications, conformance fixtures and pinned templates, independent capability repositories risk diverging on `SHA256SUMS` formatting, baseline CLI contracts, strict Ed25519 verification and release safety gates.

| Alternative | Benefit | Cost / selection |
|---|---|---|
| Leave each capability repository to author its own release pipeline and verifier spec | Maximum local freedom | Multiplies CI supply-chain bugs, archive incompatibilities and Ed25519 edge-case drift; not selected |
| Extract a shared runtime SDK or cross-language verifier library | Single compiled code path | Violates the **Deferred** extraction gate in `future-shared-sdk-policy.md`; not selected |
| Maintain local specifications, public conformance vectors and exact-commit vendored release templates in `plectarium-family` | One contract, zero runtime coupling and independently decoupled capability releases | Owners vendor and exercise templates in their own repos; selected |

## Accepted local adoption

Maintain the [packaging and release kit](../../docs/development/packaging-and-release/README.md) as local family engineering specifications, conformance fixtures and build-time templates implementing the deliverables planned by DEC-0014 Rules 2–4:

1. **Uniform archive and baseline CLI contract** ([archive-and-cli-contract.md](../../docs/development/packaging-and-release/archive-and-cli-contract.md)): closed top-level archive layout, `<tool>-<version>-<platform>/` wrapper or flat payload root, strict complete-inventory `SHA256SUMS` (excluding only itself), mandatory `THIRD_PARTY_NOTICES/` whenever third-party components are bundled, native executable entry point (`bin/<tool>` on POSIX, `bin/<tool>.exe` on Windows—script launchers such as `.cmd`/`.bat`/`.ps1` are nonconforming because shell argument re-parsing breaks direct argv), and baseline CLI probes (`--version`, `--version --json`, `doctor --json`, `discover --json` matching pre-execution validated `manifest.json` with verbatim disclaimer, and invalid-option exit `2` with empty stdout and stderr diagnostic).
2. **Optional Ed25519 offline license verifier v1** ([offline-license-verifier-spec.md](../../docs/development/packaging-and-release/offline-license-verifier-spec.md)) and **public conformance vectors** ([license-verifier-vectors/](../../docs/development/packaging-and-release/license-verifier-vectors/README.md)): domain-separated canonical UTF-8 JSON envelope, strict RFC 8032 Ed25519 verification rejecting `S >= L` and all identity, small-order and mixed-order points, independently provisioned `(issuer_id, key_id)` pins, zero-skew UTC validity boundaries, deterministic 12-step error ordering, native Rust/Go/Python implementation sketches (no shared library or FFI), and an executable stdlib + OpenSSL >= 3.0 conformance runner verifying 100 license vectors, 88 raw signature checks and 14 strict point checks.
3. **Vendored release engineering templates** ([templates/](../../docs/development/packaging-and-release/README.md#index)):
   - `template-a-compiled-release.yml` (Rust/Go compiled binary releases with static Linux, OS-only macOS and PE32/PE32+ import + delay-import Windows audits).
   - `template-b-python-bundle-release.yml` (relocatable `python-build-standalone` + locked wheel + native binary bundles on the four POSIX platforms; `windows-x86_64` is rejected until a qualified native `.exe` launcher exists).
   - `homebrew-formula-compiled.rb.tmpl`, `homebrew-formula-python.rb.tmpl`, `Containerfile.compiled.tmpl`, `Containerfile.python.tmpl` and POSIX offline verifier `verify-release-archive.sh`.
   - Both workflows default to read-only `contents: read` dry runs, require exact commit-pinned vendoring (`TEMPLATES.sha256` covering the executing workflow), gate all signing and publication on an allowlisted release event plus remote tag-to-commit equality, and order OCI image builds and pushes behind signing when signing is enabled.

## Retained gates and consequences

This additive local decision extends [DEC-0014](DEC-0014-cli-first-language-tiers-and-packaging.md) and supersedes no accepted decision. It changes no normative byte, schema, consumer pin or invariant of [standalone-capability-family-packet-v1](../../standalone-capability-family-packet-v1/README.md), and keeps the [shared SDK/framework policy](../../standalone-capability-family-packet-v1/docs/future-shared-sdk-policy.md) **Deferred**.

It creates no permission to modify any child repository without an owner-scoped task, and creates no live workflow run, release, tap, OCI image, signing key or license selection. Public namespace/tap/registry reservation ([DEC-0008](DEC-0008-independent-interfaces-and-language-policy.md) FQ-004), real signing trust roots and capability-result trust ([DEC-0009](DEC-0009-trust-production-and-licensing-gates.md) FQ-005), and legal license selection and third-party redistribution review (DEC-0009 FQ-012) remain retained gates. Review and verification evidence are recorded by [TASK-0021](../tasks/TASK-0021-release-templates-and-offline-license-verifier.md), [REV-0015](../reviews/REV-0015-release-templates-and-offline-license-verifier.md) and [EVD-0030](../evidence/EVD-0030-release-templates-and-offline-license-verifier.md).

Owner: family engineering documentation; independent capability owners govern adoption, vendoring, hosted Actions qualification and release authority. Reconsider when hosted Actions dry runs reveal runner incompatibilities, when a qualified native Windows Python launcher enables the Windows leg in Template B, or when three implemented capabilities justify revisiting the shared SDK gate.
