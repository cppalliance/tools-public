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
  outcomes, arguments and predictions in `briefer.analysis.v2`.
  `record.md` is the writer's input.
- `assessment.json` links an institution's operating assessment to the
  packet, date and E numbers that determined the label. Markets skip
  this step. The model selects observations and Lua applies the rubric.
  `assessment.md` lists the test results and reproduces the original
  linked claims so a reader can check the classification.
- `review-input.md` is the draft sent to review. `brief.md` is the final
  report. Check its links and its conclusions against the packet.

In a draft, E2 links to the first page cited by statement two, E2b to
its second page. S numbers in the packet describe the source key. The
renderer publishes inline links and drops repeated URLs on one line.
A matching source key confirms provenance. Whether a source supports
the conclusion still requires reading the claim in context.
## Operating rubric

Use the current calendar year through the report date and the previous
two calendar years. Earlier evidence may establish a baseline. The
operating pass sees the dated packet without the proposed diagnoses,
writer's interpretation or the caller's preferred angle. Only Established,
Corroborated and Reported observations may support a test. A decision
that uses a Reported premise is provisional.

Apply the first matching rule.

1. **Terminal** requires cessation and separate evidence of dismantling,
   or sustained loss together with loss of both recovery skills and
   authority to act.
2. **Cargo Cult** requires direct evidence that the outward practice
   continues after the function or underlying skill disappeared.
3. **Abandoned** requires sustained loss and repeated failures from
   continuing the old routine under changed conditions.
4. **Degrading** requires stopped service or sustained net loss of core
   output or capacity. Look for two successive declines in the same
   measure, unreplaced capacity or repeated shortfalls impairing delivery.
5. **Functional** requires repeated delivery or use at scale and a separate
   change put into practice or evidence of renewal. Revenue or an appointment
   alone cannot qualify. Two articles about one event count once.
6. **Indeterminate** applies when none of these tests has sufficient support.

Assess who directs the work and whether successors have mastered it
independently. Healthy operations can coexist with an unresolved handoff.
A fall in output alone cannot identify its cause.

For repeatability, compare the packet ID first. Identical test inputs
produce the same result. The selection of observations by a model can
vary. Compare the grade, provisional flag and evidence IDs separately.
Fresh research can change all three.

## Recheck a saved result

Run the following command in the tests directory, with the path to a
dumped institution store. The check uses the actual Briefer decision
function offline. It compares packet identity, report date, evidence
levels, rating, provisional flag and the explanation. It cannot certify
whether the model selected the right observations.

```powershell
./recheck-assessment.ps1 -Runvil /path/to/runvil -Store /path/to/dump/store/0
```

If the initial operating result is Indeterminate, Briefer can recheck
up to three original draft links once against the local RAG index.
The standalone collector is unchanged. Only newly checked observations
enter the supplementary section. Diagnosis then uses the updated packet.
No new web searches are allowed during this recheck. Markets skip it.
