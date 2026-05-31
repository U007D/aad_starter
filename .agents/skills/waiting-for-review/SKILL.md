---
name: waiting-for-review
description: Use immediately after pushing a merge request when an automated reviewer is configured for the project. The reviewer works asynchronously — it signals that it is reviewing, then either approves or posts review threads with findings. This skill defines the polling loop and the response workflow: trigger the review, wait for the verdict, address every finding in the same MR with the same rigor as the post-implementation-audit (test-first, no coverage regression), reply and resolve threads, then re-trigger until approved. Triggers on phrases like "wait for the review", "what does the reviewer say", "address the review feedback", "check the MR reviews", or any post-push handoff expecting an automated reviewer's verdict.
---

# Waiting for Automated Review

An automated reviewer evaluates open merge requests asynchronously. This skill
is the polling-and-response loop you stay in until the reviewer approves. It
implements **Step 3.3 (Independent Review)** of the
[strategic plan](../../../docs/workflow_strategic_plan.md).

> **Tool-neutral by design.** Different platforms expose the reviewer's state
> differently (a reaction/emoji on the MR, a review status, a label, a check
> run). This skill describes the *state machine*; your project's
> [agent-harness](../../../agent-harness/) entry maps these abstract states onto
> the concrete signals your reviewer and platform use (and supplies the exact
> commands to read state, reply, resolve, and re-trigger). Do **not** hard-code a
> specific bot identity — match the reviewer by whatever stable signal your
> harness entry defines.

## The reviewer's state machine

Every review pass moves through these states:

- **Reviewing** — the reviewer is actively looking. *(Wait.)*
- **Approved** — the reviewer is satisfied. *(Done — hand back to the human.)*
- **Finished-with-findings** — the reviewer completed a pass and posted one or
  more review threads, **without** approving. *(Address them.)*

The load-bearing transition is **reviewing → no-longer-reviewing-without-
approval**. That is the signal a pass finished *with findings*. Do not keep
waiting for an approval that will not come — switch to handling threads as soon
as that transition is observed.

After you push a fix, the reviewer re-enters **reviewing** for the next pass.
Multiple passes are normal.

## When to invoke

As soon as an MR is pushed and an automated reviewer is configured. Default to
invoking this skill on any post-push handoff where a verdict is expected. If you
enter mid-stream on an MR the reviewer is already reviewing, skip the initial
trigger (step 2) — the review is already in flight.

## The loop

```
  ┌─────────────────────────────────────────────────────────────┐
  │ 1. Identify the MR                                            │
  │ 2. Trigger the first review (deterministic kickoff)          │
  │ 3. Snapshot current state (so the next poll detects *new*)   │
  │ 4. Poll, decide, act:                                         │
  │      approved?              → DONE, hand back to human        │
  │      reviewing?             → sleep, re-poll                  │
  │      finished-with-findings → address (step 5)                │
  │      nothing yet            → sleep, re-poll                   │
  │ 5. Address every finding (test-first, in this MR)            │
  │ 6. Push, reply inline, resolve each thread                   │
  │ 7. Re-trigger the review                                     │
  │ 8. Return to step 3                                          │
  └─────────────────────────────────────────────────────────────┘
```

### 1. Identify the MR

Use the MR the human named, or the one pushed in this session for the current
branch. Confirm it is open and was pushed in this session before entering the
loop — don't loop on a stale branch.

### 2. Trigger the first review

Reviewers don't always start automatically. Explicitly trigger the review once,
right after the first push, before the first poll. (Your harness entry defines
how — a comment, a command, an API call.) This is idempotent: if the reviewer
would have started on its own, the redundant trigger is harmless.

### 3. Snapshot

Capture the current set of reviewer signals and open threads, so the next poll
detects *new* signals rather than re-reacting to old ones.

### 4. Poll, decide, act

Read the **reviewer-state signal first**, threads second — the state is the
run-status, the threads are the run-output.

| State | Decision |
|---|---|
| Approved | Loop is done. Announce and hand back. |
| Reviewing | Sleep, then re-poll. |
| Finished-with-findings (threads present, not approved) | Address them (step 5). |
| Nothing yet (no state, no threads) | Reviewer hasn't started, or a fresh pass is pending. Sleep, re-poll. |

Notes:

- A new push does **not** reliably re-trigger the reviewer. After every fix, use
  the explicit trigger (step 7).
- The reviewer may post an advisory summary without approving. Only the
  **approved** state is the terminal signal.

### 5. Address every finding

Each unresolved thread is a finding that must land a fix **in this MR** — no
follow-up issues, no deferral. The bar is the
[`post-implementation-audit`](../post-implementation-audit/SKILL.md) bar:

1. **Read the finding twice**, then read the surrounding code. Reviewers are
   usually right but sometimes context-thin. Decide whether the suggested change
   is the *best outcome* or whether the underlying concern is better addressed
   differently. If you disagree, see "Disagreeing," below.
2. **Write the test first.** For every code change, add or update a test that
   *fails on the current code* and *passes after the fix* — even for "obvious"
   fixes. Obvious code regresses too.
3. **Coverage must not regress.** Capture the touched module's coverage before
   changing it; after the fix, re-check. If a number drops, add the missing test
   before committing.
4. **Project conventions still apply** — the engineering standards, the contract
   as authority, documentation on public items. A reviewer finding is a finding,
   not a license to skip the rules.
5. **Commit with a thread-linked message** (Conventional Commits; reference the
   finding in scope/footer, e.g. `fix(parser): reject empty input (review thread #12)`).

### 6. Push, reply, resolve

After pushing the fix:

- **Reply** on each thread you addressed, quoting the commit and a one-line
  summary of the fix (so the thread is self-contained when read later).
- **Resolve** each thread you actually fixed (or where the human approved a
  justified push-back). Resolving without a real fix breaks the next reader's
  trust in the resolved-status signal.

(Your harness entry supplies the exact reply/resolve commands.)

### 7. Re-trigger

After all addressed threads are replied-to and resolved, explicitly trigger the
next review pass. This is required because a push alone does not reliably
re-trigger. Trigger **only after** the fix push and the replies/resolves have
landed — otherwise the reviewer starts the next pass against stale state and
burns a cycle.

### 8. Loop

Return to step 3 with refreshed snapshots. Each pass is a fresh
reviewing → (approved | finished-with-findings) cycle. Stop on **approved**.

## Polling cadence

- First poll after push: ~60s (reviewers usually signal within a minute or two).
- Routine poll while reviewing: ~120s.
- Finished-with-findings: don't poll — switch to thread handling immediately.
- No signal at all after ~5 minutes from push: ping the human — the reviewer may
  not be configured, or the push didn't land. Re-confirm the push.
- Reviewing for an unusually long time with no activity: ping the human — the
  reviewer may have stalled.

Don't poll faster than ~60s — reviewers don't react that fast and it wastes
resources.

> **Detection vs. delivery.** If you run the poll as a background task, treat the
> task's own output as the authoritative record of the verdict; any
> conversation-side notification is best-effort and can be dropped. After any
> quiet period longer than a few minutes, re-read the task output *and* re-fetch
> the reviewer state directly before assuming "still reviewing."

## Disagreeing with the reviewer

The reviewer is usually right, but not always. When your read of the contract or
code says a finding is wrong, redundant, or stylistic-without-justification:

1. **Do not dismiss it unilaterally.** Stop and surface to the human: what the
   reviewer says, what the contract/code says, your reasoning, and a
   recommendation (address as-is / push back / decline).
2. **The human decides.** Then follow through — reply with the technical
   reasoning if pushing back or declining; address it if not.
3. **Never argue inline without checking with the human first.** Review threads
   are read by people too; a wrong reply costs more than a one-minute
   clarification.

## Anti-patterns

- **Resolving threads without a real fix or approved disagreement.** The
  resolved status is load-bearing; the next reader trusts it.
- **Skipping the test** because the fix is "obvious."
- **Replying "fixed" only.** Quote the commit and a one-line summary.
- **Continuing past an approval** to chase stale threads. Approval means the
  reviewer is satisfied with the current state; re-confirm with the human before
  bulk-resolving leftovers.
- **Hard-coding the reviewer's identity or signal mechanism.** That belongs in
  the harness entry, matched by a stable signal.

## What this skill is not

- **A code-review skill.** The actual fixes come from the implementation and
  audit skills; this skill decides *when* they fire and reports the result back
  to the platform.
- **A merge skill.** Approval does not auto-merge. The human owns the merge
  decision. Stop the loop on approval and hand back.
- **A way to delegate judgment to the reviewer.** If you disagree, escalate to
  the human.
