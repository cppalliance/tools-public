# Contracts Parity Judgment: P2900R14 + P4451R2

## Executive Summary

This report evaluates WG21 P2900R14 ("Contracts for C++", February 2025) together with P4451R2 ("Early Adoption of an Always-Enforced Label", November 2026) across single-owner **whole-program** executables and separately compiled **composed** libraries. Together, the papers attach preconditions, postconditions, and in-body assertions to C++ functions with four evaluation modes, a link-time replaceable violation handler, and an always-terminating control label in a freestanding `<contracts>` header. Across both estates, compilers type-check inactive predicates during refactors, reject violated terminating checks during constant evaluation, and keep exception specifications and lambda layouts stable between checked and unchecked builds.

Unmarked preconditions remain vulnerable to a caller's translation-unit flags in **composed** headers, whereas applying the always-enforced label locks **whole-program** owners out of rollout logging and hot-path check elision unless they edit upstream source and rejects template-forwarded policies. Separately compiled object files also face link-order selection on mixed-mode inline functions, cross-library relink optimization traps, speculative exception-unwinding tables from potentially throwing violation handlers, and public `const` leakage from by-value postconditions. **Verdict: Serves Neither Estate Cleanly.**

## Estate-Parity Scorecard

The table below grades each architectural area independently for single-owner executables and multi-library programs.

| Area | Whole-Program (Owns `main()`) | Composed (Multi-Library) |
|---|---|---|
| Scoped mode selection | **Fails** - Compiler flags switch unmarked checks across the binary, while upstream headers using the `enforced` label forbid *ignore* hot-path elision and *observe* rollout logging unless upstream source is edited. | **Fails** - Outer translation-unit flags override `#include`d unmarked library preconditions, while the `enforced` label locks out explicit operational overrides from `main()`. |
| Link-order & ODR determinism | **Passes** - Uniform single-configuration builds compile and link cleanly while keeping predicates and control labels out of mangled symbol names. | **Fails** - Mixed-mode `inline` definitions resolve to one weak COMDAT symbol by linker input order, and relinking stale callers after removing an `enforced` precondition triggers elided-guard UB. |
| Non-throwing checks & recovery | **Passes** - A replaceable violation handler supports telemetry and throwing unit tests, while *quick-enforce* aborts or traps directly. | **Fails** - Precompiled `.o` files treat default *enforce* checks as potentially throwing, losing `nounwind` inference and emitting cold RAII landing pads while DSOs contend over one global handler symbol. |
| `noexcept` & hardened libraries | **Strained** - Keeps `noexcept` queries true on checked functions and rejects violated constant evaluations, while violated `static const` initializers fall back to runtime startup on body UB unless marked `constinit`. | **Strained** - Preserves `noexcept` queries on library and hardened STL interfaces, while `static const` initializers downgrade to runtime startup on body UB and throwing test handlers terminate on `noexcept` accessors. |
| Core syntax & generic forwarding | **Passes** - Concise `pre`, `post`, and `contract_assert` clauses attach directly to declarations and statements as first-class C++ constructs. | **Fails** - Freestanding `<contracts>` provides the `enforced` label via ordinary name lookup, while template definitions reject dependent `template<class Policy>` policy forwarding. |
| Side effects, `const`, & check count | **Passes** - Disabled *ignore* assertions remain parsed and type-checked at compile time so predicates stay valid across refactors. | **Strained** - Default callee-side builds run each check once and catch predicate exceptions cleanly, while implicit `const` rejects mutable caching views unless wrapped in `const_cast` and caller-side checking doubles `enforced` evaluations. |
| Call-boundary completeness | **Passes** - Direct calls on free functions, member functions, constructors, destructors, coroutine ramps, and lambdas work immediately. | **Fails** - Inspecting a by-value parameter in `post` leaks top-level `const` onto every public declaration, breaking move-return and template deduction, while indirect calls through function pointers drop caller-side checks. |
| Evolution & cross-`.o` ABI | **Passes** - Source-rebuilt binaries preserve closure layouts, reserve vendor enumerators, and recompile cleanly with future label extensions. | **Fails** - Precompiled `.o` files freeze an unversioned C++-mangled global handler symbol, speculative call-site unwind tables, cross-TU caller-elision hazards, and ignorable unmarked `pre` defaults. |

## Strengths

Attaching `pre` and `post` clauses directly to function, constructor, destructor, coroutine, and lambda declarations alongside in-body `contract_assert` statements moves interface invariants out of comments and preprocessor macros into compiler-checked C++ syntax. Even when a build selects *ignore*, compilers parse and type-check every predicate expression so parameter renames and type changes surface at compile time across refactors. Keeping contract assertions outside function types, template argument deduction, implicit lambda captures, and `noexcept` queries preserves concept satisfaction, closure layouts, and exception-gated STL container move paths across checked and unchecked builds.

Manifestly constant-evaluated calls reject violated terminating assertions at compile time, while observable checkpoints around predicate evaluation and after normal *observe* handler returns prevent compilers from hoisting downstream undefined behavior backwards past a contract check. Marking `<contracts>` freestanding, keeping violation-record storage independent of global dynamic allocation, and routing exceptions thrown inside predicates directly to the violation handler support embedded and low-level targets cleanly. Adding the `enforced` label also lets library authors guarantee runtime termination across caller flag configurations while keeping declaration syntax forward-compatible for **whole-program** teams that rebuild from source.

## Findings

### Polarized Assertion Controls Override Unmarked Library Checks, Lock Out Executable-Owner Overrides, and Reject Dependent Policies

Combining P2900R14's implementation-defined mode selection with P4451R2's `enforced` label splits contract configuration into two rigid extremes that break either library encapsulation or executable-owner deployment control. When a **composed** header writes an unmarked `pre` clause on an `inline` accessor or template, P2900R14 subjects inlined calls to the enclosing translation unit's build configuration and leaves per-subsystem selection unstandardized. Compiling an application source file under *ignore* or *observe* overrides included third-party preconditions and admits out-of-bounds inputs directly into library bodies written around narrow invariants.

To prevent ambient caller flags from disabling narrow checks, P4451R2 introduces the `enforced` label as a terminating contract assertion:

> "It is implementation-defined which evaluation semantic is used for any given evaluation of a contract assertion; the evaluation semantic used for the evaluation of a terminating contract assertion is a terminating semantic."

Once an upstream library or hardened STL header marks a precondition as `enforced`, every conforming compiler flag and link-time configuration must evaluate that assertion with *enforce* or *quick-enforce*:

```cpp
// third_party.hpp
#include <contracts>
struct SpanView {
    const int* ptr; int len;
    int unmarked(int i) const pre(i >= 0 && i < len) { return ptr[i]; }
    int locked(int i) const
        pre<std::contracts::controls::enforced>(i >= 0 && i < len) { return ptr[i]; }
};
template <class Policy>
void dispatch(int x) pre<Policy::mode>(x > 0); // ill-formed: dependent id-expression
```

In a **whole-program** flight-control loop, staged legacy rollout, or latency-critical release binary, the team that owns `main()` loses the ability to select *observe* logging or *ignore* hot-path elision unless it forks and edits the upstream header. At the declaration site, P4451R2 requires `#include <contracts>` with ordinary name lookup, forcing public headers that avoid namespace-scope `using` declarations to write the full qualified label path, and rejects type-dependent or value-dependent label expressions at template definition time so generic authors must duplicate entire function overloads to vary enforcement. Binding default enforcement at module, namespace, or component scope while giving `main()` explicit per-component operational overrides and permitting dependent `constexpr` policy expressions resolves all three fractures.

### Single-Symbol Mixed-Mode Emission Splits Inline Semantics by Link Order and Creates Relink Optimization Traps

Emitting contract checks into a single unmangled function symbol produces link-order nondeterminism across mixed-configuration `.o` files and introduces a silent relink optimization hazard under P4451R2. When one source file compiles under *enforce* and another compiles under *ignore* or *quick-enforce*, any shared `inline` function or template whose call is not inlined emits competing weak COMDAT definitions under one mangled name. P2900R14 acknowledges the resulting linker behavior:

> "With no linker changes, this function will be effectively random. This option, while perhaps surprising some who are compiling the same function definitions in differently configured TUs, is the most viable option that works with no ABI or linker changes needed."

Stock ELF, COFF, and Mach-O linkers resolve that COMDAT symbol by object-file input order: linking `a.o b.o` applies the first object file's checking configuration program-wide, whereas linking `b.o a.o` silently strips unmarked precondition checks or replaces *enforce* handler dispatch with *quick-enforce* traps.

P4451R2 compounds this cross-object coupling when a caller object file invokes a non-inline function declared with the `enforced` label in another translation unit:

```cpp
// lib_v1.hpp - compiled into caller.o today; widened in lib_v2.o later
#include <contracts>
void transfer(int count) pre<std::contracts::controls::enforced>(count > 0);

void run_batch(int count) {
    transfer(count);      // lib_v1 terminates on count <= 0; lib_v2 returns normally
    if (count > 0) {      // optimizer elides check in caller.o after transfer returns
        process_items(count);
    }
}
```

Because an `enforced` precondition guarantees that `transfer` terminates whenever `count` is non-positive, the compiler building `caller.o` can legally delete the downstream branch guard. When an updated library archive or shared object later widens `transfer` by removing that precondition - or tightens an unmarked `pre` clause to `enforced`, which goes undiagnosed across translation units - relinking `caller.o` succeeds silently, returns normally on negative inputs, skips the elided guard, and enters undefined behavior, an ABI hazard P4451R2 leaves open for C++26. Emitting distinct checked and unchecked entry thunks around a shared function body and barring cross-TU post-call guard elision unless verified by link-checked contract metadata restores deterministic linking and safe library evolution.

### Potentially Throwing Global Violation Handlers Strip Pre-Link `nounwind` Inference and Freeze Unversioned `.o` Seams

Routing default *enforce* checks through a link-time replaceable violation handler forces compilers to generate speculative exception-unwinding code across separately compiled libraries. Default checking uses *enforce*, and P4451R2 promotes `enforced` assertions to *enforce* even inside translation units compiled under *ignore* or *observe*. P2900R14 states the compile-time codegen consequence directly:

> "Another important consequence of this design is that, on platforms that allow a non-noexcept user-defined contract-violation handler to be installed, the compiler has to assume that any contract assertion in the program could throw an exception, since whether or not the contract violation handler is, in fact, noexcept is a link-time decision and is unknowable at compile time."

When a **composed** library file compiles at `-O2` months before `main()` links, non-`noexcept` `inline` bodies, templates, LTO units, and C++20 BMI exports lose bottom-up `nounwind` inference, forcing callers holding live RAII guards to emit cold cleanup landing pads and `.eh_frame` or `.xdata` unwind tables that stay baked into precompiled archives:

```cpp
struct Guard { ~Guard() noexcept; };
inline int read_entry(const int* p, int i)
    pre<std::contracts::controls::enforced>(i >= 0 && i < 16) { return p[i]; }
int load(const int* p, int i) {
    Guard g;
    return read_entry(p, i); // emits cold ~Guard() landing pad in caller.o
}
```

Fixing one global C++-mangled `::handle_contract_violation` symbol also creates contention across dynamic libraries and blocks clean handler evolution. Independent shared libraries contend over that single ODR-governed symbol rather than registering isolated component hooks. Versioning `contract_violation` inside a new inline namespace in a later standard to add component or group metadata changes the handler's mangled parameter type so older `.o` files miss a newer executable's replacement handler, whereas keeping the type unversioned leaves C++26 object files populating fixed `.rodata` or stack descriptors frozen to the C++26 schema. Making default terminating checks `noexcept` at compile time, requiring explicit policy opt-in for throwing test recovery, and dispatching violations through component-scoped versioned C-ABI descriptors preserves `nounwind` optimization and long-term `.o` compatibility.

### Postcondition Parameter Rules Leak Top-Level `const` Into Public Declarations and Indirect Calls Drop Caller Checks

Inspecting a by-value parameter inside a postcondition forces an implementation detail onto every public declaration of the function and disables move semantics and template deduction. On callee-destroy calling conventions such as Windows x64, the callee destroys non-trivially destructible by-value parameters before returning, preventing caller-side postcondition evaluation after return unless the calling convention changes. To evaluate `post` along the callee exit path before parameter destruction while keeping the body from mutating the parameter, P2900R14 requires every non-reference parameter odr-used in `post` to declare top-level `const` across all declarations and redeclarations - even forward declarations that omit the `post` clause:

```cpp
// Public header and every redeclaration must expose top-level const:
std::string normalize(const std::string s)
    post(r : r.size() <= s.size());

std::string normalize(const std::string s) {
    return std::move(s); // const std::string forces a deep copy instead of moving
}
template <class T>
T passthrough(T v) post(r : r == v) { return v; } // passthrough(std::string("a")) fails
```

Adding that postcondition to an existing library declaration breaks out-of-line definitions and downstream forward declarations written with plain by-value parameters, degrades move-returns of `s` into deep copies, and causes deduced calls to `passthrough` to fail compilation whenever `T` deduces as a mutable type.

Forbidding contract clauses on function pointers, member-function pointers, and function type aliases also leaves indirect calls dependent on callee-compiled checks. While the `enforced` label ensures that a callee object file checks its own precondition even when reached through a function pointer, an unmarked `pre` clause on an *ignore*-built callee relies solely on direct call-site emission when a caller enables `-fcontracts-client-check=pre`: a direct call in the caller catches a bad argument, whereas calling the same function through a local function pointer in the same scope jumps straight into the callee's unchecked body. Capturing compiler-managed entry snapshots in postcondition prologues while preserving declared parameter types, paired with contract-preserving indirect call thunks and `virtual` subcontracting, closes these call-boundary gaps.

## Notes

Non-`constexpr` `static const` variables undergo a notional compile-time trial with every contract assertion - including the `enforced` label - evaluated under *ignore*; when entering the unguarded narrow body hits undefined behavior during that trial, the compiler silently falls back to dynamic runtime startup unless the declaration adds `constinit`. At runtime, teams that install a throwing violation handler for in-process negative unit tests trigger `std::terminate` whenever a check fails on a `noexcept` user function or a `noexcept` hardened STL accessor on `std::span` or `std::expected`, even when the build runs under *observe*.

Inside predicates, implicit shallow `const` qualification on external variables and `this` rejects mutable C++20 caching views like `filter_view` and legacy non-`const` observers unless authors add `const_cast`, and moving an expression between a function body and a `pre` or `contract_assert` predicate can silently switch overload resolution to a `const` member overload. Passing cross-object calls evaluate each check once under default callee-side emission, whereas opting into caller-side precondition checking via `-fcontracts-client-check=pre` runs `enforced` preconditions in both caller and callee object files - and enabling caller-side checks for a later unmarked `pre` on the same declaration forces earlier `enforced` preconditions on that function to run twice too.

Several remaining rules balance safety today against future language evolution. Disallowing contract clauses on `virtual` functions requires plugin hierarchies to route interface checks through NVI wrappers for now while keeping grammar room before `= 0` open for future Liskov subcontracting, and attaching coroutine contracts to the ramp function cleanly rejects `co_await`, `co_yield`, and by-value parameter inspection in coroutine postconditions at compile time before coroutine-frame moves occur. Rejecting implicit lambda captures used solely inside contracts and reserving enumerator values of 1000 and above for vendors protect closure layouts and tool extensibility, though allowing *ignore* and *observe* on unadorned `pre` clauses permanently commits the shortest precondition spelling to an ignorable default where tightening that default in a later standard would break deployed builds.

*2026-12-16 20:42 - gemini-4-carbon*
