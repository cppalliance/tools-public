# Contracts Parity Judgment: P2900R14

- **Subject:** Contracts for C++ (`pre`, `post`, `contract_assert`, four evaluation semantics, and `<contracts>` violation handling)
- **Source:** WG21 P2900R14, "Contracts for C++", 2025-02-13
- **Input form:** full-specification
- **Verdict:** **Favors Whole-Program Over Composed** (High confidence - uniform build flags and one replaceable global handler serve **whole-program** binaries while breaking cross-library invariants, linker determinism, and pre-link `nounwind` codegen)

## Summary

`P2900R14` provides core-language `pre`, `post`, and `contract_assert` declarations, four implementation-selected evaluation semantics (`ignore`, `observe`, `enforce`, and `quick-enforce`) with `enforce` recommended by default, compile-time checking of manifestly constant-evaluated assertions, and a freestanding `<contracts>` violation handler. Across the eight parity principles, the specification **Favors Whole-Program Over Composed**. It serves uniform executables owned by one team while breaking isolation, symbol determinism, and exception codegen across independently compiled libraries.

In a uniform **whole-program** build, one compiler configuration and one link-time `::handle_contract_violation` govern the executable cleanly. Across **composed** boundaries, an outer translation unit's flag overrides `#include`d third-party headers, and mixed-flag `inline` definitions resolve to one weak symbol by linker input order. Default `enforce` also emits caller unwind tables around non-`noexcept` calls and terminates `noexcept` hardened functions under throwing handlers. Serving both estates requires component-scoped semantics, `noexcept` default enforcement decoupled from opt-in recovery, core policy operands, and versioned C-ABI violation dispatch.

## Estate-Parity Scorecard

| Principle | Whole-Program (Owns `main()`) | Composed (Multi-Library) | Grade |
|---|---|---|---|
| P1. Scoped semantic selection | Compiler flags configure binary modes; hot-path scoping uses vendor attributes | Caller TU flag overrides inlined third-party headers into `observe` or `ignore` | **Fails** |
| P2. Link-order and ODR determinism | Uniform builds link cleanly while preserving unmangled function symbol names | Mixed-flag `inline` functions pick one weak definition by linker order | **Fails** |
| P3. Non-throwing checks and recovery | Replaceable handler supports telemetry and tests; `quick-enforce` traps directly | Default `enforce` emits caller unwind landing pads around non-`noexcept` calls | **Fails** |
| P4. `noexcept` and hardened libraries | Active checks preserve `noexcept`; `static const` trials need `constinit` boilerplate | Throwing handlers terminate `noexcept` hardened functions even under `observe` mode | **Fails** |
| P5. Header-free and generic syntax | Core `pre`, `post`, and `contract_assert` read concisely at declaration sites | Grammar accepts only unadorned predicates; semantic enum lives in `<contracts>` | **Fails** |
| P6. Side effects, `const`, evaluation count | Ignored predicates remain parsed, type-checked, and odr-used across code evolution | Implicit `const` rejects mutable observers; cross-`.o` checks permit duplicate evaluation | **Fails** |
| P7. Call-boundary completeness | Direct calls on free, member, lambda, and `main` functions work | By-value postconditions leak `const` and downgrade to `ignore` under callee-cleanup | **Fails** |
| P8. Evolution and cross-`.o` ABI | Source-rebuilt executables gain a uniform three-construct baseline with default `enforce` | C++ handler linkage, unwind tables, and lax `pre` defaults persist | **Fails** |

## Principle-by-Principle Findings

### P1. Scoped Semantic Selection - Fails

`P2900R14` provides four evaluation semantics (`ignore`, `observe`, `enforce`, and `quick-enforce`), recommends `enforce` by default, and permits toolchains to select modes at compile, link, load, or run time while leaving library source files untouched. Section 3.1.3 states the governing design rule under Principle 12:

> "While a contract assertion provides an algorithm to validate correctness, nothing about a contract assertion guarantees any particular runtime behavior associated with that syntactic construct."

- **Whole-program (`Strained`):** One team can switch an entire executable between enforcement, rollout logging, and unchecked release builds via compiler flags. Selective disabling on verified hot paths requires splitting functions into separate translation units or relying on non-standard vendor attributes, since implementations need only provide **whole-program** `ignore` and `enforce` switches.
- **Composed (`Fails`):** When `app.cpp` compiles under `observe` or `ignore` and `#include`s `third_party.hpp`, Section 3.5.11 specifies that `app.cpp`'s translation-unit configuration governs calls inlined from that header. Invalid arguments pass `third_party.hpp`'s preconditions and enter library bodies written around enforced entry invariants, while `main()` relies on vendor-specific flags for per-library overrides.

### P2. Link-Order and One-Definition Determinism - Fails

`P2900R14` enables clean **whole-program** compilation and linking in uniform builds by keeping contract specifiers outside function types and mangled symbol names. It also diagnoses mismatched contract redeclarations attached to the same named module.

In a **composed** build where `a.cpp` (`enforce`) and `b.cpp` (`ignore`) include the same header with inlining disabled (`-fno-inline`), both translation units emit weak COMDAT definitions under one mangled symbol:

```cpp
// table.hpp - included by a.cpp (enforce) and b.cpp (ignore) with -fno-inline
struct Table { const int* data; int n; };
inline int read_entry(const Table& t, int i)
    pre(i >= 0 && i < t.n) { return t.data[i]; }
using ReaderFn = int(*)(const Table&, int);
inline ReaderFn pin_symbol() { return &read_entry; } // requires one shared address
```

Standard linkers resolve that single symbol according to object-file input order: linking `a.o b.o` runs `enforce` across the entire program, whereas linking `b.o a.o` runs `ignore` everywhere. Taking `&read_entry` requires one shared function address across translation units. Relinking stale caller `.o` files after an equivalent header edit (`pre(i > 0)` to `pre(i >= 1)`) also renders the program ill-formed, no diagnostic required.

### P3. Non-Throwing Terminating Checks and Recovery - Fails

`P2900R14` permits **whole-program** builds to install a replaceable global `::handle_contract_violation` for centralized telemetry, orderly shutdown, or throwing unit tests, while `quick-enforce` terminates directly without calling the handler. Violation objects also use implementation-managed storage outside replaceable `operator new`.

In a **composed** build, library `.cpp` files compile into `.o` archives months before `main()` links. Under the recommended default `enforce` mode, a replacement handler may throw an exception that propagates out of non-`noexcept` functions. As Section 3.6.6 notes:

> "The compiler, therefore, has to generate the correct instructions for exception handling around every contract assertion, which might lead to overhead on some platforms."

Because `main()` might link a throwing handler later, non-`noexcept` `inline` bodies, templates, LTO units, and C++20 module exports lose `nounwind` inference. Callers holding live RAII guards emit cold cleanup landing pads and unwind tables, while shared objects (`.so`) and Windows DLLs contend over one global `::handle_contract_violation` symbol:

```cpp
struct Table { const int* data; int n; };
struct Guard { ~Guard() noexcept; };
inline int read_entry(const Table& t, int i)
    pre(i >= 0 && i < t.n) { return t.data[i]; }
int load(const Table& t, int i) {
    Guard g;
    return read_entry(t, i); // emits cold ~Guard() unwind cleanup under enforce
}
```

### P4. `noexcept` Type Integrity and Hardened Libraries - Fails

`P2900R14` preserves `noexcept(expr)` values across all evaluation modes, permits active runtime checks on `noexcept` functions, catches exceptions thrown by predicates themselves inside an implicit handler, and rejects violated terminating checks in manifestly constant-evaluated contexts:

```cpp
struct Table { int data[4]; };
constexpr int read_entry(const Table& t, int i) noexcept
    pre(i >= 0 && i < 4) { return t.data[i]; }
constexpr Table tbl{{10, 20, 30, 40}};
static_assert(noexcept(read_entry(tbl, 0))); // true in enforce and ignore builds
static const int sc = read_entry(tbl, -1);   // ignore-trial hits UB, defers to runtime
```

Three interactions strain **whole-program** initializers and break **composed** library boundaries:

- **`static const` trial evaluation (`Strained` in whole-program, `Fails` in composed):** Constant-initializability trials evaluate assertions under `ignore`. When a violated precondition guards core-constant undefined behavior in the body (`t.data[-1]`), the trial fails and silently defers initialization to runtime unless the variable adds `constexpr` or `constinit`.
- **Throwing handlers on `noexcept` hardened functions (`Fails` in composed):** Shipping standard libraries mark hardened accessors such as `std::span::operator[]` as `noexcept`. When an executable installs a throwing violation handler, any failed check inside a user `noexcept` function or hardened STL accessor hits the `noexcept` boundary and calls `std::terminate`, even under `observe`.
- **Narrow-contract `noexcept(false)` trade-off (`Fails` in composed):** Libraries that omit `noexcept` on narrow-contract functions to support downstream throwing-handler tests leave `noexcept(expr)` equal to `false` even in `ignore` release builds, disabling `noexcept`-gated container move paths.

### P5. Header-Free Core Syntax and Generic Forwarding - Fails

`P2900R14` provides concise `pre`, `post`, and `contract_assert` constructs directly at declaration and statement sites without requiring `#include <contracts>`. It also includes `<contracts>` in the freestanding standard library and permits contract termination without runtime library dependencies.

In **composed** freestanding and generic libraries, core syntax accepts only unadorned `pre(expr)`, `post(expr)`, and `contract_assert(expr)` predicates whose checking remains subject to downstream build flags. Freezing the specifier grammar to an optional attribute sequence and `( conditional-expression )` makes dependent template policies (`template<class Policy> void f(int x)`) ill-formed in core syntax. Meanwhile, `std::contracts::evaluation_semantic` sits inside `<contracts>` for vendor-specific attributes.

### P6. Predicate Side Effects, `const`, and Evaluation Count - Fails

`P2900R14` enables **whole-program** builds to keep `ignore` assertions parsed, type-checked, and odr-used as surrounding code evolves. It also matches predicate access control to the enclosing function and catches predicate exceptions inside an implicit handler under `observe` and `enforce`.

Across **composed** interfaces, external variables named inside a contract predicate become `const` lvalues, shifting overload resolution between `const` and mutable observers:

```cpp
struct View {
    bool valid() { return true; }        // non-const observer (e.g., caching view)
    bool valid() const { return false; } // const overload has distinct behavior
};
bool check_ref(View& v)
    pre(v.valid()) // v becomes const View lvalue: selects valid() const (false)
{
    return v.valid(); // v stays View lvalue: selects non-const valid() (true)
}
```

- **Implicit `const` qualification:** Converting `v` into a `const` lvalue rejects mutable observers on C++20 caching views, iterators, and legacy classes, and selects distinct `const` overloads when both exist. Applying `const_cast` triggers undefined behavior whenever a by-value parameter had to be marked `const` for a postcondition.
- **Duplicate evaluation across `.o` files:** Because functions export one symbol entry point, the specification permits repeating each predicate evaluation an implementation-defined number of times so separately compiled enforcing callers and callees can both check a passing call.

### P7. Call-Boundary Completeness - Fails

`P2900R14` covers direct and indirect calls immediately while reserving `virtual` and function-pointer grammar for future extensions, yet ships fragile rules for postconditions that inspect by-value parameters:

| Call Boundary | `P2900R14` Rule | Cross-Library Outcome |
|---|---|---|
| Free, member, lambda, and `main` calls | Direct and indirect calls evaluate target contracts | Works in both estates |
| `virtual` functions and function pointers | Specifiers on declarations and pointer types are ill-formed | Clean syntax and ABI space preserved |
| Coroutines | Specifiers bind to the ramp function; `co_await` banned in predicates | Ramp preconditions work cleanly |
| By-value parameter postconditions | Odr-used non-reference parameters require `const` on all declarations | Leaks `const`, breaks coroutines, and downgrades to `ignore` under callee-cleanup |

Requiring `const` on every declaration whenever a postcondition inspects a by-value parameter leaks an implementation detail into public headers. That rule also rejects non-`const` deduced template calls (`template<class T> void h(T t) post(t > 0)` called as `h(1)`) and makes coroutine bodies ill-formed. On callee-cleanup ABIs such as Windows x64, the callee destroys non-trivially destructible or move-only by-value parameters (`const std::string`, `const std::unique_ptr<int>`) before returning. Sequencing postconditions before parameter destruction confines those checks to the callee body and silently downgrades an enforcing caller to `ignore` when the callee `.obj` was compiled under `ignore`.

### P8. Evolutionary Permanence and Cross-`.o` ABI - Fails

`P2900R14` provides source-rebuilt **whole-program** executables with a three-construct baseline under recommended default `enforce`. It also encapsulates `std::contracts::contract_violation` behind non-virtual member functions so implementations may use an opaque pointer handle, and reserves enumerator values `>= 1000` for extensions.

Across multi-year **composed** object lifetimes, precompiled `.o` files lock in three source and binary commitments:

- **C++-mangled global handler linkage:** Object files call `::handle_contract_violation(const std::contracts::contract_violation&)` through a mangled C++ symbol. Versioning `contract_violation` later via an inline namespace changes that mangled name, routing violations from older `.o` files to the legacy default handler instead of a newer executable's replacement handler.
- **Unwind tables and fixed `.o` violation records:** Today's `.o` files bake in `noexcept(false)` call-site unwind tables, platform-fixed destructor virtuality on `contract_violation`, translation-time modes on non-inlined bodies, and the seven C++26 violation properties.
- **Permissive source default on plain `pre(x)`:** Allowing `ignore`, continuing `observe`, and throwing handlers on unmarked `pre(x)` turns any future tightening of plain `pre(x)` into a breaking change for existing `observe` and test-handler deployments.

## Path to Estate Parity

1. Bind default evaluation semantics at module, namespace, or library-component scope so an outer translation unit's flag leaves `#include`d third-party invariants intact. Provide explicit per-component overrides for `main()`, and separate checked entry thunks from shared bodies so mixed-mode builds stay independent of linker input order (High confidence - isolates library invariants and removes weak-symbol link-order selection across `P1` and `P2`).
2. Make default enforcing checks `noexcept` at compile time and require explicit subsystem or source opt-in for throwing recovery handlers, while scoping handlers per module or shared library (High confidence - preserves pre-link `nounwind` inference and stops `std::terminate` collisions on `noexcept` hardened functions across `P3` and `P4`).
3. Add a header-free core policy operand to `pre`, `post`, and `contract_assert` supporting guaranteed termination and dependent `constexpr` forwarding (`template<class Policy>`). Check `static const` initializers under active compile-time enforcement before falling back to runtime initialization (High confidence - enables freestanding terminating checks, generic forwarding, and `static const` compile-time rejection across `P4`, `P5`, and `P8`).
4. Preserve declared parameter and observer `const`-qualification during predicate overload resolution while diagnosing direct mutation. Define a dual-entry `.o` calling convention (checked boundary entry plus unchecked body entry) so enforcing callers and callees run each passing check once (Medium confidence - restores C++20 view compatibility while requiring coordinated ABI entry conventions for `P6`).
5. Restrict by-value parameter postconditions on non-trivially destructible types until pre-call snapshot capture keeps `const` local and coroutine bodies valid, and route runtime violations through a version-tagged descriptor and unmangled C-ABI entry point (High confidence - prevents silent callee-cleanup downgrades on Windows x64 and preserves multi-year `.o` handler evolution across `P7` and `P8`).

*2026-12-14 17:52 - gemini-4-carbon*
