# Requirements (Step 1.1)

This directory captures **what must be true** — the observable, testable
requirements the contract is built to satisfy. It is the head of the
traceability chain: requirement → contract → Feature → Story → Task → test →
code.

> Replace the example content with your project's real requirements. Keep the id
> scheme and the per-requirement structure — they are what make requirements
> traceable and what the Gates check.

## The id scheme

Every requirement has a **stable, unique id** so it can be referenced everywhere
downstream. Use a short type prefix + zero-padded number:

| Prefix | Category |
|---|---|
| `FR-###`  | Functional requirement |
| `AR-###`  | Accessibility requirement |
| `IR-###`  | Internationalization requirement |
| `PR-###`  | Performance requirement |
| `SR-###`  | Security requirement |
| `RR-###`  | Reliability requirement |
| `CR-###`  | Constraint (a limit the solution must respect) |
| `NG-###`  | Non-goal (explicitly out of scope) |

Ids are **stable**: once assigned, an id is never reused or renumbered. If a
requirement is removed, retire its id (don't reissue it). This keeps every
historical reference (commits, Stories, reviews) meaningful.

Group requirements into files by category (e.g. `functional.md`,
`accessibility.md`) and register each file in `manifest.toml` under
`[requirements]`.

## Per-requirement structure

Each requirement is one entry:

```markdown
### FR-001 — Short imperative title

**Statement.** A single, atomic, observable, testable statement of what must be
true. No design, no implementation — just the required behavior or property.

**Rationale.** (optional) Why this is required.

**Acceptance.** How this requirement is demonstrably satisfied — the observable
outcome a test (integration and/or system) will assert.

**Notes.** (optional) Constraints, edge cases, related requirements.
```

## The Gate for requirements (Step 1.1)

Each requirement must be:

- **Atomic** — one requirement, not several smuggled into one statement.
- **Testable** — its satisfaction can be observed and asserted.
- **Uniquely identified** — has a stable id, used nowhere else.
- **Unambiguous** — one reading, resolved with the human now (not deferred).

On failure, rewrite or split the offending requirement and re-check. Ambiguity is
resolved here, before it propagates into the contract.

## Example

```markdown
### FR-001 — Reject empty submissions

**Statement.** The form rejects a submission with no completed required fields
and reports which required fields are missing.

**Acceptance.** Submitting with all required fields empty returns a validation
error naming each missing required field; no record is created.

**Notes.** Field-level required-ness is defined per unit in the contract.
```

Non-functional requirements (accessibility, i18n, performance, security,
reliability) are first-class — capture them with the same rigor, not as
afterthoughts. Performance requirements should state the metric and the
regression tolerance (which maps to a performance-test threshold tier in
Step 3.1).
