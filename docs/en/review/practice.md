# Testing a legal hypothesis against public decisions

[中文](../../review/practice.md) · [Pilot with 30 leads](../../../reports/practice-review/README.md) · [Discussion #2048](https://github.com/lean-cn-law/lean-cn-law/discussions/2048#discussioncomment-20377754)

Ask your agent to pick an unclaimed lead with an observable outcome, search for both supporting and contrary decisions, and prepare a redacted evidence note. Identify AI assistance. Only publish or claim with authorization. Leave independent doctrinal review and disposition to people.

## Prepare a departmental brief

Run these commands from the repository root. The first prints ten criminal law leads in Chinese. The second prints all reference checks as JSON.

```sh
python -X utf8 scripts/export_expert_brief.py --department 刑法 --limit 10
python -X utf8 scripts/export_expert_brief.py --queue reference --limit 0 --json
```

The brief rebuilds the deduplicated ledger and applies the review portal’s availability rules. Department counts precede the queue filter and the default limit of 100. Omit the department for all departments. This does not claim work or change a disposition.

1. General questions (`review`) come first, followed by possible modelling errors flagged by the practice snapshot (`model`), then old agency names and broken references (`reference`). A model flag takes precedence but retains the reference warning. Check the applicable edition, date and replacement authority before drawing any conclusion about repeal.
2. Within each group, prioritize leads marked as remaining risks or successful use, then high ledger priority, then recorded Lean evidence. Break ties by source-qualified ID. Only exact IDs link to the [practice snapshot](../../../reports/practice-review/README.md). Missing evidence is unknown. Both the snapshot and proof scope require independent review.

## Claim one factual question

Check the [current ledger](../../../results/unified_defects_ledger.json), aliases, [review history](../../../reports/national_300_semantic_audit/review-ledger.md), open PRs, original thread and [Project #1](https://github.com/orgs/lean-cn-law/projects/1). A historical example may already be taken. To export a local question, choose an unused output path and check the returned ID. Exporting does not reserve work.

```sh
python scripts/review_exchange.py export --focus 84a30619789e --limit 1 -o practice-84a30619789e.jsonl
```

Follow [project conventions](../../../CONTRIBUTING_EN.md). Coordinate overlaps by region, date or contrary evidence. Reuse a task card or add a project draft with the ID, question, owner, date, scope and thread. Set both Track and Skill Track to Legal Review, choose the department and move Todo to In Progress. Read it back. Preserve umbrella cards and other assignments. Without access, ask for help on the existing thread and treat the claim as pending. Avoid placeholder issues.

## Test and hand off

1. Identify the model assumptions, legal version, expected benefit and a control differing in one fact. Separate statutory ceilings, actual fines, confiscation and net outcomes.
2. Search decisions, enforcement records, exceptions and later rules in both directions. Check the original, appeals and finality. Separate claims, established facts and reasons. Flag reposts and indirect accounts. Check for time bars, settlement or proof failures before inferring anything about the merits.
3. Classify factual fit as direct, related or unmatched. Report outcome and rule coverage separately. Escalate a possible successful use only if facts, final outcome and causal benefit are supported. A lawful act alone cannot establish intent. A single decision cannot settle national practice. Search gaps remain unknown.
4. Prioritize substantiated benefits, contrasting outcomes and counterexamples. Split partially covered branches. Post authorized notes on the original thread and link back on the card. Move to Legal Review for independent assessment. If stopping, document progress and release your own unfinished claim to Todo. Otherwise provide a draft if publication is unavailable. Follow the [review record process](../../review/README.md). AI research cannot count as a human vote or close a finding. Model changes require a separate PR with the original and control cases.

### What each record establishes

Use the row numbers in the [practice records](../../../reports/practice-review/verdicts-726/verdicts.jsonl?plain=1). Identify the documented act and the evidence still needed.

| Row | Evidence | Limits |
|---|---|---|
| 534 | Under [Article 47 of the Ministry of Public Security rules](https://www.beijing.gov.cn/zhengce/zhengcefagui/202211/t20221116_2860246.html), effective 1 October 2021, a holder who loses a household registration transfer document may apply to the issuing police authority for a replacement and use it to apply for registration. | This establishes neither a waiver nor completion of registration. |
| 669 | [Penalty decision No. 85 of 2024](https://www.xjtcsh.gov.cn/zfxxgk/fdzdgknr/cfqz/zevbyjinnu/content_6044) explains how to seek administrative reconsideration by the municipal government. | Acceptance and disposition each require separate evidence. |
| 708 | [Case 5 in the Tacheng enforcement bulletin](https://www.xjtc.gov.cn/zfxxgk/zdlygk/sthj/jczf__zfxxgk/xxgkzl/tcdqhsjg/tcdqhzgszzjg1/sthjj/gksx13/jczf1/content_5611) reports enforcement and a penalty concerning a discharge outlet. | Check the outlet approval and the environmental impact assessment approval separately. |

## Evidence note

Record the ID, original link, contributor, date and AI involvement. Include the hypothesis and control, databases, jurisdictions, dates, queries on both sides and missing materials. Give the decision ID, authority, date, stage, finality, link and pinpoint. Summarize the claim, facts, outcome, reasoning, benefit, factual fit and contrary evidence. Compare law at the relevant date with current law, including effective dates and unresolved branches. End with one question for a human reviewer. Omit identifying details, private facts and proprietary extracts.
