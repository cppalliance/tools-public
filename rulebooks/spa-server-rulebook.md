---
description: Organize, build and test one Rust crate that serves an embedded TypeScript SPA with axum.
---

# Rulebook: Serving a Single-Page App from One Rust Crate

Start with [one browser action](api-design-rulebook.md). A user clicks Save. Whether the browser sends `PUT /api/workspace/{name}` or a WebSocket command, it should show “Saved” only after the new contents replace the old file.

## 1. Organize the source by feature

The workspace feature can start in `src/workspace.rs`. When HTTP and storage details obscure the operations, split the file while keeping entry points such as `workspace::save`. For example:

```text
src/
  main.rs            Load configuration and report startup errors.
  app.rs             Build shared services and assemble the router.
  serve.rs           Run the listener, background tasks and shutdown.
  assets.rs          Serve the SPA and its assets.
  protocol.rs        Define browser messages, error codes and conversions.
  session.rs         Register stream routes and run the WebSocket loop.
  workspace/
    mod.rs           Authorize and run Save and Export.
    routes.rs        Register workspace URLs and handle HTTP requests.
    store.rs         Read and replace workspace files.
```

- Build `AppState` once in `app.rs`. Give each operation the services it uses. Keep independent services off the same lock so a slow export can't block chat.
- Have the HTTP handler and socket loop decode and validate the name and contents. Both pass them to `workspace::save` with the user identity from the authenticated request or session, then translate the result into a reply.
- Check permission inside `workspace::save` before calling the store. Keep axum and WebSocket types out of the operation so every caller gets the same checks, including tests that call it directly.
- Keep lasting state with the feature. For example, if users can edit earlier chat turns, store each turn's `parent_id` and the active branch's last message in the chat store. Reconnecting can then restore the selected conversation.

## 2. Compose routes by policy

Each feature registers its own paths and handlers. In `src/workspace/routes.rs`, have `ordinary()` register `put(save)` at `/workspace/{name}` and `slow()` register `get(export)` at `/workspace/{name}/export`. Each group returns a `Router<AppState>` that still needs its state. In `app.rs`, combine the routers, mount the API once and supply the state:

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

- axum applies a layer to routes already registered. Apply each group's `TimeoutLayer` before merging, for example 30 seconds for Save and five minutes for Export. Give WebSocket upgrades and the first server-sent event (SSE) their own deadlines so the streams can stay open.
- If callers can request a timeout through a header or `timeout_ms`, use one extractor to cap it at the route's limit.
- Apply `browser_checks` after merging so every API route is covered. Other browser tabs can reach localhost. Check the requested host against the configured hosts and reject `Sec-Fetch-Site: cross-site`.
- Require `application/json` on methods that accept JSON bodies. Before every browser WebSocket upgrade, require an explicitly allowed `Origin` even when the browser omits fetch metadata.
- Use the authentication library's password verifier. Comparing password strings directly can reveal information through timing.

## 3. Protect user files and make failed saves recoverable

- Decode URL parameters once. axum's `Path` already does this. Apply the same name checks to the decoded value and to names supplied directly over the socket.
- Reject absolute paths and `..` components. Canonicalize the root and target and check containment by path component. For a new file, check its existing parent. Apply the same restrictions to assets served from disk in development.
- Share one atomic replacement helper across workspace and settings saves. Create a unique, owner-only temporary file beside the destination, write all the contents, call `sync_data()`, then rename it over the destination. A crash during the write leaves the original intact.
- On failure before replacement, remove the temporary file. The user can reopen the previous version and retry after correcting the cause. At startup, remove only confirmed orphans from this helper.
- After a lost reply, keep the user's edits and reopen a separate copy. If it matches the submitted contents, mark that version saved. Otherwise leave the result unconfirmed. The first write may still be running or someone else may have edited the file.
- For automatic retries, send the same expected revision with both attempts. Check the revision and replace the file in one atomic operation so only one attempt can advance the revision. On a conflict, show the user both versions to reconcile.

## 4. Ship the protocol and SPA together

- Return typed errors from operations. Map them to stable public codes and HTTP statuses or socket replies in the transport layer. Log internal details on the server and redact 5xx responses. Send notifications from the operation so formatting a reply twice can't send them twice.
- Generate TypeScript messages, error tables and any translation templates from the Rust protocol types. Run a `generate-types` binary in CI and fail on a diff so a Rust change can't silently leave the UI behind.
- Run the frontend build from `build.rs`. Declare source files, manifests, lockfiles and build configuration with `cargo:rerun-if-changed`. Gate the build with a Cargo feature if the crate also ships without the UI.
- Make asset substitutions at build time and embed the result with `rust-embed`. Share one `index.html` handler across explicit UI routes. A missing script or unknown API path should return 404 instead of HTML.
- For a local windowed SPA that reuses filenames across builds, send `Cache-Control: no-store`. Otherwise an old script can talk to a newly installed server.

## 5. Bound background work, reconnects and shutdown

- Set explicit deadlines on outbound gateway calls. Bound each readiness probe to finish before its caller times out. Keep liveness checks local so an upstream outage doesn't make a healthy process look dead.
- Model connection states with one enum. Reject duplicate connections and update UI totals in the same transition function so counts stay in sync.
- Reconnect with jittered exponential backoff. Cap each delay and stop when the total delay budget runs out. Reset only on useful work, such as a delivered token or successful completion. A gateway can accept connections and immediately drop them.
- If inference or downloads delay requests, isolate them on bounded workers. For model downloads, verify a pinned digest before reusing or caching the file by digest.
- Signal all background tasks with a shared `CancellationToken`. Drain pending work and wait for tasks to finish up to a shutdown deadline. If batching writes per profile, distinguish “Queued” from “Saved” until replacement succeeds.
- If the UI can stop the server, require an explicit configuration switch and authorize the operation. Use the same shutdown path as a process signal.

## 6. Publish updates without waiting for slow clients

- Give each subscriber a bounded queue. Send to the network outside the broadcast loop and release shared locks before waiting. When pruning closed subscriptions, remove just those registrations so concurrent signups survive.
- Handle `RecvError::Lagged` on every receiver. Fetch a fresh snapshot for replaceable state. For an ordered stream, report the gap and stop rather than silently losing tokens.
- When menu or catalog snapshots are expensive to push, send a change notice and let the browser fetch the latest snapshot. If batching bursts, cap both the wait and the buffer per subscriber.
- Have producers increment atomic progress counters. Use one fixed-rate sampler to publish updates so the message rate stays predictable even during a fast download.
- Stop preparing UI events and UI-only heartbeats when the last listener leaves. Keep operational checks running independently.

## 7. Own each stream from the first event to disconnect

- Track requests by a unique ID on each WebSocket. Use a sequence or UUID because timestamps can collide. A cancel frame stops only the named request. A disconnect stops every request on that socket.
- Use a drop guard to cancel upstream work. At every pipeline stage, wait for relay closure alongside the work so a dropped consumer stops a pending request promptly. If using heartbeats, count missed replies and end the session when the reader, writer or heartbeat task fails.
- Wait for the first upstream event before sending an SSE success response. Return an HTTP error for an initial failure. On success, forward that first event. Report later failures as typed error events so the browser can distinguish them from generated text.
- Use axum's SSE encoder for framing. When protocols share a relay loop, implement it once as a Rust `Stream` with callbacks for session-specific work. Move through `Running`, `SendingDone` and `Done` so the completion marker goes out once before close.
- Record one terminal outcome per stream: `Completed`, `Error` or `ClientDisconnected`. Record a disconnect in `Drop` only for an unfinished response. Measure time to first token and gaps between tokens using token events only.

## 8. Decode OpenAI-compatible chat streams

- Assemble complete SSE events before parsing JSON. A network read can split a UTF-8 character or contain several events.
- Accept `delta.reasoning_content` and `delta.reasoning`. Ignore empty text fragments before changing state. A role announcement with `content: ""` can arrive during reasoning.
- Close an open reasoning block on the first nonempty content fragment or the first tool call. A model can call a tool without producing any intervening text.
- Track each call by index within its choice and retain its ID across fragments. Append function name fragments, but keep one copy when a provider repeats the full name.
- Accumulate arguments separately for each call. Use `"{}"` for an empty argument string and flush pending calls on `[DONE]`.

## 9. Test operations and the running server

- Test operations in the crate with mocked services. Deny permission and force a replacement failure in separate tests. Reopen the file after each and verify the old contents survive. Drop a successful reply and verify the new contents survive. If Save retries automatically, race two attempts from one revision and assert one replacement.
- Share a `TestApp::spawn()` fixture that starts the real router on port 0 with temporary roots and controllable services. Save through HTTP and a typed WebSocket client. Let Export run past Save's deadline while the progress feed stays open.
- Exercise cross-site rejection, JSON media types, WebSocket origins and path containment through the router. In CI, run the same asset cases against disk and embedded files. The `debug-embed` feature of `rust-embed` lets a debug test exercise embedded assets.
- Feed the decoder the same input whole and split at random byte offsets, including inside UTF-8 characters. Assert identical events for both reasoning fields, empty deltas, direct tool calls, fragmented and repeated names, empty arguments and a trailing call.
- Exercise initial and midstream errors, completion and disconnect. Check the HTTP status or typed event and exactly one terminal outcome. Cancel one chat on a shared socket and verify its upstream work stops while the other chat continues.
- Simulate a gateway that connects but delivers nothing. Check that delays grow until the budget runs out and useful work resets them. Force one subscriber to lag and verify the others keep receiving updates.

## 10. Keep the crate maintainable as it grows

- Enforce a size limit for handwritten source files in CI. Cap each oversized file at its current size and lower that exception as you split it. Apply the limit to new files too, so extracting handlers can't just move the problem into `application.rs`.
- Share a mechanism when its copies must change together. If status, menu and catalog subscriptions repeat the same logic, extract a typed publisher. Give periodic jobs a common scheduler when they repeat the same timing and shutdown loop.
- Return configuration errors to `main.rs` with the setting that failed. If startup is slow, time each initialization phase separately.
- Express valid states in types and match them exhaustively. If one module relies on another to rule out a state, test that contract. An `unreachable!` in the caller turns a broken assumption into a runtime panic.
- Keep demo data and test switches out of the production path. Supply fixtures and a controllable clock from the test harness so tests exercise the real reconnect logic.
- On an existing server, [fix the independent risks first](../exhibits/what-to-steal/compare-spa-crate-server-idioms.md#recommended-execution-order): browser checks, file safety, deadlines, decoding and retries. Move protocol generation and relay tests with the code they cover so each part moves once.
