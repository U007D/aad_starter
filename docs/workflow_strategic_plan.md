# The Three-Phase AAD-Driven SDLC

## The workflow at a glance

```
 1. Define the Work            2. Develop the Work Plan               3. Execute the Work Plan
 ───────────────────          ──────────────────────────            ───────────────────────────────
 1.1 Requirements      ──►     Definitions: Feature/Story/Task  ──►   3.1 Test-Driven Implementation
 1.2 The Contract      ──►     2.1 Work-Breakdown Loop ↻             3.2 The Self-Audit ↻
                                    (recurse if too large;           3.3 Independent Review ↻
                                     Fibonacci complexity)           3.4 Closeout
        ▲                                                                     │
        └──── contract update (discovery) / code fix (defect) / escalate ◄── drift ──┘
```

Three phases: **Define the Work**, **Develop the Work Plan**, **Execute the Work Plan**. Each step carries a **Gate** with its iteration loop built in. The arrows back to Phase 1 are the drift feedback path: a discovery during execution amends the contract; a defect fixes the code; an indeterminate case is escalated.

---

## First principles

1. **Constraint raises reliability** — narrow the space of acceptable answers with an authoritative contract.
2. **Verification beats trust** — reliability lives in loops that detect drift and validate results.

## Invariants (hold across all phases)

- **Traceability** — requirement ↔ contract ↔ Feature ↔ Story ↔ Task ↔ test ↔ code; breaks are defects.
- **Authority** — one source of truth per decision; everything else is derived and re-synced on drift.
- **No deferral / no drift** — when a change reveals that something else must change to stay consistent, it changes **in the same commit** — never as a follow-up. *(Example: when two public surfaces are contractually required to mirror each other, a change to one changes the others in the same commit; divergence is a defect, not a backlog item.)*

## Gate (used at every step)

A **Gate** is a mandatory test applied to a step's output. If it passes, the work flows downstream; if it fails, the failing work is transformed (fix / refine / decompose) and the step iterates until the test passes — and the on-fail transformation may loop back to an *earlier* step when the failure originates there. A Gate is never bypassed. Each Gate names **what is tested**, **how it is tested**, and **the transformation on failure**. How a Gate is tested is up to the project's tooling; common mechanisms include:

- **traceability check** — confirm every requirement id appears in some contract section, and vice versa;
- **contract-validate** — confirm the contract is internally consistent (index matches files, references resolve, required sections present);
- **deferral scan** — search the contract for TODO/FIXME/"future" and confirm there are none.

---

## Phase 1 — Define the Work

*Establish what must be true and the authoritative contract to build against.*

### Step 1.1 — Requirements

Capture observable, testable requirements — functional and non-functional (accessibility, internationalization, performance, security, reliability, error semantics) — plus constraints and explicit non-goals. Assign each a stable id so it can be traced through the contract, the plan, the tests, and the code. Resolve ambiguity now; nothing is deferred.

- **Gate** — *test:* every requirement is atomic, testable, uniquely identified, and unambiguous; *how:* review each requirement against those four criteria; *on fail:* rewrite or split the offending requirement, then re-test.

### Step 1.2 — The Contract

A set of durable, precise specifications that the requirements map into and that implementation must match exactly. Everything here exists to make those specifications authoritative and testable. It covers:

1. **Architecture** — the decomposition into layers, the major units within each layer, and the boundaries between them: which parts own which responsibilities, the direction of dependencies across those boundaries, and the rules that keep them stable as the system grows.
2. **Behavior** — the semantics of each unit, expressed through its **interfaces**. Per SOLID's Dependency Inversion, units depend on these interfaces, not on concretions; the interface is the contract between a producer and its consumers, and the seam along which work is divided and tested. Behavior includes states and transitions, error semantics, accessibility and internationalization behavior, and shared types.

*How the contract is defined and kept authoritative:*

- **Navigable structure** — numbered sections for precise reference; a routing index/manifest that is the single "start here"; a per-unit template so every unit is specified the same way; complexity tiers that determine which sections each unit requires.
- **Match-exactly rule** — implementation reproduces the contract's named types, signatures, and semantics exactly. Inventing "equivalent" APIs silently invalidates the contract's design decisions and everything downstream — it is never acceptable. Deviation requires a concrete technical reason, documented in-line and flagged.
- **No deferral** — every feature mentioned is fully specified now. No TODO/FIXME/"future"/"P2" language. Unclear design is resolved with the developer, not deferred.
- **No guessing external APIs** — never fabricate names or signatures for external dependencies. Verify against authoritative sources, and keep **verified reference material** for external dependencies the agent cannot be trusted to recall accurately.
- **Engineering & agent-operating rules** embedded in the contract — document every public item; zero-warnings; prefer suppression that re-warns when the underlying issue is fixed over permanent suppression; design for the "pit of success" (the shortest path is the correct, safe, accessible, localizable one); name escape hatches so the tradeoff is visible; keep semantic data separate from rendered views; commits follow a declarative, machine-parseable convention (**Conventional Commits** — `type(scope): description`, imperative mood; the platform auto-close keyword such as `Closes #<issue>` lives in the footer; reviewer-finding references may appear in scope/footer).

- **Gate** — *test:* (a) every requirement id is covered by ≥1 contract section and every section traces to a real requirement, (b) the contract is internally consistent, (c) the contract contains no deferral markers; *how:* traceability check + contract-validate + deferral scan; *on fail:* amend the contract (add the missing section, fix the broken reference, specify the deferred item), or loop back to 1.1 if a requirement itself was wrong; then re-test.

---

## Phase 2 — Develop the Work Plan

*Decompose the contract into independently-executable units.*

### Definitions (the unit-of-work vocabulary)

- **Feature** *(aka Epic/Project)* — a coherent slice of the requirements delivering user-visible value that complies with the contract specification.
- **Story** *(aka Issue)* — a sized unit of (ideally, independently) deliverable work under a Feature; carries contract refs, dependencies, and acceptance criteria.
- **Task** *(aka Subtask)* — a concrete step inside a Story. Every Task has an acceptance criterion (not every AC requires its own Task), so completing all Tasks satisfies all of the Story's acceptance criteria.

### Step 2.1 — The Work-Breakdown Loop

A single recursive loop that turns a Feature into right-sized, parallelizable Stories:

1. Take a Feature (on later iterations, a too-large Story plays the role of "Feature").
2. Break it into a set of smaller Stories.
3. Prefer **independent** Stories — buildable by different engineers/agents without merge conflicts and without **duplicative unit tests** (distinct coverage, not just separate files). When two implementations could be DRYed, structure the Stories so the unified unit is built once and then leveraged everywhere it's needed — a case where Stories *should* depend on each other. Record dependency order **when necessary**, and land shared-contract changes before their dependents. Independence is what makes the work parallelizable.
4. Each Story carries: goal, out-of-scope, contract refs, dependencies, the tests it will add first, acceptance criteria phrased as observable outcomes, and its contract-impact statement.
5. Estimate each Story's complexity on the **Fibonacci scale** (below).
6. **Loop condition:** if a Story is too large/complex (or fails the Gate), recurse — it becomes the "Feature" and re-enters step 1. Otherwise it exits the loop, ready for the plan.

- **Gate** (per Story, on loop exit) — *test:* unblocked, or blocked only by a named dependency; complexity ≤ 5 (or 8 with written rationale); every Task has an AC and the Tasks cover all of the Story's AC; names the tests it adds; non-overlapping (no duplicative coverage) with sibling Stories; *how:* plan review against this checklist; *on fail:* recurse the loop (the too-large/under-specified Story becomes the "Feature").

**Fibonacci complexity** (a blend of *size, difficulty, familiarity, and risk* — not size alone):

- **1** — trivial, localized, low-risk change.
- **2** — straightforward, single-scope task.
- **3** — normal bounded task.
- **5** — preferred upper bound for most agent-ready work.
- **8** — rare, tightly-coupled item; requires a written rationale for why further decomposition would create harmful coupling.
- **13+** — oversized; **not agent-ready** — must be split (recurse) before pickup.

Preferred split axes, in order: (1) by layer, (2) by test tier, (3) by adapter/variant after shared contracts stabilize, (4) by behavior — never by arbitrary file boundaries.

A Story stays out of the ready pool until it meets the Gate; if work later stops on a blocker, it returns to the pool with the blocker named. Dependency order is recorded as a dependency graph; any human-readable "depends on" field is a mirror of that graph, not the source of truth.

---

## Phase 3 — Execute the Work Plan

*For each Story being implemented, using TDD, build, verify, review, and close.*

> **One pipeline, two points.** Phases 3.2 and 3.3 run the *same* verification pipeline. The developer runs its fast **commit stage** locally **before** pushing (so what reaches the server rarely fails); CI then runs the pipeline authoritatively after push. CI is the first stage of Continuous Delivery, not a separate predecessor. Slow verification (performance, mutation, fuzz, chaos, deep property runs) is **time-budgeted**: parallelized where possible and moved to a scheduled cadence (e.g., nightly) so the per-commit loop stays fast enough to remain habitual. The end-to-end discipline — trunk-based development, every commit a release candidate, the staged pipeline, and what "releasable" means — is defined in the companion **`continuous-delivery.md`**.

### Step 3.1 — Test-Driven Implementation

Per Story: confirm the Story is unblocked and owns a non-conflicting code+test surface → **write the named tests first** and watch them fail → write the minimum code to make them pass.

**Test breadth — write the tests this Story warrants:**

- **Unit** — target **100% coverage**. The only permitted shortfall is genuinely unreachable code (a branch that cannot be exercised without invoking undefined behavior); such code is excluded from the denominator with an in-line justification, and the preferred response is to delete it or prove it reachable. 100% is the bar, not an aspiration.
- **Integration / system** — every requirement this Story touches is backed by an integration and/or system test.
- **Property-based** — for logic with invariants (round-trip, idempotence, ordering), with a meaningful iteration floor.
- **Mutation** — where supported, to prove tests *constrain* behavior, not merely execute it.
- **Fuzz** — for parsers, decoders, and any code consuming untrusted input.
- **Chaos** — for distributed or failure-sensitive paths, injecting faults to verify resilience.
- **Performance** — each perf test tracks historical performance and fails on regression beyond its **threshold tier** (e.g., 0%, 1%, 3%, 5%, 10%; default 0%). A test subscribes to a tier so it is sensitive to that tier, and tiers can be adjusted globally (e.g., move tier-2 from 1% → 1.5%).
- **Adapter parity** — when this Story is one of several adapters/implementations of a single port or contract (ports-and-adapters), its test breadth must stay at parity with its siblings; no adapter silently accumulates less coverage than another.
- **Snapshot** *(UI projects only)* — when the project has a UI, snapshot/golden tests may verify rendered output. If adopted, **budget** the generated artifacts (per-unit ceilings, review-triggers) so reviewers scrutinize rather than rubber-stamp them.

- **Gate** — *test:* every named test exists and passes at the required breadth and coverage; *how:* run the test suites for the Story (the fast commit stage locally); *on fail:* correct the code and re-test.

### Step 3.2 — The Self-Audit

A structured, multi-pass audit on the new code that collapses what would otherwise be several review round-trips into one. Run three phases in order; **every finding lands in the same commit — no deferral, no follow-up items.**

1. **Drift audit** — compare the implementation against the contract section-by-section. For each disagreement, judge the **best outcome independent of which side is currently written**, and resolve it as one of three:
   - **Discovery** — the code revealed the contract was incomplete or wrong → **update the contract** (loop back to 1.2), in the same commit; promote shared findings up to the foundation/shared layer rather than burying them locally.
   - **Defect** — the contract is right, the code drifted → **fix the code** (loop back to 3.1).
   - **Indeterminate** — neither is clearly right; it is a genuine design decision → **escalate to the developer**, then land the chosen direction (contract + code + tests) together.

   *(Precondition: the contract section being audited must exist; if it is missing, that is a planning failure — escalate rather than audit against nothing.)*
2. **"Anything missing?" passes** — iteratively look for what phase 1 didn't: missing surfaces, missing config combinations, untested error paths, conventions not yet applied. Run **at least two rounds**, and continue until **two consecutive rounds find nothing**.
3. **Coverage & breadth audit** — confirm every test type the Story warrants exists, and read the coverage report for unhit branches; classify each as a real gap (add a test), an equivalent/defensive guard (justify), or dead code (remove). The goal is behavior-constraining tests, not a coverage number for its own sake.

- **Gate** — *test:* no unresolved drift; coverage and quality floors met; AC satisfied; contract in sync; *how:* run the three audit phases, then run the commit stage locally to green (format, lint, test, coverage); *on fail:* land the fix in the same commit (looping to 3.1 or 1.2 as the drift type dictates), then re-run.

### Step 3.3 — Independent Review

Open a **merge request (MR)** whose description includes the platform auto-close keyword (`Closes #<issue>`) so the Story closes automatically on merge. Then run the **automated-reviewer loop** (tool-neutral):

1. **Trigger** the reviewer (explicitly, so the first pass is deterministic).
2. **Poll** the reviewer's state. The reviewer signals one of: *still reviewing*, *approved*, or *finished-with-findings*. The transition from "reviewing" to "no longer reviewing without approval" is the signal that a pass finished with findings — switch to handling them immediately rather than waiting for an approval that won't come.
3. **Address every finding in this MR** with the same rigor as the self-audit: write a test that fails on the current code and passes after the fix; coverage must not regress; project conventions still apply.
4. **Reply and resolve** each thread, citing the commit that addressed it.
5. **Re-trigger** the reviewer for the next pass. Multiple passes are normal.
6. **Disagreement** with a finding is never dismissed unilaterally — surface it to the developer with the reasoning and a recommendation; the developer decides.

CI runs the same pipeline authoritatively in parallel.

- **Gate** — *test:* CI is green **and** the independent reviewer has approved — neither alone suffices; *how:* CI run + the automated-reviewer loop above; *on fail:* fix in this MR, reply/resolve threads, re-trigger review and re-run CI.

### Step 3.4 — Closeout

Merge the approved MR; the Story closes automatically via the auto-close keyword. Sync the board to reality, confirm the requirement→contract→Story→test→code chain is intact for what shipped, and route any newly-discovered work back to Phase 1/2 as tracked items — never absorb it silently into the current Story (**silent scope creep**: doing discovered work without recording it as a tracked requirement/Story).

- **Gate** — *test:* the Story is closed only via a merged, reviewed change; the board matches reality; the traceability chain is intact; *how:* traceability check + board review; *on fail:* correct the board/links (or file the missing tracked items) before closing.

---

## Companion documents

- **`continuous-delivery.md`** — the one-pipeline / commit-stage-locally / staged-CD discipline (trunk-based, every commit a release candidate, time-budgeted slow stages, definition of "releasable").
- **Worked example (Rust + GitHub)** — the concrete instantiation of every Gate and convention above (commands, lint/format/coverage configs, CI pipeline, issue/MR templates, agent/reviewer wiring), preserved from the reference project so the abstract model has a turnkey reference.
