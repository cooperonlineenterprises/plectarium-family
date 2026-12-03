# Plectarium Capability Family

This repository is the independent authority home for the Plectarium
capability family. It governs family-level identity, invariants, architecture,
narrow interoperability contracts, capability generation seeds, conformance
fixtures, and family release records. It contains no capability engine and no
Plectarium control-plane implementation.

Plectarium is a suite of specialist tools in the Octon ecosystem. These remain
separate concerns:

| Concern | Authority home |
|---|---|
| Family constitution and shared contracts | This repository |
| Suite product experience and control plane | Independent `plectarium` repository |
| Capability semantics and releases | Each independent capability repository |
| Developer checkout/bootstrap coordination | Independent workspace repository |
| Harness-specific governance | The relevant harness repository |

## Repository map

- [`standalone-capability-family-packet-v1/`](standalone-capability-family-packet-v1/README.md)
  is the authoritative versioned family packet.
- [`imports/historical/`](imports/historical/) preserves accepted historical
  source bytes with explicit provenance and limitations.
- [`.agent/`](.agent/START_HERE.md) contains the live, non-authorizing project
  harness and work records.
- [`.agents/`](.agents/README.md) contains optional constrained agent
  capabilities.
- [`project-dossier/`](project-dossier/README.md) separates intended state,
  dated observations, conformance, plans, provenance, validation, and handoff.

## Ecosystem specialist identities

**Bozzetta · Generative Design Intelligence** helps creators design and refine interactive websites, editing tools, and browser games. **Bozi** is its representative clay bot. Its owner runs a standalone pilot. [Bozzetta and Bozi](BOZZETTA_IDENTITY.md) · [Specialist vocabulary decision](.agent/decisions/DEC-0011-bozzetta-and-specialist-vocabulary.md)

## Accepted design-stage identities

[Eupora · Explore possible approaches](EUPORA_IDENTITY.md), pronounced yoo-POR-uh, is the accepted identity
of the Option Space Model design-stage project: “Eupora develops the possibilities.”
[Gnomia · Weigh options against your priorities](GNOMIA_IDENTITY.md), pronounced NOH-mee-uh, is the accepted identity
of the Deliberative Decision Model design-stage project. The supporting
pairing is “Eupora develops the possibilities. Gnomia discerns what they justify.”
These local identity notes create no implementation, generation seed,
normative packet member, or release.

## Validation

Run from this repository root. No dependency installation is authorized by
these commands.

```text
python3 -B .agent/scripts/validate.py --check
python3 -B -m unittest discover -s .agent/tests -p 'test_*.py'
"${PLECTARIUM_PACKET_PYTHON:-python3}" -B standalone-capability-family-packet-v1/scripts/validate-packet.py
```

For a high-assurance integrity refresh, run only the designated writers after
all source edits and packet change control are complete, then rerun the
read-only checks:

```text
"${PLECTARIUM_PACKET_PYTHON:-python3}" -B standalone-capability-family-packet-v1/scripts/validate-packet.py --refresh-projections --write-manifest --refresh-checksums
python3 -B .agent/scripts/refresh.py --refresh
python3 -B .agent/scripts/validate.py --check
```

The packet validator requires PyYAML and `jsonschema`. Select an interpreter
explicitly with `PLECTARIUM_PACKET_PYTHON`; `python3` is the fallback. The
family home may provide an untracked local binding, while tracked commands
remain host-neutral.

## Current readiness

The high-assurance repository foundation is adopted and validated under
`.agent/tasks/TASK-0001-family-repository-foundation.md`; exact private initial
publication is completed under `TASK-0002`. The closure commit's own equality
is verified as direct post-commit evidence. This setup does not establish
product, security, compliance, release, or production readiness.

## Architecture decision pass

For new reuse or decomposition proposals, use the maintained
[reuse and responsibility-boundary guideline](docs/development/reuse-and-boundary-guidelines.md).
Its local adoption under [DEC-0010](.agent/decisions/DEC-0010-reuse-boundary-guidance.md)
distinguishes helpers, components, capabilities, handoffs and import profiles;
existing family and affected-owner acceptance gates remain in force.

For explicit state/domain modeling and bounded code-review practices across
capability repositories, use the maintained
[explicit modeling and review guidelines](docs/development/explicit-modeling-and-review-guidelines.md).

For CLI-first interfaces, language selection and zero-runtime-setup delivery,
use the [interface, language, and packaging guidelines](docs/development/interface-language-and-packaging-guidelines.md)
adopted locally under [DEC-0014](.agent/decisions/DEC-0014-cli-first-language-tiers-and-packaging.md).

For shared release workflow templates, the uniform archive and baseline CLI
contract, and the optional post-quantum (`ML-DSA-87` / FIPS 204) offline
license verifier specification and conformance vectors, use the
[packaging and release index](docs/development/packaging-and-release/README.md)
adopted locally under [DEC-0015](.agent/decisions/DEC-0015-release-templates-archive-contract-and-license-verifier.md)
and [DEC-0016](.agent/decisions/DEC-0016-post-quantum-cryptography-transition.md).

See [family decisions, coverage and follow-up](docs/architecture/2026-09-26/README.md)
for the 2026-09-26 local design pass. Adoption, implementation and qualification
are recorded separately; existing schema versions and consumer pins are preserved.

Independent verification and finding-based corrections are recorded in
[the verification handoff](docs/architecture/2026-09-26/verification/README.md).
