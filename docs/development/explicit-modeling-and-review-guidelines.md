# Explicit modeling and bounded review guidelines

**Status:** Local family engineering guidance. These are descriptive engineering practices for building and reviewing Plectarium capability repositories, not new normative family contracts, runtime dependencies, or permission grants. Each repository's accepted packet, `AGENTS.md`, `.agent/` governance, and bounded task authority prevail.

Use this guide to reduce state, domain-modeling, lifecycle, and reliability defects without introducing boilerplate, unsolicited refactors, or unnecessary dependencies.

## Core principle: make illegal states unrepresentable

Implicit state machines and loosely typed models—scattered booleans (`is_loading`, `is_error`, `is_done`), open status strings, nullable fields with unwritten coupling, and catch-all error flags—hide combinatorial bugs, stuck states, and missed cleanup paths.

Prefer explicit, language-idiomatic modeling when a single representation can rule out invalid combinations:

| Technique | Look for | Lightest language-native remedy |
| --- | --- | --- |
| Explicit state machines | ≥ 3 interdependent flags/status strings, sequential modes with error/retry/cleanup paths, or critical authority/persistence/workflow lifecycles | Rust `enum` + exhaustive `match` / typestate; Python `Enum` + tagged dataclasses / union states; Go typed state enum + explicit transition function; TS discriminated union |
| Discriminated unions / sum types | Booleans + optional fields that allow impossible combinations (e.g., `loading=true` with both `data` and `error` populated) | Single tagged union encoding only legal payload combinations |
| Stronger domain types | Primitive obsession (raw `str`/`String`/`int` for IDs, digests, paths, scopes, money, or versions) where invalid values cross boundaries easily | Small newtypes, branded types, or validated value objects constructed at trusted boundaries |
| Explicit error types | Boolean success flags, stringly-typed errors, or catch-all exception swallowing in critical paths | Typed `Result` / closed error enums / explicit refusal variants |
| Reducing boolean blindness | Multiple independent booleans that represent mutually exclusive modes | Collapse into one closed enum or tagged union |
| Sealed / closed sets | Open string statuses, event names, or reason codes that can drift out of sync | Closed enums, `Literal` unions, or sealed registries |
| Explicit invariants | Unwritten business or safety rules living only in prose or tribal knowledge | Boundary assertions, private/validated constructors, and concise invariant comments; escalate to formal model checking only for high-risk concurrent or financial/authority flows |

## Two operating modes (preventing scope creep)

Do **not** run open-ended opportunity hunts during normal feature or bugfix tasks. Separate day-to-day implementation from discovery sweeps:

1. **Standing design rules (during normal implementation):**
   - Apply the techniques above *only* to new code or code already inside the active task's permitted surface.
   - Prefer the lightest language-native construct. Never add a state-machine or modeling library (such as XState) for simple two-state toggles, trivial loading flags, or linear helpers.
   - Keep wire and contract boundaries explicit: in Python, `(str, Enum)` / `StrEnum` subclasses preserve string equality internally, but strict contract validators checking `type(value) is str` will reject enum instances—emit plain `.value` strings when populating serialized or JSON contract payloads.
   - Keep diffs bounded to the active task; note out-of-scope structural smells briefly rather than refactoring them inline.

2. **Dedicated bounded review / audit passes (pre-merge or periodic sweeps):**
   - **Analyze and report first—never edit immediately.** For each candidate, report:
     1. Current flags, states, types, or unwritten rules involved
     2. Observed transitions and concrete impossible, stuck, or drift risks
     3. Recommended lightest remedy (or explicit recommendation to leave alone)
     4. Estimated complexity and required characterization tests
   - **Selectivity threshold:** Recommend refactoring only when there is clear risk of impossible/stuck states, recurring bugs, boundary/security confusion, or high-impact failure modes (≥ 3 interdependent flags/modes, multi-step flows with error/retry/cleanup, or critical authority/storage/protocol paths). Default to leaving simple cases alone.
   - **Verification gate:** Lock in existing behavior with characterization or adverse tests before refactoring. Verify invariants after the change.

## Adjacent high-ROI review categories

Apply the same selectivity and analysis-first discipline to adjacent risk areas matched to the repository's profile:

- **Verifiability & testability:** Critical paths that cannot be exercised deterministically without full-system setup; missing characterization or negative/refusal tests.
- **Resource & lifecycle hygiene:** Missing cleanup for file descriptors, locks, temp directories, subprocesses, timers, or cancellation paths; unbounded growth or leaks.
- **Idempotency & retry safety:** External side effects, writes, publication steps, or state transitions that are unsafe under retry, interruption, or concurrent invocation.
- **Security & authority boundaries:** Missing fail-closed checks, untrusted path/symlink/input handling, secret leakage in logs/diagnostics, or implicit authority escalation.
- **Observability gaps:** Silent failures or critical flows lacking structured diagnostics, reason codes, or provenance needed to diagnose failures.
- **Resilience patterns:** Missing timeouts, bounded budgets, or graceful degradation on external I/O and subprocess calls.
- **Architectural clarity & agent navigability:** Shallow pass-through wrappers, unclear module ownership, or high coupling that forces readers to traverse many files to understand one invariant.

Avoid standing hunts for speculative micro-optimizations, pure style/naming churn, premature abstractions, or blanket formal verification.

## Lightweight domain modeling (selective ontology)

Treat domain modeling / ontology work as a higher-order, selective step—not a default requirement:

- **When to propose it:** Only when multiple modules or specialists repeatedly invent inconsistent names, relationships, or constraints for the same domain concepts, causing recurring orientation cost or semantic drift.
- **Lightest effective form:** Typed domain entities in code paired with a short, maintained Markdown/YAML concept map (key entities, relationships, allowed transitions, and competency questions). Avoid heavy formal ontology stacks (e.g., OWL or standalone graph databases) unless a concrete product requirement justifies them.
- **Review requirement:** Any agent-drafted concept map must be reviewed against owner contracts before adoption so it does not become a second, stale source of truth.

## Specialist tools (optional, never mandatory)

- **Stack-specific statechart tools** (such as Stately / XState skills) may be used selectively in TypeScript/JavaScript UI or workflow codebases where nested/parallel states, timers, or visual/model-checked flows add clear value.
- **Formal model checkers** (such as TLA+ or property-based state-machine testing) are reserved for high-risk protocols, concurrency, or recovery invariants where unit tests are insufficient.
- In Rust, Python, and Go capability engines, language-native type modeling and deterministic adverse fixtures remain the primary default.
