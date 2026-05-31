# Harness: opencode

Wiring opencode to honor the AAD process. See
[`../_generic/README.md`](../_generic/README.md) for the abstract contract this
implements.

## 1. Load the operating contract at session start

opencode reads a root `AGENTS.md` automatically, so the operating contract is
loaded with no extra wiring. (opencode treats `AGENTS.md` as project
instructions.)

## 2. Inject the coding rule list before the agent writes code

Follow wiring 2 in [`../_generic/README.md`](../_generic/README.md): inject the
active stack's rule list (e.g.
`stack-example/rust-github/engineering-standards.rules.md`) deterministically
where opencode's hook mechanism allows — a per-turn injection (robust) and, if
available, a pre-edit reminder on the write/edit tool. The model-decided
[`writing-code`](../../.agents/skills/writing-code/SKILL.md) skill covers the
case where a hook point isn't available. Verify the exact hook event names
against your installed opencode version before wiring; the audit and
commit-stage lints remain the enforcement backstop.

## 3. Format-on-write

opencode supports formatters/hooks via its config (`opencode.json` /
`.opencode/`). Configure the stack formatter to run on file write so edits stay
formatted. For the Rust stack, run `cargo +nightly fmt` on changed files; swap
in your stack's `{{format}}`.

## 4. Skills

opencode exposes a skill mechanism. Register the repo's
[`.agents/skills/`](../../.agents/skills/) so `post-implementation-audit` and
`waiting-for-review` are loadable by name; the operating contract also references
them by path at the right steps.

## 5. Contract tooling via MCP (optional)

opencode supports MCP servers. If your project exposes
contract-query/verification commands, register the server in opencode's config so
the agent can resolve units and run the contract-validate/traceability/deferral
and commit-stage checks directly.

## 6. Automated-reviewer mappings (for `waiting-for-review`)

Record, for your reviewer + platform:

- **Trigger a review:** the trigger comment/command for your reviewer.
- **Read state:** the concrete signal (reaction/status/label/check) your reviewer
  uses, matched by a stable substring rather than a hard-coded identity.
- **Reply / resolve:** your platform's review-thread reply and resolve commands.

These map the tool-neutral
[`waiting-for-review`](../../.agents/skills/waiting-for-review/SKILL.md) state
machine onto real commands for opencode.
