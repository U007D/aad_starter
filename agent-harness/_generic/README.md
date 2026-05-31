# Agent Harness Wiring — the generic contract

An **agent harness** is the tool you drive a coding agent *through* — Claude
Code, Codex CLI, T3 Code, opencode, and so on. This directory holds the
per-harness configuration that makes *that harness* honor the AAD process. This
`_generic` entry defines the abstract wiring contract; each sibling folder maps
it onto a specific harness.

> **Terminology.** The *agent* is the model. The *harness* is the tool that runs
> it. The *automated reviewer* is the bot in Step 3.3's loop. This folder wires
> the harness (and points the reviewer wiring at the
> [`waiting-for-review`](../../.agents/skills/waiting-for-review/SKILL.md) skill).

## What every harness must be wired to do

Regardless of harness, five wirings make the process work. Implement whichever
your harness supports; the more it supports, the less the agent has to remember.

1. **Load the operating contract at session start.** The agent must read
   [`AGENTS.md`](../../AGENTS.md) (and its `spec/` references) when a session
   begins, so the contract is in context before any work. Most harnesses do this
   automatically from a root `AGENTS.md`/`CLAUDE.md`; if yours doesn't, wire a
   session-start step that loads it.

2. **Inject the coding rule list before the agent writes code (deterministic).**
   The standards must be present *as the agent codes*, not just enforced at the
   audit. The model-decided
   [`writing-code`](../../.agents/skills/writing-code/SKILL.md) skill loads the
   active stack's rule list (e.g.
   `stack-example/rust-github/engineering-standards.rules.md`), but to make
   pickup **deterministic** rather than model-dependent, wire two hooks where the
   harness supports them:
   - a **per-turn** hook (a `UserPromptSubmit`-equivalent) that injects the rule
     list (or a pointer + reminder) at the start of each turn — the robust path,
     fires regardless of what the agent does; and
   - a **pre-edit** hook (a `PreToolUse`-equivalent matching the edit/write tool,
     scoped to source files) that injects a terse "write to the rules" reminder
     before each source edit.

   This is *priming context*, not enforcement — the audit (Step 3.2) and the
   commit-stage lints are the hard backstop, so a missed injection cannot reach
   merge. All three reference harnesses (Claude Code, Codex CLI, Kimi Code)
   support both hook points; their entries give concrete configs.

3. **Format-on-write.** After the agent writes or edits a source file, run the
   stack's formatter on it (`{{format}}` from your stack profile). This keeps
   diffs clean and the commit stage fast. Wire it as a post-edit/post-write hook.

4. **Make the verification skills discoverable and invokable.** The agent must be
   able to load and follow the skills in
   [`.agents/skills/`](../../.agents/skills/): `writing-code` (Step 3.1),
   `post-implementation-audit` (Step 3.2) and `waiting-for-review` (Step 3.3).
   If your harness has a skills/tools mechanism, register them; otherwise the
   operating contract instructs the agent to read them by path at the right step.

5. **Expose the contract tooling (optional but recommended).** If your harness
   supports tool servers (e.g. MCP), expose the project's contract-query and
   verification commands so the agent can resolve units, run the
   contract-validate/traceability/deferral checks, and run the commit stage
   without shelling out blindly.

## Automated-reviewer wiring

Step 3.3 needs an automated reviewer on merge requests. The
[`waiting-for-review`](../../.agents/skills/waiting-for-review/SKILL.md) skill is
**tool-neutral**: it describes the reviewer's state machine (reviewing →
approved | finished-with-findings) abstractly. Your harness/platform entry must
map that onto concrete signals:

- **How to trigger** a review (a comment, a command, an API call).
- **How to read the reviewer's state** (a reaction/emoji, a review status, a
  label, a check run) — matched by a *stable signal*, never a hard-coded bot
  identity.
- **How to reply to and resolve** review threads.

Record these mappings in your harness entry so the skill's abstract steps resolve
to real commands.

## What goes in a harness entry

Each sibling folder (`claude-code/`, `codex-cli/`, `t3-code/`, `opencode/`)
contains a short README that states, for that harness:

- where its config lives and what to put there;
- how it loads `AGENTS.md` at session start (or how to wire it if it doesn't);
- the concrete per-turn and pre-edit hook config that injects the coding rule
  list (wiring 2 above);
- how to wire the format-on-write hook to `{{format}}`;
- how it discovers/invokes the skills;
- (if supported) how to register the contract tool server;
- the concrete reviewer-state mappings for the `waiting-for-review` skill.

Keep harness entries thin — they are *adapters* from the neutral process to one
tool, not a place to restate the process.
