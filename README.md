# AAD Starter

A reusable starting point for running **any** software project under
**AI-Assisted Development (AAD)**. It packages a project-agnostic engineering
process — the kind that keeps AI agents (and humans) producing reliable,
verifiable work — so a new project can adopt it on day one instead of
rediscovering it.

## Why this exists

Two ideas drive everything here:

1. **Constraint raises reliability.** An AI model — like a human engineer —
   produces more reliable output when the space of acceptable answers is
   narrowed by an explicit, authoritative contract.
2. **Verification beats trust.** Reliability is a property of *loops that detect
   drift and validate results*, not of any single generation. Every step of the
   process is checked against an authoritative input before its output is
   allowed to flow downstream.

See [`docs/aad-overview.md`](docs/aad-overview.md) for the full rationale.

## The process in one breath

The whole method is **three phases**:

1. **Define the Work** — capture *requirements*, then turn them into an
   authoritative *contract* (architecture + behavior/interfaces).
2. **Develop the Work Plan** — decompose the contract into a *Feature → Story →
   Task* hierarchy of small, independently-deliverable, parallelizable units.
3. **Execute the Work Plan** — for each Story, using TDD: build, self-audit,
   get independent review, and close — with every step guarded by a **Gate**
   (a test that, on failure, sends the work back to be fixed and re-tested).

The full model is in [`docs/workflow_strategic_plan.md`](docs/workflow_strategic_plan.md). Read it
first — it is the spine everything else hangs from.

## What's in here

| Path | What it is |
|---|---|
| `docs/workflow_strategic_plan.md` | **The model.** The three-phase SDLC, its invariants, and its Gates. |
| `docs/aad-overview.md` | Why constraint + verification is the whole game. |
| `docs/engineering-standards.md` | Stack-neutral engineering standards (correctness, maintainability, reliability-as-security). |
| `docs/continuous-delivery.md` | The one-pipeline / run-it-locally-first CD discipline (Dave Farley). |
| `AGENTS.md` | The operating contract an AI agent (or engineer) follows to execute the model. |
| `.agents/skills/` | Reusable playbooks: writing code to the standards, the post-implementation self-audit, and the automated-reviewer loop. |
| `spec/` | A skeleton for *your* contract: requirements, a routing manifest, foundation docs, and a per-unit template. |
| `.github/` | Issue templates (Epic/Story), the merge-request template, and an example CI workflow. Templates apply `Story` and `Feature` labels — see [`START-HERE.md`](START-HERE.md) §A1 for the `gh label create` commands. |
| `stack-example/rust-github/` | A concrete, turnkey instantiation of the model for a Rust + GitHub project — copy and adapt. |
| `agent-harness/` | Per-harness config + instructions (Claude Code, Codex CLI, T3 Code, opencode, …) so the agent harness and automated reviewer honor the contract. |
| `START-HERE.md` | The ordered checklist a newcomer follows to stand a project up. |

## How to start

Open [`START-HERE.md`](START-HERE.md) and follow it in order. It walks you from
an empty repository to your first audited, reviewed, merged Story.

## Stack-neutral by design

The model, the contract conventions, the standards, and the skills are written
to apply to **any** language and platform. Concrete tooling lives in
`stack-example/` (Rust + GitHub is provided) so the neutral core stays portable.
To use a different stack, copy a stack example and swap its commands for your
own — the process does not change.
