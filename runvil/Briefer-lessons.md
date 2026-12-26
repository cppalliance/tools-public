# What we learned building Briefer

**A field guide to the optimization work through trial 631**

[Briefer](briefer.md) · [CollectEvidence](CollectEvidence.md) · [Trial log](trace.md) · [Technique notes](techniques.md) · [Evaluation method](eval.md) · [Offline checks](tests/README.md)

The most useful question we learned to ask was **where did the decisive fact disappear, or where did its meaning change?** In one Bloomberg run we had downloaded the evidence, indexed it, found it and written it into the draft. Verification discarded it. Another search would have been an expensive way to find a page we already had. In another run the evidence survived perfectly, but someone who *would help set priorities* became the person who *held top authority*. Better retrieval could do little for that mistake.

Those two failures explain much of the work. Briefer needs to preserve enough of the record to find an answer, then keep the answer within the limits of that record. A change that improves one can damage the other. The clearest progress came when we started measuring both.

This report covers the [numbered experiments](trace.md) through the pause at revision `d7f6c9f`. The 631 entries include individual calls, synthetic controls, repeated readings of saved material, live investigations, failed attempts and interrupted work. Several hundred entries test variations on one operating rubric. They carry very different weight from hundreds of independent investigations. Company examples below describe what particular runs saw or wrote. They should never be used as current research on those companies.

## Decisions worth carrying forward

| Decision | Evidence that matters | Limit |
|---|---|---|
| Preserve the full research and diagnostic structure. Simplify one handoff at a time. | The radical rewrite improved a narrow succession answer while losing intake, breadth and diagnostic coverage. | A smaller source file can do a smaller job. Compare the jobs first. |
| Store the complete readable source once, then give each worker the passages it needs. | On one frozen page a receipt followed by retrieval used 13,645 input tokens against 4,020 for a direct read. Private storage and ranked pages scaled much better across companies. | An index cannot restore text lost in extraction. A passage can omit a decisive qualification. |
| Give every claim a source and an evidence status. | In the 15-company panel all 1,561 links resolved. Reviewers still found wrong periods, stale claims and errors already present in sources. | Traceability makes a claim inspectable. Accuracy still requires judgment. |
| Separate present operations, control and the transfer of skill. | A functioning workshop could have a disputed succession. A documented handoff could coexist with severe operating losses. | The revised grade answers a narrower question than the original institutional prognosis. |
| Compute the grade from observable tests. Save the evidence used. | Thirty fixed packets received the same grade and provisional flag on all three readings. Only 23 had identical supporting ID sets. | Stable answers can rest on changing reasons. Fresh research adds another source of variation. |
| Parallelize independent research. Give the final argument to one writer. | Seven parallel writers repeated one price change six times. A single writer preserved the six key issues with far less repetition. | Evidence sections and a finished argument serve different readers. |
| Spend the next verification effort on the few claims that could reverse the answer. | Rechecking three existing draft links recovered four observations in the Bloomberg replay and changed the operating grade. | This catches only a subset of omissions. The best next test is whether the right claim survives a fresh run. |

**How much to trust the result.** I would use Briefer to prepare for a meeting, compare explanations, find sources and identify the next question to ask. For a consequential decision, I would read the original record behind the decisive sentence and look for a later correction or a credible contrary account. We have strong evidence about the mechanics and repeatability of parts of this system. We have no defensible overall factual accuracy rate.

## Reading guide

- [What the pipeline must preserve](#what-the-pipeline-must-preserve)
- [Research and extraction](#research-and-extraction)
- [What retrieval actually bought us](#what-retrieval-actually-bought-us)
- [What belongs in a fact](#what-belongs-in-a-fact)
- [Verification and the five evidence levels](#verification-and-the-five-evidence-levels)
- [From evidence to institutional judgment](#from-evidence-to-institutional-judgment)
- [The operating rubric and its limits](#the-operating-rubric-and-its-limits)
- [The Bloomberg case](#the-bloomberg-case)
- [Writing a brief worth reading](#writing-a-brief-worth-reading)
- [Time, cost and complexity](#time-cost-and-complexity)
- [How to resume the work](#how-to-resume-the-work)

## What the pipeline must preserve

### A shorter prompt can quietly change the product

The first simplification pass reduced Briefer from 3,571 to 2,201 lines. Under the counting convention used then, Lua fell from 2,158 lines to 933. Some of the best changes were small. Ask a direct question in English. Give the model a way to say that the evidence is missing. Let code check that a cited ID exists, that every assigned question returned exactly once and that the right link reaches the reader. Those checks caught mistakes a fluent paragraph hides. [Closing assessment after trial 50](trace.md#closing-assessment)

The later rewrite in trials 134–145 showed the danger of optimizing the file instead of the investigation. The first full effort used 40 calls, 414,942 input tokens and 103,234 output tokens. The brief still spent scarce space on founding trivia and missed the pivotal question about control. A later version made useful distinctions about succession, yet treated future plans and current voting power as rival explanations. Both could be true.

Worse, the rewrite stopped doing work the original had earned through testing. It weakened subject resolution, collapsed the report, compressed the theory and lost the full diagnostic process. Putting 45 question texts back through an adapter did not reproduce the instructions around them. We restored the prompt from Git in `073a4f6` and brought back a few tested changes separately. The [restoration notes](trace.md#what-to-keep-from-the-rewrite) are the reference for any future rewrite.

**Preserve behavior before comparing length.** A replacement needs to handle the caller's actual question, ambiguous identity, research depth, source limits, eight assignments, the 45 core questions, admission of up to five domain questions, challenges, conditional sections, forecast horizons and the audit. A short answer about one controversy is a useful experiment. It cannot stand in for the whole brief.

### Resolve the subject before asking what explains it

The [intake](briefer.md#prepare) has three jobs that are easy to blend together.

1. **Recover the request.** Preserve the name as supplied, the analytical question, scope, depth, constraints and writing preferences. “Analyze Mercury” provides a search term. “Analyze its succession risk” with no antecedent needs clarification. A required nonempty name can induce invention.
2. **Resolve identity cheaply.** Give later workers a short description that distinguishes the subject from its parent, subsidiary, product, founder, foundation or namesake. Search only as far as the identity decision requires and the caller permits. Stop when a consequential ambiguity remains.
3. **Plan the investigation.** Turn a loaded premise into a question that can go either way. Route relevant emphases to the right tracks. A public-source restriction belongs with researchers. A one-page preference belongs with the writer. Neither should change what counts as evidence.

In six live identity cases, both versions made all six decisions correctly. The lighter version cut searches from 32 to seven and uncached input from 85,360 to 23,035. Its reported cache hits fell to zero. This was still a substantial saving. [Identity comparison](techniques.md#read-prefix-reuse-alongside-uncached-input)

In an 80-call intake comparison, adding the full Principles section added 430 input tokens per call and sometimes inserted analytical concepts into the caller's stated preferences. A shorter reversal exercise did better at explicitly preserving positive, neutral and negative possibilities across opposing premises. That test measured the wording of the question. It could not establish that the resulting investigation was unbiased. The exercise is useful even when the final question leaves the alternatives implicit. [System message comparison](techniques.md#test-the-contents-of-the-system-message-one-change-at-a-time)

Inspect the messages the workers actually received. An apparently neutral instruction can be undone by a tool asking for a “canonical” entity, a shared system message, a duplicated example or a field that forces a choice. A breakpoint before the first search often settles this more cheaply than reading another completed report.

### Keep the evidence product independently useful

[CollectEvidence](CollectEvidence.md) makes a factual Markdown dossier. It has its own value to a reader who never wants a diagnosis. Briefer retains its own intake, then uses the same Research, Write, Verify and Lib sections. An [offline test](tests/briefer-retrieval.ps1) checks the copied span, including the code. Change the shared behavior deliberately and check both consumers.

The practical separation is visible in the run store. When a claim goes wrong, work backward through these files.

| Saved material | Question it answers |
|---|---|
| `raw.md` | Did a search surface the page? Did we obtain a readable body? Was the relevant text present? |
| `evidence-draft.md` | Did an evidence author find the passage and express the fact with the right link? |
| `status.md` and `dossier.md` | What survived checking? How was it qualified? What did the reader see? |
| `evidence.md` and `evidence.json` | Which numbered statements, sources and packet version reached analysis? |
| `assessment.md` and `assessment.json` | Which observations passed which operating tests? Did the result depend on a reported claim? |
| `analysis.json`, `record.md`, `review-input.md` and `brief.md` | What did the writer receive? Where did an interpretation appear, strengthen, disappear or change during editing? |

These are Briefer's store names at this checkpoint. It copies the evidence draft before reusing `draft.md` for the brief. An E number has meaning inside its own packet. Reusing the same number from another run can silently substitute a different fact.

## Research and extraction

### Parallelize the search for different kinds of evidence

The [eight tracks](briefer.md#tracks) cover purpose and output, ownership and control, resources and renewal, competition and switching, people and the transmission of practice, dependencies and technology, public power and geography, and disputes and correction. Each has a reason to exist. An appointment announcement may explain a title while a dispute reveals who could reverse a decision. A user count can establish reach while a maintenance record reveals whether the organization can keep serving those users.

Preserve the breadth even when the caller emphasizes one issue. Give each scout a specific question, the same resolved subject, a date and the applicable source limits. Search for observable events in ordinary language. A query framed around “decay” or “genius” can select the interpretation before anyone has seen the record.

Early scout experiments cut repeated context dramatically. In trial 2 a quick assignment fell from 829,626 to 88,477 input tokens with all seven scored categories still represented. It also fell from 40 page fetches to eight. A tick in each category could conceal a loss of the one detail that matters. Later, only 13 of 34 observations reached a writer in trial 154. Keeping all 23 raw responses in trial 156 made losses inspectable. Sending the entire pile through every subsequent conversation was expensive.

The durable compromise is to **keep the whole usable fetch privately and choose what each reader sees**. The scout proposes searches and ranks short candidate descriptions. The collector saves the results, fetches selected pages and indexes readable bodies. Eight authors can then work on their own assignments and eight reviewers can check the resulting sections. Search snippets remain useful leads. A snippet, a retrieved article, a quoted witness and an independent second account are four different things.

### Count usable pages, then check what survived extraction

In trial 159, three PDFs and a refusal left only four readable responses in eight attempts. In 160, excluding identifiable PDF links and allowing bounded replacements brought each track to two readable pages. The current scout targets one, three or four readable pages per track at quick, normal or deep depth, with up to three extra attempts. A target can still be missed. An HTML-oriented search can also pass over the only authoritative annual report. Record that gap when assessing coverage.

An unusable fetch can mean a blocked page, an unsupported format, a thin landing page, a conversion failure or a truncated response. None establishes that the institution withheld the information. The Alliance investigation found a filing index, hit a 403 and left finances open. An independent check of the filings found annual surplus falling from roughly $2.80 million to $320,000. The difference mattered to the analysis. [Trials 79–91](trace.md#79--does-wider-evidence-coverage-justify-a-stronger-verdict)

The Bloomberg Wikipedia work showed how much can go wrong before a model reads a word.

- A browser save and a 614,730-byte download differed substantially in size. Tags and embedded material explained most of the difference. File size gave a poor estimate of readable content.
- A 40,000-character extract stopped inside an edit link. An independent DOM pass retained 64 paragraphs in 28,865 characters with compact links. Adding notes brought it to 49,024. Citation metadata alone consumed over 20,000 characters.
- Full Readability output removed the length cap and still dropped leadership lists. Selecting the explicit article region recovered them, then exposed embedded CSS. After filtering, three pieces of the 83,728-character rendering reassembled exactly. Nine headings survived. Runs of footnote markup and CSS were gone, though two stray controls remained.
- The different lengths describe different renderings. Exact reassembly proves the split preserved its input. Only comparison with the original article can reveal what the extractor omitted.

Keep literal downloads available for inspection and separate from cleaned article Markdown. Remove scripts, styles, navigation, edit controls and repetitive citation machinery before splitting. Preserve meaningful link destinations separately when the prose is crowded. Keep section headings, table headers, units, roster labels, list order and notes that qualify a value. A footnote link points to a source someone might read. It does not show that Briefer read it. [Extraction trials 157–168](trace.md#162--measure-a-full-wikipedia-article-before-writing)

### Richer evidence became affordable

The old Costco scout conversation in trial 177 used 438,700 input tokens by itself. With private storage and track writers, the scout portion fell to 86,223 in 179. After ranking short candidates first, the scouts across **all 15 companies** in 182–196 used 181,574 input tokens combined. These are stage totals from changing versions and fresh searches. The comparison shows why repeated histories mattered. It cannot isolate the contribution of any one wording change.

The initial 15-company panel produced 119 of 120 sections, 53,074 words and 1,561 inline links. Median length was 3,516 words. The 389 searches and 454 fetch calls yielded 316 distinct indexed pages when counted separately per company, with no recorded truncations. All links resolved to indexed pages. Five independent reviewers recorded 391 sampled checks, using the replacement Nintendo run in 197 to cover all 120 sections. That reviewed set had different totals. Keep the two editions separate.

The audit found a quarter presented as a year, an outdated description of a court case, confusion between staff and temporary personnel, and a tenure claim exaggerated by its source. This was a real increase in the material available for analysis. It also made clear why link counts and dossier length cannot settle whether a report is trustworthy. [Panel summary](trace.md#196--asml)

## What retrieval actually bought us

### The small receipt experiment failed its economic test

The first proxy indexed a fetch, gave the scout a short receipt and asked it to explore with RAG. In trial 92, six queries returned 28 chunks, only 15 distinct. The model described an omission across the whole page after seeing 81% of it. Even an accurate account of what it saw would have needed a narrower scope.

In the frozen replay in 93, expanding to sentence boundaries reduced mid-word cuts from 18 to zero. Suppressing repeat delivery of a chunk within a model-facing section reduced returned text from 24,711 to 14,645 characters. Once the section had seen everything, an empty response meant there were no new chunks. Private Lua lookups remain repeatable because separate checks can legitimately need the same evidence. These changes address real waste. Adjacent chunks can still overlap, and every follow-up request can carry earlier text again.

On a frozen 12,000-character governance page, the direct read in 94 took two calls and 4,020 input tokens. The receipt version in 95 read every chunk exactly once across five calls and used 13,645 input tokens. A two-hit limit in 96 still allowed seven searches in three model rounds. A tight total allowance in 97 silently lost an unanswered question. In 107 one direct read found supporting passages 9,793 characters apart and left the missing date open.

**Choose the reading strategy by task.** One small known document can be cheaper to read in full. A large collection benefits from indexing once and supplying selected passages. Count cumulative input, distinct text, tool calls, omissions and retained answers. Receipt length alone measures almost nothing about eventual cost. [Trials 92–107](trace.md#95--does-a-receipt-alone-improve-the-scouts-handoff)

### Use exact identity for evidence already found

Three retrieval jobs need different instructions.

1. **Check a citation.** Bind the recorded document ID and URL. Retrieve the relevant paragraph with the sentence before it, the governing heading and any exception. A URL inserted as query text can still retrieve a different document.
2. **Look for a contradiction or missing premise.** Search across the collection with a short, ordinary question. If a different page supplies the correction, give it its own attribution. Preserve the earlier passage for comparison.
3. **Decide whether to go back to the web.** Let a worker see the local answer before allowing a fallback. In 104 it requested cache and web together, found the answer locally and fetched it again. In 105–109 a staged decision reused the correct record and went outside when a neighboring firm's similar number was the best local hit. This was a controlled demonstration. The current coverage repair is narrower and stays local.

In 132 two indexes contained both a measured change in task time and participants' perceived improvement. A broad comparison retrieved neither target entry. Two shorter questions ranked the right entry first in all four lists. We wrote them after seeing the answers. The lesson is to check whether a fact exists before recollecting it and to split a comparison into its operands when broad retrieval fails.

The current collector uses the RAG plugin's **lexical** index with a 900-character chunk target and 150-character overlap. The legacy retrieval argument remains accepted. Large hybrid builds stalled in the company work. A section could also exceed a 4,096-byte query limit, or fit that limit and exceed an embedding model's 512-token budget. Keep the full review text separate from the lookup string and test multilingual input. Hybrid lookup still helped paraphrases in a fixture. The production choice reflects the workload of checking known pages. [Retrieval tests and scope](tests/README.md)

### What we borrowed from other research systems

Trials 111–124 adapted individual ideas to a small, fixed set of study pages. They compared ways to keep a result, its uncertainty and a later warning separate. These were local experiments with prompts. They do not rank the original systems. [Research leads and sources](techniques.md#return-to-original-passages-when-writing-and-reviewing)

| Local adaptation | What happened | What to reuse |
|---|---|---|
| WebWeaver-style outline linked to original passages | Preserved estimates and intervals. Still assigned the warning a date the passages did not establish. | Link known evidence directly. Test the meaning of each date. |
| Argus-style map of gaps and two lookups | Both queries hit the same document. The writer lost a figure and supplied an unsupported confidence level. | Use a map to decide what to check. Preserve access to the source. |
| Chain-of-Verification-style independent answers | Separated the results date from the warning date. A long query missed the perception figure and revision dropped sample sizes. | Ask one narrow question per missing premise. Count valid details lost in repair. |
| Separate citation editor with both original texts | Kept the most useful detail and left the date open. The extra call generated 22,658 tokens, mostly reasoning. | Reserve this expensive treatment for consequential claims with accessible originals. |

A related writing experiment was especially useful. Showing the writer a candidate explanation encouraged it to repeat an unsupported threshold. Hiding the explanation entirely lost requested measurements. Asking for each cohort's estimate and uncertainty recovered the numbers without supplying the conclusion. **Use hypotheses to find evidence. Give the writer the comparison to explain.** The successful questions were hand-written. Automatic generation of equally precise questions remains unproven.

## What belongs in a fact

### Preserve the smallest statement that retains its meaning

The proposed facts array was useful as a way to inspect claims. Giving the scout a tool called once per fact did little to guarantee that a row contained one defensible assertion. A model can fit a date, a motive and a causal claim in a single sentence. Splitting an estimate from its confidence interval can make the resulting sentences simpler and the evidence worse.

Trials 129–131 held the two pages, questions and ten-entry allowance fixed. Exactly one sentence per entry produced 363 words. Allowing an extra sentence where needed produced 613. The flexible version recovered a missing interval, the number of returning participants, a compensation change and a timing caveat. Blinded reviewers from the same model family accepted all ten entries in each version and still marked seven strict and ten flexible entries as compound. That is evidence of better coverage in one pair. We did not establish that either wording reduced the error rate.

The practical unit is **one supportable assertion with the qualifications needed to interpret it**. Keep an estimate with its population, denominator, units, period and uncertainty. Separate a second event, another speaker or a different level of support. Use a line or an ID for addressing that unit. The writer should have enough room to preserve the meaning in ordinary English. The dossier can be read as prose while the private version remains easy to check.

### Check the relationship between facts

The recurring errors were often in the connection the model supplied between two true statements.

| What the evidence gave us | What the model added | What would establish it |
|---|---|---|
| Two first-person accounts on a discussion page | One person's career history | Speaker and post boundaries for each event |
| A reported ownership percentage and an executive appointment | Current ultimate legal or practical authority | The relevant right, its effective date and a decision showing who exercised it |
| Enterprise adoption and a company-wide Firefly revenue measure | Enterprise Firefly revenue | A breakdown measuring that product in that customer population |
| A forecast for lower individual recurring revenue | An observed slowdown in subscriber growth | Realized subscriber counts over comparable periods |
| A falling subscriber base | An increase in customer departures | Additions, departures or a separate churn measure |
| Five terms in a leadership roster | Five distinct people | Identity across terms, including a returning executive |
| An undated headcount beside a dated fact | “Employs” that many people today | A date that actually governs the headcount |

The Boost speaker correction survived all three repeats in the original group. The Adobe forecast error occurred even when the premise immediately above the verdict was written correctly. An instruction to check time implied by **each verb** caught the headcount error after complete word-by-word marking had missed it twice. High reasoning effort still miscounted the leadership roster. [Speaker trial 68](trace.md#68--reproduce-the-wrong-attribution-in-its-original-group) · [Verb checks](techniques.md#check-each-verb-against-the-time-its-evidence-establishes) · [Verdict checks](techniques.md#check-the-answer-independently-of-its-reasoning)

A good challenge question is **could every cited statement be true while this sentence is false?** If so, identify the added premise. Look for it, state the sentence as an interpretation with its limit, or remove the unsupported part. Checking each number independently misses many of the most important errors.

### An exact quote is the beginning of a check

In 100–101 the same real quotation could be attached to a true ejection rule or a false admission rule. The word “this” needed its antecedent. Restoring the surrounding chunk let the reviewer tell which power the rule concerned. In 102–103 a correct claim was assigned the wrong passage while the right one remained visible. The reviewer needed an explicit restriction on which evidence belonged to each row.

Keep an exact locator where possible. Also keep the heading, adjacent sentences, exceptions and source identity. Ask what the passage entails. When correcting a claim, retain the supported clause and check the repaired version again. In trial 134, 24 of 35 entries were lost as partial. A useful statement about control disappeared because the scout had appended an unsupported date and motive. Promoting the original sentence would have preserved the error. Dropping the whole thing erased the answer.

## Verification and the five evidence levels

### A second model can agree with the first for the same wrong reason

The early independent review of nine reports found eight mixed and one unreliable. Of 74 deliberately selected claims, 30 held up, 20 needed qualification, 14 were contradicted and ten remained unresolved. One report assigned another company's projected deficits to Anthropic. Reviewers sought consequential or suspicious claims, so dividing by 74 gives no estimate of the error rate across the reports.

After several repairs, all 374 citations in a later nine-report run mapped to retained evidence or references. All 450 accepted sentences matched the selected packet text. All nine reports still received mixed reviews. Of eleven earlier contradictions followed up, two became supported, four qualified, two disappeared and three remained contradicted. Two previously supported answers also disappeared. **Count a correction, a qualification and a deletion separately.** [Checkpoint through 78](trace.md#briefer-checkpoint--december-25-through-round-78) · [Trial 82](trace.md#82--nine-fresh-reports-on-the-release-build)

A reviewer sharing a faulty source, a cramped excerpt or an analyst's framing is vulnerable to the same error. In a Nintendo example, a summary sounded categorical about family ownership while the body allowed for smaller undisclosed holdings. A short retrieval lost the caveat. An extra query for generic caution words failed to restore it. A reviewer confined to that excerpt could confidently endorse the overstatement.

Trials 214–219 used 16 deliberately difficult statements with an editorial key. The initial check held eight of nine risks and retained three of seven intended positives. Restoring a larger passage allowance and checking actor, verb, period, arithmetic and qualifications held all nine risks and kept five positives. Both remaining holds had defensible source concerns. Five decisions changed across related prompts. The examples were used to tune the wording. The result is a useful regression test and a poor forecast of field accuracy.

**Spend additional effort where it changes the evidence.** A dated primary record, the next entry in a court case, the original speaker's words, an independent account or a missing denominator may settle the matter. Another vote on the same excerpt rarely tells us why a claim is weak. Supplying known primary records helped in 216 and 219. The ability to find those records automatically remains a separate research problem.

### Describe the evidence a reader actually has

The [five levels](briefer.md#evidence-levels) replaced the ambition to turn every survivor of review into an indisputable fact. They attach to precise words. A source can establish one statement and leave the next one unresolved.

| Level | What qualifies | How to write it |
|---|---|---|
| **Established** | A direct authoritative record establishes the precise event or statement. | State the event directly. A complaint establishes that someone made an allegation. The underlying conduct needs separate evidence. |
| **Corroborated** | Independent accounts each support the same complete fact. | Link both. Check the origin of the information. Two hosts carrying one announcement supply a single account. |
| **Reported** | One account, an estimate or an interested party's description. | Name the source. Preserve the estimate or conditional wording. Make reliance on it visible when the conclusion depends on it. |
| **Disputed** | Credible accounts disagree on a specific point. | Describe the difference and what both accounts support. Seek a better record before deciding the contested point. |
| **Unknown** | A source documents a consequential limit. | State exactly what the record leaves open. An unsuccessful lookup belongs in the investigation notes. |

For example, a record can establish a dated sale, a reporter can estimate the remaining stake, and the source can explicitly say that smaller holdings are undisclosed. Assigning one confidence value to the paragraph destroys those distinctions. A documented limit, a fact absent from the packet and an unreachable page also require three different responses.

The collector renders the public dossier and the private labelled record from the same claims. The check requires different hosts for corroboration, while a reader still has to determine whether the accounts share an origin. Labels have no quota and no calibrated probability. A high share of Established entries can be achieved by keeping easy dates and omitting every hard question. Review the status of the **decisive** observation.

### Check consistency across sections

Independent sections can each agree with their own passage and contradict each other. One run reversed the buyer and seller between consecutive sections. Another confused representatives in a single case. A fast scan over the most similar paragraph pairs missed one of two planted errors. Reading the compact report together found both, missed another real problem and raised a questionable flag about approximate stakes. [Conflict experiments 208–213](trace.md#212--read-all-paragraphs-with-the-same-flag-tool)

A useful check compares actor, action, object, date and event identity across the whole dossier. Then inspect the flagged passages in their original sources. Different reporting periods, proposed versus completed acts, and figures for different populations are important controls. A flag proposes an investigation. An empty flag list gives little assurance about what was missed.

## From evidence to institutional judgment

### Let the theory generate competing explanations

[Great Founder Theory](briefer.md#great-founder-theory) gives Briefer a reason to investigate who can make consequential decisions, how people learn difficult work, what happens when a founder steps back, and whether a successful practice can renew itself. The [Founder Lens](briefer.md#founder-lens) deliberately allows concentrated authority, delegation or a team to work. A founder can retain formal power while ceasing to direct the work. A successor can learn to make original decisions. An institution can also keep its ceremonies while losing the competence those ceremonies once sustained.

Keep that framework out of neutral collection. Supply it when the analyst interprets the record, challenges a finding and writes the argument. Supply the evidence guide in the appropriate system messages and the numbered observations as data. Trial 232 checked the actual fanout messages and verified that this separation survived integration. Copying explanatory text into a Markdown file alone cannot guarantee that any particular worker saw it.

For a claim about a “live player,” replace the abstract label with a sequence a skeptic could inspect.

1. Which consequential decision is at issue? Who could propose, approve, block and execute it?
2. What did the institution do before? What changed in its circumstances?
3. What did it implement, who made that choice and what reached users?
4. Was this a move outside its usual domain, an unusual response within it or an ordinary product update? What evidence distinguishes them?

The one-diagnostic Bloomberg experiments in 146–150 found that a reported owner plus a product release did not connect the owner to the decision. A citation for an older product also failed to prove a feature was absent. Require evidence of the baseline as well as the change. A claim of continuity needs comparable evidence on both sides of the event too.

For succession, trace **one piece of work across the handoff**. Who held authority, who learned the craft, what problem did the successor solve independently and what happened to the output? Apprentices doing repairs while the founder remains in charge can establish skill development. A transfer of authority still needs its own observation. The reverse matters just as much. A signed delegation can coexist with an inability to do the work.

### Preserve the breadth of the diagnostic battery

The [45 questions](briefer.md#tests) span [six clusters](briefer.md#the-six-clusters) covering external exposure, market structure, sustainability, power and governance, information and detection, and institutional form. They protect against a writer following the most available narrative. Each question deserves a decision. Only findings that survive challenge deserve a place in the argument.

The [domain search](briefer.md#theoretical-foundation) starts from the subject, applicable limits and core index, away from the preliminary verdict. Look for a rule or mechanism the core tests miss. Cite its source, identify the nearest existing question, explain what the candidate adds, and name public observations that would support or refute it. A threshold needs authority in the source. The [selection step](briefer.md#gate) admits zero to five distinct, material, testable additions by ID. Preserve the proposed text and citation together. A literature citation can motivate a test. The subject's record must establish whether it passes.

The same discipline applies to later analysis. A positive outcome and an unrelated exposure do not form a feedback loop. In trial 9, higher rent depleted relocation funds, blocking a move and exposing the tenant to the next increase. That supplied the missing connection. In trial 10, a beneficiary with a documented right of refusal survived review. The same beneficiary without leverage dropped out. Benefit, opportunity, power and intent each require evidence. Keep refuted and withdrawn claims out of the supporting case, and let a branch return nothing when the record warrants it.

### Challenge the proposed explanation before combining findings

Early workshop controls showed why the vocabulary of the answer matters. If a test requires three years of retention data and the record ends after one year, the outcome is open. If the function falls outside the institution's mandate, the test may be inapplicable. If the record directly contradicts the claim, it is refuted. In trials 5–7, asking for every essential part of a test kept the lease and supply exposures while leaving retention and succession open. Treating all three forms of rejection alike would hide what to investigate next.

The [challenge questions](briefer.md#kill-tests) are useful because they give a skeptic specific ways to defeat an attractive story. Would the same words fit every peer? Is this a replaceable input or routine compliance? Did remediation remove the problem? Does ordinary adaptation explain the same record just as well? An institution succeeding for years under the same constraint is a reason to identify the difference. A count of findings that survived this process measures selectivity. It tells us little about whether the best explanation survived.

Keep three judgments separate in the working record.

- **Evidence status** describes the source support for a statement. A documented deadline can be Established.
- **Confidence in the inference** describes the argument connecting observations. The consequence of that deadline can remain highly uncertain if a single missing fact could reverse it.
- **Direction** requires observations of the same condition at different dates. A deadline or a single measurement cannot show that exposure is increasing, decreasing or stable. The [direction pass](briefer.md#direction) explicitly allows an unknown result.

Apply the same standard to financial comparisons. In trials 24–25, review substituted net assets for missing cash figures and used a vague amount in the millions to support a claim that charges would exceed assets. Even two correctly transcribed numbers can fail to establish a comparison. Write down the measure, relevant bound, period and population before drawing the inequality.

## The operating rubric and its limits

### Why so many answers were Indeterminate

The old verdict depended on which diagnostic clusters produced flags or healthy findings. A well-performing company could be ineligible for a positive grade before synthesis began. Review could also withdraw a positive operating result because the record did not explain how technical judgment passed to another generation. Microsoft in 315 and TSMC in 324 both moved from Functional to Indeterminate during review.

The problem was partly missing evidence and partly the question itself. A single judgment was being asked to describe delivery, renewal, succession, strategic control and future survival. The workshop controls in 317–320 separated these dimensions. A title alone established very little. A firm could deliver work and earn a surplus while succession remained disputed. Another could transfer real authority and still lose productive capacity.

We changed **what the grade means**. It now describes recent operation of the institution's main work. Control, transfer of skill, financial resilience and the longer-term thesis remain substantive questions in the report. A reduction in Indeterminate after that change cannot be read as an improvement on the old question. A quota for decisive labels would provide an incentive to guess.

### How the grade is chosen

The [operating pass](briefer.md#operating-evidence) reads original numbered statements independently of the caller's emphasis and later diagnoses. It uses the report year through the as-of date and the two preceding calendar years. Older observations may establish a baseline. Use the date of the event and take account of actual recovery. Ask for the smallest supporting set of observations for each of nine tests, leaving the set empty where a requirement is missing.

Only Established, Corroborated and Reported statements can carry an affirmative test. A deciding route that relies on Reported material is provisional. Prefer an equally qualifying route supported by stronger evidence. The model chooses the records. [Lua applies a fixed precedence](briefer.md#analysis-tools) to those choices.

| In order | Required observations |
|---|---|
| **Terminal** | Core service ended and a separate action dismantled the operation, or sustained loss coincided with explicit loss of both the skill and authority needed to recover. |
| **Cargo Cult** | The outward practice continues while direct evidence shows that its function or underlying skill has disappeared. |
| **Abandoned** | Sustained loss plus continued use of an inherited practice after changed conditions repeatedly defeated it. |
| **Degrading** | Core service actually stopped, or the record establishes sustained net loss of the main output or productive capacity. |
| **Functional** | Repeated delivery or use at scale, plus a distinct implemented change or demonstrated renewal of the same operation. |
| **Indeterminate** | The available observations satisfy none of the preceding routes. Identify the missing test and the observation that could settle it. |

The hard work is deciding what counts. A launch proves implementation only if it reached production or users. It cannot also establish repeated use by itself. Two articles about one repair still describe one repair. Different E IDs are mechanically checkable. Distinct real-world events require interpretation.

Renewal can mean sustained or increasing output across comparable annual periods, replacement or expansion of productive capacity while operating, or receipts covering both costs and reinvestment in the same period. Sales growth, a large cash balance and a rising share price leave different parts of that question unanswered.

For loss, look for two consecutive declines in a comparable measure, an unreversed structural loss such as scrapping essential equipment without replacement, or repeated inability to cover necessary costs that actually impaired delivery. One bad quarter, an exposure, a proposed closure and silence about recovery are insufficient. A net loss of output can be observed even when its cause remains unknown.

The Peloton and Spirit trials prevented convenient shortcuts. The Peloton packets showed a shrinking subscription base alongside improved finances. They needed separate evidence to discuss churn. The Spirit packet documented stopped flights and disposition of assets. The original reasoning reached beyond those records to a claim about lost worker knowledge. The closure route allowed the same grade on narrower, defensible grounds. A temporary interruption, a sale of a continuing business and a change of owner were useful negative controls. [Trials 390](trace.md#390--live-spirit-airlines), [459](trace.md#459--live-peloton) and [491–492](trace.md#491--spirit-with-cessation-and-dismantling)

### What actually repeated

The first controls exposed a false positive from counting two accounts of the same repair. Tightening the requirement for distinct delivery and change fixed that example. We then expanded the cases to include deteriorating and closed operations. Testing only successful companies would have made an always-Functional rule look excellent.

| Test | Outcome | What it tells us |
|---|---|---|
| 392–457, 22 saved packets read three times | 22 agreed on grade and provisional flag. Fourteen also agreed on supporting IDs. | A stable grade can conceal variation in the evidence chosen. |
| 495–584, 30 saved packets read three times | 30 agreed on grade and flag. Twenty-three agreed on supporting IDs. All 51 readings of 17 predefined examples matched the expected labels. | The revised operating rules handled the tested boundaries and repeated on fixed input. |
| 606–631, 13 packets reversed and shuffled with new E numbers | All 26 readings retained grade and flag. | The tested order and numbering changes did not drive the result. |

The 30 packets included nine from live work, four earlier handoff controls and 17 predefined examples. Some live packets described the same company. Median isolated assessment time was 3.6 seconds. The [offline checker](tests/recheck-assessment.ps1) reproduced the recorded decisions and rejected an altered grade. It reuses production rules. It checks consistency with the selected evidence IDs and packet, while the meaning of the passages still needs review. [Stability results](techniques.md#distinguish-a-stable-rubric-from-a-stable-search)

A market has a different analytical task. Keep the market structure and identifiable actors in view. Skip the institutional operating grade and Institutional Health section. A market cannot be assumed to have one person who directs it.

## The Bloomberg case

The most instructive sequence began with apparently reassuring agreement and ended with a verification failure.

1. **Different sources supported the same answer.** Trial 232 produced 114 statements. Trial 458 produced 104. Only six page URLs overlapped. When assessed under the later operating rule, both packets gave Functional, provisional, using different evidence. This was encouraging evidence about the outcome and weak evidence about the stability of the research.
2. **More observations yielded less of the answer.** The third search in 490 produced 124 statements and an Indeterminate rating. The packet documented usage but lacked a distinct implemented change. The draft and saved sources contained a dated ASKB release. Section verification had removed it. The report also overstated ultimate control. These were independent defects.
3. **A local check recovered what had been lost.** Trials 587–589 selected up to three existing draft links and rechecked the bound pages in the saved index. All three recovered the release as Reported in 11–18 seconds, with no new web requests. The grade became Functional, provisional. The threshold stayed fixed.
4. **Recovery survived the rest of the pipeline.** Trial 590 resumed from the original collector outputs, added four checked observations, rebuilt the packet and ran diagnosis on all 128. E38 and E125 supported the operating result. The executive summary still left independent decision-making unresolved. That was the useful distinction.
5. **A fresh run supplied a separate check.** Trial 591 produced 137 observations and 49 decisions. Usage and product changes supported Functional, provisional, without triggering recovery. Its opening separated a documented appointment from proof of present direction.

The [current recovery step](briefer.md#collect) runs once before diagnosis when an institution's operating result is Indeterminate. It considers up to three links from the unverified evidence draft, looks for losses as well as improvements, and submits the original pages to the usual evidence checks. Only accepted additions change the packet. The ID and rating are refreshed together. In 592–603, six synthetic cases repeated twice distinguished deployment, sustained loss and closure from a proposal, another firm and an empty draft.

**What this repair misses matters.** It cannot recover a page that was never found, a table stripped by extraction, or a fact an author never drafted. It also leaves an apparently decisive grade alone even if the omitted fact would reverse it. That last case is the most important untested weakness in this design. [Original loss](trace.md#490--third-live-bloomberg-packet) · [Local repair](trace.md#590--put-coverage-repair-before-diagnosis) · [Fresh run](trace.md#591--fourth-live-bloomberg-search)

## Writing a brief worth reading

### Give sections questions and the argument one author

A list of headings gives a writer places to put text. A question gives it a reason to choose one fact over another. On the same Bloomberg record, two models explained how a licensing change shifted costs once the outline asked what the section should establish. Across seven comparable full runs, median length rose from 2,133 to 2,863 words without a length target. Calls and searches barely changed. Output tokens rose about 5%. The extra writing was valuable where it exposed a mechanism previously left out.

In trial 32, seven parallel writers gave individual mechanisms more space but repeated the same increase six times in both reports. A single writer covered the same six key issues, mentioned the increase once or twice and conceded no measured time advantage to parallel drafting. Independent evidence authors can each gather detail. The final author needs to decide what the whole report has already established. [Writing comparisons](trace.md#closing-assessment)

Keep the [section questions](briefer.md#sections). The Executive Summary should answer the caller and identify the fact that most limits the answer. The Subject explains the work and who controls it. The Landscape gives alternatives and peers. Structural Assessment explains specific mechanisms and competing accounts. Institutional Health addresses authority, learning and correction. Economic Position examines consumption and renewal. External Exposure names who can change the terms and what happened when they did. Omit optional sections with nothing useful to say. Preserve justified predictions and the audit trail separately.

Do not force every checked claim into the report. In trials 136, 137 and 139, different writers cited 37, 23 and ten of the same 40 observations. Selectivity left space to explain the appointment and the limits on what could be said about control. Check that selection also preserves the strongest contrary evidence. The small experiment provides no basis for a document-wide citation cap.

### Make citations useful to a reader

One use per URL left 15 long paragraphs unlinked in trial 232. Allowing reuse in 233 reduced that to three but produced 123 links, including repeated destinations on the same lines. The right scope for suppressing duplication is local. Link the meaningful words in the assertion. Reuse a source elsewhere when it supports another claim. Preserve the visible words when suppressing a repeated link.

The writer now cites a statement by E number and the renderer resolves its page. A second page on the same statement can be addressed separately. The reader sees inline hyperlinks. This keeps a reference to one supported fact from becoming general permission to borrow any claim associated with the page.

With the same analysis, moving from page keys to statement keys changed flagged figures from ten of 124 to seven of 122 for Costco, and from two of 95 to zero of 86 for Bloomberg. Both Bloomberg versions still overstated authority. A mismatch scan also flags legitimate rounding, derived quantities and conversions. It is a queue for inspection. Zero flags can coexist with a false conclusion. [Trials 261–264](trace.md#261--costco-with-page-keys)

Review the rendered sentences after the last edit. In trial 78 the editor had proposed 23 legal changes against a 20-edit cap. Replaying only the allowed subset recovered the earlier output exactly. A per-line check already rejected duplicate and out-of-range targets. Removing the arbitrary ceiling let valid corrections through. Keep the original numbered draft stable during editing, then check the replacement in its paragraph. A legal edit can still move a qualifier to the wrong person or make a claim stronger than its source.

### Check the opening separately

A careful qualifier can disappear in the lead even when it survives throughout the body. Give a fresh reader the original observations selected for the conclusion and the limit on each. Ask for the concrete change and the most important uncertainty in two short sentences. The separate calls in 295–306 took about three to six seconds. Without a length target, later variants expanded to 91–130 words. The current [verdict prompt](briefer.md#verdict) asks for at most 40 words. Inspect what it actually produced.

Permission to ask an open question produced no direct questions in four reports. Asking for one measurement or concrete example produced four, three focused on a single gap. A useful question replaces an unsupported inference. For a disputed handoff, ask “Which consequential decision did the successor make independently?” A generic request for more research gives the reader no way to resolve the issue.

A forecast should have an observable outcome, a horizon and a result that would count against it. In 271, failure of one proposed transfer was treated as proof that private ownership would continue. Many other outcomes were possible. Asking for a concrete counterexample helped in 283–286. It did nothing to stop a different sentence from turning a proposed change into a completed one. Check the forecast and the verdict independently. Allow no prediction where the record supports none.

## Time, cost and complexity

### One complete run as a reference point

[Trial 591](trace.md#591--fourth-live-bloomberg-search) used Gemini 4 Carbon at low effort for all roles and normal research depth. This was a pinned test configuration. The following numbers come from its saved Runvil journal. Use them as an example of where the work goes. They are neither typical latency nor a guaranteed price.

| Stage | Model calls | Total tokens |
|---|---:|---:|
| Intake | 4 | 2,863 |
| Scouting, evidence writing and checking | 32 | 104,039 |
| Domain research and selection | 5 | 28,871 |
| Operating rubric and classification | 2 | 20,623 |
| Diagnostic evaluation and challenge | 10 | 123,413 |
| Direction and interactions | 3 | 17,202 |
| Synthesis and short verdict | 2 | 16,660 |
| Final writing and review | 2 | 44,320 |
| **Total** | **60** | **357,991** |

The dossier was ready at 103 seconds, including about 20 seconds of intake. The complete report took 367 seconds. Model work overlapped. Adding worker durations overstates the wait. The standalone Bloomberg collector in 205 reached raw packet, draft and final dossier at about 45, 65 and 83 seconds respectively. Keep those boundaries separate when comparing runs.

The 318,617 input tokens included 17,609 cached and 301,008 uncached. Output was 39,374 tokens with no separate reasoning count available. At the [Carbon rates used for this estimate](https://aistudio.google.com/docs/pricing#gemini-4-carbon), $4 per million uncached, $0.20 cached and $20 output, the model cost was about $1.995. Thirty searches at the assumed [Brave list rate](https://brave.com/search/api/) of $5 per thousand added $0.15. **About $2.15 combined** assumes one billable search per call, before credits or discounts. Actual billing may differ.

The run also made 34 fetch calls, 23 RAG additions and 47 lookups. Local retrieval avoided a new search in some experiments. Its results still cost tokens when a model read them. The operating assessment alone used 10,244 input and 45 output tokens, about four cents. Most of the opportunity lies in repeated evidence reading during evaluation and challenge, followed by the collection pipeline.

### Optimizations that earned their keep

- **Change batch size before cutting evidence.** Across three fixed packets in 274–282, moving from eight to twelve questions per group cut input from 402,389 to 315,149, a 21.7% reduction. Output was nearly flat at 22,811 versus 22,588. Sixteen saved another 13,367 input but raised output to 26,539. All core decisions were present. Which findings survived varied. Twelve was a reasonable compromise for this workload.
- **Try a smaller retry on the failed group.** The early verifier exhausted its output even in isolation. Repeating only failed groups in smaller pieces recovered work without redoing successful neighbors. Check order, missing and duplicate IDs, and surface exhaustion if recovery fails. A failed check should have no vote in the conclusion. [Trials 64–74](trace.md#65--retry-only-the-failed-group-in-smaller-pieces)
- **Keep useful context when compression hurts the argument.** Removing detailed supporting tests from the writer saved 15.8% of input across four fixed analyses in 83. Reviewers narrowly preferred the control on two pairs and tied one. The shorter arm also made new mistakes about sales channels, authority and shares. Keep the tests until an alternative preserves the distinctions they supply.
- **Measure a model on the same material.** In 202–204, 24 pairs of evidence authors saw identical messages across three companies. Neon Low used 183,257 output tokens across writing and checking against Carbon Low's 48,674. Both cited 61 pages summed by company. Neon wrote fewer words and repeated a takeover contradiction. Carbon Low remained the working choice. This comparison says little about search quality or other tasks. The Nano pilot was stopped and excluded.
- **Read provider usage.** A shared prefix creates an opportunity for reuse. Only usage data can show reported hits. Keep cached tokens inside the input total, record output separately, and distinguish one-call sections from measured zero reuse. An expensive conversation can have an excellent cache percentage.

### Why there is so much Lua

At the pause, [Briefer](briefer.md) contains 3,207 physical lines. There are 1,442 nonblank Lua code lines excluding comment-only lines, 903 prose lines and 50 headings. Another 92 lines inside Lua fences are blank or comment-only. The remaining 720 cover blank space, fences, templates, diagrams, configuration and other structure. Under these definitions there are about **1.6 active Lua lines per line of prose**. Use the same counting convention for future comparisons.

The integration grew the file from 2,782 to 3,207 lines. Active Lua grew by 157. The two library sections alone contain 757 active Lua lines. The Great Founder Theory section occupies 391 lines but contains only 18 active Lua lines. Much of the complexity comes from carrying a standalone collector intact, managing tools and artifacts, validating references, recovering partial failures and rendering auditable output.

If maintainability is the goal, inspect duplicated web helpers and the shared collector boundary first. Preserve a mechanical equivalence test. If cost is the goal, inspect the actual messages and repeated reads. Deleting 100 lines of helper code that never enter a model request can save zero tokens. Replacing a precise deterministic check with an instruction can make the prompt shorter and the error harder to detect.

## How to resume the work

### Preserve the distinction between kinds of evidence

Use the [evaluation method](eval.md) and [offline suite](tests/README.md) together. Each answers a different question.

1. **Static and offline checks** establish that a prompt parses, workers get the intended instructions, IDs and routes resolve, the shared collector matches and recorded artifacts can be reproduced. A replay of the same model answers cannot measure fresh judgment.
2. **Paired controls** expose a specific mistake. Remove the one sentence that establishes an exception. Leave the general rule. Substitute the wrong firm, period or speaker while preserving the number. Include a positive case that must survive. Decide the expected answer before seeing the output.
3. **Fixed-packet model repeats** test sensitivity to wording, ordering, grouping and stochastic choice. Save the actual messages. Compare the selected evidence, reason, grade, provisional flag and final wording. Holding the research fixed while regenerating synthesis is a different experiment from changing only a citation key.
4. **Fresh investigations** test what the system finds under realistic variation. Track source overlap, missing primary documents, dated comparisons and the fate of the decisive fact. Keep resumed or interrupted runs separate. Trials 604 and 605 stopped before a final report.
5. **Independent checks against originals** ask whether the source was right, current and fairly represented. Select some claims before seeing the report, sample accepted claims as well as flagged ones, and include facts that should have appeared but did not. Keep targeted failure probes separate from a representative sample.

The failed financial-search experiment is worth remembering. Asking for the cash flow statement first looked promising in isolation. On four other requests neither version produced a verified same-scope pair. A fresh Microsoft comparison still omitted the requested operating cash and investment figures despite a source containing both. We rejected the wording. A successful example is a reason to seek a difficult second case. [Trials 86](trace.md#86--retest-the-statement-first-search-on-different-requests) and [91](trace.md#91--does-a-fresh-microsoft-report-preserve-the-financial-pair)

### The next experiment with the highest value

**Test a confident answer with a missing counterexample.** The existing repair helps an open assessment. We have much less evidence about a plausible, decisive assessment that quietly lost its strongest contrary fact.

Choose a few institutions with independently documented events and write the expected distinctions in advance. Include a real recovery after a decline, a completed closure alongside an earlier plan, a functioning operation with a disputed handoff and an apparently growing business losing core capacity. Include at least one case where the original answer should stay unchanged.

Start with saved pages. Compare the current process against one additional, bounded check for the strongest observation that could reverse the decision. Keep the decision rule, model, source pages and writer fixed. Ask the second reader to identify the specific event or measure that matters, then show its dated source. Only after that comparison should fresh searches be allowed to fill genuine gaps.

For each decisive claim, record the following in the [trial log](trace.md).

- Was it available in an authoritative source and present in the fetched text?
- Did it reach the draft, survive review, receive the right status and reach the relevant test?
- Did the final claim preserve actor, action, timing, scope and attribution? Did the citation support the relationship?
- Which unsafe claims were corrected, qualified, removed or retained? Which true claims were lost? Which unanswered questions remained visible?
- What did the extra work cost in elapsed time, calls, searches, input and output?

Promote the change only if it improves the answer on unseen cases without erasing useful evidence or creating a new class of unsupported claims. If it fails, the saved stages should show where to work next.

**The durable standard is a brief whose decisive claims a reader can inspect.** It should explain what happened, what the evidence permits us to infer, what competing account remains credible and which observation would change the answer. A reliable indication of where knowledge ends is part of the result.
