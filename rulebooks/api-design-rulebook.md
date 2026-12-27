---
description: Design and review software from the caller's perspective.
alwaysApply: true
---

# Design Principles: start with what the user writes or does

Start with a real task. Show the caller's code or user actions, state the expected result and work backward to the smallest interface that delivers it. Require a concrete need from practice for every addition; symmetry and hypothetical callers fall short.

- Judge simplicity by what the caller must know, decide and get right. One function can still force every caller through a fragile sequence.
- Make the common, safe action shortest. Ship only what callers use today, shaped so a likely next need stays a small edit. Give different promises or destructive actions distinct names, like opening a store versus creating a temporary one.
- Prevent mistakes through the interface. Rule out invalid states with types, validate untrusted input at each boundary into a type downstream code can trust, and either return a typed outcome or expose any state needed to check a precondition.
- Give each decision one owner. Enforce shared rules inside the module; when applications make different promises, let them choose the policy and have the module apply it. Keep one policy's code together so it changes in one place.
- Make results and identifiers compose into the next call, including across retries, restarts or processes when needed. Solve repeated conversions, cleanup and recovery once.
- Promise only what callers need so internals stay free to change. Define what stays true after every outcome: on failure, timeout or cancellation, state what may have changed, what stays usable and when retry is safe.

# How to discover design defects

Do Steps 1-3 as working analysis, then write only Step 4's report (or, for an unbuilt draft, fold earned fixes into the design and note what the check caught plus open questions).

1. **Get a fresh reader.** Start a new subagent with a clean context, sending only a realistic task and what callers see: public declarations, referenced types, docs, examples or screens. Hold implementation, existing callers, tests, warnings and your hypotheses for Step 2 (in one session, predict from that written surface alone before reading private code or tests). Prompt the reader:

   > Use only the supplied material; do not read files, search or run tools. Walk through finishing the task, recovering from failure and handling one plausible requirement change, using scenarios from the task when given or choosing realistic ones if left open. Show exact calls or actions, expected results and next steps. Where you hesitate, state the question, your first answer and what in the material or its gaps suggested it. Stop before proposing fixes.

2. **Compare with the evidence.** Check the reader's predictions and held-back warnings or hypotheses against documented promises, existing callers, tests and the implementation or intended design. Distinguish documented guarantees, relied-on behavior omitted from docs, incidental details of today's code, active defects and open questions. Focus on surprises and gaps that hurt a caller or block a likely change.

3. **Trace to causes.** Group related symptoms under the decision behind them and keep independent issues separate. Follow values across calls to spot repeated conversions, hidden rules or split policy. Change one policy or representation on paper to see which callers and tests move together and who should own it. Note where an interface trap or split policy breeds caller mistakes or bugs, and where code or docs break a sound contract.

4. **Weigh the smallest fix.** Try existing operations or clearer docs before adding surface, and check that any new promise keeps needed representation changes free. Rank findings that earn a change by mistakes prevented, work saved and migration cost. Cite the evidence and state either the exact change and its new or existing verification test, or the missing evidence needed to choose a fix; show before-and-after caller code when call sites change, and when signatures or behavior change, check for silent meaning shifts in existing callers and weigh the tradeoff against today's design. End with what stays unchanged (including incidental behavior left unpromised) and why, plus open questions.
