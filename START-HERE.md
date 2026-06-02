# Start Here

This is the ordered checklist to stand up a project on the AAD process — from an
empty repository to your first audited, reviewed, merged Story. It assumes no AI
expertise. Follow the steps in order. **Loops are marked `↻`** — they are normal,
not failures.

If you only read one other thing first, read
[`docs/workflow_strategic_plan.md`](docs/workflow_strategic_plan.md). It is the
model everything below executes.

---

## Part A — One-time setup

### A1. Copy this starter into your repository
Copy the contents of `aad_starter/` into your project root. You now have
the neutral process (`docs/`, `AGENTS.md`, `.agents/skills/`, `spec/`,
`.github/`) plus examples (`stack-example/`, `agent-harness/`).

Then create the labels the issue templates apply (the `Story` and `Feature`
labels are required; the Issue Type labels make filtering Stories by
architectural layer possible — pick the ones that match your project shape):

```bash
# Required (issue templates reference these by name):
gh label create Story   --color a2eeef --description "Agent-ready unit of deliverable work"
gh label create Feature --color 0075ca --description "Coherent slice of requirements; parent of Stories"

# Optional — Issue Type labels (one per Story; filter the tracker by type):
gh label create Tooling      --color fbca04 --description "Issue Type: build/dev tooling"
gh label create Core         --color 5319e7 --description "Issue Type: cross-cutting / shared code"
gh label create Unit         --color f9d0c4 --description "Issue Type: a specific component"
gh label create Adapter      --color c5def5 --description "Issue Type: board-/ISA-specific code"
gh label create Requirements --color 006b75 --description "Issue Type: spec/requirements/ work"
gh label create Contract     --color b60205 --description "Issue Type: spec/units/ or spec/foundation/ work"
```

See [`AGENTS.md`](AGENTS.md) "Issue tracker conventions" for the full Story /
Feature body shape (numbered Goals/subgoals, `Contracts` field that's never
"N/A", Tests-per-Task correlation, etc.).

### A2. Choose and wire your stack
Your stack is your language + tooling. The process is stack-neutral; the commands
are not.
- If you work in **Rust on GitHub**, copy the config files from
  [`stack-example/rust-github/`](stack-example/rust-github/) to your root and use
  its command vocabulary wherever the docs say `{{…}}`.
- Otherwise, copy [`stack-example/_TEMPLATE.md`](stack-example/_TEMPLATE.md) to
  `stack-example/<your-stack>/README.md` and fill in every `{{placeholder}}` and
  every standards-enforcement row.

### A3. Wire your agent harness
Pick the tool you run your coding agent through and follow its entry in
[`agent-harness/`](agent-harness/) (`claude-code`, `codex-cli`, `kimi-code`,
`t3-code`, `opencode`, or `_generic` for anything else). At minimum: confirm the
harness loads `AGENTS.md` at session start; wire the deterministic hooks that
inject the coding rule list before the agent writes code (per-turn + pre-edit);
and wire format-on-write to your `{{format}}`.

### A4. Set up the automated reviewer
Configure an automated reviewer on your merge requests, and fill in the
reviewer-state mappings in your harness entry (trigger / read-state / reply /
resolve). This is what Step 3.3's
[`waiting-for-review`](.agents/skills/waiting-for-review/SKILL.md) skill drives.

### A5. Confirm the pipeline runs
Copy [`.github/workflows/ci.example.yml`](.github/workflows/ci.example.yml) to
`.github/workflows/ci.yml`, replace its `{{…}}` `run:` lines with your stack
commands, and confirm a trivial change makes the commit stage run (and fail
correctly on a deliberate lint/format error). Per
[`docs/continuous-delivery.md`](docs/continuous-delivery.md), you should be able
to run the same commit stage locally before pushing.

---

## Part B — Phase 1: Define the Work

### B1. Write requirements ↻
In [`spec/requirements/`](spec/requirements/), capture observable, testable
requirements (functional + non-functional), each with a stable id, using the id
scheme and template there. **Gate:** each requirement is atomic, testable,
uniquely identified, unambiguous. *On fail, rewrite/split and re-check (↻).*

### B2. Write the contract ↻
In [`spec/`](spec/): fill `foundation/` (architecture, testing strategy, shared
types), author units from [`spec/units/_TEMPLATE.md`](spec/units/_TEMPLATE.md),
and register everything in [`spec/manifest.toml`](spec/manifest.toml). Keep
numbered sections; no deferral; no guessed external APIs (keep verified refs in
`spec/foundation/references/`). **Gate:** every requirement maps to ≥1 contract
section and back; the contract validates internally; no deferral markers. *On
fail, amend the contract — or loop back to B1 if a requirement was wrong (↻).*

---

## Part C — Phase 2: Develop the Work Plan

### C1. Decompose with the Work-Breakdown Loop ↻
Take a Feature (file one with the Feature template). Break it into Stories
(Story template), preferring **independent** Stories — no merge conflicts, no
duplicative test coverage. Record dependencies only where necessary (e.g. a
shared unit built once and depended on). Size each on the Fibonacci scale. **This
is a loop:** any Story that is too large/complex (or fails its Gate) becomes the
"Feature" and is broken down again (↻).

**Per-Story Gate:** unblocked or blocked only by a named dependency; complexity
≤ 5 (or 8 with rationale); every Task carries an AC and the Tasks cover all the
Story's ACs; the Story names the tests it will add first; non-overlapping test
surface with siblings. *On fail, re-decompose (↻).*

---

## Part D — Phase 3: Execute the Work Plan (per Story)

Do this for each ready Story. Many Stories can run in parallel because C1 made
them independent. The detailed rules are in [`AGENTS.md`](AGENTS.md); the short
form:

### D1. Implement test-first (TDD) ↻
Invoke the [`writing-code`](.agents/skills/writing-code/SKILL.md) skill so the
active stack's coding rule list is in context before you type. Confirm the Story
is unblocked and owns a non-conflicting surface. Write the named tests first;
watch them fail. Write the minimum code to pass, matching the contract exactly
and obeying the rule list. **Gate:** named tests exist and pass. *On fail, fix
and re-run (↻).*

### D2. Self-audit ↻
Run the
[`post-implementation-audit`](.agents/skills/post-implementation-audit/SKILL.md)
skill: drift → "anything missing?" (≥2 rounds until two consecutive clean ↻) →
test breadth & coverage. **Every finding lands in this same commit — no
deferral.** Then run the commit stage locally to green. **Gate:** no unresolved
drift; coverage/quality floors met; AC satisfied; contract in sync. *On fail,
land the fix here — looping back to D1, or to B2 if the drift is a contract
discovery (↻).*

### D3. Independent review ↻
Open a merge request with `Closes #<story>` in the description. Run the
[`waiting-for-review`](.agents/skills/waiting-for-review/SKILL.md) skill: trigger
→ poll → address every finding in this MR (test-first, no coverage regression) →
reply/resolve → re-trigger until approved. **Gate:** CI green **and** reviewer
approval — neither alone. *On fail, fix and re-review (↻).*

### D4. Close out
Merge; the Story closes automatically. Confirm the board matches reality and the
requirement→contract→Story→test→code chain is intact. Route any newly-discovered
work back to Part B/C as tracked items — never fold it silently into this Story.

---

## The shape to remember

```
A. Set up (stack + harness + reviewer + pipeline)
        │
B. Define the Work     → requirements ↻ → contract ↻
        │
C. Develop the Plan    → Work-Breakdown Loop ↻ (Feature → Stories → Tasks/AC)
        │
D. Execute (per Story) → implement ↻ → self-audit ↻ → review ↻ → close
        │
        └── discoveries route back to B/C
```

Every `↻` is a Gate doing its job: test, and on failure transform the work and
test again. That loop — not any single attempt — is where reliability comes
from.
