# The Briefer evaluation log

Starting revision `3f65b70`. The working prompt had 2,158 Lua lines in 3,571 lines
(60.4%). Each round records the decision under test and what changed. Keep this
log with the prompt. See [eval.md](eval.md) for the method and
[techniques.md](techniques.md) for reusable lessons.

The default live model for this series is `gemini/gemini-4-hydrogen` through Runvil.
The comparison starts with a quick brief on the Python Software Foundation asking
how maintainers earn responsibility. Fixed intake fields isolate planning from subject
selection. Controlled examples, offline assertions, fresh calls, and replays are
identified separately. Calls include retries. Token counts are provider-reported.
A dash means unmeasured. A single call has no earlier call of its own to reuse.
All tests are samples. Branch counts or syntax checks alone cannot establish accuracy.

## 01 · Plan

Route the caller's question to the right researchers and preserve the requested depth. Avoid multiplying it into new hypotheses before collecting evidence.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Tracks focused | 2 and 5 | 2 and 5 |
| Model calls | 1 | 1 |
| Searches | 0 | 0 |
| Output tokens | 1,265 | 431 |
| Input tokens | 1,548 | 1,243 |
| Cached input | N/A | N/A |
| Uncached input | 1,548 | 1,243 |
| Lua lines | 39 | 28 |

The first variant sent a public-source restriction to the writer. The second
separates limits from writing notes. The quick case kept its two tracks and avoided
adding theories. The deep comparison retained its source limit. The empty-guidance
fixture took the default path offline. The first fixture had placed its breakpoint
on a path the jump skipped. Moving the breakpoint to the jump destination fixed
the test. The next round will verify that scouts actually receive the limits.
