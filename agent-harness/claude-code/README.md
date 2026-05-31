# Harness: Claude Code

Wiring Claude Code to honor the AAD process. See
[`../_generic/README.md`](../_generic/README.md) for the abstract contract this
implements. Hook facts here are from the
[Claude Code hooks reference](https://docs.claude.com/en/docs/claude-code/hooks).

## 1. Load the operating contract at session start

Claude Code reads a root `CLAUDE.md` automatically. This repo ships `CLAUDE.md`
as a symlink to [`AGENTS.md`](../../AGENTS.md), so the operating contract loads
with no extra wiring.

## 2. Inject the coding rule list before the agent writes code (deterministic)

Claude Code supports both injection points. Configure them in
`.claude/settings.json`. Use a small script that prints the active stack's rule
list (or a pointer + reminder) so the model sees it.

**Per-turn (robust) — `UserPromptSubmit`:** fires before Claude processes each
prompt; stdout is added to the model's context.

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "cat ${CLAUDE_PROJECT_DIR}/stack-example/rust-github/engineering-standards.rules.md"
          }
        ]
      }
    ]
  }
}
```

**Pre-edit (per-source-edit reminder) — `PreToolUse`** with matcher `Edit|Write`
and the `if` filter narrowing to source files. It fires *before* the edit; emit a
terse reminder as context (do **not** deny — this primes, it doesn't enforce):

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "if": "Edit(*.rs)",
            "command": "printf 'Reminder: write to the rules in stack-example/rust-github/engineering-standards.rules.md (panic-free, document public items, no #[allow], explicit overflow ops).'"
          }
        ]
      }
    ]
  }
}
```

Swap the `*.rs` glob and the rule-list path for your stack profile. These hooks
can also live in the [`writing-code`](../../.agents/skills/writing-code/SKILL.md)
skill's frontmatter (Claude Code supports hooks in skill frontmatter, scoped to
the skill's lifetime) if you prefer them bound to the skill rather than global.

> Injection primes context; it is not the enforcement boundary. The
> `post-implementation-audit` skill and the commit-stage lints are the backstop.

## 3. Format-on-write

Add a `PostToolUse` hook matching `Write|Edit` that runs your stack formatter on
the edited file:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "jq -r '.tool_input.file_path // .tool_response.filePath' | { read -r f; [[ \"$f\" == *.rs ]] && cargo +nightly fmt -- \"$f\" || true; } 2>/dev/null || true",
            "statusMessage": "Formatting..."
          }
        ]
      }
    ]
  }
}
```

Swap the `*.rs` / `cargo +nightly fmt` for your stack's `{{format}}`.

## 4. Skills

Place the skills under `.claude/skills/` (or symlink the repo's
`.agents/skills/`). The operating contract instructs the agent to invoke
`writing-code` (Step 3.1), `post-implementation-audit` (Step 3.2), and
`waiting-for-review` (Step 3.3) by path; registering them here adds discovery.

## 5. Contract tooling via MCP (optional)

If you build contract-query/verification commands, expose them as an MCP server
in `.mcp.json` so the agent can resolve units and run the
contract-validate/traceability/deferral and commit-stage checks directly.

## 6. Automated-reviewer mappings (for `waiting-for-review`)

Fill these in for your reviewer + platform and keep them here:

- **Trigger a review:** _e.g._ `gh pr comment <pr> --body "@<reviewer> review"`
- **Read state:** _e.g._ reactions on the PR (`gh api repos/<o>/<r>/issues/<pr>/reactions`); map "reviewing"/"approved" to your reviewer's signals (match the reviewer by a case-insensitive handle substring, not a hard-coded identity).
- **Reply / resolve a thread:** _e.g._ `gh api ... /pulls/<pr>/comments` (reply) and the GraphQL `resolveReviewThread` mutation (resolve).
