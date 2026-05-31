#!/usr/bin/env bash
# The fast commit stage — run locally BEFORE pushing (docs/continuous-delivery.md).
# CI runs the same checks authoritatively. Keep this fast (a few minutes); the
# slow suites (mutation/fuzz/perf/deep-property) belong in the scheduled stage.
#
# This is the concrete `{{commit-stage}}` for the Rust + GitHub stack.
set -euo pipefail

echo "==> Format check"
cargo +nightly fmt --all --check

echo "==> Lint (zero warnings)"
cargo clippy --workspace --all-targets --all-features -- -D warnings

echo "==> Build"
cargo build --workspace --all-targets

echo "==> Unit + fast integration tests"
cargo test --workspace

echo "==> Coverage (report; enforce your per-crate floor here)"
cargo llvm-cov --workspace --lcov --output-path lcov.info
# Enforce the floor with your gate of choice, e.g.:
#   cargo llvm-cov report --fail-under-lines 100
# Document any genuine unreachable exclusions in-line in the source.

echo "==> Commit-message lint (Conventional Commits)"
# e.g. `cog check` (cocogitto) or `npx commitlint --from origin/main`
# Replace with your tool; this is a no-op placeholder so the script runs.
: "Conventional Commits check goes here"

echo "==> Commit stage GREEN"
