# Contracts Parity Judgment: P2900R14

## Executive Summary

This report evaluates WG21 P2900R14 ("Contracts for C++", February 2025) across single-owner **whole-program** executables and separately compiled **composed** libraries. The proposal attaches `pre` and `post` clauses to function declarations and `contract_assert` statements to function bodies, pairing four compiler-selected checking modes with a link-time replaceable violation handler. Single-owner executables gain header-free interface checks, compile-time validation of disabled predicates and constant expressions, freestanding violation diagnostics, and unchanged function types and symbol mangling.

Across separately compiled **composed** libraries, a caller's translation-unit flags override preconditions in included headers, the declaration grammar rejects policy forwarding and guaranteed-terminating checks, and mixed-mode inline functions resolve to whichever weak symbol the linker sees first. Routing default enforcement through a potentially throwing global handler also forces exception-unwinding tables into precompiled callers, while implicit `const` rules, duplicate cross-object checks, by-value postcondition constraints, and an unversioned handler ABI hinder multi-library evolution. **Verdict: Serves Whole-Program Only - Breaks Composed Libraries.**

## Estate-Parity Scorecard

The table below grades each architectural area independently for single-owner executables and multi-library programs.

| Area | Whole-Program (Owns `main()`) | Composed (Multi-Library) |
|---|---|---|
| Scoped mode selection | **Strained** - Compiler flags switch the binary across *quick-enforce*, *enforce*, *observe*, and *ignore*, while eliding an inlined hot path inside an enforced translation unit requires vendor-specific selectors. | **Fails** - An outer source file's *ignore* or *observe* flag governs inlined functions from included headers and admits invalid inputs into narrow library bodies. |
| Link-order & ODR determinism | **Passes** - Uniform single-mode builds link cleanly while keeping predicate expressions out of function types and mangled symbol names. | **Fails** - Mixed-mode non-inlined or address-taken `inline` functions resolve to one weak COMDAT symbol by linker order, and relinking stale `.o` files after contract edits produces an undiagnosed ODR violation. |
| Non-throwing checks & recovery | **Passes** - One replaceable violation handler supports telemetry and throwing unit tests, while *quick-enforce* terminates directly. | **Fails** - Default *enforce* forces precompiled `.o` files to treat contract checks as potentially throwing, stripping `nounwind` and emitting cold RAII landing pads while sharing one global handler across DSOs. |
| `noexcept` & hardened libraries | **Strained** - Keeps `noexcept(true)` on checked functions and rejects `constexpr` or `constinit` violations, while violated `static const` initializers fall back to runtime startup unless marked `constinit`. | **Strained** - Preserves `noexcept` queries and catches predicate exceptions, while throwing test handlers trigger `std::terminate` on `noexcept` hardened STL accessors and pressure narrow APIs to omit `noexcept`. |
| Core syntax & generic forwarding | **Passes** - Contextual `pre` and `post` specifiers and `contract_assert` attach directly to declarations and statements as header-free core syntax. | **Fails** - Designates `<contracts>` freestanding, yet restricts `pre` and `post` to a single predicate expression that rejects guaranteed-terminating checks and template policy forwarding. |
| Side effects, `const`, & check count | **Passes** - Unchecked *ignore* builds still parse and type-check every predicate so inactive assertions stay valid across refactors. | **Fails** - Implicit `const` shifts overloads and rejects non-`const` C++20 caching views outside SFINAE, while the evaluation rules permit duplicate check execution across caller and callee `.o` files. |
| Call-boundary completeness | **Passes** - Direct calls on free functions, non-virtual members, constructors, destructors, and lambdas work immediately while keeping closure layout unchanged. | **Fails** - Reserves virtual function grammar cleanly, yet leaks `const` onto all public declarations for by-value postcondition parameters and drops caller checks on Windows x64 callee-cleanup parameters and function pointers. |
| Evolution & cross-`.o` ABI | **Passes** - Source-rebuilt binaries upgrade cleanly on recompilation while excluding *assume* optimization UB and reserving vendor enumerator ranges. | **Fails** - Precompiled `.o` archives lock in one unversioned C++-mangled handler symbol, an inextensible violation descriptor layout, speculative unwind tables, undiagnosed cross-TU contract mismatches, and caller-overridable `pre` defaults. |

## Strengths

Attaching contextual `pre` and `post` clauses to function, member, and lambda declarations alongside in-body `contract_assert` statements puts interface and state invariants into header-free core C++ syntax. Even when runtime checking is turned off under *ignore*, the compiler parses and type-checks every predicate against surrounding parameters and private members, catching stale assertions during refactors rather than letting them decay behind preprocessor macros. Contract specifiers also keep function types, mangled symbol names, SFINAE substitution, `noexcept` queries, and lambda closure sizes identical to unannotated functions, while reserving declarator placement on virtual functions so future polymorphic contracts have clean syntax and vtable ABI space.

Single-owner **whole-program** builds gain a complete operational workflow across development, rollout, and release from one set of source annotations. Toolchains can map checks to *quick-enforce* for immediate traps, *enforce* for logged termination through the violation handler, *observe* for log-and-continue telemetry, and *ignore* for zero-instruction hot paths, while rejecting violated terminating checks at compile time in `constexpr` and `constinit` contexts. Designating `<contracts>` as freestanding and keeping violation storage independent of global heap allocation also makes violation reporting usable in low-level and allocator-restricted environments. At runtime, an implicit handler catches exceptions thrown inside checked predicates before they reach any outer `noexcept` boundary, and observable checkpoints stop compilers from using downstream undefined behavior to elide preceding checks.

## Findings

### Ambient Translation-Unit Flags Override Library Preconditions, Split Mixed-Mode Inline Symbols, and Block Policy Forwarding

Delegating evaluation semantics entirely to compiler translation flags while keeping `pre` and `post` unadorned in source leaves **composed** library invariants exposed to caller build settings. When an application source file compiles under *ignore* or *observe* and includes a third-party header, that file's ambient configuration governs every `inline` function and template instantiated from the header. Invalid arguments bypass checks under *ignore* or continue right past a logged violation under *observe* into narrow-contract library bodies written around enforced entry invariants. At the same time, the declaration grammar restricts `pre` and `post` to a bare predicate expression with an optional result binding on `post`, preventing freestanding headers from spelling a guaranteed-terminating boundary check and preventing generic templates from forwarding a dependent policy parameter the way `noexcept` and `explicit` forward boolean conditions.

Mixing translation-unit modes across separately compiled object files also turns non-inlined `inline` functions and templates into a linker-order hazard on stock toolchains. When `a.cpp` compiles under *enforce* and `b.cpp` compiles under *ignore* while including the same header with inlining disabled or taking the function's address so C++ pointer identity rules out internal-linkage clones, both object files emit weak COMDAT definitions under one mangled symbol:

```cpp
// packet.hpp - included by a.cpp (enforce) and b.cpp (ignore) with -fno-inline
struct Packet { const unsigned char* buf; int len; };
inline unsigned char header_byte(Packet p, int idx)
    pre(p.buf != nullptr)
    pre(idx >= 0 && idx < p.len) { return p.buf[idx]; }
auto exported_reader() { return &header_byte; } // forces one shared address
```

P2900R14 acknowledges the resulting behavior on standard linkers:

> "With no linker changes, this function will be effectively random. This option, while perhaps surprising some who are compiling the same function definitions in differently configured TUs, is the most viable option that works with no ABI or linker changes needed."

Stock ELF, COFF, and Mach-O linkers select whichever weak definition arrives first on the command line: linking `a.o b.o` enforces the preconditions across the binary, whereas linking `b.o a.o` silently disables checking inside `a.o` as well. Binding default contract modes at module, namespace, or library-component scope - paired with a policy operand on `pre` and `post` for guaranteed-terminating checks and dependent template forwarding, explicit per-library overrides for `main()`, and mode-distinct caller thunks around one shared body - isolates library boundaries and restores deterministic linking.

### Default Handler-Based Enforcement Strips Pre-Link `nounwind` Inference and Freezes One Unversioned Global Handler

Recommending *enforce* rather than *quick-enforce* as the default build semantic routes runtime violations through the global violation handler, forcing compilers to emit exception-unwinding machinery across precompiled **composed** libraries. Because standard headers leave the violation handler undeclared so `main()` can link a throwing replacement at link time, P2900R14 states the compile-time consequence directly:

> "Another important consequence of this design is that, on platforms that allow a non-noexcept user-defined contract-violation handler to be installed, the compiler has to assume that any contract assertion in the program could throw an exception, since whether or not the contract violation handler is, in fact, noexcept is a link-time decision and is unknowable at compile time."

When a library source file compiles to `caller.o` at `-O2` months before `main()` links, any visible non-`noexcept` inline function, template, LTO unit, or C++20 BMI export containing a checked contract assertion loses `nounwind` inference:

```cpp
struct Guard { ~Guard() noexcept; };
unsigned char read_checked(Packet p, int idx) {
    Guard g;
    return header_byte(p, idx); // emits cold ~Guard() landing pad in caller.o
}
```

Callers holding live RAII guards emit cold cleanup landing pads plus `.eh_frame` or `.xdata` unwind tables into precompiled archives; retaining `nounwind` forces library builds either to disable exceptions across the translation unit with `-fno-exceptions` or to forfeit handler diagnostics with non-default *quick-enforce* flags.

Fixing the violation handler as one global-module, C++-mangled replaceable function named `::handle_contract_violation` also creates DSO contention and locks `.o` archives to an inextensible violation ABI. Independent `.so` and `.dll` shared libraries contend over a single ODR-governed process-wide handler symbol. Placing the violation record in `.rodata` with non-virtual accessors and an implementation-defined virtual destructor blocks a handler compiled years later from portably using `dynamic_cast` to query extended component metadata on platforms that ship a non-polymorphic layout, while moving `contract_violation` into a new inline namespace changes the handler's mangled symbol so newly linked executables miss violations raised by older `.o` files. Making default terminating enforcement `noexcept` at compile time - reserving throwing recovery for explicit subsystem or policy opt-ins - and routing violations through component-scoped C-ABI hooks passed a size-and-version-tagged descriptor preserves `nounwind` optimization, isolates DSOs, and keeps multi-vintage `.o` archives extensible.

### Implicit Predicate `const` Breaks Caching Views and Shifts Overloads, While Single-Entry Checks Duplicate Across `.o` Files

Rewriting expression types inside contract predicates to add shallow `const` breaks legitimate **composed** templates and shifts overload resolution silently. Every external variable, reference parameter, structured binding, and `this` pointer named inside `pre`, `post`, or `contract_assert` becomes `const`-qualified, rejecting third-party classes whose observers omit `const` unless wrapped in `const_cast` and steering mutable-versus-`const` overload pairs onto the `const` overload. Because the compiler instantiates function contract specifiers outside the SFINAE immediate context, C++20 range templates accept caching views such as `std::views::filter` during concept satisfaction and then fail with a hard compilation error once implicit `const` blocks non-`const` iteration:

```cpp
struct Probe {
    bool ok() { return true; }
    bool ok() const { return false; }
};
void step(Probe& p) pre(p.ok()); // selects Probe::ok() const -> false

template<std::ranges::input_range R>
void consume(R&& r)
    pre(!std::ranges::empty(r)) {} // hard error outside SFINAE on std::views::filter
```

Compiling each function down to a single symbol entry point also leaves predicate evaluation counts unstable across separately compiled object files. Each assertion in a precondition, postcondition, or consecutive `contract_assert` sequence may run an implementation-defined number of times, with single evaluation treated only as recommended practice. Separately compiled `caller.o` and `callee.o` files built under *enforce* that emit checks at both the call site and the function body evaluate every `pre` and `post` clause twice on each call, whereas compilers can elide predicate evaluation to zero runs even in checking modes when they can prove the boolean result without throwing. Evaluating predicates under ordinary C++ lookup and `const` rules - leaving mutation checks to opt-in purity warnings - and emitting ABI-distinct checked-caller and unchecked-body entry points guarantees consistent overload resolution and single check execution across `.o` boundaries.

### By-Value Postconditions Leak `const` and Lose Caller Checks on Callee-Cleanup ABIs, While Cross-TU Matching Freezes Headers

Supporting postconditions under a single-entry call ABI leaks implementation details onto public declarations and silently drops active caller checks across binary boundaries. Referencing a by-value parameter inside `post` requires every declaration of that function - including forward declarations in public headers that omit `post` - to mark that parameter `const`. That requirement breaks unconstrained template argument deduction for non-`const` call arguments, prevents the function body from moving out of its parameter, and breaks header compatibility when a function is defined out-of-line as a coroutine, since coroutines reject by-value parameters in postconditions. On callee-cleanup ABIs such as Windows x64, a non-trivially destructible by-value parameter passes by caller-allocated memory rather than temporary register copies and is destroyed inside the callee before control returns:

```cpp
#include <string>
int register_name(const std::string s) // post odr-use forces const on all headers
    post(r : r >= static_cast<int>(s.size()));

template<class T>
void check_pos(T v) post(v > 0); // check_pos(1) deduces int -> ill-formed
```

Because postconditions must run before parameter destruction, an *enforce*-compiled `caller.obj` on Windows x64 loses access to `s` before `register_name` returns and therefore calls into an *ignore*-compiled `registry.dll` unchecked, just as indirect calls through plain function pointers must preserve single-address equality and enter an *ignore*-compiled callee body directly.

Token-level cross-TU declaration matching and permissive unmarked defaults further lock **composed** libraries against routine maintenance. First declarations of a function in separate translation units must spell ODR-equivalent contract clauses, turning an equivalent upstream header edit from `pre(i > 0)` to `pre(i >= 1)` into an undiagnosed ODR violation whenever precompiled downstream `.o` files relink against an updated archive. P2900R14 also permanently commits plain `pre` clauses to remain overridable by *ignore* and *observe*, forcing any future guaranteed-enforced contract onto a second annotation syntax. Synthesizing caller-side parameter snapshots or wrapper thunks for callee-cleanup and indirect calls, keeping parameter `const` local to definitions, and separating caller-check wrappers from callee bodies decouple public headers and keep precompiled `.o` files valid across upstream contract revisions.

## Notes

Function contracts interact subtly with `noexcept` boundaries and static initialization. Although adding contract clauses preserves `noexcept`, an exception thrown by the violation handler during an interface check acts as if thrown by the function body, invoking `std::terminate` on `noexcept` functions and hardened STL accessors like `std::span::operator[]` even under *observe*. **Composed** libraries that omit `noexcept` on narrow-contract functions so downstream test suites can catch handler exceptions in-process leave `noexcept` false in *ignore* release builds as well. In addition, trial constant evaluation for `static const` variables interprets all contract assertions under *ignore*, so an out-of-contract initializer whose body hits undefined behavior silently falls back to runtime startup initialization unless the variable is marked `constinit`.

Fine-grained hot-path tuning inside a **whole-program** build also depends on toolchain extensions outside the standard specification. P2900R14 recommends only program-wide *enforce* and *ignore* compiler options, leaves *observe*, *quick-enforce*, and mixed-mode translation units optional for implementations, and excludes source-level mode annotations. Because inlined functions inherit the enclosing translation unit's checking mode, a team that wants *enforce* across an application source file while eliding runtime checks on one verified inline hot path from an unmodified header must rely on vendor-specific selector flags or external configuration files.

Coroutines, constructors, and destructors follow specialized lifetime boundaries worth noting when annotating interfaces. Attaching `pre` and `post` to a coroutine binds both clauses to the initial ramp call rather than the resumable body, checking preconditions before coroutine frame allocation and evaluating postconditions when the ramp returns its task or generator handle, potentially before the coroutine finishes or after its state is destroyed. On constructors and destructors, name lookup rejects implicit member references in constructor preconditions and destructor postconditions, preventing predicates from reading class members before construction begins or after destruction completes.

*2026-12-16 20:42 - gemini-4-carbon*
