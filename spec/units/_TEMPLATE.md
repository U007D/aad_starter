# Unit Contract Template

Copy this file to `spec/units/<unit-name>.md` to specify a new unit
(component / module / service), then register it in `manifest.toml`. Delete this
guidance block once you've filled it in.

> **How to use.** Fill every required section for the unit's complexity tier
> (below). Keep sections numbered. Cite requirement ids the unit satisfies.
> Match-exactly applies: whatever you declare here is what the implementation
> reproduces.

## Frontmatter

Begin the file with metadata mirroring its `manifest.toml` entry:

```yaml
---
unit: UnitName
satisfies: [FR-001, FR-002]          # requirement ids this unit delivers
complexity_tier: stateless | stateful | complex
foundation_deps: [architecture]      # foundation docs to load (only these)
unit_deps: []                        # other units this depends on
---
```

## Complexity tiers (which sections are required)

The tier sets which sections the unit must have. Pick the simplest that fits.

- **stateless** — no internal state machine; a mapping from inputs to outputs.
  Requires §1 (Interface), §2 (Behavior), §3 (Errors), §4 (Tests).
- **stateful** — holds state and transitions. Requires §1 (Interface), §2
  (State & Behavior), §3 (Errors), §4 (Tests). Most units.
- **complex** — stateful *plus* variant/extension sections. Adds §5 (Variants /
  Extensions). Upgrade a stateful unit to complex when it grows a variant.

Sections are numbered with no gaps; if a conditional section is omitted, renumber
the rest to close the gap.

---

# UnitName

## 1. Interface

The abstractions this unit **exposes** and **depends on** (per Dependency
Inversion — depend on interfaces, not concretions). This is the seam along which
the unit is built, divided, and tested.

- **Exposed interface** — the public surface: types, functions/methods,
  parameters, return types, defaults, constants, exported names. State each
  exactly; this is what the implementation must reproduce.
- **Depended-upon interfaces** — the abstractions this unit consumes (from other
  units or foundation). Reference their definitions; do not redeclare them.

> *(stateful/complex units retitle considerations of state under §2; stateless
> units keep §1 as the full interface.)*

## 2. Behavior  *(stateful/complex: "State & Behavior")*

The semantics behind the interface.

- **States & transitions** *(stateful/complex)* — the states the unit can be in,
  the events that move between them, and the guards on those transitions.
- **Semantics** — what each operation means: ordering, idempotence, side
  effects, concurrency expectations, accessibility and internationalization
  behavior where applicable.
- **Shared types** — reference any `foundation/shared-types.md` definitions used.

## 3. Errors

- The error conditions this unit can produce, organized by single responsibility.
- For each: when it occurs, what it reports, and how a caller recovers.
- Anything that can panic/abort: the complete set of conditions under which it
  does (per the engineering standards, prefer fallible results over panics).

## 4. Tests

The tests this unit's Stories will add first (TDD). Name them concretely enough
that two sibling units never write to the same test surface (non-overlapping,
no duplicative coverage).

- **Unit tests** — every public surface and edge case (target 100% logic
  coverage).
- **Integration / system tests** — one per requirement id in `satisfies`,
  tying the unit to the requirement it delivers.
- **Other types as warranted** — property-based, mutation, fuzz, chaos,
  performance (with threshold tier), per the
  [engineering standards](../../docs/engineering-standards.md) and Step 3.1.
- **Adapter parity** *(if this unit is one of several adapters of a shared
  port)* — note the sibling adapters whose test breadth must stay at parity.

## 5. Variants / Extensions  *(complex tier only)*

Behavior that extends the core: variants, optional capabilities, or modes. Each
variant specifies its own interface/behavior/error deltas from the core.
