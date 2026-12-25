# One-paragraph evidence check

This fixture contains deliberate errors. The four excerpts come from
[Wikipedia contributors, Bloomberg L.P., revision 1392762531](https://en.wikipedia.org/w/index.php?oldid=1392762531)
under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
The earlier DOM extraction removed markup. The quoted text is compared
with these frozen excerpts. No independent source checks are implied.

Run the offline regression test from this directory with Python 3.10+
and the path to the Runvil executable.

```powershell
python -B test_ledger.py (Get-Command runvil).Source
```

The following PowerShell example repeats the implicit tense test from
173–174. Only Mark.md and the input go to Runvil. Score the result
locally afterward. The Markdown preview is written next to the JSON.

```powershell
$case = Get-Content -Raw input.json | ConvertFrom-Json
$case.draft = $case.draft.Replace("currently employs", "employs")
$out = Join-Path ([IO.Path]::GetTempPath()) ("mark-" + [guid]::NewGuid() + ".json")
runvil run Mark.md --model gemini/gemini-4-carbon --input ($case | ConvertTo-Json -Compress) --output $out
python -X utf8 score.py $out
```

For the corrected control set `$case.draft = (Get-Content -Raw clean.json | ConvertFrom-Json).draft`
before calling Runvil. For the original test leave the draft unchanged.
The initial prompt in 169–172 omitted the paragraph starting with
“Check each verb”. Trial 169 also lacked the heading of excerpt 3.
Use `--no-heading` when scoring that result.

The ledger advances in document order and records inclusive byte positions.
The independent scorer checks those positions against the input. It checks
the entire keyed phrase, so a partially flagged phrase needs manual review.
See [the trial log](../../trace.md) for the example in 171. An unmarked
suffix remains in `unchecked` when the model stops early.
