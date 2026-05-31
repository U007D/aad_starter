# Harness: Codex CLI

Wiring Codex CLI to honor the AAD process. See
[`../_generic/README.md`](../_generic/README.md) for the abstract contract this
implements. Hook facts here are from the
[Codex hooks docs](https://developers.openai.com/codex/hooks) (events, matchers,
`additionalContext`) and [config](https://developers.openai.com/codex/config-reference).

## 1. Load the operating contract at session start

Codex CLI reads a root `AGENTS.md` automatically, so the operating contract loads
with no extra wiring.

## 2. Inject the coding rule list before the agent writes code (deterministic)

Enable hooks (`[features] hooks = true` in `config.toml`) and define them in
`.codex/hooks.json` (or inline `[hooks]`). Codex injects model-visible context
via the `additionalContext` field in the hook's JSON stdout.

**Per-turn (robust) — `UserPromptSubmit`:** fires before each prompt is sent;
returns `additionalContext` added as developer context. (Matcher is ignored for
this event — it always fires.)

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "printf '{\"hookSpecificOutput\":{\"hookEventName\":\"UserPromptSubmit\",\"additionalContext\":%s}}' \"$(jq -Rs . < stack-example/rust-github/engineering-standards.rules.md)\""
          }
        ]
      }
    ]
  }
}
```

**Pre-edit reminder — `PreToolUse`** matching the file-edit tool. In Codex,
edits go through `apply_patch` (matchable as `apply_patch`, `Edit`, or `Write`).
Return `additionalContext` to prime without blocking:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "apply_patch|Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "printf '{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"additionalContext\":\"Write to the rules in stack-example/rust-github/engineering-standards.rules.md (panic-free, document public items, no #[allow], explicit overflow ops).\"}}'"
          }
        ]
      }
    ]
  }
}
```

> **Verified caveat.** Codex's docs describe `PreToolUse` as *"a guardrail rather
> than a complete enforcement boundary"* — shell/`unified_exec` interception is
> incomplete and non-shell/non-MCP tools aren't intercepted, so the agent can
> sometimes route around it. That's fine here: we use it to *prime context*, not
> to enforce. The robust injection point is `UserPromptSubmit` (always fires);
> enforcement is the audit + commit-stage lints.
>
> Command hooks must be reviewed/trusted via `/hooks` before they run (by hash);
> re-trust after editing them.

## 3. Format-on-write

Wire a post-edit step (e.g. via `PostToolUse` matching `apply_patch|Edit|Write`,
or the `Stop` hook) that runs your stack's `{{format}}` over changed files — for
the Rust stack, `cargo +nightly fmt`.

## 4. Skills

Point the agent at `.agents/skills/`. The operating contract instructs it to
invoke `writing-code`, `post-implementation-audit`, and `waiting-for-review` by
path at the right steps.

## 5. Contract tooling (optional)

If your project exposes contract-query/verification commands as a tool server,
register it in Codex's config so the agent can resolve units and run the Gate
checks directly.

## 6. Automated-reviewer mappings (for `waiting-for-review`)

If you use Codex as the *automated reviewer* (Step 3.3), map its signals:

- **Trigger a review:** post the reviewer's trigger phrase as a top-level MR
  comment (deterministic kickoff).
- **Read state:** the reviewer signals via reactions/threads on the MR; match it
  by a stable handle substring (installs vary), and map
  "reviewing"/"approved"/"finished-with-findings" onto the skill's state machine.
- **Reply / resolve:** your platform's review-comment reply and thread-resolve
  APIs.
