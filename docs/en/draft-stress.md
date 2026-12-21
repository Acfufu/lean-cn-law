# Legislative Draft Pre-Flight Stress Test

[CLI engine](../../scripts/draft_stress.py) · [Labor Contract Law replay](../reports/draft-labor.md) · [Synthetic schedule cliff demo](../reports/draft-schedule.md) · [中文](../draft-stress.md)

Before a statutory amendment or revised tax/benefit schedule becomes law, can we test it in a mathematical wind tunnel? This command-line prototype does exactly that: feed it a consolidated before-and-after draft (or a pair of piecewise integer schedules, or both), and it locates every edited article, traces downstream statutes, regulations, and judicial interpretations that cite those provisions, solves for shifted numeric bands, empty intervals, or "earn more, net less" cliffs with Z3, and replays every arithmetic claim inside Lean 4.

## Quick start and bundled demos

Install the pinned Z3 dependency from the repository root, then run either of the two reproducible demonstrations:

```sh
python -m pip install -r scripts/search-requirements.txt
python scripts/draft_stress.py --title 中华人民共和国劳动合同法 --before corpus/labor_contract_law_2007.md --after corpus/labor_contract_law.md --out results/draft_labor --report docs/reports/draft-labor.md --replay tests/fixtures/draft-labor/Replay.lean --check --verify-lean
python scripts/draft_stress.py --schedule scripts/tests/fixtures/draft_schedule.json --out results/draft_schedule --report docs/reports/draft-schedule.md --replay tests/fixtures/draft-schedule/Replay.lean --check --verify-lean
```

To test a draft of your own, swap in your input files, point `--out` to a fresh directory, and remove `--check` as well as both `--report PATH` and `--replay PATH` to avoid overwriting the demo files. Use three distinct output files, all separate from the inputs. On macOS, paths are compared case-insensitively. By default the engine writes three synchronized artifacts under `--out`: `result.json` (structured evidence), `report.md` (human-readable diagnostic report), and `Replay.lean` (generated Lean 4 verification file). Pass `--report PATH` and/or `--replay PATH` to store the report or replay script elsewhere—the two bundled demos keep reports in `docs/reports/` and replays in `tests/fixtures/`, leaving only `result.json` under `--out`—and the relative links at the end of the report follow the actual destinations. Passing `--check` recomputes and byte-compares each of the three artifacts at its resolved path; passing `--verify-lean` runs the pinned Lean 4.36.0 toolchain and verifies that every theorem depends exclusively on standard logical axioms. A zero exit code confirms that computation and the selected checks succeeded—it does not mean the draft is conflict-free, and zero generated claims simply means no replayable arithmetic judgment was extracted.

## Two built-in demonstrations

### 1. Real amendment replay: *Labor Contract Law* (2007 → 2012)

Comparing the [2007 *Labor Contract Law*](https://jlsi.jl.gov.cn/zcfgjjd/zhl/200805/t20080522_7155100.html) (effective 1 January 2008) with its [2012 revision](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) ([amending decision](https://www.sz.gov.cn/cn/xxgk/zfxxgj/zcfg/content/post_8965212.html), effective 1 July 2013), the tool isolates changes in Articles 57, 63, 66, and 92 and certifies three numeric threshold shifts in Lean 4: raising Article 57's registered-capital floor from RMB 500,000 to RMB 2 million, and raising Article 92's per-person fine band from RMB 1,000–5,000 to RMB 5,000–10,000. Because Article 92 also rewrites liable actors and triggering conditions, substantive legal effects still require reading the full provisions.

### 2. Piecewise schedule audit: catching "earn more, net less" cliffs

In progressive tax brackets, benefit tiers, or scaled penalties, one of the hardest drafting bugs to spot by eye is a non-monotone drop at a bracket boundary. The [synthetic schedule fixture](../../scripts/tests/fixtures/draft_schedule.json) supplies `unit`, `before`, and `after`, where each nonempty table lists integer tiers with inclusive `first`, exclusive `stop` (`null` for unbounded), integer `slope`, integer `offset`, and positive integer `divisor`, evaluated on nonnegative integer input `x` by exact floor division:

```text
floor((slope * x + offset) / divisor)
```

Specify the target quantity expected to stay nondecreasing (for example, net take-home pay), and verify the formula and rounding convention independently. The engine first flags any coverage gaps or overlapping brackets (pausing evaluation on ambiguous tables). On valid tables, Z3 checks every bracket boundary, the first drop inside each bracket, and the least input where old and new schedules diverge, then Lean 4 replays every result. In the bundled demo, dropping the bracket-offset term causes net output to fall from **9,699 fen** to **9,000 fen** when input rises from **9,999 fen** to **10,000 fen**.

## Downstream citation graph and historical renumbering

- **Reverse-index coverage**: The [reverse index summary](../../results/draft_references_summary.json) scans 300 national statutes and 584 State Council regulations in the pinned mirror. Across its 3,137 rows, 885 cite explicit article numbers, 4 arise from expanded ranges, and 2,248 are title-only mentions; 1,006 rows target names outside those 884 directories (historical statutes and other bracketed titles), separated via `target_in_catalog`. In the pinned mirror, *Maritime Traffic Safety Law* Article 113 contains only a heading with no body and therefore contributes no links. Run `python scripts/draft_references.py --check` to verify the index offline (pass `--mirror` to re-check source completeness).
- **Cross-edition judicial alignments**: Through [edition_links.py](../../scripts/edition_links.py), whenever a judicial interpretation cites an old article number that was later renumbered with identical text, the index retains both the printed target (`historical_number_only`) and the verbatim current location (`historical_text_match`). The report lists each location that matches a changed article, alongside `printed_article`, `aligned_article`, and `edition_status` so reviewers can check edition history cleanly. Citations from other statutes and regulations still use pinned-snapshot numbering, so historical shifts there can escape detection.
- **Title-only mentions & compound quantities**: Whenever a draft edits any article, title-only mentions in statutes, regulations, and judicial interpretations are listed separately (judicial `named_only` entries carry a null article and never imply coverage of a specific provision). Adjacent multi-unit quantities such as “一年六个月” (1 year 6 months) or “一元五角” (1 yuan 5 jiao) are intentionally skipped so a single piece is never mistaken for the full bound; review compound quantities, start points, and expiry rules separately.

## Input rules and verification boundaries

- **Consolidated text format**: Accepts plain text or Markdown. Start each article with a standalone heading such as `第一条之一` or `label + whitespace + text`, place chapter headings on separate lines, keep before/after scope identical, and separate titles, preambles, attachments, and amending decisions from the consolidated numbered body. Duplicate labels, empty articles, or ambiguous leading lines fail fast.
- **Article diffing**: Trims lines and ignores blank lines to classify added, missing, edited, and deletion-marked articles with line numbers; unique character-identical bodies at different numbers are flagged as suspected moves. Splits, mergers, and complex renumbering still require manual review.
- **External citations**: Combines the [law/regulation reverse index](../../scripts/draft_references.py) (reproducible via `python scripts/draft_references.py --mirror /path/to/china-law --check`) and [judicial-interpretation index](../../scripts/judicial_links.py). Snapshot hits are review prompts only. Zero hits never prove zero downstream impact.
- **Internal citations in the new draft**: Scans single articles, lists and ranges immediately following “本法”, “本条例”, “本办法”, or “本规定”. If both endpoints occur in the union of the two drafts and are in ascending order, the scanner checks intervening article numbers present in either draft, including insertions and omissions. The report flags these hits as range candidates (区间候选). For reversed or unknown endpoints it checks only explicit article numbers. Abbreviations that omit “第” or “条” require manual review.
- **Numeric comparisons**: Aligns unique local contexts within the same article and unit across money (fen), counts, ages, whole durations, and whole basis points (1% = 100 bp). Z3 solves for the least nonnegative integer witness, Lean 4 certifies the entire half-open difference interval, and adjacent bounds are checked for integer infeasibility (an empty integer interval does not rule out fractional solutions).
- **Traceable evidence**: `result.json` records input SHA-256 hashes and Z3 version, full article texts and line numbers in `changes`, zero-based normalized Unicode half-open spans (`start`, `end`) in `comparisons`, and recognized unmatched expressions in `unpaired`. Compound conditions, exceptions, and unsupported syntax require reading the full text; the Lean certificate covers the extracted arithmetic claims only.
