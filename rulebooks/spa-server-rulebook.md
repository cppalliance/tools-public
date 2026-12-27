---
description: Design, build, and test a single Rust crate that serves an embedded TypeScript SPA with axum.
---

# Rulebook: Serving a Single-Page App from One Rust Crate

## 1. Start with the browser action

- Apply the [API design rulebook](api-design-rulebook.md) to one user action at a time. For example, trace Save from the browser request through file replacement to the response. State what the user can reopen after a failure and when retrying is safe.
- Keep HTTP and WebSocket handlers thin. Decode and validate input, call the application operation, then translate its result into the wire format. Enforce authorization in the operation so every entry point applies the same policy.
- Group operations by feature. Separate persistence, wire conversion and session handling. Set a size limit for growing modules and lower it as you split them, so moving handlers into one application module doesn't just move the problem.
- Generate TypeScript messages and error codes from the Rust protocol types. Regenerate them in CI and fail on a diff. Handwritten copies can drift even when each change looks correct in isolation.
- Log internal errors on the server and redact details from 5xx responses. Keep notifications and other side effects out of response formatting.

## 2. Protect the local API and user files

- Reject `Sec-Fetch-Site: cross-site` across the API router and require `application/json` on routes that accept JSON bodies. Other pages open in the user's browser can send requests to localhost.
- Check `Origin` against an explicit allowlist before every browser WebSocket upgrade. Older browsers can omit fetch metadata on upgrades.
- Decode URL path parameters once, accounting for decoding the router already performs. Reject absolute paths and parent traversal, then canonicalize the target and check that it stays under the configured root. For a new file, check the existing parent before creating it.
- Apply the same path restrictions to assets served from disk in development as to embedded assets in release builds.
- Use one atomic replacement helper for all workspace and settings saves. Create a unique temporary file beside the destination with owner-only permissions, write the complete contents, call `sync_data()`, then rename it over the destination. Writing directly to the destination can leave the user's file truncated after a crash.
- Report success only after replacement. On failure before replacement, leave the original intact and remove the temporary file. At startup, sweep only orphaned files created by the helper.

## 3. Bound waits and reconnects

- Give ordinary HTTP routes a default `TimeoutLayer`. Group long operations under a longer deadline and exempt open WebSocket and server-sent event (SSE) streams from the ordinary request deadline. Cap any client-supplied timeout on the server.
- Set explicit deadlines on outbound gateway calls. Bound each readiness probe to finish before its caller times out. Keep liveness checks independent of upstream services.
- Retry connections with jittered exponential backoff, a maximum delay and a total delay budget. Stop when the budget runs out. Reset the delay only after a delivered token or successful completion, so a gateway that connects and immediately drops keeps backing off.
- If several flags track connection state, replace them with one enum. Reject duplicate connections and update UI totals in the same transition function so the counts stay in sync.
- Signal shutdown to background tasks with a shared `CancellationToken`. Wait for them to finish up to a deadline instead of sleeping for a fixed interval.

## 4. Define how streams start and end

- Wait for the first upstream event before committing an SSE success response. If that event is an error, return the appropriate HTTP error. Once streaming starts, send a typed error event so the UI can distinguish failure from generated text.
- Use the framework's SSE encoder. Handwritten framing can silently put the wrong value in a field such as `id:`.
- When protocols share a relay loop, implement it once as a Rust `Stream` with callbacks for session-specific work. Make the final send explicit with `Running`, `SendingDone` and `Done` states so the completion marker goes out once before close.
- On a shared WebSocket, cancel only the identified request on a cancel frame. On disconnect, drop all requests owned by that socket. Use a drop guard and check for relay closure at each upstream stage so work stops when its consumer disappears.
- Record exactly one outcome per stream: `Completed`, `Error` or `ClientDisconnected`. Record a disconnect in `Drop` only if the stream hasn't already ended. Measure time to first token and gaps between tokens using token events only.

## 5. Decode OpenAI-compatible streams

- Accept both `delta.reasoning_content` and `delta.reasoning`. Ignore empty text fragments before changing state, since a role announcement can include `content: ""`.
- Close an open reasoning block on the first nonempty content fragment or the first tool call. A model can go straight from reasoning to a tool call.
- Track each tool call by index and retain its ID across fragments. Append name fragments, but keep only one copy when the provider repeats the full function name on each update.
- Accumulate argument fragments per call. Use `"{}"` for an empty argument string and flush the last pending call on `[DONE]`.

## 6. Keep slow clients from delaying other clients

- Bound each subscriber's queue and any debounce buffer. Keep slow sends out of the broadcast loop so one stalled browser can't delay every subscriber.
- Handle `RecvError::Lagged` on every broadcast receiver. When pruning disconnected subscribers, remove only those subscribers so a concurrent registration survives.
- Have producers update atomic progress counters. Use one fixed-rate sampler to publish progress instead of sending a WebSocket message for every increment.
- Skip formatting and publishing UI events when the last listener disconnects. Gate only work done for subscribers, keeping readiness probes and other operational checks independent.

## 7. Build and serve the SPA

- Run the frontend build from `build.rs` and declare its inputs with `cargo:rerun-if-changed`. Gate the build with a Cargo feature when the crate also ships without the UI.
- Embed the built assets with `rust-embed`. Share one handler for routes that serve `index.html` and perform asset substitutions at build time instead of rewriting every response.
- When a local windowed SPA reuses unhashed filenames across builds, keep those assets out of persistent browser caches.

## 8. Test what the browser can observe

- Test application operations in the crate with mocked services. Exercise authorization and failed saves directly, then reopen the file to verify that a failed replacement preserved its prior contents.
- Share a `TestApp::spawn()` fixture that starts the real router on port 0 with temporary workspace roots. Use a typed WebSocket client and exercise both disk-served and embedded assets.
- Test cross-site rejection, JSON media types, WebSocket origins and path containment through the router. Run the same asset path cases in development and release modes.
- Feed the same SSE input to the decoder whole and split at random byte offsets, including inside UTF-8 characters. Assert identical events for both reasoning fields, empty fragments, direct tool calls, repeated and fragmented names, empty arguments and a final call before `[DONE]`.
- Exercise an error before the first token, an error after partial output, normal completion and a dropped client. Assert the HTTP status or stream event and exactly one terminal outcome. On a shared socket, cancel one chat and verify the other continues.
- Simulate a gateway that repeatedly connects without delivering a token. Verify that delays escalate until the budget runs out and that useful work resets the backoff. Force one subscriber to lag and verify that the others keep receiving updates.
