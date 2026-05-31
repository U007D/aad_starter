# Continuous Delivery

The companion discipline that makes Phase 3 of the
[strategic plan](workflow_strategic_plan.md) routine instead of avoided. It is
grounded in Dave Farley's Continuous Delivery: **every commit is a release
candidate, validated by one automated pipeline that a developer can run on their
own machine before the change ever reaches the shared repository.**

This document defines the terms, the pipeline shape, and the rules. The concrete
commands live in a stack example (see
[`../stack-example/rust-github/`](../stack-example/rust-github/)); here we define
*what the pipeline must do*, not *how*.

---

## 1. The terms (so we stop confusing them)

These three words get muddled constantly. In this project they mean:

- **The pipeline** — the single, ordered sequence of automated checks that takes
  a commit and either certifies it as releasable or rejects it. There is *one*
  pipeline definition, used everywhere.
- **Commit stage** — the *fast* first part of the pipeline: build, unit tests,
  lint, format check, fast integration tests, coverage. It must be fast enough
  to run on every change without friction (target: a few minutes). A developer
  runs this **locally, before pushing**. CI runs the *same* commit stage
  authoritatively after the push.
- **Continuous Integration (CI)** — the practice of integrating work frequently
  (ideally trunk-based, small changes, many times a day) with the pipeline
  proving each integration is good. CI is **the pipeline running on the shared
  server** — it is the *first authoritative gate*, not a separate predecessor to
  some other process.
- **Continuous Delivery (CD)** — the end-to-end discipline: the full pipeline
  (commit stage → later stages) keeps the trunk in an **always-releasable**
  state, so a release is a business decision, not an engineering scramble.

> **"Pre-push" is not a third thing.** It is just the developer running the
> commit stage locally first. Same checks, run earlier, by you. The point is
> that what lands on the server almost never fails — fast feedback at the
> keystroke instead of slow feedback after a push.

## 2. Why this shape

Most CI *implementations* are broken in one specific way: they are slow, so
developers avoid running them locally and treat the server as the place where
things get checked "later." That delay is where drift accumulates and where the
feedback loop — the thing the whole model depends on — goes cold.

The fix is structural:

1. **Keep the commit stage fast.** If it is fast, developers run it constantly.
   If it is slow, they won't, and no amount of policy will fix that.
2. **Make it runnable locally.** The same pipeline a developer runs is the one
   the server runs. No "works on the server, not on my machine" gap.
3. **Move the slow stuff to later stages** at a cadence that keeps the fast loop
   fast (see §4).

This is the same insight as the model's first principle (verification must be
*cheap and continuous*), applied to the pipeline itself.

## 3. Pipeline stages

```
   developer's machine                         shared server (CI/CD)
   ─────────────────────                       ───────────────────────────────
   commit stage (fast)   ──push──►  commit stage (authoritative)
                                       └─► acceptance stage
                                             └─► non-functional stage (perf, …)
                                                   └─► releasable artifact
```

- **Commit stage (fast, every change, run locally first).** Build; unit tests
  (100% logic-coverage target); lint; format check; fast integration tests;
  coverage threshold; commit-message lint. Fails fast and loud. This is the Gate
  for Step 3.2 (run locally) and the first Gate for Step 3.3 (run in CI).
- **Acceptance stage (every change that passes the commit stage).** Slower
  integration and system tests; end-to-end behavior against the requirements;
  accessibility/i18n checks where applicable. Proves the change does what the
  requirement asked, not just what the unit tests assert.
- **Non-functional stage (time-budgeted; often scheduled — see §4).** The
  expensive verification: performance regression tests, mutation testing,
  fuzzing, chaos testing, deep property runs. These are too slow for the commit
  stage and are parallelized and/or scheduled so they never slow the fast loop.
- **Releasable artifact.** A change that has passed the pipeline produces an
  artifact that *could* be released. Whether it *is* released is a separate
  decision; the engineering pipeline's job is to keep "releasable" continuously
  true.

## 4. Time-budgeting the slow stages

Expensive verification must not be allowed to slow the per-commit loop. The rule
(the general principle behind it appears in Step 3.1 of the strategic plan):

- **Parallelize** what you can — shard long-running suites across runners so the
  slowest shard stays within a fixed time budget.
- **Reschedule** what you can't fit — move performance, mutation, fuzz, and
  chaos suites to a scheduled cadence (e.g. nightly) rather than every commit.
- **Pin and budget** — pin the versions of expensive tools so their behavior
  doesn't drift silently, and set an explicit per-runner time budget; when a
  suite outgrows it, re-shard rather than letting the loop slow down.

Findings from a scheduled slow stage are triaged as their own tracked work, not
silently ignored — but they do not block the fast commit loop.

## 5. Trunk-based, small, frequent

- **Integrate to trunk frequently** in small changes. Long-lived branches defeat
  CI — the longer a change lives unintegrated, the more drift it accrues.
- **Every commit on trunk is a release candidate.** This is only safe *because*
  the pipeline gates every commit; the two rules are a pair.
- **A red trunk is a stop-the-line event.** If the pipeline goes red on trunk,
  fixing it is the priority — the always-releasable invariant is broken until it
  is green again.

## 6. Definition of "releasable"

A change is releasable when, and only when:

- the full pipeline is green (commit + acceptance stages at minimum; scheduled
  non-functional stages have no outstanding unaddressed regressions);
- the change is traceable end-to-end (requirement → contract → Story → test →
  code), per the model's invariants;
- it has passed independent review (Step 3.3) — reviewer approval **and** green
  CI, never green CI alone.

## 7. How this maps to the strategic plan

- **Step 3.2 (Self-Audit) Gate** = run the **commit stage locally** to green.
- **Step 3.3 (Independent Review) Gate** = the **same pipeline in CI** is green
  *and* the reviewer approved. They are the same pipeline at two points (local,
  then authoritative), not two unrelated checks.
- **Step 3.1's slow test types** (perf/mutation/fuzz/chaos) = the
  **non-functional stage**, time-budgeted per §4.

The pipeline is how the model's "verification beats trust" principle is actually
paid for: cheaply, continuously, and the same way every time.
