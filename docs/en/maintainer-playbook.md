# Maintainer Playbook

This playbook guides repository maintainers and AI coding agents through PR triage, independent review, human decision logging, local verification, and releases. Supreme principles live in [`AGENTS.md`](../../AGENTS.md), engineering architecture in [`developer-guide.md`](developer-guide.md), and the live snapshot in [`STATUS.md`](STATUS.md).

## 1. PR Intake & Triage Rules

1. **Draft PR Policy**
   - Never merge, close, or silently take over a PR that is still marked `Draft`.
   - Leave concrete, actionable guidance in a single maintainer comment (e.g., splitting out illustrated public reports or eliminating global `maxRecDepth` overrides) and wait for the contributor to mark the PR `Ready for review`.
2. **Separate Dev PRs from Public Reports, Enforce Batch Granularity & Isolate Hotspots**
   - Engineering and formalization PRs (`corpus/`, `CnLaw/`, `scripts/`, `docs/mapping/`) must **not** bundle illustrated public reports (`site/public/`). Keep popular-science reports in dedicated PRs or issues so formal verification never stalls on editorial layout.
   - **Thematic batching & zero-conflict isolation**: Guide contributors to batch related provisions of the same statute, chapter, or legal topic into one thematic PR or a Stacked PR chain (except when proving an independent statutory defect or fixing a targeted bug). Direct task claiming to [GitHub Projects](https://github.com/orgs/lean-cn-law/projects/1) and design debates to [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions) instead of single-article claim Issues. Topic PRs touch only their own modules and `docs/{,en/}mapping/<dept>/` shards—never global generated registries—and pass `--check-topic` cleanly.
3. **Preserve Published Archive Purity**
   - Place incremental documentation updates below the active stage marker in `docs/findings-for-public.md`, `docs/amendment-proposals.md`, and `docs/legal-mapping.md` (both ZH and `docs/en/`), preferring departmental shards under `docs/{,en/}mapping/<dept>/`.
   - Confirm before merge that frozen Phase-1 and Phase-2 research and public archive HTML files remain free of unintended diffs against `main`.
4. **Stacked PR Merge Safety**
   - If another open PR (PR #B) targets the branch of an earlier PR (PR #A), **never pass `--delete-branch` when merging PR #A**.
   - Retarget PR #B to `main` (`gh pr edit <B> --base main`) before or immediately after merging PR #A, merge latest `main` into PR #B, and clean up superseded commits.
5. **External Fork PR CI Approval**
   - Pushes to external fork PR branches may pause GitHub Actions in `action_required`.
   - **Security rule**: Inspect the entire fork PR diff first (checking for workflow edits, malicious scripts, or unexpected changes) before approving via `gh api -X POST repos/lean-cn-law/lean-cn-law/actions/runs/<run_id>/approve`.

### Read-only merge preview for parallel PRs

From the root of a trusted checkout, substitute two locally available commit IDs or refs. Git must support `merge-tree --write-tree`, `--name-only` and `--no-messages`.

```sh
python scripts/preview_merge.py branch-a branch-b
```

The command prints both commit IDs and the conflict paths reported by Git. Exit code `0` means no conflicts reported, `1` means conflicts and `2` means the preview failed (for example, a missing commit or no common history). Review sources and mixed files manually, especially `corpus/manifest.json`, the axiom audit and hand-written sections of both README and STATUS translations. Only known common whole-file outputs receive regeneration and check commands. Review all other paths manually. Inspect the combined sources and scripts before running any suggested commands.

The preview uses a temporary bare repository and reads local objects without fetching, switching branches, changing the index or working tree, or running code under review. It ignores custom merge drivers, so results may differ from merges using specialized configuration. A clean preview still requires diff review and full verification.

---

## 2. Single-Reviewer Three-Dimension Adversarial Review

To keep fast-moving community PRs flowing without compromising rigor, each substantive PR marked `Ready for review` is audited by **one independent read-only reviewer (or a single independent subagent following [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../../.agents/skills/lean-cn-law-pr-review/SKILL.md))** who did not author the changes. Inspect the full diff against the base branch across all three dimensions in one consolidated pass, citing exact files or statutory provisions (briefly note unaffected areas). Whenever Lean files change, auto-translate modified definitions and theorems into a plain-language **Provision–Premise–Conclusion checklist** so legally trained maintainers can verify legal premises rapidly. After revisions, verify the fixes and any new diff; once no substantive issues remain, record the reviewed commit hash and `VERDICT: CONVERGED` on the PR.

1. **Statutory Fidelity, No-Hiding & Term Relativity**
   - **Mandatory No-Hiding & Term-Relativity check**: Verify the author did not silently hide a statutory gap, cliff, penalty inversion, or cross-law clash behind unstated artificial preconditions or tautological theorems (`True`, `1 = 1`), and verify that identical Chinese terms across distinct statutes (e.g., 善意, 占有, 亲属, 重大损失) are scoped to their statute/article rather than conflated into one global type.
   - When a reviewer says a counterexample could not arise in practice, trace it back to the Lean definition. Identify the condition the statute supplies and any assumption the translation added or omitted. Check relevant judicial interpretations and cases within their scope. After correcting the translation, rerun the original counterexample and one case where the rule should still apply. Record which premise changed the result in the correction.
   - Verify verbatim quotations, effective dates, and partial repeals (`Status.repealed`) directly against `corpus/*.md`.
   - For new findings, review the cited judicial interpretations, administrative regulations, **departmental rules, administrative normative documents, and registration specifications** (such as SAMR filing rules) against their effective versions, scope, and exceptions. Record a resolved scenario as rule verification, and narrow a partially resolved finding to its outstanding scenario. Whenever competing legal interpretations (literal, systematic, purposive, etc.) exist, model each candidate branch with its authority provenance in `CnLaw/Kernel/Interpretation.lean`—never report a single-branch literal counterexample as an unconditional statutory defect. Refer changes to the public classification of an existing finding to the human maintainer under Section 3.
   - Check legal preconditions such as voting-class separation (e.g., excluding `v.secured = true` secured creditors from ordinary creditor voting groups), prior-paragraph conditions, and exception evaluation order.
   - Distinguish honestly among `legislativeDefect`, `interpretiveGap`, and `constructiveLeave`—never misclassify intentional legislative discretion as a defect.
2. **Formalization & Engineering**
   - Verify mathematical soundness, non-vacuity, defensive `Option` (`none`) characterizations, and universal boundary theorems (zero values, exact integer `fen` steps, exact rational `Frac` arithmetic).
   - Enforce pure kernel checks across all `.lean` files: zero `sorry`, `admit`, `native_decide`, custom `axiom`, or global `maxRecDepth` inflation (generated `SkeletonProofs.lean` scales via chunked `allRefsOk_append` lemmas); verify 1-to-1 coverage in `CnLaw/AxiomAudit.lean`.
   - Check fail-closed error handling, Python unit tests, UTF-8 no-BOM `lean-toolchain`, and strict **LF (`\n`)** line endings.
   - **Stage III Batch-Pipeline & Calibration Checks**: For `Norm` IR batch-compiler PRs, verify all three fail-closed anti-hallucination gates (valid Layer-1 path, verbatim corpus quote match, indexed citation) and explicit drop telemetry; for case-law or public judgment calibration PRs, verify cases are used strictly to calibrate statutory models and document judicial splits, never to auto-grade individual judgments.
3. **Legislative Technique & Bilingual Site**
   - Verify symmetric ZH/EN parity across `docs/` and `docs/en/`, consistent numeric examples across Lean modules, `Main.lean`, docs, and HTML pages, clean heading hierarchy (`####` under `###`), zero broken internal/asset links, and a bilingual audit-log entry for reviews that change research conclusions.
   - Confirm `python scripts/build_site.py --check` passes cleanly.

---

## 3. Human Maintainer Decisions & Open-Source Benchmarking

1. **When to Escalate to a Human Maintainer**
   - Escalate in the relevant Issue or PR whenever a choice alters **project scope or direction, the public classification of a finding (e.g., retracting or reclassifying a registered defect), stable schemas/ecosystem compatibility commitments, or official release and paper-submission plans**.
   - Keep escalations concise: state the decision in one sentence, present viable options with a clear recommendation, and spell out the impact on contributors or readers. Continue independent work while awaiting a reply.
   - **Persist every decision**: Once answered, record the date, decision, rationale, scope, and discussion link in [`docs/decisions.md`](../decisions.md) and update any affected guide. Routine implementation details proceed under existing decisions.
2. **Benchmarking `lexifina/lean-us-law` & Leading Open-Source Projects**
   - This project was benchmarked from day one against [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law) and stays data-compatible with [`lexifina/china-law`](https://github.com/lexifina/china-law). When tackling tricky design problems—such as statutory versioning, cross-code references, findings schemas (`results/SCHEMA.md`), or large-scale PR workflows—check how `lean-us-law` and other strong open-source formalization projects solve them first.
   - Link the exact file and commit when referencing an upstream pattern, explain differences in PRC law or data, and validate with a small example—keeping schemas clean for future interoperability with Lexifina and sister projects.

---

## 4. Local Verification, Releases & Status Page Maintenance

1. **No concurrent `lake build` in WSL**: Always run `python scripts/verify.py` sequentially to avoid Lake lock contention.
2. **Protect untracked local folders**: Run `git status -sb` before staging and **never use `git add -A` or `git add .`**; always pass explicit file paths (`git add -- <paths...>`) so local untracked folders (such as `xhs_promo/`) are never staged.
3. **LF line endings & GFM HTML-block blank line**:
   - Normalize edited files to LF (`\n`) and assert zero CRLF bytes before committing.
   - Always keep a blank line immediately after raw HTML blocks (`</table>` or `<!-- contributors:end -->`) in Markdown files so following Markdown lists render properly in GitHub Flavored Markdown.
4. **PowerShell Python tip**: Pipe single-quoted here-strings (`@' ... '@ | python -`) instead of multi-line double-quoted `python -c "..."` strings to avoid quote stripping.
5. **Standard local verification sequence**:
   ```sh
   python scripts/build_skeleton.py --check
   python scripts/sync_registry.py --check-topic
   python scripts/build_site.py --check-topic
   python scripts/sync_contributors.py --check
   python scripts/check_department_builds.py
   python scripts/verify.py
   ```
6. **Post-merge production checks**: After pushing or merging to `main`, confirm all three workflows complete with `success`:
   - `Verify Lean 4 Formalization & Corpus Sync` (`.github/workflows/ci.yml`)
   - `Sync Contributors Wall` (`.github/workflows/contributors.yml`)
   - `Deploy Online Technical Report to GitHub Pages` (`.github/workflows/pages.yml`)
   - The organization website publishes the project repository’s `site/` directory. Check the [website deployment history](https://github.com/lean-cn-law/lean-cn-law.github.io/actions/workflows/pages.yml) to verify publication.

7. **Status Page & Semantic Releases**:
   - `sync-status.yml` (`Sync Status & Generated Registries`) runs on every `main` merge, at minute 17 of each UTC hour, and on manual dispatch. It runs `python3 scripts/build_defect_ledger.py`, `python3 scripts/sync_registry.py --all`, and `python3 scripts/build_site.py`, validates a strict file allowlist (`CnLaw.lean`, `CnLaw/AxiomAudit.lean`, `results/unified_defects_ledger.json`, `site/assets/defects_ledger.json`, `docs/{,en/}legal-mapping.md`, `docs/{,en/}STATUS.md`, `README*.md`, `site/{,en/}index.html`, `site/{,en/}docs/dashboard.html`, `site/{,en/}defects/index.html`, and `site/{,en/}research/phase-3.html`—never touching Lean proof code or frozen Phase-1/2 archive pages), and writes back to `main` with `[skip ci]` loop protection. If branch protection blocks direct push, it falls back cleanly to a single rolling sync PR (`bot/sync-status`) and uploads the backup patch artifact. When `ORG_PAGES_DISPATCH_TOKEN` is configured, it dispatches `Publish community website` on `lean-cn-law/lean-cn-law.github.io`; otherwise the org site's 30-minute schedule publishes automatically.
   - On milestone deliveries, public errata, or research releases, refresh [`STATUS.md`](STATUS.md) and its [Chinese edition](../STATUS.md): pin the verified `main` commit, verify counts against its corpus manifest, skeleton audit, and `AxiomAudit.lean`, link active Issues/PRs, and check off completed roadmap items.
   - Group release deliverables in GitHub Milestones and tag verified commits semantically (`v0.x.0` for new domains/capabilities, `v0.x.y` for errata fixes); human maintainers decide the initial formal tag and compatibility commitment.

---

### Reviewing citation evidence gaps by date

Run this command from the repository root to inspect article- and paragraph-level citations in Article 6(1) of the Labor Contract Law Implementation Regulations with a verbatim source location and a target found in at least one corpus edition. The query skips citation groups with item or subitem qualifiers. Separate article- and paragraph-level citations in the same paragraph remain eligible. Use the source edition ID from the corpus manifest and `--suffix` for an inserted article.

```sh
python scripts/citation_evidence_gaps.py --source labor_contract_law_impl --article 6 --paragraph 1 --as-of 2013-07-01
```

The review starts at the source edition's effective date and traces the citation through recorded events to the query date. Each window includes its start date and excludes its end date. In this example, querying `2013-06-30` returns an empty `gaps` array because Article 82 of the 2007 edition is still within its recorded window. On `2013-07-01`, the amendment takes effect with recorded mappings for Articles 57, 63, 66, and 92. Both copies of Article 82 can be located, but the result calls for checking their correspondence across editions. Its code is `target_edition_unresolved` and `missing` is `provision_mapping`. The output also includes the gap for the same paragraph's citation to Article 47. [Source text](../../corpus/labor_contract_law_impl.md#L23) · [Legislative events](../../corpus/edition_events.json)

If only an older edition retains the cited article number, the query checks that location and its recorded amendment mapping. When the wording includes a judicial interpretation number in the parser's supported format, such as `（法释〔2020〕26号）`, the query looks for an exact match in the manifest. A number without a unique match is reported for review.

- `target_edition_unresolved` calls for evidence of the starting edition, the cited provision in that edition, or the provision mapping. Use `missing`, `parsed_target`, `editions`, and `events` to locate existing records and see what is missing. The `trace` lists the positions and edition windows reached through amendment mappings in order. When the path crosses instruments, `events` includes the events for those editions.
- `date_evidence_missing` identifies a historical edition and position whose edition end date is unrecorded. See `endpoint`, `position`, and `effective_date`. A current edition uses its recorded start and any explicit end. Ordinary provisions need no local repeal entry.

On success, standard output contains a UTF-8 JSON object with the review date, the source position pinned by SHA-256, and the `gaps` array. Each gap includes the Chinese status `status_zh` (待查, needs review), an English `reason`, and a Chinese `reason_zh`. Scripts can use `code` and `missing` to identify the gap. Invalid dates, missing source positions, and invalid corpus data produce a message on standard error and exit status 2. The command runs offline. Use `--root` to point it at a test corpus. An empty array indicates no reported gaps within the scope of the query. The positions and editions guide review, while legal effect and temporal application to a case require the official text and transitional rules.

## 5. Automated Contributor Wall & Scalable Tooling Governance

1. **Equal recognition**
   - [Contributor sync](../../scripts/sync_contributors.py) includes identifiable main and PR commit authors, co-authors and committers, even for unmerged PRs. Issues, PRs, formal reviews, commit comments, conversation and inline comments, Discussion posts, comments and replies all count. Public Project #1 card creators and draft authors count too. Assignment alone does not identify a contributor.
   - A live refresh uses GitHub authentication and reads only public board data anonymously. On a board outage, keep previous credits and retry on the next refresh. A push to main or the daily run catches events without a direct trigger. Offline `--check` verifies the two README tables against [contributors.json](../../site/assets/contributors.json).
   - The site footer uses the same list. Each account appears once in alphabetical order, excluding bots and explicit exclusions. Test with `python -m unittest discover -s scripts/tests -p test_sync_contributors.py`.
2. **Live Metrics & Issue Closure**:
   - Phase-2 research report counts in `scripts/build_site.py` are computed dynamically via `compute_repo_metrics()` from `reports/skeleton_audit.json` and `CnLaw/AxiomAudit.lean`. When adding new formal modules, update the module narrative, homepage card summary, and [`docs/en/audit-log.md`](audit-log.md).
   - Before closing an associated Issue, verify that all promised articles and theorems are landed on `main`, and post a concise thank-you summary in the Issue thread.

---

## 6. Domain Lead vs. Maintainer Roles, High-Signal Triage, RSI Governance & Editorial Standards

1. **Distinguish Domain Leads from Maintainers**
   - **Domain / Statute Lead**: Owns departmental planning, coherent chapter/topic breakdown, active dispatching on [Project #1](https://github.com/orgs/lean-cn-law/projects/1) (`Assignees`, `Department`, `Track`, `Skill Track`), progress follow-up, monthly rotation handoff, and synthesizing top community-screened findings into a **zero-code 1–2 page written briefing for senior legal advisors** via [`.agents/skills/lean-cn-law-domain-lead/SKILL.md`](../../.agents/skills/lean-cn-law-domain-lead/SKILL.md). Requires neither Lean 4 coding skill nor merge permissions.
   - **Maintainer**: Executes independent read-only 3-track PR audits ([`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../../.agents/skills/lean-cn-law-pr-review/SKILL.md)), reviews and approves external fork CI runs, and oversees merges and releases.
   - **Domain-matched routing & anti-flood `CODEOWNERS`**: [`.github/CODEOWNERS`](../../.github/CODEOWNERS) must never carry a `*` wildcard or attach Owners to routine semantic/doc paths (preventing review-notification floods). Owners remain solely on core constitutional and governance files (`AGENTS.md`, `GOVERNANCE.md`, `LICENSE`, `docs/decisions.md`, `docs/{,en/}ROADMAP.md`, `.github/`), while the 8 legal-department subtrees route only to opted-in departmental maintainers. Substantive doctrinal disputes route exclusively to legally trained maintainers and domain scholars; clean engineering and officially corroborated PRs passing 3-track audit may be merged directly by engineering maintainers.

2. **High-Signal Triage Discipline**
   - `.github/workflows/triage-and-label.yml` (using built-in `GITHUB_TOKEN` only, never checking out untrusted fork code) automatically applies `dept:*` and specialty track labels (`track:lean-engineering`, `track:legal-review`, `track:cross-disciplinary`) from Issue Form department selections and PR file paths.
   - Protect scarce human attention with strict label discipline:
     - **`needs-owner-decision`**: Reserved strictly for strategic direction, public defect reclassifications, stable interface/compatibility commitments, or release decisions requiring Owner sign-off.
     - **`needs-legal-review`**: Marks contested doctrinal issues and candidate defects requiring legal-domain judgment.
     - **`good-first-review`**: Highlights self-contained review items suited for newcomers.

3. **Recursive Self-Improvement (RSI) Governance Cycle**
   - Follow the [governance skill](../../.agents/skills/lean-cn-law-governance-rsi/SKILL.md). Start with `python scripts/repo_rsi_digest.py --hours 168 --json-out build/first.json`. Next cycle use `--baseline build/first.json --json-out build/second.json` with the same command and window. Keep dated files locally. Only raw input snapshots belong in `--input-json`.
   - Check new, shared and departed IDs against actual threads and commits. Leaving a queue may mean relabeling or a return to draft. Use `python scripts/contribution_brief.py --live` and `python scripts/review_ledger.py --pending` to follow up on public feedback.
   - Fix a recurring bottleneck, replay a previous case and a new one, and leave results and next checks on the original PR or card. Ask for up to three decisions only when needed. Record confirmed decisions in [the decision log](../decisions.md).

4. **Public Report & Editorial Visual Restraint**:
   - **Book-editorial restraint**: Follow the portal's `Noto Serif SC` + `Cormorant Garamond` aesthetic; avoid AIGC-style promo stat cards, never bake titles inside SVG graphics (place titles in `<figcaption>`), and avoid dense fine-print explanatory manuals inside figures or prose (match [`site/figures/labor-severance-cliff.svg`](../../site/figures/labor-severance-cliff.svg)).
   - **Accessible, confident narrative**: Public reports serve general readers with no codebase context—explain background clearly, avoid internal code jargon and strained analogies, showcase only Lean-4-proved solid conclusions, and omit repetitive defensive boilerplate.

## Legal review ledger

For a forwarded note, confirm the exact publishable wording and attribution with the reviewer. Return the public link and eventual outcome. Retain private messages and machine notes outside the ledger. Follow the [review rules](../review/README.md) for an independent decision. For suspected false positives, trace the shared assumption, replay the original and a valid case, and report all affected IDs, unchanged controls and outstanding objections.

Use the [ledger](../../reports/national_300_semantic_audit/review-ledger.md) to look up a candidate, its model and comments. Run `python scripts/review_ledger.py --pending` with GitHub access to list unlinked comments on #442–449. Verify the cited department and candidate ID before recording a link and a brief paraphrase in `results/national_300_semantic_audit/review_events.jsonl`. Keep earlier events. Use `claim`, `opinion`, `objection`, `revision` or `decision`. The last two require a reviewed PR reference. Include the changed premise and disposition in the note. A link to a claim or proof alone leaves the legal classification open. Regenerate with `python scripts/review_ledger.py`, then run it with `--check`.

The review queue in `python scripts/repo_rsi_digest.py --hours 168` distinguishes stale approvals, conflicts and unknown states. Check the latest commit, threads and CI. Triage uses trusted main code after CI requests and periodically checks for missing track labels. Use `--triage-item NUMBER --dry-run` to preview.
