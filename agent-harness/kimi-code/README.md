# Harness: Kimi Code

Wiring Kimi Code (Moonshot AI's coding-agent CLI, `@moonshot-ai/kimi-code`) to
honor the AAD process. See [`../_generic/README.md`](../_generic/README.md) for
the abstract contract this implements. Hook facts here are from the
[Kimi Code hooks docs](https://moonshotai.github.io/kimi-code/en/customization/hooks.md).

> Applies to **Kimi Code** (TypeScript, the active harness). The older Python
> **Kimi CLI** (`kimi-cli`) documents the same hook event names (marked Beta) and
> is being wound down into Kimi Code.

## 1. Load the operating contract at session start

Kimi Code uses `AGENTS.md` as its project-instructions convention (its `/init`
generates one; agents are told to follow the nearest `AGENTS.md`). Keep the root
[`AGENTS.md`](../../AGENTS.md). (Kimi Code does **not** use `CLAUDE.md`.)

> The exact auto-load mechanism (injected at startup vs. read on demand) isn't
> spelled out in the docs; if in doubt, also wire a `SessionStart` hook (below)
> to guarantee the contract/rules are in context.

## 2. Inject the coding rule list before the agent writes code (deterministic)

Kimi Code hooks are configured as `[[hooks]]` array-of-tables in
`~/.kimi-code/config.toml` (fields: `event`, optional `matcher` regex, `command`,
`timeout`). Payload arrives as JSON on stdin; hook stdout is injected into model
context.

**Per-turn (robust) — `UserPromptSubmit`:** fires only for real user messages;
stdout is wrapped as `<hook_result hook_event="UserPromptSubmit">…</hook_result>`
and included in model context before the turn continues.

```toml
[[hooks]]
event = "UserPromptSubmit"
command = "cat stack-example/rust-github/engineering-standards.rules.md"
timeout = 30
```

**Pre-edit reminder — `PreToolUse`** matching the write/edit tool (built-in tool
names include `Write`, `Edit`, `Bash`). It fires before permission checks; emit a
terse reminder (exit 0 with stdout/`message`) to prime — do not block:

```toml
[[hooks]]
event = "PreToolUse"
matcher = "Write|Edit"
command = "printf 'Write to the rules in stack-example/rust-github/engineering-standards.rules.md (panic-free, document public items, no #[allow], explicit overflow ops).'"
timeout = 30
```

Swap the rule-list path for your stack profile. A `SessionStart` hook (matcher
`startup|resume`) or a plugin `sessionStart.skill` can inject the rules once per
session as an additional belt-and-suspenders.

> Injection primes context; enforcement remains the `post-implementation-audit`
> skill and the commit-stage lints.

## 3. Format-on-write

Wire a `PostToolUse` hook (matcher `Write|Edit`) that runs your stack's
`{{format}}` on the changed file — for the Rust stack, `cargo +nightly fmt`.

## 4. Skills

Kimi Code supports Agent Skills (injected into the system prompt) and a plugin
`sessionStart.skill`. Register the repo's
[`.agents/skills/`](../../.agents/skills/) so `writing-code`,
`post-implementation-audit`, and `waiting-for-review` are discoverable; the
operating contract also references them by path.

## 5. Contract tooling (optional)

If Kimi Code exposes a tool-server mechanism in your version, register your
project's contract-query/verification commands so the agent can run the Gate
checks directly.

## 6. Automated-reviewer mappings (for `waiting-for-review`)

Record, for your reviewer + platform: how to trigger a review, how to read the
reviewer's state (matched by a stable signal, not a hard-coded identity), and how
to reply to and resolve threads — mapping the tool-neutral
[`waiting-for-review`](../../.agents/skills/waiting-for-review/SKILL.md) state
machine onto real commands.
