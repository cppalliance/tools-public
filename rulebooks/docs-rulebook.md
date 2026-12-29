---
description: Write and evaluate documentation from the perspective of a colleague learning the subject.
alwaysApply: true
---

# Documentation principles: assume intelligence, not familiarity

Write for a capable colleague on their first day with this part of the project. Start with their task: "I have ___, I want ___, and I came here to find out ___." Judge economy by the reader's total effort, including searches, experiments and mistakes.

- **Start where readers arrive.** Assume ordinary professional skills. Supply the project knowledge missing from the reader's view, especially in a tooltip or search result.
- **Lead with the answer.** Make the first sentence useful on its own. On a type, explain what one instance represents and why you'd want it. On a method, explain what calling it accomplishes and when to choose it over similar operations. On a module, tool, or feature, state what problem it solves, when to reach for it, and when to pick something else.
- **Explain consequences in everyday language.** Distinguish what readers must do from what happens automatically.
- **Show the ordinary path first.** Say where unfamiliar inputs come from, how to recognize success and what to do with the result. Warn before a costly action. On failure, explain what may have changed and when retrying is safe.
- **Stop when the reader can proceed.** Keep the fact that decides the next action here. Link to the fuller explanation where the concept belongs. Add a small, realistic example when it resolves a question faster than prose.

## Evaluate the documentation with a fresh reader

1. **Choose a task that requires a decision.** Privately record acceptable outcomes and costly mistakes. Assemble the specimen as readers see it, including visible declarations, examples and links.

2. **Test existing docs and new drafts with a fresh subagent.** Start with a clean context. Send only this prompt and the specimen. Record the reader's actual choice and supporting words. If the test fails to run or answers another task, report it as unverified. Label self-checks separately.

   > You know [ordinary skills] and are new to [subject]. You have [starting state]. Your goal is [outcome].
   >
   > Use only the supplied material. Do not search, read files or run tools. Show exact actions and expected results. Cite what supports each choice. Label guesses and prior knowledge. Where you hesitate, say what you'd try first and why. Stop before suggesting fixes.

3. **Trace the first misunderstanding.** Compare the choice with the contract and the reader's evidence. Distinguish lucky guesses, misleading wording and facts readers couldn't find. Check callers, tests and implementation to separate documentation gaps from API defects or unsettled promises.

4. **Fix only what affects the task.** Keep wording that supports the right choice. Otherwise make the smallest correction that preserves the contract. Retest the same task with another fresh reader, withholding earlier results. Check changed links, rendering and examples. Report the decision, evidence, fix and remaining uncertainty.
