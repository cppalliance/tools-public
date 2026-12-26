# Briefer evidence checks

Run `./collect-evidence.ps1 -Runvil /path/to/runvil` and
`./briefer-retrieval.ps1 -Runvil /path/to/runvil` with PowerShell 7.2
and a Runvil build with the Web, RAG, lexical, std and URL packs.

The first test exercises the eight assignments, search and fetch limits,
full-page storage, passage selection, status rendering and bounded repair.
The second checks the entire copied Research, Write, Verify and Lib span
against [CollectEvidence.md](../CollectEvidence.md), including the code.
It builds a frozen packet, then checks document isolation, five statuses,
system instructions by stage, diagnostic count and final Markdown.
It checks that Disputed or Unknown statements alone cannot decide a
test and that links resolve to the right page for each observation. Neither test calls
a live model or search service.

Production collection uses the standalone collector's lexical index.
The old retrieval argument remains accepted for callers. The fixture also
tests the RAG pack's hybrid lookup directly. This expects the local ONNX
Runtime and BGE-small-en-v1.5 int8 cache. Pass `-LexicalOnly` to omit
that additional native check.

## Inspect a run

Use the Runvil CLI's `--dump-store` with a directory outside version
control. Under `store/0`, compare the following files.

- `raw.md` contains the scout results. `evidence-draft.md` preserves
  the unreviewed evidence draft before the report writer uses `draft.md`.
- `dossier.md` contains inline links with status titles. `status.md`
  shows the corresponding labels in the text.
- `evidence.md` numbers claims and keys. `evidence.json` carries the
  same claims, levels and URLs with the intake plan and proposed domain
  questions. The new packet schema is `briefer.evidence.v2`.
- `context.md` adds classification. `analysis.json` preserves the tests,
  outcomes, arguments and predictions in `briefer.analysis.v2`. `record.md` is the writer's input.
- `assessment.json` links an institution's operating assessment to the
  packet, date and E numbers that determined the label. Markets skip
  this step. The model selects observations and Lua applies the rubric.
- `review-input.md` is the draft sent to review. `brief.md` is the final
  report. Check its links and its conclusions against the packet.

In a draft, E2 links to the first page cited by statement two, E2b to
its second page. S numbers in the packet describe the source key. The
renderer publishes inline links and drops repeated URLs on one line.
A matching source key confirms provenance. Whether a source supports
the conclusion still requires reading the claim in context.