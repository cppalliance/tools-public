---
description: Organize, build and test a portable TypeScript single-page app served by Rust and axum, from one crate to a workspace.
---

# Rulebook: Serving a TypeScript SPA from Rust

Start with [one user action](api-design-rulebook.md). From a tablet, a user opens a project on their desktop and clicks Save. The desktop checks permission and replaces the file. The tablet shows "Saved" for the revision the desktop confirmed. If the reply is lost, the user keeps editing while the client checks what happened.

## Non-negotiable rules

- The server owns work and authority. The client owns interaction with the user's device. Keep that boundary even when both run in one process.
- Give each decision one owner. Size files by responsibility, never by line count.
- Validate input at every boundary. Authorize the operation wherever it can be called.
- Distinguish sending, acceptance and completion. A disconnect proves only that delivery stopped.
- Enforce structure in CI. Review whether the code actually keeps the promises its headers make.

## 1. Put the client beside the server

Keep `ui/` at the repository root. Start with one Rust crate in `src/`. When a feature needs an independently testable dependency boundary, use a [flat Cargo workspace](rust-crate-rulebook.md) with `members = ["crates/*"]` and a directory named for each package. Keep these roles whether they are modules or crates:

- **Vocabulary** defines wire messages, identifiers and public errors. Keep it free of I/O.
- **Services** implement capabilities such as storage. **Features** own operations and lasting state. Dependencies flow strictly downward across tiers, and remain acyclic within a tier when peer edges are permitted.
- **Server** builds `AppState` once, mounts routes, serves assets and manages sessions. Give each operation only the services it uses. A slow export must not lock out Save.
- **Desktop shell**, when present, starts the window and supplies native capabilities. Its only application dependency is the server or its public facade. Keep native window and dialog libraries here.

HTTP and WebSocket handlers decode input and pass the authenticated identity, project, expected revision and contents to the same `workspace::save`. That operation checks permission, calls the store and publishes the committed change once. Keep axum types and response formatting outside it.

## 2. Group the client by feature

Keep directory nesting shallow: use `ui/src/`, `ui/unit/` and `ui/test/`, with entry points `ui/src/index.html`, `ui/src/app.ts` and `ui/src/app.css` right at `ui/src/`. Even when the UI uses sibling reusable packages such as `ui/look/` or `ui/platform/`, make `ui/` itself the root workspace package (`workspaces: ["look", "platform"]`) with one lockfile so the application's own `src/`, `unit/` and `test/` stay directly under `ui/` rather than adding an extra `ui/app/` nesting level. Reusable packages never import the app.

- Keep startup, document markup, the stylesheet entry and generated contracts at `ui/src/` (handwritten fixture-pinned contracts live in `src/transport/`). Put feature code in `src/<area>/`. A workspace's state, view and conflict dialog belong together. Keep state transitions independent of the DOM so tests can drive them directly.
- `src/transport/` owns connections and wire decoding. Bind requests, caches and replay cursors to the selected server. Retire old subscriptions before switching. A late reply from one machine must never update another.
- `src/shell/` owns device preferences, clipboard, notifications, local exports and all `@tauri-apps/*` imports. Check capability availability and handle refusal. Server operations must work without a display, native dialog or shared filesystem.
- The server resolves project IDs and virtual paths. An attachment supplies an explicit snapshot from the client. Previewing a file, sharing it and granting a tool access are separate actions.
- **Colocate styles by feature, bundle through `src/app.css`.** Place each area's or component's CSS file beside its owning TypeScript modules in `src/<area>/` (and reusable package sheets in their package). **TypeScript imports TypeScript; `src/app.css` imports CSS.** Never import CSS files from TypeScript; keeping styles out of the module graph avoids `css.d.ts` shims, JS-import-order cascade drift and dead code-split CSS chunks. Instead, `src/app.css` owns cascade order via explicit `@layer` declarations (such as `@layer reset, theme, shell, chat;` or `@layer vendor, components;` below unlayered feature sheets), defines or imports resets and tokens, and uses `@import` to load reusable sheets and each `src/<area>/*.css` file. Bundle `src/app.ts` and `src/app.css` as separate bundler entry points into a single served stylesheet, and verify in CI that every CSS file in the UI tree is imported by `src/app.css` so orphan stylesheets fail the build. Follow the [HTML and CSS rulebook](html-css-rulebook.md).

## 3. Decide what belongs in one file

Every handwritten [TypeScript](typescript-rulebook.md) file starts with two lines. Name the decision the file owns and the neighbor that owns the nearest tempting addition.

```ts
// Scope: Track submitted and confirmed revisions for one open document.
// Excludes: The conflict dialog owns focus and keyboard handling. Transport owns reconnects.
```

Read the header before editing. If the change crosses it, look for the existing owner first. Apply these tests:

1. **Keep one state machine together.** If two files must write the same private fields in a particular order, put those transitions under one owner. Give callers operations and snapshots.
2. **Split on a second responsibility.** A dialog with its own focus cycle or a request with its own cancellation and recovery rules earns a file, even with one caller.
3. **Keep wiring separate from policy.** Coordinators construct children and route events. Children decide how to parse, render or act. A file picker should not start managing model selection just because both appear in the composer.
4. **Keep private helpers private.** Extract a shared primitive when real callers need the same behavior to change together. Place it with the concept it serves. Avoid catch-all utility directories and re-export barrels.

If the responsibility itself changes, update both sides of the boundary and their tests. Never widen a header to excuse unrelated code, split a coherent file to meet a quota or pack statements onto one line.

## 4. Make ownership discoverable and checkable

- Put shared rules in the nearest common `AGENTS.md`, keeping every `AGENTS.md` stale-proof (no concrete filenames, symbol lists, counts or dependency inventories). At the root of each tree that splits into subdirectories (`crates/`, `ui/`, `ui/src/`, `ui/unit/` and `ui/test/`), open with `# <Family>` and one summary paragraph under 80 words explaining what belongs in a subdirectory, what stays at the root and where exceptions go; each flat reusable package such as `ui/look/` keeps one package-root `AGENTS.md`, while shared `fixtures/` and `helpers/` folders at a test root need none.
- Give each crate and each source or test area an `AGENTS.md` with its name and one paragraph under 80 words: what it owns, what it leaves to others and the constraint a newcomer might miss. In each Rust crate root, document its role, allowed dependencies and guarantees under `//! ## Invariants`.
- Mirror feature names across source and tests. Keep private fixtures with their tests. Put shared fixtures and genuinely cross-area scenarios at the relevant test root. Keep live diagnostics separate from automatic test discovery.
- Assign parallel workers disjoint areas including their tests. Reserve each shared file for one writer, especially startup, HTML, CSS and test helpers. Assign wire changes, generated types and decoders together.
- Check crate dependencies, including build, test and target-specific edges, with a structural test such as `cargo test -p build-xtask`. Check native imports, including dynamic imports, scope headers and local guidance in CI. Demonstrate that a forbidden edge fails. Review actual state writes and callers against the declarations.

## 5. Ship the protocol and assets together

- Generate TypeScript declarations from Rust or test both implementations against shared wire fixtures. Fail CI on drift. Validate incoming data at runtime before dispatch and handle message variants exhaustively.
- Translate typed operation errors into stable public codes and HTTP statuses or socket events. Keep credentials, private paths and internal diagnostics out of replies. Redact logs too.
- Build the SPA from `build.rs` when embedding it. Declare sources, workspace packages, manifests, lockfiles and build configuration with `cargo::rerun-if-changed`. Keep tests outside the watched sources. Gate the build if the server also ships without the UI.
- Stamp hashed asset names at build time when serving content-hashed bundles or chunks. Serve `index.html` only for known UI routes. Missing scripts and unknown API paths return 404. Use `Cache-Control: no-store` or `Cache-Control: no-cache` for reused local filenames, and **immutable** only for content-hashed assets.

## 6. Compose routes by policy

In axum, a layer applies to routes already registered. Give Save and Export separate deadlines before merging their routers. Apply browser checks after merging so they also cover the socket upgrade.

```rust
let api = workspace::routes::ordinary()
    .layer(default_timeout)
    .merge(workspace::routes::slow().layer(export_timeout))
    .merge(session::routes())
    .layer(browser_checks);

Router::new()
    .nest("/api", api)
    .merge(assets::routes())
    .with_state(state)
```

- Bind local apps to loopback. Other browser tabs can still reach them. Check `Host` against configured authorities, reject `Sec-Fetch-Site: cross-site` and require an allowed `Origin` on every browser WebSocket upgrade, even when fetch metadata is missing.
- Require `application/json` for JSON bodies. Bound body and frame sizes before decoding. Authenticate the caller before exposing state or accepting commands. Browser checks do not establish identity. Use the authentication library's password verifier.
- Cap caller-supplied timeouts at the route limit. Give the handshake and first stream event their own deadlines so a short request timeout cannot cut off a healthy stream.

## 7. Make Save recoverable

- Decode URL parameters once. axum's `Path` already does this. Apply the same checks to socket input. Resolve virtual paths under an authorized root, rejecting absolute filesystem paths and parent traversal. Check containment by component, including the existing parent of a new file. If directories can change during access, use operations anchored to an open directory that prevent alias escapes. Apply the same policy to development assets.
- Share one atomic replacement helper. Create a unique, owner-only temporary file beside the destination, write the contents, call `sync_data()` and atomically replace the destination. Clean up failed writes and only confirmed orphans. If promising survival across power loss, also meet the platform's directory durability requirements.
- Check the expected revision and replace under one write authority. A rename alone cannot prevent two writers from accepting the same revision. A safe retry reuses the original precondition. On conflict, show both versions.
- Distinguish "Queued", "Saving" and "Saved". After a lost reply, keep local edits and query the receipt or reopen a separate copy. Matching contents establish what is stored, not which request wrote it. Leave an uncertain outcome unconfirmed. Never mark later edits saved by an earlier reply.

## 8. Decide what survives disconnect

Give each operation an ID and an owner at admission. A socket can serve both kinds of work:

- **Connection-owned:** A folder search serves the current picker. Cancel it on dismissal or disconnect. Propagate cancellation through every pending wait, including upstream reads. A late result cannot populate a new picker.
- **Server-owned:** An admitted export or chat turn belongs to the server. Disconnect drops the subscription. Reattach by job ID and replay from the last committed cursor. Stop targets that exact job, subject to authorization. Stopping cannot undo effects already performed.

Keep provisional previews and progress out of durable cursors. Restore subscriptions before replay and catch up before accepting a decision. Match it to the exact outstanding request and consume it once. Reconnecting must never resubmit work, repeat a decision or restore an expired grant.

For server-sent events (SSE), wait for the first upstream event before returning success. An initial failure gets an HTTP error. Forward the first event, then report later failures as typed events. Use axum's SSE encoder. Record one terminal outcome per stream, separate from the job's outcome.

Leave provider parsing to the provider adapter. If implementing an OpenAI-compatible adapter, assemble complete SSE events before parsing JSON. Reads can split UTF-8 or contain several events. Accept both `reasoning_content` and `reasoning`. Ignore empty deltas. End reasoning on the first nonempty answer or tool call. Assemble calls by choice and call index, retain IDs, join name fragments without duplicating repeated full names, and accumulate arguments separately. Flush pending calls on `[DONE]`.

## 9. Bound waits, queues and shutdown

- Set deadlines on outbound calls and readiness probes. Keep liveness checks local. Isolate blocking work on bounded workers so Stop remains responsive.
- Give each subscriber a bounded queue. Release locks before network writes. On lag, replace stale state with a snapshot. For ordered events, replay the gap or report it and stop delivery. A slow window must not stall another.
- Sample progress at a fixed rate. For expensive catalogs, send a change notice and fetch the latest snapshot on demand. Stop UI-only work when the last subscriber leaves.
- Reconnect with jittered exponential backoff, a maximum delay and a total budget. Reset on useful progress, not a handshake or repeated replay. After exhaustion, offer explicit reconnect.
- On shutdown, stop admission, signal cancellation and drain tasks and pending writes to a deadline. Report unconfirmed saves. If clients can request shutdown, require explicit configuration and authorization and use the same path as process shutdown.

## 10. Verify the promises where they can fail

- **Operation tests:** Deny Save, fail replacement and drop a successful reply separately. Reopen the file each time. Race two saves from the same revision and assert one replacement.
- **Listener tests:** Start the real router on port 0 with temporary roots. Exercise HTTP and a typed socket client. Check browser policy, path containment, media types, deadlines and missing assets. Run the same asset cases against disk and embedded builds in CI.
- **Client tests:** In `unit/<area>/`, drive state, decoders and retry clocks in memory without building Rust. In `test/<area>/`, exercise the built app. Use a real webview for focus, layout and native behavior. Serialize runs that compete for OS focus. Keep fixtures and test switches out of production.
- **Recovery tests:** Disconnect during a search and a server-owned job. Check cancellation of the first and reattachment to the second without duplicate effects. Cancel one of two jobs, stall one subscriber and simulate a connection that never delivers useful work.
- **Stream tests:** Feed identical bytes whole and split inside UTF-8, event boundaries and tool arguments. Check initial failure, midstream failure, completion and disconnect. Assert identical decoded events across splits and one terminal outcome per stream.

On an existing app, [fix independent risks first](../exhibits/what-to-steal/compare-spa-crate-server-idioms.md#recommended-execution-order). Move code, its tests and its boundary checks together. A reviewer should be able to answer three questions: Who owns this decision? What survives failure? Which test proves it?
