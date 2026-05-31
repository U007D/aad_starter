---
name: post-implementation-audit
description: MANDATORY after every implementation task, before presenting work for human review or opening a merge request. Runs three sequential audits on the new code — (1) contract/implementation drift, (2) iterative "anything missing?" passes, (3) test breadth & coverage — and lands every finding in the SAME commit. Invoke as soon as a Story's named tests pass, or when any of these appears: "ready to present", "implementation is complete", "named tests pass", "before opening the MR", "ready for review". Skipping this audit leaves contract drift, untested code, missing conventions, and silent contract violations in the merged change.
---

# Post-Implementation Audit

This skill is the bridge between *"the named tests pass"* and *"the human/
reviewer looks at the change."* It exists because the first version of any task
is usually correct on its surface acceptance criteria but quietly drifts from
the contract, leaves untested defensive code, ships an interface that diverges
from convention, or carries a close-but-wrong semantic mistake that won't
surface until production. Running these audits *before* review collapses several
reviewer round-trips into one.

It implements **Step 3.2 (The Self-Audit)** of the
[strategic plan](../../../docs/workflow_strategic_plan.md). It is mandatory per
the [agent operating contract](../../../AGENTS.md) — run it after implementing
any task and before presenting the result.

## Operating principle: no deferral

**Every finding each phase produces lands in *this* commit.** Don't open
follow-up issues. Don't add a TODO. Don't promise a future change. Don't quietly
skip a finding because it feels like scope creep.

If a finding is genuinely out of scope (e.g. it requires a sweeping refactor
across many unrelated units), surface it explicitly to the human with that
reasoning visible — but the default is to land everything. This constraint is
what makes the audit valuable: a deferred finding guarantees the first version's
bias survives into the trunk, where it costs far more to undo.

## The flow

Strictly linear, with a loop only in Phase 2:

```
Phase 1 (drift) ─► land all findings
   └─► Phase 2 (anything missing?) ─► land all, each round
         └─► loop until two consecutive clean rounds (minimum two rounds)
               └─► Phase 3 (test breadth & coverage) ─► land all findings
                     └─► final verification (commit stage to green)
                           └─► hand off for human review / open MR
```

Each phase fully completes (audit → land all findings → re-verify) before the
next begins.

---

## Phase 1 — Contract / implementation drift

Compare the implementation against the authoritative contract
([`spec/`](../../../spec/)) section by section. For every disagreement, propose
the **best outcome independent of which side is currently written** — sometimes
the contract is right, sometimes the implementation is, sometimes it's neither.

**Precondition.** The contract section the code claims to implement must exist.
If it is missing, **stop and surface it to the human** — an unspecced unit is a
planning failure to resolve (write the contract, or split the work) before
auditing, not something this skill papers over.

**Procedure.**

1. Read the relevant contract section(s) end to end.
2. Read the implementation end to end.
3. Walk every public surface the contract declares — every type, function,
   parameter, default, constant, and exported name. For each:
   - Does the contract define it? Does the implementation match *exactly*?
   - Extras in the implementation not in the contract — justified?
   - Contract items the implementation skipped — critical?
   - **Does the contract's prose match the implementation's actual behavior?**
     This is the silent-contract-violation class: words that mean something
     specific in the contract but were implemented as something close-but-
     different.
4. For each finding, record: what the contract says (with section ref), what the
   code does (with location), why it drifted, and the **best-outcome
   recommendation**.
5. **Resolve each finding as one of three** (the drift trichotomy from Step 3.2):
   - **Discovery** — the code revealed the contract was incomplete or wrong →
     **update the contract** in this commit; promote shared findings up to the
     foundation/shared layer rather than burying them locally.
   - **Defect** — the contract is right, the code drifted → **fix the code.**
   - **Indeterminate** — neither is clearly right; a genuine design decision →
     **escalate to the human**, then land the chosen direction (contract + code
     + tests) together. Write the test first, watch it fail, then change the
     code, then update the contract to describe what the new tests assert.
6. Land all findings.

End Phase 1 with a one-line disposition: *"N contract-only changes, M code-only
changes, K both, Q status-quo-was-correct, E escalated."*

---

## Phase 2 — Iterative "anything else missing?"

Once Phase 1 is landed, look at what Phase 1 didn't: surfaces, configuration
combinations, error paths, conventions, registrations, and shared abstractions
that deserve promotion. This phase is **iterative** — keep asking "anything
else?" until **two consecutive rounds find nothing new**.

**Each round, walk this checklist explicitly** (non-exhaustive — adapt to your
project):

- **Sibling implementations / adapters** — if this unit is one of several
  implementations of a shared port/contract, are they all kept in sync? Does the
  new surface need to flow to each? Is their test breadth at parity?
- **Configuration / feature combinations** — does every supported build/config
  combination still compile and behave? Are the disabled-feature paths tested?
- **Public surface exposure** — does the new API need to be exposed where
  consumers expect it (without hiding important detail behind convenience)?
- **Registration / indexing** — is the new unit registered in the contract's
  manifest/index and any catalog the project maintains?
- **Foundation/shared promotion** — did the implementation expose a missing
  shared abstraction worth promoting into the foundation/shared contract instead
  of leaving it local?
- **New dependencies** — was any new dependency approved by the human per the
  operating contract? Were new config flags documented?
- **Engineering-standards conformance** — walk the active stack's coding rule
  list (e.g. `stack-example/rust-github/engineering-standards.rules.md`) against
  the diff, rule by rule: public items documented; zero warnings; panic-free
  where required; error types organized; mutability scoped; naming conventions
  followed; no forbidden constructs. This is the same rule list the
  [`writing-code`](../writing-code/SKILL.md) skill primed at implementation time —
  here it is checked comprehensively.

**Termination.** Stop when two consecutive rounds surface nothing new, OR after
three rounds where the remaining items are honestly out of scope (genuine
sweeping refactors). Do **not** stop after one clean round — the second round
nearly always finds what the first ignored as "out of scope" before the
no-deferral rule applied.

End each round with: *"That's everything I can find this round. Want me to do
another?"* — knowing the answer is yes for at least one more.

---

## Phase 3 — Test breadth & coverage

The code is now convention-aligned and well-specced. Check the **test surface** —
both *breadth* (does every test type that should exist for this kind of change
exist?) and *depth* (coverage).

**Breadth — walk the test types** (from the
[engineering standards](../../../docs/engineering-standards.md) and Step 3.1) and
ask, for each: *does this kind of change need this kind of test, and do we have
one?*

| Test type | What it catches |
|---|---|
| Unit | Logic and edge cases on each public surface (target 100% logic coverage). |
| Integration / system | Each requirement this Story touches, end to end. |
| Property-based | Invariants across a broad input space (round-trip, idempotence, ordering). |
| Mutation | Tests that *exist* but don't actually constrain behavior. |
| Fuzz | Parsers/decoders and untrusted-input paths. |
| Chaos | Fault tolerance on distributed/failure-sensitive paths. |
| Performance | Regression beyond the test's subscribed threshold tier. |
| Doc examples | Public-API examples that future changes could break. |
| Contract-conformance | Drift between the contract's declared surface and the code. |
| Snapshot (UI only) | Rendered-output regressions — *with artifact budgeting* so reviewers scrutinize rather than rubber-stamp. |

**Depth — read the coverage report.** For every unhit line/branch, classify it
as: a real gap (add a test), an equivalent/defensive guard (justify in-line and
exclude from the denominator), or dead code (remove it). Target 100% logic
coverage; the only routine exception is genuinely unreachable code.

> **Cadence note.** The expensive types (mutation, fuzz, chaos, performance, deep
> property runs) may be **scheduled rather than run here** if your project runs
> them in a non-functional pipeline stage (see
> [continuous-delivery.md](../../../docs/continuous-delivery.md) §4). In that
> case, this phase confirms the *breadth decision* (the test exists and is wired
> to the right stage), and the slow run happens on its scheduled cadence. Do not
> block handoff on a slow scheduled suite — block on the fast commit stage.

**Anti-pattern: chasing a coverage number.** The goal is *behavior-constraining*
tests with no unreachable defensive code, and every test type that should exist
existing — not a 100% report full of assertion-free walks. A 99% report whose
tests make positive assertions beats a 100% report that asserts nothing.

Land all Phase 3 findings.

---

## After the three phases

Run the project's **commit stage locally to green** (format, lint, test,
coverage — the fast pipeline from
[continuous-delivery.md](../../../docs/continuous-delivery.md)). Then write **one
consolidated summary** covering all three phases' findings plus the verification
result, and hand off for human review (the next step in the
[operating contract](../../../AGENTS.md)).

After the human approves the commit/push and the MR is opened, follow the
[`waiting-for-review`](../waiting-for-review/SKILL.md) skill through to reviewer
approval.

## Anti-patterns

- **Deferring** any finding ("we'll fix it in a follow-up"). This is the rule the
  whole skill rests on; breaking it makes the audit ceremonial.
- **Skipping Phase 2 rounds** because the first was clean. The second round
  nearly always finds something.
- **Treating coverage % as the goal** instead of behavior-constraining tests.
- **Inventing cosmetic edits** a phase didn't surface. If a phase finds nothing,
  say so and move on — don't fabricate work.
- **Re-running the full suite after every micro-edit.** Land a batch of related
  findings, then verify, then move on.

## What this skill is not

- **A code-review skill.** Style/naming/simplification feedback comes from the
  independent reviewer in Step 3.3.
- **A planning skill.** Acceptance criteria are fixed by the Story; this skill
  assumes they're already met.
