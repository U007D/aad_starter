# Summary

<!-- What changed and why, in a sentence or two. -->

---

## Story closure

<!-- The auto-close keyword so the Story closes on merge. -->
Closes #

---

## Contract refs

<!-- Cite the contract sections and requirement ids this change delivers
     (e.g. spec/units/foo.md §1.2; FR-001). -->

---

## Verification

- [ ] Named tests written first (TDD) and passing
- [ ] Unit tests at the 100% logic-coverage target (exceptions justified in-line)
- [ ] Integration/system test for each requirement id delivered
- [ ] Other warranted test types added (property / mutation / fuzz / chaos / performance) or wired to the scheduled stage
- [ ] Commit stage run locally to green (format, lint, test, coverage)
- [ ] `post-implementation-audit` skill run; all findings landed in this change

## Contract synchronization (Step 3.2)

- [ ] No contract change required
- [ ] Contract updated in the same commit(s)

<!-- If the contract changed, list exact files/sections, and state whether any
     shared behavior was promoted to foundation/. -->

## Adapter parity (fill if this is one of several adapters of a shared port)

- [ ] Sibling adapters updated for the same surface, or single-adapter scope justified
- [ ] Sibling adapters' test breadth kept at parity
- [ ] Not applicable

---

## Notes

<!-- Anything reviewers should know. Newly-discovered work is filed as a tracked
     item, not folded silently into this change. -->
