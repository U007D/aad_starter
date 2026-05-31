# Foundation

Cross-cutting contract shared by many units: the parts of the design that are
not specific to a single unit. Keep shared behavior here rather than duplicating
it across units (and, per Step 3.2, *promote* shared behavior here when a unit
implementation reveals it).

> Replace the example files with your project's real foundation documents.
> Register each in `manifest.toml` under `[foundation]`.

## What belongs here

- **`architecture.md`** — the decomposition into layers, the major units within
  each layer, the boundaries between them, the direction of dependencies across
  those boundaries, and the rules that keep them stable. This is the
  ports-and-adapters skeleton the rest of the contract hangs from.
- **`testing-strategy.md`** — which test types the project uses, where each
  lives, naming conventions, coverage targets, and which run in the fast commit
  stage vs. the scheduled non-functional stage (see
  [`../../docs/continuous-delivery.md`](../../docs/continuous-delivery.md)).
- **`shared-types.md`** — types and interfaces used across multiple units, so
  units reference one definition instead of re-declaring.
- **`references/<library>.md`** — *verified* reference material for external
  dependencies whose APIs must not be guessed (see
  [`../README.md`](../README.md)).

Add foundation documents as your project needs them; these are the common ones.

## Conventions

Same as the rest of the contract (see [`../README.md`](../README.md)): numbered
sections for precise citation, no deferral markers, no guessed external APIs,
and registration in the manifest. Behavior defined here is referenced by units
via their `foundation_deps` in `manifest.toml`; a unit loads only the foundation
docs it declares.
