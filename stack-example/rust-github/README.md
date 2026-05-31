# Stack Example: Rust + GitHub

A concrete instantiation of the AAD model for a **Rust** workspace on
**GitHub**. It resolves the abstract `{{placeholders}}` the neutral core uses
(`{{build}}`, `{{test}}`, `{{lint}}`, `{{format}}`, `{{coverage}}`,
`{{commit-stage}}`, …) into real commands, and supplies the lint/format/coverage
configuration that enforces the [engineering
standards](../../docs/engineering-standards.md).

> **How to use this.** Copy the config files in this directory to your project
> root (adjusting as needed), and use the command vocabulary below wherever the
> neutral docs say `{{…}}`. To use a *different* stack, copy
> [`../_TEMPLATE.md`](../_TEMPLATE.md) instead and fill it for your toolchain —
> the process does not change, only these commands and configs do.

## Command vocabulary (resolves the neutral placeholders)

| Placeholder | Rust command |
|---|---|
| `{{build}}` | `cargo build --workspace --all-targets` |
| `{{test}}` | `cargo test --workspace` |
| `{{lint}}` | `cargo clippy --workspace --all-targets --all-features -- -D warnings` |
| `{{format}}` | `cargo +nightly fmt --all` |
| `{{format-check}}` | `cargo +nightly fmt --all --check` |
| `{{coverage}}` | `cargo llvm-cov --workspace --lcov --output-path lcov.info` |
| `{{coverage-check}}` | `{{coverage}}` then enforce the per-crate floor (see Coverage below) |
| `{{commit-lint}}` | a Conventional Commits check over the PR commits (e.g. `cog check` or `commitlint`) |
| `{{system-tests}}` | `cargo test --workspace --test '*' -- --include-ignored` (or your e2e harness) |
| `{{perf-tests}}` | `cargo bench` with a regression gate (e.g. Criterion + a threshold check) |
| `{{slow-verification}}` | mutation (`cargo mutants`), fuzz (`cargo fuzz`), deep property runs (raise the property iteration count) |
| `{{commit-stage}}` | the fast local pipeline — run `./commit-stage.sh` (below) |

## The commit stage (run locally before pushing)

`commit-stage.sh` in this directory chains the fast checks the
[CD discipline](../../docs/continuous-delivery.md) requires. Run it before every
push; CI runs the same checks authoritatively. Keep it fast (a few minutes); push
the slow suites (mutation, fuzz, perf, deep property) to the scheduled
non-functional stage.

## Configuration files (copy to project root)

| File | Enforces |
|---|---|
| `Cargo.toml.snippet` | Workspace lints: forbid `unsafe`, deny `unwrap`/`expect`/indexing/`arithmetic_side_effects`, require `missing_docs`, `expect` over `allow`. The compiler-level floor under the engineering standards. |
| `rustfmt.toml` | Canonical formatting (run with nightly for import grouping). |
| `clippy.toml` | Clippy thresholds (e.g. max function length). |
| `rust-toolchain.toml` | Pinned toolchain + components, so every machine and CI agree. |
| `.editorconfig` | Editor-level whitespace/charset consistency. |
| `deny.toml` | `cargo-deny` policy: advisories, license, and source vetting for the dependency rules. |

## How the engineering standards map to Rust enforcement

| Standard | Rust mechanism |
|---|---|
| Memory safety (forbid unsafe) | `unsafe_code = "forbid"` (workspace lint) |
| Panic-free (no `unwrap`/index) | clippy `unwrap_used`, `expect_used`, `indexing_slicing` = deny |
| Arithmetic overflow explicit | clippy `arithmetic_side_effects = deny`; use `checked_*`/`saturating_*`/`wrapping_*` |
| `#[expect]` over `#[allow]` | clippy `allow_attributes = deny` |
| Document public items | `missing_docs = deny` |
| Zero warnings | `-D warnings` in `{{lint}}` and CI |
| 100% logic-coverage target | `cargo-llvm-cov` + a per-crate floor gate |
| Behavior-constraining tests | `cargo-mutants` in the scheduled stage |
| Dependency vetting | `cargo-deny` (advisories/licenses/sources), `cargo-geiger` (unsafe), `cargo-audit` (CVEs) |
| Verify external APIs (no guessing) | keep verified references in `spec/foundation/references/`; consult docs.rs, never recall |

## Coverage

`cargo-llvm-cov` produces `lcov.info`. Enforce a per-crate floor at the target
(100% logic coverage; document genuine unreachable exclusions in-line). Use the
`--text` annotated output to find unhit branches during development. Adapter/FFI
or platform-gated code that the host target can't measure runs its coverage in
the scheduled stage, merged before the floor is checked.

## Tests (organization the standards expect)

- **Unit tests** live in a `unit_tests` submodule beside the type they test.
- **Integration tests** under `tests/integration/`; **system tests** under
  `tests/system/`.
- Unit tests are intentionally **not DRY** (self-contained); integration/system
  shared setup is production-grade.
- Structure each test **Given / When / Then**.
- For the slow types, see the scheduled non-functional stage in
  [`ci.example.yml`](../../.github/workflows/ci.example.yml).

## CI

Copy [`../../.github/workflows/ci.example.yml`](../../.github/workflows/ci.example.yml)
to `.github/workflows/ci.yml` and replace the `{{…}}` `run:` lines with the
commands above. The commit-stage job mirrors `commit-stage.sh`, so local and CI
run the same pipeline.
