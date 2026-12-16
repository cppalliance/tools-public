# Contracts Parity Judgment: P4524R0 + P4324R1 Suite

- **Subject:** Delivering Contracts for C++29 via `constexpr` library Contract Control Objects (`P4524R0` and its ten December 2026 companion papers)
- **Source:** P4524R0 (2026-12-16) with P4324R1, P4423R1, P4425R1, P4426R1, P4427R1, P4502R0, P4521R0, P4437R0, P4520R0 (2026-12-15), and P4489R0 (2026-11-20)
- **Input form:** design-paper
- **Verdict:** **Favors Whole-Program Over Composed** (High confidence - library control objects solve template forwarding, `noexcept` enforcement, virtual subcontracting, and link isolation, while requiring `<contracts>` in freestanding headers)

## Summary

`P4524R0` and Ville Voutilainen's ten-paper suite move C++ contract evaluation out of fixed core-language rules and into `constexpr` library Contract Control Objects (`P4324R1`). Companion papers add UB-free `conveyor` proofs (`P4423R1`), `symbolic` state checks (`P4425R1`), function-pointer and `virtual` contracts (`P4426R1`, `P4427R1`), `.contract_<hex>` inline clone mangling (`P4502R0`), and hashed COMDAT link guards (`P4521R0`). Evaluated on the texts written today, the design **Favors Whole-Program Over Composed**.

Uniform and multi-subsystem **whole-program** builds configure modes, rollout continuation, throwing unit tests, and direct termination cleanly in ordinary C++ library code. Across **composed** boundaries, dependent `pre<Policy>` forwarding, `noexcept` custom control objects, and opt-in linker isolation resolve key C++26 pain points. Routing every assertion through `<contracts>` makes standalone header-free freestanding code ill-formed. Standard `<contracts>` also ships `noexcept(false)` defaults while leaving per-component override rules as non-proposed Quality of Implementation and formal wording in preparation.

## Estate-Parity Scorecard

| Principle | Whole-Program (Owns `main()`) | Composed (Multi-Library) | Grade |
|---|---|---|---|
| P1. Scoped semantic selection | Per-TU flags, `review_v`, and `config_replaceable` control subsystems cleanly | Custom CCOs protect boundaries; component config rules stay non-standard QoI | **Strained** |
| P2. Link-order and ODR determinism | Single-config builds link cleanly with predicate-free mangled names | Opt-in clone mangling and COMDAT guards carry mutual-exclusion limits | **Strained** |
| P3. Non-throwing checks and recovery | Standard CCOs propagate test exceptions; `quick_enforce` and `noexcept` CCOs abort | Default CCOs emit unwind pads; `nounwind` needs custom `noexcept` CCO | **Strained** |
| P4. `noexcept` and hardened libraries | `noexcept` functions keep checks; `static const` trial rule unstated | `noexcept` CCOs preserve traits; STL checkpoint wording in preparation | **Underspecified** |
| P5. Header-free and generic syntax | Concise `pre`, `post`, and `contract_assert` attach directly to declarations | Dependent `pre<Policy>` forwards cleanly; every assertion requires `<contracts>` | **Fails** |
| P6. Side effects, `const`, evaluation count | Ignored predicates still parse and type-check; `conveyor` proves purity | Non-constifying default and clear throws; cross-`.o` single-check rule unstated | **Underspecified** |
| P7. Call-boundary completeness | Direct, virtual, and declaration-named function-pointer calls work today | Virtual DbC and pointer slots work; coroutines and by-value `post` unstated | **Underspecified** |
| P8. Evolution and cross-`.o` ABI | Library CCO model gives source-rebuilt binaries clean upgrade path | `P4489R0` guards `pre(x)`, yet `P4324R1` keeps `default_v` and closed `assertion_info` | **Strained** |

## Principle-by-Principle Findings

### P1. Scoped Semantic Selection - Strained

Delegating assertion behavior to `constexpr` Contract Control Objects in `P4324R1` provides expressive mode control across builds. Leaving per-component override matching outside the proposed standard creates bounded boilerplate across independent library seams:

- **Whole-program (`Passes`):** An executable owner selects `ignore`, `observe`, `enforce`, or `quick_enforce` per translation unit on `default_v`. Teams also use `review_v` for continuing rollout checks inside `enforce` builds, or write runtime-switched control objects while keeping upstream sources unmodified.
- **Composed (`Strained`):** Standard `default_v` yields to an outer `.cpp` file's `observe` or `ignore` flag, whereas standard `mandatory_v` sets `config_replaceable` to `false` and blocks `main()` overrides. A third-party header can protect its entry invariants while permitting `main()` replacement by defining a short custom control object. Still, `P4324R1` leaves the per-namespace configuration mechanism as non-proposed Quality of Implementation:

```cpp
struct lib_enforce_t {
    static constexpr bool is_ignored(std::contracts::assertion_static_info) noexcept { return false; }
    static constexpr bool constify(std::contracts::assertion_static_info) noexcept { return true; }
    static constexpr bool config_replaceable(std::contracts::assertion_static_info) noexcept { return true; }
    constexpr void operator()(const std::contracts::assertion_context& c) const noexcept {
        if (!c.check()) std::abort();
    }
};
```

### P2. Link-Order and One-Definition Determinism - Strained

Keeping contract predicates out of mangled function types enables single-configuration **whole-program** builds to compile and link cleanly across predicate edits, lambdas, and `offsetof` expressions.

For **composed** multi-library builds, `P4502R0` and `P4521R0` provide two complementary opt-in mechanisms on stock linkers when `a.cpp` (`enforce`) and `b.cpp` (`ignore`) include a non-inlined `inline` function:

| Mechanism | Link-Seam Behavior | Documented Composed Limitation |
|---|---|---|
| Default compilation (neither flag) | Emits one weak symbol per TU | Linker input order (`a.o b.o` vs. `b.o a.o`) selects one definition |
| `P4502R0` `-fcontract-variant-mangling=full` | Appends deterministic `.contract_<16-hex>` Merkle clone suffixes while sharing local `static`s and `typeinfo` | Disables `P4521R0` uniform guards (including `mandatory_v`), relaxes `&f` equality, and leaks plain aliases through `extern template` |
| `P4521R0` `-fcontract-uniform-check=full` | Emits strong 8-byte `__contract_guard` in hashed COMDAT group plus `.init_array` GOT check | Rejects mixed modes rather than coexisting; Apple Mach-O requires linker or LTO support |

Separately, mixing translation units built with and without `-fcontract-symbolic-runtime-checks` in `P4425R1` selects `inline` definitions by link order while diagnostic support remains open.

### P3. Non-Throwing Terminating Checks and Recovery - Strained

Routing `default_v`, `review_v`, and `mandatory_v` through `invoke_violation_handler` provides **whole-program** builds with centralized telemetry and throwing negative unit tests. Teams wanting immediate termination select `quick_enforce` or a `noexcept` control object.

In a **composed** library compiled into `caller.o` at `-O2` before `main()` exists, `P4520R0` specifies how standard control objects handle exceptions:

> "A handler's exception propagates through `default_v`, `review_v`, `mandatory_v` and the symbolic control objects. It deliberately does not propagate through the standard library's hardening control objects, which stay `noexcept` and enforce-only: they are the library's hardening checks, and honouring the contract semantic there would let `ignore` switch off bounds checks and `observe` continue into undefined behavior."

Because `default_v` and `mandatory_v` have `noexcept(false)` call operators, non-`noexcept` `inline` functions using standard control objects emit cold `~Guard()` cleanup landing pads in `caller.o`. Those standard control objects also route violations to one process-wide replaceable handler across shared libraries. Composed library authors can preserve `nounwind` inference and per-DSO handler isolation by writing a custom `noexcept` control object, relying on `-O2` inlining of `assertion_context::check()`.

### P4. `noexcept` Type Integrity and Hardened Libraries - Underspecified

Separating `noexcept` function types from contract evaluation enables narrow-contract functions in both **whole-program** and **composed** builds to stay `noexcept(true)` across enforced and disabled modes. In `P4520R0` and `P4423R1`, `libstdc++` hardening control objects stay `noexcept` and enforce-only while verifying 478 of 509 hardened checks as UB-free `conveyor` assertions.

Two boundary details await formal standard wording (`P4524R0` Section 5):

- **Trial constant initialization:** `P4324R1` runs `constexpr operator()` via `if consteval` so terminating violations become non-constant in manifestly constant-evaluated calls. The papers leave unstated whether `static const` constant-initializability trials reject failed checks at compile time or fall back to dynamic initialization.
- **Hardened STL reporting:** Standard `<contracts>` wording has yet to specify a public `noexcept` enforcing control object or state whether `noexcept` hardened STL accessors invoke an observable handler checkpoint before aborting.

### P5. Header-Free Core Syntax and Generic Forwarding - Fails

In **whole-program** builds, `pre(pred)`, `post(r: pred)`, and `contract_assert(pred)` read concisely at declaration and statement sites. `P4324R1` also enables **composed** templates to forward dependent policies directly in a single declaration (`template<class Policy> void f(int x) pre<Policy::mode>(x > 0)`).

However, `P4324R1`, `P4437R0`, and `P4489R0` replace core-language evaluation with library types in `<contracts>` for every contract assertion, as `P4437R0` states:

> "The behaviour of `std::contracts::default_v` comes entirely from the library. Without `<contracts>`, a plain assertion is ill-formed, because nothing defines what it means."

Custom control objects likewise take `std::contracts::assertion_static_info` (which embeds `std::source_location`) and `std::contracts::assertion_context` from `<contracts>`, while `-fcontracts-implicit-include` is a non-portable compiler flag. Freestanding, embedded, and low-level headers must include `<contracts>` or `import std;` before declaring either a default or a terminating contract:

```cpp
// Standalone freestanding TU with only core-language declarations:
int read_reg(int port) pre(port >= 0) { return port; } // ill-formed: requires <contracts>

template<class Policy>
void dispatch(int port) pre<Policy::mode>(port >= 0) {} // forwards Policy::mode once <contracts> is included
```

### P6. Predicate Side Effects, `const`, and Evaluation Count - Underspecified

Parsing and type-checking predicates before `is_ignored` stops code generation in `P4324R1` keeps disabled assertions valid across **whole-program** refactors, while `P4423R1` verifies deep `const` and UB freedom on `conveyor` predicates. In **composed** headers, `default_v` sets `constify` to `false` so C++20 views, iterators, and non-`const` observers resolve cleanly. Exceptions thrown inside `check()` propagate directly to the caller unless a control object such as `cxx26_v` catches them.

Across separately compiled caller and callee `.o` files that both enforce contracts, the GCC prototype evaluates definition-side checks once by default and runs twice when `-fcontracts-client-check=pre` or two-sided virtual checking is active. Normative wording guaranteeing single evaluation across `.o` boundaries unless repeated checking is requested remains in preparation.

### P7. Call-Boundary Completeness - Underspecified

The ten-paper suite covers direct, polymorphic, and indirect pointer boundaries cleanly while leaving coroutine and callee-cleanup postcondition rules open for formal wording:

| Call Boundary | Architectural Coverage | Composed Status |
|---|---|---|
| Direct free and member calls | Baseline `P4324R1` evaluation | Works cleanly in both estates |
| `virtual` plugin hierarchies (`P4427R1`) | Per-CCO `inherited()` and `base_contract<Base>()` via outlined private-access base thunks | Preserves Liskov substitution and private base access |
| Function pointers and C-ABI vtables (`P4426R1`) | Declaration-site `pre` and `post` on pointers, references, and struct members (`obj.fp(...)`) | Preserves pointer ABI; copies and `std::invoke` rely on `-Wfunction-pointer-contract-mismatch`; `std::function` binder syntax (`pre<>(a, b: ...)`) sketched |
| Coroutines and by-value `post` parameters | `P4502R0` renames coroutine ramps; `P4426R1` notes `const` parameter rule; `P4425R1` proves by-value class `symbolic` facts statically | Coroutine ramp/body checks and non-trivially destructible by-value `post` parameters on Windows x64 callee-cleanup ABIs unstated |

### P8. Evolutionary Permanence and Cross-`.o` ABI - Strained

Executing `cco.operator()` as ordinary inline library code gives **whole-program** builds a teachable, extensible baseline while keeping compiler-internal facet tables out of `.o` files. `P4489R0` also identifies the forward-compatibility risk of continuable unmarked `pre(x)` and proposes requiring explicit angle-bracket labels first so later tightening stays non-breaking.

In **composed** archives linked years apart, three tensions inside the current suite create evolutionary strain:

- **Unmarked `pre(x)` split:** `P4489R0` forbids unlabeled `pre(x)` as a C++26 staging safeguard, whereas `P4324R1` and `P4524R0` Section 4.1 route plain `pre(x)` to `std::contracts::default_v`. Shipping plain `pre(x)` as continuable `default_v` would turn later tightening into a silent behavioral change unless `P4489R0`'s explicit-label rule carries forward until consensus matures.
- **Closed `assertion_info` and global handler:** Standard `default_v`, `review_v`, and `mandatory_v` call `invoke_violation_handler(const assertion_info&, detection_mode)`, routing to one process-wide replaceable handler with a fixed five-field `assertion_info`. `P4520R0` Section 3.2 leaves general typed metadata extensions out of `contract_violation`.
- **Prototype cross-`.o` structures:** Non-inlined `assertion_context` layouts in `P4324R1` and the single-mutex cross-TU symbolic runtime table in `P4425R1` reflect one GCC prototype ahead of multi-compiler ABI convergence (`P4524R0` Section 5).

## Path to Estate Parity

1. Provide a compiler-synthesized core fallback for default and terminating preconditions when a file omits `<contracts>` so freestanding and low-level headers work independently of standard library headers (High confidence - directly resolves the `P5` failure while preserving library control objects for hosted code).
2. Add a standard `noexcept` enforcing control object and an overridable boundary-enforcing control object (`config_replaceable` returning `true` while ignoring ambient TU `observe` or `ignore` flags) to `<contracts>`, paired with portable per-namespace configuration rules (High confidence - upgrades `P1` and `P3` from `Strained` to `Passes`).
3. Permit `P4521R0` `require_uniform_semantics` guards to coexist with per-subsystem `P4502R0` variant mangling, specify a Mach-O LTO or section-check equivalent, and include `-fcontract-symbolic-runtime-checks` in the variant hash (Medium confidence - resolves the mutual-exclusion and platform limits straining `P2`).
4. Supply formal wording for `static const` constant-initializability trials, hardened STL handler checkpoints, single-evaluation caller and callee `.o` defaults, coroutine ramp and body boundaries, and by-value postcondition parameters on callee-cleanup ABIs (High confidence - completes `P4`, `P6`, and `P7`).
5. Retain `P4489R0`'s mandatory angle-bracket label rule until unmarked `pre(x)` semantics settle, and add a type-keyed `contract_violation` query plus per-DSO handler scoping before freezing `invoke_violation_handler` across `.o` files (High confidence - removes cross-archive lock-in under `P8`).

*2026-12-16 14:32 - gemini-4-carbon*
