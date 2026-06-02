# Agent Operating Contract

This is the contract every agent — AI or human — follows when working in this
repository. It operationalizes the three-phase model in
[`docs/workflow_strategic_plan.md`](docs/workflow_strategic_plan.md). Read the strategic plan
first; this document tells you how to *act* within it.

> **Authority.** When this contract and a more specific document disagree, the
> more specific document wins for its scope: the strategic plan owns the
> process shape, the [engineering standards](docs/engineering-standards.md) own
> code quality, the [contract](spec/) owns the design, and the
> [stack example](stack-example/) owns the concrete commands. This file binds
> them into a workflow.

## Project shape

- Work is tracked as **Features (Epics)**, decomposed into **Stories
  (Issues)**, each containing **Tasks (Subtasks)** with acceptance criteria.
  See [`docs/workflow_strategic_plan.md`](docs/workflow_strategic_plan.md) Phase 2.
- The **contract** lives in [`spec/`](spec/) and is authoritative. Start at
  `spec/manifest.toml` (the routing index).
- Concrete commands (build, test, lint, format, coverage, CI) are defined by
  the active **stack profile** under [`stack-example/`](stack-example/). This
  document refers to them abstractly as `{{build}}`, `{{test}}`, `{{lint}}`,
  `{{format}}`, `{{coverage}}`, and `{{commit-stage}}` (the fast local
  pipeline). Resolve these to real commands from your stack profile.

## Choosing what to work on

1. Work from a single **Story** that is unblocked, sized, and scoped for
   independent delivery. Do not start from an Epic unless explicitly asked to
   plan or decompose.
2. Do not start a Story blocked by an unresolved dependency. Treat the
   dependency graph as the blocker order and the Story's acceptance criteria as
   the delivery contract.
3. If a Story is too large or ambiguous at pickup, **stop and split or
   clarify** (re-enter the Work-Breakdown Loop) rather than freelancing a
   bigger change.

## The development workflow (per Story)

This is Phase 3 of the strategic plan, made executable. Follow it in order.

1. **Read the Story and its cited contract sections first.** Confirm it is
   unblocked and that it owns a code+test surface that does not overlap a
   sibling Story (no merge conflicts, no duplicative test coverage).
2. **Mark the Story in progress** on the board.
3. **Invoke the `writing-code` skill** before implementing
   ([`.agents/skills/writing-code/SKILL.md`](.agents/skills/writing-code/SKILL.md)).
   It loads the active stack's coding rule list into context so code is
   standards-compliant from the first keystroke, then carries you through the
   TDD steps below. (Your harness may also inject the rule list deterministically
   via hooks — see [`agent-harness/`](agent-harness/).)
4. **Write the named tests first** (TDD red). Watch them fail. The Story names
   the tests it must add; add or extend exactly those before implementation.
5. **Implement the minimum** to make those tests pass (TDD green), matching the
   contract *exactly* — same names, signatures, and semantics, and obeying the
   loaded rule list. Inventing "equivalent" APIs is a contract violation.
6. **If implementation reveals the contract is wrong or incomplete, fix the
   contract in the same commit** (see Drift, below). Never leave contract drift
   as follow-up.
7. **Run the post-implementation self-audit.** Invoke the
   [`post-implementation-audit`](.agents/skills/post-implementation-audit/SKILL.md)
   skill. It runs three sequential audits — drift, "anything missing?"
   (≥2 rounds until two consecutive clean), and test breadth/coverage. **Every
   finding lands in this same commit — no deferral, no follow-up issues.**
   Skipping this step is a contract violation.
8. **Run the commit stage locally to green** (`{{commit-stage}}`: format, lint,
   test, coverage) and fix any failure before pushing. This is the same
   pipeline CI will run — running it locally first is the
   [continuous-delivery](docs/continuous-delivery.md) discipline, not an extra
   step.
9. **Present the result for human review before committing/pushing** if the
   human has not pre-authorized it. Never commit or push without approval.
10. **Open a merge request (MR)** whose description includes the platform
    auto-close keyword (e.g. `Closes #<issue>`) so the Story closes on merge.
11. **Run the automated-reviewer loop.** Invoke the
    [`waiting-for-review`](.agents/skills/waiting-for-review/SKILL.md) skill
    immediately after the first push and after every subsequent push to the MR
    branch. Address every finding in this MR with the same rigor as the
    self-audit, reply and resolve threads, and re-trigger until the reviewer
    approves. The merge gate is **reviewer approval + green CI**, not green CI
    alone.
12. **Close out.** Only after CI is green, the reviewer has approved, and the MR
    is merged: confirm the board matches reality and the
    requirement→contract→Story→test→code chain is intact. Route any
    newly-discovered work back to Phase 1/2 as tracked items — never absorb it
    silently into the current Story.

**Never close a Story without a merged MR that passed CI and reviewer
approval. Never commit or push without explicit human approval.** Keep the
Story, MR, and board status aligned with the actual work state at every step.

## Handling drift (Step 3.2)

When the contract and the implementation disagree, judge the **best outcome
independent of which side is currently written**, and resolve it as one of:

- **Discovery** — the code revealed the contract was incomplete or wrong →
  **update the contract** in the same commit; promote shared findings up to the
  foundation/shared layer rather than burying them locally.
- **Defect** — the contract is right, the code drifted → **fix the code.**
- **Indeterminate** — neither is clearly right; it is a genuine design call →
  **stop and escalate to the human**, then land the chosen direction (contract +
  code + tests) together.

If the contract section you need to audit against does not exist, that is a
planning failure — escalate rather than audit against nothing.

## Default delivery rules

- **Every Story has a contract.** Any Story that involves work names a specification in its `Contracts` field — the requirement ids it delivers, the contract sections it authors or updates, foundation docs that define what "correct" and "done" mean for the work. "N/A" for `Contracts` is never acceptable; a Story without a spec has no definition of correctness and cannot be verified. If no spec exists yet (the work precedes any unit-level contract), author the foundational contract for it in the same Story.
- **TDD always:** tests first, implementation second, verification last.
- **Match the contract exactly.** Before presenting code, diff every public
  item against the contract's examples; every name, parameter, and semantic
  must match. Document and flag any deviation forced by a concrete technical
  reason.
- **No deferral.** No TODO/FIXME/"future"/"P2" in contract or shipped code.
  Everything in scope is fully done; anything out of scope becomes a tracked
  item.
- **No guessing external APIs.** Never fabricate names/signatures for external
  dependencies. Verify against authoritative sources; keep verified reference
  material for dependencies whose APIs you cannot recall reliably. If you cannot
  verify, say so — do not invent a plausible-looking call.
- **Keep scope aligned with the Story.** If it grows, stop and split.
- **Sizing:** prefer Stories at complexity 1/2/3/5; 8 requires written
  rationale; 13+ must be decomposed before pickup.
- **No new dependency without approval.** If a Story appears to need one, stop,
  explain why, and get human approval before editing dependency manifests.
- **Honor the engineering standards** in
  [`docs/engineering-standards.md`](docs/engineering-standards.md) — document
  public items, zero warnings, panic-free where possible, 100% logic-coverage
  target, loose coupling/SOLID, and the rest.

## Code quality (from the engineering standards)

- **Document every public item** with purpose-and-semantics derived from the
  contract, not a restated signature.
- **Zero warnings.** Fix root causes; do not suppress. When suppression is
  genuinely required, use a form that re-warns once the underlying issue is
  fixed, and record a reason.
- **Design for the pit of success.** The shortest, most natural path through a
  public API should also be the correct, safe, accessible, and localizable one.
  Name escape hatches so their tradeoff is visible.

## Commits

Use a declarative, machine-parseable convention — **Conventional Commits**:

```
type(scope): imperative summary

Optional body explaining motivation.

Closes #<issue>
```

- `type` ∈ {`feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`, `ci`,
  `chore`, …}; the footer carries the platform auto-close keyword.
- When a commit addresses a reviewer finding, reference it in the
  scope/footer (e.g. `fix(parser): reject empty input (review thread #12)`).
- A breaking change is flagged so release automation can derive the version
  bump.

## Issue tracker conventions

Filed Features and Stories follow a fixed shape. Use any already-filed
issues in your project as canonical examples once you have some. Key rules:

- **Labels.** Every issue carries `Story` or `Feature` (kind). Every Story
  also carries one Issue Type label — choose from a small fixed set per
  project (e.g., `Tooling`, `Core` for cross-cutting/shared code, `Unit`
  for a specific component, `Adapter` for board-/ISA-specific code,
  `Requirements` for `spec/requirements/` work, `Contract` for
  `spec/units/` or `spec/foundation/` work). Filter by these in the tracker.
- **Title.** `feature:` / `story:` prefix; short and punchy.
- **Body sections (in order).** `## Goals` (numbered `G1`, `G2`…; subgoals
  `G1.1`, `G1.2` each on their own line when a Goal contains a list) →
  `## Contracts` (never "N/A") → `## Depends on` / `## Complexity (Fibonacci)`
  / `## Tests` / `## Tasks` (Stories only) → `## Plan` (Features only —
  bare numbered list `Implement #N — story: title`, no prose) →
  `## Acceptance criteria` (checkboxes with the Goal/subgoal reference in
  parens *at the end*: `... succeeds. (G1.1)`; `(G1, partial)` for partial
  delivery; `(cross-cutting)` for quality-bar items).
- **Tasks** are checkboxes; each carries a bolded artifact name, a `(Gx.y)`
  reference, one short sentence describing the action (action verb conveys
  new-vs-modify — "write", "replace stub", "add", "extend"), and a
  `**Tests:**` sub-line listing the test functions that drive it.
  Implementation detail belongs in the code, not the Story body.
- **Tests** are concrete function names (e.g., `<file>.rs::<test_fn>`) with
  brief descriptions of what each asserts. Every Task should map to ≥1 Test
  (TDD discipline).
- **Terminology for embedded/cross-target projects.** Prefer `local target`
  (the developer's machine) over "host", and `remote target` (the target
  hardware) over "on-target" — clearer for newcomers.
- **Code-level conventions** are stack-dependent: follow your stack
  profile's conventions (e.g., for Rust embedded: per-crate `[lints.*]`
  blocks in each crate's `Cargo.toml` rather than `[workspace.lints]`
  inheritance, so each crate tunes its own lint set; snake_case binary
  names when subcommand discovery scans for them).
- **Linking.** Wrap `[text](path)` only when the target file exists on the
  default branch today. Files created by an unfiled or in-progress Story
  stay as plain code (e.g., `` `Cargo.toml` ``). External URLs always work
  — keep them linked. Requirement-id anchor links (e.g., `#fr-009`) are
  unreliable (anchors derive from heading text including the title); use
  plain code (`` `FR-NNN` ``) instead.

## Working with the contract

- **Start at the manifest** (`spec/manifest.toml`) to find a unit and its
  dependencies; read only the foundation/shared docs the unit declares, not all
  of them.
- **Numbered sections** exist for precise reference — cite them
  (`spec/units/<unit>.md §1.2`) in Stories, commits, and reviews.
- When editing contract sections that depend on an external library's API,
  **load the verified reference material for that library first**; do not trust
  recall.

## When in doubt

Escalate to the human rather than guess. A one-minute clarification is cheaper
than a wrong design propagated through the traceability chain.
