# The Contract (`spec/`)

This directory is **the authoritative contract** for the project — the output of
Phase 1 of the [strategic plan](../docs/workflow_strategic_plan.md). Implementation
must match it exactly; when they disagree, the drift is resolved in the same
commit (see Step 3.2). It starts as a skeleton; you fill it for your project.

> This is a template. Replace the placeholder content in each file with your
> project's real requirements and contract. Keep the *structure and conventions* —
> they are what make the contract navigable, traceable, and enforceable.

## Layout

```
spec/
  README.md            ← this file (conventions + how to work in here)
  manifest.toml        ← START HERE: the routing index of requirements, foundation docs, and units
  requirements/        ← Step 1.1: observable, id'd requirements (functional + non-functional)
    README.md          ← the requirement id scheme and template
  foundation/          ← cross-cutting contract: architecture, shared types, testing strategy
    README.md          ← what belongs here
  units/               ← one file per unit (component/module/service), using the per-unit template
    _TEMPLATE.md       ← copy this to author a new unit
```

## Conventions (these make the contract authoritative and testable)

- **Numbered sections.** Headings are numbered (`## 1. Interface`, `### 1.1
  …`) so any section can be cited precisely (e.g. `spec/units/foo.md §1.2`) from
  Stories, commits, and reviews.
- **Routing index.** `manifest.toml` is the single "start here." It lists every
  requirement, foundation doc, and unit, plus each unit's dependencies. Read
  only what a unit declares — not the whole tree.
- **Per-unit template.** Every unit is specified the same way (`units/_TEMPLATE.md`),
  so units are easy to review and navigate.
- **Match exactly.** The contract's named types, signatures, and semantics are
  reproduced exactly in code. Inventing "equivalent" alternatives is forbidden;
  a forced deviation needs a concrete technical reason, documented and flagged.
- **No deferral.** No `TODO`, `FIXME`, `future`, `P2`, or similar in the
  contract. Everything mentioned is fully specified. Unclear design is resolved
  with the human, not deferred. (The contract-validate Gate scans for these.)
- **No guessing external APIs.** Never fabricate names/signatures for external
  dependencies. Verify against authoritative sources, and keep **verified
  reference material** for dependencies whose APIs are easy to get wrong (see
  below). If you cannot verify, say so.
- **Traceability.** Every requirement id maps to ≥1 contract section, and every
  section traces back to a requirement. Breaks are defects.

## Verified reference material for external dependencies

AI agents' recall of third-party library APIs is frequently wrong or stale. When
the contract (or implementation) depends on an external library's API, keep a
short, *verified* reference for that library in
`foundation/references/<library>.md` and require it to be loaded before working
on anything that uses that library. This replaces guesswork with a checked
source. (How you load/enforce it is wired in
[`../agent-harness/`](../agent-harness/).)

## The Gate for this directory (Step 1.2)

Before the contract is considered ready to plan against:

- **traceability check** — every requirement id is covered by ≥1 section, and
  every section traces to a real requirement;
- **contract-validate** — the manifest matches the files, references resolve,
  required sections are present;
- **deferral scan** — no deferral markers anywhere in the contract.

On failure, amend the contract (or, if a requirement was wrong, loop back to
`requirements/`) and re-test.

## Adding a new unit

1. Copy `units/_TEMPLATE.md` to `units/<unit-name>.md` and fill it.
2. Add an entry to `manifest.toml` (path, dependencies, the requirements it
   satisfies).
3. If it introduces shared behavior, put that in `foundation/`, not in the unit.
4. Run the contract-validate + traceability + deferral checks.
