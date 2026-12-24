# Evaluating a Runvil prompt, one section at a time

**Use the lightest touch that reliably answers the caller's question within their
constraints.** Aim for radical simplicity and analytical rigor. Someone reading the
Markdown should be able to follow the method. Someone inspecting a run should be able
to tell what the model knew, what it inferred, and why the next stage received that result.

Use this guide to evaluate a new prompt or resume work on an existing one. The companion
[techniques notebook](techniques.md) collects observations from particular experiments.
Treat those observations as hypotheses to test on the prompt in front of you.

## Pick up the work

1. Identify the working prompt, read the repository instructions, and check the current
   branch, working tree, and recent commits for that file. Preserve unrelated edits.
2. Read the prompt once as a human. What does it promise? Write down one ordinary request
   and what a good answer would let the caller do.
3. Trace execution from input to output. Include shared prose, helpers, branches, parallel
   workers, early exits, and external actions. A heading can hold reference material.
   A single decision can span several headings.
4. Find the last accepted change, the latest test evidence, and any open question.
   Distinguish an experiment recorded in the notebook from an edit present in the prompt.
   Resume at the first unresolved decision. If there is no history, begin with intake.

Work through one stage at a time. Before editing the working prompt, explain **what**
the stage does, **why** it exists, and **how** the proposed change would improve it.
Run reversible experiments in scratch copies so the discussion includes actual results.
Bring the tested recommendation to the user for acceptance unless they have already
authorized the change. Keep adjacent redesigns for their own turn.

## Decide what counts as better

Use these priorities in order. A shorter prompt that drops a constraint fails the task.

| Priority | What to look for |
| --- | --- |
| Alignment | The caller's intent, scope, restrictions, and requested form survive each handoff. A leading question leaves its answer open. |
| Correctness | Claims follow from available evidence. Missing information, conflicting evidence, and a failed lookup produce appropriate responses. |
| Reliability | Repeated runs and equivalent phrasings lead to consistent decisions. Failures are visible and recoverable. |
| Readability | Each stage has a clear purpose. The same term means the same thing throughout the prose, tools, and output. |
| Economy | Remove unnecessary instructions, code, context, model calls, tool calls, and waiting time while preserving the outcomes above. |

For prose-led prompts, use **10–15% Lua** as a working target across the file. Count
lines inside Lua fences, including blanks but excluding fence markers, and divide by
total file lines. Record the absolute count too. Moving code to a library or adding
commentary can improve the ratio without simplifying the work. Judge each safeguard
by the failure it prevents.

## Open every section review with the optimization target

Name the outcome to improve and the behavior that must survive. For example,
“Reduce lookups and output tokens while identifying the same editions and still
asking for clarification when a revision is missing.”

Follow the target immediately with this table. Use the same cases and model settings
in both columns. State the number of cases and whether the figures are totals or
per-case averages. Mark unknowns as “unmeasured” and label estimates. Replace the
first row with the decision or quality measure that matters for this stage.

| Metric | Current | Recommended |
| --- | ---: | ---: |
| Correct decisions / cases | — | — |
| Model inferences | — | — |
| Searches executed | — | — |
| Output tokens | — | — |
| Input tokens | — | — |
| Within-section prefix reuse opportunity | — | — |
| Provider-reported cached input / total input | — | — |
| Uncached input tokens | — | — |
| Lua lines | — | — |

All else equal, prefer fewer inferences, searches, and output tokens. Improve prefix
reuse among calls the task still needs. Include retries and parallel workers. Count searches that reached
the provider, including empty results. Record blocked attempts separately if they
explain extra model calls. Keep replayed work out of live measurements.

### Design and measure the shared prefix

**Optimize the cost of a correct result.** A section that needs one inference per
run has no earlier call of its own to reuse. Mark within-section reuse **N/A**.
The provider may still report cached input from other calls. Keep that measurement
separate and leave its origin unknown unless the trace establishes it.

Count actual inferences, including rounds after tool calls. One `models.loop()` can
make several. If an edit eliminates a round, credit the saved work even when the hit
rate falls. Never add calls, split a task, or pad a prefix to improve the percentage.

Put stable instructions and common evidence before the details that vary by case or
worker. Keep shared tool definitions in a consistent order. Compare the rendered
requests and find the first difference. An early timestamp, identifier, or item can
break an otherwise identical prefix. Keep irrelevant material out of the context.

Check the provider's reported cached tokens in Runvil's usage data. Divide the sum
of cached input tokens by the sum of input tokens across the cases. Report uncached
input alongside the percentage. A shorter prompt can have a lower hit rate and still
require less work.

To test prefix reuse, compare a first call with fresh calls that vary the final input.
Keep the model, tools, and shared context fixed. Separate first-call and repeat results
when possible. If cache usage is unavailable, report how much of the prefix matches
and leave actual reuse unmeasured.

## Examine one stage

Describe its purpose without naming a model or tool.

> Given ___, this stage must decide ___ so that ___ can ___.

Trace each input back to its source and each output to its first consumer. Inspect the
actual messages and tool descriptions. List what the model should see, what could bias
it, and what it must do when the evidence runs out. Ask which decision would break if
you deleted this stage. If the answer is unclear, try the deletion in a copy.

For example, a document comparison may need to establish which two editions the caller
means. A title and revision date might settle that. Asking for a summary of each edition
at the same time gives later reviewers two interpretations before they see the text.
Test whether identification alone gives the comparison stage enough to proceed.

## Engineer the prose and Lua together

**Design the context first.** Give each call one clear intellectual task. Separate
observation from interpretation when a framework could steer evidence collection.
Preserve the caller's constraints before the first action they govern. Pass writing
preferences to the writer. Trace shared state separately from text sent to the model.

**Write for general cases.** Use plain verbs and stable names. Turn assumptions into
questions. Try reversing the caller's premise and ask whether the inquiry still makes
sense. Preserve requests for an explanation. Put unusual examples in the tests first.
Add a rule only when you can show which mistake it prevents.

**Explain the design to the next editor.** Write a short comment about a decision they
might otherwise undo. Never name a specific company or organization in a comment.
Keep named examples in the tests. A blank line followed by a thematic break clears earlier Markdown
from the next Lua block's `prose`. Here is a message-building fragment.

````markdown
## Identify editions

The reviewer needs the two editions before comparing their contents.
Guessing a revision here would send the review to the wrong text.

---

Identify the two editions the caller means. If more than one pair
fits, ask which revision to use.

```lua
messages:system(prose)
```

**Request**

{{ args.text }}

```lua
messages:user(prose)
```
````

Each Lua block receives its own preceding prose. The labeled substitution keeps caller
text in the user message. Check other routes into context too. `prompt.section(path)`
can bring the raw section body, including human commentary, into a later call.

**Give Lua a narrow job.** Use it to offer capabilities, route control, carry state,
and check facts the runtime can establish. A tool can report a decision such as
“clarification needed” without forcing the model to fabricate a successful record.
Keep the tool description consistent with the prose. Let Lua check that an evidence
ID exists. Ask the model whether the cited passage supports the claim.

Prefer local values inside a block, `var` for later sections in a chain, and `store`
for shared files. Workers inherit a copy of `var`. Give concurrent writers distinct
paths and join before reading their results. A top-level `return` ends the chain.
Check that both success and early exits reach the intended destination.

## Run a comparison

1. **Set expectations first.** Choose an ordinary case, a case that exposes the suspected
   failure, and a control that should stay unchanged. Specify the expected decision,
   fields, allowed actions, and a plausible wrong answer. Judge meaning unless exact
   wording is part of the contract.
2. **Record the current behavior.** Keep the prompt revision, inputs, model and role
   bindings, tool availability, and results. Reproduce a failure before explaining it.
3. **Change one thing.** Try a shorter instruction, remove irrelevant context, or move a
   check. For a shared framework, compare the same call with and without it. Keep the
   other variables fixed. If you change several things together, credit the combination.
4. **Vary the evidence.** Try a missing input, an ambiguous match, opposite premises,
   a valid but irrelevant source, an empty result, and an unavailable tool as appropriate.
   Fixed examples isolate reasoning. Live trials check the integration. Label each.
5. **Repeat and inspect.** Rerun sensitive cases with fresh model calls. Check each field
   and the next stage's behavior. A balanced question can still produce one-sided queries.
   Include a new case that did not influence the wording.
6. **Compare the trade-offs.** Report counts with denominators, concrete failures, and
   relevant costs. Separate routing, factual support, and final usefulness. A small
   sample establishes what happened in those runs. Keep unresolved risks visible.

## Use the Runvil Agent debugger

Start with `runvil_doc` or `runvil doc` for the installed version. The `engine/language`,
`engine/prose`, `engine/tools`, `practices`, and `cli` topics cover the essentials.
Use the MCP tools or their CLI equivalents.

| Goal | Method |
| --- | --- |
| Validate the edit | `runvil_check` or `runvil prompt.md --check` checks structure, includes, plugins, input, and Lua compilation. Supply input matching the prompt's schema. |
| Isolate a stage | Use `runvil_run` with a journal and a breakpoint before the next section. Stop before external actions. Use a scratch work directory when disk access is needed. |
| See what happened | Use `runvil_inspect` with the journal and run ID. Read events for decisions, effects for rendered messages and actual tool responses, usage for cost, and stored files for handoffs. |
| Advance unchanged work | `runvil_step` advances one section or effect. `runvil_continue` resumes from the pause. Follow the new run ID each time. |
| Retest an edit | Use `runvil_replay` with `until_before` set to the earliest changed stage. Reuse the unchanged prefix and run the changed decision fresh. A replayed answer is not an independent trial. |

For example, suppose a prompt takes a text argument and runs Identify, Compare, then
Publish. From a scratch directory, substitute your own file, section names, and run IDs.

```sh
runvil prompt.md --input "Compare revisions 2 and 3" --check
runvil prompt.md --input "Compare revisions 2 and 3" --journal trial.db --stop-before Compare
runvil inspect 1 --journal trial.db --events --effects --store
runvil step 1 --journal trial.db
runvil replay 2 --journal trial.db --until-before Compare --stop-before Publish
```

For a running MCP job, poll `runvil_inspect` with its `job_id`. For a recorded run,
use the journal path and `run_id`. Repeat custom journal and work directory settings.
For an exact snapshot, pass the
pause sequence unchanged as `at` or `--at`. Use `--offline` for tests requiring zero
model calls. Check tool access separately. Keep journals, credentials, and sensitive
inputs out of commits.

**Read the returned evidence.** A tool call can succeed at the protocol level and
return an error message or no useful data. Verify that a real result arrived, that
the model saw it, and that it supports the decision. If the service failed, record
the outage separately and rerun the live case when it recovers.

## Close the stage and leave a trail

Show the user the proposed prose and Lua, what changed, a representative result, and
the remaining trade-off. Apply the accepted version, validate the actual working file,
and test its handoff. Run an end-to-end case when the change can affect the final answer.
Report any boundary you could not test.

Commit each accepted, tested change on the current branch. Keep the message brief.
Say what changed and what the test showed. Follow repository instructions and preserve
unrelated work. Never create topical branches or merge commits. Append reusable discoveries to
[techniques.md](techniques.md) with the problem, the technique, and how to check it.
Correct earlier conclusions when new evidence warrants it.

Leave enough information in the project history or evaluation notes for another
session to continue without the conversation.

- **Prompt and revision** — file, branch, commit, and any uncommitted edits.
- **Stage** — last accepted decision, next consumer, and current approval status.
- **Evidence** — cases, model, test conditions, results, and any reproducible failure.
- **Next experiment** — the question still open, the smallest change to try, and the
  result that would change the decision.
