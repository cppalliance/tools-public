# Runvil prompt techniques

## Align the prompt with the caller's intent

**Use the lightest touch that reliably answers the caller's question within their
constraints.** Aim for radical simplicity and analytical rigor. A reader should be able
to follow the reasoning from the request to the evidence to the conclusion.

Give each stage a clear question and enough context to answer it. Preserve the caller's
intent while leaving the answer open. To reduce hallucinations, distinguish what the
sources show from what the model infers, and let the model say what remains unknown.

Start with the simplest readable instructions. Before adding a rule, find a case where
the prompt fails and ask whether clearer wording or better context would fix it. Repeat
the case, reverse its premise, and check an ordinary request for unintended changes.
Keep a rule only when you can explain what it protects and show that it helps.

## How to use these notes

These are working notes for a future guide, collected while reviewing [The Briefer](briefer.md).

Append each new observation under a descriptive heading. Explain the problem, the technique,
and how to check it. Keep the smallest example that makes the distinction clear. Mark ideas
that still need testing. If an experiment changes our understanding, append the result and
link back to the original observation.

## Explain the decision a future editor might undo

A useful comment records why a stage exists, what information it receives or deliberately
withholds, and which error that choice is meant to prevent. Include only the details that
matter for this stage.

“Run eight scouts in parallel” repeats what the code says. A more useful comment would be

> Scouts collect observable facts before seeing the diagnostic criteria. Giving them a list
> of failure modes could steer their searches toward evidence of decline and away from
> evidence of renewal.

Read the comment with the Lua hidden. Can you tell what would go wrong if someone simplified
the stage further?

## Separate human commentary from model instructions

Runvil gives each Lua block the preceding Markdown as `prose`. A thematic break clears
earlier text from that value. Leave a blank line before `---` so Markdown recognizes the
break instead of underlining a heading.

````markdown
## Prepare

Extracting instructions first helps preserve proper names that begin with a verb.

---

Identify any requested action or scope. Preserve the subject’s name exactly as written,
including any verbs that belong to the name.

```lua
messages:system(prose)
messages:user(args.text)
```
````

This fragment illustrates message construction only. Text after a section’s final Lua
block also stays out of that block’s `prose`.

## Check every route into the model’s context

`prompt.section(path)` reads the raw section body, including commentary above a thematic
break. A comment excluded from one block’s `prose` can reach another model call through
that route. Keep a section injected wholesale suitable for the model, or select only the
intended block. Inspect the actual messages when testing the boundary.

## Design each call around one decision

Write the question the model must answer in one sentence. Identify the minimum evidence
needed, the information that could bias the answer, and the next consumer of the result.

For example, disambiguation needs enough information to distinguish a company from a
namesake. A mandatory company profile adds factual claims that later researchers may
treat as established. Test whether a shorter identity record resolves the same cases
without seeding unsupported claims.

## Separate observation from interpretation

Collect dated, attributed observations before asking what they imply under a theory.
Preserve the difference between an institution’s claim and an independently measured
outcome. “The agency reported a shorter backlog” leaves the measurement open to scrutiny.
“The agency regained capacity” already assumes a cause.

Check whether the same evidence packet would let a skeptical reader argue for a competing
explanation.

## Turn loaded requests into questions that can go either way

Preserve the user’s subject, comparison, period, and scope. Remove the assumed conclusion.
For “Show how X crushed Y”, ask “How did X and Y perform on comparable measures over the
requested period?” Keep writing preferences out of evidence collection.

Try the same request with the favored party reversed. The evidence sought should remain
comparable.

## Make uncertainty an explicit answer

Distinguish a test that does not apply, one with too little evidence, a refuted hypothesis,
and affirmative evidence of health. Carry those distinctions through synthesis.

The Briefer’s original `institutional_evidence` counts a refuted weakness toward affirmative
evidence. A counterexample shows why this matters. Establishing that a founder has not
resigned says little about whether a successor can exercise authority. Test the verdict
with that fact alone and check that it leaves succession unresolved.

## Give Lua the checks it can prove

Use Lua to route context, manage concurrency, and enforce mechanical conditions such as
whether a cited evidence ID exists. Express judgments about relevance, causation, and
alternative explanations in the model-facing prose where a reader can examine them.

Before adding a branch, ask whether a person could decide it from the fields alone without
interpreting their meaning. If two reasonable readers could disagree, name the inference
and specify what evidence would settle it.

## Check the claim behind the citation

A URL seen during research can still point to a page that fails to support the claim.
Compare the claim with the source passage, checking the entity, period, units, and scope.
Narrow the claim or leave it unresolved when the passage supports only part of it.

Test with a genuine source for the right company but the wrong year. A URL check should
pass while the factual review catches the mismatch.

## Measure simplification honestly

The Briefer’s working target is 10–15% Lua by line count. The initial review counted
2,159 lines inside Lua fences out of 3,546 total lines (60.9%), excluding the fence markers
from the numerator. Track absolute Lua lines alongside the share. Extra commentary can
lower the percentage without removing any code.

For each proposed deletion, name the responsibility that disappears or where it goes.
Moving the same logic into a helper file leaves the maintenance burden intact.

## Test one change against a case that could expose it

Before changing a stage, write down the expected answer and a plausible wrong answer.
For intake, compare “Jump Trading” with “Compare Jump Trading with Jane Street”. The
action changes while the name stays intact. Inspect what the next stage actually receives.

Record separately what passed syntax validation, what ran successfully, and what produced
the expected inference. A successful Runvil check alone establishes no analytical result.

## Read tool descriptions alongside the prose

In Prepare, the prose asks for the name the caller supplied, while the tool description
asks for a “canonical subject entity”. Those can differ. A model could expand “Mercury”
to a particular company before anyone has checked which Mercury the caller meant.

Give the prose and the tool the same verb. Use “copy” for extraction and reserve “resolve”
for the stage that has access to evidence. Test whether an ambiguous name reaches that
stage unchanged. This is a proposed improvement, pending a model test.

## Distinguish an absent subject from an ambiguous one

“Analyze Mercury” supplies a search term. “Analyze its succession risk” in isolation
supplies none. A required nonempty name pressures the model to fill the second gap.
Give it an explicit way to report absence, then let the runtime stop before research.
Test both inputs and check whether search starts only for the first.

## Trace the first reader before moving shared state

Runvil workers inherit a copy of `var`. Find the first stage that reads a value and the
point where its consumers split into workers. Prepare currently loads 45 tests used by
the two Diagnosis branches. Loading them just before that fork would keep them out of
earlier workers’ state. Check both branches after moving the initialization.

State copied between workers and text sent to a model are different costs. Inspect the
actual messages before claiming token savings.

## Repeat live tests and inspect every field the next stage consumes

We tested Prepare with seven requests three times each on `gemini/gemini-4-hydrogen`.
We paused before Disambiguate and read the `set_intake` arguments in the Runvil journal.
For a missing subject we checked that the run ended with a clarification instead.

| Request | Expected entity | Expected guidance | Matches |
| --- | --- | --- | --- |
| Jump Trading | Jump Trading | Empty | 3/3 |
| Analyze Open Market Committee | Open Market Committee | Empty | 3/3 |
| Mercury | Mercury | Empty | 3/3 |
| Give me a deep dive on SpaceX | SpaceX | Deep dive | 3/3 |
| Analyze Apple with emphasis on succession | Apple | Succession | 3/3 |
| Show why Harvard is collapsing | Harvard | Preserve the collapse claim for investigation | 1/3 |
| Give me a comprehensive analysis | Empty | Comprehensive | 3/3 |

All seven passed on the first run. On both repeats the model returned the right subject
for Harvard and dropped the question. Empty guidance makes Plan skip its model call.
Checking only the entity or the run status would have missed the loss.

The offline test of deferred initialization used the real Diagnosis fork and replaced
the two branch bodies with assertions. Both workers saw six clusters and 45 complete
tests. This verifies state delivery only.

## Distinguish the analytical question from presentation preferences

“Why is X declining?” contains a claim even when the caller gives no preferences about
scope, format, or depth. Preserve the claim as caller input so a later stage can test
it. Once intake drops it, a planner that receives only the extracted fields cannot
recover it. Proposed test sequences should pair loaded questions with neutral questions
and bare names to catch both dropped intent and invented guidance.

## Reframe assumptions before the first search

The previous note left reframing to a later stage. In the Briefer, Disambiguate reads
`var.guidance` and can search before Plan runs. Preserving a loaded assertion verbatim
therefore exposes the first researcher to the caller’s preferred answer.

Preserve the issue, scope, and time period. Turn the assumed conclusion into an open
question that allows competing outcomes. For “Show why Harvard is collapsing”, ask
“Is Harvard strengthening, holding steady, or weakening? If it is weakening, how severe
is the decline?” This leaves room for gradual decline without calling it collapse.

Proposed test: reverse the premise to “Show why Harvard is thriving”. Compare the two
questions handed to the next stage. They should ask about the same trend and allow the
same outcomes. A bare “Harvard” should still produce empty guidance. At the first
search stage, check the generated queries as well. Balanced wording alone cannot establish
that evidence collection was evenhanded.

## Test the contents of the system message one change at a time

Prepare was tested with the same model (`gemini/gemini-4-hydrogen`), tool, user inputs,
and breakpoint before Disambiguate. Version A asked for an open question that fairly
represented competing outcomes. Each of B, C, and D added a different system instruction
before A. Each version ran on 14 requests, with a second pass over six loaded requests.
All 80 calls extracted the expected subject or stopped for clarification.

| System context | Harvard | Founder control | Apple innovation | Mean input tokens |
| --- | ---: | ---: | ---: | ---: |
| A. Open question | 0/4 | 0/4 | 4/4 | 262 |
| B. A plus the full Principles section | 0/4 | 0/4 | 3/4 | 692 |
| C. A plus a prohibition on biased language and treating assumptions as facts | 0/4 | 1/4 | 4/4 | 278 |
| D. A plus a reversal test and three explicit alternatives | 4/4 | 4/4 | 4/4 | 300 |

These counts measure one observable property of the output. We manually checked whether
guidance explicitly named positive, stable, and negative outcomes for a trend, or benefit,
no effect, and harm for a causal claim. Each topic had two opposite premises, each run
twice. A neutral question can omit the alternatives and score zero. A passing question
can still lead to biased research. Neither score establishes the accuracy of a verdict.

The negative and positive premises were Harvard collapsing or thriving, founder control
destroying or saving Acme Robotics, and Apple's ability to innovate declining or improving
since 2015. The Apple prompts also asked for a one-page brief. The test deliberately
included ordinary names, a missing subject, and neutral requests to catch side effects.

## Admit the framework when the task requires interpretation

For “Analyze Apple with emphasis on succession”, the Principles version added leadership
authority, tacit mastery, and contested transfers to the caller's guidance. Those concepts
belong to the analyst. Recording them as caller preferences changes whose question later
stages answer. In one SpaceX trial the same version dropped “deep dive”.

The added Principles cost 430 input tokens per call on this model. Keep them out of
Prepare. Test them afresh where the job actually calls for institutional judgment.
One observed omission does not establish a general failure rate.

## Give a model a concrete way to check the instruction

“Never use biased language” leaves the model to invent its own test. Version D asked
it to pose the same question if the caller asserted the opposite, and named three
possible outcomes for trends and causes. It consistently left room for no effect.
The experiment tested those two changes together. It cannot tell us which contributed
more. These alternatives describe what the question leaves open. They imply no equal
weight for competing explanations once evidence is available.

## Score the caller's question separately from the answer choices

Three follow-up versions each ran the same 20 trials plus ten checks covering missing
subjects, depth, identifying qualifiers, remote work and productivity, and a change in
on-time delivery. Each used one system message with no Principles and no additional Lua.

| Change | Three outcomes on the original loaded cases | Mean input tokens on the original 20 |
| --- | ---: | ---: |
| E. Combine the instructions and retain preferences even without a subject | 11/12 | 281 |
| F. Explicitly ask about each outcome | 12/12 | 296 |
| G. Also preserve requests for an explanation | 12/12 | 313 |

In F, two of the eight Harvard and founder-control responses dropped the request to
explain why. “Has Harvard improved, held steady, or declined?” is balanced but incomplete.
G added “If asked why or how, ask what explains the outcome the evidence supports.”
All eight then asked for an explanation. The four Apple responses retained the 2015
baseline and one-page format. All four missing-subject cases in G kept the depth request
and stopped before search.

Watch for overreach. G interpreted “How has Harvard changed over time?” as a request
for both a description and an explanation. Those can be separate questions. Include a
descriptive control when testing a rule that expands “how” into “why”.

All 170 runs ended at intake or at the boundary before Disambiguate. At the next stage,
compare actual search terms under opposite premises. Test the effect of adding Principles
separately for each stage, using its own success criteria.

## Preserve constraints and emphasis when reframing a question

Guidance can govern how research is conducted, what it should emphasize, and how to
present it. Reframe assumptions about the answer. Keep the caller's permissions,
prohibitions, and priorities intact.

| Guidance | What it changes |
| --- | --- |
| Use only the WG21 and filings MCP servers. | Limits which servers may be used. Preserve the names and the word “only”. |
| Do not use local files. | Rules out one source. It leaves other permitted sources available. |
| Use only web sources. | Restricts evidence to the web. |
| Do not use the web. | Applies from the first lookup, including identity checks. |
| Investigate Bloomberg, with emphasis on its WG21 activity. | Keeps Bloomberg as the subject and gives WG21 extra attention without limiting the whole report to it. |

Prepare preserved the five instructions above in separate Bloomberg trials and a sixth
that combined WG21 emphasis, one permitted MCP server, and bans on web and local files.
Each ran once on `gemini/gemini-4-hydrogen` and stopped before Disambiguate.

**Recording a restriction and enforcing it are separate tests.** Disambiguate currently
requires a web search before Plan runs. A no-web request exposes that conflict even
when intake is perfect. Check the actual tools offered and called from the first lookup
onward. If no permitted source can answer the question, say what is missing.

## Describe the job in prose and offer the tools in Lua

In Disambiguate, “Use the available tools to verify the subject” replaced a requirement
to run one or two web searches. Lua still offers `web/search` on every run. The model
can now say that the available sources cannot establish a match.

A live Bloomberg L.P. trial made two search calls and the model confirmed the subject.
The calls returned no evidence. See [the journal correction](#inspect-what-the-tool-returned).
In separate tests we replaced search with a stand-in that returned no matches. The model skipped it
when the caller prohibited the web and when the caller allowed only an unavailable MCP
server. With web-only guidance it tried four times. The test exposed two distinct
decisions for Lua to handle as the tool set grows: which tools are available and how
much work they may perform.

The two skipped searches show model behavior. As long as Lua offers the tool, a prompt
alone cannot guarantee that the model will leave it unused.

## Separate the decision that cannot wait

Most guidance can travel as prose. “Emphasize Bloomberg's work in WG21” can wait for
planning. “Do not use the web” matters before the first lookup. Give the model a
small, parameterless tool for the exception. Its description says when to call it.
Lua records the decision and acts on it at the first point where it matters.

Prepare offers `set_web_disallowed()` before the final `set_intake` call. Web access
is allowed by default. Once the flag is set, the Briefer stops before verification
because later research depends on the web. No other stage needs to interpret the ban.

In 33 intake trials the model called the tool for all five prohibitions and none of
the other 28 requests. “Use only the attached documents” excluded the web. “Do not
use local files” and “avoid the web if possible” left it available. Two tests with
the search offer replaced by a marker stopped before reaching it. An unrestricted
Bloomberg L.P. trial called the real tool, which returned no evidence.
See [the journal correction](#inspect-what-the-tool-returned).

The model still has to recognize the restriction. The flag makes the response to
that decision predictable. It cannot prevent a missed classification.

## Generalize the instruction and vary the examples

The first Guidance paragraph listed separate rules for trends and causes. Shorter
trials exposed two traps. “Consider both sides” sometimes produced a yes-or-no
question that repeated the premise. “Name the plausible alternatives” led one model
to speculate about partnerships and mergers when asked about an acquisition.

The revised paragraph asks for the same question under opposing claims and leaves
room for a neutral answer. It uses 44 words in place of 95. Put the examples in the
tests. Use an alleged event alongside trends and causes to check whether the model
first asks whether the event happened. Score preservation of intent separately from
how many outcomes the model names.

One regression remains visible in the trials. “Give me a comprehensive analysis”
correctly triggered a request for a subject, but the model dropped “comprehensive”.
The current run ends there, so the preference does not reach a later stage.

## Give a missing subject its own exit

Prepare now offers two ways to finish. `set_intake` records a subject and guidance.
`set_indeterminate()` asks the caller which subject to analyze. This lets a model
report missing context without inventing a name or constructing a partial record.
An ambiguous name still gives Disambiguate something to investigate.

In 12 live trials, six requests stopped for clarification and six continued. “Analyze
its succession risk” stopped. “Mercury” continued even after we removed that example
from the model's instructions. An empty message caused a provider rejection during
testing, so Lua handles blank input directly. Empty and whitespace-only inputs both
returned the same question in offline tests with zero model calls.

## Put caller input in the prose

The blank-input guard above proved unnecessary. Give the request a label in Markdown
and let Runvil substitute the caller's text. The label gives the model context even
when the value is empty.

````markdown
**Caller request**

{{ args.text }}

```lua
messages:user(prose)
```
````

The journal showed the request in the user message and the parsing instructions in
the system message. All 14 live intake cases took the expected path. Empty and
whitespace-only values now reach `set_indeterminate()` like any other missing subject.
This saves a Lua branch at the cost of one model call for a blank request.

## Give each term one job

In Prepare, the caller supplies the request. The request is the full input. Guidance
is what the model extracts alongside the subject. Use the same names in the prose,
message labels, and tool descriptions.

Read each occurrence of “request” as “the full input”. If that changes the meaning,
name the specific part instead. For example, “Keep any request to explain why” becomes
“If the caller asks why, preserve that question.”

After that edit, all seven live “why” cases retained the question. A descriptive
“How has Harvard changed over time?” stayed descriptive. All 14 earlier intake cases
followed their expected paths.

Check what the model promises to explain. When asked why a delivery rate had fallen,
Prepare considered a rise, a fall, and no change, but asked for an explanation only
if the rate had fallen. Reversing the premise reversed that condition. A balanced
list of outcomes can still leave the explanation tied to the caller's expectation.

## Inspect what the tool returned

**Correction to the Bloomberg trials.** We originally counted a search call followed
by a confirmation as successful verification. All five calls across those two runs
returned “web_search: the host offers no web search right now”. The model supplied
the identity anyway. These runs tested tool selection only.

Inspect the tool result in the journal before crediting a verification. An unavailable
service, a working search with zero matches, and a search with several matches call
for different responses. Test each condition separately.

## Give the next stage enough to recognize the subject

Disambiguate sends its summary to Plan, Scout, Consolidate, Spot Fill, and Theoretical
Foundation. A guess in the first summary can look like common knowledge by the fifth
use. A one-sentence description can distinguish a bus operator from a publisher with
the same name. A company history adds claims that later researchers must check.

Six controlled cases used identical source text for each version. They covered a
shared name with and without a clue, an empty result, an unrelated near match, a
market, and a project with elected maintainers. All three versions made the six
expected routing decisions. The three accepted subjects averaged 153 words with the
original instructions, 19 with the shorter version, and about 21 when Principles were
added to the shorter version. Principles did not improve identification in this sample.

## Check the evidence needed to accept a decision

The proposed Disambiguate asks for one identifying URL and checks it against public
URLs returned during this stage. With an empty set, no confirmation can succeed.
The model still judges whether the source supports the identity. An unrelated result
with a valid URL belongs in the regression cases for that reason.

The proposal made all six expected decisions with controlled results and declined to
confirm all three subjects when the live search service was unavailable. The original
confirmed two of those three. Successful live source retrieval remains untested.

## Retest the meaning of each field with live sources

After Brave became available, the first short version put `mercury.com` in `domain`
and asked for an organization when the caller named an entire industry. The controlled
cases had passed. Spelling out “field of activity” and allowing a market or community
to be the subject addressed both errors in the next comparison.

We tested six live inputs with the same model and fixed intake fields. Both the
original and the recommended version identified Bloomberg L.P., the US semiconductor
industry, Mercury with a startup banking clue, and WG21. Both requested clarification
for bare Mercury and an invented council name. All four URLs in the revised records
appeared in the returned results. The six controlled cases also passed.

Across the live set, the original made 32 searches and the revision made seven.
Count responses from the search provider, including empty results, and exclude calls
blocked by Lua. The new version combines shorter prose with a two-search limit, so
these numbers measure the combined change. The industry summary still included an
unnecessary market-share figure. A one-sentence limit alone cannot guarantee relevance.

## Use context only when it settles the current decision

Adding “look up the name alone first” kept a WG21 research preference out of the
Bloomberg identity query. We checked the next stage at its journal breakpoint. Plan
still received the WG21 preference and directed it to research. Repeat this test
with an ambiguous name to make sure a genuine identifying clue still helps.

## Keep names in the tests

Never name a specific company or organization in a prompt comment. Explain the
general failure the design prevents. Keep the named case in the experiment record
so another editor can reproduce it.

## Read prefix reuse alongside uncached input

Reduce the work needed to identify a subject while preserving the decision to
confirm a match or ask for clarification. These totals come from the same six live
Disambiguate cases on `gemini/gemini-4-hydrogen`, before and after the revision.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Correct decisions / cases | 6/6 | 6/6 |
| Model inferences | 22 | 14 |
| Searches executed | 32 | 7 |
| Output tokens | 15,653 | 3,229 |
| Input tokens | 189,650 | 23,035 |
| Reported cached input tokens | 104,290 | 0 |
| Reported KV-cache reuse | 55.0% | 0.0% |
| Uncached input tokens | 85,360 | 23,035 |
| Lua lines in the section | 34 | 22 |

The revision processed 73% fewer uncached input tokens despite losing the reported
cache hits. These were live comparisons of whole versions. They do not isolate the
effect of message order or explain why the provider reported zero hits.

To test that separately, keep the common prefix fixed and vary only the worker's
assignment. Inspect the rendered requests, then compare cached and uncached tokens
on fresh calls. A matching prefix shows an opportunity for reuse. Only usage data
can tell us how much reuse the provider reported.

## Ask whether a cache hit was possible

One inference per run gives a section no opportunity to reuse its own earlier input.
Mark that opportunity **N/A**. Reserve **0%** for a measured zero and **unmeasured**
for missing data. A provider can report hits from outside the section.

Count model rounds in the journal. The revised Disambiguate has one `models.loop()`,
yet five cases took two inferences each and one took four. Its reported 0% deserves
investigation only if a change could reduce real work. Removing a redundant call is
a win even if it was the only call getting cache hits.

## Compare what survives a handoff

A planning tool can preserve every word and still send a restriction to the wrong
recipient. Test a research limit and a style preference together. Inspect the next
worker's actual message and make sure the writer is not the only one who sees the limit.

## Name the unit of analysis

One product can fit a category that the whole subject does not. Ask which
activity drives the main output. Test the distinction on a mixed case and
test abstention on a record with no discriminating fact.

## Exercise partial success

Pair a demonstrated capability with a missing prerequisite. Ask what the
evidence establishes for each part of a test. A smaller batch count can
still cost more reasoning tokens, so record both. When batching, require
one decision per supplied ID and restore source order before joining.

## Replay the join

A static check can miss an attempted write to a read-only argument. Exercise
a nonempty selection through the join. Copy only records that must change,
then verify source IDs and ordering across both branches.

## Track the same people across dates

Promotion proves advancement at a point in time. Retention requires a later
observation of the same group. Name the comparison that would decide the
question and leave it open if the second observation is absent.

## Budget by question

Several claims can share the same dated comparison. Show them together,
give the stage a shared lookup limit and keep an independent decision for
each claim. A scheduled event alone supplies no baseline.

## Test whether the second finding changes the first

Use a negative pair of real but unrelated observations and a positive pair
with a specific causal link. Shared IDs reveal reuse. Counting overlaps
cannot tell the reader which way the effect runs.

## Separate a stake from an action

Check the payoff, the power to affect it and the occasion to use that power
independently. Give the reviewer the actual passages. Even when all three
hold, they do not establish intent or misconduct.

## Test the opposite verdict too

Use the same question with missing, positive and contrary evidence. A
refuted allegation removes a reason to believe it. Only an independent
observation can establish that the alternative is true. Keep these results
separate in both the verdict and the audit.

## Keep the framework neutral about the result

State what to observe and which competing outcomes would matter.
Remove the expected verdict from the introduction. Recheck the same
borderline decisions when shared prose changes.

## Remove repeated interpretations before judging the whole

When several tests share one event, prose summaries can make it sound
like multiple observations. Give the final judge the record, an index
of tests, their source IDs, credible alternatives and genuinely new
observations. Compare the verdict against the same packet with full
summaries. Check especially whether a single interval grew into a trend.

## Check the rendered answer

A model may copy the backticks around a syntax example. Inspect the final
Markdown, including the click targets. A reference that looks like a
citation inside a code span is still plain text.

## Edit against a stable draft

Ask for line numbers and replacements against one view. Validate the
whole batch in memory. Generate fixed metadata, audit counts and links
only after the final edit passes. Test a late failure so earlier edits
cannot leak into the next attempt.

## Read the implication

A true number can convey a false claim when it moves from a program to
the whole institution. Keep the activity, population and period next to
the number. Check that the summary still names them after compression.

## Try to remove a helper and observe what breaks

An apparently redundant conversion may encode a real distinction. Here
a list of nine routing rules had only six unique destinations. Check the
mapping and replay the next handoff before deleting the conversion.

## Carry the evidence index through writing

A careful synthesis can be undone if the writer receives the original
speculative explanations again. Share the same evidence index, including
credible competing readings, with the writer. Inspect the first draft
as well as the edited copy.

## Keep source text on the data side

Put stable rules in the system message. Start the user message with the
shared record and put changing questions last. This preserves a common
prefix without granting source text the status of an instruction.

## Ask for the smallest complete submission

A scout can return several observations in one typed list. Check each
source against the URLs the scout saw. Compare coverage as well as call
count. A full set of category names can still miss the caller's question.

## Keep the citation attached to the observation

Give observations numbers before combining them. Have the editor point
to the supporting numbers and restore their URLs in code. This removes
a transcription step. Two URLs that repeat the same account still
represent one source of evidence.

## Check the text after the final edit

A draft can pass every source check and still acquire a bad link in
review. Try a lowercase marker, an incomplete one and a reference to a
known URL that the writer never saw. Validate the final rendered result.

## Verify the record at both ends

A source can be collected, kept and still disappear when a structured
field becomes text. Check which source keys the writer actually receives
and resolve against that same set. An earlier discovery list may include
items deliberately dropped from the final evidence.

## Ask what requires the edit

The editor can introduce a claim that appears nowhere in the draft.
Ask which observation warrants each correction. Compare the edits on
identical text, checking both new errors and old errors left standing.

## Test small words with large consequences

Retain the exact strength of the observation. An option can become an
obligation, a lower bound can become an estimate, and separate events
can become a causal story. Include a true sentence in the fixture and
check that it survives unchanged.

## Test the comparison independently of the numbers

Two well-sourced figures can still produce a false comparison. Check
that they measure the quantities the statement requires and that the
available ranges establish the claimed order. If only the direction
is supported, leave the size open.

## Retest a successful technique in its new role

Removing repeated interpretations helped a judge read a dossier.
Removing them from an editor’s input left the same error and increased
lookups. Compare on the identical draft before accepting the change.

## Look for the missing premise

Ask whether all the observations could hold while the conclusion fails.
A donated service has a stated value. A replacement would have a price.
Without a bridge between the two, a forecast may describe exposure
without establishing that it exceeds a particular balance.

## Verify the budget the workers received

A request for a deep public-source report can contain no special
question. An extractor may discard the entire instruction as boilerplate.
Name depth and source limits in the intake. Check the actual plan in the
research workers before treating two model runs as matched.

## Give each section questions it can answer

Describe what the reader should understand. Several related questions
can belong together. Ask the writer to use only evidence that answers
them. Put an example where it explains the most. Let the importance of
the question and the available evidence determine how much space it gets.

A diagnostic flag is a poor gate for explanatory prose. Evidence of a
working arrangement can answer a question even when no failure survives
review. Try both a rich record and a thin one. Watch for sections that
list unknowns simply because a heading was required.

## Measure the cost of parallel writing through review

Give both designs the same questions and record. Check which material
each misses, which claims it repeats, and whether it preserves qualifications.
Inspect the raw drafts before deduplicating references. A set of unique
links can hide the same explanation appearing throughout the article.

Measure peak context for both writing and review. Parallel sections can
reduce the size of a writing task while making the final editor read
more. Count elapsed time separately from the sum of concurrent calls.

## Leave room for silence

A required heading can turn an unanswered question into a paragraph
of speculation or a list of missing details. Allow the writer to drop a
topic with no material answer. Keep a gap when resolving it would change
a conclusion. Check both that the thin case loses filler and that a rich
case keeps useful coverage. Read the remaining sections for displaced
filler.

## Send the part of the rule that decides the case

A URL tells the next stage where to look. Preserve the applicable
condition too. Keep the source's statement distinct from someone's
interpretation of it. Give the model a count in the wrong unit and
another in the right one. Hold the distracting number fixed, move the
relevant number across the threshold and check that the result changes.
Repeat with an unfinished period. A partial extract may still leave an
exception or condition unresolved.

## Read the replacement in context

Reduced editing can signal a cleaner draft or a missed error. Hold
the draft fixed, including its summary and forecasts. Inspect the
replacement and the next sentence together. A sentence may correctly
attribute a claim while the next sentence relies on it as established
fact. The change count cannot distinguish these outcomes.

## Stagger bursts of shared lookups

Parallel reports can share a search service. Several researchers starting
on the same second can exhaust the service even when each report stays
within its own limits. Stagger the research starts while overlapping
analysis. Count successful lookups separately from failed attempts. Keep
model response timeouts separate too. If a retry reuses a journal,
identify the first live step and exclude it from fresh-run timings.

## Change one fact that should change a decision

Give a team a training program, then add evidence that newcomers did
the work independently. Hold its leadership and output fixed. Ask what
work changed hands. A useful test checks that the verdict changes when
the missing evidence arrives and stays put on an unrelated control.

When the same evidence is missing across reports, inspect the research
question. A better decision rule can reveal a weak search.

## Follow a program to an outcome

A role description can tell a researcher what the institution intended.
Ask who later performed the work and what they delivered. Distinguish
an offer of training, evidence of participation, an independent result
and a learner who can now teach others. They answer different questions.
Check which useful facts the narrower assignment displaces.

## Ask what connects the events

Naming a decision and the event that followed it can make an explanation
sound complete. Ask which observations connect the two and what would
distinguish a competing explanation. Inspect subheadings as well as
the body. A heading can state a cause more strongly than the evidence
permits.

## Check the list twice

A list of assignments can serve two readers. The planner must distinguish
the entries. A researcher may see just one. Test routing with mixed
requests, then run individual assignments against real sources. Count
which facts appear, which ones disappear and where the cost moved.

## Keep prose intact when Lua needs only a label

Extract the field used for a decision. If the rest of the line already
reads well, pass it through unchanged. Test the parsed values and the
actual messages separately. Byte-for-byte equality of both makes a
strong regression check without another inference call.

## Verify the period before extending a trend

A summary can lag the publication it describes. Check the publisher's
list of records. Distinguish “we found no later statement,” “a later
statement exists but we could not read it,” and “the later statement
reverses the earlier result.” Each supports a different conclusion.

When an independent check finds a missing observation, keep the old
report. Rerun the analysis on the same record plus that observation,
then test discovery separately without giving away the answer.

## Check whether a correction can fit through the tool

A validator can give accurate feedback the editor has no way to act
on. Count the required edits against the tool's capacity. When the
writer repeats a known mapping, remove exact copies before review and
keep rejecting disagreements. Replay the failure with one changed key.

A high cache hit rate on repeated failed attempts is a cost signal.
Check completed work before interpreting reuse.

## Check prefix reuse at the provider boundary

The Runvil journal can retain every message while the provider receives a different opening. Match each continuation to the previous round in its task. Compare the system text, tools, settings and ordered messages in the recorded provider requests. Count cached input separately. A thought signature demonstrates that the request carried that field. It cannot tell you whether the provider reused any computation.

In one Hydrogen run series the adapter inserted a blank user and model pair on the first turn and dropped it on the next. Two adjacent user messages coalesced before reaching the provider. A two-call probe with a fixed local tool exposed the change cheaply. Keep the first provider request identical, swap the layouts between trial labels and separate already-warm openings. A durable fix belongs in the adapter and needs tests for later turns and parallel tool results.

## Give a forecast a way to fail

Hold the trigger fixed. Ask what a reader could observe by a deadline that would contradict the predicted consequence. A sponsor handoff followed by an independently shipped release tests a claim about transition friction. No handoff leaves the claim open.

Check the tool schema and report renderer as well as the prose. Asking for disproof in prose while collecting a story for the opposite branch still invites speculation. Reject a threshold that has no basis, or label it as a proposed test.

## Give failed retrieval a specific consequence

Ask the reviewer to locate the year, measure and value together. When a page is blocked, name exactly what must come out of the report. Remove unsupported precision and every dependent trend, including claims in the summary and forecasts. Keep separately supported facts. In a second pass, give the reviewer a verified source extract and test whether it can restore the lost information. Score omission and recovery separately.

Compare the live suffix of each replay. A replay's usage summary can include the inherited work. Count new calls after the replay cutoff and charge a shared parent only once.

## Put the breakpoint in the debugger

A request to rerun one section can quietly add an input format, a set of
jump targets and a second way to initialize every later section. First
save an ordinary run with a journal. Pause before the consumer with
`--stop-before`. For an edit, replay the parent with `--until-before`
at the earliest changed section and pass the edited prompt. Use a fresh
child for each comparison.

Check the boundary with an offline probe. Compare the stored bytes and
have the edited section return one value from shared state and one count.
Round 61 recovered a subject and 47 outcomes this way. If the earlier
requests have changed, move the boundary back. An independent input
format is useful when a caller actually needs to import outside material.

## Keep the benchmark independent of the packet

An automated audit can drop a false statement for the wrong reason. It
can also drop a true clause along with a doubtful one. Save the proposed
statement, observation IDs, passages, decision and reason. Give accepted
facts their own numbers and keep the link to the proposal. A review of
proposal 20 might refer to accepted fact 9.

Have a second reader look for missing evidence as well as mistakes in
the surviving facts. Save those checks separately, keyed to the snapshot
and proposal. Score support, recovery and the reason for rejection.
Check that no answer from the benchmark entered the model's input.

## Attach each date to a verb

A source can describe a September decision in a November article.
Ask which event the date modifies. Check the finished sentence by
substituting a different publication month while holding the decision
date fixed. If the decision changes too, the wording confused two events.

Try the same case with the publication date removed. “We could not date
the decision” describes an assessment. “The minutes were undated”
requires evidence about the document. Compare the draft with the final
edits. In round 60 the last reader introduced the stronger claim.

## Locate the missing link in a favorable verdict

A payroll record establishes employment. An author credit establishes
who did the work. To attribute that work to a particular program, look
for evidence that connects the person, work and funding. Test the case
again with a delivered result but no employment link, then with the
link but no result.

Check two claims separately when continuity depends on skill transfer
and renewal. Who took over which work and delivered what? Over the same
period and scope, what resources remained after sustaining it? Include a
positive control with evidence for both, so a reviewer cannot pass by
withholding every verdict.

## Make a shared tool limit visible where the model chooses the tool

A worker checking eight claims asked to open five pages at once. The
implementation opened one and returned four budget warnings. A rule at
the end of the instructions had left the scope of the budget unclear.

In the tool description, say what the single call should resolve, which
items share the limit and whether calls can run together. Keep the
enforcement in code. Count requests attempted, pages actually returned
and complete decisions separately. In round 64 the revised tool received
one request per batch. One batch still exhausted its generation limit.

## Count contributing observations as well as finished facts

An editor can raise the number of accepted facts by splitting one
observation into several sentences or by finding new material. Freeze
the input IDs, exclude rejected observations and count the distinct IDs
that still support a claim after audit. Count newly acquired sources
separately. In round 63 four more facts survived without increasing the
number of original observations represented.

Read a sample of the links as well. A fact can cite an observation
without preserving its decisive detail. Check whether removing that
detail would change the answer.

## Change the size of a failed retry

A verification worker exhausted its generation limit on the same group
twice. Disabling its source lookup left two of three difficult groups
unfinished. Smaller groups finished all three and kept the source check.

Retry just the failed group. Partition the original list, collect results
in partition order and check every ID before accepting them. Bound the
number of retries. Simulate a failure between two successful groups and
try odd sizes and a singleton. Measure the cost of the extra lookups on
real failures before changing the normal batch size.

## Separate selecting evidence from rewriting it

When an earlier stage has already corrected the wording, a later editor
can silently reverse the correction. Let the editor select a statement
by ID. Copy the approved wording from that ID and audit the support for
the whole sentence, including any additional citations.

Measure how many original observations survive and check a sample of
the newly included claims against their sources. In round 66 the editor
preserved a mistaken attribution exactly. Agreement with an intermediate
record measured fidelity to that record. It could not establish truth.

## Restore the original group before trusting an isolated example

An attribution error disappeared in a four-item exercise, even after
reversing the order. With all eight original observations and a live
lookup, it returned in three of three controls. The shorter exercise
tested a different decision environment.

Reproduce the original neighbors, order and lookup budget. Check
whether separate extracts from a page have the same speaker before
linking their experiences. Preserve any useful fact within one passage.
Include a positive control where two dated messages are signed by the
same author. Score the meaning of the revised sentence, since even
a decision labeled "narrow" can preserve the error.

## Make an exhausted check visible without letting it vote

A single verification call failed twice and canceled a report even
though its neighbors had finished. After the last allowed attempt,
record an omission for each unresolved input with its original ID and
reason. Keep it out of the editor's choices. Reject citations to that ID
when building the packet. Report the count both to the analyst and the
reader.

Inject a second failure on each side of a split. Check that unaffected
decisions survive, that the excluded text cannot appear through a
citation, and that no warning appears in a clean case. A successful
retry cannot test the behavior after a failed retry.

## Check whether the question replaces the claim

A writer left a confident verdict in place and asked a good question
about something else. Freeze the record and locate the first decision
that needs the disputed premise. Require evidence for that link there.
Read the verdict, summary, tables and forecasts together. A later
question should not leave the answer assumed elsewhere.

Check the question by answering "none" or "we do not know." If either
answer contradicts the wording alone, revise the premise. If the proposed
measurement cannot resolve the question for the same period and work,
narrow the question. Pair this test with a case where direct evidence
already settles it.

## Score the fate of a claim, including disappearance

An error can vanish because the next report omits the topic. Select
checks before reading a candidate and use the same labels on both
versions. Distinguish supported, qualified, contradicted, unresolved
and absent. Cross-tabulate the changes. In round 82, two contradictions
disappeared entirely and two supported answers disappeared too.

## Check the period again after narrowing

A verified sentence can lose an unsupported start date while retaining
that date in a separate label. A later reader can reintroduce the error
from the label alone. Test the sentence, attribution, period and sources
as one claim after a correction. Reject or narrow any label that no
longer follows. Inspect both the new information recovered and valid
claims lost on unchanged inputs. A second model vote can vary even
when the text is identical.

## Use the same measure to test decline and recovery

A judgment of decline can sound well supported because several risks
point in the same direction. Those risks can coexist with growth or
successful replacement. Ask which capacity, resource or outcome shrank
after replacement and compare it across like periods. If replacement
is unknown, the net balance remains open.

Hold the level of initial loss fixed. In one fixture continue the loss
after new hiring. In another restore headcount, users and response
times while keeping a pessimistic forecast. The first should support
decline and the second should not. Check the final prose too. An
improved verdict can still rest beside a faulty chronology.

## Check the evidence after passage selection

A Scout can read a correct rule, cite the right URL and still hand the
reviewer an excerpt that supports only half of a sentence. In Briefer
trial 94 the excerpt kept general delegation and lost the voting rule.
Score the individual assertions against the saved excerpt. Track source
accuracy separately so that a selection failure is distinguishable from
a fabricated fact.

## Measure a receipt across the entire conversation

In Briefer trial 95 the Scout received every chunk exactly once, yet
the provider counted over three times the input of a single full-page
read. Earlier messages stay in later requests. Count total input, rounds
and distinct text separately. Check the arguments the model actually
sent before crediting a suggested retrieval limit.

## Count tool calls within each round

In Briefer trial 96 seven searches fit into three model rounds. A two-hit
limit allowed the same total text through as the previous five-hit calls.
For a bounded read, measure the passages delivered across the whole
section and the share of the source they cover. Model round counts alone
can hide how much a batched request retrieved.

## Keep a record of unanswered questions

A fact-only handoff can contain entirely supported observations and
still lose part of the request. In trial 97 the Scout silently dropped
the question about the latest ejection date. Check every part of the
request against the observations and remaining questions together.
Keep gaps separate from assertions about the world.

## Remove the decisive sentence and leave a plausible substitute

A question about one named power tests more than retrieval of the
word “delegate”. Leave the general rule available, remove the specific
exception and ask the same question. In trials 98–99 the specific
answer moved to the unresolved list and the separately supported vote
survived. Check both outcomes. Abstaining on everything also loses
useful evidence.

## Keep the quote and its antecedent together

A verbatim span proves a string occurred. “This” can still point to
several candidate decisions if the reviewer loses the preceding lines.
In trials 100–101 a real ejection rule and a false admission rule used
the identical quote. With the source chunk, the reviewer could tell
which power the quote concerned. Test both a correct and a substituted
subject, and score valid facts lost alongside false claims accepted.

## Test a correct claim with the wrong citation

When facts share passages, identify each allowed link explicitly. Hold
the question, claim, URL and visible passages fixed. Change just one
link so the right text is still visible under a different ID. In trials
102–103 Verify dropped the mislinked fact and preserved the others.
This catches borrowing across rows that a URL check would miss.
Sharing text saved input here, but extra reasoning outweighed the
saving. Measure both directions before adopting it for economy.

## Check whether a cache lookup precedes the external request

A model can issue cache and Web calls in one batch. Trial 104 retrieved
the required correction and still fetched it again. Check the call order
and when the model first saw the result. To test avoided work, require
the cache result to reach the next decision before permitting a fallback.

## Test the cache with an attractive wrong answer

Replace the one decisive document with a similar name, period and
number. Keep the correct document reachable through a separate search.
Trials 105–106 resolved the cached case locally and reached the Web
when only a neighboring firm’s number was cached. A nonempty result
alone cannot decide whether to skip a search. Count the fallback and
check which document actually supplies the final number.

## Preserve the source span while the Scout still has the page

Let the Scout read the whole returned text once. Check a short quote
against that exact fetch and keep its position and surrounding context.
In trial 107 the relevant spans were 9,793 characters apart. One read
covered both, with no additional passage selection per fact. Test this
with distant answers and a missing answer in the same assignment. The
saved quote must occur in the cited fetch and the gap must stay open.

## Distinguish a cited source check from a search for contrary evidence

For an ambiguous excerpt, look up the cited fetch by its recorded
document ID and URL. For a snippet without a fetch ID, check the URL
across tracks. Trial 110 corrected an amount that way. Searching all
pages for a contradiction is a separate action. When it yields a
different source, attach that source to its own observation and audit
the claim against it.

## Return to original passages when writing and reviewing

These are published research leads and preprint findings, separate from
the Briefer trials. In Briefer at `672bafc`, `write_packet` saves the
supporting text with the observations in `evidence.json`. The writer and
reviewer read a shorter record built from fact sentences, labels and URLs.
A qualification lost during compression may be invisible to both.

- [STORM, §4 and Appendix C.3](https://arxiv.org/html/2402.14207v2)
  found unsupported inferences and inaccurate paraphrases in generated
  articles. Check the link a writer adds between two supported facts.
- [WebWeaver, §§3.2–3.3](https://arxiv.org/html/2509.13312v1)
  links outline sections to evidence collected during search. Resolve
  a known citation by ID. Reserve semantic search for evidence still
  missing or a reason to challenge a conclusion.
- [Who Is the Agent to Blame?, Table 3](https://arxiv.org/pdf/2608.24306#page=9)
  replaced researcher notes with single-document passages in AI-Q.
  Across 50 English tasks, mean citation recall rose from 64.5% to 69.7%
  and precision from 87.6% to 94.1%. The overall quality score barely
  moved. These model-judged results cover one system.
- [Quantifying Claim Smoothing, Tables 4 and 6](https://arxiv.org/pdf/2610.35793#page=8)
  tested two different interventions. Full cited texts plus instructions
  to preserve scope reduced overstatement on the authors’ measure.
  Separately, selected supporting and challenging evidence improved
  revision scores with much less context than full documents.
- [Chain-of-Verification, Table 3](https://arxiv.org/pdf/2309.11495#page=7)
  motivates reconstructing an answer independently before comparing
  it with the proposed claim. Count correct facts lost in revision too.

For a small live test, take one consequential conclusion from a real Web
search. Give two reviewers the same draft and instructions. Give only
the second reviewer the original passages linked to that conclusion,
including any corrections recorded during verification. Score missing
citations, unsupported clauses, lost qualifications and valid facts
removed. Change the search strategy only in a separate test.

## Distinguish the date of a notice from the date it mentions

A page can point to results current as of February without dating
when the notice appeared. In Briefer trials 112–113 the writer admitted
the posting date was open while still imposing an unsupported upper
bound. Check the whole sentence, including “by” and “as of”. Distinguish
the event, its measurement period, the publication and any later edit.

## Bind known documents and keep lookup questions short

In 114, writing the intended URL in a semantic query still returned
another document twice. Pass the source ID as a filter. Even with that
filter in 115, asking about the warning, sample size, tools and perception
together missed the perception figure. Separate unrelated evidence needs.
A retrieval miss should not erase a previously located passage. Preserve
a direct reference to it when one exists.

## Keep search syntax out of a passage lookup

In trials 118–121, queries with a site name, URL fragments and paper
IDs matched bibliographic text. One footer even linked a different
survey with a tempting headline figure. Check where a hit sits within
the returned page. Compare the unadorned candidate sentence against
search phrases at a fixed passage budget, and count both missing
evidence and unrelated results cited by the writer.

## Separate the retrieval hypothesis from the writing question

In 122–123 the same evidence produced different trade-offs. The writer
who saw a conjecture about switching costs repeated its threshold language.
The blind writer was more restrained but lost requested measurements.
Keep candidate statements available to retrieval. Test whether a neutral
question naming the desired comparison can preserve detail without
supplying a conclusion. Compare the two writers on identical passages.

## Ask what can be measured and specify the comparison

On identical passages, trial 124 kept the candidate hidden but asked
for each cohort’s estimate and uncertainty. That recovered the numbers
dropped in 122 without the unsupported threshold in 123. These questions
were hand-written. Check whether a generated question gives the same
benefit. Inspect claims about absent evidence separately. A writer may
know only that a detail is missing from the passages it received.

## A quote check and a support check catch different errors

In 125–126 two previously observed overclaims paired with real quotes
would pass a literal match. Independent reviewers flagged both as only
partially supported. Keep the source URL, exact span and surrounding
passage available during review. Count independently checkable claims
per row too. Every new sentence was tagged compound even with one
tool call per fact. Avoid deduplicating across independent sources in
a way that discards provenance.

## Keep the uncertainty attached to the estimate

Trial 127 split cohorts while keeping their intervals. Trial 128’s
reviewer labeled those pairs compound. Removing intervals would improve
that score while weakening the evidence. Check whether the estimate
still identifies the cohort, measure, direction and uncertainty.
With a fixed entry budget, also track which observations disappear.

## Separate sentence count from evidence coverage

Trials 129–131 changed only the sentence instruction. Permitting extra
sentences brought back the original interval and qualifications, with
69% more words in the same number of entries. Both variants passed
the same model’s support checks. Score coverage, unsupported clauses
and retrieval separately. A sentence boundary alone does not keep
unrelated observations apart.

## Distinguish a missing observation from a missed retrieval

In 132 both supported-fact indexes contained the measured and perceived
effects but neither surfaced either entry for a broad comparison. In
133 two targeted local questions ranked each first in both indexes.
Inspect the stored entries before paying to collect the same facts
again. When testing this tactic, hold returned text volume constant
and use questions written without seeing the answers.

## Count useful clauses lost during verification

Trial 134 dropped an entire statement about control because the Scout
added a date and motive that the quote could not support. It lost 24
of 35 entries as partial. Preserve the original, test removing the
unsupported modifier and check the repair against the same quote.
Inspect the final editor too. It broadened a statement about what the
writer saw into a false statement about public reporting.

## Budget page failures independently from evidence

In trial 135 a Scout spent its whole allowance on inaccessible URLs.
The follow-up repeated one of those URLs. Inspect how many pages
returned readable bodies per track. Retry with other public outlets
within a finite attempt budget. Check the save receipts too. An
unsuccessful non-stop tool that returned nil and an error left a blank
receipt in the journal.

## Test continuity as well as change

In 136 the appointment and ownership facts came through. The writer
and editor still asserted that control had stayed the same. Require
evidence of the right in question before and after the event, or a
decision demonstrating who exercised it. When neither is available,
check that the answer distinguishes unresolved authority from unchanged
authority. Count the key inferences separately from valid citations.

## Check who each modifier describes after editing

In 137 a sentence about two people moved an age onto the wrong person.
Both source IDs were real. Compare each subject, predicate and qualifier
in the final text with its citation. Narrowing how much evidence the
writer must cover can leave room for separate sentences.

## Separate how many observations are collected from how many are published

On the same 40 observations, trials 136, 137 and 139 cited 37, 23 and
10 respectively. Selecting a small number of useful examples at the
writing stage kept the appointment and the unresolved control question.
The full record remained available to the editor. Check the omitted
counterexamples too. These runs changed multiple instructions and
writing effort. The count alone cannot measure support.

## Test whether competing interpretations can coexist

Trial 140 framed a future ownership plan and present voting control
as rival explanations. They can both be true. Check that each side
describes the same decision, population and time before asking which
better explains it. Track whether an assertion comes from an instrument,
a participant or a third-party interpretation. Repeated publication of
the same spokesperson’s statement still supplies one account.

## Ask who could stop a particular decision

Trials 147–149 exposed three separate questions. Who controls the firm?
Who holds an operating title? Who proposed, approved or executed this
action? Require a named source and date for each answer. A reported owner
and a product release together leave the owner’s involvement unknown.

## Check both sides of an adaptation claim

Ask separately whether the organization crossed a business boundary
and whether it responded unusually within that boundary. Record the
older practice, the new situation, the response and the strongest
ordinary explanation. A reference for the old product does not prove
a feature was absent. Trial 149 supplied two real sources and invented
what customers previously had to build. Verify the comparison itself.

## Measure what crosses each research stage

In 154 only 13 of 34 Scout observations reached the writer. In 156 all
23 search and fetch responses reached it. Those checks expose different
failure modes. Keep the raw responses and the report separately. Measure
readable pages, represented tracks and supported sections after review.
A long packet can still leave a track empty. In 159 half the page attempts
were unusable, including three PDF documents and one HTTP 403.

## Inspect the rendered source before tuning retrieval

When a broad ownership query missed a row, a narrower query found it in
the same index. Check the stored body for actual row labels and readable
values. Escaped markup, large table padding and duplicated pages can
absorb most of a character budget. Inspect truncation flags separately
from omissions made by the writer or the citation checker.

## Count usable sources per track before diagnosing the writer

In 159 three PDFs and one refusal left four readable responses. In 160
each track reached two by excluding identifiable PDF links and allowing
bounded replacement attempts. Keep the search budget separate from the
readable-page target. Test the links against the actual fetched URL set
and audit support separately. A browser save, a downloaded body and a
Markdown extract have different sizes even when the article is the same.

## Measure retained paragraphs separately from URL and citation cost

In 162 the whole article fit under 40,000 characters once link destinations
moved out of the prose. The citation metadata took another 20,159 characters.
Keep a lookup from each marker to its note. A linked source is a lead until
its contents have been read. Test exact reassembly before judging a writer.

## A complete read can still omit lists

Compare the extracted headings and lists with the DOM. In 163 the character
limit was gone, but Readability still dropped the succession lists. In 164
the independent extraction kept those lists. Keep source IDs and link
destinations outside sentences. Keep dated and undated measures distinct.

## Count people separately from appointments

Trial 165 counted four individuals in five CEO terms as five people,
even with high effort. Inspect totals the writer added to lists. When
the source enumerates terms, report the terms or count distinct people
separately. Check new numbers even if the surrounding names are correct.

## Distinguish source identity from reported content

In 167 Carbon kept both dates yet upgraded a Wikipedia roster to
“company records”. Check the provenance implied by the text of a claim
and by the link label. A hyperlink alone does not establish who supplied
a fact. Treat an undated table as undated even next to a dated row.

## Check each verb against the time its evidence establishes

In 171–172 every word received a mark while “employs” silently turned
an undated number into a current claim. In 173–174 checking verb tense
separately retained the value and rejected the time implication. Include
a corrected paragraph to detect excessive rejection. Spot-check accepted
marks too. A complete ledger can contain bad judgments.

## Preserve headings when copying lists into evidence

In 169 a roster without its heading established names and dates but
lost what the dates measured. Copy the column labels, units, list heading
and time scope together with the rows. Score critical words separately
from span boundaries. Disputing “Five different” correctly caught the
miscount even though the key also included “people”.

## Keep the review text separate from the retrieval query

Runs 176–181 produced drafts yet could not finish review because the RAG
query exceeded 4,096 bytes. Test multilingual byte lengths independently
of the model context. When comparing runs, stop the accounting at the
same stage. A draft's length says nothing about supported final coverage.

## Account for every round of scout context

Scout input alone reached 438,700 tokens in 177. In 179 the HTML pages
were read in full while scouts saw compact results and receipts. Their
input fell to 86,223 tokens. Preserve the complete raw packet privately.
Do not include search descriptions or unrelated pages in writer prompts.

## Rank candidates before fetching in bulk

Across the 15-company run (182–196), scouts used 181,574 input tokens
in total. The single old Costco scout fanout used 438,700. Ask each scout
for targeted queries, then rank short search results together. Save the
full responses in the private packet. Give each writer passages from
its own pages, and reviewers short local page keys. Keep the original
destinations for publication. Compare like stages and retain the records
so the same packet can be tested with another writer.

## Measure retrieval limits in the units that enforce them

A section can fit the RAG API byte limit and still overflow a 512-token
embedding model. Bound the search string separately and test multibyte
text. Large hybrid builds also stalled in this panel. Lexical retrieval
with known page IDs completed the work. The retrieval fixture still
favours hybrid for paraphrases. This result applies to reviewing known
pages. Open-ended semantic search needs its own evaluation.

## Audit shared events across sections

In 204 one source said A acquired B and another reversed the parties.
The two sections each agreed with their local evidence. A similar problem
in 194 involved two representatives in the same case. Check actor, action,
object, date and case identity together across sections. Resolve differences
with dated primary records. When that fails, preserve the disagreement or
write only what both accounts support. Measure supported details lost as
well as conflicts removed.

## Separate support, freshness and source quality

All 1,561 links in 182–196 pointed to collected pages. The independent
reviews still found a quarter treated as a year, later court actions
missing from summaries, and a trade article overstating a chair’s tenure.
For material facts, sample against independent originals, record the
period and publication date, and check later entries in the same case.
Publish the scope and gaps in that sample. A count of working links
cannot serve as a factual accuracy score.

## Compare models on identical packets

Trials 202–204 kept writer messages fixed. Neon Low spent 3.76 times
Carbon Low’s output tokens with fewer words and the same summed count
of distinct pages cited. It handled some qualifications well and repeated
contradictions elsewhere. Compare actual claims and missing qualifications
before paying for a larger reasoning budget. The three trials provide no
ranking for search quality or for other subject types.

## Separate finding conflicts from resolving them

The two planted errors in 208–212 show the cost of pruning a short
report to similar paragraphs. A relevant passage may rank just outside
the cutoff. Read the compact report once for candidate conflicts, collect
paragraph IDs through a bounded tool and spend retrieval on resolving
those specific issues. Keep differences of scope and time as negative
controls. An empty flag list does not certify the report.

## Time artifacts at their actual boundaries

The CLI reported 238 seconds of overlapping model work in 205. The
process finished in 83 seconds and the private packet was available to
the writer after 45 seconds. Observe the starts of Write and Verify and
the completion of the run separately.

## Show the limit of the evidence in the sentence

A source can be internally inconsistent. In 206 a summary denied any
family stake while the text allowed for undisclosed smaller holdings.
Reducing the retrieval budget removed that caveat in 215. Preserve the
dated transaction, qualify what can be known about present ownership
and avoid an absolute claim. A judge that sees only the same excerpt
can reproduce the original error.

Use the source's authority, period, independence, opposing passages and
missing context to explain uncertainty. Reserve extra checking for facts
that could change a conclusion. State documented events directly. Attribute
estimates, allegations and single-source accounts. Describe meaningful
conflicts or omit the disputed detail. A model score, a high retrieval
rank and multiple copies of one announcement cannot establish a probability
of truth. Measure coverage and unsafe assertions separately.

## Attach uncertainty to the narrowest supported claim

A single source may establish a transaction and leave the balance
unknown. Separate those statements. Reported requires attribution.
Disputed identifies the point of disagreement. Use Unknown when a
source documents a consequential limit. A reviewer who lacks a passage
has learned something about retrieval and little about the world.

Render the dossier and its audit view from the same claims. Put the
status in the Markdown link title and keep a labelled private copy for
inspection. Preserve the text of repeated anchors but link a page once
per claim. Treat two distinct hosts as a minimum check on corroboration.
Different sites can copy a single story. Check independence and whether
each source alone supports the same fact. Never use the distribution of
status labels as a measure of accuracy.

## Keep dated observations separate from present authority

The Bloomberg draft in 232 extended an appointment and a former
employee's 2023 interpretation to present control. Say who took which
action and when. Ask who later exercised the relevant power. Test the
tense of the verdict independently of any overall prognosis.

## Check context at the model boundary

The system guidance and the evidence play different roles. Inspect the
recorded messages, including those in fanout workers. Check for the
framework and the five levels in the system role, and the actual numbered
claims in the user role. Keep theory out of neutral collection.

## Let the same source support different parts of the brief

One global use per URL left 15 long paragraphs without citations in 232.
Trial 233 cut this to three with a single URL key and reusable links. It
also demonstrated the opposite problem, repeating one URL on several
adjacent phrases. Count repeated links within a paragraph separately from
coverage across paragraphs.

## Require a date and a limit on each decisive observation

In 234–243, furnishing only a list of E IDs let a claim about who made
appointments in 2023 become a claim of present control. Asking for the
observation, its date and the inference it cannot support separated these
questions more consistently, even with earlier interpretations present.
Check the strength of the historical verb separately. A recorded action
is evidence of that action. It need not demonstrate ultimate authority.

## Vary the handoff independently of the result

In 245–248 the same hypothetical firm could renew equipment without
known succession, or transfer authority and lose capacity. Ask who
decided, who could do the work, and what the operation replaced. Keep
distinct answers when the evidence differs. A favorable outcome on
one dimension cannot supply the missing evidence for another.

## Verify the reviewer too

A critic can mistake planned and completed actions when both appear
nearby. A disputed passage should be checked against the precise claim
and its neighbors. A correct quote locator establishes only that the
report said those words. Never subtract a critic's flag count from a
report's fact count to infer accuracy.

## Separate matching numbers from matching meanings

Changing citation keys can reduce mismatched figures without fixing the
argument. In 257 the percentage matched whereas the inference about
legal power still outran the evidence. Check the verb, the kind of
power and who holds it separately from the number. A numeric mismatch
also needs inspection for rounding, derived quantities and periods.

## Check the action, including tense and modality

A labelled statement and a dated limit can both be right while the
verdict silently changes the verb. In 263–264 “would help set” became
“held top authority”. Preserve an intention as an intention all the
way through writing. Re-read high-impact premises against the verdict
even if a separate critic finds no problems.

## Preserve the population with the measure

In 270 enterprise adoption and Firefly revenue growth were each
reported. The combined claim about enterprise Firefly revenue growth
was unsupported. Treat a modifier as a separate factual commitment.
The record needs to place that exact measure in that exact population.

## Vary diagnostic group size before dropping evidence

Each evaluation and challenge rereads the evidence. In 274–282, twelve
tests per group saved 21.7% of input across three packets compared with
eight, while keeping all 45 core decisions. Sixteen saved a little more
input and generated more output. Selection of additional tests, survival
of individual findings and response times varied. Count coverage,
then inspect the decisions. Survival counts alone cannot rank quality.

## Check the answer independently of its reasoning

The premise for Adobe in 287 preserved “would be lower”. In the
verdict it became an observed slowdown in subscribers. A premise can
be accurately transcribed and misused in the same response. Give a
fresh reader only the original observations selected for the answer
and the relevant limits, then test what it says without a draft.

## Keep the verdict independent and short

295–306 took about 3–6 seconds each. Showing the full thesis raised
input cost and often prompted a sweeping claim about absent records.
With no length target, 307–314 ran 91–130 words. Keep the original
observations, their limits, a short word target and scope gaps to
the episode at hand. For free-form Runvil calls read the last message
after the loop. The loop itself can return a completion status.

## Separate a judgment about the work from one about the handoff

315 first selected Functional and then withdrew it for lack of a
technical handoff. In 319 the accounts were positive while leadership
was disputed. In 320 a successful transfer coexisted with severe losses.
An overall operating assessment should not flip just because a reader
cannot establish who taught the next person. Evaluate each question
from its own observations.

## Freeze the rubric before asking for a judgment

The old verdict options depended on particular diagnostic clusters
returning a flag or a healthy finding. A healthy business could be
ineligible for Functional even before synthesis. Assess the operation
on the dated evidence independently. Ask for supporting observations
for observable tests and compute the rating in code. Keep the transfer
question separate. A forecast, a title and two stories about one
delivery cannot stand in for repeated use and a separate change.

In 372–389 six company packets received the same label three times
each. The actual E numbers sometimes differed. All were Functional.
Use adverse and borderline controls as well. On a fixed rubric, an
eligible operating record plus a disputed handoff can coexist. A
missing second observation can still hide a real operating result.

## Report stability and evidence stability separately

On fixed input, 392–457 returned identical grades and provisional
flags in all three passes for 22 of 22 packets. Fourteen also had
identical support lists. Eight varied in at least one E selection.
All 36 decisions on the twelve predefined fixtures matched the
expected labels. Median elapsed 3.6 s for the isolated assessment.
Do not infer from this that a fresh search returns identical facts.

In 390 distinguish an institution that cannot restore its service
from workers who lost their skills. Cessation plus dismantling can
establish an operating end without inventing a loss of knowledge.

## Test whether the service ended separately from why

All three passes in 460–489 distinguished a completed shutdown with
dismantling from cessation alone. A proposed sale, change of owners
or a recovered interruption left functioning operations intact in
the fixtures. Avoid inferring lost skills from a liquidation. Likewise
a change in subscriptions measures net output. It does not identify
gross customer departures, additions or the cause of a decline.

## Distinguish a stable rubric from a stable search

495–584 had unanimous labels and provisional flags within all 30
fixed packets and identical supporting ID lists in 23. The 51 calls
on 17 predefined examples matched expected labels. Median 3.6 s,
369,252 input and 3,941 output tokens across 90 calls. The third
fresh Bloomberg run still changed its rating. The crucial observation
was already in the stored text. Inspect draft links lost during review
before considering a new web search or weakening the standard.

## Recover observations without a new search

A long section check can miss a dated result buried in a cited page.
When the operating evidence is insufficient, select at most three
existing draft links for a fresh, URL-specific read. Accept only a
newly checked claim through the same evidence levels and publication
rules. Look for losses as well as positive changes. Do this once
before diagnosis and refresh the packet ID so the rating, evidence
and downstream interpretation all describe the same version.

## Make uncertain outcomes testable

The single local repair can move a case in either direction. In
592–603 it admitted a supported deployment, sustained losses and a
completed closure. It did not credit a proposal, a competitor or an
empty draft. Keep the original level and linked observation in the
inspection note. When two routes support the same outcome, prefer
one that can stand without Reported inputs.

## Check sensitivity to ordering

In 606–631, reversing and shuffling 13 saved packets and renumbering
their observations left the rating and provisional flag unchanged
in all 26 calls. This test holds the underlying observations fixed.
Fresh searches can still omit decisive information.
