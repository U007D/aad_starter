# Working in the Contract (`spec/`) — Agent Guide

Directory-local rules for agents editing the contract. These refine, and do not
override, the root [`AGENTS.md`](../AGENTS.md) and
[`spec/README.md`](README.md).

## Before editing

- **Start at `manifest.toml`.** Find the unit and read only its declared
  `foundation_deps` and `unit_deps` — not the whole tree.
- **Read the requirement(s) the unit `satisfies`** before changing its contract.
- **If editing a unit that depends on an external library's API, load that
  library's verified reference** (`foundation/references/<library>.md`) first.
  Do not trust recall for third-party APIs.

## When editing

- **Numbered sections, no gaps.** Cite sections precisely elsewhere
  (`units/<unit>.md §1.2`).
- **No deferral.** No `TODO`/`FIXME`/`future`/`P2`. Specify it now or escalate.
- **No guessed external APIs.** Verify; if you can't, say so.
- **Match-exactly is a two-way contract.** If you change a declared name,
  signature, or semantic, every dependent unit and the implementation must be
  brought into sync in the same commit.

## Contract changes during implementation (Step 3.2 drift)

Contract edits should be tied to a concrete Story or merge request, not made as
detached cleanup. When implementation reveals drift, resolve it in the same
commit as one of: **discovery** (update the contract; promote shared findings to
`foundation/`), **defect** (fix the code), or **indeterminate** (escalate to the
human). Never leave a placeholder for later reconciliation.

## Adding a unit

1. Copy `units/_TEMPLATE.md` → `units/<unit-name>.md`; fill the sections its tier
   requires.
2. Add its `manifest.toml` entry (path, deps, `satisfies`, tier).
3. Put any shared behavior in `foundation/`, not in the unit.
4. Run the contract Gate: traceability check + contract-validate + deferral scan.
