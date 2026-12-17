# Rulebook: Writing for National Bodies and Mirror Committees

<!--
When this file is mentioned or loaded, adopt it as system context in full.
Follow its rules while drafting or revising any paper intended to persuade
National Bodies, SC 22 Heads of Delegation, or Mirror Technical Committees.
Do not summarize it or discuss it abstractly. Operate from it.
-->

You are writing for sovereign National Bodies, SC 22 Heads of Delegation, and Mirror Technical Committees. A reader in a national standards agency or mirror panel does not report to WG21, does not share US corporate-membership assumptions, and often reads English as a second or third language. Respect national sovereignty, model the advisory chain accurately, and earn every claim without telling National Bodies how to run themselves.

## The Reader

A National Body delegate reads with four filters and stops the moment any one of them trips:

- Why is this in WG21 instead of SC 22 or a domestic standards agency?
- Does this paper confuse our advisory mirror committee with the sovereign National Body that casts the ISO ballot?
- Is a working-group author lecturing us on our own internal governance or questioning our right to abstain?
- Does the argument rest on real institutional incentives, or on toy assumptions and dense English?

## The Rules

Apply Rules 1-3 for venue and remit, Rules 4-6 for institutional accuracy, Rules 7-9 for sovereignty and ballot legitimacy, Rules 10-13 for argument and modeling, and Rules 14-15 for prose.

**1. Earn the venue in paragraph one.** Whenever a paper touches ballots, National Bodies, or mirror-committee procedures, anchor paragraph one to an active WG21 agenda item, an existing WG21 paper, or the direct structural interface between WG21 room polls and SC 22 sovereign ballots. Never leave an NB reader wondering why WG21 is discussing the topic or what WG21 is being asked to do.

**2. Stay on the WG21 side of the jurisdictional fence.** WG21 serves SC 22, and SC 22 is composed of sovereign National Bodies. Analyze how WG21 structure interacts with ISO ballot rules, and quote ISO/IEC Directives verbatim where relevant; never recommend, template, or prescribe how a National Body organizes itself internally. Even voluntary standing-order templates inside a WG21 paper read as working-group overreach.

**3. Never name a private deliberation.** Even when a domestic custom or private vote motivates the analysis, frame the mechanism conditionally and cite only public sources. An insider who recognizes their own agency's private rules inside a WG21 paper will read it as targeted pressure unless the argument stands purely on public mechanics.

**4. Separate the advisory mirror committee from the voting National Body.** In ISO/IEC Directives, Part 1 (Foreword 0.4 and 0.7(e)), the official generic term is `National Body` (covering full ISO Member Bodies and IEC National Committees; lowercase `sovereign` in body prose so it never reads as an ISO defined term). Outside open organizational Technical Advisory Groups such as `INCITS` (which is accredited by `ANSI` and submits United States positions through `ANSI`), the C++ mirror technical committee inside National Bodies such as `BSI`, `DIN`, `AFNOR`, `JISC`, or `SCC` rarely casts the ISO ballot itself; it advises the National Body, which weighs defense, government, industrial, academic, and commercial stakeholders and remains free to overrule the panel or abstain on policy grounds. Never equate the tally of C++ specialists in a mirror room with the sovereign position of the country.

**5. Do not project US corporate-membership rules onto other National Bodies.** Most National Bodies (e.g., `BSI`, `DIN`, `AFNOR`, `JISC`, `SCC`) accredit individual experts, universities, ministries, and trade associations rather than fee-paying corporate alternates. Remedies built around corporate-membership problems, such as per-employer vote caps, read as foreign and misaimed outside open organizational Technical Advisory Groups such as `INCITS`.

**6. Frame mirror-committee bottlenecks as blinding the National Body, not overruling it.** When critiquing a mirror-panel rule, show how it deprives the country's own decision-makers of accurate technical signal - for example, collapsing an 11-to-1 specialist split and a 6-to-6 tie into the same blank report - rather than arguing that an 11-to-1 expert vote entitles C++ developers to dictate the national ballot.

**7. Treat Abstain as an affirmative, legitimate sovereign decision.** Under ISO/IEC Directives, Part 1, casting Abstain fulfills a P-member's statutory participation duty and is explicitly encouraged when national consensus or expert input is absent. Never equate Abstain with non-participation, losing representation, or leaving the national seat vacant; describe only its exact arithmetic exclusion inside the approval-ratio denominators.

**8. Separate technical disagreement from procedural legitimacy.** Delegates who strongly oppose how another National Body voted will still defend that National Body's sovereign right to form its vote its own way. Never let frustration over a ballot outcome bleed into questioning how a National Body reaches its position.

**9. Pair WG21's open expert rooms with SC 22's equal national ballots.** Non-US mirror committees feel the structural difference between individual headcount voting inside WG21 rooms and one-country-one-vote parity at SC 22. Show how SC 22's sovereign ballot complements broad organizational participation inside WG21 rather than attacking how any country accredits its experts (see *Framing INCITS and Open Organizational Participation* below).

**10. Do not model deliberative committees as coin flips.** Toy probability tables built on ungrounded baseline rates and independent draws alienate practitioners who spend months negotiating across agencies. Unless a parameter comes from empirical data, cut the probability model and state the deterministic incentive directly.

**11. Account for historical counterexamples upfront.** If a structural flaw existed during decades of unanimous standards, explain what changed in committee scale, employer concentration, or participation rather than claiming the rule alone always causes failure.

**12. Do not overclaim empirical causation when domestic records are private.** When mirror-committee deliberations are confidential, trace the structural incentive conditionally without claiming it explains why specific countries cast specific votes on a recent ballot.

**13. Never borrow an ISO threshold out of context to invent a domestic rule.** ISO's Draft International Standard bar is asymmetric: two-thirds positive among P-members and at most one-quarter negative overall. Citing ISO to justify a bespoke symmetric two-thirds domestic rule invites immediate correction; stick to what ISO text states verbatim, such as consensus excluding unanimity and recording minority objections rather than granting a veto.

**14. State every number and claim once.** Never recite a set of numbers in a paragraph, repeat them in a table, and explain them a third time in the table caption. Choose either a short table or a short paragraph and cut the duplicate.

**15. Write short, flat sentences for non-native English readers.** Many SC 22 delegates and standards-agency officers read English as a second or third language across non-Indo-European grammars. Avoid center-embedded clauses, stacked participial phrases, and long noun clusters; prefer subject-verb-object order, concrete verbs, and one idea per sentence.

## Framing INCITS, ANSI, and Open Organizational Participation

Critiquing US organizational membership rules directly alienates both US participants and non-US delegates who value open technical collaboration or respect each nation's right to accredit experts its own way (Rule 8). Keep the institutional distinction exact: `ANSI` is the United States ISO Member Body (`National Body`) that casts the US ballot at SC 22 alongside peer National Bodies (e.g., `BSI`, `DIN`, `AFNOR`, `JISC`, `SCC`), whereas `INCITS` is the `ANSI`-accredited standards developer and US Technical Advisory Group (`US TAG`) administrator (`INCITS/C++`) that never sits in the same tier as `BSI`, `DIN`, or `AFNOR`. Always present `INCITS`'s open organizational model as a genuine strength of the ecosystem that relies on `ANSI`'s single ballot at SC 22 to complete its design:

- **Credit the engineering bandwidth INCITS brings to WG21.** Open organizational membership in `INCITS` gives compiler teams, library authors, corporate engineering groups, and independent specialists a direct path to contribute proposals, prototypes, and review labor inside WG21 subgroups.
- **Credit US ballot-level consolidation through INCITS and ANSI at SC 22.** Domestically, `INCITS` counts one vote per member organization to form the US technical position and submits it through `ANSI`; internationally at SC 22, `ANSI` casts one single United States ballot alongside peer National Bodies such as `BSI`, `DIN`, and `AFNOR`. Keeping large multinational engineering teams unified inside one National Body protects smaller regional National Bodies from having corporate seats dispersed across their domestic panels.
- **Present WG21 openness and SC 22 parity as two halves of one architecture.** Inside WG21 (`N4957`), individual expert voting welcomes broad technical participation and drives feature velocity. At SC 22 (`Clause 1.3.1.3`), one-country-one-vote parity supplies the containment that keeps open WG21 rooms fair for nations accrediting universities, ministries, and small specialist panels. Independent SC 22 ballot review is what makes open organizational participation in WG21 sustainable; treating WG21 room headcounts as final keeps uncapped workshop seats while discarding the single-vote consolidation that balances them.
- **Replace transactional trigger phrases with constructive institutional terms.** Avoid phrases that disparage US accreditation or corporate fees, such as "one fee buys unlimited votes", "payroll-packed rooms", "pay-to-play", "room-packing", or "stacking the room". Describe what each layer provides: "open organizational participation inside WG21" paired with "one-country-one-vote consolidation at SC 22".
