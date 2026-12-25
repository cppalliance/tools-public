# Briefer evidence checks

Run `./briefer-retrieval.ps1 -Runvil /path/to/runvil` with PowerShell 7.2 or later and an Agent that includes the RAG Pack. The test embeds the current [Briefer](../briefer.md) library and the editor and verifier callbacks in a small offline prompt. It checks the shared hybrid index (the default) and the explicit `{"retrieval":"lexical"}` mode on identical, invented Web responses. No live research, language model or credentials are needed.

Hybrid mode expects a local ONNX Runtime and the verified BGE-small-en-v1.5 int8 cache. Agent accepts `RUNVIL_ONNX_RUNTIME` and `RUNVIL_EMBEDDINGS_DIR` for alternate absolute paths. Use `-LexicalOnly` to test without native assets.

## Results on Windows x64

- Two concurrent tracks fetched the same final URL. Each received only its own dated amount. The 2025 correction retained the negation and the distinction between two similarly named firms.
- Only hybrid found “Directors alone can dismiss CEOs” for “Who may replace an executive?” after 3,600 characters on a different topic. The answer fell outside the first 1,900 characters.
- A Scout retained an exact quote with Unicode offsets and surrounding text. Blank, fabricated, oversized and wrong-document quotes failed. Search snippets stayed separate.
- The editor had to read the cache before Web access. A repeated query returned no duplicate chunks. The editor registered a cached observation only with an exact quote. Its source, document ID and surrounding passage came from the selected hit.
- The verifier selected the cited version of a shared URL without a fresh fetch, even when the query wording favored the other version.
- After a new fetch superseded the directors' power, hybrid still returned a passage for the old claim. That passage said investors now elect officers. A hit can contradict the proposed fact. The verification and audit decisions remain necessary.
- Search excerpts stayed snippets. Redirects kept final-URL attribution, missing pages contributed no evidence and the long Unicode page stayed within 1,900 characters in both modes.
- Replaying the recorded hybrid fixture after pointing both paths to absent files returned the same result.

These checks cover source handling and passage selection. Model judgments and savings on live sources require separate measurements.
