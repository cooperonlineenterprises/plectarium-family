---
{
  "schema_version": "harness.decision.v1",
  "id": "DEC-0012",
  "title": "Adopt descriptive explicit modeling and bounded review engineering guidance",
  "status": "accepted",
  "previous_status": "proposed",
  "created_at": "2026-11-30",
  "authority_source": "Current operator request of November 30, 2026 for family-level explicit state/domain modeling and bounded review guidance with active-repository adoption.",
  "supersedes": null,
  "successor": null
}
---

## Problem and alternatives

Coding agents left with open-ended refactoring prompts tend to either leave implicit state machines and loosely typed domain boundaries unaddressed or over-engineer simple flags with unnecessary libraries and scope-creeping diffs. Duplicating long standing prompts across all capability repositories risks drift and adds noise to design-only repositories.

## Accepted local adoption

Maintain [explicit modeling and review guidelines](../../docs/development/explicit-modeling-and-review-guidelines.md) as local family engineering guidance, routed from `AGENTS.md`, `README.md`, `.agent/START_HERE.md`, `.agents/skills/change-review/SKILL.md`, and root `WORKSPACE.md`.

The guidance establishes two operating modes: concise, language-native explicit modeling for new or modified code within an active task's permitted surface, and separate analyze-first bounded review passes with strict selectivity thresholds and characterization-test gates. It also covers adjacent high-ROI review categories (testability, lifecycle hygiene, idempotency, security boundaries, observability, resilience, and architectural clarity) and treats lightweight domain modeling / concept maps as selective rather than mandatory.

## Retained gates and consequences

This additive local decision changes no normative family contract, packet pin, schema, or repository authority boundary. Active code-bearing repositories adopt it via lightweight pointers in `AGENTS.md` and `.agents/skills/change-review/SKILL.md` (or dossier model supplements where `AGENTS.md` and skill files are hash-pinned, as in Verity); design-only repositories remain untouched until code-bearing implementation begins.
