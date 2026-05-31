# Engineering Standards

Stack-neutral standards for engineering reliable software. These are the
*principles* the project holds every change to. Their concrete enforcement
(lint names, compiler flags, exact tooling) lives in a stack example such as
[`../stack-example/rust-github/`](../stack-example/rust-github/); this document
states the principle and points at the stack example for the mechanism.

> **Where these come from.** This is a distillation of a longer
> human-authored coding standard. Each principle below is stated so it applies
> to any language; where a rule is meaningful only on a specific stack, that
> belongs in the stack example, not here.

---

## 1. Why reliability is the goal

Software is *soft* — it changes constantly, often many times a day. Unlike a
bridge, it is expected to be retrofitted throughout its life. Therefore
correctness cannot be established once; it must be **re-verified continuously,
cheaply, and repeatably**. Two consequences follow:

- **Unreliable software is unnecessarily expensive to maintain**, because every
  change risks silently breaking something and the team slows to avoid it.
- **Unreliable software cannot be made secure**, because security is built on a
  core that behaves correctly under the widest possible set of inputs and
  refuses to leak when pushed outside them. Reliability is the foundation of
  security, not a separate concern.

The purpose of tests is not to look backward and show the author got it right
today. It is to look **forward** and guarantee that future changes have not
broken the invariants the system depends on. Tests are an executable
specification of behavior.

## 2. Correctness through test-first design (WDD / TDD / BDD)

Design the code from the *outside in*, as a user of it — imagine the perfect
interface first, then work backward to an implementation. This is "Wishful
Driven Development"; Test-Driven and Behavior-Driven Development are the same
test-first idea. The discipline is **Red → Green → Refactor**:

- **Red** — write a test for the next piece of behavior; watch it fail. This
  proves the test is legitimate (it verifies a real, not-yet-met requirement).
- **Green** — write the *simplest* code that makes it pass. Functionality only;
  no premature design or optimization.
- **Refactor** — improve structure with the test as a safety net; behavior is
  held constant by the now-passing test.

Test-first is a *design* process, not just a verification one: it forces
ergonomic, user-empathetic interfaces and avoids the engineer's pull toward
premature implementation detail.

## 3. Comprehensive test coverage

- **Target 100% logic coverage by default.** Every code path is exercised by at
  least one test that measures correct behavior. (This is a sanity floor, not a
  proof of correctness for all inputs — no finite test set achieves that.)
- **If 100% is impractical or impossible, document the rationale** in the Story
  and link it from the review. The only routine exception is genuinely
  unreachable code, which is better deleted or proven reachable than excused.
- **Use the lowest-cost test that can verify the behavior.** Prefer unit tests
  (fastest, cheapest); use integration or system tests only when the behavior
  genuinely requires integrated components or real external systems. Each
  requirement should be backed by an integration and/or system test that ties
  the engineering work to the requirement.
- **Never disable a test.** A test is either required — then it exists and is
  enabled — or it is not — then it is deleted. There is no third state.

### Test organization and style

- **Unit tests are *not* DRY.** Each unit test should be independently
  readable, carrying only the setup it needs, so a reader understands it in
  isolation. Avoid shared setup/teardown "god objects" — they become tight
  coupling that destroys test (and therefore feature) velocity.
- **Integration and system tests *may* share setup/teardown**, but that shared
  code is production-grade and held to the same standards as shipping code.
- **Structure each test Given / When / Then** — establish values, perform the
  action, assert the outcome.
- **Tests that must fail/panic to pass should scope the expectation to the
  exact operation under test**, never to the whole test body (so a failure in
  *setup* is not miscounted as success).

### Test types beyond unit/integration/system

The model's Step 3.1 calls for these where appropriate; treat them as
first-class, not afterthoughts:

- **Property-based** — assert invariants (round-trip, idempotence, ordering)
  across a broad generated input space.
- **Mutation** — confirm tests actually *constrain* behavior by checking they
  fail when the code is deliberately mutated.
- **Fuzz** — drive parsers/decoders and any untrusted-input path with random
  and adversarial inputs.
- **Chaos** — inject faults into distributed or failure-sensitive paths to
  verify resilience.
- **Performance** — track historical performance and fail on regression beyond
  a subscribed threshold tier (see Step 3.1 in the strategic plan).

The cadence at which the slow ones run is governed by the
[continuous-delivery](continuous-delivery.md) discipline, not by running
everything on every keystroke.

## 4. Memory and arithmetic safety

- **Prefer a memory-safe language.** Where one is unavailable, prefer a
  strongly/statically typed language over a dynamically typed one. Memory
  errors remain the largest class of serious vulnerabilities industry-wide; a
  language that makes them impossible eliminates that class outright.
- **Minimize language count.** Cross-language boundaries (ABI/API "impedance
  mismatches") are extremely hard to get right and are a rich source of
  exploits. Adding a language needs a documented, human-approved rationale.
- **Forbid unsafe escape hatches by default.** Where a language has an "unsafe"
  mode, forbid it by default; permit it only with documented justification,
  human review of its invariants/pre/post-conditions, and verification tooling.
  Never knowingly ship unsound code or undefined behavior.
- **Make arithmetic overflow behavior explicit.** Non-constant arithmetic in
  production must specify its behavior under overflow (saturating / wrapping /
  checked / overflowing), chosen to minimize error — even when the author
  "knows" it cannot overflow today.

## 5. Error handling and panics

- **Ship panic-free code wherever possible.** An abrupt termination is
  memory-safe but a poor user experience and a stability risk on servers.
- **Organize errors into single-responsibility hierarchies.** Each error type is
  "about" one thing; parent errors that wrap child errors provide ergonomic
  conversion so callers can move up the hierarchy easily.
- **Forbid unconditional unwrapping in production.** Do not unwrap a fallible
  value with a bare panic. When an operation is genuinely infallible at a call
  site, document *why* it cannot fail at that site (an "unreachable" with a
  reason) so future changes can be checked against the stated invariant.
- **Forbid index-based access that can panic.** Use iterator/fallible accessors
  that return an optional/result rather than panicking on out-of-bounds.

## 6. Maintainability: coupling, cohesion, SOLID

Loose coupling to non-domain concepts is the single most effective lever on
long-term velocity; teams that skip it find velocity falling as the codebase
grows. **SOLID** codifies the practice (stated here in modern, language-neutral
terms; "module" means any grouping of code — scope, function, type, module,
package):

- **S — Single Responsibility.** Each module does one thing, at its level of
  abstraction. (Two steps that *must* be atomic together can be "one thing.")
- **O — Open/Closed.** You can extend a module's behavior without rewriting it
  (via interfaces/abstract extension points).
- **L — Liskov Substitution.** Things declared to behave the same are
  interchangeable; a substitute must not change expected behavior.
- **I — Interface Segregation.** Don't make users depend on things they don't
  use; prefer small, focused interfaces over large ones.
- **D — Dependency Inversion.** Depend on abstractions, not concretions.
  High-level logic defines the contracts (interfaces); low-level details
  implement them. This is the seam along which work is divided and tested, and
  the basis for the ports-and-adapters structure the model assumes.

Supporting practices:

- **One domain of responsibility per scope/type/module/package.**
- **Place types and interfaces in their own modules** to prevent tight coupling
  and keep private implementation invisible to siblings.
- **DRY for shipping code.** When an algorithm is needed in more than one place,
  unify it into a single implementation. (Tests are the deliberate exception —
  see above.) Duplicated logic that must be kept in sync becomes a correctness
  hazard and, in the worst case, pressures teams to skip needed fixes.

## 7. Limiting mutability

Immutability simplifies state management and is inherently thread-safe. Limit
the scope of mutable bindings to the minimum necessary, and make the intended
mutability explicit rather than relying on a future reader's assumptions.
Prefer constructing a value in a small mutable scope and then treating it as
read-only thereafter.

## 8. Naming and clarity

- **Follow the language's standard naming conventions.**
- **Scale descriptiveness with complexity.** Single-letter names are fine when
  few and local; as the number of lifetimes/type-parameters/abstractions grows,
  use mnemonic or full-word names so a reader is not forced to track ciphers.
- **Name interfaces unambiguously and consistently** so they read as interfaces
  regardless of whether the concept is a verb, noun, or adjective.

## 9. Functional over imperative style

Favor data-shaping (iterator/combinator) styles over imperative
state-management and manual flow control. Manual conditional chains are
*not exhaustive* — it is easy to forget a case or to miss handling a newly added
variant, sometimes with catastrophic results. Prefer exhaustive constructs that
make the compiler force you to handle every case; mark types that may grow new
variants so the tooling requires a deliberate catch-all.

## 10. Macros and code generation

Optimize for **readability, not writability**. Code generation/macros obfuscate
and should be reserved for when you have "run out of language" (genuine
expressive gaps), not used to avoid writing boilerplate the type system could
handle.

## 11. Dependencies

Before taking a new dependency:

- **Vet adoption** — a barely-used dependency carries more risk than a
  de-facto standard; balance fitness-for-task against adoption.
- **Vet safety** — check for unsafe usage and undefined behavior; reject
  dependencies that introduce UB.
- **Vet security** — check for known vulnerabilities/advisories; if a fixed
  version exists, require at least that version; if none exists, do not adopt.
- **Get approval for new dependencies.** Adding one is a deliberate, recorded
  decision — not a side effect of implementing a Story.

## 12. Documentation

- **Document every public item.** Public types and APIs carry documentation
  describing purpose and semantics, derived from the contract — not a restated
  signature.
- **Document failure and safety modes.** Anything that can panic/abort documents
  the complete set of conditions under which it does; anything unsafe documents
  every invariant, pre-condition, and post-condition required to avoid UB.
- **Comments explain motivation, not mechanics.** Write a comment when the
  *why* is non-obvious; do not paraphrase the code. Comments are an investment
  that must earn its maintenance cost.

## 13. Security

- **Adhere to the project's security standards** in full.
- **Handle secrets with extreme care.** Correctly keeping a secret out of
  spurious memory copies, swap, logs, and post-use memory is hard, because every
  layer optimizes for performance. Where a secret must not leak: confine it to a
  non-copyable wrapper type, expose it only by reference through an explicit
  accessor, redact it in all debug/display output, zeroize it on drop (defeating
  compiler elision), keep it out of swap, and disable core dumps on hosts that
  handle secrets. (The exact mechanisms are stack-specific; the obligations are
  not.)

## 14. Observability

Instrument the system so its health, performance, and behavior can be monitored:
structured **logging**, **traces**, and **metrics**. Use consistent log levels
ordered by severity/granularity (error → warn → info → debug → trace), and emit
at the level that matches the event's audience and importance. Observability is
how reliability is *confirmed in production*, closing the loop the tests open in
development.

---

These standards are inputs to **Step 1.2 (The Contract)** — they are part of the
rules the contract embeds and the Gates enforce. See
[`workflow_strategic_plan.md`](workflow_strategic_plan.md).
