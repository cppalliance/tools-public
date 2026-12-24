# Runvil prompt techniques

Working notes for a future guide, collected while reviewing [The Briefer](briefer.md).
Our design goals are **radical simplicity and analytical rigor**.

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

Some proper names begin with verbs. Extracting instructions first helps preserve names
such as “Jump Trading” and “Open Market Committee”.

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
