# Stack Example: _TEMPLATE_

Copy this file to `stack-example/<your-stack>/README.md` and fill it for your
toolchain. A stack example resolves the abstract `{{placeholders}}` the neutral
core uses into real commands, and supplies the config that enforces the
[engineering standards](../docs/engineering-standards.md). **The process does not
change — only these commands and configs do.**

See [`rust-github/`](rust-github/) for a complete worked example to model yours
on.

## Command vocabulary (resolve every placeholder)

| Placeholder | Your command |
|---|---|
| `{{build}}` | |
| `{{test}}` | |
| `{{lint}}` | _(must fail on any warning)_ |
| `{{format}}` | |
| `{{format-check}}` | |
| `{{coverage}}` | |
| `{{coverage-check}}` | _(enforce the 100% logic-coverage target / your floor)_ |
| `{{commit-lint}}` | _(Conventional Commits check)_ |
| `{{system-tests}}` | |
| `{{perf-tests}}` | _(with a regression gate per threshold tier)_ |
| `{{slow-verification}}` | _(mutation / fuzz / chaos / deep property)_ |
| `{{commit-stage}}` | _(the fast local pipeline script)_ |

## The commit stage

Write a `commit-stage` script that chains the fast checks (format, lint, build,
unit + fast integration tests, coverage, commit-message lint) and run it before
every push. CI runs the same checks. Keep it fast; push slow suites to the
scheduled non-functional stage (see
[continuous-delivery.md](../docs/continuous-delivery.md)).

## Configuration files

List the config files that enforce the standards on your stack, and what each
enforces. At minimum, find your stack's mechanism for each row:

| Standard | Your mechanism |
|---|---|
| Memory safety / forbid unsafe escape hatches | |
| Panic-free (no unchecked unwrap / index) | |
| Explicit arithmetic-overflow behavior | |
| Suppression that re-warns (expect-over-allow) | |
| Document every public item | |
| Zero warnings | |
| 100% logic-coverage target | |
| Behavior-constraining tests (mutation) | |
| Dependency vetting (advisories / licenses / unsafe) | |
| Verify external APIs (no guessing) | _keep verified refs in `spec/foundation/references/`_ |

## Tests

State where each test type lives, the naming convention, and which run in the
fast commit stage vs. the scheduled non-functional stage.

## CI

Copy [`../../.github/workflows/ci.example.yml`](../.github/workflows/ci.example.yml)
(or your platform's equivalent) and replace the `{{…}}` `run:` lines with the
commands above so local and CI run the same pipeline.
