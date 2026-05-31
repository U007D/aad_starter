# Harness: T3 Code

Wiring T3 Code to honor the AAD process. See
[`../_generic/README.md`](../_generic/README.md) for the abstract contract this
implements.

## 1. Load the operating contract at session start

Point T3 Code at the root [`AGENTS.md`](../../AGENTS.md) so the operating
contract is in context from the start. If the harness supports a project
instructions file or a session-start step, load `AGENTS.md` (and let it pull in
`spec/` references as needed) there.

## 2. Inject the coding rule list before the agent writes code

Follow wiring 2 in [`../_generic/README.md`](../_generic/README.md): inject the
active stack's rule list (e.g.
`stack-example/rust-github/engineering-standards.rules.md`) deterministically
where T3 Code's hook mechanism allows — a per-turn injection (robust) and, if
available, a pre-edit reminder on the write/edit tool. The model-decided
[`writing-code`](../../.agents/skills/writing-code/SKILL.md) skill covers the
case where a hook point isn't available. Verify the exact hook event names
against your installed T3 Code version before wiring; the audit and commit-stage
lints remain the enforcement backstop.

## 3. Format-on-write

If T3 Code exposes a post-edit/post-write hook, wire it to run your stack's
`{{format}}` on the edited file (for the Rust stack, `cargo +nightly fmt`). If it
does not, rely on the commit stage to format/verify before push — but a
post-edit hook keeps diffs clean and the loop fast, so prefer it where available.

## 4. Skills

Make `.agents/skills/` available to the agent. The operating contract instructs
it to invoke `post-implementation-audit` (Step 3.2) and `waiting-for-review`
(Step 3.3) by path; register them with any skills/tools mechanism the harness
offers for explicit discovery.

## 5. Contract tooling (optional)

If the harness supports tool servers, expose your project's
contract-query/verification commands so the agent can resolve units and run the
Gate checks directly.

## 6. Automated-reviewer mappings (for `waiting-for-review`)

Record, for your reviewer + platform: how to trigger a review, how to read the
reviewer's state (matched by a stable signal, not a hard-coded identity), and how
to reply to and resolve threads. These map the tool-neutral
[`waiting-for-review`](../../.agents/skills/waiting-for-review/SKILL.md) state
machine onto real commands.

> If a wiring point above isn't supported by your T3 Code version, fall back to
> the `_generic` contract: the operating contract and skills are written so the
> agent can follow the process by reading them, even without harness hooks.
