<!-- source: 2026-12-18 engineering walkthrough and Deep-Module Crate Decomposition, Universal Error Unification, and Enum Reduction for runvil-gateway-v2 -->

# Exploring and Refactoring Large Rust Workspaces With Staged Agentic Workflows

- **Document type:** Engineering workflow guide and analytical playbook
- **Audience:** Rust and systems engineers working with coding agents on multi-crate repositories
- **Case study:** `runvil-gateway-v2` (124,671 production Rust lines across 12 crates), benchmarked against `runvil-gateway` (`v1`) and `gateway-client` (`gateway-types`)
- **Goal:** Teach a fast, repeatable method for diagnosing AI-built Rust codebases and producing a high-leverage refactor blueprint before editing source files

## Executive Summary

Large Rust workspaces built or refactored with AI almost always stall halfway when an engineer asks for a cleanup in a single pass or leaves one frontier model on maximum thinking for every prompt. You move faster and spend far fewer tokens when you stage your agentic workflow: run cheap, parallel diagnostic passes on low effort first, escalate to high-effort combinatorial analysis only after you know the structural smells, and invest maximum inference in a standalone refactor report backed by `xtask` checks before touching code (Confidence: high - staged escalation produced a verified decomposition plan for `runvil-gateway-v2` in under an hour).

On `runvil-gateway-v2` (124,671 lines of production Rust), an initial single-pass split into multiple crates stopped midstream. Over half of production code (63,732 lines) stayed inside the `crates/gateway` binary, library crates leaked 395 `pub` items, 275 enums accumulated across production files, and 33+ error and refusal enums competed with 215+ `Result<_, String>` signatures. Applying the staged workflow in this guide kept the exact same 12-crate workspace count while charting a path that shrinks `crates/gateway` to ~19,200 lines (a 70 percent drop), cuts library `pub` exports from 395 to ~108 (a 73 percent drop), and replaces 33+ custom error types with a single `gateway_platform::Error` struct.

## 1. Match Model Tier and Thinking Effort to the Diagnostic Stage

Pick the lightest model and lowest thinking effort that can answer your current question, and reserve frontier high-effort thinking for combinatorial design and final specifications (Confidence: high - matching inference depth to task complexity cuts wait times from ten minutes to under sixty seconds during triage).

Think of this as **stethoscope before surgery**. When you visit a doctor for a checkup, the doctor starts with a thermometer, a tongue depressor, and a stethoscope. Those two-minute checks establish where the trouble sits before anyone schedules an MRI or opens an operating room. Leaving a frontier model like `Carbon` on `high` thinking for routine commits or quick repo checks wastes tokens and stalls your feedback loop, while leaving a model on `low` effort when designing crate boundaries produces shallow, cached guesses instead of real coupling analysis.

Table 1 maps each stage of codebase exploration to the model tier, thinking budget, and runtime behavior you should expect.

| Workflow Stage | Model Tier | Thinking Effort | Expected Agent Behavior and Cost Profile |
|---|---|---|---|
| Git commits, file moves, mechanical chores | Flash (`Hydrogen`) | `low` | Executes immediately in seconds at minimal token cost |
| Quick rulebook spot-checks across sample files | Flash (`Hydrogen`) or Mid (`Neon`) | `low` | Samples representative modules and estimates rule compliance in ~1 minute |
| Initial architectural sniff test | Mid (`Neon`) or Frontier (`Carbon`) | `low` | Scans workspace manifests and module layouts for broad smells in a fast surface pass |
| Multi-crate combinatorial grouping analysis | Frontier (`Carbon`) | `high` | Reads individual files, builds cross-module coupling matrices, and tests competing layouts |
| Authoritative refactor blueprint generation | Frontier (`Carbon`) | `high` | Synthesizes exact crate APIs, error tables, migration phases, and `xtask` enforcement rules |

*Table 1: Model tier and thinking-effort escalation ladder from fast triage to deep architectural specification.*

Note where the mid-tier model (`Neon`) fits between `Hydrogen` and `Carbon`. `Neon` costs roughly 25 percent less than `Carbon` and returns faster, making it a strong default for everyday exploration once you know the workspace shape (Confidence: medium - pricing and latency ratios shift across model releases, though the three-tier split holds steady). Avoid models that burn long reasoning chains on unrequested tangents, as overthinking burns context window capacity that belongs to actual source files.

## 2. Run Large Workspace Cleanups as Multi-Pass Sanding

Plan every large Rust refactor as a loop of progressively finer passes with a diagnostic sniff after each cut, and advise against treating the first multi-crate extraction as finished (Confidence: high - models routinely extract leaf helpers on pass one while leaving state tables and orchestration loops behind in the binary crate).

Treat a 100,000-line cleanup as **60-grit before 220-grit**. A woodworker knocks down high ridges with coarse 60-grit paper, wipes away the sawdust to inspect the board under a light, and only then steps to 120-grit and 220-grit. Stopping after the first pass on a workspace twice the size of Boost.Beast (~60,000 lines) guarantees half-extracted crates, adapter shims, and duplicated config structs.

In `runvil-gateway-v2`, the first extraction pass carved out seven library crates (`gateway-platform`, `gateway-secrets`, `gateway-speech`, `gateway-library`, `gateway-llama`, `gateway-hf`, and `gateway-providers`) and left all tests green. Stopping there masked the fact that `crates/gateway/src/llama.rs` and `crates/gateway/src/library.rs` still held 712 lines of re-export shims and trait glue, while `crates/gateway` still retained 51,828 lines of non-route domain code. Every cleanup pass requires a follow-up diagnostic prompt to verify whether domain state actually moved or merely grew a wider cross-crate seam.

## 3. Clean Workspace Context and Automate Output Rules Before Prompting

Hide stale planning archives from agent indexing and load formatting and filing rules automatically through `.cursor/rules/` before opening your first exploration tab (Confidence: high - outdated architecture docs mislead agents into flagging intentional changes as regressions).

When a repository keeps historical migration files such as `archive/PLAN-9.md` inside the visible tree, an exploring agent reads old assumptions alongside current Rust code and misdiagnoses deliberate changes as bugs. Add obsolete plan and archive directories to `.cursorignore` (or move them outside the active workspace view) so every grep and file read reflects live code.

At the same time, move your standing preferences into always-applied workspace rules inside `.cursor/rules/` rather than retyping formatting instructions in every prompt:

- **Plain markdown reports:** Instruct the agent to deliver clean markdown files and forbid interactive slide or canvas views, which obscure dense crate tables and code signatures.
- **Intent-based output filing:** Route generated research, disposable scratch files, and finished reports to dedicated gitignored workspace folders automatically when you ask the agent to "write a report."
- **Confidence tags and model attribution:** Require a confidence tag (`high`, `medium`, or `low` with a one-phrase reason) on significant architectural calls, and stamp the date, time, and model slug at the bottom of every finished report so readers know which tier produced the analysis.

## 4. Fan Out Parallel Low-Effort Passes to Sniff Architectural Smells

Run three narrow diagnostic tabs simultaneously on `low` effort instead of packing every question into one slow prompt, then compare the workspace against an earlier version if one exists (Confidence: high - independent narrow prompts finish in parallel within two minutes and prevent one noisy finding from crowding out the others).

### 4.1 Run Three Cheap Checks in Parallel and Compare Against Prior Baselines

Open separate agent tabs so each pass focuses on a single lens while the others run in the background:

1. **Declaration outline scan (`vibelight`):** Generate `.vibelight/md/` symbol and dependency outlines so both you and downstream agents can inspect public signatures, module sizes, and cross-crate edges stripped of function bodies.
2. **Light architectural sniff (`Carbon` or `Neon` on `low`):** Ask for a fast structural scan of crate boundaries, `pub` API width, small enums, error types, and test ratios.
3. **Rulebook compliance spot-check (`Hydrogen` on `low`):** Point a flash model at `tools-public/rulebooks/rust-rulebook.md` and ask it to sample representative files across crates to estimate how closely the repo follows project guardrails (module layout, `unsafe` quarantine, ownership, and `xtask` lints).

Once those initial passes return, run a side-by-side comparison against the previous generation of the system (`runvil-gateway` `v1` alongside `runvil-gateway-v2`). Comparing `v1` (65,603 production lines across 21 crates) against `v2` (124,671 production lines across 12 crates) immediately exposed opposite extremes. `v1` over-split tiny 140-to-550-line micro-crates and enforced a rigid 500-line per-file compile-time ceiling via `build-ceiling`, yet kept its binary crate lean at 16,781 lines (25 percent of production code) because `gateway-config` lived in its own crate. `v2` rightly eliminated micro-crates and merged four leaky speech crates (278 `pub` items in `v1`) into one clean `gateway-speech` crate (11 `pub` items), while swinging too far the other way by dropping file-size limits (producing a 2,429-line `routes.rs` file) and leaving configuration stranded inside the `gateway` binary.

### 4.2 Frame the Sniff Prompt With System History, Named Smells, Speed Caps, and a Readback Check

Structure your architectural sniff prompt around four concrete elements so a `low`-effort pass returns actionable signal on the first try (Confidence: high - naming exact suspect patterns keeps a low-effort scan focused on architecture rather than line-by-line style nits):

1. **Three sentences of system and refactor history:** State what the program does, how users deploy it, and how the codebase arrived at its current shape. For `runvil-gateway-v2`, that meant explaining that it runs as a background local service serving an OpenAI-compatible inference API, speech-to-text, Hugging Face downloads, and a browser TypeScript SPA, and that it was recently split from one giant crate into multiple crates.
2. **Explicit structural questions:** Name the exact smells to check: crate responsibility boundaries, excessive `pub` API surface, tiny local enums, per-function custom error proliferation, unit test gaps, and crates that belong merged or split further.
3. **A hard speed boundary:** Tell the model explicitly to run a fast, light pass rather than reading every file line by line, and ask it to surface only the top structural issues so you can choose where to dive deeper.
4. **An echo-back verification step:** End with: *"Repeat everything I asked back to me in your own words, in broad strokes of what you are about to do, and then do it."* Watching that two-sentence summary appear at the top of the reply confirms immediately whether the agent understood the assignment before you wait on its tool calls.

### 4.3 Spot the Five Rust Architectural Smells Left Behind by AI Vibing

When an agent writes or splits a large Rust workspace at high speed, it optimizes for getting each local module compiling rather than minimizing cross-crate concepts. Train your eye to look for five recurring Rust smells in the sniff results, illustrated by the exact measurements from `runvil-gateway-v2` in Table 2.

| Architectural Smell | Measured State in `runvil-gateway-v2` | Target State After Blueprint | Structural Fix Applied |
|---|---|---|---|
| Half-extracted binary monolith | `63,732` prod LOC in `gateway` (`51,828` non-route LOC) | `~19,200` prod LOC in `gateway` | Move `settings`, `llama`, `chat`, `downloads`, and `monitor` into domain crates |
| Wide flat library facades | `395` `pub` exports across 7 libs (`113` in `gateway-platform`) | `~108` `pub` exports (`11` to `22` per crate) | Move orchestration loops next to their leaf helpers and group free functions onto handles |
| Tiny and duplicate enum sprawl | `275` prod enums (`6` single-variant, `86` two-variant, `6` GPU-layer copies) | `~150` runtime enums (`0` single-variant) | Replace boolean/option proxies with `bool`, `Option<T>`, explicit method pairs, and canonical config types |
| Fragmented error and refusal types | `33+` error/refusal enums + `215+` `Result<_, String>` fns | `1` universal `gateway_platform::Error` struct | Adopt `#[repr(u16)]` `ErrorCode` families with separate operator `message` and caller `prose` |
| Uneven unit-test and file discipline | `2,429`-line `routes.rs`; `883` test LOC in `gateway-secrets` | `<= 800` lines per refactored file | Split mega-files along domain seams and pair black-box conformance with targeted unit tests |

*Table 2: Five characteristic AI-generated Rust smells measured in `runvil-gateway-v2` alongside their target remedies.*

Pay special attention to why wide facades and tiny enums appear together. Strict `clippy::pedantic` lints against boolean parameters often nudge models into inventing single-use two-variant enums (`StageResult { Staged, DryRun }`, `Asked { Repo, File }`, `How { Replace, Patch }`) in nearly every file instead of defining two clear methods (`stage_document` versus `preview_document`). Likewise, lifting leaf functions into a new crate (`gateway-hf`) while leaving the loop that calls them back in `crates/gateway/src/download.rs` forces eleven internal helper functions to become `pub`. Moving the loop into the crate turns all eleven helpers private at once.

## 5. Anchor Deep Combinatorial Grouping on Your Cleanest Existing Crate

Once your lightweight sniff identifies what is tangled, switch `Carbon` to `high` effort, point it at the cleanest existing crate in your repo as a concrete anchor, and ask it to evaluate multiple crate-grouping combinations against real cross-module coupling (Confidence: high - anchoring on a live crate in the same codebase communicates interface depth far better than abstract prose about clean architecture).

In `runvil-gateway-v2`, `gateway-speech` already exemplified a deep module: 11,753 lines of Whisper FFI, Silero VAD segmentation, and dual-worker transcription hidden behind just 11 exported items. Instead of asking vaguely for "cleaner crates," the high-effort prompt gave a concrete target: *make every crate look like `gateway-speech`, with a narrow, well-defined public API, minimal enums and small structs, and a deep private implementation.*

Putting `Carbon` on `high` effort changes what the agent does mechanically. Rather than relying on cached summaries from earlier turns, it reads individual source files, builds a non-route cross-module reference matrix, and runs a combinatorial search across candidate groupings:

- **Testing competing crate combinations:** For local model discovery, GGUF inspection, Hugging Face downloads, and `llama-server` supervision, the model explicitly weighed keeping three separate crates (Combo A), merging all three (Combo B), or unifying local catalog and `llama-server` lifecycle into `gateway-local` while consolidating all outbound Hub, link, and GitHub release transfers into `gateway-hub` (Combo C).
- **Measuring API impact per combination:** Tracing real symbol usage proved that keeping `gateway-library` and `gateway-llama` apart forced 159 `pub` exports and 622 lines of `RuntimeState` callback glue in `crates/gateway/src/library.rs`. Merging them into `gateway-local` dropped that combined surface to 17 `pub` items, while extracting `gateway-config` eliminated duplicate `GpuLayers` and `LocalModel` definitions across layers.
- **Preserving parallel builds:** Where two heavy Layer 3 engines (`gateway-local` and `gateway-inference`) needed to interact, high-effort analysis introduced a two-method `LocalBackend` trait (`acquire` and `listed_models`) so both engines compile in parallel as pure domain crates while `crates/gateway` owns all Axum HTTP routing.

## 6. Spend Maximum Inference on a Standalone Refactor Blueprint With `xtask` Gates

Generate a complete, standalone refactor specification on `Carbon` `high` before changing any Rust code, and bake deterministic `xtask` checks into that specification so old smells stay gone after the refactor lands (Confidence: high - every downstream coding pass inherits its ceiling of quality from this single blueprint).

A prose refactor plan decays as soon as the next coding agent takes a shortcut to pass a test. Pairing architectural moves with compile-time or `cargo run -p xtask` (`tidy`) checks turns design taste into hard mechanical rails:

- **Cap library facade width in `xtask`:** Parse `src/lib.rs` in every `gateway-*` library crate and fail `tidy` whenever exported top-level items exceed 25 (`gateway-speech` sits at 11, and every target crate lands between 11 and 22).
- **Enforce one universal error record:** Point the model at an existing reference implementation when you already solved a cross-cutting problem elsewhere. Pointing at `gateway-types` in `gateway-client` allowed the blueprint to replace 33+ error and refusal enums plus 215+ `Result<_, String>` signatures with a single `gateway_platform::Error` struct backed by `#[repr(u16)]` `ErrorCode` ranges, separate operator `message` and caller-safe `prose` strings, and an `xtask` rule banning custom `*Error` or `*Refusal` enums in sibling crates.
- **Guard crate DAG edges and HTTP purity:** Encode allowed dependency edges in `crates/xtask/src/dag.rs`, ban `axum` and `hyper` from domain library `Cargo.toml` manifests, and restrict `crate::http::error` imports inside `crates/gateway` to thin `routes.rs` adapters.
- **Set a pragmatic file-size ceiling:** Enforce an 800-line ceiling on newly extracted or refactored `.rs` files in `xtask`, preventing 2,400-line mega-files while giving cohesive state machines more breathing room than `v1`'s 500-line cap.
- **Sequence the work into green, testable phases:** Require the report to order its migration bottom-up (for example: Phase 1 universal `Error` in `gateway-platform`, Phase 2 `gateway-hub`, Phase 3 `gateway-secrets` and `gateway-speech`, Phase 4 `gateway-config`, Phase 5 `gateway-local`, Phase 6 `gateway-inference`, Phase 7 binary shell and `xtask` activation) so unit tests and `gateway-conformance` stay green after every phase.

Handing a blueprint of this caliber to the engineers who own the repository lets them execute and verify each phase themselves rather than treating an opaque AI rewrite as a black box.

## 7. Stop the Prompt Loop at 80 Percent and Make the Final 20 Percent of Rust Calls Yourself

Step out of the chat loop once automated restructuring reaches roughly 80 percent completion, open the declaration outlines yourself, and make the final 20 percent of named Rust design decisions by hand (Confidence: high - human engineers spot idiomatic Rust ownership, trait, and naming seams that models miss once broad module moves settle).

Remember **power washer for the 80 percent, trim brush for the 20 percent**. Blasting grime off a deck with a pressure washer is fast and hits every dopamine lever, tempting you to keep pulling the trigger on everything in sight. Using that same pressure washer on delicate window trim chews up the wood, right where a steady human hand and a detail brush belong.

Agentic prompting triggers that exact reward loop: fast reports and sweeping crate moves feel productive even after diminishing returns set in. Once the major crates sit in place and `xtask` passes, open the `.vibelight/md/` crate outlines and read the public signatures of each crate as an engineer:

- **Inspect concrete module placements:** Ask specific, code-named questions inside a crate, such as whether `ollama` link resolution belongs inside target resolution or catalog discovery, or whether two remaining traits should collapse into concrete methods.
- **Audit domain invariants and ownership:** Verify where RAII guards (`ModelLease`, `RepoHold`, `InstanceGuard`), secret redaction boundaries, and platform-specific handles sit in real Rust types.
- **Turn your judgment into surgical prompts:** Once you decide the exact module, type, and method names, hand those concrete instructions back to a fast coding pass to execute the mechanical edits and run the test suite.

---

## Appendix: Reusable Exploration and Decomposition Prompts

Adapt the three templates below to any multi-crate Rust repository by swapping in your service description, rulebook path, and reference crates.

### A.1 Fast Architectural Sniff Prompt (`Neon` or `Carbon` on `low` effort)

```text
Listen up. Here is what I need you to do.

We have a Rust service called <PROJECT_NAME> (<2-3 sentences on what it does, how it is deployed, and how it was recently built or split into crates>).

Do a fast, light architectural sniff of the workspace. Check these specific questions:
1. Do the crates have a clean separation of responsibilities?
2. Which crates expose an excessive public API surface?
3. Do we have a proliferation of tiny 1-variant or 2-variant enums?
4. Do we have custom error or refusal types scattered across modules or functions returning Result<_, String> that should share one error model?
5. Where is unit or integration test coverage thin?
6. Which crates should be merged or further decomposed?

Keep this to a light pass rather than reading every file line by line. Surface the highest-leverage findings so I can choose where to dive deeper. First, repeat what you are about to do in your own words in broad strokes, and then run the pass.
```

### A.2 Quick Rulebook Spot-Check Prompt (`Hydrogen` on `low` effort)

```text
Read <PATH_TO_RUST_RULEBOOK> and sample representative files across the crates in <PROJECT_NAME>. Keep this quick rather than auditing line by line. Estimate how closely the workspace follows the rulebook, separate deliberate xtask-enforced conventions from real violations, and list the top concrete gaps.
```

### A.3 Deep Combinatorial Grouping and Blueprint Prompt (`Carbon` on `high` effort)

```text
How should we decompose <PROJECT_NAME> so every runtime library crate looks like <CLEAN_REFERENCE_CRATE>?

Target properties for every crate:
- Narrow, transport-agnostic public API (aiming under 25 exported items per crate) with a deep private implementation
- Minimal small structs and local micro-enums (consolidate duplicates and replace boolean or Option proxy enums with idiomatic Rust types and explicit method names)
- One unified Error type across runtime crates modeled on <ERROR_REFERENCE_CRATE>

Use your full thinking budget. Trace actual non-route cross-module references, evaluate competing grouping combinations for each domain cluster, and explain why the winning combination minimizes cross-crate coupling. Then write the complete refactor specification as a report covering:
1. Current vs. target metrics (LOC, pub exports, error types, enums)
2. Exact crate-by-crate responsibilities, dependencies, files moving in/out, mega-files to split, and full src/lib.rs public item lists
3. Unified Error and enum consolidation tables
4. Deterministic xtask checks to lock the boundaries in place
5. A bottom-up phased execution sequence that keeps tests green after every phase
```

*2026-12-18 07:45 - gemini-4-carbon*

