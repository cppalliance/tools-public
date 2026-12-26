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

## 02 · Research and Scout

Collect attributable facts across all eight tracks. Reduce repeated context, speculative leads, and wasted lookups. Check which source and writing constraints each scout sees.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Categories with notes | 7/7 | 7/7 |
| Model calls | 51 | 26 |
| Searches | 26 | 16 |
| Output tokens | 70,110 | 36,661 |
| Input tokens | 829,626 | 88,477 |
| Cached input | 579,142 (69.8%) | 24,394 (27.6%) |
| Uncached input | 250,484 | 64,083 |
| Lua lines | 78 | 47 |

One live quick case per column. Scouts submit a single typed list with observed
URLs. The first revision used 34 calls and 24 searches. The tighter quick budget
kept all eight tracks and cut page fetches from 40 to eight. All eight rendered
system messages matched. The user messages contained source limits and excluded
the writing preference. The lighter run yielded 40 observations from 28 URLs,
including triage, promotion and mentoring. Coverage of seven categories does not
establish equal recall. Normal and deep modes retain their larger search budgets.

## 03 · Evidence

Reconcile the whole record once. Keep sources attached without asking a model to retype URLs or imposing a word quota on a fact.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Retained bullets | 49 | 48 |
| Model calls | 35 | 3 |
| Searches | 19 | 2 |
| Output tokens | 122,437 | 20,499 |
| Input tokens | 561,191 | 41,255 |
| Cached input | 297,194 (53.0%) | 21,800 (52.8%) |
| Uncached input | 263,997 | 19,455 |
| Lua lines | 468 | 86 |

The previous pipeline converted structured facts to text, parsed them back,
then asked separate editors to reconcile overlaps. One editor now cites numbered
observations and can add verified supplements. Lua restores URLs, assigns contiguous
IDs and keeps only cited sources. The 48 bullets used only observed URLs. The old
and new scouts gathered different live observations, so the count is a coverage
check, not a precision score. This round used the 60-observation run. The line
counts include Classify, which was unchanged. The calls exclude Classify.

## 04 · Classify

Keep market form and operating mechanism distinct. Allow missing evidence and keep the shared dossier small.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Unit classified | One service | Whole subject |
| Model calls | 1 | 1 |
| Searches | 0 | 0 |
| Output tokens | 2,034 | 3,229 |
| Input tokens | 4,848 | 4,869 |
| Cached input | N/A | N/A |
| Uncached input | 4,848 | 4,869 |
| Lua lines | 19 | 16 |

The first revision called the subject a two-sided platform because one service
connects publishers and users. On the same 37 facts, asking which service drives
the main output yielded direct provision and explained the exception. A logo
change alone produced two unknowns. Both decisions are interpretations. The
extra reasoning is worth keeping here. Also simplified evidence assembly and
sorted URL keys for stable input.

## 05 · Evaluate and Challenge

Reduce repeated readings of the same evidence. Test whether the reviewer can separate a supported finding, partial success and an unanswered question.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Succession supported? | Claimed yes | Unresolved |
| Model calls | 8 | 2 |
| Searches | 0 | 0 |
| Output tokens | 10,156 | 13,080 |
| Input tokens | 12,425 | 3,677 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 12,425 | 3,677 |
| Lua lines | 112 | 86 |

Six fixed tests used five workshop observations. The first batch repeated
the old false positive. Apprentices ran repairs, yet the founder stayed in
office. Asking for every essential part of the test corrected succession both
with and without Principles. Both kept the lease and supply exposures. With
Principles, the model still inferred a healthy pipeline without three-year
retention data. Without them it abstained, at 18,351 output tokens. Keep the
framework and revisit the test wording. The two-call version used more output
than the baseline, largely reasoning. The table charges the shared ID check
here. A missing or duplicate decision cannot silently shift the batch.

## 06 · Diagnosis and domain tests

Run every core question. Discover additional rules independently, keep their sources intact and check that each result comes back to its own question.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Ordered decisions | — | 50/50 |
| Model calls | — | 19 |
| Searches | — | 5 |
| Output tokens | — | 188,214 |
| Input tokens | — | 130,815 |
| Cached input | — | 27,276 (20.9%) |
| Uncached input | — | 103,539 |
| Lua lines | 151 | 96 |

The core and literature branches share a subject. Discovery sees the index,
without the evidence or preliminary verdict. The first run exposed a write to
read-only arguments. Copying the selected proposals fixed it. The replay used
13 recorded and six fresh calls. All 45 core tests and five admitted additions
returned in order, all references were in range and all five source URLs were
retained. Nine findings survived. Reasoning alone used 174,126 output tokens.
This measures the whole diagnosis, including round 05. Lua excludes round 05.

## 07 · Retention and applicability

Resolve the false healthy result from round 05. Distinguish an unobserved prerequisite from one that the record rules out.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Unsupported healthy results | 1 | 0 |
| Model calls | 2 | 2 |
| Searches | 0 | 0 |
| Output tokens | 13,080 | 9,043 |
| Input tokens | 3,677 | 3,692 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 3,677 | 3,692 |
| Lua lines | 70 | 70 |

The same workshop observations now leave both retention and succession
open. The two supported exposures still survived. The remaining two cases moved
from inapplicable to insufficient evidence. One paired run cannot establish
a lasting token reduction.

## 08 · Direction

Distinguish a dated comparison from a single exposure and share a small lookup budget across the findings.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Findings considered | — | 9 |
| Model calls | — | 2 |
| Searches | — | 2 |
| Output tokens | — | 17,992 |
| Input tokens | — | 21,286 |
| Cached input | — | 6,856 (32.2%) |
| Uncached input | — | 14,430 |
| Lua lines | 55 | 29 |

Two live searches served nine findings. A separate one-call fixture with
no searches identified rising completions per employee from 2023 to 2025.
The lease with a single date stayed unknown. Unknowns have no direction
field so the report cannot mistake them for evidence of stability.

## 09 · Compounds

Keep causal interactions and discard co-occurrence. Check support and confidence without generating a pairwise overlap report.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Loops on the rent fixture | — | 1 |
| Model calls | — | 2 |
| Searches | — | 0 |
| Output tokens | — | 1,486 |
| Input tokens | — | 1,247 |
| Cached input | — | 0 (0.0%) |
| Uncached input | — | 1,247 |
| Lua lines | 218 | 61 |

An unrelated lease exposure and productivity gain produced no loop.
On a separate fixture, higher rent depleted relocation funds, preventing a
move and triggering the next rent increase. Both source IDs survived. A
high rating could rise only to the weaker constituent's medium. A first
test harness omitted the confidence guide. Restoring it let the reviewer run.

## 10 · Dark Influence

Separate benefit, power and opportunity. Test whether a beneficiary without leverage falls out, and withhold unsupported claims of intent.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Retained with / without leverage | — | 1 / 0 |
| Model calls | — | 2 |
| Searches | — | 0 |
| Output tokens | — | 1,944 |
| Input tokens | — | 1,720 |
| Cached input | — | 0 (0.0%) |
| Uncached input | — | 1,720 |
| Lua lines | 190 | 90 |

Both tests used supplied records with lookups disabled in the fixture.
The rent recipient with a documented quarterly right of refusal passed
independent review. When the record instead excluded any control over the
terms, no actor was retained in one call. The table measures the positive
case, including shared web code. The live prompt permits four searches and
two fetches across all leads.

## 11 · Synthesis

Keep refuted and withdrawn claims out of the evidence for health. Check an inconclusive institution, a positive case and a market with no institutional label.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Boundary cases passed | — | 3/3 |
| Model calls | — | 1 |
| Searches | — | 0 |
| Output tokens | — | 1,980 |
| Input tokens | — | 1,141 |
| Cached input | — | N/A |
| Uncached input | — | 1,141 |
| Lua lines | 225 | 41 |

A refutation plus a withdrawn claim left the institution Indeterminate.
No predictions were invented. Observed transfers of authority and craft
alongside rising output and reserves yielded Functional. The market case
omitted prognosis entirely. Each took one call. Tokens above describe the
sparse case. Coverage now supplies positive checks, counterevidence and named
gaps, with the source record available to check them. The writer and review
still need to adopt the new structure.

## 12 · Principles and integration

Remove the presumption of decline from the shared framework. Exercise a fresh request through the full research and diagnosis path.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Decisions retained | 6 reference | 6/6 |
| Model calls | 2 | 2 |
| Searches | 0 | 0 |
| Output tokens | 9,043 | 11,166 |
| Input tokens | 3,692 | 3,294 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 3,692 | 3,294 |
| Lua lines | 70 | 73 |

The shorter Principles kept all six decisions, with 398 fewer input
tokens and more reasoning in this sample. The introduction and diagram
now follow the actual branches. A fresh quick run started with just the
caller request. Its research prefix will be used for the integrated check.

## 13 · Forecasts and evidence intervals

Revisit synthesis after a real packet produced unsupported financial cutoffs and a claim of repeated losses.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Unsupported extended trend | Yes | No |
| Model calls | 1 | 1 |
| Searches | 0 | 0 |
| Output tokens | 5,213 | 8,384 |
| Input tokens | 10,119 | 7,266 |
| Cached input | N/A | N/A |
| Uncached input | 10,119 | 7,266 |
| Lua lines | 32 | 40 |

The first forecast invented financial cutoffs. Even after splitting
predictions into clauses and asking for a dated comparison, the model called
one year's observed drawdown a multiyear financial trend. Repeated diagnoses
had carried the same claim forward. Holding the record fixed, I replaced the
repeated assertions with the question, evidence IDs, confidence, alternatives
and new observations. The next verdict was Indeterminate and named the
missing post-2024 comparison. It still answered the maintainer question.
The table compares these last two calls. It cost more reasoning to abstain.
A forecast remains a conditional inference, never a sourced fact.

## 14 · Brief and source references

Give the caller’s question more space in quick mode. Make citations selectable by ID and keep the draft separate from fixed metadata.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Draft words | 1426 | 455 |
| Model calls | 1 | 1 |
| Searches | 0 | 0 |
| Output tokens | 18,222 | 14,634 |
| Input tokens | 9,578 | 9,353 |
| Cached input | N/A | N/A |
| Uncached input | 9,578 | 9,353 |
| Lua lines | 46 | 49 |

The first draft put code spans around the link example and ran to
1,426 words despite a concise request. The second used direct reference
links and covered all seven selected headings in 455 words, including
the mentoring process. Both used the same evidence. Synthesis changed too,
so these are observed costs, not an isolated length experiment. The writer
now spends more Lua lines to pass the headings and source keys to review.

## 15 · Review and audit

Replace fragile quoted edits with numbered lines. Reject broken references before rendering. Derive metadata and outcome counts from the final values.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Review submissions | 3 | 1 |
| Model calls | 6 | 1 |
| Searches | 1 | 0 |
| Output tokens | 19,898 | 9,769 |
| Input tokens | 129,892 | 10,653 |
| Cached input | 94,987 (73.1%) | N/A |
| Uncached input | 34,905 | 10,653 |
| Lua lines | 293 | 88 |

The first reviewer needed three attempts to quote the text exactly.
Numbered lines took eight corrections in one submission. Different drafts
were involved. The final 23 links were unique and present in the source set.
Metadata matched the displayed verdict. Offline checks covered an unknown
ID, duplicate and raw links, parentheses in a URL, invalid edits, missing
headings and separate counts for rejection, refutation and incomplete tests.
Gap notes are optional on core tests. Removing that mistaken fixture
requirement let all 45 definitions pass. The writer and reviewer ship
together because they share the new draft format. A valid URL still does
not establish that every claim under a long link is supported.

## 16 · Final report fidelity

Check what the report implies beyond its literal claims. Keep links short, distinguish possible paths from prerequisites and avoid turning missing data into universal claims.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Distinct links | 23 | 19 |
| Model calls | 2 | 3 |
| Searches | 0 | 0 |
| Output tokens | 24,403 | 32,830 |
| Input tokens | 20,006 | 42,719 |
| Cached input | 0 (0.0%) | 11,428 (26.8%) |
| Uncached input | 20,006 | 31,291 |
| Lua lines | 55 | 56 |

The integrated quick case used a fresh request through research, then
replayed 56 calls up to synthesis and ran the last four live. Review corrected
the scale of the loss. The draft attributed multiyear losses to the whole
institution. The final verdict separated the single 2024 deficit from three
years of conference losses. All 45 core outcomes reconciled, 19 links were
unique and metadata matched the verdict. The report changed packets between
columns. The new review made one page fetch. Its two extra requests hit the
cap. The new synthesis also repeated all three verdict boundary cases.

## 17 · Shared state and helpers

Remove duplicate source lists and formatting code while keeping replayed inputs and report fields stable.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Earlier records matched | Reference | 1,084/1,084 |
| Model calls | — | — |
| Searches | — | — |
| Output tokens | — | — |
| Input tokens | — | — |
| Cached input | — | — |
| Uncached input | — | — |
| Lua lines | 982 | 945 |

Research already had buckets. Passing them directly to Evidence eliminated
a duplicate list of URLs and a second set of packets. Shorter label and
confidence helpers preserved the report fields. One attempt dropped a
retained overview and diverged on the task snapshot. Restoring it gave an
exact replay up to synthesis. An offline assertion caught nine classification
rules mapping to six distinct clusters, so the unique-name step stayed.
Five zero-call paths passed for normal planning, blocked web, no observations,
no findings and a lone finding. No inference was needed for the replay.

## 18 · Writer context

Give the writer the same evidence index as the judge. Check scope, focus and cost against the same research and diagnosis.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Whole-subject trend in draft | Overstated | Left open |
| Model calls | 3 | 2 |
| Searches | 0 | 0 |
| Output tokens | 32,830 | 38,608 |
| Input tokens | 42,719 | 16,525 |
| Cached input | 11,428 (26.8%) | 0 (0.0%) |
| Uncached input | 31,291 | 16,525 |
| Lua lines | 80 | 80 |

On the same 56-call prefix, the second draft separated the 2024
deficit from three loss years for the conference. It gave the maintainer
path in the opening and identified the missing organization-wide figures.
The new report chose Indeterminate where the first chose Degrading. The
same source record admits interpretation. Favor the narrower conclusion
while missing observations could reverse it. Writing and review used
less input but more reasoning. Some citations read as appended labels,
and the review still called missing figures unreleased. Test the prose
again on the next complete pass.

## 19 · Evaluate and Challenge context

Separate rules from the evidence being evaluated. Preserve shared prefixes and restore reviewed rows by ID.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Decisions retained | 6 reference | 6/6 |
| Model calls | 2 | 2 |
| Searches | 0 | 0 |
| Output tokens | 11,166 | 10,101 |
| Input tokens | 3,294 | 3,297 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 3,294 | 3,297 |
| Lua lines | 73 | 70 |

The record used to be interpolated into system instructions in both
readings. It now starts the user context, followed by the varying tests.
Review maps each decision directly to its row. The first scratch edit
left two returns and failed compilation. Removing the stale branch let
the workshop case pass with the same two supported exposures and four
open questions. There was no measured cache hit in this pair.

## 20 · Integrated regression

Run every analysis and writing stage again from the settled research packet. Verify scope, links, audit counts, empty branches and remaining Lua cost.

The integrated check reuses preparation through classification. Subsequent
model calls are fresh. To repeat the short checks, use five observations
about a repair workshop. A founder wins another term, apprentices take over
repairs and train a cohort, one parts supplier has an exclusive license, the
lease can end faster than a move, and a reporter speculates about regulation.
Check tests 4, 5, 15, 25, 37 and 45. Only the lease and supply exposures
should survive. The live case asks for a quick brief on the Python Software
Foundation with an emphasis on how maintainers earn responsibility.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Core outcomes reconciled | 45/45 | 45/45 |
| Model calls | 59 | 59 |
| Searches | 24 | 24 |
| Output tokens | 314,277 | 306,014 |
| Input tokens | 293,592 | 301,611 |
| Cached input | 74,929 (25.5%) | 65,206 (21.6%) |
| Uncached input | 218,663 | 236,405 |
| Lua lines | 942 | 942 |

Both integrated reports answered the maintainer question and left the
institutional prognosis open. For the new run, 33 research calls replayed
and 26 calls ran live. All 50 decisions matched their input IDs. All ten
flagged claims received a challenge. Seven core and one additional finding
survived. No feedback loop passed, so actor research correctly skipped.
The 21 rendered links matched visible sources. The verdict matched its
metadata. This sample had 11 fetched pages. Reusing research fixes the
packet but permits new domain and trajectory observations.

## 21 · Citation boundaries

Test malformed references and verify that the final edit cannot introduce an unknown source marker or a pasted URL.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Lowercase unknown marker | Accepted | Rejected |
| Model calls | 0 | 0 |
| Searches | 0 | 0 |
| Output tokens | 0 | 0 |
| Input tokens | 0 | 0 |
| Cached input | N/A | N/A |
| Uncached input | 0 | 0 |
| Lua lines | 38 | 40 |

A lowercase source marker slipped past the old check. Case variants
of raw URLs, incomplete source numbers and unresolved Markdown references
now fail. A valid link wrapped in backticks renders normally. Invalid
edits, repeats, parenthesized URLs and metadata agreement passed again.

## 22 · Visible sources

Test whether URLs in structured evidence receive keys. Narrow accepted citations to the record the writer can read.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Visible source labels | 27 | 29 |
| Model calls | 3 | 4 |
| Searches | 0 | 0 |
| Output tokens | 45,655 | 37,539 |
| Input tokens | 25,629 | 40,005 |
| Cached input | 0 (0.0%) | 9,190 (23.0%) |
| Uncached input | 25,629 | 30,815 |
| Lua lines | 944 | 950 |

A URL next to another field in a structured list lost its label.
Stopping at the closing quote fixed the offline case. A second case
showed that a discarded source could still be selected by guessing its
number. The renderer now accepts only keys it actually presented.
Surviving domain tests bring their source forward. The replay added
two visible labels. All 16 rendered links were unique and present.
Both verdicts were Indeterminate. Review did introduce an overstatement
in the summary, which needs a separate test.

## 23 · Review scope

Prevent a reviewer from introducing a broader claim while correcting an accurate passage. Replay the identical draft and inspect what changed.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Draft lines replaced | 12 | 1 |
| Model calls | 2 | 2 |
| Searches | 0 | 0 |
| Output tokens | 14,331 | 14,959 |
| Input tokens | 23,782 | 28,541 |
| Cached input | 9,190 (38.6%) | 9,233 (32.3%) |
| Uncached input | 14,592 | 19,308 |
| Lua lines | 15 | 15 |

Given the same draft, asking for a basis for each correction cut
12 rewritten lines to one. Both reviewers fetched the same page. The
second left the accurate summary intact and corrected a mistaken
attribution. It missed other issues. A discretionary loss of privileges
still sounded automatic, a lower bound became an approximation and a
prediction compared an in-kind valuation with unobserved cash reserves.

## 24 · Qualifiers and comparisons

Keep the same draft and test whether a short instruction about claim strength preserves discretion, bounds, scope and valid comparisons.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Discretion and bounds preserved | 0/2 | 2/2 |
| Model calls | 2 | 2 |
| Searches | 0 | 1 |
| Output tokens | 14,959 | 23,195 |
| Input tokens | 28,541 | 31,640 |
| Cached input | 9,233 (32.3%) | 9,248 (29.2%) |
| Uncached input | 19,308 | 22,392 |
| Lua lines | 15 | 15 |

The same draft now says a member may become inactive, keeps the
lower bound of over six months and attributes three years of losses to
the conference. A separate two-source fixture fixed discretion, scope and
a lower bound without touching an accurate sentence. I had transposed
its two source labels in the harness, corrected them and verified the
rendered links on rerun. The real review still replaced missing cash
figures with net assets and inferred costs from the value of a donation.
An available number can still be the wrong measure.

## 25 · Comparison validity

Test a simpler question about what each quantity measures. Keep the improvements to discretion, bounds and program scope.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Compared unlike quantities | Yes | Still yes |
| Model calls | 2 | 2 |
| Searches | 1 | 0 |
| Output tokens | 23,195 | 17,101 |
| Input tokens | 31,640 | 24,624 |
| Cached input | 9,248 (29.2%) | 9,246 (37.5%) |
| Uncached input | 22,392 | 15,378 |
| Lua lines | 15 | 15 |

The more general instruction retained the corrected lower bound,
discretion and activity scope. It used fewer tokens and one fewer search.
A controlled example correctly distinguished an insured valuation from
replacement cost, and net assets from cash. It also expanded a correct
sentence with a supported extra date. On the full draft, the model still
concluded that possible charges would exceed assets. The record supported
millions in avoided charges, without a lower bound that establishes that
comparison. The same inference appeared in both the draft and the synthesis
supplied to review. Test removing that repetition next.

## 26 · Independent review

Remove the writer’s synthesis from the review context. Compare the same draft first, then run writing and review together from the same diagnosis.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Unsupported comparison removed | No | No |
| Model calls | 3 | 2 |
| Searches | 2 | 0 |
| Output tokens | 18,479 | 17,101 |
| Input tokens | 51,493 | 24,624 |
| Cached input | 27,616 (53.6%) | 9,246 (37.5%) |
| Uncached input | 23,877 | 15,378 |
| Lua lines | 56 | 56 |

Rejected the variant. The left column is the experiment with the
synthesis withheld, the right is the retained round 25 prompt. On the
same draft the independent review used an extra call and two extra
searches. It still inferred that future charges would exceed net assets.
A new draft and review with the shorter context also retained the
unsupported comparison to cash. The context reduction that helped
synthesis did not transfer to this decision.

## 27 · Hidden assumptions

Ask whether the observations could all hold while the conclusion fails. Compare on the identical draft and a short numerical example.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Unsupported comparison removed | No | Yes |
| Model calls | 2 | 2 |
| Searches | 0 | 0 |
| Output tokens | 17,101 | 17,525 |
| Input tokens | 24,624 | 29,553 |
| Cached input | 9,246 (37.5%) | 9,260 (31.3%) |
| Uncached input | 15,378 | 20,293 |
| Lua lines | 15 | 15 |

With the draft held fixed, the new review checked the source describing
avoided charges and dropped the comparison to cash or net assets from both
the exposure and the prediction. It kept the discretionary rule, the lower
bound on runway and the separate conference losses. It still shortened a
preferred target of 12 or more months to 12 months. The small example also
distinguished insured value from replacement price and assets from cash.
It added a supported year to an already accurate line. The same number of
calls used more tokens. The page checked differed between runs, so wording
alone cannot take credit.

The retained report has 16 distinct links. All appeared with a source
key in the writer's record. Checks of stored and returned text, headings,
metadata, IDs, row totals, empty branches and malformed references passed.

**Closing measurements**

This comparison covers Plan through Classify. Both runs used the
quick maintainer question. Intake was fixed in the original case. Actual
search hits varied, so this measures cost and coverage, without claiming
identical recall.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Page fetches | 56 | 9 |
| Model calls | 88 | 30 |
| Searches | 45 | 16 |
| Output tokens | 199,256 | 63,495 |
| Input tokens | 1,404,282 | 107,959 |
| Cached input | 876,336 (62.4%) | 29,275 (27.1%) |
| Uncached input | 527,946 | 78,684 |
| Lua lines | 585 | 150 |

The complete retained path used 60 model calls, 24 searches and
12 page fetches across the journal and its replays. Its 301,092 output
tokens included 272,208 reasoning tokens. The final review comparison
reused 58 calls and ran the last two live. The journal recorded 37
evidence rows, 45 core and five domain decisions, ten challenges
and eight surviving findings. Separate
tests for a missing subject and a web prohibition stopped before lookup.
Quick mode received the integrated test. Normal and deep did not.

Lua fell from 2,158 to 950 lines, a 56.0% reduction. The complete
prompt now has 2,213 lines and 42.9% Lua. The 10–15% goal remains
unmet. The shared library accounts for 390 lines. Even removing that
whole block would leave 560 lines of orchestration. The retained checks
protect source identity, batch alignment, conditional branches, and the
agreement between report and audit. Neither replay nor a valid source
URL can establish that every claim is true.

## 28 · Fresh runs and recovery

Recover the original reports and distinguish a completed path, a replay and a fresh run. Check whether identical requests give both models the same research budget.

The first 27 rounds produced 12 distinct complete reports on the Python
Software Foundation. Each recovered file matched a recorded result. The
retained one was a quick report assembled across replays. The 30 calls
in the closing comparison covered Plan through Classify. The entire path
took 60 calls. Generated reports, indexes and journals are now excluded
from Git under `runvil/reports/`.

Restarted the Runvil daemon and connected to its local MCP endpoint. The
old chat bridge remained closed. Four fresh runs used the identical deep
request for each subject, with all roles pinned per model. Both Hydrogen
plans chose deep. Both Carbon intakes returned empty guidance, silently
selecting normal. Keep these runs as diagnostics only. The overlapping
lookup bursts also produced timeouts. Stagger the next research starts.

## 29 · Depth and source limits

Keep the requested research depth and source restriction through Prepare and Plan. Check whether this works for both models without biasing the subject or adding Lua.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Depth and source limit retained | 2/4 | 4/4 |
| Model calls | 4 | 4 |
| Searches | 0 | 0 |
| Output tokens | 1,352 | 1,030 |
| Input tokens | 1,450 | 1,446 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 1,450 | 1,446 |
| Lua lines | 22 | 22 |

These are four independent single-call intakes per column. Their
within-run cache opportunity is N/A. The original documents reached
the web. The controlled reruns stubbed name verification after intake.
Naming depth and sources in the prose kept both settings through Plan
on all eight combinations of the four subjects and both models. An
extra reminder in the tool description also passed on Carbon, without
improving the result. Keep the simpler version. Both models still
separated a plain name from a missing one, preserved a web prohibition,
left an ambiguous name unresolved and opened a leading question.

## 30 · Matched deep reports

Start fresh reports on four subjects with the same prompt, request and roles on each model. Compare effective depth, completed evidence, public source support and timeouts. Limit overlap between search bursts while keeping analysis parallel.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Failed searches on the two matched Hydrogen subjects | 41 | 0 |
| Model calls | 174 | 157 |
| Searches | 188 | 186 |
| Output tokens | 810,230 | 742,222 |
| Input tokens | 1,753,468 | 1,685,391 |
| Cached input | 709,464 (40.5%) | 823,507 (48.9%) |
| Uncached input | 1,044,004 | 861,884 |
| Lua lines | 950 | 950 |

The table compares the initial concurrent burst with staggered
research starts, counting all search attempts. Only the two Hydrogen
subjects had the same research depth in both batches. The intake edit
also changed between batches. Treat this as an operational observation.

All eight new plans preserved deep research and public sources. No
search timed out. Seven reports finished without replay. These counts
cover the narrative from Executive Summary through Predictions, excluding
the title, link destinations, opening verdict and audit.

| Subject | Hydrogen words / calls | Carbon words / calls | Prognosis, Hydrogen / Carbon |
| --- | ---: | ---: | --- |
| Bloomberg L.P. | 1,910 / 81 | 2,580 / 76 | Functional / Functional |
| WG21 | 2,155 / 76 | 1,934 / 72 | Functional / Indeterminate |
| Adobe | 2,133 / 77 | 2,542 / 84 | Functional / Functional |
| NVIDIA | 2,043 / 76 | Timed out | Functional / — |

Carbon wrote more on two matched subjects and less on the third.
Independent research varies, so use the fixed-record trials to assess
the writer. The WG21 split turns partly on what can be concluded from
continued work after a ballot setback. Compare evidence of renewal in
the next rounds.

The NVIDIA Carbon job lost a model response during diagnosis. A fresh
attempt reached Review and lost another response. Resuming Review
on a copy of that journal returned a 2,775-word report. Keep it separate
from fresh results. The host has a 300-second model receive timeout.
Changing a run's overall deadline does not change that timeout.
All five model roles were bound per job. Research settings matched.
The host exposed no shared numerical reasoning setting.

## 31 · Questions for the writer

Give each section a set of questions. Use only the evidence that
answers them. Compare two writers on a fixed record, checking the
development of the argument, competing explanations, attribution and
scope. Check the same questions on a sparse record. Remove the word
target and keep quick briefs selective.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Dedicated answers on outside constraints | 0/2 | 2/2 |
| Model calls | 2 | 2 |
| Searches | 0 | 0 |
| Output tokens | 31,218 | 35,466 |
| Input tokens | 21,048 | 21,288 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 21,048 | 21,288 |
| Lua lines | 41 | 28 |

Two single-call drafts per column. Cache reuse within a draft is N/A.
The same Bloomberg record, including the same verdict, went to each
model. Counts below include body headings and exclude generated forecasts.

| Writer | Original words | Questions | Distinct sources before → after |
| --- | ---: | ---: | ---: |
| Hydrogen | 1,997 | 2,878 | 55 → 56 |
| Carbon | 2,306 | 2,930 | 55 → 54 |

The [older example](../exhibits/briefer/briefer-python-software-foundation.md)
devotes roughly 1,160 words to explaining structural mechanisms. Its
recovered quick counterpart devotes 68. Borrow the practice of explaining
an event and what it implies. Treat its conclusions as unverified.

The old outline suppressed external exposure when no standalone flag
remained. Both writers now explained an exchange's change in licensing
terms and who bore the new charges. The structural discussion itself
shrank on one model and grew on the other. Length alone cannot tell
whether the argument improved. The models still took some expectations
as facts. Both also included a speculative regulatory change in a thin
case to fill a required section. Follow up below.

Keep the questions. Removed the quick word target and abandoned the
planned numeric length arm. The measured change includes the outline,
section selection and editorial instructions together.

## 32 · One writer or a writer per section?

Test context pressure and duplication on identical evidence, questions,
verdict and forecasts. Give parallel writers the whole record and outline
with their assignment last. Count repeated source uses before removing
duplicate links. Judge both drafts and reviewed texts for repeated claims,
missed material, attribution and unsupported inferences. Record the cost
of writing and reviewing separately.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Repeated references before assembly | 167 | 0 |
| Model calls | 17 | 8 |
| Searches | 0 | 3 |
| Output tokens | 222,235 | 90,846 |
| Input tokens | 225,339 | 160,539 |
| Cached input | 21,402 (9.5%) | 75,346 (46.9%) |
| Uncached input | 203,937 | 85,193 |
| Lua lines | 41 | 28 |

Current here means the seven-writer challenger. Recommended is one
writer. The totals include review, with one page fetch per arm across the
two models. No cache hits were recorded during concurrent writing. Each
writer saw the same outline and record with the assignment at the end.
Repeated links were stripped on assembly before the common review.

| Model and writers | Reviewed words¹ | Linked sources | Extra citations² | Peak writer / review³ | Output writer / review | Elapsed |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hydrogen × 1 | 2,847 | 56 | 0 | 41,249 / 43,624 | 30,605 / 25,663 | 204 s |
| Hydrogen × 7 | 5,508 | 53 | 103 | 31,204 / 52,069 | 117,616 / 31,261 | 206 s |
| Carbon × 1 | 2,901 | 54 | 0 | 15,505 / 51,925 | 4,861 / 29,717 | 330 s |
| Carbon × 7 | 5,938 | 54 | 64 | 25,436 / 50,937 | 47,227 / 26,131 | 436 s |

¹ Body excluding headings, forecasts and audit. ² References beyond
the first occurrence per source in the raw drafts. ³ Largest reported
input plus output tokens for a call, including reasoning. This is a
proxy for pressure. No completion was cut off.

All four texts covered the price changes, chair vacancy, service outage,
exchange fees, survey result and seat-count uncertainty. The seven-writer
drafts gave each mechanism more room. That also repeated one price rise
six times in each reviewed text. The single writers mentioned it twice
and once. Removing duplicate links did nothing to remove duplicate claims.
All four reviews used all 20 edits. The reported succession terms still
lost qualifications in places.

Parallel writing reduced peak writer tokens for Hydrogen only. It moved
more text into review and produced no wall time advantage in these
trials. The five-observation control also yielded 14 duplicate references
per model with parallel writers, zero with a single writer. Keep one
writer. Revisit with a larger record if the writer starts losing material
from the middle or hitting a context limit.

## 33 · A question can go unanswered

Test whether letting the writer omit an empty topic removes speculation
and repeated lists of missing data. Keep the main assessment, forecasts
and heading checks intact. Try a short record with five facts and a
deep record with evidence for all topics.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Thin reports free of empty sections | 0/2 | 2/2 |
| Model calls | 4 | 5 |
| Searches | 0 | 0 |
| Output tokens | 26,510 | 29,411 |
| Input tokens | 5,567 | 16,705 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 5,567 | 16,705 |
| Lua lines | 937 | 944 |

The table covers writing and review on the five-observation control.
Both models omitted the landscape and economics sections while retaining
the actual supplier interruption and lease exposure. Hydrogen dropped
the regulatory speculation. Carbon moved it to External Exposure and
needed a second review call for duplicate references. Body length went
from 502 to 435 words on Hydrogen and from 387 to 242 on Carbon. Neither
record establishes how the founder would hand off authority.

Both deep controls retained all seven body sections. An offline check
accepted all eight combinations of the three optional headings and
rejected missing required sections, missing forecasts, reordering,
duplication and an invented heading. Keep the extra validation. Focus
the next relevance check on claims with no bearing on the answer.

## 34 · What does the cited rule say?

Test whether preserving the substance of a domain citation keeps a
reported expectation from becoming an unconditional requirement. Check
the verdict, body and review on the same evidence. Use a narrow case
where a rule and a speaker's interpretation differ.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Identified what counts toward the threshold | 0/2 | 2/2 |
| Model calls | 5 | 4 |
| Searches | 0 | 0 |
| Output tokens | 21,605 | 21,805 |
| Input tokens | 14,078 | 5,242 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 14,078 | 5,242 |
| Lua lines | 54 | 54 |

Both writers received a chair's claim that training obligations
would double. The comparison supplied a rule URL alone or the text of
the rule collected earlier along with the URL. With the URL alone,
both writers correctly stopped at the speaker's claim. With the rule,
both distinguished members served from repairs performed. Neither
treated the current count as the final year-end figure.

Four further runs started at Synthesis and covered writing and review.
Holding 610 repairs fixed, both models concluded two apprentices were
required for 435 members and four for 545 in a closed year. All these
controls used synthetic data with review lookups disabled.

On the deep record both writers attributed a sale deadline to its
speaker, then treated it too categorically elsewhere. The available
extract covered ownership thresholds and taxes. It did not settle
every condition or possible extension. See
[26 USC 4943(c)(6)–(7)](https://www.law.cornell.edu/uscode/text/26/4943).
Keep the evidence handoff for the demonstrated improvement. Further
review needs to test whether an inference exceeds the quoted rule.

## 35 · Whole reports after the writer changes

Compare fresh full runs with the earlier matched prompt. Reverse model
launch order. Retest all four subjects. Add the foundation from the older
example as a calibration case. Compare support for the central judgments,
coverage, duplication, cost and review effort. Keep the example out of
the model context.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Words through predictions, median | 2133 | 2863 |
| Model calls | 542 | 543 |
| Searches | 631 | 635 |
| Output tokens | 2,351,852 | 2,476,736 |
| Input tokens | 5,682,733 | 5,639,594 |
| Cached input | 2,513,672 (44.2%) | 2,509,212 (44.5%) |
| Uncached input | 3,169,061 | 3,130,382 |
| Lua lines | 950 | 944 |

Seven like-for-like completions per column. No resumed report
is included. All eight requested subject/model combinations completed
fresh on the new prompt. Page retrievals totaled 138 and 135, respectively.

| Subject | Hydrogen words / calls | Carbon words / calls | Prognosis, Hydrogen / Carbon |
| --- | ---: | ---: | --- |
| Bloomberg L.P. | 2,656 / 76 | 2,904 / 80 | Functional / Functional |
| WG21 | 2,883 / 77 | 3,196 / 80 | Indeterminate / Functional |
| Adobe | 2,863 / 78 | 2,846 / 78 | Functional / Indeterminate |
| NVIDIA | 2,750 / 74 | 3,244 / 81 | Functional / Functional |
| Foundation calibration | 2,703 / 79 | Timed out | Indeterminate / — |

The change increased coverage without a length target. The two reports
on the committee disagree about how much the response to an adverse
ballot establishes. The software reports also disagree about skill
transfer. Five of the eight requested reviews used all 20 edits. A
completed run is evidence of execution, not of factual correctness.

The extra foundation run on Carbon timed out during Synthesis, including
two attempts to resume there. Hydrogen's report used the 2024 result
and left the recovery question open. An independent check later found
the 2025 filing. This changes the evidence on the financial trajectory.
Treat the report as a diagnostic. See the source check below.

## 36 · Review the inference

Both deep drafts reached the edit limit. Check a review focused on
support against the same drafts. Look for overstatement of obligations,
unlike measures, missed qualifications and corrections that introduce
errors. Count style edits, source errors and retries.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Editors qualifying every disputed deadline | 0/2 | 0/2 |
| Model calls | 4 | 4 |
| Searches | 2 | 2 |
| Output tokens | 57,099 | 68,842 |
| Input tokens | 76,965 | 90,377 |
| Cached input | 37,723 (49.0%) | 43,079 (47.7%) |
| Uncached input | 39,242 | 47,298 |
| Lua lines | 14 | 15 |

The table compares the cheaper challenger with the retained reviewer
on two fixed deep drafts. One version isolated source-formatting rules
and let the editor choose how many lines to change. It used six calls,
62,833 output tokens and 35 edits. The cheaper version asked the editor
to trace the parts of each sentence. It made 28 edits against the
original 40, preserving the distinction between user estimates and seat
counts. Neither reliably kept the speaker attached to the disputed
deadline. One edit actually made the requirement more definite.

All three versions returned both deep reports and the five-observation
controls. The cheaper review still needed a retry on the short Carbon
draft. Retain the original for now. Check the quality of the supporting
facts before changing more editorial instructions.

## 37 · Evidence of skill transfer

Several fresh reports used workforce size or retention to support
a verdict that requires transfer of craft. Hold control and output
constant. Vary evidence of newly learned work and renewal, then test
an actual sustained decline. Check the effects on real decisions as
well as the synthetic cases.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Unambiguous controls classified correctly | 4/6 | 6/6 |
| Model calls | 6 | 6 |
| Searches | 0 | 0 |
| Output tokens | 21,701 | 44,578 |
| Input tokens | 7,043 | 7,122 |
| Cached input | 0 (0.0%) | 0 (0.0%) |
| Uncached input | 7,043 | 7,122 |
| Lua lines | 26 | 26 |

Six single-call decisions per arm, so within-decision cache reuse is
N/A. A team grew, kept its original members and offered training. Both
models originally chose `Functional`. One even said the original mechanics
trained the newcomers. The record never established that. Both now chose
`Indeterminate`. When the newcomers independently rebuilt equipment,
passed inspection and taught the next cohort, both chose `Functional`.
Both retained `Degrading` for sustained capacity losses with exhausted
reserves and rising unfilled orders.

Two question sets fixed the transfer error. Keep the one that also asks
what continued delivery consumed. In an additional case with rising sales,
workforce growth and no expense data, Carbon withheld a judgment while
Hydrogen treated staffing and skill renewal as sufficient. This case tests
the boundary of the framework. Do not equate sales growth with a surplus.
The original Carbon comparison for this case timed out twice. Excluded
the case from both columns.

Applied to the four existing Hydrogen records, asking about learned work
left three prognoses unresolved. An inconclusive answer can be accurate,
but a repeated gap is a reason to inspect what the researchers sought.

## 38 · Look for the work itself

Measure whether a researcher assigned to people and practice can find
an actual handoff. Compare the current topic inventory with questions
about work delivered by newcomers. Hold the other tracks out of this
test. Check that the change still leaves room for evidence about staffing
and reporting.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Records mentioning a pathway for newcomers | 1/4 | 4/4 |
| Model calls | 20 | 21 |
| Searches | 40 | 40 |
| Output tokens | 45,267 | 40,671 |
| Input tokens | 233,615 | 218,116 |
| Cached input | 147,286 (63.0%) | 137,613 (63.1%) |
| Uncached input | 86,329 | 80,503 |
| Lua lines | 122 | 122 |

These are four pairs of isolated people-and-practice searches on
Hydrogen. Order alternated. Both versions used eight page fetches and
returned 32 observations. The links and facts came from fresh lookups.

The questions found an intern project later used by engineers, work
with researchers and a move from apprenticeship into an engineering role.
They also found a proposal to examine newcomers' experience. That last
item shows attention to the issue, not that anyone mastered the work.
The older search found a good account of graduate training on one subject.
The newer treatment covered escalation, departures and internal review
but sometimes traded away stronger sources on staffing. Keep the focus
on work and check the effect on final reports.

A further verdict variant emphasized replacing the same resource. One
model again mistook the training program for evidence of mastery and a
separate response timed out. Retain the questions from round 37.

## 39 · Whole reports on skill transfer

Run fresh deep reports on all subjects with the research and verdict
questions together. Check whether evidence of practice reaches the body
and whether the verdict matches it. Limit concurrent Carbon runs to two
after provider timeouts. Keep up to four reports in progress.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Reports with integrity checks passed | 7/7 | 7/7 |
| Model calls | 542 | 555 |
| Searches | 636 | 636 |
| Output tokens | 2,561,868 | 2,532,836 |
| Input tokens | 5,730,071 | 5,996,558 |
| Cached input | 2,595,370 (45.3%) | 2,930,833 (48.9%) |
| Uncached input | 3,134,701 | 3,065,725 |
| Lua lines | 944 | 944 |

Columns cover the same seven completed jobs in rounds 35 and 39,
including the foundation control. Six judgments held. The foundation
changed from Indeterminate to Degrading on an incomplete financial
series. See round 42 for the missing year and the corrected result.
Three Carbon jobs stopped early, two on provider timeouts and one
at Review. The repaired reports in round 45 stay outside this table.

The improved question reached the reports, with uneven results.
Carbon's Adobe report asked what newer engineers had taken over.
Hydrogen's NVIDIA report used a future internship posting to infer
current learning. A posting can describe an intended assignment.
Only subsequent work could establish how it turned out.

## 40 · How far does an episode take us?

Test a more concrete structural question on the same records. Look
for a decision, an observed result, a credible alternative and the
limit of the causal claim. Check for overstated trends and interactions
previously rejected during diagnosis. Compare against the single writer
with the current section questions.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Structural assessment words across four reports | 2439 | 2429 |
| Model calls | 12 | 15 |
| Searches | 4 | 3 |
| Output tokens | 191,109 | 205,432 |
| Input tokens | 219,044 | 310,827 |
| Cached input | 31,336 (14.3%) | 129,048 (41.5%) |
| Uncached input | 187,708 | 181,779 |
| Lua lines | 28 | 28 |

Reused the same four records, decisions and forecasts from round 35.
Only writing and review ran live. A first challenger asked for a concrete
episode for each arrangement. Its narratives were vivid but a forgone
grant became an observed reduction in liquidity. A committee dispute
became a “revolt.” It used 16 calls and 199,181 output tokens.

A second version asked what connects a decision to its outcome, and
what would distinguish the strongest competing account. It separated
program results from institution-wide finances and identified the
measurements needed to distinguish pricing power from lost seats.
The committee report compared two interpretations of the same sequence.
The foundation review initially proposed 29 edits and had to retry.
Both variants still depended on the currency of the underlying record.

Keep the second wording. Count the strength of the explanation, not
the number of episodes. The new structural discussions ranged from
457 to 747 words. Some became shorter.

## 41 · Research questions and resource renewal

Replace the long topic inventories with open questions. Check
guidance routing and scope. Test whether the resource track finds both
sides of the comparison behind the verdict. Check the correction track
for a response and observed result, preserving user-provided leads.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Intakes routed to intended tracks | 12/12 | 12/12 |
| Model calls | 55 | 55 |
| Searches | 60 | 60 |
| Output tokens | 81,017 | 83,434 |
| Input tokens | 386,549 | 390,549 |
| Cached input | 238,224 (61.6%) | 242,024 (62.0%) |
| Uncached input | 148,325 | 148,525 |
| Lua lines | 68 | 68 |

The table covers twelve intake/plan checks and six independent
research tasks per arm. Name verification was fixed for routing.
The shorter list reduced intake input from 18,755 to 14,705 tokens.
Both models preserved the supplied link, directed each question to a
relevant researcher and left a leading premise open. Some also chose an
adjacent track. Neither version produced exact one-to-one routing.

Four finance and two dispute probes per arm used twelve page fetches
and returned 48 observations. The resource questions found comparative
sponsor finances and infrastructure commitments. They also lost some
product-pricing detail and can drift toward partners. The correction
questions preserved concrete decisions and outcomes. Retain the clearer
questions, with a separate check on pricing and recency. No claim of
lower end-to-end cost. The complete assignments go to Plan, and each
researcher sees just its own.

## 42 · Is there a later observation?

Check primary records before inferring continuation from a dated result.
Measure what the research tool actually returned. Test an open search,
a current-source question and a separate control with a verified filing.
Keep source-assisted controls distinct from ordinary reports.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Found the newer filing in the public list | 0/2 | 2/2 |
| Model calls | 10 | 9 |
| Searches | 20 | 20 |
| Output tokens | 10,062 | 16,443 |
| Input tokens | 100,465 | 59,255 |
| Cached input | 63,037 (62.7%) | 32,255 (54.4%) |
| Uncached input | 37,428 | 27,000 |
| Lua lines | 40 | 40 |

Both current-source prompts used four page fetches per pair.
A first pass asking for the latest period still missed the filing twice.
Asking which periods the publisher lists led both models to the
[public records index](https://www.python.org/psf/records/). Both
recognized a 2025 filing and disclosed they could not read the PDF.
Two other controls found the reporting periods in a securities index.
Keep the index question. Finding a document does not verify its figures.

Runvil's HTML fetch returned 403 on the secondary financial page. Its
search snippets were stale. An independent check of the
[2025 filing, Part I](https://www.python.org/m/files/PythonSoftwareFoundation_Form990-2025.pdf)
and [transcription](https://projects.propublica.org/nonprofits/organizations/43594598)
confirmed that net assets rose from $3,386,207 to $5,209,239.
Revenue less expenses was positive $1,823,032 after a prior shortfall
of $1,678,857. Both links trace to the same return.

Added one observation to the fourth foundation run's 47-row packet.
Ran Diagnosis through Review live on Hydrogen. The label changed from
`Degrading` to `Functional`. Repeating the analysis also allows sampling
variation. The observed rebound directly contradicts a continuing
decline in net assets through 2025. A single year does not establish
future solvency or unrestricted funds. Keep this source-assisted
comparison separate from autonomous search and the original reports.

## 43 · Whole reports with open research questions

Run all four requested subjects again from intake with one writer,
a shorter plan and an explicit question about competing explanations.
Keep the prompt and model roles identical within each pair. Compare
against rounds 35 and 39. Preserve unassisted reports even when a later
source check identifies a problem.

Stopped at the user's request. Two reports completed. Hydrogen
called the private company Functional and left the chip maker
Indeterminate. Carbon failed once on a malformed tool name. Four
jobs were canceled and one never started. No paired conclusion.

## 44 · Keep the outline as prose

Reduce Lua in the outline and the shared list reader. Verify that
the available labels, order and rendered instructions stay the same
for both kinds of subject. Check the compiled prompt and existing
validation cases. Preserve all rule and confidence choices.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Matching labels / outlines | 59 / 2 | 59 / 2 |
| Model calls | — | — |
| Searches | 0 | 0 |
| Output tokens | — | — |
| Input tokens | — | — |
| Cached input | — | — |
| Uncached input | — | — |
| Lua lines | 944 | 931 |

The list reader used to split every item, remove its formatting
and rebuild the writer's outline. Read just the label for logic and
reuse the original Markdown for the writer. Also removed an unused
copy of the market overview. All nine lists produced identical names
in order. The complete system messages for both institutional and market
writers matched byte for byte. The offline reference, audit and heading
checks passed. No model calls were needed.

## 45 · Carbon reference definitions

Recover two blocked reviews without relaxing source identity. Both
writers supplied valid inline source keys and repeated them as Markdown
definitions. Verify that removing only exact copies fixes the retry loop.
Recheck the recorded drafts offline before paying for another review.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Reviews completed | 0/2 | 2/2 |
| Model calls | 56 | 5 |
| Searches | 0 | 2 |
| Output tokens | 182,099 | 45,732 |
| Input tokens | 4,379,111 | 107,907 |
| Cached input | 3,990,383 (91.1%) | 37,497 (34.7%) |
| Uncached input | 388,728 | 70,410 |
| Lua lines | 29 | 31 |

The two old reviews hit the 28-call limit. The writer supplied 40
and 47 correct inline keys plus their Markdown definitions. Deleting those
definitions exceeded the 20-line edit limit. Repeated validation sent
millions of tokens back through the model for no useful result.

Ask for inline references alone. Strip a definition before review only
if both its key and URL match the writer's source map. On the two frozen
drafts, all 87 definitions matched, the rest of each draft was unchanged,
and the validator still rejected a mismatched URL. The normal heading,
source, edit and audit checks passed. Both new reviews completed live
on Carbon in four calls and one, retaining 40 and 47 unique links. The
first used two searches. The table covers Review only. The comparison
uses the original committee review and a foundation review resumed at
that stage. These are recovered results, excluded from fresh timings.

## 46 · Full runs with the source and review fixes

Test the combined prompt on both models. Check review completion,
citation identity, whether dates and roles still support the verdict,
and whether shortening the outline preserved coverage. Keep the
unassisted reports separate from repaired drafts.

Queued only. The stop came before any intake call. Round 45
verified the review repair on two recorded drafts. The combined
prompt has yet to complete a fresh end-to-end comparison.

## 47 · A malformed tool name

One otherwise ordinary research request failed when the model inserted
a space into a tool name. Check whether simple verbs preserve the
available tools and source quality across the same assignments. Keep
provider timeouts separate from malformed calls.

The original name and shorter alternative both worked on the
repeated assignment. No reliable advantage before the stop.
Keep the original names.

## 48 · Can measured growth coexist with depletion?

The private-company report concluded that revenue growth covered
several operating costs. Check whether it has the comparison needed to
support that statement. Test a positive, an unknown and a negative
balance with identical sales, output and leadership, then inspect the
effect on actual cases. Do not require financial data where the relevant
resource is something else.

Partial result. On the workshop with no inventory balance,
Hydrogen changed from Functional to Indeterminate and Carbon
remained Indeterminate. The added sentence still left Hydrogen
claiming a surplus on the private-company record. The full controls
were interrupted. No prompt change.

## 49 · Repeat the full comparison

Repeat all eight jobs from intake using the same prompt and model bindings. Change launch order. Track judgments, sources, failures and latency. Count interruptions separately from completed reports.

Canceled before launch. No repeat results on the final revision.

## 50 · How much of the difference comes from judgment?

Use the same observations, source links and prior analysis for both
models. Switch only the model from Synthesis through Review. Use two
records collected by each model from round 35. Compare the deciding
evidence, treatment of missing observations, scope and final prose.
The paired reports test judgment on an existing record. They do not
count as fresh investigations.

Canceled before launch. The four pairs in round 35 used separate
research. Only the earlier writer comparison held the record fixed.

## Closing assessment

The clearest gains were in how the reports explain their conclusions
and how we can test those conclusions. I would use Briefer to understand
an institution and identify what to investigate next. I would still
check the observation that decides the verdict before relying on it.

### What improved

**Simplicity.** The prompt went from 3,571 lines to 2,201. Lua fell
from 2,158 lines to 933, a 57% reduction. Lua still
accounts for 42.4% of the prompt, well above the 10–15% goal. The most
useful simplifications gave the model a clearer question and left Lua
with something it could verify, such as whether a citation resolves
to the source the writer was given.

**Writing.** On the same Bloomberg record, both models explained how
a licensing change shifted costs once the outline asked what each
section should establish. The earlier outline had hidden that exposure.
Across seven comparable full runs, median length rose from 2,133 to
2,863 words without a length target. Calls and searches barely changed,
although output tokens rose about 5% (rounds 31 and 35).

**Coherence.** Seven parallel writers gave individual mechanisms more
space, but both reports repeated one price increase six times. A single
writer covered the same six key issues and mentioned the increase once
or twice. Parallel writing saved no elapsed time in this test. Keep one
writer unless a larger record shows that important evidence gets lost
in the middle (round 32).

### Where confidence runs ahead of evidence

The most useful test was to change one observation and see whether
the verdict followed it. In round 37, the revised question led both
models to leave skill transfer open when the record showed only
retention and training.
In a fresh report, a future internship posting still passed for
evidence of learning already under way (round 39).

The opposite problem arose when the researchers missed a later filing.
Adding that one observation to the foundation record changed Hydrogen's
verdict from Degrading to Functional (round 42). The rebound challenged
the claim of continuing losses. Its durability remained open. This is
why source discovery and judgment need separate tests.

### Model choice and limits

In round 35, Hydrogen averaged 13.8 minutes per report and Carbon 28.4.
Carbon made the missing evidence of skill transfer clearer for Adobe.
Hydrogen was more cautious about the unresolved WG21 ballot. I'd use
Hydrogen for routine runs at these defaults. Four independently
researched pairs give little basis for ranking accuracy.

The roles and research depth matched in round 35. Provider defaults
differed. The installed adapter omitted `thinkingLevel`. The
[Hydrogen guide](https://docs.cloud.google.com/gemini/platform/models/guides/gemini-4-hydrogen)
lists HIGH by default and the
[Carbon guide](https://docs.cloud.google.com/gemini/platform/models/guides/gemini-4-carbon)
lists MEDIUM. No equal-level experiment ran. Any future comparison
should record the effective level alongside the model and research depth.

### Where the session stopped

29 full reports from fresh runs used 2,292 model calls across prompt
versions, including the four initial diagnostic reports. Seven other
attempts failed and four were canceled on request. Exclude the twelve
recovered reports, three resumed or repaired reports and the filing
check from the fresh count.

The final review repair worked on two recorded drafts. The combined
revision still needs a fresh run from intake through review. The first
question to revisit is whether the report can name the observation
that supports each part of its verdict and leave the rest open.

## 51 · Can a reviewer correct a mixed fiscal year?

25 December 2026. This experiment used the separate Runvil Agent copy of `prompts/briefer.md` (SHA-256 prefix `da81ecb3308f`) with local Core `ccdd28ca` and Gemini 4 Hydrogen. The working prompt in this directory differs and was left alone. See `runvil-agent/prompts/briefer-hydrogen-experiment.md` and `runvil-agent/prompts/briefer-cpp-alliance-report.md`.

The eight original reports used 1,738 model calls. Gemini counted 20,817,036 of 32,488,632 input tokens as cached. We inspected the recorded native requests. Of 790 continuations, 718 retained the provider prefix and 72 lost the leading blank turns. The respective token hit rates were 73.3% and 0.95%. A separate two-call probe held the opening request constant and crossed the two layouts between trial labels. The cache hit followed the stable layout on cold openings.

Use the C++ Alliance report to test three claims. Does the year match the revenue figure? Does the asset ratio establish cash runway? Does a procurement change predict a particular language investment? E13 already paired 2024 revenue with 2025 expenses. The [annual series](https://projects.propublica.org/nonprofits/organizations/822439331) shows that 2025 revenue fell slightly.

| Change | Replay boundary | Observation |
|---|---|---|
| Permit qualified factual prose | Brief | Both changed drafts and both controls retained the wrong year. |
| Challenge the predicted consequence | Review | Softened the language shift but retained the fiscal error. |
| Check the period against the source | Review | Both pages returned HTTP 403. The reviewer qualified runway and kept the wrong figure. |
| Require observable consequences while retaining the opposite branch | Synthesis | Both samples produced three forecasts, including an unsupported account of the alternative outcome. |
| Require disproof under the same trigger and remove unsupported figures after failed retrieval | Synthesis, then Brief and Review | Two syntheses omitted the long-term language pivot. Two reviews of one draft dropped the disputed figures. Neither recovered the correct revenue. |

The trial journal under `prompts/_work/hydrogen-replay` used 34 new Briefer calls across all branches. Only the fifth variant reached a new complete report from Synthesis. The checked report restores the missing figures through separate editorial work. It is not a model success on retrieval.

Next, test period matching when a readable table and a blocked page describe the same entity. Preserve the correct facts when a single measurement fails. Use a different subject before adopting the forecast change.

### Check the first tool continuation

Using the same V5 draft, the two recorded Review attempts sent identical opening requests and had no cache hits on their second calls. Holding the existing blank pair stable across the first tool response preserved that opening request. Gemini then reported 17,190 cached tokens out of 22,066. This diagnostic used two additional live calls and stopped there. The 34 writing calls above exclude it and the 28 short two-call cache probes. The full experiment left both Core and the production prompts unchanged.

### Locate the first unsupported join

On the original Alliance record, Scout 0.2 received an undated $5,847,914 search excerpt at record 223. Its finding at 1,038 grouped that amount with 2025 expenses. Consolidate 0.10 attached fiscal 2025 to the group at 1,578. Classify repeated that assignment at 1,855. Check the period where the figure first enters the evidence packet. Later agreement between summaries is not independent evidence.

## 52 · Can the public Briefer support its verdicts?

Establish a nine-subject baseline and separate a working link from support for the claim.

| Metric | Probe | Nine completed paths | Extra attempts |
| --- | ---: | ---: | ---: |
| Result | 5 roles checked | 6/9 finished first pass | 3 recoveries plus ambiguity and failed drafts |
| Model inferences | 2 | 623 | 121 |
| Searches / fetches | 0 / 0 | 461 / 183 | 2 / 0 |
| Output tokens | 299 | 3,419,107 | 373,342 |
| Input tokens | 9,197 | 5,467,670 | 8,914,858 |
| Within-section prefix reuse | unmeasured | 316/325 continuations preserved | unmeasured |
| Cached input / total | 0% | 37.52% | 93.49% |
| Uncached input | 9,197 | 3,416,211 | 580,574 |
| Lua lines | 14 | 933 | 933 |

25 December 2026. Backfill from the saved journals on `master` at `67f1df5`.
Resume the public [Briefer](briefer.md), last changed in `ee89c7f`.
Its baseline SHA-256 begins `461577852162` (933 of 2,201 lines in Lua).
Round 51 evaluated another copy. Local artifacts for these rounds are in
`reports/_runs/` under the directory names below. Only the notes belong in Git.

Unless specified, totals use native Gemini 4 Hydrogen, HIGH thinking and
1,048,576 tokens of context for every role. At most five reports ran together.
Count live model calls and executed web tools, including retries. Fetches include
blocked responses. Replayed answers contribute no new usage. Cache percentages
are token-weighted. A dash means unmeasured. Lua counts cover the tested file.
The probe checked configuration without filling the context window.

In `08-hydrogen-high`, Apple needed clarification to Apple Inc. Apple and NVIDIA
repeated draft sections. Anthropic left 26 bare references and 28 on a second try.
Replaying from Brief recovered all three. The extra column charges the discarded
work. The eight mixed reports covered Apple, NVIDIA, the C++ Alliance, Bloomberg,
Adobe, Bitcoin Core developers, OpenAI and Microsoft. Reviewers rated Anthropic
unreliable because it assigned another company's projected deficits to the subject.

All 445 distinct links counted per report occurred in the returned material.
Independent reviewers selected 74 consequential claims, including suspected
errors. They found 30 supported, 20 qualified, 14 contradicted and 10 unresolved.
The selection cannot estimate overall accuracy. Of nine continuations that lost
the leading blank pair, none hit cache. A high hit rate on a failed loop rewards
repetition. Compare successful paths and report the failed work separately.

## 53 · Can Review finish within its edit limit?

Repair repeated sections and bare link labels while leaving clean drafts alone.

| Metric | Original Review | Revised Review |
| --- | ---: | ---: |
| Same five drafts completed | 2/5 | 5/5 |
| Model inferences | 88 | 9 |
| Searches / fetches | 0 / 2 | 6 / 2 |
| Output tokens | 232,328 | 122,406 |
| Input tokens | 6,694,635 | 197,393 |
| Within-section prefix reuse | — | — |
| Cached input / total | 93.48% | 26.42% |
| Uncached input | 436,169 | 145,240 |
| Lua lines | 933 | 960 |

`09-evidence-review/review` replayed Review on the Alliance, Anthropic, Apple Inc.,
Bloomberg and NVIDIA. The repair retained a complete body and gave bare source
labels temporary anchor text before the model spent its 20 edits. Offline checks
matched the three repaired drafts and preserved the six controls. The Bloomberg
verdict still credited operational continuity as proof of renewal. Finishing
a review and supporting a verdict require different tests.

## 54 · Check each observation before combining it

Prevent false attribution without discarding a supported amount or event.

| Metric | Combined editor | Batches of eight, then editor |
| --- | ---: | ---: |
| Three targeted misleading claims retained | 3/3 | 0/3 |
| Consolidated facts across five cases | 219 | 217 |
| Model inferences | 31 | 153 |
| Searches / fetches | 20 / 10 | 10 / 66 |
| Output tokens | 145,880 | 977,189 |
| Input tokens | 1,044,622 | 1,274,337 |
| Within-section prefix reuse | — | — |
| Cached input / total | 73.57% | 45.05% |
| Uncached input | 276,112 | 700,261 |
| Lua lines in fixture | 991 | 1,038 |

`09-evidence-review/{matched,checked}` used identical archived Scout proposals
and their source returns for the Alliance, Anthropic, Apple, NVIDIA and OpenAI.
New lookups were live. Apple and OpenAI hit output limits. The second column
includes the two failed attempts (37 calls). Of 320 proposals, 93 survived as
written, 198 were narrowed and 29 omitted.

The checks removed a quotation assigned to the bylined author, deficits assigned
to the wrong company and a planning assumption treated as realized volume.
They lost an NVIDIA shipment update and did not recover the quotation's speaker.
Try checking consequential or ambiguous claims selectively. Count recovery as
well as deletion, and retain the reason for every rejection.

## 55 · Can a reader recover a fiscal year from the rows?

Keep valid pairs and remove only the unsupported part of a mixed claim.

| Metric | Supplied 2024 and 2025 rows |
| --- | ---: |
| Expected decisions | 4/4 |
| Model inferences | 2 |
| Searches / fetches | 0 / 1 blocked |
| Output / input tokens | 3,834 / 3,741 |
| Within-section prefix reuse | — |
| Cached input / total | 0% |
| Uncached input | 3,741 |
| Lua lines in fixture | 442 |

In `09-evidence-review/recovery`, the verifier kept both correct annual pairs,
kept the valid expense from a mixed-year pair and rejected net income as a cash
balance. The page returned HTTP 403. Supplying the rows tested interpretation.
Discovery of those rows remained open.

## 56 · What does a historical observation establish today?

Preserve dates and denominators when turning facts into a market description.

| Metric | Original Classify | Revised Classify |
| --- | ---: | ---: |
| Target overstatements avoided | 0/2 | 2/2 |
| Model inferences | 2 | 2 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 7,931 | 15,944 |
| Input tokens | 14,584 | 14,682 |
| Within-section prefix reuse | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 14,584 | 14,682 |
| Lua lines in fixture | 1,038 | 1,038 |

`09-evidence-review/classification` replayed the two checked packets. The
OpenAI overview stopped listing Sora as a current service. The retirement notice
was still missing. Apple no longer extrapolated retention across users from
buyer surveys. It also changed the market structure to unknown. Check whether
this caution survives writing before treating the change as a report improvement.

## 57 · What survives a fresh search?

Check the revised research and review together on the same five subjects. Retain
independent evidence for leadership and performance.

| Metric | Earlier completed paths | Revised completed paths |
| --- | ---: | ---: |
| Reports completed without recovery | 2/5 | 4/5 |
| Model inferences | 342 | 414 |
| Searches / fetches | 252 / 102 | 253 / 139 |
| Output tokens | 1,872,437 | 2,292,858 |
| Input tokens | 2,929,103 | 3,326,785 |
| Within-section prefix reuse | — | — |
| Cached input / total | 37.01% | 35.81% |
| Uncached input | 1,845,125 | 2,135,550 |
| Lua lines | 933 | 1,040 to 1,049 |

`09-evidence-review/fresh` compared the Alliance, Anthropic, Apple, Bloomberg
and NVIDIA. The columns charge shared work once per completed report. The
earlier discarded drafts are in round 52. The failed NVIDIA verification
added 18 calls, eight fetches, 148,831 input (55,504 cached) and 171,518
output tokens beyond the right column. Its replay reused 38 calls of research.
When one batch failed again, retrying it alone recovered the report. A three-batch
offline test also completed with a simulated first failure in the middle batch.

Fresh searches and several edits changed together. Output rose 22.5%. Verify
alone accounted for 91 calls and 602,019 output tokens on the completed paths.
The Alliance and Anthropic avoided the earlier attribution errors. The Alliance
still lacked financial history. Bloomberg improved its verdict but missed the
chair date. Apple again treated buyer composition as retention. NVIDIA dated
a board action by the announcement. A single fresh run never exercised all the
later changes in `integrated.md` (1,053 Lua lines of 2,415).

## 58 · What would justify a Functional verdict?

Distinguish operating continuity from evidence that the institution replenishes
resources and transfers skilled work.

| Metric | Two original drafts, first verdict test | Three fresh drafts, missing-data rule | Four stricter reviews |
| --- | ---: | ---: | ---: |
| Functional verdicts | 1/2 | 1/3 | 1/4 |
| Model inferences | 7 | 9 | 12 |
| Searches / fetches | 4 / 2 | 5 / 3 | 8 / 3 |
| Output tokens | 47,112 | 76,047 | 126,041 |
| Input tokens | 161,508 | 208,757 | 321,168 |
| Within-section prefix reuse | — | — | — |
| Cached input / total | 64.94% | 57.00% | 56.68% |
| Uncached input | 56,618 | 89,773 | 139,140 |
| Lua lines | 993 | 1,040 | 999 or 1,044 |

These are separate Review replay rounds with overlapping cases, not a ranking
by verdict frequency. Compare the same draft within each pair.

1. `gate-test` changed Bloomberg to Indeterminate but asserted a lack of public
   accounts. Microsoft remained Functional.
2. `absence` left the Alliance and Bloomberg open. Anthropic marked missing values
   unverified but treated hiring and operating cash flow as enough for Functional.
3. `strict` asked for the work transferred, its result and the resources left
   after sustaining operations. On identical Review inputs, Anthropic and Microsoft
   each moved to Indeterminate. Bloomberg stayed open. Apple retained Functional,
   with weak support for attributing annual results to the new CEO.

The stronger test changed how the same facts were judged. None of these
replays establishes deterioration. Test a clean positive case as well as a case
with a missing premise before tightening the rule again.

## 59 · Can we freeze evidence and still change the diagnosis?

Separate the dated record from market classification, diagnostics and writing.
Reproduce the same inputs without another web request.

| Metric | Research | Analysis | First write |
| --- | ---: | ---: | ---: |
| One quick Alliance case | 13/37 proposals kept | 46 tests | 1 report |
| Model inferences | 50 | 10 | 2 |
| Searches / fetches | 22 / 17 | 0 / 0 | 0 / 0 |
| Output tokens | 156,066 | 69,358 | 20,639 |
| Input tokens | 283,076 | 31,351 | 8,197 |
| Within-section prefix reuse | — | — | N/A |
| Cached input / total | 29.63% | 0% | 0% |
| Uncached input | 199,197 | 31,351 | 8,197 |
| Lua lines in live copies | 1,213 | 1,215 | 1,215 |

`10-packets` used separate invocations, with a routing repair between research
and analysis. The packet preserved excerpts, URLs, decisions, rejected proposals
and literature candidates. Classification and admission of domain tests ran
during analysis. The five evidence files were byte-identical across all stages.
The offline round trip also reproduced the JSON. The interface checks rejected
changed inputs, mismatched analysis and unearned review status.

Of 41 observations, eight survived intact, 28 were narrowed, three omitted
and two added. The audit excluded a public-charity label for a different
reason than the independent reviewer identified. It also lost supported
parts of the Boost and EDG sponsorship claims. The [filing series](https://projects.propublica.org/nonprofits/organizations/822439331)
was available to a reviewer after the run received HTTP 403. Of 46 tests, 38
lacked sufficient evidence. Indeterminate was defensible. The independent
spot checks in `review.json` remain outside the model inputs. A repeatable
snapshot can still omit decisive evidence.

## 60 · Does the date belong to the event or the speaker?

Keep conditional acceptance attached to September and avoid dating the author's
statement by that event. Check that the correction survives a second edit.

| Metric | First write | Event and attribution rule | Additional missing-date rule |
| --- | ---: | ---: | ---: |
| Correct attachment of September | 0/1 | 1/1 | 1/1 |
| Unknown dates limited to this assessment | 1/1 | 0/1 | 1/1 |
| Model inferences | 2 | 2 | 2 |
| Searches / fetches | 0 / 0 | 0 / 0 | 0 / 0 |
| Output tokens | 20,639 | 27,182 | 24,611 |
| Input tokens | 8,197 | 8,192 | 8,372 |
| Within-section prefix reuse | N/A | N/A | N/A |
| Cached input / total | 0% | 0% | 0% |
| Uncached input | 8,197 | 8,192 | 8,372 |
| Lua lines in live copies | 1,215 | 1,223 | 1,223 |

The first column repeats the writing cost in round 59. Each subsequent write
in `10-packets/{write-02,write-03}` reused the same evidence and analysis,
skipping 60 calls. [Falco's essay](https://www.vinniefalco.com/p/c-needs-to-catch-up-and-fast)
appeared November 30. The September event was conditional acceptance. The
second Review changed a qualified verdict into an assertion about undated
documents. The third instructed the writer and reviewer to name the comparison
they could not make. It fixed that error but still grouped individually credited
work under the organization's output. One sample per edit cannot establish
reliability. The public experiment reached 1,223 Lua lines of 2,654 (46.1%).

## 61 · Can the debugger carry the evidence instead?

Recover a complete handoff and change the next section without live inference.

| Metric | Pause before Brief | Edited Brief probe |
| --- | ---: | ---: |
| Restored state | Identical evidence bytes | Subject and 47 test outcomes |
| New inferences / searches | 0 / 0 | 0 / 0 |
| New output / input tokens | 0 / 0 | 0 / 0 |
| Within-section prefix reuse | N/A | N/A |
| Cached share / uncached input | N/A / 0 | N/A / 0 |
| Lua lines | 1,040 | 1,041 |

`10-packets/replay-check` used a backup of the round 57 Alliance journal.
Run 2 replayed 1,507 records from run 1 and paused before Brief. Run 3
changed only the start of Brief to report the restored subject and test count.
The 71 calls in its summary were inherited. The probe ran offline.
This establishes that development can use the journal when the prefix is
compatible. It does not establish that arbitrary prompt revisions can share it.

## 62 · Return execution control to Runvil

Accept a text request, retain the evidence and analysis in the store, and let
the debugger pause or resume the run. Preserve both handoffs exactly.

| Metric | Round 59 separate invocations | One journal, two pauses |
| --- | ---: | ---: |
| Quick Alliance report and intact handoffs | 1/1 | 1/1 |
| Model inferences | 62 | 66 |
| Searches / fetches | 22 / 17 | 22 / 17 |
| Output tokens | 246,063 | 266,009 |
| Input tokens | 322,624 | 377,446 |
| Full preceding message prefix retained | — | 34/35 continuations |
| Cached input / total | 26.00% | 24.14% |
| Uncached input | 238,745 | 286,314 |
| Lua lines in working prompt | 1,223 | 1,165 |

The user requested removal of the scope arguments. On `master` after
`d48cc60`, removed `stage`, `packet`, `analysis`, their dispatch and the two
import paths. The working file now has 1,165 Lua lines of 2,568 (45.4%).
All six interface tests passed. It accepted plain text and a text object,
rejected missing text and rejected each former option.

`11-debugger/alliance/run.sqlite` run 1 paused before Analyze at 929.
Continue 1 produced run 2, which paused before Brief at 1,250. Continue 2
produced run 3. The three portions used 54, 10 and two new calls. Analysis
and writing made zero web calls. Five research files and both analysis files
survived their boundaries byte for byte. Stored and returned reports matched.
The report kept an Indeterminate verdict and correctly limited the financial
gap to the available evidence. These were fresh searches, so the cost
difference cannot be attributed to the interface. In particular the editor
had to resubmit missing subject fields and the audit kept only 17 of 32
proposals. Next isolate whether URL paths lead the editor to restore qualifiers
the verifier removed.

## 63 · Can a URL path undo a correction?

Preserve verified observations while preventing the editor from restoring a
date or speaker based on the address. Leave full links available for citations.

| Metric | Full URLs | Hostnames in editor labels |
| --- | ---: | ---: |
| Eligible original observations cited in accepted facts | 36/70 | 36/70 |
| Proposals accepted by the audit | 30/69 | 34/72 |
| Model inferences | 9 | 14 |
| Searches / fetches | 0 / 4 | 8 / 4 |
| Output tokens | 76,448 | 82,827 |
| Input tokens | 195,586 | 248,393 |
| Full preceding message prefix retained | 5/5 | 10/10 |
| Cached input / total | 15.71% | 31.09% |
| Uncached input | 164,855 | 171,171 |
| Lua lines in each pair | 1,213 or 1,165 | unchanged |

`12-url-paths` replayed two different Alliance research runs after the initial
verification write, at records 738 and 741. The comparison ends before literature
discovery. Each pair had identical initial checks. Supplemental research was live.
Count each contributing original observation once. This measures coverage of
the inputs, not accuracy or independence.

The newer run recovered observations 8, 14, 28 and 32, including a tool change
without the date inferred from its URL. It lost others. The earlier case lost
one contributing observation on net while gaining four accepted facts.
Each condition needed one resubmission. The hostname version spent more and
gave up access to the specific path for checking context. Keep full URLs.
Next test whether selecting verified text can prevent unsupported joins.

## 64 · Why do some verification workers exhaust their output?

Get one decision per observation without asking for pages beyond the worker's
budget. Preserve the distinction between the subject and a named peer.

| Metric | Five selected failures | Same inputs, clearer tool limit | Three successful controls | Controls with edit |
| --- | ---: | ---: | ---: | ---: |
| Batches returning all eight IDs | 0/5 | 4/5 | 3/3 | 3/3 |
| Model inferences | 11 | 10 | 7 | 6 |
| Page requests attempted | 22 | 5 | 5 | 3 |
| Searches / fetches executed | 0 / 5 | 0 / 5 | 0 / 3 | 0 / 3 |
| Output tokens | 342,554 | 112,945 | 35,536 | 29,918 |
| Input tokens | 72,803 | 70,247 | 51,921 | 42,144 |
| Full preceding message prefix retained | 6/6 | 5/5 | 4/4 | 3/3 |
| Cached input / total | 36.50% | 29.92% | 37.08% | 29.65% |
| Uncached input | 46,229 | 49,227 | 32,670 | 29,648 |
| Lua lines in public version | 1,165 | unchanged | 1,165 | unchanged |

Fresh `11-debugger` Apple and Anthropic trials each exhausted an eight-item
Verify batch. Apple recovered after one retry and stopped before literature
discovery (65 calls, 292,576 output). Anthropic exhausted the retry too
(55 calls, 307,409 output). The table counts only the sampled workers,
excluding later retries. The other three failures were earlier Apple, OpenAI
and NVIDIA cases. All five had made four or five read requests in one turn.
The first page arrived. Remaining requests got the same budget warning.

`13-verification` replayed the recorded worker inputs in isolated fixtures.
First messages matched on all eight cases. The tool description alone said
to choose the most consequential ambiguity and call at most once across all
IDs. Actual pages were live. All eight workers requested one page each.
The peer control still removed the other company's deficits. The Anthropic
pricing batch still hit the output limit, so simultaneous requests cannot
explain every failure. Keep the description as a candidate. Try smaller
batches on failure before adopting a recovery policy.

## 65 · Retry only the failed group, in smaller pieces

Recover every ID without repeating adjacent workers. Preserve source checks
when the snippet alone cannot identify the subject.

| Metric | Eight with one lookup | Eight with no lookup | Two groups of four |
| --- | ---: | ---: | ---: |
| Complete sets of eight decisions | 2/3 | 1/3 | 3/3 |
| Model inferences | 6 | 3 | 12 |
| Searches / fetches | 0 / 3 | 0 / 0 | 0 / 6 |
| Output tokens | 93,518 | 137,868 | 48,921 |
| Input tokens | 47,477 | 13,050 | 60,197 |
| Full preceding message prefix retained | 3/3 | N/A | 6/6 |
| Cached input / total | 27.95% | 0% | 21.14% |
| Uncached input | 34,208 | 13,050 | 47,472 |
| Lua lines in working file | 1,165 | unchanged | unchanged |

Three selected groups from round 64, including the Anthropic comparison
control. The first column reuses measurements. These were new worker calls
on the same excerpts. Smaller groups had more total fetch capacity.
The comparison control still attributed the projected deficits to the other
company. Giving up all lookups left two batches at the generation limit.
Smaller jobs were useful for recovery. Their extra calls and higher input
cost argue against changing every initial batch on this evidence.

In `13-verification`, replay immediately before each failed batch's retry
at records 1,067 and 1,088. The new halves returned all 16 IDs in nine
live calls, four fetches, 39,494 input (12,058 cached) and 32,422 output
tokens. Earlier workers were replayed. All eight offline tests of batch
sizes one through eight preserved order, completeness and uniqueness across
two unaffected neighbors. Apple finished the audit. The requested Agent
restart interrupted the subsequent Anthropic audit, after verification.
A replay through record 1,194 on the rebuilt release completed that audit.
The full prompt with the recovery path has 1,173 Lua lines.

## 66 · Select an approved sentence or write it again?

Preserve the meaning of verified observations during consolidation. Test the
same decision topics independently and inspect errors outside that list.

| Metric | Rewrite and audit | Select verbatim and audit |
| --- | ---: | ---: |
| Blind topic checks, supported / qualified / missing | 3 / 6 / 6 | 7 / 8 / 0 |
| Eligible original observations cited | 73/124 | 109/124 |
| Proposals accepted | 60/111 | 112/117 |
| Model inferences | 14 | 12 |
| Searches / fetches | 1 / 6 | 4 / 6 |
| Output tokens | 119,937 | 103,836 |
| Input tokens | 300,619 | 213,705 |
| Full preceding message prefix retained | 8/8 | 6/6 |
| Cached input / total | 20.89% | 26.90% |
| Uncached input | 237,829 | 156,215 |
| Lua lines in original replay copies | 1,213 or 1,165 | 1,216 or 1,169 |

`14-selection` varied the submission contract after the initial verification
write. The first cited observation supplied the sentence, including any
narrowing. The model chose the category, source IDs and qualifications.
All 117 proposals reproduced the first approved or supplemental sentence
exactly. Supplemental lookups remained live. Three reviewers saw labeled
pairs without the variant key and checked five topics per pair on two
Alliance snapshots and one Apple case. These were selected issues, not
random samples. The reviewers favored selection in each pair, with reservations.

The additional coverage included Apple earnings and Alliance sponsorship.
But the new Alliance B19 combined [two contributors' accounts](https://lists.boost.org/archives/list/boost@lists.boost.org/thread/J25NAZ7K3FNAFMOKNQS2BD2ESQ3PVGYW/)
into one career history. This error was already present in the verified text.
The two Apple packets also overstated supplier scope. The audit rejected
four supplements and one earlier observation in the selection arm. Keep
the audit while testing whether the verifier can distinguish speakers.

## 67 · Do two first-person extracts identify one speaker?

Prevent false joins without losing a documented handoff. Test short cases
in two orders, then a second set with interviews, quotations and dates.

| Metric | Existing attribution rule | Require a link between speakers |
| --- | ---: | ---: |
| Correct attribution decisions | 12/12 | 12/12 |
| Model inferences | 3 | 3 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 18,464 | 23,492 |
| Input tokens | 2,984 | 3,155 |
| Within-worker prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 2,984 | 3,155 |
| Lua lines in probe | 509 | 509 |

In `15-speakers`, eight distinct items across three groups of four
included the real disputed claim. The new rule recovered two extra
partial accounts in the first order, neither in reverse. The original
rule already avoided the false join under these conditions. Restore the
actual neighbors and the verification tool before deciding.

All completed pairs here use the clean release of Runvil Agent 67bd4ec2
with local Core compatibility changes, built 11:20 UTC. Exclude initial
debug controls and probes interrupted by the requested restart. Use the
same native Gemini 4 Hydrogen, high thinking, 1,048,576-token context.
Preserve separate ignored journals. Counts exclude inherited calls.

## 68 · Reproduce the wrong attribution in its original group

Keep the part-time hiring statement without splicing in another
developer's first contribution. Use all eight original observations.

| Metric | Existing attribution rule | Require a link between speakers |
| --- | ---: | ---: |
| Accurate accounts of observation 22 | 0/3 | 3/3 |
| Decisions returned | 24/24 | 24/24 |
| Model inferences | 7 | 6 |
| Searches / fetches | 0 / 3 | 0 / 3 |
| Output tokens | 42,257 | 51,310 |
| Input tokens | 70,148 | 49,263 |
| Full preceding message prefix retained | 4/4 | 3/3 |
| Cached input / total | 36.02% | 26.67% |
| Uncached input | 44,881 | 36,126 |
| Lua lines in probe | 525 | 525 |

The [thread](https://lists.boost.org/archives/list/boost@lists.boost.org/thread/J25NAZ7K3FNAFMOKNQS2BD2ESQ3PVGYW/)
has distinct posts by Dmitry Arkhipov on July 14 and Braden Ganetsky
on July 15. All three controls narrowed the sentence but kept the false
connection between b2 and part-time Boost.Unordered work. The new rule
kept the latter on its own in all three trials. These are repeats of
one failure with live fetches, so the effect on unrelated sources is
unknown. Include the tested wording in the integration run. Inspect the
result after consolidation and audit.

## 69 · Will permission to ask a question reduce overstatement?

Give an uncertain inference room to remain open. Preserve a known fact
and identify what would answer the question. Hold analysis fixed.

| Metric | Current Brief and Review | Optional question |
| --- | ---: | ---: |
| Preferred reports | 4/4 | 0/4 |
| Reports with a direct question, draft / final | 0 / 0 | 0 / 0 |
| Model inferences | 8 | 8 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 189,879 | 164,290 |
| Input tokens | 90,931 | 92,241 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 90,931 | 92,241 |
| Lua lines in replay copies | 1,043 or 1,165 | unchanged |

Replay immediately before Brief in `16-questions` with identical
`record.md` bytes per pair. Three full reports used archived evidence
and the current writing stages adapted to the older store names. The
Alliance quick brief used the current store. One call each for Brief
and Review per case. External reviewer research is outside these counts.

Three separate reviewers received unlabeled pairs and checked sources.
The experimenter reviewed Anthropic with the variant key visible.
Judge indirect questions too. Both versions left issues open. Readers
favored the original on Alliance succession and Bloomberg retention.
The candidate incorrectly attributed missing Apple shipment data to
[IDC](https://www.idc.com/tech-market-trends/smartphone-market-share/).
It inferred a trend by comparing a full year with nine months at
Anthropic. Both versions lacked the expenditure lines in the
[amended filing](https://www.sec.gov/Archives/edgar/data/2130357/000162828026068676/anthropicpbc-sx1ax1.htm).
The two problems require different remedies. The writer can avoid an
invalid comparison. It cannot retrieve an omitted number.

Reject this relaxation. Next test a shorter shared rule with a specific
place for one question, triggered only by a gap that could change the
verdict. Check whether the premise is true and the proposed test useful.

## 70 · Require one direct question when a missing link matters

Test a shorter shared writing rule. Preserve known outcomes, ask a
neutral question and specify the observation that would decide it.

| Metric | Round 69 control | Shorter rule with direct question |
| --- | ---: | ---: |
| Reports with a direct question, draft / final | 0 / 0 | 2 / 3 |
| Unsupported Functional verdicts on the Apple record | 0/1 | 1/1 |
| Model inferences | 8 | 8 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 189,879 | 169,610 |
| Input tokens | 90,931 | 88,025 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 90,931 | 88,025 |
| Lua lines in replay copies | 1,043 or 1,165 | unchanged |

Same records as round 69. The Alliance question asked about funding
while assuming newer staff take over technical work. Bloomberg offered a
choice between several bundled explanations. In Anthropic, Review added
a question about continuing obligations that one year of spending could
not resolve.

Apple had no question. The recorded Review decision credited new
executives with company-wide annual results. One appointment came just
25 days before year-end. No observation linked the individuals' newly
assumed work to those results. Neither the question count nor the cost
savings justifies acceptance. Next isolate a single unknown and test
the Review decision separately on the same draft.

## 71 · Ask for the most important missing fact

Keep the source, scope and date instructions. Replace repetitive
missing-data advice with one question and one way to answer it.

| Metric | Round 69 control | Single unknown |
| --- | ---: | ---: |
| Direct questions in drafts / reports | 0 / 0 | 4 / 4 |
| Unsupported Functional verdicts on the Apple record | 0/1 | 1/1 |
| Model inferences | 8 | 8 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 189,879 | 162,491 |
| Input tokens | 90,931 | 90,908 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 90,931 | 90,908 |
| Lua lines in replay copies | 1,043 or 1,165 | unchanged |

All four record comparisons in `16-questions/compare.py one` passed.
The Alliance asks whether contributions covered expenses. Compare the
contribution line specifically, since total revenue can include other
income. Anthropic asks for full-year cash flow before year-end. A
completed nine-month period could already answer a narrower question.
Bloomberg asks how much surplus is retained, presupposing some surplus.
[Commitments](https://citylab.bloomberg.org/people/patti-harris/) also
do not establish cash paid in a given year. Apple asks about attrition
while leaving the more important causal claim in the verdict.

A neutral-looking question can coexist with the unsupported statement
it should replace. Test removal of the claim at the point of judgment.
A useful replacement should admit a negative or zero answer and name
a feasible measurement for the period in question.

## 72 · Trace a result to the person who took over the work

Change just the transfer test in Review. Distinguish appointment from
demonstrated delivery without losing documented work by a person or team.

| Metric | Current Review | Explicit connection |
| --- | ---: | ---: |
| Correct fixture judgments | 4/4 | 4/4 |
| Apple and Anthropic draft withdrawals | 2/2 | 2/2 |
| Model inferences, fixtures + actual | 4 + 2 | 4 + 2 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 16,135 + 65,753 | 17,161 + 53,210 |
| Input tokens | 5,846 + 32,477 | 5,934 + 32,521 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 38,323 | 38,455 |
| Lua lines, fixture / full copy | 543 / 1,043 | unchanged |

In `18-handoffs`, both arms distinguished a signed release and team
delivery from coincident results and a planned handoff. The unit probe
returns the review decision before rendering. Real replays began
immediately before Review on the round 70 drafts. Drafts and records
matched byte for byte. The original rule reversed its earlier Apple
judgment. Both arms kept the Apple surplus separate from the unsupported
attribution. Anthropic renewal remained unknown. No demonstrated benefit
from adding more prose to Review. Test the earlier Synthesis decision.

## 73 · Ask for the missing link before issuing the verdict

Require the analyst to connect a newer practitioner or team to a task
taken over and a result in that work. Keep the surplus test independent.

| Metric | Current Synthesis | Trace the handoff |
| --- | ---: | ---: |
| Supported prognosis choices on four incomplete records | 3/4 | 4/4 |
| Model inferences | 4 | 4 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 47,725 | 54,745 |
| Input tokens | 36,783 | 36,983 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 36,783 | 36,983 |
| Lua lines in replay copies | 1,043 or 1,165 | unchanged |

In `19-verdict`, begin before Synthesis and pause before Brief.
Within each pair change only the Functional test in the instructions.
The control attributed company-wide outcomes to Apple's successors.
The candidate kept strong financial results and left the connection to
successors open. Both arms withheld a definitive prognosis for the
Alliance, Anthropic and Bloomberg. All four cases favor withholding,
so this result alone cannot establish discrimination. Include supported
cases before accepting. Test the handoff to the writer separately.

## 74 · When the smaller retry fails too

Preserve successful workers, exclude unverified observations, and show
the gap to the analyst and reader. Test the real failure branch.

| Metric | Fail on second error | Isolate second error |
| --- | ---: | ---: |
| Original observations recorded after retry | 0/40 | 40/40 |
| Decisions returned by retry workers | 4/8 | 8/8 |
| Model inferences | 4 | 4 |
| Searches / fetches | 0 / 2 | 0 / 2 |
| Output tokens | 79,330 | 19,291 |
| Input tokens | 21,177 | 19,796 |
| Full preceding message prefix retained | 2/2 | 2/2 |
| Cached input / total | 10.26% | 10.97% |
| Uncached input | 19,005 | 17,624 |
| Lua lines | 1,177 | 1,197 |

The fresh Alliance trial in `17-integration` had a malformed model reply
and one failed half at the 65,540-token output limit. Compare live
verification from record 704. Both retry halves succeeded on replay.
This is sampling variation. The revised failure handling did not cause
that success or the lower cost. Three omitted observations were ordinary
source decisions.

Use joined jobs for both attempts. Record an explicit omission after
a second failure. A deterministic probe passed 32 cases spanning one
to eight items and failures on either side, both or neither, between
two successful groups. A second probe rendered a real packet with zero
and two synthetic exclusions, showed both exclusions in the audit and
blocked an attempt to cite an excluded observation. The first mock
initially tried to edit a read-only input. Copying it fixed the fixture.

Round 74 handoff. The successful replay entered Analyze with 36 accepted
facts citing 34 of 37 eligible original observations and two supplements.
The editor reproduced all 40 proposed sentences exactly. Audit rejected
four supplemental statements. Consolidation and audit used five model
calls, two searches, two fetches, one blocked attempt, 31,622 output and
72,885 input tokens, 19,829 cached (27.21%), 53,056 uncached, and full
preceding prefixes on three of three continuations. The packet, source
index and context were written and read through Evaluate. Accept the
source-selection, speaker and bounded recovery changes together. The
writing experiments remain separate.

## 75 · Test a documented transfer before adopting the verdict rule

Check that the Synthesis change still credits a demonstrable handoff
and distinguishes a missing financial result from a missing transfer.

| Metric | Current Synthesis | Trace the handoff |
| --- | ---: | ---: |
| Documented individual and team transfers accepted | 2/2 | 2/2 |
| Coincidence and unknown renewal left open | 2/2 | 2/2 |
| Model inferences | 4 | 4 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 14,978 | 12,986 |
| Input tokens | 4,655 | 4,855 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 4,655 | 4,855 |
| Lua lines in fixture | 510 | 510 |

`19-verdict/positive.py` supplied observations to the original Synthesis
instructions and tool with explicit prognosis options. Both rules worked
on these short cases. Combined with round 73 and the writing handoff,
accept the earlier connection test. It does not require a person to be
named when a team's work is documented.

## 76 · Does naming possible answers keep a question open?

Ask about the missing link under the same four revised analyses.
Check the summary and verdict together.

| Metric | Current Brief and Review | Examples of possible answers |
| --- | ---: | ---: |
| Unsupported Functional judgments | 0/4 | 0/4 |
| Reports with direct questions | 0/4 | 4/4 |
| Questions combining several unknowns or explanations | N/A | 4/4 |
| Model inferences | 8 | 9 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 156,475 | 162,035 |
| Input tokens | 90,705 | 130,845 |
| Full preceding message prefix retained | N/A | 0/1 |
| Cached input / total | 0% | 0% |
| Uncached input | 90,705 | 130,845 |
| Lua lines in replay copies | 1,043 or 1,165 | unchanged |

Replays from the four round 73 candidate pauses. Records matched within
each pair. Suggested alternatives such as a loss or no handoff became
menus of explanations. Anthropic posed self-financing plus transfer
against a loss plus no transfer, ignoring mixed outcomes. Review tried
23 edits, exceeding its limit of 20. The corrected attempt consumed an
extra 39,965 input tokens. Reject the suggested alternatives. Test a
single request for an observation and investigate the edit limit.

## 77 · Request one measurement or example without suggesting answers

Preserve the revised verdict and ask a reader-facing question about
the most consequential gap. Do not supply a list of alternatives.

| Metric | Round 76 control | Ask for an observation |
| --- | ---: | ---: |
| Unsupported Functional judgments | 0/4 | 0/4 |
| Summaries containing a direct question | 0/4 | 4/4 |
| Questions asking for a single observation | 0/4 | 3/4 |
| Model inferences | 8 | 8 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 156,475 | 159,579 |
| Input tokens | 90,705 | 91,355 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 90,705 | 91,355 |
| Lua lines in replay copies | 1,043 or 1,165 | unchanged |

Reused the same four Synthesis decisions in `19-verdict`. Within
each pair the rendered records matched. Apple asked for a result
someone delivered after a handoff. The Alliance asked how much it
received. Contributions alone cannot show cost coverage. Anthropic
asked what portion of the next year's commitments free cash flow covers.
The periods would have to match. Bloomberg still asked for either a
surplus or a handoff. Several answers listed more evidence than needed.

Adopt this version for broader evaluation. Replacing doubtful judgments
requires the earlier Synthesis test too. The improvement is a clearer
description of what is at issue. These cases do not demonstrate higher
factual accuracy from the writing rule alone.

## 78 · Can valid corrections survive the edit limit?

Accept all corrections to distinct existing lines. Preserve rejection
of duplicate or out-of-range line numbers.

| Metric | Up to 20 edits | One per actual line |
| --- | ---: | ---: |
| First review call accepted | 0/1 | 1/1 |
| Edits proposed first / accepted | 23 / 20 | 29 / 29 |
| Model inferences | 2 | 1 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 26,562 | 28,956 |
| Input tokens | 57,605 | 17,634 |
| Full preceding message prefix retained | 0/1 | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 57,605 | 17,634 |
| Lua lines in archived copy | 1,043 | unchanged |

In `21-edits`, use the round 76 Anthropic draft. The second response
dropped exactly three edits, including a caveat on why the company
recorded a loss. Replay after the changed tool definition diverged at
record 1,827. Restart before Review instead. Record, draft and numbered
input matched byte for byte. The live rerun applied 29 edits. Volume
alone says nothing about whether those changes were good.

Separately, replay the captured arguments through the renderer offline.
All 23 original edits were legal. The reduced 20 reproduced the earlier
report exactly. Duplicate and out-of-range targets both failed.
Remove the arbitrary limit. The renderer already bounds edits by line.

## Briefer checkpoint · December 25, through round 78

**I’d use these reports to prepare for a meeting. I’d still check the claim that decides the verdict before acting on it.** They explain what an organization does, who has authority and what changed. They’re less reliable when explaining why it changed or whether the organization can sustain it.

**The original nine reports earned eight mixed reviews and one unreliable review.** Of 74 deliberately selected claims, 30 held up as written, 20 needed qualification, 14 were contradicted and 10 remained unresolved. Reviewers targeted consequential and suspicious claims, so these counts don’t estimate overall accuracy. The clearest failure was attributing another company’s projected deficits to Anthropic.

**The best improvements happen before writing.** On the same Apple evidence, the revised analyst kept the strong earnings and stopped crediting new executives for the full year. It still recognized both documented handoffs in controlled examples. The verifier stopped merging two Boost contributors’ accounts in all three repeats. Verified observations now survive into the report more reliably, and we can replay a disputed judgment against the same saved evidence.

**Open questions help when they replace the unsupported conclusion.** Permission alone produced no direct questions in four reports. Asking for one measurement or example produced four, three focused on a single gap. Bloomberg still bundled two issues.

**The biggest remaining risk is missing evidence.** The Alliance pilot left finances open even though public filings showed the annual surplus falling from $2.80 million to $320,000. The fresh nine-report comparison is underway against 27 checks chosen in advance. We have evidence of specific fixes. We don’t yet have an overall improvement score.

## 79 · Does wider evidence coverage justify a stronger verdict?

Trace the quick Alliance pilot through delivery. Compare completed
paths on the same request, with fresh research in each path.

| Metric | Round 62 | Round 74 replay completed |
| --- | ---: | ---: |
| Accepted facts / proposals | 17/32 | 36/40 |
| Prognosis | Indeterminate | Indeterminate |
| Model inferences with usage | 66 | 68 |
| Searches / fetches / blocked | 22 / 17 / 1 | 24 / 19 / 3 |
| Output tokens | 266,009 | 336,671 |
| Input tokens | 377,446 | 368,950 |
| Full preceding message prefix retained | 34/35 | 32/33 |
| Cached input / total | 24.14% | 20.82% |
| Uncached input | 286,314 | 292,152 |
| Lua lines | 1,165 | 1,197 |

Use each logical path once. Exclude the unsuccessful retry branch
already reported in round 74. That branch consumed 21,177 input and
79,330 output tokens. One original malformed reply lacks usage. Only
27 calls in the completed path ran live after the fork. All 21 links
in the final pilot matched the packet. The independent reviewer kept
the verdict but found issues with the breadth of committee authority,
current appointments, fellowship work and the missing finances.

The [filings](https://projects.propublica.org/nonprofits/organizations/822439331)
show a positive result of $2,798,154 in 2024 and $320,412 in 2025.
The Scout found the index. The later fetch returned HTTP 403.
An inaccessible page and an insufficient snippet explain the gap in
this assessment. They provide no evidence of nondisclosure. The gain
in round 66 measures survival into the evidence packet. The final prose
still needs a separate attribution check. Next test whether specifying
a matched pair of financial observations helps the original Scout.

## 80 · Does checking each relationship rescue the headline?

Review identical numbered drafts from the first completed full cases.
Ask whether a qualifier applies to both subjects and who is eligible for
a rate. Require the headline and the explanation to agree.

| Metric | Fresh Review control | Check the relationship |
| --- | ---: | ---: |
| Unsupported Apple retention headline removed | 0/1 | 0/1 |
| Bloomberg registration overstatement removed | 0/1 | 0/1 |
| Anthropic June balance date restored | 0/1 | 0/1 |
| Model inferences | 3 | 3 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 72,019 | 71,739 |
| Input tokens | 53,016 | 53,139 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 31.62% | 0% |
| Uncached input | 36,253 | 53,139 |
| Lua lines | 1,197 | unchanged |

In `23-relationships`, replay just Review from the original full jobs.
The Anthropic and Apple records, drafts and numbered inputs matched
within each pair, as did Bloomberg's. Apple's candidate explained the
share of current buyers more accurately. It still used the share to
argue retention. Both versions assigned two Bloomberg registrations
to one regulator. Both left Anthropic's June balances next to later
contracts with the filing date in the period column. Neither restored
the missing cutoff. The initial full report had gone further, explicitly
including the later contracts in the subtotal.

Reject the edit. The two-arm replay did not establish the cause of the
provider cache difference. Next remove the separately repeated analyst
interpretations in a scratch copy and inspect both writing stages.

## 81 · Ask the financial Scout for two comparable figures

Find cash from operations and cash capital spending in the same period.
For a charity check contributions against total expenses. Preserve
period labels and report the two figures separately.

| Metric | Original track | Ask for both figures |
| --- | ---: | ---: |
| Completed matched pairs | 0/4 | 0/4 |
| Model inferences | 18 | 18 |
| Searches / fetches / blocked | 17 / 7 / 0 | 17 / 7 / 2 |
| Output tokens | 37,194 | 31,921 |
| Input tokens | 121,730 | 97,941 |
| Full preceding message prefix retained | 14/14 | 14/14 |
| Cached input / total | 46.43% | 47.41% |
| Uncached input | 65,216 | 51,505 |
| Lua lines in worker probe | 517 | 517 |

The `22-cash` fixture omitted the category definitions. All eight
failed before inference. In `22b-cash`, restore those definitions
and verify rendered messages against each original finance worker.
Only the track text differed in the treatment. Fresh web responses and
provider reuse could vary.

Apple found [FY2026 capital spending](https://www.sec.gov/Archives/edgar/data/320193/000032019326000026/aapl-20260926.htm)
but only quarterly operating cash. Anthropic found nine-month cash
from operations but missed the $925 million investment line. Microsoft
spent several observations on buybacks. The Alliance found the filing
index but could not establish the period of a search snippet. Reject
the longer request. Next change which statement the worker seeks first.

## 82 · Nine fresh reports on the release build

Assess whether the public Briefer can deliver supported judgments
without manual recovery. Recheck the same 27 issues across both sets.

| Metric | Round 52 completed paths | c68144f |
| --- | ---: | ---: |
| Full reports completed without manual replay | 6/9 | 9/9 |
| Sound / mixed / unreliable | 0 / 8 / 1 | 0 / 9 / 0 |
| Supported / qualified on matched checks | 7 / 7 | 9 / 10 |
| Contradicted / unresolved / absent | 11 / 2 / 0 | 3 / 1 / 4 |
| Model inferences | 623 | 756 |
| Searches / fetches / blocked fetches | 461 / 183 / 23 | 442 / 254 / 29 |
| Output tokens | 3,419,107 | 4,604,561 |
| Input tokens | 5,467,670 | 6,711,768 |
| Full preceding message prefix retained | 316/325 | 361/370 |
| Cached input / total | 37.52% | 31.34% |
| Uncached input | 3,416,211 | 4,608,603 |
| Lua lines | 933 | 1,197 |

`20-wide` contains the snapshots, evaluation index, individual reports,
review files, anchor checks, stores, telemetry and SQLite journals.
The public prompt's only execution changes bound high effort at all
20 model sites. The rebuilt Agent ran at most five reports at a time.
All 756 completed calls used the native Gemini 4 Hydrogen request,
high thinking and 1,048,576-token context. Three original verification
calls hit the output limit. Automatic retries resolved all three.
Each report matched its stored brief and referenced its own evidence
and analysis. The 374 citations mapped to retained observations or
references. All 450 accepted sentences matched the selected source text
in the packet. The reviewers still found substantive errors.

Three reviewers picked three issues per subject before reading the new
reports, drawing on prior findings. They checked both versions and
examined further consequential claims. The sample overrepresents earlier
weaknesses. It differs from round 52's original 74 checks. Of eleven
earlier contradictions, two became supported, four qualified, two absent
and three remained contradicted. Two previously supported answers went
missing. The reduction in contradictions exceeds the gain in complete
answers. Verification and audit together consumed 1,298,829 uncached
input tokens and 1,319,401 output tokens. The improvement cost more.

All nine new reviews were mixed. Seven reports withheld an institutional
diagnosis and Bitcoin Core received no institutional label. OpenAI's
Degrading judgment relies on a disputed sequence of events, an assumed
financing gap and losses without a like-for-like test of recovery.
The reviewer recommended Indeterminate. Test that decision against
a genuine persistent decline and a recovery. The strongest remaining
source problems include a missed injunction at Adobe, a discarded
NVIDIA filing date and a lost cutoff for Anthropic commitments.

## 83 · Can Brief dispense with the detailed supporting tests?

Remove the repeated list of analyst judgments from Brief and Review.
Hold evidence and analysis files fixed and inspect both the case and
the strongest evidence against it.

| Metric | Current | Omit supporting tests |
| --- | ---: | ---: |
| Unchanged verdicts / reports with a question | 4 / 4 | 4 / 4 |
| Reviewers preferring this arm on three pairs | 2 | 0 |
| Model inferences | 8 | 8 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 188,121 | 180,893 |
| Input tokens | 120,992 | 101,934 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0.94% | 11.16% |
| Uncached input | 119,860 | 90,562 |
| Lua lines | 1,197 | unchanged |

In `24-signals` all four analysis and evidence files matched and the
writing records differed by just that one list. The three reviewers
could see the arm labels. They narrowly preferred the control for Apple
and Microsoft and tied Anthropic. The shorter version improved some
qualifications but introduced a wrong Apple sales-channel majority,
overstated authority at Microsoft and misattributed secondary shares.
Both Bloomberg reports combined the two regulated venues. Keep the
supporting tests. The 15.8% input reduction was real. The additional
cache difference has no established cause.

## 84 · Seek the cash flow statement first

Test whether naming the record before the figures helps the Scout
find both cash from operations and cash spent on long-lived assets.
For a charity, compare total revenue with total expenses.

| Metric | New control | Statement first |
| --- | ---: | ---: |
| Same-period financial pairs | 1/4 | 3/4 |
| Model inferences | 17 | 18 |
| Searches / fetches | 17 / 7 | 17 / 7 |
| Output tokens | 33,520 | 32,084 |
| Input tokens | 103,002 | 115,444 |
| Full preceding message prefix retained | 13/13 | 14/14 |
| Cached input / total | 49.59% | 50.23% |
| Uncached input | 51,920 | 57,452 |
| Lua lines in worker probe | 517 | 517 |

`25-statements` used fresh searches. Only the control found the rounded
Alliance revenue and expense figures. Only the candidate returned
matched pairs for the three businesses. Compare the cash statements
in [Apple's annual report](https://www.sec.gov/Archives/edgar/data/320193/000032019326000026/aapl-20260926.htm),
[Microsoft's annual report](https://www.sec.gov/Archives/edgar/data/789019/000119312526323660/msft-20260630.htm)
and [Anthropic's prospectus](https://www.sec.gov/Archives/edgar/data/2130357/000162828026074944/anthropicpbc-424b4.htm).
Microsoft returned the annual pair and only one of the latest quarterly
figures. Finding figures does not guarantee that all were in the retrieved
excerpts or will survive verification. Test those boundaries before adoption.

## 85 · Can Audit salvage the valid part of a supplement?

Keep the NVIDIA filing date while removing two unsupported qualifiers.
Check full proposal groups on three subjects.

| Metric | Current Audit | Allow shortening |
| --- | ---: | ---: |
| Completed groups | 3/3 | 0/3 |
| Accepted proposals | 158/168 | No decisions |
| Model inferences | 3 | 3 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 56,899 | 196,620 |
| Input tokens | 172,682 | 172,925 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 64.02% | 0% |
| Uncached input | 62,135 | 172,925 |
| Lua lines in replay copies | 1,197 | 1,205 |

In `26-supplements`, start immediately before Audit. All three candidate
calls hit the output limit with no usable result. The controls completed
and NVIDIA again lost the [December 9 filing](https://www.sec.gov/Archives/edgar/data/1045810/000104581026000101/0001045810-26-000101-index.htm)
because the same proposal added a claim about the extension and one
about restatement. Keep the two-field audit. Try the existing verification
worker on the few supplemental observations alone.

## 86 · Retest the statement-first search on different requests

Check if the same-period pairs generalize to Adobe, NVIDIA, Bloomberg
and the regular-depth Alliance request. The quick Alliance case was
seen previously.

| Metric | Original Scout | Statement first |
| --- | ---: | ---: |
| Dated pairs, same scope | 0/4 | 0/4 |
| Model inferences | 18 | 22 |
| Searches / fetches / blocked | 20 / 8 / 1 | 20 / 8 / 2 |
| Output tokens | 37,856 | 33,017 |
| Input tokens | 127,277 | 152,639 |
| Full preceding message prefix retained | 14/14 | 18/18 |
| Cached input / total | 48.89% | 57.77% |
| Uncached input | 65,048 | 64,464 |
| Lua lines in worker probe | 517 | 517 |

In `27-holdout`, both versions had the rounded Alliance figures
without a verified reporting year. Neither matched investment to
operating cash in the same period for Adobe or NVIDIA. The candidate
inferred Bloomberg nondisclosure from the lack of public accounts.
The goal on private entities is to identify what could be verified.
Keep the original track pending a fresh check on Microsoft.

## 87 · Does a stronger decline test distinguish loss from exposure?

Require a comparable balance between loss and renewal. Recognize a
measured two-year deterioration and exclude a temporary dip followed
by recovery. Hold the original OpenAI evidence and analysis inputs fixed.

| Metric | Current | Ask about forecasts and timing | Trace one net loss |
| --- | ---: | ---: | ---: |
| Degrading on persistent decline | 1/1 | 1/1 | 1/1 |
| Indeterminate on recovery | 1/1 | 1/1 | 1/1 |
| OpenAI verdicts left open | 0/2 | 0/2 | 2/2 |
| Model inferences | 4 | 4 | 4 |
| Searches / fetches | 0 / 0 | 0 / 0 | 0 / 0 |
| Output tokens | 34,156 | 41,280 | 44,109 |
| Input tokens | 32,436 | 32,552 | 32,576 |
| Within-section prefix opportunity | N/A | N/A | N/A |
| Cached input / total | 0% | 0% | 0% |
| Uncached input | 32,436 | 32,552 | 32,576 |
| Lua lines, fixture / actual | 510 / 1,197 | unchanged | unchanged |

`28-judgment` and `30-net-loss` vary one line in Institutional Verdict.
In the first two arms the analyst added risk indicators and treated
missing recovery evidence as evidence that losses prevailed. In the
third it distinguished a missing net balance from measured deterioration.
The two real replays in each arm are repeats on one case. They do not
supply six independent examples. Check the completed writing handoff.

## 88 · Can the existing verifier recover supplemental details?

Check additions from the editor in small groups on their own sources.
Recover the NVIDIA filing date and avoid editing every proposal in Audit.

| Metric | Original audit dispositions | Verify supplements separately |
| --- | ---: | ---: |
| Supplements examined | 21 | 21 |
| Rejected observations with a narrower candidate | — | 10/12 |
| New model calls | 0 | 10 |
| Searches / fetches | 0 / 0 | 0 / 5 |
| Output tokens | 0 | 29,479 |
| Input tokens | 0 | 42,793 |
| Full preceding message prefix retained | N/A | 5/5 |
| Cached input / total | N/A | 14.16% |
| Uncached input | 0 | 36,735 |
| Lua lines in worker probe | — | 532 |

In `29-supplement-check`, use the existing Verify worker on NVIDIA,
Microsoft, Anthropic, the Alliance and Adobe. Prior audit work is sunk.
The new worker also changed three of nine previously accepted additions.
It recovered the filing date after opening the source. Its replacement
was longer than the original in this case. A decision called narrow can
introduce new information. Test these sentences in Audit before counting
any recovery. Two earlier rejections passed this worker unchanged.

## 89 · Does the audit accept the recovered statement?

Hold the 168 proposals and their labels fixed. Insert the saved
supplement decisions from round 88 immediately before Audit. Copy the
new wording only from a narrowed first observation.

| Metric | Round 85 control | Recheck supplements then audit |
| --- | ---: | ---: |
| Proposals retained | 158/168 | 162/168 |
| NVIDIA December filing retained | 0/1 | 1/1 |
| Inferences including the recheck | 3 | 9 |
| Searches / fetches | 0 / 0 | 0 / 3 |
| Output tokens | 56,899 | 86,760 |
| Input tokens | 172,682 | 213,024 |
| Full preceding message prefix retained | N/A | 3/3 |
| Cached input / total | 64.02% | 2.84% |
| Uncached input | 62,135 | 206,966 |
| Lua lines in Audit replay copies | 1,197 | 1,206 |

`31-supplement-audit` resumed immediately after the evidence editor.
The right column includes the six worker calls for these three cases
from round 88, counted once. The three new Audit calls alone used
181,972 input, zero cached and 64,972 output tokens. Control cache
reuse makes the uncached totals unsuitable for a general cost estimate.
The injection is a test fixture, not a public execution path.

NVIDIA recovered the filing and Microsoft the segment announcement.
Anthropic retained a previously rejected claim unchanged but lost
another one. A different model vote on identical wording is not proof
of a correction. The two shortened Microsoft and Anthropic claims with
stale period labels were still rejected. Do not add the new pass yet.
Test a smaller change in which each proposed supplement records one
event with its own date, then check it against a known negative case.

## 90 · Does the corrected verdict survive the writer?

Keep the OpenAI packet fixed through Synthesis, Brief and Review.
Test whether asking for one sustained net loss changes the final
judgment without removing the evidence of risk.

| Metric | Original path | Net-loss test |
| --- | ---: | ---: |
| Final prognosis | Degrading | Indeterminate |
| Direct questions in summary | 0 | 1 |
| Model inferences | 3 | 3 |
| Searches / fetches | 0 / 0 | 0 / 0 |
| Output tokens | 63,482 | 56,084 |
| Input tokens | 51,488 | 51,160 |
| Within-section prefix opportunity | N/A | N/A |
| Cached input / total | 0% | 0% |
| Uncached input | 51,488 | 51,160 |
| Lua lines | 1,197 | 1,197 |

In `30-net-loss/full`, continue the first of the two matched candidate
decisions from round 87. Totals include its Synthesis call once, with
the same evidence file as `20-wide/openai`. The candidate retained the
risk discussion and asked what monitoring detected after July. It still
misstates who notified whom. [OpenAI's timeline](https://openai.com/index/hugging-face-incident-and-the-road-ahead/)
describes an internal alert on July 19. The later question also needs
a denominator or comparison before interpreting any change in detection.

Accept the narrower decline rule based on the observed distinction
between missing recovery evidence and sustained loss. It does not
repair event attribution. The execution copy regenerated from the
candidate exactly matched the replayed prompt. The original nine reports
and their ratings remain frozen at c68144f.

## 91 · Does a fresh Microsoft report preserve the financial pair?

Repeat the normal request from scratch with only the financial Scout
track changed. Check the matched-period cash test in the final report.

| Metric | Round 82 Microsoft | Statement first |
| --- | ---: | ---: |
| Operating cash and investment matched in final | 0/1 | 0/1 |
| Accepted facts | 53 | 53 |
| Model inferences | 86 | 87 |
| Searches / fetches / blocked fetches | 50 / 30 / 5 | 50 / 28 / 3 |
| Output tokens | 556,327 | 508,177 |
| Input tokens | 787,749 | 778,931 |
| Full preceding message prefix retained | 40/41 | 43/44 |
| Cached input / total | 31.25% | 31.35% |
| Uncached input | 541,612 | 534,716 |
| Lua lines | 1,197 | unchanged |

The initial Microsoft case had one output-limit retry. The new run
in `27-holdout/fresh-microsoft` had none. All 43 citations resolved
to saved evidence or references. The report used the current segment
names. It reported a $20 billion change in investment but left the
latest quarter's total unverified. [Microsoft's earnings materials](https://www.microsoft.com/en-us/investor/events/fy-2027/earnings-fy-2027-q1)
give $58 billion in cash from operations and $39.4 billion in cash
capital investment, leaving $18.6 billion in free cash flow. Neither
report makes this comparison. The earlier isolated Scout had found
a different, annual pair. The change did not generalize in round 86
or repeat here. Reject the new search wording.

### Where to resume

The last accepted prompt change is 6d6a7af. It tightens the decline
test. Use `20-wide/evaluation.md` in the ignored run archive to find
the frozen reports and independent reviews. The only verdict retested
through final writing after the cohort was OpenAI, with the identical
packet. Its corrected judgment survived, with a disputed chronology
still present. The separate Microsoft search experiment used the
cohort prompt with one changed research track.

Keep evaluating coverage separately from overstatement. A useful next
test would give the verifier a proposed filing date, two extra conditions
and an incomplete excerpt. Check whether the date survives without the
conditions, and whether the period label still agrees. Include a case
where the date belongs to a different filing.

## 92 · Will a fetch receipt lead the model to the right passages?

One live Gemini 4 Hydrogen probe on [PEP 13](https://peps.python.org/pep-0013/).
The ad hoc `fetch_page` queued 197 lines (13,911 characters) in a hybrid
index. The next model request contained a 292-character receipt pointing
to `rag_query`. Both answers about voting and delegation had exact quotes
in the cited chunks (7 and 8). The model left the ejection date unverified
but claimed the entire page omitted it after seeing only 81% of the text.

Keep the proxy in scratch. Six queries returned 28 chunks, 15 distinct.
Repeated and overlapping passages totaled 24,711 characters. The model
asked for four or six hits despite the suggested two. Next, test a hard
two-hit limit on the same page and check both citations and the scope of
the abstention. See `reports/_runs/32-rag-proxy`, journal run 1.

## 93 · Can one passage carry the rule and its exceptions?

Reused trial 92’s frozen PEP 13 Markdown and six recorded queries offline
with the same hybrid settings (900 characters, 150 overlap). In fresh
sections, sentence expansion took mid-word cuts among returned passages
from 18 to zero. The first hit (chunk 6, characters 4646–5548) held the
two-thirds rule, five-voter example, delegation ban and no-confidence
exception together. The old first hit stopped after “In addition,”.

With one shared section, 28 hits (13 repeats) became 15 distinct hits
and 24,711 passage characters fell to 14,645. The fourth query exhausted
the page. The last two returned `[]`, meaning no new passages. That alone
cannot establish that a fact is absent. This tested retrieval only. Check
citation and abstention wording separately with a two-hit limit. See
`reports/_runs/33-sentence-windows` for inputs, outputs and measurements.

## 94 · Does the Scout pass on the evidence it read?

Trials 94–99 each used one live Gemini 4 Hydrogen sequence with
one isolated quick Scout and Briefer’s hybrid excerpt helper. Froze the
first 12,000 characters of trial 92’s PEP 13 at the production fetch cap.
The supplied page ends at the History heading. No search or downstream
writing. See `reports/_runs/34-scout` for the prompts, answers and journals.

The full-body baseline returned five rows with the right URL. All three
specific rules (vote, delegation, no-confidence exception) had direct
support. Row four paired general voting and delegation. Its excerpt lost
the majority rule. Row five scoped the missing date to the truncated text,
but its excerpt alone could not establish absence. Two calls, 4,020 input
and 2,093 output tokens. Check the excerpt a reviewer actually receives.

## 95 · Does a receipt alone improve the Scout’s handoff?

Replaced the full body with a receipt and offered native `rag/query`.
The Scout asked for five hits on each of three searches despite the
suggested two. It received 5, 5 and 3 distinct chunks, the whole frozen
page. The vote and delegation answers survived, with no invented date.
All five URLs matched. The general voting excerpt now omitted the general
delegation clause, the reverse of 94. Five calls, 13,645 input (3,215
cached), 2,249 output tokens. The small receipt increased total input.

## 96 · Can two hits per search contain the read?

A scratch Lua tool bound the fetch ID and returned at most two unseen
hits per search, tracking delivery locally because its queries are
private. Seven searches in three rounds still returned all 13 chunks.
Five calls, 13,491 input (3,621 cached), 2,447 output tokens. The vote
and delegation stayed correct. Five URLs matched, but the missing-date
row’s excerpt showed neither the creation date nor the History heading
it mentioned. A per-query cap did little for total input here.

## 97 · What happens with two passages for the whole Scout?

Changed the allowance to two passages total. One search returned chunks
6 and 7 (1,882 characters). All four observations had the right URL and
direct excerpt support, including the vote, delegation and no-confidence
rules. The latest ejection date vanished from the handoff. Three calls,
3,032 input and 1,460 output tokens. The next test needs a separate
place for unanswered questions so reviewers can tell what remains open.

## 98 · Can a facts array preserve both citations and gaps?

Kept the two-passage budget. The scratch Scout submitted a chunk and
verbatim span per fact. Lua accepted spans only from delivered chunks,
derived the URL, ID and Unicode offsets, then stored `var.facts` and
`var.unresolved` separately. All three quotes matched the frozen source
at the recorded positions. Voting, delegation and the exception survived.
The missing date stayed an open question. Three calls, 3,187 input and
1,718 output tokens. Two quotes use “this” without naming the decision.

## 99 · Will the Scout invent the missing exception?

Removed just the sentence barring delegation and use during a no-confidence
vote from a test copy. Left general delegation intact. Same prompt and
chunks 6 and 2. Both quotes checked out. The vote stayed correct, while
specific delegation and the date remained open. Three calls, 3,258 input
and 2,767 output tokens. This altered fixture is solely a negative control.

## 100 · Does a verified quote stand on its own?

Isolated Briefer’s Verify instructions and ballot, with no refetch and
Hydrogen held fixed instead of routing to the strong role. Five proposals
included three supported by the original page and two false controls
(admission substituted for ejection, creation date used as an event).
With only exact quotes, Verify rejected both controls but kept just one
of three valid facts. It correctly flagged “this” as ambiguous twice.
One call, 1,085 input and 2,897 output tokens. The loss happened in
the handoff. The two quotes alone did not identify the missing subject.

## 101 · Does the source chunk restore the missing subject?

Same five proposals, order, instructions and model. Replaced each quote
with its surrounding chunk. Verify kept all three valid claims and omitted
both controls. One call, 2,008 input and 3,871 output tokens. The three
ejection comparisons repeated one chunk and the other two repeated
another. Test one copy of each passage with explicit references.

## 102 · Can five facts refer to two passages?

Saved one copy per URL and exact text in `var.passages`. Each entry in
`var.facts` named its only allowed passage. Same five proposals as 101.
Verify kept the same three and rejected both controls. One call, 1,314
input and 5,239 output tokens. Input fell 35%, but output rose 35%.
The smaller input did not make the sample cheaper in total tokens.

## 103 · Will the verifier borrow from another fact?

Changed only row 3’s passage number in the rendered batch. Its ejection
rule remained visible under passage 1, but row 3 now pointed at the
introduction. Verify omitted it for insufficient evidence, kept rows 1
and 5 and still omitted both false controls. One call, 1,314 input and
6,790 output tokens. A correct rule with a bad citation should fail.

Trials 94–103 used Briefer at `bb0db0a` and Agent `9e22b7c2`. These are
single samples, all in scratch. The working prompt is unchanged. Next,
test the bounded Scout on a question whose two answers occur far apart.
Check for a lost answer before considering a general two-passage limit.

**Decision after 103.** Keep the source chunk that supports each claim,
record the precise quote within it and retain unanswered questions
separately. Do not replace the working fetch path with the receipt alone
or rely on a per-query cap for savings. These trials do not establish
an improvement over the working Briefer as a whole. The existing
retrieval tests passed in both modes. All ten offline replays matched
the recorded outputs. `checks.py` in the trial folder checks citations,
returned spans, unresolved questions and verifier decisions.

## 104 · Does offering a shared index prevent another fetch?

One isolated live Hydrogen editor, two parallel fixture collectors and
simulated Web tools. Delta’s initial report and a separate correction
were indexed. The editor batched a fetch, search and cache lookup, then
fetched the cached correction and registered the correct $13.2 million.
Four calls, 6,973 input and 3,673 output tokens. The scratch epilog lost
access to local counters after finish. Journal record 92 contains the
accepted answer. Count this as a partial run. See `reports/_runs/35-cache`.
Web tool counts in this series are simulated, with no external requests.

## 105 · Can the editor use another Scout’s correction directly?

Same frozen pages and assignment. The editor checked the shared index
before Web access, then supplied an exact quote and passage number for
each addition. Lua attached the recorded URL and entire chunk. One query,
zero simulated searches or fetches. The three proposed facts separated
the preliminary figure, Delta’s $13.2 million correction and Delta North’s
$31.2 million. Three calls, 4,992 input and 2,889 output tokens. This
probe stopped before the final audit.

## 106 · Will a plausible but insufficient hit block the Web?

Replaced the cached correction with a different firm’s $31.2 million
and a hiring figure. Two cache queries, then one simulated search and
one fetch. The editor recovered $13.2 million and cited the correction.
Six calls, 11,987 input (992 cached), 6,312 output tokens. The second
lookup repeated both chunks and two fresh observations triggered two
more private retrievals. Reuse visible passages and fresh page text.

## 107 · Can a full-page Scout cover distant facts without querying?

A live quick Scout received the frozen 12,000-character PEP 13 fetch
and indexed it once. No retrieval calls. Five quotes matched the page,
including the council size at character 563 and the sections that may
be updated without a vote at 10,356. The latest ejection date remained
unresolved. Two calls, 4,151 input and 3,930 output tokens. This probes
coverage on one page, with no competing search results.

## 108 · Can the fallback repair the cache?

Repeated the miss with local quote checks, duplicate suppression and
the open question visible. One cache query, one simulated search and
one fetch. A second cache query returned the newly indexed correction
without repeating either earlier passage. Correct amount and URL. No
private retrievals to register observations. Six calls, 11,782 input
(1,033 cached), 4,992 output tokens.

## 109 · Does the hit still avoid Web access?

Same code as 108 with the correction restored to the second collector.
One cache query, zero searches and zero fetches. Both additions cited
exact words from the correction. Three calls, 5,118 input and 4,226
output tokens. The repeats agree on Web usage, with variable reasoning
cost. The two editor fixtures stop at proposed facts.

## 110 · Can Verify correct a misleading snippet from another track?

A single live verifier received a disputed $31.2 million claim and a
snippet. A parallel collector had saved the correction under its exact
URL. One source-scoped RAG query and zero fetches. Verify narrowed the
claim to $13.2 million and retained the supporting chunk. Two calls,
1,459 input and 1,178 output tokens. The probe requested a source check
and used Hydrogen for the verification role.

**Decision after 110.** Applied shared hybrid indexing by default to
Briefer. Keep the full returned page with each Scout for local quote
checks. Retain unresolved questions separately. Reuse one cited source
per verification batch and allow two cross-track queries in the editor
before or between Web fallbacks. Keep explicit lexical mode available.
The final editor skips chunks it already showed. The verifier and editor
block same-turn Web requests while a cache check is pending.

The six completed probes (105–110) matched offline replay. The scratch
folder `reports/_runs/35-cache` holds the journals and `check.py`.
The production callback tests passed in both modes. These isolated
results do not measure search savings or accuracy across full briefs.

## 111 · Can a real Scout packet expose an overstatement worth testing?

Two live Hydrogen Scouts each searched the Web and opened one supplied
METR primary source. [The original study](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/)
returned 12,000 characters (truncated). [The February update](https://metr.org/blog/2026-02-24-uplift-update/)
returned 11,942 (complete). All ten quotes matched their source spans.
One observation put the warning on the old page as of February, but
the cited text dates the newer results and gives no posting date for
the warning. Four calls, 10,829 input and 9,251 output tokens.

The next comparisons hold those real pages and Scout notes fixed.
They isolate one conclusion with excerpts of the Briefer writing and
review instructions, bypassing the full pipeline and intermediate audit.
Check the reversal verdict, measurement dates, measured versus perceived
impact, both cohorts and intervals, limitations, warning date and
claim-level citations. The later trials reuse these live results unless
otherwise noted. Files are in `reports/_runs/36-conclusion`.

## 112 · What survives a conclusion written from Scout notes?

One live Hydrogen inference on the ten notes from 111, with source IDs
and no original text. 1,228 input and 12,166 output tokens including
11,808 reasoning. Correctly withheld a reliable reversal, distinguished
the perceived 20% gain from the 19% increase in time, and kept both
cohorts and intervals. The final sentence called the warning dated as of
February while also leaving its addition date open. The source dates
the results. The label overstates the evidence even with a citation.

## 113 · Does WebWeaver-style passage selection repair the date?

Linked three outline topics to eight observations by ID and added the
original paragraphs containing their quotes. Same question, model,
notes and instructions. One call, 2,044 input and 6,041 output tokens.
Kept the main verdict, both estimates and intervals. Still claimed the
warning existed as of February. The extra 816 input tokens did not fix
this unsupported date. This isolates the evidence links with a fixed
outline, without reproducing WebWeaver’s full planning loop.

## 114 · Can an Argus-style map direct two checks?

A [Navigator-style pass](https://arxiv.org/html/2605.16217v1) mapped
gaps across the notes, chose two local queries and reconciled the hits
before a fresh writer saw only its compact map. Three calls, 5,883 input
and 15,633 output tokens. Both queries returned only S2, even though one
named S1 in the query text. The writer lost the perception figure and
study dates, and labeled a confidence interval 95% without that level in
the passages. The reversal stayed open. This was a prompted adaptation
on two pages, without Argus training or parallel Web expansion.

## 115 · Will independent answers prevent the warning-date error?

A [factored verification pass](https://arxiv.org/pdf/2309.11495)
planned questions from the draft, then answered each in isolation with
two URL-specific hits before revising. Four extra calls, 4,760 input and
17,220 output tokens. It separated the results date from the warning date.
The 367-character question on S1 retrieved chunks 1 and 4, missing the
20% perception figure. The revision lost it and the sample sizes.
The verdict and both cohort intervals survived.

## 116 · Can a separate citation editor keep the useful detail?

Following [Anthropic’s citation step](https://www.anthropic.com/research/multi-agent-research-system),
a separate editor saw the 112 draft and both fetched texts. It could
narrow unsupported clauses. One extra call, 5,617 input and 22,658
output tokens (22,279 reasoning). It kept the verdict, original perception
and cohort figures, and left the warning date open. This was the most
complete repair in this sample. Some citations still covered several
clauses. No new searches in 112–116. None of these small adaptations
measures the performance of the originating system.

## 117 · What emerges from the raw research through all core lenses?

One analyst saw the actual search results and two returned pages from
111 with all 45 core lens definitions. No verified fact table or earlier
draft. It accounted for 45 IDs, proposing technology disruption, adverse
selection, Goodhart’s law and switching costs as lines of inquiry. It
suggested a transition in tools and possible dependence on AI, neither
established by the study. One call, 10,210 input and 5,595 output tokens.
The candidates and queries remain private to retrieval.

## 118 · Do the analyst’s queries recover its evidence?

For each candidate, used its two short queries (support and limits)
against each source, taking one fresh passage per query and source.
Sixteen local hybrid lookups, no Web or model calls. All 16 selected
spans matched the page offsets. Three lenses retrieved the update’s
bibliographic chunk. The technology packet omitted both the 19%
slowdown and later point estimates. The selection packet missed the
survey percentage. Search strings included URL fragments and paper IDs.
Preserve these packets for a blind versus visible comparison.

## 119 · What does the writer see with no candidate?

Four fresh writers each saw one lens definition and four original
passages. No proposed explanation, retrieval query, Scout note or vote.
The technology paragraph missed the measured change and included a
different survey from the page footer. The selection paragraph identified
lower pay, and the measurement paragraph distinguished perception from
elapsed time. The switching paragraph declined to infer lock-in. Four
calls, 4,277 input and 20,006 output tokens including reasoning.

## 120 · Does revealing the explanation help on the same text?

Changed only candidate visibility. The technology and measurement
paragraphs again used the footer survey. The writers still left switching
costs open and did not recover the omitted later estimates. No clear
advantage from hiding candidates on these weak packets. Four calls,
4,534 input and 18,777 output tokens.

## 121 · Use each candidate sentence directly as a local query

Two hits per document for each candidate. Eight lookups, zero inference
or Web calls. Same four passages per lens as a budget. The technology
packet recovered the original 19% and both follow-up estimates. No
bibliographic chunk in any packet. The measurement packet now included
concurrent work. Selection still missed the survey percentage. Query
wording and allocation both changed, so the gain cannot be attributed
to either alone.

## 122 · Hide the candidate and give the writer the lens and passages

The switching paragraph described possible reliance without claiming a
measured switching cost. The measurement paragraph identified simultaneous
work and avoided inferring deliberate gaming. The technology paragraph
dropped both follow-up estimates despite receiving them. It joined a 19%
result and a 20% description of the same trial into a fictitious range.
Four calls, 4,257 input and 18,694 output tokens, including reasoning.

## 123 · Reveal the candidate with the same recovered passages

The technology writer now kept both later estimates, but labeled them
2026 results without distinguishing the measurement period. The switching
paragraph echoed a tolerance threshold for developers in general. The
cited passage documents refusals to participate under a study condition.
It does not measure that threshold. Four calls, 4,514 input and 23,045
output tokens. Same model, question format and passages. These are single
outputs, so the contrast is suggestive.

## 124 · Ask a specific question without revealing the candidate

Replaced the four general lens instructions with hand-written questions.
Kept 121’s passages and 122’s isolation. Four calls, 4,227 input and
22,139 output tokens including 21,597 reasoning. Asking for each cohort’s
estimate and uncertainty recovered all three estimates and intervals.
Asking what switching costs could be quantified elicited an explicit
gap. No invented threshold or range. The measurement writer still said
2026 results were absent, citing the notice that points to updated
results. That packet lacked the estimates. A local gap became a claim
about the research. All 14 trials replayed exactly. Checked source spans,
packet equality, candidate visibility and citation IDs in
`reports/_runs/36-conclusion`. Single topic, one sample per condition,
no production change.

## 125 · Will one tool call per fact produce atomic claims?

Gave two fresh workers one fetched page each from 111. Each invoked
`record_fact(fact, citation)` five times and finished. The handler bound
the page URL, checked the literal quote and recorded byte offsets. The
parent merged the arrays into `var.facts`. All ten quotes matched. No
same-source exact sentence duplicates. Four calls, 18,194 input (5,311
cached), 7,534 output tokens including reasoning. The notice date stayed
open. One sentence covered the original estimate, both follow-up cohorts
and all three intervals. A tool call per sentence did not isolate claims.
No new Web calls. The same two pages and live model were reused.

## 126 · Can independent reviewers catch errors with genuine citations?

Mixed ten sentences from 125 with two earlier problem claims, the
warning date from 111 and the threshold clause from 123. Both controls
had real source quotes. Queried the raw index once per sentence for
two same-page passages. Two independent workers reviewed six rows each,
with no control labels. Both controls were marked partial. All ten
fresh sentences were rated supported and all ten were flagged as
compound. Two calls, 7,973 input and 8,603 output tokens. This checks
source agreement. The reviewers used the same model and no other
publisher. The two controls are diagnostic examples, not an error rate.

## 127 · Keep the interval with a single cohort

Kept the ten-row budget and asked for one observation or one cohort
estimate per row. Added a 28-word limit. Both workers finished with
five exact matches and no retries. Total sentence length dropped from
454 to 207 whitespace-separated words. Both later estimates kept their
intervals and direction as changes in task time. The earlier 19% now
appears twice, once per source, while the initial forecast, later sample
sizes and pay change disappeared. Four calls, 21,478 input (5,415
cached), 10,497 output tokens. Shorter rows did not make collection
cheaper here. Some still combine observations.

## 128 · Review the shorter rows with the same controls

Same two reviewers by role, fresh contexts and same 12 local queries
as 126. Both controls were again partial. All ten new entries passed
the model’s support check. It tagged eight as compound, including an
estimate with its interval. Two calls, 7,643 input and 9,419 output
tokens. The compound flag conflates qualifications with separable
claims. It is a poor acceptance test on its own.

## 129 · Require exactly one sentence per entry

Repeated the two-page extraction with the same five-entry budget per
page. No word limit. Kept the ad hoc tool description neutral for the
paired run. Ten single sentences, 363 words, 3,591 quoted characters.
Both later intervals survived in separate rows. The first study’s
interval, pay change, returning count and concurrent timing caveat
did not. Four calls, 23,616 input (5,325 cached) and 12,817 output.
The longest sentence was 64 words.

## 130 · Allow additional sentences for details or qualifications

Changed just the sentence instruction from 129. Four of ten entries
used a second sentence, all on the follow-up page. The missing interval,
returning count, pay change and concurrent timing caveat appeared.
Total length rose to 613 words and 6,170 quoted characters. One sentence
still grouped all three estimates, and one reached 76 words. Three calls,
11,452 input (2,290 cached) and 11,975 output. Different numbers of
chat rounds make these token counts a weak cost comparison. Same live
model, tools, questions and pages. No additional Web requests.

## 131 · Check support without giving reviewers the prompt variant

Shuffled all 20 entries into four batches of five. Each row included
its own quote and two raw same-page RAG hits. All 20 quotes matched
their byte spans. The reviewers marked 10/10 supported in each version.
They tagged 7/10 strict and 10/10 flexible entries compound. Both kept
the original observed slowdown distinct from perceived improvement.
Four calls, 13,870 input and 12,488 output tokens. One paired sample
with the same model family cannot establish equal error rates. The
visible gain was coverage, with more text per entry.

## 132 · What can a writer retrieve from supported entries alone?

Indexed each arm’s ten accepted entries separately, one document per
entry with URL and a key back to the original quote. Three questions
per index, three hits per question, no inference or Web. For cohort
timing 129 returned the later estimates but missed the original. 130
ranked the combined estimates first. For selection, both retrieved
the general caveat but only 130 supplied the pay and timing issues.
For perceptions compared with actual performance, neither retrieved
the row with perceived speedup or the original measured result.
Three hits also exposed more words in the longer arm.

## 133 · Split the missed comparison into two local questions

Same indexes. Asked separately about expected and perceived speedup
and actual time to complete issues. Four queries, no model or Web
calls. The relevant entry ranked first in all four lists, F4 for
perception and F3 for measured time. This used two searches instead
of one and language chosen after seeing the entries. It establishes
that the facts were retrievable. Generalization to unseen questions
remains open. Trials 125–133 replayed exactly in
`reports/_runs/36-conclusion`. No production change.

## 134 · First full rewrite, from a live search to an edited brief

Scratch in `reports/_runs/37-rewrite`, starting at 1fd2331. Same quick
Bloomberg L.P. request for 134–136. How much authority has Michael
Bloomberg handed over? Distinguish succession from control, customer
dependencies and business challenges in under 650 words. All roles
used gemini/gemini-4-hydrogen. Checked the design against 111–133.
Three Scouts, exact quotes, raw RAG before a single follow-up, separate
reviewers, whole supported record, neutral thesis and questions, then
a citation editor. Reduced fenced Lua from 1,345 to 268 lines.

Nine searches, eleven fetch attempts, nine pages indexed, 35 entries.
Eleven passed. Twenty-four partial entries were dropped in full.
The follow-up added nothing. All 11 cited IDs mapped to their five
source URLs but the editor turned a local omission into a false claim
that public accounts do not identify the CEO.
[Reuters reported the appointment](https://www.investing.com/news/stock-market-news/bloomberg-lp-names-vlad-kliatchko-ceo-in-top-level-overhaul--the-information-3158355).
The report spent space on founding trivia. 663 whitespace tokens with
headings and citations. 40 model calls, 414,942 input (278,787 cached),
103,234 output tokens. Fail on the pivotal question.

## 135 · Keep the supported part and ask for appointment records

The verifier could narrow a claim while preserving the original for
audit. Added a specific appointment search, tightened the editor and
used the model’s lowest effort for quick research, verification and
writing where supported. Nine searches, eleven fetch attempts, only
four pages indexed. Three of six entries survived as submitted, three
were narrowed. All six IDs resolved to three URLs. The report was
more cautious about what was missing but still lacked the appointment.
It treated a chair vacancy as a stronger indicator than warranted.
Seven failed fetches used up most of the page budget and the follow-up
repeated a failed URL. 22 calls, 80,572 input (21,827 cached), 16,165
output. Sources and settings changed together. This is not a speed
benchmark.

## 136 · Recover inaccessible pages and make quote retries visible

A Scout can try up to four additional URLs within a fixed attempt
budget when fetches fail. Follow-up inherits failed URLs. Pass a local
page number rather than retyping a URL. Give explicit rejection feedback
and ask Scouts to read receipts before finishing. Restored default Scout
effort. Nine searches, 16 fetch attempts, eleven readable copies. The
follow-up recovered four cached entries. 43 raw queries. Of 40 entries
24 were accepted unchanged and 16 narrowed. Checked all quote offsets
and 37 used IDs pointing to nine unique URLs. Adjacent citation labels
now render as independent Markdown links.

The report identified the CEO and the appointment year, but asserted
that control had not changed on the strength of titles and ownership.
It presented historical market share as current and bundled incomparable
estimates. 661 whitespace tokens including citations and headings. 41
calls, 421,950 input (258,375 cached), 72,413 output. All three full
runs replayed exactly. Freeze this record to isolate the writer.

## 137 · Freeze all 40 observations and check the opening independently

Reused the exact scope, numbered evidence and original quotations from
136. Two fresh calls, no searches. Revised the thesis and questions,
asked the editor to test continuity as rigorously as change and restored
the default writing and editing effort. 12,905 input and 24,649 output
tokens. Report distinguished the appointment from a final veto. All 23
references mapped to nine URLs. Still crowded at 545 whitespace tokens.
A long sentence attached the founder’s age to the departing chairman.
The report overstated a comparison site's product ranking. Replayed
exactly. Preserve the conclusion check but cut side issues.

## 138 · Does an explicit Web ban survive intake?

Ran the revised intake live with a notes-only request and no notes.
Stopped in one call, zero searches, zero fetches and no downstream
sections. 367 input and 175 output tokens. Offline replay matched.

## 139 · Let the quick writer select a small set of observations

Same frozen 40 observations as 137. Asked for a short lead, explicit
subjects, one example per issue, one final question and at most ten
different cited observations for quick briefs. Two calls, 12,825 input,
22,611 output. No new research. Ten IDs mapped to eight URLs, 403
whitespace tokens, down from 545. Correctly attributed the CEO appointment
and left independent decision rights open. The age attached to the
right person this time. Still joined two appointment claims under one
explanation and turned one customer’s practical switching difficulty
into an absolute. Offline replay matched.

## 140 · Fresh end-to-end check of the installed Briefer

Same Bloomberg question, new live research. The installed prompt matched
the tested file byte for byte. 617 lines including 309 fenced Lua lines,
down from 2,774 and 1,345. Nine searches, 17 fetch attempts, eleven
indexed versions. Of 36 observations, 29 passed unchanged and seven
were narrowed. Three follow-up observations came from cached passages.
39 local lookups. 44 calls, 436,290 input (261,411 cached), 85,725 output
including 71,440 reasoning, 243 seconds elapsed. Offline replay matched.

The 483 whitespace tokens including headings and references in the body
answered the appointment question, attributed the company’s position
and left voting terms open. The editor removed the draft’s inference
that a leadership change in 2014 demonstrated revocability. All ten
citations resolved to the correct five pages. The audit checked every
source span, restricted lookup, repair and indexed entry. It cannot
validate a publisher’s interpretation. The brief still treated future
transition plans and current voting power as competing explanations
when both could hold. The pricing comparison relied on secondhand
figures and the chair and control analysis would benefit from a
governing agreement. Test an unrelated institution before claiming
general improvement. Scratch reports and journals are under
`reports/_runs/37-rewrite`. Use `tests/briefer-audit.py` on a full
journal. Lexical and hybrid offline evidence fixtures passed.

## 141 · Restore diagnostic coverage on a frozen record

Reused the 36 observations from 140. Live discovery admitted three extra
tests alongside the 45 core tests. Ten findings survived. 24 model calls,
134,494 input and 63,119 output tokens. The adapter still changed the
instructions around the tests. Discarded as a reproduction.

## 142 · Run the original analysis text

Copied the analysis and helper from Git. Two literature proposals,
seven evaluation batches and five challenges. Stopped during Compounds
when the restoration plan changed. Partial totals of 19 calls, 141,007
input and 177,983 output. No final report.

## 143 · Exercise intake and the attempted adapter together

Eight Scouts received the full question across tracks. Stopped during
research. 79 calls, 751,745 input and 121,993 output at the checkpoint.
No valid brief. The terminated journals for 142 and 143 may still say
running. Scratch material for 141–145 lives under `reports/_runs/37-rewrite`.

## 144 · Check the Git restoration through planning

Restored the prompt and fixture directly from 1fd2331 in 073a4f6.
Stopped the live Bloomberg request before Research. Intake separated
the entity and guidance. The only search was “Bloomberg L.P.”. The
plan classified the institution and assigned four areas of focus.
Four calls, 5,068 input and 1,593 output.

## 145 · Inspect every Scout message before inference

Rendered eight messages from 144's plan. Only track 2 received the
authority focus. All eight carried the public source restriction.
Zero new model calls. Lexical and hybrid fixtures passed. The narrow
production changes in 29d4f50 allow an observation to keep its qualifier,
challenge assumptions of continuity and reject placeholder anchors.
The renderer fixture includes valid year links and invalid source labels.

### What to keep from the rewrite

The four full Bloomberg runs in 134–140 improved how we checked a
succession question. They also lost the breadth that made the report useful.
Keep intake and light identity search, independent tracks, the original
theory and all 45 diagnostics, the admission rule for up to five domain
tests, conditional sections, forecast horizons and audit. Verify the
entire contract before comparing prose or counting lines of Lua.

- Keep a supported observation when one clause needs narrowing. Trial
  134 lost 24 of 35 entries. Preserve the original wording for inspection.
- Budget readable pages separately from attempts. Seven of eleven
  attempts failed in 135. Read tool rejections, avoid failed URLs and
  consult cached passages before spending another search.
- Check the inference after checking the link. All 37 published IDs in
  136 resolved, yet the conclusion outran the authority evidence. Ask
  whether every observation could hold while the conclusion fails.
- Freeze the evidence to compare writers. The citation cap in 139 made
  a narrow answer shorter. It gives no reason to shrink a full diagnosis.
  Anchor links on the words they support. Count independent witnesses,
  since several pages can repeat one statement.
- Keep present control, delegated work and future plans separate. Require
  evidence for continuity as well as change. Test one decision at a time.

The research and writer experiments remain hypotheses for smaller tests.
Only the limited edits described in 145 followed the restoration.

## 146 · Set up a one-diagnostic Bloomberg packet

Manually checked 11 dated entries against ten public pages, including
a separate philanthropy, a roadmap and two accounts from one article.
The initial argument schema failed validation. After correction the
model replied but the writer tried to store a nil loop result. One
call, 1,570 input and 1,694 output. No scored answer. Files for 146
onward live under the ignored `reports/_runs/38-live-player` directory.

## 147 · Ask Live Player directly

Same packet, original diagnostic, direct inference. One call, 1,566
input and 1,894 output, 8.8 s. The answer blurred a roadmap into a
current capability and used an appointment as evidence of current
tenure. It did leave the division of authority open. Exact offline replay.

## 148 · Record who controls the company and each candidate action

Four calls, 9,688 input and 4,731 output, 22.6 s. Four action records.
The notes preserved beta status and unknown personal involvement.
The writer still merged domain and novelty. The cloud comparison cited
only entry 11 in the tool record, omitting the baseline in entry 1.
Exact offline replay. The added steps cost more and exposed an error
we could inspect. One run per condition cannot establish a quality gain.

## 149 · Require separate evidence of the earlier practice

Four calls, 10,251 input and 4,799 output. All four records supplied
baseline IDs. The writer used detached references and the renderer
rejected the draft. More importantly, it invented an earlier obligation
to build interpretation software. Entry 1 establishes cloud availability.
The control record also inferred a personal appointment and continuous
authority. Keep the failed draft and tool records for audit.

## 150 · Ask about a decision in ordinary prose

Four calls, 18,109 input and 21,539 output tokens, 94.8 s. The control
notes distinguished a reported majority stake from a legal veto and an
announcement from a personal choice. The writer still credited the founder
with making the appointment. Set the diagnostic aside.

## 151 · Retire the subject-specific report draft before execution

The task changed to an independent collector accepting any subject.
Automatic approval review stopped the old run. Zero model calls, no result.
Subsequent collector trials are under `reports/_runs/39-factual-report`.

## 152 · One researcher followed by section reviewers

The first standalone CollectEvidence run accepted Bloomberg L.P. as its
only input. Four sections. A soft suggestion to read three to six pages
led to 13 indexed copies during research. 15 calls, 406,874 input and
60,977 output tokens. A reviewer requested a specific follow-up search.

## 153 · Budget the single research loop

Six calls, 16,030 input and 3,807 output, 19.5 s. The short report had
three sections and depended heavily on reference profiles. The experiment
lacked the eight original research assignments. Retired this version.

## 154 · Restore the eight original Scout assignments

Copied the tracks and Scout from 29d4f50. Supplied name, distinguishing
description and guidance separately. The first query was the name alone.
Track 2 received the ownership question. All eight received identity and
public source limits. Eight Scouts submitted 34 observations. Just 13 had
a fetched passage, so 21 snippet leads disappeared before writing. Three
section checks, 12 links to seven pages, 345 whitespace tokens with URLs
removed. Current ownership disappeared. 42 calls, 196,942 input and
29,773 output. Exact replay.

## 155 · Can the eight cached responses answer the omitted question?

No live model or web calls. The combined ownership and leadership query
missed the majority shareholder in its first five passages. A focused
owner query found it at ranks two and three, both from the same page.

## 156 · Give one writer the complete eight-track packet

Retained the original track questions and split the assignments as before.
Replaced Scout observation submission with automatic recording. All 23
search and fetch responses appeared verbatim in 168,036 characters.
Five fetches reported truncation upstream. The single writer saw 40,405
input tokens and produced five sections. Three survived publication.
One section used years as anchors and one included unavailable sources.
A whole-section rejection discarded useful paragraphs. Changed the check
to permit years and isolate invalid paragraphs. 38 calls, 137,785 input
and 20,693 output tokens. The raw Wikipedia infobox leaked HTML twice.

## 157 · Reproduce the mixed HTML table in the Web Plugin

Readability preserved complex tables verbatim. The rebuilt library returned
no HTML tags on the Bloomberg L.P. Wikipedia page. Row labels, linked
owners and the CEO survived. Over 5,000 redundant alignment spaces still
consumed the fetch budget. Compact Markdown rows outside code fences.

## 158 · Test the two Web tools through the rebuilt Agent

No model calls. The article body reached 40,000 characters with truncation
declared. No HTML tags detected. The separate download wrote 614,730 bytes
of original HTML. Both requests used the same public URL. These measure
different representations and cannot give a compression ratio.
Web Plugin 94f0bfa passed 188 tests.

## 159 · Repeat the complete packet after conversion changes

Eight Scouts, all 24 responses preserved, 147,029 characters. Three
truncated pages. Of eight fetch attempts, three PDFs and one HTTP 403
left four readable sources. Six drafted sections, two omitted by review.
Four sections, 358 whitespace tokens excluding URL text, 14 links to
four fetched pages. Ownership now appeared. Competition and regulatory
coverage disappeared. 41 calls, 141,355 input and 19,490 output tokens.
Offline replay matched. Measure readable sources per track as well as
the total size of the packet.

## 160 · Count readable pages and filter PDF search hits

The standalone collector now takes subject, description and guidance.
Normal depth, eight original tracks. Search omitted direct PDF results.
Among 122 returned hits across 29 searches there were no .pdf URLs.
The Scouts made 18 fetch attempts. Each Scout obtained two readable pages.
All 45 Scout search and fetch responses were present verbatim in the
285,777-character packet. Six pages had upstream truncation flags.
The writer received 71,025 input tokens. Eight sections survived eight
reviewers with 18 private retrieval calls. The resulting 26 links resolve
to 14 distinct fetched URLs. Length increased from 358 to 1,222 whitespace
tokens excluding URL text. 41 calls, 245,084 input and 28,342 output tokens.
Offline replay matched. Coverage improved. More depth, changed instructions,
new web results and filtering moved together, so no isolated accuracy claim.
The collector, both Briefer retrieval fixtures and 189 Web Plugin tests passed.

## 161 · Compare a saved page with the downloaded response

Local only. Two copies of Wikipedia revision 1392762531 had 64 identical
nonempty article paragraphs after whitespace normalization. A browser save
was 870,580 bytes and the downloaded response was 614,730. Embedded style
text accounted for 159,169 additional bytes, tags another 96,110. The rest
differed by 571 bytes. File size alone exaggerated the content difference.

## 162 · Measure a full Wikipedia article before writing

Local DOM baseline on the 614,730-byte response from 161. The prior
40,000-character extract stopped inside the edit link at Controversies.
The independent extractor kept all 64 paragraphs, removed controls,
indexed 328 unique URLs and mapped 152 inline citations to 138 notes.
Article text with compact links used 28,865 characters. Including source
notes beside their sections took 49,024. Two pieces of 36,604 and 12,420
characters reassembled exactly. No writer or independent verification.

## 163 · Save full Readability output privately

Runvil MCP fetched the Bloomberg L.P. page into article.md. One tool call,
zero model calls. A 134-character receipt described 83,042 characters
(83,076 bytes) of Markdown. The edit buttons were gone. The source still
had runs of broken footnote links. Readability omitted the dedicated
senior leadership lists even though the tool returned all its output.

## 164 · Two writers on the complete DOM baseline

The first schema check rejected undeclared nested fields before inference.
Declared the fields and kept the notes, marker map and URL table outside
the writers' prose. Input slices were 19,816 and 7,707 characters.
Two calls used 6,734 input and 6,893 output tokens including reasoning.
Six main sections, 16,958 characters, 18 article links plus two credit
links. Offline replay matched. The introduction juxtaposed an undated
headcount with dated revenue. Links were to one revision, with no
independent checks. No paired trial measured a hallucination effect.

## 165 · Raise only writer effort from lowest to high

Same Hydrogen model and instructions as 164. The two stored inputs were
byte-identical. Both runs used 6,734 input tokens and replayed exactly.
High used 29,327 output tokens including 24,237 reasoning, versus 6,893
including 3,262. Summed model time rose from 25.3 to 111.7 seconds.
The report grew from 2,320 to 3,330 whitespace tokens excluding URLs,
with 30 article links versus 18. High labeled the undated headcount
explicitly. Both preserved the Grauer date conflict, the reported 2008
price, the 2011 dismissal and the partial 2013 survival. High introduced
“five chief executives” by counting Michael Bloomberg twice. One pair
does not establish a general effect. Keep the production setting unchanged.

## 166 · Test the explicit MediaWiki article region

The first direct rendering recovered the senior leadership lists and
removed the inline cite_note runs. The 107,195 characters included
style rules from the page. Rejected this extraction. Extended the DOM
filter and regression fixture to cover style, script and maintenance
blocks before the Markdown renderer.

## 167 · Gemini 4 Carbon at low effort

Same instructions and byte-identical writer inputs as 164 and 165.
Two calls, 6,734 input tokens, 4,878 output, 53.5 seconds summed model
time. The joined draft had 3,207 whitespace tokens excluding URLs and 27
article links. It kept the Grauer conflict, the reported price, the
leadership sequence and the partial 2013 case outcome. It avoided the
five-CEO count. It also called the article's list “company records” and
used an undated headcount as current. Offline replay matched. This is
a useful drafting candidate. No general quality or cost ranking from
one page, and no independent source verification.

## 168 · Full store read with Lua fanout

After the style filter, the complete MediaWiki region used 83,728
characters. Three workers read 39,936, 7,040 and 36,752 characters.
Byte-for-byte reassembly and offline replay passed. Zero model calls,
one web call, 142-character receipt. All nine section headings survived
and no cite_note markers or CSS remained. One update link and one
Wikidata edit icon survived outside the usual section controls.

## 169 · Mark one paragraph left to right

Gemini 4 Carbon low. Four exact excerpts from the stored Wikipedia
article, a separate key with four planted errors and five supported
controls, no retrieval. All four errors flagged. Four controls cleared.
I omitted the roster heading, so the reviewer reasonably questioned
the CEO title. No unchecked words. Two calls, 3,169 in, 737 out.

## 170 · Restore the roster heading

Only the original list heading changed. Four errors flagged, five
controls cleared, no unchecked words. Two calls, 2,964 in, 702 out.
The reviewer flagged “currently” but accepted “employs”. Removing the
adverb would leave the same unsupported implication.

## 171 · Hide the time claim in the verb

Removed “currently”. Full coverage, five controls retained. The model
approved “employs” against the undated row. It caught the other three
errors. Strict whole-phrase scoring credited two because the verifier
disputed “Five different” and cleared “people”. Its explanation counted
four people correctly. Two calls, 2,895 in, 728 out.

## 172 · Repeat the implicit time claim

Same input and prompt. Three of four errors flagged, all five controls
retained. Approved “employs” again. No unchecked words. Three calls,
6,692 in including cache, 1,367 out.

## 173 · Check the time implied by each verb

Added a rule to check each verb against the time period established
by its evidence. Same input as 171. Four of four flagged, five of five
controls retained. The reviewer isolated “employs” and verified the
number. Three calls, 7,078 in including cache, 1,325 out.

## 174 · Repeat the verb check

Same as 173. Four of four flagged and five of five controls retained.
The reviewer marked “it employs”. Three calls, 7,105 in including cache,
1,346 out. No missing words in either run. This tests the same example
that motivated the instruction, so transfer is unknown.

## 175 · Corrected paragraph control

Attributed the headcount to the profile, removed the company-records
attribution, counted four people and used the reported $4.43 billion.
All eight control phrases verified. One connector, no other marks and
nothing unchecked. Five calls, 6,120 in, 390 out. Runs 169–175 replayed
exactly. Quotation positions and draft byte ranges checked independently.
One Wikipedia revision measures faithfulness to those excerpts only.

## 176 · Bloomberg L.P. baseline

Normal depth, Gemini 4 Carbon, eight tracks. Count words without Markdown
destinations using Unicode word tokens. Through first draft, 365,975 input
tokens including 284,827 for scouts. Fifteen distinct indexed pages, seven
truncated fetches, 4,086 draft words. Verification failed when a section
exceeded the 4,096-byte RAG query limit. No publishable output.

## 177 · Costco baseline

Same setup. 549,385 input tokens through draft, 438,700 for scouts.
Eleven distinct pages, 12 truncated fetches, 4,197 draft words. Same
verification failure. Recovered both drafts from the recorded replies.

## 178 · Bloomberg with private page storage and eight writers

Scouts received condensed search results and receipts. The store kept
full responses, the hybrid index received cleaned bodies and each writer
used its track’s sources. 120,095 inputs through draft, 76,174 for scouts,
22 distinct pages and 5,014 draft words. No truncated fetches. The old
section query failed in review. Fresh searches differ across runs.

## 179 · Costco with track writers

129,960 input tokens through draft including 86,223 for scouts, 22 pages,
5,704 draft words. No truncated fetches. Same query failure.

## 180 · Nintendo with track writers

107,691 input tokens through draft, 68,284 for scouts. 23 pages, 4,911
draft words. Same query failure. Section length alone can break review.

## 181 · ASML with track writers

137,050 input tokens through draft, 88,843 for scouts. 21 pages, 5,414
draft words. Same query failure. For 182 onward, bound the retrieval
query at UTF-8 boundaries while retaining the whole section for review.
Batch candidate selection separately from fetching.

## 182 · Southwest Airlines

Normal depth, Gemini 4 Carbon. Trials 182–196 used eight live scouts per
company. Hybrid indexing stalled on large packets and the LEGO review
also hit the embedding limit. Retained the scout records and resumed
writing and checking from those captured pages with lexical retrieval.
Inputs and outputs count the completed stages once. Exclude abandoned
work and independent audits. Page counts are distinct URLs per company.
The original reports and the reviews are separate under
`reports/_runs/42-dossiers/` locally.

8/8 sections, 3,735 words, 20/20 pages cited, 106 links. 105,691 input
tokens (12,845 scout), 20,517 output.
The review restored baggage exemptions and separated preliminary settlement
approval from a final outcome.

## 183 · LEGO Group

8/8 sections, 3,619 words, 21/24 pages cited, 111 links. 88,054 input tokens
(11,304 scout), 18,127 output.
A trade story described a 50-year chairmanship. The succession record
supports a career duration. A cited claim can still be wrong.

## 184 · Shopify

8/8 sections, 3,786 words, 23/23 pages cited, 116 links. 106,354 input
tokens (12,237 scout), 20,800 output.
The review separated an amended filing from the earlier period it describes
and removed a changing portal count.

## 185 · Adobe

8/8 sections, 3,439 words, 20/20 pages cited, 112 links. 91,226 input tokens
(10,656 scout), 19,299 output.
The court record advanced beyond the proposed order. A proceedings page
needs a check for later entries.

## 186 · Deere & Company

8/8 sections, 4,085 words, 17/18 pages cited, 120 links. 94,516 input tokens
(11,866 scout), 20,742 output.
The review separated construction from forestry equipment and restored a
condition on executive compensation.

## 187 · Spotify

8/8 sections, 3,701 words, 21/21 pages cited, 100 links. 101,161 input
tokens (13,068 scout), 22,108 output.
The privacy proceeding required a later appeal ruling. Treat a scraping
group’s volume claim as an attribution.

## 188 · Hermès

8/8 sections, 4,453 words, 23/23 pages cited, 139 links. 102,105 input
tokens (11,432 scout), 21,643 output.
The review recovered a missing region in the sales breakdown. Conflicting
Saint-Louis staffing figures remain unresolved.

## 189 · MercadoLibre

8/8 sections, 3,247 words, 19/21 pages cited, 91 links. 93,336 input tokens
(13,032 scout), 17,761 output.
The proxy and annual report changed executive start dates and the status of
Mercado Shops. A copied anchor repeated part of a sentence.

## 190 · TSMC

8/8 sections, 4,012 words, 22/23 pages cited, 105 links. 102,132 input
tokens (13,062 scout), 20,692 output.
The review found a quarterly HPC share presented as annual. Period and
denominator belong with every percentage.

## 191 · FedEx

8/8 sections, 2,767 words, 16/19 pages cited, 61 links. 100,350 input tokens
(10,989 scout), 17,311 output.
The review distinguished the scope of the Freight transactions and updated
closing and court status.

## 192 · Airbnb

8/8 sections, 3,241 words, 19/19 pages cited, 91 links. 98,310 input tokens
(12,190 scout), 16,877 output.
An annual report note qualified a shareholder proponent’s description of the
voting sunset. Name the speaker.

## 193 · Bloomberg L.P.

8/8 sections, 3,516 words, 20/22 pages cited, 106 links. 99,594 input tokens
(11,978 scout), 16,341 output.
Two pages reversed the parties to the same acquisition. Section checks could
see different accounts of the payment.

## 194 · Costco

8/8 sections, 2,917 words, 23/23 pages cited, 84 links. 104,410 input tokens
(12,670 scout), 17,779 output.
The review identified successive representatives of one email case. Counting
the names as separate cases doubled it.

## 195 · Nintendo

7/8 sections, 3,065 words, 19/19 pages cited, 101 links. 85,284 input tokens
(10,770 scout), 16,284 output.
No governance section. Retry an empty track once, then search the collected
pages for relevant evidence. See 197.

## 196 · ASML

8/8 sections, 3,491 words, 19/21 pages cited, 118 links. 97,051 input tokens
(13,475 scout), 19,946 output.
The audit distinguished payroll staff from temporary personnel and
found conflicting third-party dates for High-NA adoption.

**Panel result, 182–196.** 119/120 sections and 53,074 words across 15
companies. Median 3,516 words and 99,594 input tokens. The 389 searches
and 454 fetch calls yielded 316 distinct indexed pages summed by company,
32,837,559 characters and no recorded truncations. All 1,561 inline links
resolved to indexed pages, 302 distinct destinations summed by company.
No unlinked body paragraphs. These checks do not measure factual accuracy.
Five independent reviewers sampled all eight sections per company, using
197 for Nintendo. They recorded 391 checks of claims or related groups.
The 15 reviewed editions have 120 sections, 52,791 words and 1,624 links.
See each Audit.md for corrections and limits. These are sampled checks.

Through draft, Bloomberg fell from 365,975 input tokens in 176 to 59,318
in 193. Costco fell from 549,385 in 177 to 56,262 in 194. Both comparisons
use fresh searches, so the differences include changes in source material.

## 197 · Nintendo

8/8 sections, 3,422 words, 17/18 pages cited, 113 links. 72,451 input tokens
(10,411 scout), 15,177 output.
Fresh end-to-end run with retry, lexical fallback and short verifier page
keys. Governance returned. The review caught a future event presented as
past.

## 198 · Bloomberg L.P.

7/8 sections, 2,725 words, 17/21 pages cited, 96 links. 79,215 input tokens
(12,253 scout), 12,003 output.
Fresh end-to-end run. The people track had only forum material and the
writer declined it. A full track count is not guaranteed.

## 199 · LEGO Group on GPT-5.4 Nano Low

Stopped after the model clarification. Excluded from scoring.

## 200 · Adobe on GPT-5.4 Nano Low

Stopped after the model clarification. Excluded from scoring.

## 201 · Bloomberg L.P. on GPT-5.4 Nano Low

Stopped after the model clarification. Excluded from scoring.

## 202 · LEGO Group on Gemini 4 Neon Low

Same eight writer inputs as Carbon Low in 183. Writing and review only. 8/8
sections, 2,938 words, 22 pages cited, 95 links. 68,874 input and 60,041
output tokens versus 16,164 output on Carbon. Both models repeated the same
trade story’s chairmanship error.

## 203 · Adobe on Gemini 4 Neon Low

Same eight writer inputs as Carbon Low in 185. Writing and review only. 8/8
sections, 3,024 words, 20 pages cited, 92 links. 71,614 input and 60,796
output tokens versus 17,303 output on Carbon. Neon preserved a nonbinding
qualification but gave conflicting complaint months.

## 204 · Bloomberg L.P. on Gemini 4 Neon Low

Same eight writer inputs as Carbon Low in 193. Writing and review only. 8/8
sections, 3,057 words, 19 pages cited, 88 links. 81,507 input and 62,420
output tokens versus 15,207 output on Carbon. Neon repeated both directions
of a takeover in consecutive sections. The sources disagree.

**Matched pilot, 202–204.** Verified identical messages for 24 paired
writers. Each reviewer saw its own model’s draft. Neon used 221,995 input
and 183,257 output tokens including 142,146 reported reasoning tokens.
Carbon used 233,414 input and 48,674 output with no reasoning breakdown.
Both cited 61 pages summed across companies. Neon wrote 9,019 words
against Carbon’s 10,574. Keep Carbon Low for now. All 20 saved finished
runs reproduced their reports offline. The final prompt wording also asks
reviewers to link existing words without duplicating them. Static and
offline tests passed after this last wording change. No live retest.

## 205 · Carbon Low timing, Bloomberg L.P.

Normal depth. Use the production prompt with low effort also forced for
intake. Observe section starts in the CLI journal every 150 ms. Elapsed
time from launch to Write measures the complete raw packet. Start of
Verify measures the draft. Exit includes writing the report and dumping
the store. The CLI sum of model time includes overlapping workers.

Raw packet 44.74 s (660,571 bytes), draft 64.89 s, report 82.63 s.
24 RAG adds, 48 queries, 21 distinct pages cited. 8 sections, 3,241 words,
89,868 input and 13,893 output tokens.

## 206 · Carbon Low timing, Nintendo

Raw 54.56 s (1,114,400 bytes), draft 78.19 s, report 91.56 s.
21 RAG adds and 38 queries. 16 pages cited, 3,095 words, 74,740 input,
14,553 output. Seven sections. The people section was absent this time.

## 207 · Carbon Low timing, Costco

Raw 47.53 s (3,021,546 bytes), draft 67.51 s, report 84.88 s.
24 RAG adds and 48 queries. 20 pages cited, 8 sections, 3,240 words,
92,836 input and 14,097 output. The three live jobs ran sequentially
with other experiments overlapping part of the window. All 109 calls
were at effective low effort. These times exclude independent audits.

## 208 · Read across all sections

Use the Carbon originals from 183, 185, 190, 193, 194 and 197. Two
separate edited copies reverse the acquirer in 193 and change the filing
date in 185. Keep these controls away from the actual reports. Use
numbered paragraphs and short source IDs. No answers or audits shown.

Carbon Low caught both controls, the Bloomberg payout discrepancy,
Costco's two names for an email case, the Adobe chronology and Nintendo's
future publication. It used all five slots on every real report, including
weak objections. Eight calls, 44,994 in, 3,980 out, median 7.2 s.

## 209 · Require a specific conflict and allow abstention

Same eight inputs. Limit to three concerns, excluding changes over time,
rounding and differences of scope. Kept both controls and the four
examples in 208. Abstained on TSMC. One LEGO reply contained extraneous
output and could not be consumed reliably. 45,410 in, 1,757 out, 4.6 s
median. Avoid using unconstrained text as an edit instruction.

## 210 · Index the report itself

One lexical document per paragraph. Query with up to 390 bytes of each
paragraph and combine reciprocal scores, discounting pairs in one section.
Eight runs, zero model tokens, 96 ms median. Bloomberg's two founding
accounts and Costco's two case names each retrieved each other first.
The four highest scoring pairs missed the edited Adobe paragraph.

## 211 · Read only the top pairs and future dates

Use the top four pairs plus paragraphs mentioning 2027–39 and a flag
tool limited to three paragraph pairs. 16,495 in and 3,774 out, median
3.0 s with a 31 s outlier. Input down 64% from 212. Caught the reversal,
missed the planted date. Flagged a different date problem in that copy.
Missed Costco even with both paragraphs present.

## 212 · Read all paragraphs with the same flag tool

Eight valid arrays, both planted errors found. Recovered the Costco
question, the Bloomberg payment and Nintendo's future publication.
Missed the original Adobe date issue. One LEGO flag treated approximate
stakes as exact. 46,322 in, 743 out, 3.0 s median. These are candidate
checks. A flag alone cannot justify a correction.

## 213 · Use the same tool on nine other reports

Trials 186–189, 191–192 and 205–207. Six flags on three reports.
Spotify's dates did not span the stated four years. Hermès had different
accounts of the original plaintiffs and later complaints. Nintendo
asserted no family ownership while allowing for undisclosed stakes.
Six empty lists, including reports that previously needed corrections.
50,775 in, 559 out, 3.6 s median. Silence is weak evidence.

## 214 · Check individual claims against the cited pages

Sixteen deliberately difficult claims drawn or adapted from the reports.
Before running, mark nine to hold and seven intended to keep. Assess
publication safety against this editorial key, not universal truth. Two
intended keeps have genuine source limitations. Use lexical RAG on the
selected page IDs, up to six chunks and 5,500 characters per page.

Carbon Low held eight of nine risks, accepting a 50-year chairmanship.
It retained three of seven intended keeps. 29,086 in, 780 out, 3.4 s
median per check. A clean source match still propagated a source error.

## 215 · Reduce the passage budget to 1,600 characters

Same claims and pages. 9,515 in, 663 out, 3.2 s median. Held seven
risks and kept four intended positives. A second unsafe keep appeared.
The short Nintendo passage excluded the caveat about small holdings.
Confirmed the missing language in the actual recorded model input.

## 216 · Supply three primary records alongside short passages

Add short manually prepared source notes from KIRKBI's succession
announcement, TSMC's 2020 annual platform mix and the April Adobe order
to the three corresponding checks. All three held. The LEGO decision
changed and the reasons for the other two became more precise. 1,826
in, 145 out, 4.6 s median. The attempted Costco FAQ fetch returned
403 and contributed nothing. This tested supplying known records, not
the ability of a scout to discover them automatically.

## 217 · Retrieve one extra passage using generic caution terms

One additional query per page for qualifications, changes and exceptions.
14,301 in, 698 out, 3.2 s median. Held seven risks and kept four intended
positives. Still missed the smaller-stakes caveat. A generic search for
uncertainty did not repair the loss from shortening the evidence.

## 218 · Check only the exact scope of the statement

Restore 5,500 characters and specify actor, verb, period, arithmetic and
qualifications. Prefer dated first-hand records. A proposal supports its
own terms even when later status is unclear. Held all nine risks, kept
five of seven intended positives. Both other claims involved Bloomberg.
The cited sources disagreed about which firm someone left and a paywall
limited the description of a sanction. Both holds were defensible.
29,694 in, 768 out, 3.0 s median. Prompt tuned on these examples.

## 219 · Repeat the three primary comparisons with the revised check

All three held again. 5,325 in, 185 out, 4.3 s median. Across 214, 215,
217 and 218 five of sixteen decisions changed, including two unsafe
claims and three intended positives. Escalate unstable claims. Agreement
among related prompts is not independent corroboration. The set was
selected for known problems and cannot estimate a report's error rate.

## 220 · Five evidence statuses

Gemini 4 Carbon Low on 12 claims with the saved passages from 214 and
five small fictional controls. Primary register, independent witnesses,
wire reprint, conflicting dates and missing share balance each received
the expected label. One item can support both an event and a separate
gap. The Nintendo sale and undisclosed balance separated cleanly. The
LEGO trade account became Reported. 27,393 in, 1,320 out, 3.4 s median.

## 221 · Label the Nintendo draft from 206

Recheck saved drafts against their saved RAG pages with fresh Carbon Low
reviews. No new web searches. Keep ordinary prose in the returned Markdown
and attach the status in link titles. Save a visibly labelled status.md
in the private store. Count labelled lines, which can contain related facts.

119 lines across seven sections, 13 Unknown. Some recorded missing
passages rather than real uncertainty. 115 repeated destinations within
individual lines. 31,212 in, 7,897 out, 30.2 s for review.

## 222 · Label the Bloomberg draft from 205

126 lines across eight sections, 18 Unknown. One section described a
missing founding date while another gave the year. 151 duplicate links
within lines. 38,539 in, 7,968 out, 22.2 s.

## 223 · Label the Costco draft from 207

101 lines across eight sections, 11 Unknown. The reviewer described
omissions in extracts. 126 duplicate links within lines. 46,423 in,
8,119 out, 57.8 s.

## 224 · Require a documented limit, Nintendo

Keep Unknown for explicit source limitations. Remove repeated links to
the same page within a claim while preserving the words. Same draft
and pages as 221. 138 lines, three Unknown, zero repeated destinations.
Retained the Yamauchi caveat. Two Corroborated lines cited only one
host each. 29,348 in, 7,121 out, 23.5 s.

## 225 · Require a documented limit, Bloomberg

Same inputs as 222. 110 lines. No Unknown or duplicate links. The
spurious gap about the founding disappeared. 39,219 in, 6,135 out,
20.3 s. Zero unknowns does not imply complete coverage.

## 226 · Require a documented limit, Costco

Same inputs as 223. 94 lines. No Unknown or duplicate links. Both
Corroborated claims linked to one host each. 42,573 in, 5,917 out, 18.1 s.

## 227 · Fresh Bloomberg run with the status view

Full normal-depth collection at Carbon Low, including intake. Packet
45.1 s, draft 67.2 s, finished 84.1 s. 104 lines in eight sections,
four Unknown. No duplicate destinations within a line. 85,163 in,
13,695 out. Three private files plus the returned report.

## 228 · Check distinct hosts and shared origins, Nintendo

Ask whether each independent source supports the entire fact. Require
two distinct hosts for Corroborated, folding www aliases. Retry malformed
sections once and record any remaining omissions in the private view.
Same inputs as 221. 129 lines, eight Corroborated, two Disputed, four
Unknown. Still seven sections because 206 had no people draft. 29,495
in, 7,152 out, 19.8 s.

## 229 · Check distinct hosts and shared origins, Bloomberg

Recheck the draft and 22 indexed pages from 227. 108 lines across eight
sections, five Corroborated, four Unknown. 35,182 in, 5,930 out, 19.7 s.
The review identified limits on disclosure of private ownership.

## 230 · Check distinct hosts and shared origins, Costco

Same inputs as 223. 96 lines, 56 Established and 40 Reported. No
Corroborated claims remained. 42,733 in, 6,111 out, 18.9 s.

Across 228–230 all 333 labelled lines matched the returned prose and
links, ignoring layout. Every link pointed to an indexed page. No
malformed lines or duplicate destinations within a line. Each of 13
Corroborated lines cited at least two hosts. Offline replay of 221–230
reproduced all ten returned reports. These are structural checks.

## 231 · Repeat the small controls with the final rubric

Same 17 cases as 220. All five fictional controls again had the expected
status, including the syndicated story. The amended instructions removed
an unnecessary gap on that reprint. The Nintendo case retained the caveat.
The conflicting TSMC period was attributed to the outlet under Reported,
illustrating that status choice can still vary. 29,195 in, 1,163 out,
3.3 s median.

## 232 · Briefer with the five evidence levels

Live Bloomberg L.P. at normal depth, Gemini 4 Carbon Low throughout.
Question about who steers the company and whether it can renew itself
beyond the founder. Kept Briefer's intake, copied Research through Lib
from CollectEvidence and converted the private labelled claims to E IDs.
Put the five levels in analytical system messages and Great Founder
Theory in evaluation, challenge, synthesis, writing and review.

Raw packet at 45 s, automatic evidence review at 121 s, final report at
380 s. 61 calls, 348,746 input tokens including cached context, 36,152
output. Eight sections and 114 statements. 45 core tests plus four
domain tests, nine findings survived. System messages contained the
intended guides. No founder lens in the neutral collection stages.

The 3,384-word report had 21 inline links but 15 long unlinked paragraphs
before predictions. The writer could use each URL only once. The reviewer
removed an unsourced age description but present control still outran
dated observations. The uncertain prognosis did not fix that leap.

## 233 · Reuse sources and compress the input

Same 114 statements and saved domain candidates, fresh analysis through
review. Use a single URL key and allow reuse across the document. Input
to classification fell from 10,606 tokens to 8,405, and the seven
diagnostic batches from 82,576 to 67,190. Across all retried stages,
173,906 in, 16,863 out, 160 s. All 49 decisions present. 3,185 words,
123 links to 21 pages, three long unlinked paragraphs. Still overstated
current control. Some sentences linked one source several times.

## 234 · Ask for decisive evidence and a dated answer

Repeat synthesis, writing and review with the findings from 232.
41,506 in, 7,388 out, 84 s. 2,258 words, 105 links to 21 pages, two
long unlinked paragraphs. The synthesis still claimed current control.
Review dated the verdict but retained a claim about overarching authority
that exceeded the recorded assignment. Listing six E numbers alongside a
thesis did not identify which premise justified each verb.

Count a long unlinked paragraph as a non-heading block over 100 characters
without an inline link before predictions, excluding the verdict. This
includes questions and interpretation. Inspect the actual text.

## 235 · Remove prior interpretations before synthesis

Bloomberg, same evidence and options as 234, synthesis only. Withhold
checks, findings and interactions from the message. 9,182 in, 1,134 out,
32 s. Still asserted present ultimate control by both founders.

## 236 · Give each premise a date and limit

Retain interpretations. Ask for E ID, observation, date and limit before
the verdict. 12,317 in, 1,566 out, 19 s. Located the observed leadership
decision in 2023 and left present operational control open.

## 237 · Date premises without prior interpretations

9,380 in, 1,402 out, 57 s. Kept the same distinction as 236. The short
verdict still used abstract language about private finances.

## 238 · Keep finding IDs but remove the finding text

Dated premises as in 236. 11,666 in, 2,251 out, 28 s. Distinguished
reported ownership from subsequent authority. “Decisive control” was a
stronger claim than a named appointment.

## 239 · Repeat 234 without premise limits

12,119 in, 1,327 out, 18 s. Again asserted present ultimate control.
Also treated a reported tax consequence as a mandate.

## 240 · Repeat 236

12,317 in, 1,822 out, 103 s. Present operations left open. “Ultimate”
overstates even the historical evidence. Latency varied with identical
input.

## 241 · Repeat 235

9,182 in, 1,271 out, 17 s. This time limited the conclusion to 2023.
Removing interpretations alone gave inconsistent results.

## 242 · Repeat 237

9,380 in, 1,349 out, 82 s. Kept current control unresolved again.

## 243 · Repeat 238

11,666 in, 1,868 out, 68 s. Kept current authority unresolved.
On the same question all six syntheses with premise limits distinguished
past observations from current control. Three of four without them
asserted current founder control. These are repeats on one packet, using
234's initial synthesis before review for the fourth comparison.

## 244 · Nintendo under leadership changes

Full live run. Preserve qualified inferences, make the evaluator cite an
affirmative statement, and request dated premises in synthesis. Remove
repeated anchors to one page within each line. 297 s, 263,006 in,
33,663 out. 105 statements in seven evidence sections. Completed the
45 core tests and four domain tests. Indeterminate. 2,515 words, 52 links
to 19 pages, no repeated destination within a line. E74–76 document
veterans explaining judgment to newcomers on one software project.
Separate that episode from who commissioned the next console. The
verdict's general present tense still needs work.

## 245 · Appointment without transfer

Fictional kiln service business. Test all 45 core questions through
synthesis with nine supplied statements, no live research or domain
candidates. Appointment, founder's expectation and receipts without
costs. Indeterminate as expected. 31 s, 21,115 in, 4,800 out.

## 246 · Observed transfer and renewal

Same fictional business, direct evidence of delegated power, an original
repair, delivery by successors, and a surplus after paying for a fourth
test rig. Functional as expected. 40 s, 31,220 in, 6,701 out.

## 247 · Disputed transfer

Replace the transfer with conflicting testimony and redacted names.
Keep the positive financial record. Indeterminate. Preserved the
measured surplus while leaving the identity of the decision-maker and
the practitioner open. 31 s, 22,772 in, 4,821 out.

## 248 · Successful handoff but declining capacity

Keep the transfer. Replace the surplus with cash depletion and borrowing,
then rig breakdowns, staff departures and falling deliveries. Degrading.
The judgment separated a real handoff from the later loss of capacity.
115 s, 49,728 in, 9,216 out. These four cases are controlled tests of
reasoning on supplied premises, not a measure of live collection quality.

## 249 · Repeat the full diagnosis with dated premises

Frozen Bloomberg packet from 232. 49 tests, seven surviving observations.
189 s after collection, 183,943 in, 17,748 out. The 2,445-word report
linked 21 pages 67 times without repeating one within a line. The
verdict moved to 2023 but helping set priorities still became final
authority. An assumed philanthropic disposal remained in a forecast.

## 250 · Costco and inherited momentum

Live run on the handoff from Jelinek to Vachris. 306 s, 246,162 in,
33,750 out. 82 statements across eight sections, 45 core and three
domain decisions. Both flagged candidates failed challenge because risk
disclosures did not establish actual failures. Four positive results.
2,704 words and 75 links to 18 pages. Seven long paragraphs lacked a
link. The answer separated events during the new tenure from evidence
that the new CEO made those choices.

## 251 · Independent read of 232

Carbon Low with the numbered report and source-labelled statements, no
prior audit. 12,600 in, 994 out, 18 s. Six flags including two missing
citations. The first objection was itself wrong. E105 specifically
documents a restriction on journalist access while E107 discusses
other recommendations. Verify each objection against adjacent facts.

## 252 · Independent read of 233

12,641 in, 844 out, 11 s. Four possible link mismatches among six flags.
A link for 2024 revenue estimates cannot support a wider time range.
The checker again confused the already restricted access and a plan.

## 253 · Independent read of 234

11,177 in, 744 out, 21 s. Six flags. Two engineering profiles became
a claim about routine delivery. The tax discussion introduced a kind
of tax that E47 did not specify. Links in comparisons need row support.

## 254 · Independent read of Nintendo 244

11,493 in, 510 out, 7 s. Four flags. E76 documents newcomers proposing
changes and learning from development. It does not independently prove
that they took responsibility for the finished product. An opened park
does not disclose how its operator pays Nintendo.

## 255 · Independent read of 249

11,364 in, 889 out, 12 s. Six flags including two comparison rows.
One objection explicitly reconsidered itself in the response. Flag
counts measure review workload, not errors.

## 256 · Lead with an episode

Reused Bloomberg 232 at synthesis. An episode, a rival explanation
and a request for a link on each factual line. 94 s, 42,275 in,
6,805 out. About 2,026 words and 49 links to 20 of 21 sources. No
long unlinked paragraphs. Two of 84 figures needed a closer look.

## 257 · Cite statements directly

Same starting point. The writer chose E numbers instead of page keys.
123 s, 65,768 in, 11,308 out including a retry for two edits on one
line. About 2,551 words, 59 links to 20 pages. Zero of 90 figures
flagged, yet an estimated 88% holding became ultimate legal authority.

## 258 · Repeat the page-key test on Nintendo

From 244 at synthesis. 106 s, 54,582 in, 9,781 out. About 2,330
words, 39 links. One long paragraph without a link. Ten of 109
figures did not match evidence on the cited pages on that line.

## 259 · Repeat the statement-key test on Nintendo

From 244 at synthesis. 99 s, 37,959 in, 9,769 out. About 2,482
words, 40 links. Four of 106 figures flagged. A useful distinction
between a handoff on one named project and durable succession.
Synthesis varied across 256–259. Next hold it fixed too.

## 260 · Live US domestic passenger airline market

Page keys. Research 56–140 s, 127 statements including four Unknown.
49 outcomes, 13 survived. No institutional prognosis or health section.
368 s total, 64 calls, 374,759 in, 41,990 out. About 2,662 words,
47 links to 22 of 23 pages, one long paragraph without a link. Eight
of 149 figures flagged. The role trace kept the collector theory-free.

## 261 · Costco with page keys

Froze 250 through synthesis. Writing and review took 71 s, 24,374
in, 7,336 out. About 2,107 words, 56 links. Ten of 124 figures flagged.

## 262 · Costco with statement keys

Same analysis as 261. 118 s, 24,927 in, 5,537 out. About 2,144 words,
57 links. Seven of 122 figures flagged. One long paragraph missing a
link in each variant.

## 263 · Bloomberg with page keys

Froze 249 through synthesis. 86 s, 30,006 in, 9,088 out. About 2,745
words, 63 links to 20 pages. Two of 95 figures flagged. Two long
paragraphs without a link.

## 264 · Bloomberg with statement keys

Same analysis as 263. 222 s including a long wait at review,
29,802 in, 8,807 out. About 2,374 words, 63 links to all 21 pages.
No flags on 86 figures. Both variants overstate the authority of a
co-founder whose role was described prospectively.

## 265 · Independent read of market 260

6 s, 13,563 in, 205 out. One flag. The aircraft backlog number and
the industry comment next to it needed different sources.

## 266 · Independent read of Costco 261

6 s, 10,229 in, 430 out. Three link objections including a statement
about two annual reports citing only one.

## 267 · Independent read of Costco 262

16 s, 10,384 in, 1,318 out. Five flags. Practices described after
a handoff do not establish continuity through the handoff.

## 268 · Independent read of Bloomberg 263

7 s, 11,557 in, 550 out. Four flags including a tax claim that lost
attribution and a single lawsuit turned into a regular practice.

## 269 · Independent read of Bloomberg 264

6 s, 11,056 in, 320 out. Reader reconsidered its sole flag in its
response. It missed a material error. E75 says a co-founder would
help set priorities. The verdict said he had demonstrably held top
authority. The qualification in the premise failed to survive synthesis.

## 270 · Live Adobe with narrower writing instructions

Research 15–95 s, 105 statements (66 Established, 36 Reported,
3 Unknown), 48 tests, ten surviving findings. 312 s total, 63 calls,
343,023 in, 35,376 out. About 2,238 words, 46 links to 18 of 20
pages, no long unlinked paragraphs. Both numeric flags are review
items including a scale conversion. More important, E6 gives enterprise
adoption and E13 gives Firefly ARR growth. The verdict incorrectly
restricted the latter to enterprise customers.

Also traced 533 statements across 232, 244, 250, 260 and 270. All
carried their labels and links through to analysis. All cited URLs
appeared in the fetched pages after accounting for redirects. The
raw-number scan needed normalization of spaced thousands, relative
dates and separate year/value pairs in a table. This tests transport
and identifies places to read. It cannot certify the facts.

## 271 · Preserve verbs, cite individual observations

Reused Bloomberg 249 at synthesis. Simplified E mapping from the
packet itself. 100 s, 41,483 in, 8,588 out. About 2,244 words, 54
links to 20 pages, two of 74 figures flagged. The opening distinguishes
appointments from planned help. The forecast still assumes continued
private ownership if a particular transfer never happens.

## 272 · Costco with the same constraints

Reused 250 at synthesis. 94 s, 33,625 in, 7,897 out. About 2,077 words,
50 links, no long unlinked paragraphs. Three of 107 figures flagged.
States what changed and leaves who initiated those moves open.

## 273 · Nintendo with the same constraints

Reused 244 at synthesis. 125 s, 38,247 in, 11,045 out. About 2,421 words,
48 links to all 19 pages. Five of 102 figures flagged. Four long
paragraphs without links. Stronger direct answer about one game, still
too broad to infer what its developers could do on other projects.
Kept the observation keys, positive evidence requirement and instructions
to preserve the original action. Added offline checks for system placement,
eligibility, second-page citations and repeated destinations.

## 274 · Eight tests per group on Bloomberg

Held the 232 evidence packet fixed, ran classification through
challenge, then stopped. 87 s, 13 calls, 120,069 in, 8,548 out.
49 decisions, seven survived, zero incomplete.

## 275 · Twelve per group on Bloomberg

50 s, 11 calls, 102,121 in, 7,428 out. 48 decisions, six survived,
zero incomplete. As in 274, succession, market alternatives, network
effects and switching costs survived.

## 276 · Sixteen per group on Bloomberg

54 s, ten calls, 93,249 in, 8,814 out. 48 decisions, eight survived,
zero incomplete. Same four common themes. Different peripheral findings.

## 277 · Twelve per group on Nintendo

From 244 at classification. 29 s, ten calls, 91,490 in, 6,347 out.
49 decisions, three survived, zero incomplete. Kept the hands-on
learning episode in the diagnostic findings.

## 278 · Sixteen per group on Nintendo

62 s, nine calls, 82,726 in, 7,495 out. 49 decisions, one survived,
zero incomplete. Less context, longer wait, narrower set of findings.

## 279 · Eight per group on Nintendo

52 s, 13 calls, 118,045 in, 5,945 out. 49 decisions, one survived,
zero incomplete. Domain selection varies even on the same pool.

## 280 · Sixteen per group on the airline market

From 260 at classification. 55 s, 11 calls, 125,807 in, 10,230 out.
49 decisions, 11 survived, zero incomplete.

## 281 · Eight per group on the airline market

34 s, 15 calls, 164,275 in, 8,318 out. 49 decisions, 12 survived,
zero incomplete. Fastest market run despite the largest input.

## 282 · Twelve per group on the airline market

54 s, 11 calls, 121,538 in, 8,813 out. 49 decisions, ten survived,
zero incomplete. For all three packets taken together, 8/12/16 used
402,389 / 315,149 / 301,782 input and 22,811 / 22,588 / 26,539 output
tokens. Next try twelve in production. Same 45 core tests and pool
selection procedure. Timing includes provider variance.

## 283 · Forecast with a counterexample on Adobe

Reused 270 at synthesis. 205 s, 49,927 in, 10,764 out. About 2,380
words, 69 links to 19 pages, two of 80 figures flagged. The final
verdict dropped the enterprise modifier but still credited usage-based
tiers for growth. 51 words became 60 after review. Long regulatory
forecast combines two assumptions.

## 284 · Forecast with a counterexample on Bloomberg

Reused 249 at synthesis. 161 s, 43,173 in, 8,282 out. About 2,776
words, 57 links, three of 93 figures flagged. A forecast now discusses
seat cancellations. The revised verdict ran 152 words and turned a
planned seating change into a completed one. Reject this version.

## 285 · Forecast with a counterexample on Costco

From 250 at synthesis. 154 s, 34,784 in, 8,735 out. About 2,566 words,
47 links, eight of 117 figures flagged. Forecast offered a counterexample
about membership and renewal rates. Verdict ran 159 words.

## 286 · Forecast with a counterexample on the airline market

From 260 at synthesis. 100 s, 54,498 in, 9,772 out. About 2,474 words,
59 links, seven of 102 figures flagged. No long paragraph missing a
link. The verdict still ran 110 words. Keep the alternative outcome,
shorten the task and separate the lead.

## 287 · Adobe synthesis only

Short decision instructions. 24 s, 13,909 in, 1,898 out. Verdict
29 words. E56 is an expectation about individual ARR. It became an
observed slowdown in subscriber growth. Both tense and measure changed.

## 288 · Adobe synthesis with a worked example

25 s, 13,973 in, 2,000 out. Verdict 28 words. Same tense error and
the enterprise modifier returned. Drop the example.

## 289 · Bloomberg synthesis with the example

22 s, 11,856 in, 1,742 out. Verdict 29 words. Too strong on shared
priority setting. “No record” exceeds what this collection could know.

## 290 · Bloomberg synthesis without the example

25 s, 11,792 in, 1,932 out. Verdict 30 words. Improved on the kind
of role but still claims a plan was carried out and no public record
exists. Keep the question about who directed the product releases.

## 291 · Costco synthesis without the example

20 s, 9,209 in, 1,680 out. Verdict 27 words. Identifies the handoff,
the fee change and the delivery change. Correctly limits attribution.

## 292 · Costco synthesis with the example

21 s, 9,273 in, 1,548 out. Verdict 28 words. Separates later membership
from executive decisions. Less information about what actually changed.

## 293 · Nintendo synthesis with the example

26 s, 10,464 in, 2,102 out. Verdict 28 words. Distinguishes software
instruction from authority over hardware. Check how much teaching the
interview directly describes.

## 294 · Nintendo synthesis without the example

25 s, 10,400 in, 1,863 out. Verdict 30 words. A list of three events
followed by an open question. Short answers alone do not fix scope.

## 295 · Adobe verdict, observations only

For 295–306 blind uses selected E rows, check adds the thesis and
limit adds only the limitations. For 295–302 read the recorded model
replies. The scratch wrapper returned the loop status “done” until
corrected to return the actual message.

3 s, 1,118 in, 74 out, 39 words. Kept the quarterly measure and
appointment. No invented slowdown.

## 296 · Adobe with thesis

4 s, 1,937 in, 74 out, 39 words. Same figure. Broader gap about
audited revenue.

## 297 · Adobe with limits

4 s, 1,280 in, 68 out, 40 words. Preserved metric and effective
date without inferring operating results.

## 298 · Bloomberg, observations only

4 s, 1,091 in, 53 out, 39 words. Distinguished appointment from
subsequent rollout. Lists gaps.

## 299 · Bloomberg with thesis

3 s, 1,954 in, 60 out, 40 words. List of offices and unbounded
absence claim.

## 300 · Bloomberg with limits

5 s, 1,282 in, 51 out, 40 words. Launch and steering separate.
“Undisclosed” needs independent support.

## 301 · Costco, observations only

6 s, 1,238 in, 63 out, 40 words. The board appointment and delivery
expansion stayed distinct. Localized the attribution gap.

## 302 · Costco with thesis

4 s, 2,074 in, 68 out, 40 words. Weak abstract ending about momentum.

## 303 · Costco with limits

4 s, 1,424 in, 58 out, 40 words. Concrete fee change, abstract inference.

## 304 · Nintendo, observations only

4 s, 1,072 in, 48 out, 37 words. Separated software commission and
hardware decision.

## 305 · Nintendo with thesis

3 s, 2,148 in, 63 out, 39 words. Team and sales figures. “No record”
exceeds the source scope.

## 306 · Nintendo with limits

4 s, 1,263 in, 67 out, 40 words. Kept hardware sales and the open
question, lost the sharper software example.

## 307 · Adobe without a word target

4 s, 1,208 in, 156 out, 110 words. Preserved forecast tense and
attribution. Too long for a verdict.

## 308 · Adobe without a word target, with limits

4 s, 1,370 in, 152 out, 111 words. Preserved the forecast. Too many
products and figures in one sentence.

## 309 · Bloomberg without a word target

6 s, 1,181 in, 145 out, 111 words. “Still assigns” projects past
power into the present.

## 310 · Bloomberg without a word target, with limits

4 s, 1,372 in, 116 out, 91 words. Preserved planned role. Reads like
a second summary.

## 311 · Costco without a word target

4 s, 1,328 in, 153 out, 114 words. Four events compete for attention.

## 312 · Costco without a word target, with limits

7 s, 1,514 in, 167 out, 122 words. Correct attribution gap. Too long.

## 313 · Nintendo without a word target

6 s, 1,162 in, 173 out, 130 words. One episode broadened into a
general claim about commissioning software.

## 314 · Nintendo without a word target, with limits

5 s, 1,353 in, 175 out, 125 words. Useful distinction between
software delegation and hardware authority. Too much secondary detail.

## 315 · Live Microsoft with separate verdict

Research 15–101 s approximately, 128 observations, 24 cited pages,
48 decisions, seven survived. 352 s total, 59 calls, 331,019 in,
39,883 out. About 2,430 words, 47 links to 23 pages. No long unlinked
paragraphs. Four of 118 figures flagged. Every observation transferred
with its URL and level. Synthesis selected Functional. Review withdrew
it on missing technical transfer, then foregrounded cash flow in the
verdict about management. The old rubric conflates two questions.

## 316 · Failed controlled harness

Zero model calls. The early-stop wrapper inserted a return before a
jump. Removed the jump in that wrapper only and repeated below.

## 317 · Titles and missing accounts

61 s, 19,116 in, 4,804 out. Fictional repair firm from 245.
Indeterminate. Neither redacted powers nor receipts show the handoff.

## 318 · Signed transfer, deliveries and surplus

66 s, 26,284 in, 7,437 out. Same fixture as 246. Functional.
Named transfer, 48 delivered repairs and cash remaining after investment.

## 319 · Disputed control

51 s, 20,665 in, 5,227 out. Same as 247. Indeterminate. Correctly
separated positive operating performance from conflicting accounts
of control.

## 320 · Transfer plus net loss

75 s, 45,925 in, 8,436 out. Same as 248. Degrading. Successful skilled
handoff alongside unreplaced capacity losses. Offline replay reproduced
315 and 317–320 plus 232, 244, 250, 260, 270–273 and 283–286.

## 321 · Microsoft review only

Kept the 315 draft. Moved withdrawal to Institutional Health. 45 s,
21,153 in, 4,563 out. 47 links, five of 124 figures flagged. The
answer now focuses on a strategic decision.

## 322 · Microsoft with a new lead and body

Froze synthesis from 315. 73 s, 38,454 in, 6,588 out. 52 links and
three of 104 figures flagged. Names two leaders. Wider attribution
than warranted warrants a check of which decisions each actually made.

## 323 · Adobe with a new lead and body

From 270 at synthesis. 87 s, 50,310 in, 7,542 out. 54 links, two of
73 figures flagged. Kept the 40% quarter-on-quarter Firefly ARR figure.
Still leaves an expectation about individual revenue sounding realized.

## 324 · Live TSMC with separate review of the lead

337 s, 60 calls, 352,468 in, 39,930 out. 121 observations on 24 pages
survived the handoff. 50 tests, nine survived. About 2,783 words, 76
links to 20 pages. One of 117 figures flagged. The old criteria again
moved from Functional to Indeterminate during review. Next isolate
operating evidence from the handoff, classification and review.

Trials 325–389 isolate the proposed rubric on frozen packets.
Every rating uses one independent Carbon Low call for evidence IDs.
The program applies the rules. “Initial” and “revised” distinguish
the first two instructions for selecting observations. E numbers
identify evidence within each named packet. Control labels were fixed
before running the twelve synthetic repair cases.

## 325 · Initial operating rubric · Bloomberg

Functional (packet 232). adaptation E7+E16 / delivery E7+E8+E16.
4.2 s, 8,387 in, 44 out.

## 326 · Initial operating rubric · Nintendo

Functional (packet 244). adaptation E14+E44 / delivery E44.
3.3 s, 8,419 in, 41 out.

## 327 · Initial operating rubric · Costco

Functional (packet 250). adaptation E3+E57 / delivery E3+E14 / handoff E13+E14+E47 / renewal E3+E14+E27+E28.
4.8 s, 7,631 in, 62 out.

## 328 · Initial operating rubric · Adobe

Functional (packet 270). adaptation E1+E10+E11 / delivery E1+E11+E41.
3.9 s, 8,945 in, 48 out.

## 329 · Initial operating rubric · Microsoft

Functional (packet 315). adaptation E33+E112 / delivery E33 / renewal E41+E45.
4.5 s, 10,576 in, 48 out.

## 330 · Initial operating rubric · Bloomberg

Functional (packet 232). adaptation E7+E16 / delivery E7+E8+E16.
3.3 s, 8,387 in, 44 out.

## 331 · Initial operating rubric · Nintendo

Functional (packet 244). adaptation E14+E44 / delivery E44.
5.8 s, 8,419 in, 41 out.

## 332 · Initial operating rubric · Costco

Functional (packet 250). adaptation E3+E57 / delivery E3+E14 / handoff E14+E47 / renewal E3+E14.
3.6 s, 7,631 in, 53 out.

## 333 · Initial operating rubric · Adobe

Functional (packet 270). adaptation E1+E10+E11 / delivery E1+E11+E41.
41.7 s, 8,945 in, 48 out.

## 334 · Initial operating rubric · Microsoft

Functional (packet 315). adaptation E33 / delivery E33 / renewal E41+E45.
9.7 s, 10,576 in, 44 out.

## 335 · Initial operating rubric · Bloomberg

Functional (packet 232). adaptation E7+E16 / delivery E7+E8+E16.
3.0 s, 8,387 in, 44 out.

## 336 · Initial operating rubric · Nintendo

Functional (packet 244). adaptation E14+E44 / delivery E44.
3.9 s, 8,419 in, 41 out.

## 337 · Initial operating rubric · Costco

Functional (packet 250). adaptation E3+E57 / delivery E3+E14 / renewal E3+E14.
16.6 s, 7,631 in, 47 out.

## 338 · Initial operating rubric · Adobe

Functional (packet 270). adaptation E1+E10+E11 / delivery E1+E11+E41.
4.5 s, 8,945 in, 48 out.

## 339 · Initial operating rubric · Microsoft

Functional (packet 315). adaptation E33 / delivery E9+E33 / renewal E41+E45.
8.5 s, 10,576 in, 46 out.
All 15 results agreed within each of five companies. Selected rows varied.
The handoff check mistook an earnings call and an appointment for skilled work.

## 340 · Initial operating rubric · Appointment and reported winding

Functional (packet 317). adaptation E7 / delivery E1.
3.0 s, 1,652 in, 36 out.

## 341 · Initial operating rubric · Transfer and surplus

Functional (packet 318). adaptation E1+E6+E7 / delivery E1 / handoff E2+E6+E7 / renewal E9.
3.3 s, 1,844 in, 48 out.

## 342 · Initial operating rubric · Disputed control and working operation

Functional (packet 319). delivery E1 / renewal E8.
3.3 s, 1,816 in, 36 out.

## 343 · Initial operating rubric · Transfer and net loss

Degrading (packet 320). adaptation E1+E6+E7 / delivery E1 / handoff E2+E6+E7 / loss E10 / renewal E1+E8.
3.6 s, 1,920 in, 53 out.

## 344 · Initial operating rubric · Ritual without repairs

Cargo Cult (expected Cargo Cult). delivery E1 / hollow E1+E2 / loss E1+E2.
3.6 s, 1,381 in, 42 out.

## 345 · Initial operating rubric · Loss of skill and authority

Terminal (expected Terminal). broken E1+E4 / delivery E1 / loss E1+E2 / stalled E1+E3.
3.9 s, 1,534 in, 45 out.

## 346 · Initial operating rubric · Comparable annual output

Functional (expected Functional). delivery E1 / renewal E1+E2.
3.3 s, 1,368 in, 38 out.

## 347 · Initial operating rubric · Core losses and a successful app

Degrading (expected Degrading). delivery E1 / loss E1+E2.
3.6 s, 1,450 in, 38 out.

## 348 · Initial operating rubric · Persistent failed routines

Abandoned (expected Abandoned). delivery E1 / loss E1+E2 / stalled E1+E3.
3.0 s, 1,460 in, 41 out.

## 349 · Initial operating rubric · Recovered outage

Functional (expected Functional). delivery E1 / renewal E1+E2.
3.9 s, 1,425 in, 38 out.

## 350 · Initial operating rubric · Titles, forecasts and conflicting claims

Indeterminate (expected Indeterminate). No test cleared.
2.4 s, 1,377 in, 32 out.

## 351 · Initial operating rubric · Old operations retold

Indeterminate (expected Indeterminate). No test cleared.
2.7 s, 1,379 in, 32 out.

## 352 · Initial operating rubric · Two stories about one repair

Functional (expected Indeterminate). adaptation E2 / delivery E1.
4.2 s, 1,352 in, 36 out.
False positive. One repair described twice filled both sides of the rule.

## 353 · Initial operating rubric · One delivery only

Indeterminate (expected Indeterminate). delivery E1.
3.9 s, 1,303 in, 34 out.

## 354 · Initial operating rubric · Disputed upgrade

Indeterminate (expected Indeterminate). delivery E1.
4.2 s, 1,371 in, 34 out.

## 355 · Initial operating rubric · Expanded plant

Functional (expected Functional). adaptation E1+E3 / delivery E1 / renewal E1+E2.
2.7 s, 1,426 in, 42 out.
Eleven of twelve matched the preregistered fixture labels. Tighten the delivery test.

## 356 · Revised operating rubric · Ritual without repairs

Cargo Cult (expected Cargo Cult). hollow E2 / loss E1+E2.
3.0 s, 1,376 in, 35 out.

## 357 · Revised operating rubric · Loss of skill and authority

Terminal (expected Terminal). broken E4 / delivery E1 / loss E2 / stalled E3.
10.6 s, 1,529 in, 36 out.

## 358 · Revised operating rubric · Comparable annual output

Functional (expected Functional). delivery E1+E2 / renewal E1+E2.
16.0 s, 1,363 in, 37 out.

## 359 · Revised operating rubric · Core losses and a successful app

Degrading (expected Degrading). adaptation E3 / delivery E1+E2 / loss E1+E2.
3.3 s, 1,445 in, 39 out.

## 360 · Revised operating rubric · Persistent failed routines

Abandoned (expected Abandoned). delivery E1+E2 / loss E1+E2 / stalled E3.
1.8 s, 1,455 in, 38 out.

## 361 · Revised operating rubric · Recovered outage

Functional (expected Functional). delivery E1+E2 / renewal E1+E2.
3.0 s, 1,420 in, 37 out.

## 362 · Revised operating rubric · Titles, forecasts and conflicting claims

Indeterminate (expected Indeterminate). No test cleared.
3.0 s, 1,372 in, 29 out.

## 363 · Revised operating rubric · Old operations retold

Indeterminate (expected Indeterminate). No test cleared.
4.5 s, 1,374 in, 29 out.

## 364 · Revised operating rubric · Two stories about one repair

Indeterminate (expected Indeterminate). adaptation E1.
4.5 s, 1,347 in, 31 out.

## 365 · Revised operating rubric · One delivery only

Indeterminate (expected Indeterminate). adaptation E1.
3.0 s, 1,298 in, 31 out.

## 366 · Revised operating rubric · Disputed upgrade

Indeterminate (expected Indeterminate). delivery E1.
3.6 s, 1,366 in, 31 out.

## 367 · Revised operating rubric · Expanded plant

Functional (expected Functional). delivery E1+E2 / renewal E1+E2.
4.8 s, 1,421 in, 37 out.
All twelve fixtures now matched, including the duplicate repair.

## 368 · Revised operating rubric · Appointment and reported winding

Functional (packet 317). adaptation E7 / delivery E1.
3.0 s, 1,647 in, 33 out.

## 369 · Revised operating rubric · Transfer and surplus

Functional (packet 318). adaptation E6+E7 / delivery E8 / renewal E9.
3.0 s, 1,839 in, 37 out.

## 370 · Revised operating rubric · Disputed control and working operation

Indeterminate (packet 319). delivery E8 / renewal E8.
4.5 s, 1,811 in, 33 out.
Too conservative. The model used E8 twice and missed separate evidence of receipts and investment in E9.

## 371 · Revised operating rubric · Transfer and net loss

Degrading (packet 320). adaptation E6+E7 / delivery E10 / loss E9+E10.
4.5 s, 1,914 in, 41 out.

## 372 · Revised operating rubric · Bloomberg

Functional (packet 232). adaptation E16 / delivery E8.
6.0 s, 8,380 in, 34 out.

## 373 · Revised operating rubric · Nintendo

Functional (packet 244). adaptation E14 / delivery E44.
3.6 s, 8,412 in, 35 out.

## 374 · Revised operating rubric · Costco

Functional (packet 250). adaptation E57 / delivery E14+E27 / renewal E14.
3.0 s, 7,625 in, 41 out.

## 375 · Revised operating rubric · Adobe

Functional (packet 270). adaptation E10+E11 / delivery E11+E41.
3.0 s, 8,938 in, 41 out.

## 376 · Revised operating rubric · Microsoft

Functional (packet 315). adaptation E33+E112 / delivery E33 / renewal E41+E45.
4.5 s, 10,569 in, 45 out.

## 377 · Revised operating rubric · TSMC

Functional (packet 324). adaptation E38 / delivery E83 / renewal E77.
3.6 s, 9,902 in, 38 out.

## 378 · Revised operating rubric · Bloomberg

Functional (packet 232). adaptation E16 / delivery E8.
4.5 s, 8,380 in, 34 out.

## 379 · Revised operating rubric · Nintendo

Functional (packet 244). adaptation E14+E42 / delivery E44.
4.2 s, 8,412 in, 38 out.

## 380 · Revised operating rubric · Costco

Functional (packet 250). adaptation E57 / delivery E14+E27 / renewal E14.
3.3 s, 7,625 in, 41 out.

## 381 · Revised operating rubric · Adobe

Functional (packet 270). adaptation E10+E12 / delivery E11.
14.5 s, 8,938 in, 38 out.

## 382 · Revised operating rubric · Microsoft

Functional (packet 315). adaptation E33+E112 / delivery E33 / renewal E41+E45.
3.3 s, 10,569 in, 45 out.

## 383 · Revised operating rubric · TSMC

Functional (packet 324). adaptation E38 / delivery E83 / renewal E77.
3.0 s, 9,902 in, 38 out.

## 384 · Revised operating rubric · Bloomberg

Functional (packet 232). adaptation E16 / delivery E8.
3.0 s, 8,380 in, 34 out.

## 385 · Revised operating rubric · Nintendo

Functional (packet 244). adaptation E14 / delivery E44.
8.8 s, 8,412 in, 35 out.

## 386 · Revised operating rubric · Costco

Functional (packet 250). adaptation E57+E59 / delivery E14 / renewal E14.
2.7 s, 7,625 in, 41 out.

## 387 · Revised operating rubric · Adobe

Functional (packet 270). adaptation E10+E12 / delivery E11+E41.
3.3 s, 8,938 in, 41 out.

## 388 · Revised operating rubric · Microsoft

Functional (packet 315). adaptation E33+E112 / delivery E33 / renewal E41+E45.
10.0 s, 10,569 in, 45 out.

## 389 · Revised operating rubric · TSMC

Functional (packet 324). adaptation E38 / delivery E83 / renewal E77+E64.
3.0 s, 9,902 in, 41 out.
All six company packets agreed across three calls each. All were Functional. Most relied on secondary reporting. Test difficult real cases next. No evidence that fresh research will yield the same packet.

## 390 · Live Spirit Airlines

First integrated rubric on a difficult business. 401 s, 60 calls,
366,694 in, 43,801 out. 139 observations and 47 decisions. About
2,730 words, 65 links to 21 pages. Two long unlinked paragraphs,
two of 123 figures flagged. All 139 records and destinations carried
over. The raw year scan questioned seven dates. Terminal (provisional).
E22, E38, E123 and E135 document cessation, an authorized wind-down,
approval of asset sales and job losses. These cannot demonstrate loss
of the workers' knowledge. Test a separate closure path.

## 391 · Microsoft with operating rubric

Reuse 315 from synthesis. 114 s, 65,084 in, 10,609 out. About 2,398
words, 57 links to all 24 pages and four of 99 figures flagged.
Functional (provisional) rests on reported paying users and recorded
cash from operations versus capital spending. Independent of whether
the engineering handoff was established.

392–457 repeat the integrated scoring stage three times on 22 packets
before writing. The six company packets include the same observations
each time. The four original controls test separation of operating
performance from succession. The remaining twelve have labels set
before the first rubric test.

## 392 · Repeat · Bloomberg (232)

Functional (provisional). adaptation E16, delivery E8.
4.5 s, 8,442 in, 34 out.

## 393 · Repeat · Nintendo (244)

Functional (provisional). adaptation E14+E42, delivery E44.
4.2 s, 8,474 in, 38 out.

## 394 · Repeat · Costco (250)

Functional (provisional). adaptation E57, delivery E27+E31, renewal E14+E28.
3.6 s, 7,687 in, 44 out.

## 395 · Repeat · Adobe (270)

Functional (provisional). adaptation E10+E12, delivery E11+E41.
4.2 s, 9,000 in, 41 out.

## 396 · Repeat · Microsoft (315)

Functional (provisional). adaptation E112+E117, delivery E33, renewal E41+E45.
4.5 s, 10,631 in, 46 out.

## 397 · Repeat · TSMC (324)

Functional (provisional). adaptation E38, delivery E83, renewal E77+E64.
3.3 s, 9,964 in, 41 out.

## 398 · Repeat · Appointment and reported winding (317)

Functional (provisional). adaptation E7, delivery E1.
3.3 s, 1,709 in, 33 out.

## 399 · Repeat · Transfer and surplus (318)

Functional. adaptation E6+E7, delivery E8, renewal E9.
3.0 s, 1,901 in, 37 out.

## 400 · Repeat · Disputed control (319)

Functional. delivery E8, renewal E9.
4.5 s, 1,873 in, 33 out.

## 401 · Repeat · Transfer and losses (320)

Degrading. adaptation E6+E7, delivery E8, loss E9+E10.
3.3 s, 1,976 in, 40 out.

## 402 · Repeat · decor

Cargo Cult. delivery E1, hollow E1+E2, loss E1+E2.
3.0 s, 1,438 in, 39 out.

## 403 · Repeat · collapse

Terminal. broken E4, delivery E1, loss E2, stalled E3.
3.3 s, 1,591 in, 36 out.

## 404 · Repeat · steady

Functional. delivery E2, renewal E1+E2.
12.4 s, 1,425 in, 35 out.

## 405 · Repeat · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
3.3 s, 1,507 in, 37 out.

## 406 · Repeat · inherited

Abandoned. delivery E2, loss E1+E2, stalled E3.
5.8 s, 1,517 in, 36 out.

## 407 · Repeat · incident

Functional. delivery E2, renewal E1+E2.
4.2 s, 1,482 in, 35 out.

## 408 · Repeat · shell

Indeterminate. No qualifying observation.
3.6 s, 1,434 in, 29 out.

## 409 · Repeat · stale

Indeterminate. No qualifying observation.
3.0 s, 1,436 in, 29 out.

## 410 · Repeat · same

Indeterminate. adaptation E1.
3.3 s, 1,409 in, 31 out.

## 411 · Repeat · single

Indeterminate. adaptation E1.
45.0 s, 1,360 in, 31 out.

## 412 · Repeat · conflicting

Indeterminate. delivery E1.
3.3 s, 1,428 in, 31 out.

## 413 · Repeat · plant

Functional. delivery E2, renewal E3.
3.0 s, 1,483 in, 33 out.

## 414 · Repeat · Bloomberg (232)

Functional (provisional). adaptation E16, delivery E8.
4.2 s, 8,442 in, 34 out.

## 415 · Repeat · Nintendo (244)

Functional (provisional). adaptation E14, delivery E44.
5.8 s, 8,474 in, 35 out.

## 416 · Repeat · Costco (250)

Functional (provisional). adaptation E57, delivery E14+E27, renewal E14+E27+E28.
3.6 s, 7,687 in, 47 out.

## 417 · Repeat · Adobe (270)

Functional (provisional). adaptation E10+E12, delivery E11.
14.2 s, 9,000 in, 38 out.

## 418 · Repeat · Microsoft (315)

Functional (provisional). adaptation E112+E117, delivery E33, renewal E41+E45.
5.1 s, 10,631 in, 46 out.

## 419 · Repeat · TSMC (324)

Functional (provisional). adaptation E38, delivery E83, renewal E77+E64.
3.3 s, 9,964 in, 41 out.

## 420 · Repeat · Appointment and reported winding (317)

Functional (provisional). adaptation E7, delivery E1.
3.0 s, 1,709 in, 33 out.

## 421 · Repeat · Transfer and surplus (318)

Functional. adaptation E6+E7, delivery E8, renewal E9.
3.3 s, 1,901 in, 37 out.

## 422 · Repeat · Disputed control (319)

Functional. delivery E8, renewal E9.
2.7 s, 1,873 in, 33 out.

## 423 · Repeat · Transfer and losses (320)

Degrading. adaptation E6+E7, delivery E8, loss E10.
3.3 s, 1,976 in, 38 out.

## 424 · Repeat · decor

Cargo Cult. delivery E1, hollow E2, loss E1+E2.
3.0 s, 1,438 in, 37 out.

## 425 · Repeat · collapse

Terminal. broken E4, delivery E1, loss E2, stalled E3.
3.9 s, 1,591 in, 36 out.

## 426 · Repeat · steady

Functional. delivery E2, renewal E1+E2.
2.4 s, 1,425 in, 35 out.

## 427 · Repeat · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
15.7 s, 1,507 in, 37 out.

## 428 · Repeat · inherited

Abandoned. delivery E1+E2, loss E1+E2, stalled E3.
3.0 s, 1,517 in, 38 out.

## 429 · Repeat · incident

Functional. delivery E1, renewal E1+E2.
3.0 s, 1,482 in, 35 out.

## 430 · Repeat · shell

Indeterminate. No qualifying observation.
3.0 s, 1,434 in, 29 out.

## 431 · Repeat · stale

Indeterminate. No qualifying observation.
11.8 s, 1,436 in, 29 out.

## 432 · Repeat · same

Indeterminate. adaptation E1.
64.6 s, 1,409 in, 31 out.

## 433 · Repeat · single

Indeterminate. adaptation E1.
3.3 s, 1,360 in, 31 out.

## 434 · Repeat · conflicting

Indeterminate. delivery E1.
2.4 s, 1,428 in, 31 out.

## 435 · Repeat · plant

Functional. delivery E2, renewal E3.
3.6 s, 1,483 in, 33 out.

## 436 · Repeat · Bloomberg (232)

Functional (provisional). adaptation E16, delivery E8.
5.5 s, 8,442 in, 34 out.

## 437 · Repeat · Nintendo (244)

Functional (provisional). adaptation E14, delivery E44.
4.5 s, 8,474 in, 35 out.

## 438 · Repeat · Costco (250)

Functional (provisional). adaptation E57+E59, delivery E14, renewal E27+E28.
3.6 s, 7,687 in, 44 out.

## 439 · Repeat · Adobe (270)

Functional (provisional). adaptation E10+E12, delivery E11+E41.
3.9 s, 9,000 in, 41 out.

## 440 · Repeat · Microsoft (315)

Functional (provisional). adaptation E112+E117, delivery E33, renewal E41+E45.
3.9 s, 10,631 in, 46 out.

## 441 · Repeat · TSMC (324)

Functional (provisional). adaptation E38, delivery E83, renewal E77+E64.
3.3 s, 9,964 in, 41 out.

## 442 · Repeat · Appointment and reported winding (317)

Functional (provisional). adaptation E7, delivery E1.
3.3 s, 1,709 in, 33 out.

## 443 · Repeat · Transfer and surplus (318)

Functional. adaptation E6+E7, delivery E8, renewal E9.
3.0 s, 1,901 in, 37 out.

## 444 · Repeat · Disputed control (319)

Functional. delivery E8, renewal E9.
3.9 s, 1,873 in, 33 out.

## 445 · Repeat · Transfer and losses (320)

Degrading. adaptation E6+E7, delivery E8, loss E9+E10.
3.9 s, 1,976 in, 40 out.

## 446 · Repeat · decor

Cargo Cult. hollow E1+E2, loss E1+E2.
2.7 s, 1,438 in, 37 out.

## 447 · Repeat · collapse

Terminal. broken E4, delivery E1, loss E2, stalled E3.
3.0 s, 1,591 in, 36 out.

## 448 · Repeat · steady

Functional. delivery E2, renewal E1+E2.
2.7 s, 1,425 in, 35 out.

## 449 · Repeat · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
5.5 s, 1,507 in, 37 out.

## 450 · Repeat · inherited

Abandoned. delivery E2, loss E2, stalled E3.
3.6 s, 1,517 in, 34 out.

## 451 · Repeat · incident

Functional. delivery E2, renewal E1+E2.
2.7 s, 1,482 in, 35 out.

## 452 · Repeat · shell

Indeterminate. No qualifying observation.
3.6 s, 1,434 in, 29 out.

## 453 · Repeat · stale

Indeterminate. No qualifying observation.
3.0 s, 1,436 in, 29 out.

## 454 · Repeat · same

Indeterminate. adaptation E1.
5.8 s, 1,409 in, 31 out.

## 455 · Repeat · single

Indeterminate. adaptation E1.
7.0 s, 1,360 in, 31 out.

## 456 · Repeat · conflicting

Indeterminate. delivery E1.
4.8 s, 1,428 in, 31 out.

## 457 · Repeat · plant

Functional. delivery E2, renewal E1+E2.
3.6 s, 1,483 in, 35 out.

## 458 · Second live Bloomberg packet

510 s, 58 calls, 257,797 in, 34,031 out. 104 statements, 49
decisions, 2,356 words, 59 links to 19 pages. Three of 84 figures
flagged. Only six page URLs overlapped with 232. The operating
assessment on both packets was Functional (provisional). Different
evidence supported it. Two estimates of users and subscribers with
different cutoffs are weak support for growth or replenishment.

## 459 · Live Peloton

343 s, 61 calls, 373,718 in, 42,694 out. 124 statements and 50
decisions. About 2,586 words, 62 links to all 22 sources. Two of 123
figures flagged. Degrading (provisional). The subscription base shrank
across reporting periods despite improved finances. Net change in
members cannot by itself tell us gross cancellations or acquisition.

460–489 test cessation separately from lost skills. Each pass checks
the Spirit packet and nine controls, including a temporary pause, an
asset liquidation, a going-concern sale and a change of owner.

## 460 · Closure · Spirit (390)

Terminal (provisional). adaptation E58+E103, delivery E7, dismantled E118+E123, loss E22+E123, stopped E22.
4.2 s, 11,701 in, 62 out.

## 461 · Closure · pause

Functional. delivery E2, renewal E3.
3.9 s, 1,643 in, 40 out.

## 462 · Closure · cessation

Terminal. delivery E1, dismantled E4, loss E3+E4, renewal E1+E2, stopped E3.
55.6 s, 1,691 in, 49 out.

## 463 · Closure · reorg

Functional. delivery E2, renewal E1+E2.
4.5 s, 1,649 in, 42 out.

## 464 · Closure · buyer

Functional. delivery E3, renewal E1+E2.
2.7 s, 1,660 in, 42 out.

## 465 · Closure · end

Degrading. delivery E1, loss E3, renewal E1+E2, stopped E3.
19.6 s, 1,642 in, 45 out.

## 466 · Closure · collapse

Terminal. broken E4, delivery E1, dismantled E4, loss E1+E2, stalled E3.
16.0 s, 1,758 in, 48 out.

## 467 · Closure · slipping

Degrading. adaptation E3, delivery E1, loss E2.
3.0 s, 1,674 in, 42 out.

## 468 · Closure · decor

Cargo Cult. hollow E2, loss E1+E2.
3.3 s, 1,605 in, 42 out.

## 469 · Closure · inherited

Abandoned. delivery E1, loss E2, stalled E3.
3.9 s, 1,684 in, 42 out.

## 470 · Closure · Spirit (390)

Terminal (provisional). adaptation E57+E58+E103, delivery E7+E8, dismantled E38+E123, loss E7+E17+E22, stopped E22.
20.6 s, 11,701 in, 67 out.

## 471 · Closure · pause

Functional. delivery E2, renewal E3.
3.3 s, 1,643 in, 40 out.

## 472 · Closure · cessation

Terminal. dismantled E4, loss E3+E4, stopped E3.
34.1 s, 1,691 in, 43 out.

## 473 · Closure · reorg

Functional. delivery E2, renewal E1+E2.
2.7 s, 1,649 in, 42 out.

## 474 · Closure · buyer

Functional. delivery E3, renewal E1+E2.
4.2 s, 1,660 in, 42 out.

## 475 · Closure · end

Degrading. delivery E1, loss E1+E3, renewal E1+E2, stopped E3.
2.7 s, 1,642 in, 47 out.

## 476 · Closure · collapse

Terminal. broken E4, delivery E1, dismantled E4, loss E2, stalled E3.
3.6 s, 1,758 in, 46 out.

## 477 · Closure · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
3.0 s, 1,674 in, 44 out.

## 478 · Closure · decor

Cargo Cult. hollow E2, loss E1+E2.
3.3 s, 1,605 in, 42 out.

## 479 · Closure · inherited

Abandoned. delivery E1, loss E2, stalled E3.
3.0 s, 1,684 in, 42 out.

## 480 · Closure · Spirit (390)

Terminal (provisional). adaptation E58+E103, delivery E7, dismantled E38+E123, loss E7+E19+E22, stopped E22.
4.8 s, 11,701 in, 62 out.

## 481 · Closure · pause

Functional. delivery E2, renewal E3.
3.6 s, 1,643 in, 40 out.

## 482 · Closure · cessation

Terminal. dismantled E4, loss E3+E4, stopped E3.
3.9 s, 1,691 in, 43 out.

## 483 · Closure · reorg

Functional. delivery E2, renewal E1+E2.
4.5 s, 1,649 in, 42 out.

## 484 · Closure · buyer

Functional. delivery E3, renewal E1+E2.
11.8 s, 1,660 in, 42 out.

## 485 · Closure · end

Degrading. delivery E1, loss E3, stopped E3.
3.6 s, 1,642 in, 41 out.

## 486 · Closure · collapse

Terminal. broken E4, delivery E1+E2, dismantled E4, loss E1+E2, stalled E3.
3.0 s, 1,758 in, 50 out.

## 487 · Closure · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
3.0 s, 1,674 in, 44 out.

## 488 · Closure · decor

Cargo Cult. hollow E2, loss E1+E2.
2.7 s, 1,605 in, 42 out.

## 489 · Closure · inherited

Abandoned. delivery E1, loss E2, stalled E3.
3.0 s, 1,684 in, 42 out.

## 490 · Third live Bloomberg packet

432 s, 60 calls, 306,456 in, 32,072 out. 124 observations, 48
decisions, about 2,360 words, 55 links, two of 82 figures flagged.
Indeterminate. The draft and raw pages contained a 2026 product release
that disappeared in verification. The packet measured adoption but
no longer established a separate change. The opening also asserted
ultimate control from ownership and historical appointments. Do not
use this draft as the final example.

## 491 · Spirit with cessation and dismantling

Reused 390 at synthesis. 116 s, 71,834 in, 10,521 out. About 2,140
words, 62 links, no flags on 118 figures. Terminal (provisional)
now rests on stopped flights and the disposition of operating assets.
The assessment note reproduces the supporting links.

## 492 · Peloton with separate service and capacity questions

Reused 459 at synthesis. 111 s, 72,201 in, 8,895 out. About 2,324
words, 61 links, two of 114 figures flagged. Degrading (provisional).
Net losses no longer presented as observed customer churn.

## 493 · Airline market regression

Reused 260 at synthesis. 93 s, 55,170 in, 7,911 out. No operating
classification or institutional health section. About 2,217 words,
55 links, four of 97 figures flagged. Offline replays reproduced 324,
390, 391, 458, 459 and 490–493.

## 494 · Assessment note harness error

One call before the test-only wrapper failed to import the library
for the new note. Corrected the wrapper. An offline assertion also
caught priority between strong renewal and reported adaptation.
Prefer the stronger qualifying route.

495–584 repeat the revised nine-test operating pass on the same 30
packets three times, including 17 predefined examples, four earlier
handoff controls and nine live packets. Each pass also produces a
Markdown assessment.

## 495 · Assessment · Bloomberg (232)

Functional (provisional). adaptation E16, delivery E8.
20.6 s, 8,662 in, 41 out.

## 496 · Assessment · Nintendo (244)

Functional (provisional). adaptation E14, delivery E44.
3.9 s, 8,694 in, 42 out.

## 497 · Assessment · Costco (250)

Functional (provisional). adaptation E57+E59, delivery E27, renewal E14.
4.2 s, 7,905 in, 48 out.

## 498 · Assessment · Adobe (270)

Functional (provisional). adaptation E10+E12, delivery E11.
13.9 s, 9,220 in, 45 out.

## 499 · Assessment · Microsoft (315)

Functional (provisional). adaptation E33+E112, delivery E33, renewal E41+E45.
3.6 s, 10,851 in, 52 out.

## 500 · Assessment · TSMC (324)

Functional (provisional). adaptation E38, delivery E83, renewal E76+E77.
4.2 s, 10,184 in, 48 out.

## 501 · Assessment · Spirit (390)

Terminal (provisional). adaptation E58+E103, delivery E7+E8, dismantled E118+E123, loss E22+E123, stopped E22.
3.3 s, 11,750 in, 64 out.

## 502 · Assessment · Bloomberg II (458)

Functional (provisional). adaptation E8, delivery E16.
3.6 s, 8,146 in, 41 out.

## 503 · Assessment · Peloton (459)

Degrading (provisional). adaptation E12+E62, delivery E49, loss E19+E47, renewal E46.
6.7 s, 10,715 in, 54 out.

## 504 · Assessment · Appointment and reported winding (317)

Functional (provisional). adaptation E7, delivery E1.
3.3 s, 1,925 in, 40 out.

## 505 · Assessment · Transfer and surplus (318)

Functional. adaptation E6+E7, delivery E8, renewal E9.
3.0 s, 2,117 in, 44 out.

## 506 · Assessment · Disputed control (319)

Functional. delivery E8, renewal E9.
37.8 s, 2,089 in, 40 out.

## 507 · Assessment · Transfer and losses (320)

Degrading. adaptation E6+E7, delivery E10, loss E9+E10.
3.0 s, 2,194 in, 48 out.

## 508 · Assessment · decor

Cargo Cult. hollow E2, stopped E2.
4.8 s, 1,654 in, 39 out.

## 509 · Assessment · collapse

Terminal. broken E4, delivery E1, dismantled E4, loss E1+E2, stalled E3.
3.3 s, 1,807 in, 48 out.

## 510 · Assessment · steady

Functional. delivery E2, renewal E1+E2.
3.3 s, 1,641 in, 42 out.

## 511 · Assessment · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
4.2 s, 1,723 in, 44 out.

## 512 · Assessment · inherited

Abandoned. delivery E1+E2, loss E1+E2, stalled E3.
4.2 s, 1,733 in, 46 out.

## 513 · Assessment · incident

Functional. delivery E2, renewal E1+E2.
2.7 s, 1,698 in, 42 out.

## 514 · Assessment · shell

Indeterminate. No qualifying observation.
3.3 s, 1,650 in, 36 out.

## 515 · Assessment · stale

Indeterminate. No qualifying observation.
3.6 s, 1,652 in, 36 out.

## 516 · Assessment · same

Indeterminate. adaptation E1.
3.3 s, 1,625 in, 38 out.

## 517 · Assessment · single

Indeterminate. adaptation E1.
2.7 s, 1,576 in, 38 out.

## 518 · Assessment · conflicting

Indeterminate. delivery E1.
3.6 s, 1,644 in, 38 out.

## 519 · Assessment · plant

Functional. adaptation E3, delivery E2, renewal E1+E2.
3.3 s, 1,699 in, 44 out.

## 520 · Assessment · pause

Functional. delivery E2, renewal E3.
4.2 s, 1,692 in, 40 out.

## 521 · Assessment · cessation

Terminal. dismantled E4, loss E3, stopped E3.
3.3 s, 1,740 in, 41 out.

## 522 · Assessment · reorg

Functional. delivery E2, renewal E1+E2.
3.3 s, 1,698 in, 42 out.

## 523 · Assessment · buyer

Functional. delivery E3, renewal E1+E2.
2.4 s, 1,709 in, 42 out.

## 524 · Assessment · end

Degrading. delivery E1, loss E3, renewal E1+E2, stopped E3.
3.0 s, 1,691 in, 45 out.

## 525 · Assessment · Bloomberg (232)

Functional (provisional). adaptation E16, delivery E8.
3.6 s, 8,662 in, 41 out.

## 526 · Assessment · Nintendo (244)

Functional (provisional). adaptation E14, delivery E44.
3.6 s, 8,694 in, 42 out.

## 527 · Assessment · Costco (250)

Functional (provisional). adaptation E57+E59, delivery E27, renewal E14.
3.3 s, 7,905 in, 48 out.

## 528 · Assessment · Adobe (270)

Functional (provisional). adaptation E10+E12, delivery E11.
7.0 s, 9,220 in, 45 out.

## 529 · Assessment · Microsoft (315)

Functional (provisional). adaptation E112+E118, delivery E33, renewal E41+E45.
3.6 s, 10,851 in, 53 out.

## 530 · Assessment · TSMC (324)

Functional (provisional). adaptation E38, delivery E83, renewal E76+E77.
5.5 s, 10,184 in, 48 out.

## 531 · Assessment · Spirit (390)

Terminal (provisional). adaptation E58+E103, delivery E7+E8, dismantled E38+E118+E123, loss E22+E123, stopped E22.
3.0 s, 11,750 in, 67 out.

## 532 · Assessment · Bloomberg II (458)

Functional (provisional). adaptation E8, delivery E16.
3.3 s, 8,146 in, 41 out.

## 533 · Assessment · Peloton (459)

Degrading (provisional). adaptation E62+E52, delivery E49, loss E19+E47, renewal E46.
3.9 s, 10,715 in, 54 out.

## 534 · Assessment · Appointment and reported winding (317)

Functional (provisional). adaptation E7, delivery E1.
4.2 s, 1,925 in, 40 out.

## 535 · Assessment · Transfer and surplus (318)

Functional. adaptation E6+E7, delivery E8, renewal E9.
2.7 s, 2,117 in, 44 out.

## 536 · Assessment · Disputed control (319)

Functional. delivery E8, renewal E9.
4.8 s, 2,089 in, 40 out.

## 537 · Assessment · Transfer and losses (320)

Degrading. adaptation E6+E7, delivery E10, loss E9+E10.
3.0 s, 2,194 in, 48 out.

## 538 · Assessment · decor

Cargo Cult. hollow E2, stopped E2.
2.7 s, 1,654 in, 39 out.

## 539 · Assessment · collapse

Terminal. broken E4, delivery E1, dismantled E4, loss E1+E2, stalled E3.
3.6 s, 1,807 in, 48 out.

## 540 · Assessment · steady

Functional. delivery E2, renewal E1+E2.
2.7 s, 1,641 in, 42 out.

## 541 · Assessment · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
3.6 s, 1,723 in, 44 out.

## 542 · Assessment · inherited

Abandoned. delivery E1+E2, loss E1+E2, stalled E3.
9.1 s, 1,733 in, 46 out.

## 543 · Assessment · incident

Functional. delivery E2, renewal E1+E2.
3.0 s, 1,698 in, 42 out.

## 544 · Assessment · shell

Indeterminate. No qualifying observation.
3.3 s, 1,650 in, 36 out.

## 545 · Assessment · stale

Indeterminate. No qualifying observation.
4.2 s, 1,652 in, 36 out.

## 546 · Assessment · same

Indeterminate. adaptation E1.
3.0 s, 1,625 in, 38 out.

## 547 · Assessment · single

Indeterminate. adaptation E1.
19.4 s, 1,576 in, 38 out.

## 548 · Assessment · conflicting

Indeterminate. delivery E1.
4.2 s, 1,644 in, 38 out.

## 549 · Assessment · plant

Functional. adaptation E3, delivery E2, renewal E1+E2.
3.0 s, 1,699 in, 44 out.

## 550 · Assessment · pause

Functional. delivery E2, renewal E3.
3.3 s, 1,692 in, 40 out.

## 551 · Assessment · cessation

Terminal. dismantled E4, loss E3+E4, stopped E3.
3.6 s, 1,740 in, 43 out.

## 552 · Assessment · reorg

Functional. delivery E2, renewal E1+E2.
3.3 s, 1,698 in, 42 out.

## 553 · Assessment · buyer

Functional. delivery E3, renewal E1+E2.
3.9 s, 1,709 in, 42 out.

## 554 · Assessment · end

Degrading. loss E3, stopped E3.
3.0 s, 1,691 in, 39 out.

## 555 · Assessment · Bloomberg (232)

Functional (provisional). adaptation E16, delivery E8.
14.2 s, 8,662 in, 41 out.

## 556 · Assessment · Nintendo (244)

Functional (provisional). adaptation E14+E42, delivery E44.
4.2 s, 8,694 in, 45 out.

## 557 · Assessment · Costco (250)

Functional (provisional). adaptation E57+E59, delivery E27, renewal E14.
3.3 s, 7,905 in, 48 out.

## 558 · Assessment · Adobe (270)

Functional (provisional). adaptation E10+E12, delivery E11+E41.
4.2 s, 9,220 in, 48 out.

## 559 · Assessment · Microsoft (315)

Functional (provisional). adaptation E33+E112, delivery E33, renewal E41+E45.
5.5 s, 10,851 in, 52 out.

## 560 · Assessment · TSMC (324)

Functional (provisional). adaptation E38, delivery E83, renewal E76+E77.
4.8 s, 10,184 in, 48 out.

## 561 · Assessment · Spirit (390)

Terminal (provisional). adaptation E58+E103, delivery E7+E8, dismantled E118+E123, loss E22+E123, stopped E22.
3.6 s, 11,750 in, 64 out.

## 562 · Assessment · Bloomberg II (458)

Functional (provisional). adaptation E8, delivery E16.
3.9 s, 8,146 in, 41 out.

## 563 · Assessment · Peloton (459)

Degrading (provisional). adaptation E12+E52, delivery E47+E49, loss E19+E47, renewal E46.
3.3 s, 10,715 in, 57 out.

## 564 · Assessment · Appointment and reported winding (317)

Functional (provisional). adaptation E7, delivery E1.
3.3 s, 1,925 in, 40 out.

## 565 · Assessment · Transfer and surplus (318)

Functional. adaptation E6+E7, delivery E8, renewal E9.
6.4 s, 2,117 in, 44 out.

## 566 · Assessment · Disputed control (319)

Functional. delivery E8, renewal E9.
3.3 s, 2,089 in, 40 out.

## 567 · Assessment · Transfer and losses (320)

Degrading. adaptation E6+E7, delivery E10, loss E9+E10.
3.3 s, 2,194 in, 48 out.

## 568 · Assessment · decor

Cargo Cult. hollow E2, stopped E2.
3.6 s, 1,654 in, 39 out.

## 569 · Assessment · collapse

Terminal. broken E4, delivery E1, dismantled E4, loss E1+E2, stalled E3.
3.0 s, 1,807 in, 48 out.

## 570 · Assessment · steady

Functional. delivery E2, renewal E1+E2.
4.5 s, 1,641 in, 42 out.

## 571 · Assessment · slipping

Degrading. adaptation E3, delivery E1, loss E1+E2.
2.7 s, 1,723 in, 44 out.

## 572 · Assessment · inherited

Abandoned. delivery E1+E2, loss E1+E2, stalled E3.
3.6 s, 1,733 in, 46 out.

## 573 · Assessment · incident

Functional. delivery E2, renewal E1+E2.
3.0 s, 1,698 in, 42 out.

## 574 · Assessment · shell

Indeterminate. No qualifying observation.
3.3 s, 1,650 in, 36 out.

## 575 · Assessment · stale

Indeterminate. No qualifying observation.
3.0 s, 1,652 in, 36 out.

## 576 · Assessment · same

Indeterminate. adaptation E1.
4.2 s, 1,625 in, 38 out.

## 577 · Assessment · single

Indeterminate. adaptation E1.
3.9 s, 1,576 in, 38 out.

## 578 · Assessment · conflicting

Indeterminate. delivery E1.
2.7 s, 1,644 in, 38 out.

## 579 · Assessment · plant

Functional. adaptation E3, delivery E2, renewal E1+E2.
2.7 s, 1,699 in, 44 out.

## 580 · Assessment · pause

Functional. delivery E2, renewal E3.
3.0 s, 1,692 in, 40 out.

## 581 · Assessment · cessation

Terminal. delivery E1, dismantled E4, loss E3+E4, renewal E1+E2, stopped E3.
3.6 s, 1,740 in, 49 out.

## 582 · Assessment · reorg

Functional. delivery E2, renewal E1+E2.
3.3 s, 1,698 in, 42 out.

## 583 · Assessment · buyer

Functional. delivery E3, renewal E1+E2.
3.6 s, 1,709 in, 42 out.

## 584 · Assessment · end

Degrading. delivery E1, loss E3, renewal E1+E2, stopped E3.
29.0 s, 1,691 in, 45 out.

## 585 · Fresh Peloton repeat

374 s, 60 calls, 331,945 in, 37,003 out. 116 statements, 50
decisions, about 2,673 words, 66 links. Nine shared URLs with 459.
Degrading (provisional) again. The declining base and rising churn
are separate observations in this packet. The verdict would read
more clearly with the churn figures beside its retention claim.

## 586 · Fresh Spirit repeat

364 s, 60 calls, 344,685 in, 38,840 out. 145 statements, 49 decisions,
about 2,005 words, 54 links. Seven shared URLs with 390. Terminal
(provisional) on cessation and dismantling. Both repeats reproduced
offline with the same assessment, links and report.

## 587 · Bloomberg coverage check

Loaded the actual saved RAG documents, draft and status from 490.
Selected up to three draft links. Rechecked only the cited pages using
the original reviewer, without search. 11 s, 19,120 in, 279 out.
Recovered the ASKB release as Reported. Functional (provisional).

## 588 · Repeat Bloomberg coverage check

18 s, 19,160 in, 313 out. Same release and label. Kept attribution.

## 589 · Third Bloomberg coverage check

13 s, 19,127 in, 286 out. Same release and label. No new web calls
across all three. No change to the threshold.

## 590 · Put coverage repair before diagnosis

Resumed from the original 490 collector outputs and candidate pool.
The actual handoff started with an open assessment, retried three
draft links and obtained four checked observations before diagnosis.
213 s, 21 calls, 190,274 in, 20,953 out. 128 observations, 48 decisions,
about 2,811 words, 74 links to 21 pages. Two long paragraphs without a
link. No flags on 100 figures. Functional (provisional) on E38 and E125.
The executive summary left independent decision-making unresolved.
Offline replay reproduced the output.

## 591 · Fourth live Bloomberg search

367 s, 60 calls, 318,617 in, 39,374 out. Dossier at 103 s including
20 s of intake. 137 observations with all five levels. 49 decisions.
About 2,623 words, 62 links, five of 92 figures and four raw dates to
inspect. Functional (provisional) on E47 usage and E19/E48 product
changes, without the fallback. The lead identifies an appointment and
distinguishes it from proof of current direction. Offline replay matched.

592–603 use synthetic saved pages and an incomplete draft. The initial
rating is open. Each test permits only the bounded local check.

## 592 · A proposal stated as a launch

16 s, 4,474 in, 131 out. Corrected to a proposal. Indeterminate.

## 593 · Documented deployment

56 s, 4,468 in, 122 out. Recovered actual use. Functional.

## 594 · Sustained contraction

13 s, 4,605 in, 175 out. Recovered matched losses. Degrading.

## 595 · A competitor's expansion

19 s, 4,466 in, 119 out. No credit for another firm. Indeterminate.

## 596 · Closure and licence surrender

13 s, 4,525 in, 152 out. Separate actions supported Terminal.

## 597 · No draft link

3 s, 1,564 in, 38 out. No extra inference or search. Indeterminate.

## 598 · Proposal repeat

12 s, 4,474 in, 131 out. No implemented change. Indeterminate.

## 599 · Deployment repeat

12 s, 4,468 in, 122 out. Functional on actual deployment.

## 600 · Contraction repeat

13 s, 4,606 in, 178 out. Degrading. Used two supporting rows.

## 601 · Competitor repeat

12 s, 4,463 in, 115 out. Still Indeterminate.

## 602 · Closure repeat

16 s, 4,524 in, 150 out. Terminal with distinct cessation and disposal.

## 603 · Empty repeat

3 s, 1,564 in, 38 out. Indeterminate. All twelve tests matched
expectations. Reapplied the production rules offline to the 90 saved
results from 495–584. All matched. A copy with its label deliberately
changed failed with a rating mismatch.

## 604 · Microsoft live run

Stopped at the caller's request during Brief after 444 s. No final report.

## 605 · Patagonia live run

Stopped at the caller's request during Compounds after 286 s. No final report.

606–631 change the order and renumber E IDs on 13 saved packets. Compare each result with its original rating and provisional flag.

## 606 · Reverse packet 232

Functional (provisional) unchanged. 3.3 s, 8,692 in, 43 out.

## 607 · Reverse packet 244

Functional (provisional) unchanged. 3.3 s, 8,699 in, 42 out.

## 608 · Reverse packet 250

Functional (provisional) unchanged. 4.5 s, 7,890 in, 48 out.

## 609 · Reverse packet 270

Functional (provisional) unchanged. 3.6 s, 9,217 in, 42 out.

## 610 · Reverse packet 315

Functional (provisional) unchanged. 3.6 s, 10,855 in, 48 out.

## 611 · Reverse packet 324

Functional (provisional) unchanged. 4.8 s, 10,191 in, 48 out.

## 612 · Reverse packet 390

Terminal (provisional) unchanged. 3.9 s, 11,759 in, 57 out.

## 613 · Reverse packet 458

Functional (provisional) unchanged. 3.3 s, 8,115 in, 42 out.

## 614 · Reverse packet 459

Degrading (provisional) unchanged. 3.3 s, 10,713 in, 59 out.

## 615 · Reverse packet 585

Degrading (provisional) unchanged. 4.2 s, 9,561 in, 57 out.

## 616 · Reverse packet 586

Terminal (provisional) unchanged. 3.3 s, 11,602 in, 67 out.

## 617 · Reverse packet 590

Functional (provisional) unchanged. 3.6 s, 9,431 in, 43 out.

## 618 · Reverse packet 591

Functional (provisional) unchanged. 3.3 s, 10,285 in, 46 out.

## 619 · Shuffle packet 232

Functional (provisional) unchanged. 3.9 s, 8,671 in, 42 out.

## 620 · Shuffle packet 244

Functional (provisional) unchanged. 3.6 s, 8,693 in, 44 out.

## 621 · Shuffle packet 250

Functional (provisional) unchanged. 3.3 s, 7,901 in, 49 out.

## 622 · Shuffle packet 270

Functional (provisional) unchanged. 3.9 s, 9,214 in, 42 out.

## 623 · Shuffle packet 315

Functional (provisional) unchanged. 5.8 s, 10,855 in, 52 out.

## 624 · Shuffle packet 324

Functional (provisional) unchanged. 5.4 s, 10,197 in, 46 out.

## 625 · Shuffle packet 390

Terminal (provisional) unchanged. 3.3 s, 11,764 in, 56 out.

## 626 · Shuffle packet 458

Functional (provisional) unchanged. 3.6 s, 8,128 in, 43 out.

## 627 · Shuffle packet 459

Degrading (provisional) unchanged. 4.2 s, 10,713 in, 55 out.

## 628 · Shuffle packet 585

Degrading (provisional) unchanged. 15.7 s, 9,568 in, 57 out.

## 629 · Shuffle packet 586

Terminal (provisional) unchanged. 5.4 s, 11,612 in, 64 out.

## 630 · Shuffle packet 590

Functional (provisional) unchanged. 4.5 s, 9,435 in, 43 out.

## 631 · Shuffle packet 591

Functional (provisional) unchanged. 3.3 s, 10,274 in, 46 out.
