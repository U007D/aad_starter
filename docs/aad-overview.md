# AAD Overview: Why Constraint + Verification Is the Whole Game

This document explains *why* the process in
[`workflow_strategic_plan.md`](workflow_strategic_plan.md) is shaped the way it is. If the
strategic plan is the "what," this is the "why."

## The problem AAD solves

An AI coding agent is a powerful but unreliable generator. On any given task it
will usually produce something plausible, frequently produce something correct,
and occasionally produce something subtly wrong in a way that looks correct.
The same is true — to a lesser but real degree — of human engineers. The
unreliability is not a bug to be trained away; it is the nature of the tool.

A process that depends on the generator being right is therefore fragile. A
process that *assumes the generator will sometimes be wrong, and is built to
catch it*, is robust. AAD is the second kind.

## First principle 1: Constraint raises reliability

A generator asked an open-ended question explores a huge space of possible
answers, and the larger that space, the more room for a wrong turn. Narrow the
space with an explicit, authoritative contract — "implement *exactly* this
interface, with *exactly* these semantics" — and the generator's reliability
goes up, because most of the ways to be wrong have been ruled out before it
starts.

This is why the model front-loads so much definition:

- **Requirements** pin down *what must be true*.
- **The contract** pins down *the exact design* to build against, and forbids
  inventing "equivalent" alternatives.
- **The work plan** pins down *small, scoped units* so each task is a narrow
  question, not an open-ended one.

Every constraint is a reduction in the number of ways the work can go wrong.

## First principle 2: Verification beats trust

Constraint reduces error; it does not eliminate it. The second principle is
that you never trust an output — you *test* it. And not once: software changes
constantly, so correctness must be **re-verified continuously**, cheaply, and
automatically. The tests you write are not a backward-looking proof that today's
code works; they are a forward-looking guarantee that tomorrow's changes
haven't broken it.

This is why the model is built from **Gates and loops** rather than hand-offs:

- Every step ends in a **Gate** — a test the work must pass.
- A failed Gate doesn't stop the line; it **transforms the work and re-tests**.
- Drift between any two authoritative artifacts (requirement, contract, code,
  test) is detected and resolved **in the same change**, never deferred.

## Why these two principles need each other

Constraint without verification is wishful thinking — a beautiful contract no
one checks the code against. Verification without constraint is exhausting — you
test endlessly because the work could be anything. Together they compound: tight
constraints make verification cheap (there's less to check), and cheap
verification makes tight constraints credible (you actually confirm they held).

## The two invariants that hold it together

- **Traceability.** Every artifact links back to the authoritative thing it
  serves: requirement ↔ contract ↔ Feature ↔ Story ↔ Task ↔ test ↔ code. A
  break in that chain is a defect, because it means something exists that no one
  asked for, or something was asked for that nothing delivers.
- **Authority.** For every decision there is exactly one source of truth.
  Everything else is *derived* from it and must be re-synced when it drifts.
  When the contract and the code disagree, you do not shrug — you decide which
  is authoritative and make the other match, in the same change.

## What this buys you

A team — human or AI or both — operating this way gets:

- **Lower total cost of ownership.** Drift is caught when it is cheap (at the
  keystroke) instead of when it is expensive (in production).
- **Parallelism without chaos.** Because the work plan produces small,
  independent units, many agents/engineers can work at once without colliding.
- **Reliability you can demonstrate.** Correctness is not asserted; it is
  shown, repeatably, by the Gates.

The rest of the documents make this concrete. Start with
[`workflow_strategic_plan.md`](workflow_strategic_plan.md).
