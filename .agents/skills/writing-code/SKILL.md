---
name: writing-code
description: Use BEFORE and WHILE writing or modifying any implementation code (Step 3.1 of the workflow). Loads the active stack's coding rule list into context and applies it as you implement, so code is standards-compliant from the first keystroke instead of being corrected later. Invoke at the start of any task that will create or edit source files, and whenever any of these appears: "implement", "write the code", "add the function/type/module", "make the test pass", "fix the bug". This is the write-time companion to post-implementation-audit (which verifies the rules afterward).
---

# Writing Code (to the standards)

This skill makes the [engineering standards](../../../docs/engineering-standards.md)
present **at the moment you write code**, not just enforced afterward. It
implements **Step 3.1 (Test-Driven Implementation)** of the
[strategic plan](../../../docs/workflow_strategic_plan.md) and is the prevention
half of the pair whose verification half is
[`post-implementation-audit`](../post-implementation-audit/SKILL.md).

## Why this exists

Standards enforced only at audit time (Step 3.2) and at the commit-stage lint
Gate mean the agent writes non-compliant code, then gets corrected — a wasted
loop. Loading the rules *before* writing collapses that loop: the code is right
the first time, and the audit confirms rather than repairs.

This skill is the **model-decided** layer. Your harness may *also* inject the
rule list deterministically via hooks (a per-turn `UserPromptSubmit` hook and a
pre-edit `PreToolUse` hook); see [`../../../agent-harness/`](../../../agent-harness/).
The two layers reinforce each other — neither is a substitute for the audit and
commit-stage backstops.

## Step 1 — Load the active stack's rule list

Before writing any code, read the rule list for the project's active stack — the
terse, checkable `MUST`/`MUST NOT` companion to the prose standards. It lives in
the stack profile, e.g.:

- `stack-example/rust-github/engineering-standards.rules.md` (the Rust profile).

If your project uses a different stack profile, read that profile's rule list
instead. If you cannot find one, fall back to
[`docs/engineering-standards.md`](../../../docs/engineering-standards.md) and
tell the human the stack rule list is missing.

Keep these rules in working context for the whole implementation.

## Step 2 — Confirm you are clear to write

- The Story is unblocked and owns a code+test surface that does not overlap a
  sibling Story (no merge conflicts, no duplicative test coverage).
- The contract section(s) the code must match are open in front of you.
- If the unit depends on an external library's API, the verified reference for
  that library is loaded (no guessing external APIs).

## Step 3 — TDD red

Write the named tests first and watch them fail. The tests are self-contained
(unit tests are deliberately not DRY), structured Given / When / Then, and named
so they don't collide with sibling Stories. This is the moment the
test-first/coverage and test-organization rules apply.

## Step 4 — TDD green, against the rules

Write the **minimum** code to make the tests pass, matching the contract exactly
and obeying the loaded rule list as you go. The rules that bite most while
writing (Rust examples; use your stack's equivalents):

- panic-free (no unwrap/expect/index in production),
- explicit arithmetic-overflow operators,
- document every public item,
- depend on interfaces not concretions; small focused interfaces; one
  responsibility per module,
- limit mutable scope; prefer combinators/`match` over imperative flow,
- no wildcard imports; no `#[allow]` (use `#[expect(reason=…)]`),
- no new dependency without human approval.

Do not invent "equivalent" APIs that diverge from the contract.

## Step 5 — Quick self-check before handoff

Before declaring the implementation done, do a fast pass over the rule list
against what you just wrote — catch the obvious violations now so the audit
(Step 3.2) finds little. This is a *quick* check, not the full audit:

- every new public item documented?
- any unwrap/index/`#[allow]`/wildcard slipped in?
- overflow operators explicit?
- tests self-contained, Given/When/Then, one per requirement id where required?

Then hand off to the [`post-implementation-audit`](../post-implementation-audit/SKILL.md)
skill, which runs the full drift / "anything missing?" / coverage audit and
walks the same rule list comprehensively.

## What this skill is not

- **Not the audit.** It primes and self-checks; the audit verifies exhaustively
  and lands findings.
- **Not the enforcement boundary.** The commit-stage lints are the hard backstop;
  this skill is how you avoid hitting them.
- **Not a substitute for the harness hooks.** Where the harness supports
  deterministic injection, wire it too (see the harness entries) — defense in
  depth.
