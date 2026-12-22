# Semantic Proof Mutation Testing for Lean 4 Legal Models

The [local theorem repair experiment](semantic-llm-repair.md) includes offline replay without a model.

[Mutation engine](../../scripts/semantic_mutation_check.py) · [8-department benchmark report](../../reports/semantic_mutation_benchmark.md) · [Benchmark JSON](../../results/semantic_mutation/benchmark.json) · [Unit tests](../../scripts/tests/test_semantic_mutation_check.py) · [中文](../semantic-mutation-testing.md)

In [Discussion #1739](https://github.com/lean-cn-law/lean-cn-law/discussions/1739), community contributor `@zaenzhang` raised a foundational question for legal formalization: **if a key statutory condition in a Lean 4 legal model is altered—even enough to change the final legal calculation—will the existing Lean proofs catch it?**

Using Article 19 of the *Labor Contract Law* (`maxProbationMonths`) as a concrete witness, flipping a single operator from `if m < 3 then 0` to `if m ≤ 3 then 0` shifts the statutory probation cap for an exact three-month fixed-term contract from 1 month to 0 months and raises downstream Article 83 overrun compensation from RMB 0 to RMB 8,000, yet every theorem in both the upstream and downstream modules still compiles cleanly. Existing upstream theorems anchored the 35/36-month cliff without pinning the 3-month floor, while downstream theorems reused `maxProbationMonths` directly so the altered intermediate value propagated silently.

To turn that insight into a repeatable engineering safeguard, the repository provides a deterministic **Lean 4 semantic proof mutation-testing framework** ([`scripts/semantic_mutation_check.py`](../../scripts/semantic_mutation_check.py)) alongside an authentic Lean 4.36.0 benchmark spanning all **8 PRC legal departments**.

## 1. Design Principles: Model-Only, Zero-Residue Isolation, Honest Classification

1. **Strict `def`-vs-`theorem` scope isolation**: A balanced Lean 4 lexer masks line comments (`--`), nested block comments (`/- ... -/`), docstrings (`/-- ... -/`), string literals, and character literals (while preserving prime identifiers such as `x'` and `sv'`). Top-level declarations are segmented cleanly so mutations apply **exclusively inside `def` and `abbrev` bodies** (strictly after top-level `:=` or the first pattern-match `|`), never inside `theorem`, `lemma`, `example`, `structure`, `inductive`, type signatures, or display-only `IO`/`String` helpers.
2. **Four core operator families + two extended `--file` operator families**:
   - `comparison_flip`: flips `<`↔`≤` and `>`↔`≥` to test whether statutory inclusive/exclusive endpoints ("以上 / 以下 / 不满 / 超过") are truly constrained by theorems.
   - `threshold_perturb`: perturbs statutory counts, durations, and monetary thresholds by `+1` / `-1`, shifts percentage/rate multipliers (such as `80%` or `3%`), and tests `0 → 1` on zero-value statutory guards (`gainFen = 0`).
   - `guard_branch_swap`: swaps boolean/propositional connectives (`&&`↔`||`, `∧`↔`∨`) and inverts balanced `if ... then ... else ...` branches.
   - `option_branch_omit`: degrades `some <expr>` returns to `none`, drops individual constructors from multi-branch or-patterns when a wildcard fallback exists (such as dropping one statutory applicant from an Article 110 list), and collapses pattern-match arms onto a closed fallback return value.
   - `fact_status_collapse` (enabled by default in `--file` mode): collapses `.undetermined` outcomes to `.negated` in `FactStatus.and`/`FactStatus.or`, `FactStatus.all`/`FactStatus.any`, and explicit `.undetermined` branches, swaps `and`/`or`, and drops operands—catching weak proofs that only characterize `= .established ↔ ...` without distinguishing `.negated` from `.undetermined`.
   - `tuple_component_corrupt` (enabled by default in `--file` mode): swaps adjacent or outer components, duplicates the first component over the second, or collapses a secondary component to `.negated` on semantic tuple returns (skipping `LegalModel` source wrappers)—catching proofs that only constrain `.1` or rely on uniform examples.
   - To preserve byte-exact reproducibility of the historical 8-department benchmark, `--benchmark` and `--check` stay strictly on the 4 core families. `--file` enables all 6 families by default (pass `--core-only` to restrict to the 4 core families, and `--fail-on-survived` to exit non-zero whenever any valid mutant survives or zero valid samples were evaluated).
3. **Zero in-place repository mutation & isolated downstream `.olean` checks**: The engine never edits files inside the repository. Every mutant compiles inside an ephemeral temporary directory via `lake env lean`. When `--check-downstream` is enabled, surviving mutants are compiled into a temporary `.olean` placed inside a read-only symlink mirror of `.lake/build/lib/lean` and passed via `LEAN_PATH` inside `lake env sh`, verifying direct downstream importers included in the check plan (including generated `NormVerify` entry points that directly import the mutated module, excluding aggregate roots) without touching `.lake/build`. If the generator input `scripts/norm_verify_witnesses.lean` directly imports the mutated module, it is listed separately in `downstream_unchecked_sources` and is not compiled independently. Standalone files under `tests/semantics` that directly import the target are also checked. Prepare dependencies with `lake build CnLaw`. Each mutant reaching such a file incurs one additional compilation of the whole test file. Missing baseline dependencies abort the run and do not count as proof rejections.
4. **Honest 3-way classification (no inflated kill rates)**:
   - `KILLED`: the mutated `def` elaborates cleanly as a valid alternative legal rule, and existing theorems (locally or in direct downstream importers) reject it. Exact rejecting theorem names are recorded.
   - `SURVIVED`: the mutated model compiles cleanly alongside all checked local and downstream theorems—raising an explicit **weak theorem-coverage alert**.
   - `INVALID`: the mutation triggers a syntax, type, elaboration, or termination error inside a definition, times out, or hits an environment artifact error. `INVALID` mutants are excluded from the valid denominator (`valid_total = KILLED + SURVIVED`) so broken code never inflates the kill rate.

## 2. Empirical Findings Across All 8 PRC Legal Departments

Running [`scripts/semantic_mutation_check.py`](../../scripts/semantic_mutation_check.py) under Lean 4.36.0 (baseline commit `3c7ceb62ab78`) with deterministic stratified selection (up to 24 mutants per module; 167 selected from 708 candidates across 8 flagship modules, with `--check-downstream` enabled) produced the following real measurements (see the full [benchmark report](../../reports/semantic_mutation_benchmark.md)):

- **Overall valid kill rate**: **`135 / 167` (`80.8%`)**, with **`32` `SURVIVED`** alerts and **`0` `INVALID`** mutants (every single generated mutant elaborated as a well-typed alternative legal rule).
- **A clear empirical divide**:
  - All 4 flagship modules written under the repository's explicit **anti-vacuity concrete anchor + bidirectional `iff` boundary** discipline achieved a **`100.0%` kill rate (`71 / 71`)**: Civil & Commercial [`Bankruptcy/Basic.lean`](../../CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean) (`24/24`), Administrative [`LateSurcharge.lean`](../../CnLaw/Semantics/Administrative/AdministrativePenalty/LateSurcharge.lean) (`11/11`), Criminal [`SentenceMerge.lean`](../../CnLaw/Semantics/Criminal/Sentencing/SentenceMerge.lean) (`21/21`), and Procedural [`AppealPeriods.lean`](../../CnLaw/Semantics/Procedural/CivilProcedure/AppealPeriods.lean) (`15/15`).
  - The remaining 4 modules exposed **32 actionable coverage gaps**: Constitutional [`RecordReview.lean`](../../CnLaw/Semantics/Constitutional/Legislation/RecordReview.lean) (`17/24`, `70.8%`), Economic [`IncomeTax.lean`](../../CnLaw/Semantics/Economic/Taxation/IncomeTax.lean) (`13/24`, `54.2%`), Social [`LaborContract/Basic.lean`](../../CnLaw/Semantics/Social/LaborContract/Basic.lean) (`19/24`, `79.2%`), and Ecology [`Ecological.lean`](../../CnLaw/Findings/NationalAudit/Ecological.lean) (`15/24`, `62.5%`).
- **Notable surviving mutants automatically surfaced**:
  1. **Exact reproduction of Discussion `#1739` (`social-03`)**: flipping `<` → `≤` in `maxProbationMonths` ([`LaborContract/Basic.lean#L43`](../../CnLaw/Semantics/Social/LaborContract/Basic.lean#L43)) survived both local compilation and all 3 direct downstream importers (including `ProbationOverrun.lean`).
  2. **Omitted statutory actors and contract classes (`social-05`, `constitutional-01`, `constitutional-03`)**: collapsing the open-ended 6-month probation branch (`.openEnded => 6 → 0`), dropping `.admin` regulations from Article 110 `ordinaryReviewTarget`, or dropping `.stateCouncil` from Article 110 `requestBody` all went undetected.
  3. **Unanchored boundaries, rates, and multipliers (`social-11`, `economic-01..05, 16`, `ecology-05, 09–12`)**: flipping Art. 47(1)'s 6-month severance rounding guard (`rem ≥ 6 → rem > 6`), shifting the 80% labor-service income factor (`80 → 85`), collapsing all three rent-deduction tiers to zero, shifting the RMB 60,000 standard deduction (`6_000_000 → 6_000_001`), and perturbing ecological penalty multipliers whose proofs checked only monotonicity or zero-base collapse.

## 3. Role Within Defense-in-Depth: What Mutation Testing Catches and Cannot Catch

As `@zaenzhang` highlighted in Section 3 of Discussion `#1739`, mutation testing directly measures whether **existing proofs actually constrain the legal conditions present in a model**. It cannot by itself detect **shared omission**, where both the model definition and every theorem omit a statutory prerequisite from the outset (such as omitting the "minor dispute" condition from Article 165 of the *Civil Procedure Law*).

Semantic mutation testing therefore pairs with the repository's complementary safeguards:

| Verification Layer | Primary Question Answered | Repository Mechanism |
|---|---|---|
| **Semantic mutation testing (this guide)** | Do existing Lean proofs truly pin every modeled boundary, threshold, guard, actor, and return branch? | [`scripts/semantic_mutation_check.py`](../../scripts/semantic_mutation_check.py) |
| **Anti-vacuity anchor theorems** | Are critical intermediate rules pinned against independent statutory values rather than tautologically reused downstream? | Concrete `decide` boundary anchors + bidirectional `iff` specs |
| **Cross-representation & blind checks** | Did both definition and theorems jointly omit a statutory prerequisite or diverge across provisions? | [`NormVerify`](../norm-verify-pilot.md), [element blind evaluation](element-evaluation.md), [`RulePair`](rule-pairs.md) |
| **Independent doctrinal legal review** | Do formal premises match authoritative official text, interpretive splits, and legislative discretion boundaries? | [3-track audit & legal review](../../CONTRIBUTING_EN.md) |

### Generating counterexamples and stronger regression theorems

The [counterexample agent](../../scripts/semantic_counterexample_agent.py) uses the original model as a regression baseline. It combines deterministic search with Lean feedback. Run it only in a trusted checkout. It needs no model service and leaves source files, proofs and benchmarks untouched.

```sh
lake build CnLaw.Semantics.Social.LaborContract.Basic CnLaw.Semantics.Constitutional.Legislation.RecordReview \
  CnLaw.Semantics.Economic.Taxation.IncomeTax CnLaw.Findings.NationalAudit.Ecological
python scripts/semantic_counterexample_agent.py --case social-03 --case constitutional-03
python scripts/semantic_counterexample_agent.py --jobs 4 > feedback.json
python scripts/semantic_counterexample_agent.py --jobs 4 --emit-lean > Suggestions.lean
lake env lean Suggestions.lean
python scripts/semantic_counterexample_agent.py --extra --list
python scripts/semantic_counterexample_agent.py --extra --jobs 4 > extra.json
```

For `social-03`, the agent varies the fixed term and finds a change from 1 to 0 at three months. Asking Lean to prove a constant result of 1 for every term yields possible counterexample regions. The agent uses them to propose the following claim. It proves the claim in the original module and uses the three-month witness to prove its negation in the mutant.

```lean
∀ x : Nat, 3 ≤ x → x ≤ 11 → maxProbationMonths (.fixedTerm x) = 1
```

- **Search**. Reconstruct edits from trusted sources and check module hashes and fingerprints. [Input definitions](../../scripts/semantic_agent_domains.py) cover finite types, 0 through 40 and neighbours of integer literals in the definition. One argument or field varies while others stay fixed. Record coverage is limited to the listed combinations. The agent reads no curated witnesses or expected outputs.
- **Verification**. Use `#eval` only to suggest differences. Lean proves the original value and a distinct mutant value, then checks finite case tables, intervals, integer linear relations or percentages. Only numeric hints about one variable enter synthesis. Every accepted proof passes an axiom audit. Each Lean call has a 90-second timeout. Mutant checks are module-local and exclude downstream recompilation.
- **Review**. Inspect `input`, `expected`, `observed` and `counterexample` in the JSON. Compare rejected claims in `attempts` with `theorem` and `refutation`. Only `strengthened` rows qualify for export. The `--emit-lean` option reruns the search, deduplicates by module and proof body, and verifies the whole file against the original imports. Independently check the statutory basis, fixed inputs and domain before adoption. Results for research proposals apply only to those proposals.
- **Limits**. Both validators reject a `rejected_input` witness. A `witness_only` row has a certified difference but no verified generalization. A `no_witness` row exhausts the search. An `existing_rejection` indicates an existing proof caught the edit. Exit 0 means normal completion, 1 indicates an `inconclusive` result, and 2 indicates an argument, preflight or export failure.

For guarded slices the search compares both validation vectors and stops on disagreement. Valid differences take priority. The selected input must be certified as valid or invalid in both versions. Generalizations and their refutations retain the validity premise.

At `e5283db6`, 30 of 32 historical survivors yielded both proofs, giving 26 distinct theorems. The `economic-14` input failed validation. The agent found no witness for `social-24` and made no equivalence claim. The separate `--extra` run covers edits to the same declarations excluded from the historical benchmark. Both cohorts share the input design and cannot estimate detection on unseen models.

## 4. Quick Start & Extending Operators

To compare how local models and bisection use proved counterexamples to revise thresholds, replay the three runs in [Semantic agent runtime and held-out evaluation](semantic-agent-runtime.md).

Run the following commands from the repository root:

```sh
# 1. Offline byte-exact verification of benchmark.json vs. the Markdown report (no Lean needed)
python3 scripts/semantic_mutation_check.py --check

# 2. Preview deterministic mutants for any Lean module without invoking Lean
python3 scripts/semantic_mutation_check.py \
  --file CnLaw/Semantics/Social/LaborContract/Basic.lean --dry-run

# 3. Run real Lean 4.36.0 mutation testing on one module (all 6 operator families + isolated downstream checks;
#    add --fail-on-survived for non-zero exit on survivors, or --core-only for the 4 core families)
python3 scripts/semantic_mutation_check.py \
  --file CnLaw/Semantics/Social/LaborContract/Basic.lean \
  --max-mutants-per-module 24 --jobs 4 --check-downstream --fail-on-survived

# 4. Re-run the full 8-department benchmark and refresh committed outputs
python3 scripts/semantic_mutation_check.py \
  --benchmark --max-mutants-per-module 24 --jobs 4 --check-downstream --write

# 5. Run the offline unit test suite
python3 -m unittest discover -s scripts/tests -p test_semantic_mutation_check.py -v
```

Contributors are warmly invited to extend [`scripts/semantic_mutation_check.py`](../../scripts/semantic_mutation_check.py) with additional legal-domain mutation operators (such as `min`↔`max` floor/cap swaps, rounding-direction flips, calendar-day `±1` start-point shifts, and automated boundary-anchor suggestions for surviving mutants).

### Author preflight sampling

Use `--author-priority` with `--file` and omit `--core-only`. Extended operators can turn a definite result into an undetermined one, replace an operand with a neutral value, swap multiline conjunctions and disjunctions, or swap all and any on lists. Author preflight reserves 9 of the default 24 slots for changes from undetermined to negated. Either pool fills unused slots in the other. CI still prioritizes changed ranges.

### Incremental PR sampling

In single-file mode, `--prefer-base <full commit SHA>` prioritizes definitions intersecting Git diff hunks and fills any remaining slots from the same module. Deletions use the preceding line as an anchor. Proof-only changes or no matching candidates fall back to module sampling. The results do not measure changed-line coverage.

After successful core checks on a ready PR, `verify` compares the trial merge with its first parent, skipping the lightweight documentation path. It samples up to six mutants per module across operators and definitions for the first two added or modified semantics modules in path order, including their direct consumers. The advisory step has a 90-second budget and does not block merging. To reproduce it in a clean, built checkout, run `python3 scripts/mutation_advisory.py --base <base-commit>`. The comparison ends at HEAD.

The summary reports elapsed time, valid samples, local and downstream detections, survivors, invalid mutants and skipped modules. The log records module names, fingerprints, checked paths and diagnostics. Zero valid samples, timeouts and baseline failures leave coverage unresolved. For survivors, check reachable inputs, the promised behavior and any indirect proofs outside the run using the [review checklist](../../.agents/skills/lean-cn-law-pr-review/tracks/lean.md). Detection counts alone do not measure false positives.

## 5. What changed in the surviving mutants?

Following [#1739](https://github.com/lean-cn-law/lean-cn-law/discussions/1739), the [replay tool](../../scripts/semantic_survivor_feedback.py) checks survivors against [fixed observations](../../scripts/semantic_survivor_cases.py). Run only in a trusted checkout. Build the imports first. No model key is required. The source modules and historical benchmark stay untouched.

```sh
lake build CnLaw.Semantics.Social.LaborContract.Basic CnLaw.Semantics.Constitutional.Legislation.RecordReview
python scripts/semantic_survivor_feedback.py --list
python scripts/semantic_survivor_feedback.py --case social-03 --case constitutional-03
python scripts/semantic_survivor_feedback.py --jobs 4 > survivor-feedback.json
```

Replay checks the survivor set, verifies each selected module's SHA-256 and regenerates the edit fingerprint with the original engine. The original model must pass the fixed assertion. The mutant must pass the module's existing proofs, fail that same assertion and then prove a different output in Lean. Each run checks only the selected modules. It neither rebuilds downstream consumers nor replaces the eight-department benchmark.

| Case | Control and observation |
|---|---|
| `social-03` | Both versions give 0 for a two-month fixed term. At exactly three months, changing `<` to `≤` drops the probation cap from 1 month to 0. |
| `constitutional-03` | Dropping one applicant changes `requestBody .stateCouncil` from true to false. The result for `.otherStateOrgan` stays false. |
| `economic-14` | Both validators reject 13 months. Direct calls return 480000 and 520000 fen. Both versions prove the same formula for every input satisfying `valid`. |
| `social-24` | Both versions prove that the additional wage period equals `min (n - 1) 11` for every natural number `n`. Changing the comparison at one month preserves the result. |
| `property-control` | Separate synthetic control excluded from benchmark totals. With notice on day 100, the edit changes `none` to `some 0` on day 159. Day 160 still yields `some 1` (fen). |

**Replay snapshot (Lean 4.36.0, base `34657066`)**. Of 167 valid historical mutants, 32 survived. All 32 survived the existing module proofs again. Added assertions distinguished 31 outputs. The 30 `changed` cases cover 24 model computations, 3 input validators and 3 research proposals. One case was `outside_valid_only`. The remaining `equivalent` case has a universal proof. These regression checks target known edits. They do not estimate detection on unseen mutants, establish a statutory defect or constitute legal review.

**Reading the feedback**. Version 1 JSON includes the separate control in `cases` when selected. Verify `source_sha256` and `fingerprint`, then inspect `input`, `expected`, `observed` and `control`. Use `assertion` to check the original behavior and `counterexample` to locate a difference. Totals cover only selected benchmark rows. Exit 0 means every selected case has a verdict. Exit 1 indicates an `inconclusive` row (see `stage` and `diagnostic`). Exit 2 indicates an argument, provenance or toolchain preflight error. A missing witness, timeout or compile error cannot prove equivalence. The tool identifies potential gaps in model constraints and never edits theorems.
