# Contributing to LEAN-CHINA-LAW

We warmly welcome legal scholars, lawmakers, judges, practicing lawyers, law students, tax and HR practitioners, Lean 4 and software engineers, and public readers. Every contribution counts equally on the [contributor wall](README_EN.md#contributors)—a single comment, Discussion reply, public task card, commit, or code review from your GitHub account qualifies (deduplicated alphabetically by handle; see [sync rules](docs/en/maintainer-playbook.md)). After completing a substantive contribution, you may also email [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com) to request an official electronic certificate (please include your contribution link or GitHub handle and **specify the exact name you want printed on the certificate**—real name, bilingual name, or handle). If you have not starred the repository yet, consider starring [`lean-cn-law/lean-cn-law`](https://github.com/lean-cn-law/lean-cn-law) and joining the [community WeChat group](https://lean-cn-law.com/wechat/) or [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions) to stay connected.

---

## 1. Reviewing provisions and sharing leads

**No coding experience or GitHub account is required.** Doctrinal judgment and practical adjudication insight are what formalizing statutory law needs most: [find a question](https://lean-cn-law.com/en/review.html) in your practice area, note one missed exception or fact pattern that changes the outcome, choose “Copy for a collaborator,” and send it to the person who invited you or the [community mailbox](mailto:hello@lean-cn-law.com). You decide what may be published and how to be credited. If you already use a legal AI, MCP server, or knowledge base, your assistant can [prepare a batch](docs/en/developer-guide.md) for your review.

You can also dictate a prompt to your assistant: “I work on employment disputes. Show me one case, the relevant provision, and one point for my judgment; then read back how my answer changes the outcome.” A collaborator can relay your approved summary and send back the public link and outcome (private exchanges do not automatically appear on the GitHub wall).

You can ask your agent to [claim a case research task](docs/en/review/practice.md) and collect evidence for independent review.

### Submit a legal review

Community legal review is **completely equal, with zero artificial rank tiers or titles**—every comment is evaluated strictly on statutory authority and doctrinal reasoning. All deduplicated findings and leads flow through the online [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) (live breakdown on the [**Progress Dashboard**](https://lean-cn-law.com/en/docs/dashboard.html)), grouped by review status:

- **Revisit reviewed findings**: Inspect [`docs/en/findings-for-public.md`](docs/en/findings-for-public.md) and [`docs/en/amendment-proposals.md`](docs/en/amendment-proposals.md) for overlooked judicial interpretations, departmental rules, or Guiding Cases.
- **Check machine-screened candidates**: Filter directly in the interactive [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) by legal department and Lean 4 proof status, or open the durable [**`legal-review` Queue**](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Alegal-review) and [**`needs-legal-review` Queue**](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Aneeds-legal-review) (backed by the 8-department [300-Statute Semantic Screening Dossiers](reports/national_300_semantic_audit/README.md) and [National Numeric & Boundary Audit Report](reports/national_300_z3_audit.md)).

One observation on any of these questions helps.
1. **Statutory & regulatory context**: Has an active judicial interpretation, administrative regulation, ministerial rule, registration specification, or Guiding Case already resolved or clarified this edge case?
2. **Three-way classification**: Is the issue a genuine **legislative drafting defect** (such as a penalty inversion, arithmetic cliff, or procedural deadlock), an **interpretive gap** needing judicial or administrative clarification, or **intentional legislative discretion** left for case-by-case judgment?
3. **Drafting quality**: If a candidate amendment is proposed, does it align with PRC legislative drafting norms and avoid unintended side effects?

If the model missed a condition, reply in the original thread with the premise, your evidence and how it changes the outcome. Include the question ID or link to help others [follow the review](https://lean-cn-law.com/en/review.html).

### Contributing with an AI assistant

Paste the three sentences below into any AI assistant that can read the repository (such as **Claude Code, Codex, Cursor, Antigravity, OpenCode, WorkBuddy, Qianwen, DeepSeek, or Doubao**). **No coding or legal background is required**; if you already have a focus, simply add a line such as “I practice employment law and can answer one question” or “I want to follow up on a community discussion”:

<!-- copy-line-prompt -->
```text
Read AGENTS.md and .agents/skills/lean-cn-law-start/SKILL.md on the latest main of https://github.com/lean-cn-law/lean-cn-law.
Check the roadmap and community work for overlap, then complete and verify one substantive contribution, using the available evidence even if access is partial.
Ask when you need my judgment and confirm before publishing on my behalf.
```

The [official Agent Skills suite](.agents/skills/README.md) adapts automatically to your goal: a coding agent checks for overlap, implements a thematic batch, and runs verification, while browser-only contributors can [try three questions](https://lean-cn-law.com/en/pilot.html) or [review an issue](https://lean-cn-law.com/en/review.html) and flag a condition that changes the outcome (notes stay local until shared through the question’s feedback link).

Interested in an active [Discussion](https://github.com/lean-cn-law/lean-cn-law/discussions)? Paste its link, and your assistant will check replies, [project cards](https://github.com/orgs/lean-cn-law/projects/1), and related PRs, identify missing evidence, and draft a reproducible check or reply—no department lead commitment required.

### Quick Web Forms for Leads & Proposals

- **Report a suspected statutory defect or calculation cliff**: Open the [Statutory Defect Lead Form](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=defect_lead.yml) with the **verbatim text + concrete trigger scenario + practical impact + suggested fix** (always anonymize real cases).
- **Review existing findings for statutory fidelity**: Inspect [`docs/en/findings-for-public.md`](docs/en/findings-for-public.md) and [`docs/en/amendment-proposals.md`](docs/en/amendment-proposals.md) and submit feedback via the [Doctrinal Review Form](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal_review.yml).
- **Propose a statute or cross-province track**: Open the [Statute / Topic Track Form](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=statute_track.yml) for a full statute, chapter, or multi-province comparison track.

---

## 2. Community Collaboration Rules (Applies to All Contributors)

To scale concurrent contributions cleanly without merge-conflict churn or licensing risk, all contributors follow five timeless rules (codified in [`AGENTS.md`](AGENTS.md) and [`GOVERNANCE.md`](GOVERNANCE.md)):

1. **Use Discussions for Ideas & Projects for Claiming (No 1-Article Claim Issues)**
   - Use [**GitHub Discussions**](https://github.com/lean-cn-law/lean-cn-law/discussions) for architecture proposals, modeling conventions, and doctrinal debates.
   - Use the [**GitHub Projects Board**](https://github.com/orgs/lean-cn-law/projects/1) to claim work and track reviews—**do not open single-article claim Issues**, which bury real defect leads and legal-review queues.
   - **Command-line claiming & PR sync (GitHub Projects CLI)**: Ensure `gh auth refresh -h github.com -s project`, check for duplicates with `gh project item-list 1 --owner lean-cn-law --limit 1000 --format json`, and reuse existing cards first. If none exist, create a board draft via `addProjectV2DraftIssue` (without opening a repo Issue), set `Track`/`Skill Track`/`Department`/`Status`, and update the draft title/body after opening your PR (marking a PR `Ready for review` neither converts a Draft card nor fills the native Linked PR column). See “GitHub Projects CLI” in the [developer guide](docs/en/developer-guide.md) for full step-by-step commands.
   - Check auto-synced live counts in [`docs/en/STATUS.md`](docs/en/STATUS.md) and claimable tracks in [`docs/en/ROADMAP.md`](docs/en/ROADMAP.md).
2. **Batch Related Provisions into One Thematic PR (or Stacked PRs)**
   - Group related provisions from the same statute, chapter, or topic into **one focused thematic PR** or a clean **Stacked PR** chain.
   - Avoid opening fragmented single-article PRs except when proving an independent statutory defect or fixing a targeted bug.
3. **Zero-Conflict Topic PR Isolation (Never Hand-Edit Global Generated Files)**
   - Topic PRs add their own `CnLaw/Semantics/<Dept>/...` modules, sharded bilingual mappings (`docs/mapping/<dept>/` and `docs/en/mapping/<dept>/`), and optional standalone topic notes (`docs/topics/<dept>/` and `docs/en/topics/<dept>/`).
   - **Never hand-edit global auto-generated hotspots** in topic PRs: `CnLaw.lean`, `CnLaw/AxiomAudit.lean`, `results/unified_defects_ledger.json`, `site/assets/defects_ledger.json`, `docs/{,en/}legal-mapping.md`, `docs/{,en/}STATUS.md`, `README*.md` auto-synced blocks, `site/{,en/}index.html`, `site/{,en/}docs/dashboard.html`, `site/{,en/}defects/index.html`, or `site/{,en/}research/phase-3.html`. Post-merge automation refreshes them centrally.
4. **Strict Copyright & DMCA Firewall**
   - `corpus/` MUST strictly contain public-domain official PRC statutes, administrative regulations, judicial interpretations, and official decisions qualifying under Article 5(1) of the PRC Copyright Law (see [`NOTICE`](NOTICE)).
   - **Never commit copyrighted monographs, textbooks, commercial commentary series (such as publisher-copyrighted *Understanding and Application* / 《理解与适用》 editions), or scraped proprietary databases.** Keep lawful offline references strictly in gitignored `local_refs/`, committing only original Lean 4 models, original doctrinal analysis, and public-domain official citations.
5. **Separate Engineering PRs from Illustrated Public Reports & Frozen Archives**
   - Keep illustrated public reports (`site/public/`) out of engineering/formalization PRs, and never modify the frozen Phase-1/Phase-2 research or public report archive HTML files.

### National law topics and evidence registration

Each law counts once. Extending an existing model to cover exceptions, interactions with other laws or corrections is as valuable as modeling a new law. Find a partner in the [community discussion](https://github.com/lean-cn-law/lean-cn-law/discussions/1735).

1. **Pick a question.** Run `python scripts/semantic_coverage.py --uncovered --department Economic` to list economic laws without a registered topic. Omit the department filter for the national list. Check the source, [open PRs](https://github.com/lean-cn-law/lean-cn-law/pulls) and [Project #1](https://github.com/orgs/lean-cn-law/projects/1) for existing work. Register earlier results where appropriate. Share one `Statute Batch` card per chapter or topic, with a scenario, relevant articles, roles and acceptance criteria.
2. **Work together.** Legal reviewers can comment directly on the linked PR with the edition, conditions, exceptions and a fact that would change the outcome. Modelers record these in the bilingual mapping, prove general properties of the executable rules and check [boundary outcomes](https://github.com/lean-cn-law/lean-cn-law/discussions/1739) derived independently from the source.
3. **Register and review.** Add a JSON array in `data/semantic_coverage/<topic>.json`. Each record uses `law_id`, `article` (a string), `module` and `theorem` to identify a national provision, the fully qualified module and its public theorem. Run `python scripts/semantic_coverage.py` locally. The PR's CI summary separates first registrations from additional article numbers in existing laws. Review each legal effect and proof. Text imports, numbering checks and renamed instances of a generic theorem alone do not qualify. After merge, record the PR link and outstanding questions on the original card.

---

## 3. Direct Lean 4 / Python Development & Verification Standards

1. **Statutory Fidelity & Formalization Quality**
   - **Verbatim grounding**: Quote only verified statutory text matching `corpus/` and official PRC databases.
   - **Cross-norm verification**: For any new finding, cite the applicable judicial interpretations, administrative regulations, departmental rules, and registration specifications checked; identify what is resolved, partially addressed, or left open (or record the source searched and date if none apply).
   - **Exact arithmetic**: Represent currency in integer fen (`Nat`) and shares/ratios with positive-denominator rationals—never floating-point arithmetic.
   - **Defensive guards, three-valued specs & universal proofs**: Reject invalid inputs fail-closed for `Option`-returning rules and prove universal theorems for both `none` branches and exact boundary cases (zero, 1-fen, and threshold edges). For `FactStatus`, prove the relevant distinctions throughout the applicable domain when negation and uncertainty lead to different actions or when a boundary requires a separate proof. If the sole claim is to select established cases and no other distinction or proof is required, an iff for `.established` suffices. Prove the promised properties of each output component or prove equality of the entire result. See the [author modeling and proof checklist](.agents/skills/lean-cn-law-formalize/proof-and-modeling-checklist.md).
   - **The No-Hiding Rule**: When positively formalizing a statute, never silently patch around a boundary gap, cliff, penalty inversion, deadlock, cross-law clash, or multi-interpretation ambiguity by adding unstated preconditions. Model the conflict faithfully (using `CnLaw/Kernel/Interpretation.lean` for competing doctrinal readings), prove the counterexample or divergence theorem, and register it into the defect review queue.
   - **Legal Term Relativity**: Identical Chinese legal terms (e.g., 善意, 占有, 亲属, 重大损失) can carry distinct doctrinal meanings across statutes or departments. Scope definitions to their statute/article namespace rather than merging unrelated terms into one conflated global type unless expressly cross-referenced by law.
   - **Pure kernel proofs**: Zero `sorry`, `admit`, `native_decide`, custom `axiom` declarations, or module-level `set_option maxRecDepth`.
2. **Automated Generation & Local Checks (UTF-8 No-BOM, LF Line Endings)**
   - Install the pinned Lean toolchain (`v4.36.0` in [`lean-toolchain`](lean-toolchain)) and Python 3.10+. Install the boundary solver with `python -m pip install -r scripts/search-requirements.txt`.
   - Update `CnLaw/Generated/`, `reports/`, `results/`, and generated site HTML pages only via scripts. If you edit site-rendered doc pages (`ROADMAP.md`, `CONTRIBUTING_EN.md`, `developer-guide.md`, `maintainer-playbook.md`, `audit-log.md`), run `python scripts/build_site.py --exclude-phase3` to refresh their HTML pages.
   - If CI reports out-of-date generated files, download `generated-files-patch` from the run summary, apply `generated-files.patch` with `git apply`, and commit.
   - On a topic branch, run full verification and the unified author preflight from the repository root in **two stages**—before committing and after committing changes to local `HEAD` before marking the PR `Ready for review` (replace `<base-ref>` with the local commit or ref you want to compare against):
     ```sh
     # 1) Before committing (or after editing the working tree): run full local verification
     python scripts/verify_all.py --base "<base-ref>"
     # 2) After committing changes to local HEAD and before marking Ready: run unified author preflight
     #    (runs mapping scope binding check, semantics conformance gate, NormVerify read-only checks,
     #     static pitfall lint, readability guard, and targeted mutation testing)
     python scripts/preflight_pr.py --base "<base-ref>"
     # Or run the incremental gates individually (inspects committed base..HEAD changes; re-run after amend/push):
     python scripts/check_semantics_conformance.py --base "<base-ref>"
     python scripts/theorem_map_build.py --check-topic --base "<base-ref>"
     ```
     The author preflight reserves 9 of the default 24 slots per semantic module for changes from undetermined to negated. It rotates the other slots across operators and definitions. Either pool can fill unused slots. To reproduce the selection, run `python scripts/semantic_mutation_check.py --file <path> --author-priority --check-downstream`. For a survivor, look for a reachable input that changes a public output and rule out equivalent or unreachable edits.

     Preflight also aligns affected bilingual mapping rows by unique provision or theorem keys and flags explicit differences in outcomes, connectives, obligations and numerical bounds. The `mapping_semantics` check is advisory. Compare both texts against the source and model even when rows cannot be paired, have no common signal or trigger no warning.

     For verification on `main` without a comparison base, run `python scripts/verify_all.py --no-base` and `python scripts/sync_registry.py --check-semantics-imports` (`check_semantics_conformance.py` is an incremental diff gate and does not accept `--no-base`; use `--inventory` for a repository-wide inventory).
   - Place new judgment calibration proofs inside the owning `CnLaw/Semantics/`, `CnLaw/Examples/`, or `CnLawNormVerify/` module. Legacy `scripts/judgments/*.lean` files remain for existing regression coverage on a deletion-only migration basis (CI blocks new or rewritten `.lean` files under `scripts/`; see [`scripts/README.md`](scripts/README.md)). To re-run an existing legacy replay, run `lake build` followed by `lake env lean --run scripts/judgments/<filename>.lean`.
3. **Independent Audit & Documentation Map**
   - Once ready, one independent non-author reviewer audits the diff progressively following [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](.agents/skills/lean-cn-law-pr-review/SKILL.md) (mandatory Intent/System/Safety core plus only the tracks actually touched by the diff and High-Impact rules where applicable) and records `VERDICT: CONVERGED`; maintainers inspect the full external fork diff before approving CI.
   - Key manuals: [`AGENTS.md`](AGENTS.md) · [`GOVERNANCE.md`](GOVERNANCE.md) · [`docs/en/developer-guide.md`](docs/en/developer-guide.md) · [`docs/en/maintainer-playbook.md`](docs/en/maintainer-playbook.md) · [`docs/en/STATUS.md`](docs/en/STATUS.md) · [`docs/decisions.md`](docs/decisions.md) · [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md).

### Build the Pilot Modules by Legal Department

Run any of the following Lake targets from the repository root (matching [`lakefile.toml`](lakefile.toml); each builds `CnLaw.Kernel.Basic` independently):

| Command | Pilot module |
|---|---|
| `lake build CnLawSocialLaw` | `CnLaw.Generated.Social.LaborContractLaw` (Labor Contract Law) |
| `lake build CnLawCivilCommercialLaw` | `CnLaw.Generated.CivilCommercial.CivilCodeContracts` (Civil Code, Book on Contracts) |
| `lake build CnLawCriminalLaw` | `CnLaw.Generated.Criminal.CriminalLawGeneral` (Criminal Law, General Provisions) |
| `lake build CnLawEconomicLaw` | `CnLaw.Generated.Economic.IncomeTaxLaw` (Individual Income Tax Law) |

Run the isolated department build check used by CI:

```sh
python scripts/check_department_builds.py
```

Complete full local verification before committing, then run the incremental semantics conformance gate after committing changes to local `HEAD` and before requesting review.

---

## 4. After Your Contribution: Star the Repo, Join the Community & Grow With Us

Every doctrinal review, discussion reply, or pull request moves this public-interest infrastructure forward. After contributing, we invite you to stay involved:

1. **Star the repository (if you haven't yet)**: If you have not yet starred [`lean-cn-law/lean-cn-law`](https://github.com/lean-cn-law/lean-cn-law), clicking ★ at the top right of the repository page helps more legal scholars, practitioners, lawmakers, and engineers discover and join this open-source effort.
2. **Join the community and keep the conversation going**: Join the **Lean CN Law Community WeChat Group** via the live portal at [`https://lean-cn-law.com/wechat/`](https://lean-cn-law.com/wechat/), and drop into [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions) anytime to share doctrinal observations, engineering ideas, or dissenting views—every participant helps shape where this project goes next.
3. **Claim an electronic certificate & step into deeper stewardship**: Email [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com) with your contribution link or GitHub handle and your preferred display name to receive an official electronic certificate. When you want to help guide the project further, try reviewing Ready PRs with [`lean-cn-law-pr-review`](.agents/skills/lean-cn-law-pr-review/SKILL.md) to grow into a **Maintainer** (see the [Maintainer Playbook](docs/en/maintainer-playbook.md) for active stewardship guidance), or raise your hand in [Discussion #1735](https://github.com/lean-cn-law/lean-cn-law/discussions/1735) / email [`join@lean-cn-law.com`](mailto:join@lean-cn-law.com) to coordinate a statute, legal department, engineering subsystem, or community track.
