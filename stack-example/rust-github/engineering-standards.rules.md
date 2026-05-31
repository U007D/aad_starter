# Rust Coding Rules (agent rule list)

The [engineering standards](../../docs/engineering-standards.md) as terse,
checkable rules for an agent **writing Rust**. This is the agent-optimized
companion to the prose standards: no rationale, just `MUST` / `MUST NOT` with the
fix. Load it before writing code (the
[`writing-code`](../../.agents/skills/writing-code/SKILL.md) skill and the
harness hooks inject it), apply it while coding, and the
[`post-implementation-audit`](../../.agents/skills/post-implementation-audit/SKILL.md)
walks it against the diff afterward.

> Stack-specific (Rust). For another language, write the equivalent rule list in
> that stack's example. Each rule maps to a compiler/clippy lint in
> [`Cargo.toml.snippet`](Cargo.toml.snippet) where possible, so violations also
> fail the commit stage — these rules let the agent get it right *before* that.

## Memory & arithmetic safety

- **MUST NOT** use `unsafe`. It is `forbid` by default. — instead: use safe APIs;
  if genuinely unavoidable, stop and get human approval, then `deny`-scope it in
  that crate with a documented justification and `miri` verification.
- **MUST** make overflow behavior explicit for non-`const` arithmetic. — instead
  of `a + b`: use `checked_*` / `saturating_*` / `wrapping_*` (chosen to minimize
  error), even when you "know" it can't overflow.

## Panics (ship panic-free)

- **MUST NOT** use `.unwrap()` in production code. — instead: `?`, or
  `unwrap_or`/`unwrap_or_else`/`unwrap_or_default`, or `match`.
- **MUST NOT** use `.expect()` in production code as a panic. — instead: handle
  the error; for a genuinely infallible call, use
  `unwrap_or_else(|v| unreachable!("why this can't happen: {v}"))` to document the
  invariant.
- **MUST NOT** index collections (`v[i]`, slicing) in production. — instead:
  `.get(i)` / `.get(range)` and handle the `Option`.
- **MUST NOT** ship `panic!`, `todo!`, `unimplemented!`, or `dbg!` in production.

## Errors

- **MUST** organize errors into single-responsibility `Error` types/hierarchies;
  each error type is "about" one thing.
- **MUST** implement `From` on a parent error for each wrapped child error type
  (so callers can `?` up the hierarchy).
- **MUST** return `Result<T, E>` for developer-facing fallible operations rather
  than panicking.

## Suppression & warnings

- **MUST NOT** use `#[allow(...)]`. — instead: `#[expect(lint, reason = "...")]`
  so the suppression warns once the issue is fixed.
- **MUST** compile with zero warnings (`-D warnings`). Fix the root cause.

## Documentation

- **MUST** add a `///` doc comment to every public item (type, trait, fn, method,
  field, variant, const, alias); every `lib.rs` gets a `//!` crate doc. Describe
  purpose/semantics from the contract, not the signature.
- **MUST** document, on any API that can panic, the complete set of conditions
  under which it panics.

## Types, traits, interfaces

- **MUST** prefix trait (interface) names with `I` (e.g. `IPaymentMethod`).
- **MUST** depend on traits (abstractions), not concrete types, for cross-unit
  seams (Dependency Inversion).
- **MUST** keep traits small and focused (Interface Segregation).
- **MUST** give each scope/type/module/crate one domain of responsibility; place
  types and traits in their own modules.
- **MUST** `#[derive(Debug)]` on all structs and enums.
- **MUST** use `where` clauses for generic bounds (not inline `<T: Bound>`).
- **MUST NOT** bring `enum` variants into scope with a wildcard. — instead:
  `use MyLongEnumName as Mlen;` and write `Mlen::Variant`.

## Mutability & style

- **MUST** limit mutable scope to the minimum: build in a small `mut` block, then
  treat the value as read-only (the scoped-mutability pattern).
- **SHOULD** prefer iterator combinators over `for` loops, and `.map`/`.and_then`/
  `.or_else` over `if/else`, to keep focus on data flow.
- **MUST** use `match` (or mark the type `#[non_exhaustive]` with a catch-all)
  where exhaustiveness matters; do not rely on non-exhaustive `if` chains for
  type-driven dispatch.
- **MUST NOT** reach for a macro to avoid boilerplate. — instead: use the type
  system/generics. Macros are for when you've "run out of language."

## Imports

- **MUST NOT** use wildcard imports in production code (including `use super::*`).
  Tests may, except never to bring `enum` variants into scope.
- **MUST** format with `cargo +nightly fmt` to the project's `rustfmt.toml`.

## Tests

- **MUST** write the named tests first (TDD red), watch them fail, then implement.
- **MUST** target 100% logic coverage; the only exception is genuinely
  unreachable code, justified in-line and excluded from the denominator.
- **MUST NOT** disable a test. A test is required (exists, enabled) or not
  (deleted) — no `#[ignore]` to hide a failing test (scheduled-slow `#[ignore]`
  for cadence is fine).
- **MUST** keep unit tests self-contained (NOT DRY): only the setup they need, no
  shared god-fixtures. Integration/system tests MAY share setup, written to
  production standard.
- **MUST** place unit tests in a `unit_tests` submodule beside the type;
  integration tests under `tests/integration/`; system tests under
  `tests/system/`.
- **MUST** structure each test Given / When / Then.
- **MUST NOT** use `#[should_panic]`. — instead: `catch_unwind(|| sut())` then
  `assert!(res.is_err())`, so only the operation under test is checked.
- **SHOULD** use `assert2`'s `assert!()` (shows both sides; supports all
  comparison operators) over `std`'s `assert_eq!`/`assert_ne!`.
- **MUST** back every requirement id the unit `satisfies` with an integration
  and/or system test.

## Dependencies

- **MUST NOT** add a dependency without human approval. When one seems needed,
  stop and ask.
- **MUST** vet a new dependency: adoption level, `cargo geiger` (unsafe),
  `cargo audit` / `cargo deny` (advisories), license. Require at least a fixed
  version if an advisory exists; if none exists, do not adopt.

## External APIs (no guessing)

- **MUST NOT** fabricate names/signatures for external crates. — instead: verify
  against docs.rs / the verified reference in
  `spec/foundation/references/<crate>.md`. If you cannot verify, say so.

## Comments & secrets

- **MUST** write comments that explain *motivation* where non-obvious; do not
  paraphrase the code.
- **MUST** handle secrets per the standards: non-`Copy` wrapper, expose by
  reference via an explicit accessor, redact in `Debug`/`Display`, zeroize on
  drop, keep out of swap. (See the standards §13 for the full obligation.)
