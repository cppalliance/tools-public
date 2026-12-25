# Briefer evidence checks

Run `./briefer-retrieval.ps1 -Runvil /path/to/runvil` in PowerShell 7.2
or later. The fixture loads the current [Briefer](../briefer.md) library
verbatim. It uses invented page responses and no remote services. The
default run tests hybrid and lexical retrieval. Pass `-LexicalOnly` to
run without local embedding assets.

Hybrid mode expects the local ONNX Runtime and verified BGE-small-en-v1.5
int8 cache. Agent accepts `RUNVIL_ONNX_RUNTIME` and
`RUNVIL_EMBEDDINGS_DIR` for alternate absolute paths.

## Scope

- Two concurrent workers index different versions of one URL. A query
  restricted to the cited document must retrieve the matching version.
- Rejected fetches, empty pages and absent or oversized quotes cannot
  become evidence. Only a fetched page or a cached passage can be cited.
- Character offsets survive Unicode and a passage beginning several
  thousand characters into a document. Hybrid retrieval also tests a
  paraphrase of the relevant sentence.
- A narrowed observation keeps the original document, quote and source.
  Check that the audit entry is unchanged and unchecked claims stay out.
- The supported index contains only accepted entries. The renderer
  rejects unknown citation IDs and supplied links, keeps adjacent
  references separate and emits one definition per cited observation.

These checks do not measure interpretation. For a live run, inspect
`audit.json` for the original entries and review decisions,
`gaps.json` for questions raised during collection and checking,
`evidence.json` for accepted entries and source coordinates, and
`evidence.md` for the numbered record seen by the writer. Compare
`draft.md` with `brief.md` against the original passages. A question
in the gap log may have been resolved by the follow-up.

See [the numbered trials](../trace.md) for the separate live evaluations.

## Check a completed live journal

Run `python tests/briefer-audit.py PATH_TO_JOURNAL --runvil PATH_TO_RUNVIL`
from the Runvil directory. The default run ID is 1. Pass `--run N` to
select another completed brief. This offline check reads the local
journal, including source text. It verifies the original quote coordinates,
same-document retrieval, approved repairs, the supported index and the
mapping from citations to source URLs. It prints counts only. A correct
mapping does not establish that a sentence follows from its source.
