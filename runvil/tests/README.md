# Briefer evidence checks

Run `./briefer-retrieval.ps1 -Runvil /path/to/runvil` with PowerShell 7.2 or later and an Agent that includes the RAG Pack. The test splices the real `/Lib` from [Briefer](../briefer.md) into a small offline prompt. It compares the original lexical selection with `{"retrieval":"hybrid"}` over identical, invented Web Pack responses. No live research, language model or credentials are needed.

Hybrid mode expects a local ONNX Runtime and the verified BGE-small-en-v1.5 int8 cache. Agent accepts `RUNVIL_ONNX_RUNTIME` and `RUNVIL_EMBEDDINGS_DIR` for alternate absolute paths. Use `-LexicalOnly` to test without native assets.

## Results on Windows x64

- Two concurrent tracks fetched the same final URL. Each received only its own dated amount. The 2025 correction retained the negation and the distinction between two similarly named firms.
- Only hybrid found “Directors alone can dismiss CEOs” for “Who may replace an executive?” after 3,600 characters on a different topic. The answer fell outside the first 1,900 characters.
- The editor could discover both tracks without gaining permission to cite them. After a new fetch superseded the directors' power, hybrid still returned a passage for the old claim. That passage said investors now elect officers. A hit can contradict the proposed fact. The verification and audit decisions remain necessary.
- Search excerpts stayed snippets. Redirects kept final-URL attribution, missing pages contributed no evidence and the long Unicode page stayed within 1,900 characters in both modes.
- Replaying the recorded hybrid fixture after pointing both paths to absent files returned the same result.

This small control covers passage selection and provenance. It does not establish accuracy on live sources or justify switching all briefs to hybrid retrieval.
