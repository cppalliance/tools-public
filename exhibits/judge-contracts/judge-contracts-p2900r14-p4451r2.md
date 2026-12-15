# Contracts Parity Judgment: P2900R14 + P4451R2

- **Subject:** Contracts for C++ (`P2900R14`) with early adoption of an always-enforced label (`P4451R2`)
- **Source:** P2900R14 (2025-02-13) and P4451R2 (2026-11-19)
- **Input form:** full-specification
- **Verdict:** **Serves Neither Estate Cleanly** (High confidence - unmarked assertions yield to outer TU flags while `enforced` blocks `main()` overrides, requires `<contracts>`, and retains throwing-handler ABI costs)

## Summary

`P2900R14` provides `pre`, `post`, and `contract_assert` syntax, four evaluation modes (`ignore`, `observe`, `enforce`, and `quick-enforce`), compile-time checking under `ignore`, and a replaceable global violation handler. `P4451R2` adds `std::contracts::controls::enforced` in `<contracts>` so marked assertions always use a terminating mode. Evaluated together as one specification, the combined design **Serves Neither Estate Cleanly**, splitting control between two incompatible extremes across translation units.

Unmarked `pre` declarations yield to an outer file's `ignore` or `observe` flag, while `std::contracts::controls::enforced` blocks **whole-program** `observe` rollouts and `ignore` hot-path overrides on unmodified upstream headers. Default `enforce` routes even `enforced` assertions through a potentially throwing global `::handle_contract_violation`, which inhibits pre-link `nounwind` optimization in **composed** `.o` files and terminates `noexcept` calls under throwing handlers. `P4451R2` also requires `<contracts>`, rejects dependent template policies, and leaves cross-`.o` caller-optimization hazards open. Serving both estates requires component-scoped policies, `noexcept` default enforcement, and header-free dependent syntax.

## Estate-Parity Scorecard

| Principle | Whole-Program (Owns `main()`) | Composed (Multi-Library) | Grade |
|---|---|---|---|
| P1. Scoped semantic selection | `enforced` blocks owner `observe` and `ignore` overrides on upstream headers | TU flags override unmarked `pre`; `enforced` removes `main()` override control | **Fails** |
| P2. Link-order and ODR determinism | Mangled names omit predicates; uniform builds link cleanly | Mixed-mode `inline` picks weak symbol by link order; relink risks UB | **Fails** |
| P3. Non-throwing checks and recovery | Global handler logs or throws; `quick-enforce` relies on compiler flags | Default `enforce` emits unwind landing pads; one global handler symbol | **Fails** |
| P4. `noexcept` and hardened libraries | `noexcept` checks run; `static const` UB trials demote to runtime | Throwing handlers terminate `noexcept` STL and library calls; trials demote | **Fails** |
| P5. Header-free and generic syntax | Core unmarked syntax is concise; `enforced` requires `<contracts>` and qualification | Terminating checks require `<contracts>`; dependent template policy forwarding is ill-formed | **Fails** |
| P6. Side effects, `const`, evaluation count | `ignore` parses, type-checks, and `odr-uses` inactive predicates at compile time | Implicit `const` breaks caching views; client checking evaluates `enforced` twice | **Fails** |
| P7. Call-boundary completeness | Direct calls on free functions, members, and lambdas work immediately | Pointers and coroutines work; `virtual` uses NVI; by-value `post` needs `const` | **Strained** |
| P8. Evolution and cross-`.o` ABI | Source-rebuilt binaries gain a clear baseline and recompile cleanly | Freezes throwing global handler, continuable `pre` default, and caller UB | **Fails** |

## Principle-by-Principle Findings

### P1. Scoped Semantic Selection - Fails

`P2900R14` provides four evaluation semantics (`ignore`, `observe`, `enforce`, and `quick-enforce`) and permits toolchains to switch unmarked assertions across a build. `P4451R2` enables library authors to mark assertions with `std::contracts::controls::enforced` so every evaluation uses `enforce` or `quick-enforce`. Tracing `app.cpp` compiled under `observe` or `ignore` while `#include`-ing `third_party.hpp` exposes a hard split between two extremes:

```cpp
// third_party.hpp
#include <contracts>
inline int unchecked_api(int x) pre(x > 0) { return 100 / x; }
inline int locked_api(int x)
    pre<std::contracts::controls::enforced>(x > 0) { return 100 / x; }

// app.cpp (compiled with TU semantic = observe or ignore)
#include "third_party.hpp"
int run(int x) { return unchecked_api(x) + locked_api(x); }
```

| Upstream Header Spelling | Behavior When `app.cpp` Uses `observe` or `ignore` | Operational Control Left to `main()` |
|---|---|---|
| `pre(x > 0)` | Inlined check adopts `app.cpp` mode; `x == 0` enters body and divides by zero | Binary-wide flag works; per-subsystem targeting relies on vendor extensions |
| `pre<std::contracts::controls::enforced>(x > 0)` | Check stays terminating inside `app.cpp` | `observe` rollouts and `ignore` hot-path overrides require editing `third_party.hpp` |

`P4451R2` Section 2.7 places that mechanism at the source-author end of the control spectrum, overriding both **whole-program** rollout or hot-path configuration and **composed** boundary governance:

> "An always-enforced contract assertion is a very specific instance of that, and sits at a single point on one far end of that spectrum between the owner of the program and the author of the source code."

### P2. Link-Order and One-Definition Determinism - Fails

Keeping contract specifiers out of function types and mangled symbol names permits uniform **whole-program** builds to link cleanly across `offsetof`, lambda, and predicate refactors. `P2900R14` also defines mixed-mode translation of identical token sequences as well-formed across translation units.

In a **composed** build, compiling `a.cpp` (`enforce`) and `b.cpp` (`ignore`) with `-fno-inline` around `inline int read_entry(const Table& t, int i)` emits two weak COMDAT definitions under one symbol. Taking `&read_entry` requires one function address across the program, and standard linkers select either the enforced `a.o` body or the unchecked `b.o` body according to object-file input order. `P4451R2` Section 2.3 identifies a second link seam when `caller.o` compiles against `void f(int x) pre<std::contracts::controls::enforced>(x > 0);` and elides a downstream `if (x > 0)` check. Relinking that stale `caller.o` against an updated library where `f` widened its domain and dropped `enforced` returns normally on negative inputs and enters the elided branch with undefined behavior.

### P3. Non-Throwing Terminating Checks and Recovery - Fails

Where replaceable, `::handle_contract_violation` provides **whole-program** builds with centralized telemetry, fallback logging via `invoke_default_contract_violation_handler`, and throwing unit-test recovery, while `quick-enforce` enables direct traps. Under default `enforce`, both unmarked assertions and `std::contracts::controls::enforced` assertions invoke `::handle_contract_violation`, which `P2900R14` Section 3.6.6 notes can throw at link time:

> "Another important consequence of this design is that, on platforms that allow a non-noexcept user-defined contract-violation handler to be installed, the compiler has to assume that any contract assertion in the program could throw an exception, since whether or not the contract violation handler is, in fact, noexcept is a link-time decision and is unknowable at compile time. The compiler, therefore, has to generate the correct instructions for exception handling around every contract assertion, which might lead to overhead on some platforms."

```cpp
#include <contracts>
struct Guard { ~Guard() noexcept; };
struct Table { const int* data; int n; };
inline int read_entry(const Table& t, int i)
    pre<std::contracts::controls::enforced>(i >= 0 && i < t.n) {
    return t.data[i];
}
int load(const Table& t, int i) { Guard g; return read_entry(t, i); }
```

- **Whole-program (`Strained`):** `std::contracts::controls::enforced` defaults to handler-invoking `enforce`, so direct trapping relies on implementation-defined `quick-enforce` compiler flags. Handler replaceability is implementation-defined, and subsystem-scoped recovery requires manual `source_location` filtering inside one global handler.
- **Composed (`Fails`):** Compiling `load` into `caller.o` at `-O2` months before `main()` exists prevents `nounwind` inference on `read_entry` and emits cold `~Guard()` landing pads and unwind tables. Independent `.so` and DLL binaries also contend over the single global `::handle_contract_violation` symbol.

### P4. `noexcept` Type Integrity and Hardened Libraries - Fails

Contract specifiers keep `noexcept(expr)` invariant across all evaluation modes, enabling narrow-contract functions to preserve `noexcept(true)` move and container traits. `P2900R14` also permits standard library implementations to check preconditions with contract assertions, and rejects violated terminating checks in `constexpr` and `constinit` contexts.

```cpp
#include <contracts>
constexpr int read_entry(const int* p, int n, int i) noexcept
    pre<std::contracts::controls::enforced>(p != nullptr && i >= 0 && i < n) {
    return p[i];
}
static_assert(noexcept(read_entry(nullptr, 0, 0)));
constexpr int arr[2] = {10, 20};
static const int s_bad = read_entry(arr, 2, 5); // compiles; fails at startup
```

- **Compile-time `static const` trials:** Constant-initializability trials evaluate all assertions under `ignore`, including `std::contracts::controls::enforced`. In `read_entry(arr, 2, 5)` and `std::span(arr)[5]`, ignoring the precondition hits out-of-bounds undefined behavior in the body and demotes `s_bad` to runtime startup initialization unless **whole-program** authors add `constinit`.
- **Runtime `noexcept` vs. throwing handlers:** Installing a throwing `::handle_contract_violation` causes any violated precondition on a user `noexcept` function or strengthened `noexcept` STL accessor (`std::span::operator[]`, `std::expected::operator*`) to invoke `std::terminate`. That termination fires even under `observe`, breaking **composed** test and library interoperability.
- **Composed library dilemma:** Library authors who omit `noexcept` so downstream negative tests can catch handler exceptions turn `noexcept(expr)` to `false` across `ignore` release builds as well.

### P5. Header-Free Core Syntax and Generic Forwarding - Fails

`P2900R14` provides concise `pre(expr)`, `post(r : expr)`, and `contract_assert(expr);` constructs that parse directly from core tokens. `P4451R2` designates `<contracts>` freestanding so freestanding targets that ship standard headers can name `std::contracts::controls::enforced`.

```cpp
// 1. Standalone freestanding TU (core language tokens only):
int mmio_read(volatile const unsigned* reg)
    pre<std::contracts::controls::enforced>(reg != nullptr); // error: undeclared

// 2. Dependent policy forwarding in one template declaration:
#include <contracts>
template <class Policy>
void checked_op(int x)
    pre<Policy::mode>(x > 0); // error: dependent id-expression
```

- **Whole-program (`Strained`):** Every guaranteed-terminating assertion requires `#include <contracts>` or `import std` plus either `std::contracts::controls::enforced` or a `namespace scl = std::contracts::controls;` alias in headers.
- **Composed (`Fails`):** Standalone freestanding units and low-level bootstrap headers fail to compile terminating contracts until `<contracts>` is included, and declaring `std::contracts::controls::enforced` manually in `namespace std` has undefined behavior. Generic templates also fail because `P4451R2` rejects dependent operands such as `Policy::mode` and restricts `<...>` to `std::contracts::controls::enforced` alone, forcing separate `requires`-constrained overloads.

### P6. Predicate Side Effects, `const`, and Evaluation Count - Fails

Under `ignore`, `P2900R14` parses, type-checks, and `odr-uses` every predicate at compile time, keeping inactive **whole-program** assertions valid across refactors. Shallow implicit `const` also prevents accidental local mutation, and predicates that throw follow defined termination or implicit-handler rules.

```cpp
#include <contracts>
#include <ranges>
struct LegacyReader { bool ready(); };
template <std::ranges::input_range R>
void consume(LegacyReader& lr, R&& r)
    pre<std::contracts::controls::enforced>(lr.ready()) // error: lr is const
    pre(std::ranges::begin(r) != std::ranges::end(r));  // hard error on views::filter
```

- **Evaluation count across `.o` files:** Default callee-only builds check each passing call once inside `callee.o`, though implementations may repeat checks an implementation-defined number of times. When **composed** builds enable client-side precondition checking (`-fcontracts-client-check=pre`), keeping one function entry point forces both `caller.o` and `callee.o` to evaluate `pre<std::contracts::controls::enforced>` on every passing call.
- **Views and legacy observers:** Implicit `const` turns `lr`, `r`, and `*this` into `const` lvalues. Legacy non-`const` observers require `const_cast`, while C++20 views with caching `begin()` such as `std::views::filter` fail template instantiation outside SFINAE.
- **Predicate exceptions:** Exceptions thrown inside predicates trigger immediate contract termination under `quick-enforce`, invoke `::handle_contract_violation` before terminating under `enforce`, and retire the exception if the handler returns normally under `observe`.

### P7. Call-Boundary Completeness - Strained

Direct calls on free functions, member functions, constructors, destructors, templates, and lambdas work immediately across **whole-program** builds. Across **composed** boundaries, `P2900R14` and `P4451R2` either enforce contracts at runtime or reject unsupported declarations at compile time, preserving terminating guarantees everywhere they compile:

| Call Boundary | Behavior Today | Composed Cost or Reserved Space |
|---|---|---|
| Direct free, member, and lambda calls | Evaluates `pre` and `post` in lexical order | Works directly in both estates |
| Function pointers and `std::function` | Evaluates target contracts in callee or thunk | Pointer types reject specifiers; target checks stay active |
| Coroutines | Evaluates `pre` and `post` on ramp function | Rejects `co_await`, `co_yield`, and by-value parameters in `post` |
| `virtual` member functions | Ill-formed on `virtual` declarations | Reserves grammar slot before `= 0`; plugins use NVI wrappers today |
| By-value `post` on Windows x64 | Evaluates in callee before parameter cleanup | Requires `const` on all declarations; templates need `std::add_const_t` |

Plugin base classes can enforce preconditions today through Non-Virtual Interface wrappers delegating to private `virtual` hooks. Under callee-cleanup ABIs such as Windows x64, postconditions inspecting non-trivially destructible by-value parameters execute inside the callee before parameter destruction, so active checking requires an enforced callee binary.

### P8. Evolutionary Permanence and Cross-`.o` ABI - Fails

Source-rebuilt **whole-program** executables gain a clear baseline today and recompile all object files together on toolchain upgrades. `P2900R14` also deletes copy operations on `contract_violation`, encapsulates properties behind non-virtual `const noexcept` accessors, reserves enumerator values from `1000` upward, and places `enforced` in an inline namespace as a compile-time tag. Linking `legacy.o` compiled today into a **composed** executable compiled five years later exposes four permanent source and binary commitments:

- **Handler mangling and static `.rodata` descriptors:** `::handle_contract_violation(const std::contracts::contract_violation&)` mangles `contract_violation` directly into one global C++ symbol, so inline-namespace versioning (`__v1` to `__v2`) would split handler interposition against `legacy.o`. Static read-only descriptors emitted into `legacy.o` also record only source location, comment, kind, and semantic.
- **Frozen throwing-capable handler ABI:** Permitting `noexcept(false)` user handlers locks exception-unwinding tables and landing pads into every `legacy.o` call site compiled under default `enforce`.
- **Continuable source default on unmarked `pre(x)`:** Defining unmarked `pre(x)` to permit `observe` continuation and `ignore` while gating guaranteed termination behind `std::contracts::controls::enforced` prevents later standards from tightening unmarked `pre(x)` while keeping deployed callers compatible.
- **Deferred cross-`.o` caller optimization hazard:** A `legacy.o` caller compiled against `pre<std::contracts::controls::enforced>(x > 0)` can elide a subsequent `if (x > 0)` check. If the callee widens its precondition years later, relinking `legacy.o` enters the elided branch with undefined behavior, a risk `P4451R2` Section 2.3 defers to C++29:

> "For the C++26 timeframe, we recommend doing nothing and accepting the likely solution in the first bullet above. For [P3400R5] and C++29 we should continue to explore how to strengthen the Standard wording and standardize the practice of not making such binding optimizations."

## Path to Estate Parity

1. Bind default contract semantics at module, library, or namespace scope rather than the outer translation unit. Give library authors enforced-by-default preconditions, give `main()` explicit per-component overrides, and emit per-mode symbols for deterministic linking (High confidence - resolves `P1` and `P2` across separate libraries).
2. Make default terminating enforcement `noexcept` at compile time so precompiled `.o` files retain `nounwind` inference and `noexcept(true)` narrow contracts. Route throwing test recovery and DSO telemetry through explicit component-scoped handlers instead of one process-wide `noexcept(false)` symbol (High confidence - resolves `P3` and `P4` across precompiled binaries).
3. Evaluate terminating preconditions during constant-initializability trials on `static const` variables. Reject violated narrow-contract calls at compile time instead of demoting them to runtime startup initialization (High confidence - closes the `static const` trial loophole in `P4`).
4. Provide core-language policy specifiers that standalone freestanding translation units parse directly from language tokens. Allow dependent policy expressions such as `pre<Policy::mode>(expr)` in templates alongside `noexcept(expr)` and `explicit(expr)` (High confidence - resolves `P5` for freestanding headers and generic libraries).
5. Support non-`const` range views in predicates, split caller-checked entry points for single evaluation, and complete `virtual` Liskov contracts. Block cross-TU caller elision on callee preconditions and pass versioned descriptors before freezing `.o` handler ABIs (Medium confidence - completes `P6`, `P7`, and `P8` across long-lived binaries).

*2026-12-14 18:22 - gemini-4-carbon*
