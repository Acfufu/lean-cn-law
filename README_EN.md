<p><img src="site/assets/logo.svg" height="40" alt="LEAN-CHINA-LAW — 谕示裁定枢机"></p>

# Formal Verification and Legislative Analysis of PRC Law

[**Online Portal (EN)**](https://lean-cn-law.com/en/) | [**Progress Dashboard**](https://lean-cn-law.com/en/docs/dashboard.html) | [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) | [**About Lean**](https://lean-cn-law.com/en/docs/about-lean.html) | [**Public Reports**](https://lean-cn-law.com/en/public/index.html) | [**Research Reports**](https://lean-cn-law.com/en/research/index.html) | [**Roadmap**](https://lean-cn-law.com/en/docs/roadmap.html) | [**简体中文**](README.md)

[![CI](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law/ci.yml?branch=main&label=CI)](https://github.com/lean-cn-law/lean-cn-law/actions/workflows/ci.yml)
[![Pages](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law.github.io/pages.yml?branch=main&label=Pages)](https://lean-cn-law.com/en/)
[![Lean 4.36.0](https://img.shields.io/badge/Lean-4.36.0-181830.svg)](lean-toolchain)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-1854C0.svg)](LICENSE)
[![Awesome Formal Law: #1 CN](https://img.shields.io/badge/awesome--formal--law-Listed_%231_CN-2e7d32.svg)](https://github.com/lexifina/awesome-formal-law)
[![GitHub Stars](https://img.shields.io/github/stars/lean-cn-law/lean-cn-law?style=flat&color=f59e0b)](https://github.com/lean-cn-law/lean-cn-law/stargazers)

LEAN-CHINA-LAW is **China's first open-source initiative to formalize statutory law in Lean 4 with machine-checked verification**, progressively building executable logical and mathematical models across PRC statutes, administrative regulations, and judicial interpretations to uncover hidden arithmetic cliffs, textual blind spots, and unintended traps, and to test legislative amendments before they take effect.

Following the completed Phase-1 pilot (`v0.1`) and Stage II (`v0.2`: all 1,260 articles of the *Civil Code* plus commercial and criminal pillars), Stage III is now running system-wide diagnostics across all 300 active PRC national statutes alongside four deep formalization tracks—ranked #1 in China on [`lexifina/awesome-formal-law`](https://github.com/lexifina/awesome-formal-law):

<!-- status-summary:start -->
| Public Question | Progress | Live Verified Ledger (Auto-Synced on Merge) |
|---|---|---|
| **300 National Laws: Baseline Formalization** | `██████████` **100%** | All **300 / 300** active national laws completed baseline formalization and full-network sweeps (**23,256** substantive articles, **48,546** verbatim-verified rules across static, dual-model semantic, and Z3 audits), plus a static audit baseline across **584** active State Council administrative regulations |
| **Article-by-Article Deep Formalization (Lean 4)** | `█░░░░░░░░░` **5.3%** (national laws) | Covering all **8 legal departments**: **106** laws & regulations, **4,973** articles, and **11,126** verified rule logic checks (**16 / 300** national laws, **36** judicial interpretations, **16** administrative regulations, and **38** departmental & local rules) |
| **Defect Discovery & Human Legal Review** | `█░░░░░░░░░` **2.9%** | **16** confirmed by human review · **534** machine-screened candidates awaiting human legal review (**333** backed by Lean 4 mathematical proofs) — [**Progress Dashboard**](https://lean-cn-law.com/en/docs/dashboard.html) · [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) |
<!-- status-summary:end -->

Inspect the full 8-department coverage matrix on the [Progress Dashboard](https://lean-cn-law.com/en/docs/dashboard.html) or filter and review individual entries directly in the [Defect Review Center](https://lean-cn-law.com/en/defects/index.html); explore upcoming tracks in the [Evolution Roadmap](docs/en/ROADMAP.md) or browse the [Online Portal](https://lean-cn-law.com/en/).

---

## 1. What Is Lean & Legal Formalization—and Why Now?

- **What Lean 4 Is**: Lean 4 is an **interactive theorem prover** at the frontier of mathematics and verification—vividly demonstrated in late 2026 when mathematician Levent Alpöge and Claude produced a ~17-million-line Lean 4 formal proof of the **Riemann Hypothesis and Generalized Riemann Hypothesis** independently machine-verified within days, before pushing AI-assisted formalization toward the **abc conjecture** (with formal statements released ahead of full proof verification). Unlike conventional testing (which only checks samples) or standalone LLMs (which remain prone to hallucination), Lean's incorruptible kernel proves properties across **infinitely many inputs**—or pinpoints exact counterexamples hiding at a 1 RMB boundary.
- **Legal Formalization with Jurisprudential Restraint**: We translate rigid statutory mechanics (formulas, caps, tax schedules, succession tiers, cross-references) into unambiguous Lean types and functions, while explicitly flagging **open-textured clauses** (such as "serious circumstances" or "reasonable period") as human-discretion preserves—never usurping judicial equity.
- **Four-Layer Zero-Trust Architecture**: (1) **Verbatim Corpus & SHA-256 Anchoring** pinned to official PRC repositories; (2) **Baseline Formalization & Normative Skeleton Layer** verifying contiguous numbering and live internal cross-references, scaled to deterministic diagnostics and verbatim rule compilation across all 300 active national statutes; (3) **Article-by-Article Deep Formalization & Multi-Interpretation Layer** replacing floating-point math with exact integer cents/months and exact fractions, while separating competing doctrinal readings and statutory authority levels in our [multi-interpretation](CnLaw/Kernel/Interpretation.lean) and [normative-authority](CnLaw/Kernel/InterpretiveAuthority.lean) kernels to prove logical divergences, positive invariants, and pre-enactment amendment patches; and (4) **Pure-Kernel Axiom Audit** under pure Lean 4.36.0 with zero external math-library dependencies, zero unproven placeholders, and automated standard-axiom verification across every public proof in the repository.
- **Why Now (LLMs × Lean 4)**: Large language models finally break the centuries-old manual cost barrier of formalizing national codes, while Lean 4's kernel eliminates AI hallucination with mathematical certainty—unlocking **Legislative Pre-Flight Verification** and a **deterministic backbone for trustworthy Legal AI**. Read the full interactive guide: [**What Is Lean: Principles, Architecture & Vision**](https://lean-cn-law.com/en/docs/about-lean.html).

---

## 2. What Can This Project Do?

In plain terms, we translate the rigid rules of active PRC statutes into machine-checkable logic so a theorem prover can do four things:

- **Health-check the statute book & uncover hidden traps (Near-Term Flagship Output)**: Automatically verify article numbering, catch stale cross-references and hierarchy conflicts, and check eligibility rules, payment priorities, voting thresholds, and tax or severance formulas across all possible inputs to expose procedural deadlocks, missing branches, and "earn 1 RMB more, lose hundreds of thousands" cliffs.
- **Test draft amendments before they take effect (Legislative Pre-Flight)**: Mathematically verify whether a proposed statutory amendment or judicial interpretation truly eliminates a defect without breaking settled cases.
- **Build a zero-hallucination deterministic rule kernel for Legal AI (Mid-Term Public Foundation)**: Keep machine-checkable hard rules cleanly separate from human judicial discretion, giving future Legal AI a verifiable rule backbone that never miscalculates, drops statutory provisos, or invents citations.
- **Power a separate derivative ecosystem of lawyer & public tools (Stage IV Sub-Repos)**: Practical practitioner and citizen tools—such as MCP servers, workflow skills, and interactive calculators—are incubated in separate derivative repositories under the `lean-cn-law` organization (e.g., `lean-cn-law/legal-mcp`) consuming this verified kernel, keeping the main repository strictly pure and research-grade.

### A Real Example: Unsecured Creditors Unanimously Vote "No," Yet a Bankruptcy Resolution Passes at "150%"

Two provisions in China's active 2006 *Enterprise Bankruptcy Law* each look straightforward on their own ([Official text in corpus](corpus/enterprise_bankruptcy_law.md#L305)):

- **Article 59(3)**: Creditors holding security over specific debtor property are excluded from voting **only** on settlement agreements and estate-distribution plans—on all other general matters (such as property realization or management plans), they **retain full voting rights**.
- **Article 64(1)**: A creditors' meeting resolution passes by a headcount majority of voting creditors present whose represented claims account for **at least one half of total unsecured claims**.

Put the two articles together and a sharp **cross-provision logical mismatch** emerges: **the numerator includes voting secured creditors, while the denominator counts only unsecured claims.**

Suppose all five eligible creditors attend a vote on a property realization plan: three secured creditors (RMB 5 million each, RMB 15 million total) vote **yes**, and two unsecured creditors (RMB 6 million and RMB 4 million, RMB 10 million total) unanimously vote **no**. Two textually plausible readings produce opposite outcomes on the exact same ballot:

- **Reading A (count all affirmative voters in the numerator)**: Headcount is 3/5 (> 50%), and affirmative claims are 15M ÷ 10M = **150% ≥ 50%**, so the resolution **passes**—with zero unsecured creditor support and a ratio absurdly exceeding 100%.
- **Reading B (restrict the numerator to unsecured claims)**: The numerator drops to 0 and the resolution **fails**—stripping secured creditors of all claim-amount weight even though Article 59(3) grants them voting rights.

Using Lean 4, we not only proved this divergence under the active 2006 Act, but also **pre-flight tested Article 81 of the NPC Standing Committee's August 2026 Second-Reading Revision Draft** ([Active statute proofs](CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean#L390) · [2026 Draft verification](CnLaw/Semantics/CivilCommercial/Bankruptcy/Draft20260828.lean#L36)):

- **Exact logical divergence**: Proved that the two readings inevitably produce opposite outcomes on the exact same ballot.
- **Draft fix verified with zero regression**: Draft Article 81 aligns the denominator with total claims eligible to vote on that motion; Lean 4 proves the approval ratio can never exceed 100% and agrees identically with both readings of the 2006 Act whenever no secured creditors vote.
- **New draft boundary uncovered in advance**: Lean 4 also surfaces a sharp boundary in the 2026 draft—adding one absent creditor holding RMB 10 million flips the outcome depending on whether that absent creditor is eligible to vote on the motion.

For more machine-verified findings and draft proposals, see the [Phase-2 Research Report](https://lean-cn-law.com/en/research/phase-2.html).

---

## 3. Reading Guide (From Foundations to Full Proofs)

- **Online Portal (Bilingual EN / ZH)**: [**https://lean-cn-law.com/en/**](https://lean-cn-law.com/en/)
- **Start Here (Zero-Prerequisite Primer)**: [What Is Lean: Principles, Architecture & Vision](https://lean-cn-law.com/en/docs/about-lean.html)
- **Public Reports Series** (accessible, illustrated, example-driven essays for general readers, [browse all Public Reports](https://lean-cn-law.com/en/public/index.html)):
  - [Phase-2 Public Report: *A Mathematical Health Check Across All 300 Active PRC National Statutes*](https://lean-cn-law.com/en/public/phase-2.html)
  - [Phase-1 Public Report: *When Mathematical Proof Enters Statutory Law*](https://lean-cn-law.com/en/public/phase-1.html)
- **Research Reports Series** (comprehensive formal audits, amendment drafts, policy trade-offs, and article-to-theorem mapping, [browse all Research Reports](https://lean-cn-law.com/en/research/index.html)):
  - [Phase-3 Research Report (Live): *Nationwide 300-Statute Audit & Departmental Extensions*](https://lean-cn-law.com/en/research/phase-3.html)
  - [Phase 2 Research Report (v0.2): *The Civil Code, Commercial and Criminal Law, and Judicial Interpretations*](https://lean-cn-law.com/en/research/phase-2.html) (the seven Civil Code books and supplementary provisions, company capital, reorganization, Criminal Law General Provisions, labor and civil judicial interpretations, and reproducible boundary searches)
  - [Phase-1 Research Report: *Formal Verification and Legislative Proposals for Three Everyday PRC Statutes*](https://lean-cn-law.com/en/research/phase-1.html) ([Whitepaper MD](docs/en/findings-for-public.md) | [Amendment Proposals MD](docs/en/amendment-proposals.md) | [Legal Mapping MD](docs/en/legal-mapping.md))
- **Live Progress & Interactive Review**:
  - [Progress Dashboard](https://lean-cn-law.com/en/docs/dashboard.html) (8-department coverage matrix, Baseline vs. Deep Formalization breakdown, and 5-channel deduplication funnel)
  - [Defect Review Center](https://lean-cn-law.com/en/defects/index.html) (zero-code filterable workbench by 2-bucket review status, 8 departments, Lean 4 proof coverage, and live search)
- **Roadmap & Collaboration**:
  - [Evolution Roadmap & Claimable Queue](https://lean-cn-law.com/en/docs/roadmap.html) ([Markdown](docs/en/ROADMAP.md))
  - [Multi-Round Independent Audit Log](https://lean-cn-law.com/en/docs/audit-log.html) ([Markdown](docs/en/audit-log.md))
  - [Contributing Guide](https://lean-cn-law.com/en/docs/contributing.html) ([Markdown](CONTRIBUTING_EN.md))

---

## 4. How to Contribute

Legal scholars, lawmakers, practitioners, and interested readers can contribute in three ways (see the [3-Minute No-Code Lawyer Guide](CONTRIBUTING_EN.md) for full details):

1. **No coding or GitHub account needed**: [Find a question](https://lean-cn-law.com/en/review.html) in your practice area, note one exception or fact pattern that changes the outcome, choose “Copy for a collaborator,” and send it to the person who invited you or the [community mailbox](mailto:hello@lean-cn-law.com). You decide what may be published and how to be credited; if you already use a legal AI, MCP server, or knowledge base, your assistant can [prepare a batch](docs/en/developer-guide.md) for your review.

   You can also review directly on GitHub—[comment on open legal-review threads](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Alegal-review), [submit a defect lead](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=defect_lead.yml), [review a finding](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal_review.yml), or [propose a statute track](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=statute_track.yml). Claim work on the [GitHub Projects board](https://github.com/orgs/lean-cn-law/projects/1) and discuss architecture in [Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions).

2. **Three-sentence prompt — contribute with an AI assistant**: Paste the three sentences below into any AI assistant that can read the repository (**Claude Code, Codex, Cursor, Antigravity, OpenCode, WorkBuddy, Qianwen, DeepSeek, Doubao**, etc.). **No coding or legal background is required**; optionally add “I practice employment law and can answer one question” or “I want to follow up on a community discussion”:

```text
Read AGENTS.md and .agents/skills/lean-cn-law-start/SKILL.md on the latest main of https://github.com/lean-cn-law/lean-cn-law.
Check the roadmap and community work for overlap, then complete and verify one substantive contribution, using the available evidence even if access is partial.
Ask when you need my judgment and confirm before publishing on my behalf.
```

The [six official skills](.agents/skills/README.md) adapt automatically to your goal: a coding agent checks for overlap, implements a batch, and verifies it, while browser-only readers can [try three questions](https://lean-cn-law.com/en/pilot.html) or [review an issue](https://lean-cn-law.com/en/review.html) and flag one condition that changes the outcome (notes stay local until shared through the question’s feedback link).

3. **Join the Community WeChat Group (Legal Specialists & Maintainers Welcome)**: Community contributions are growing rapidly, and we warmly welcome legal scholars, practitioners, and open-source maintainers to join doctrinal review, PR audits, and Stage III pipeline work via the **Lean CN Law Community** WeChat group:

<p>
  <img src="site/assets/wechat-group-qr.png" width="220" alt="Lean CN Law Community WeChat Group QR Code">
</p>

> WeChat group QR codes expire after 7 days; if it has expired, please drop a quick note in [GitHub Issues](https://github.com/lean-cn-law/lean-cn-law/issues) so we can refresh it. For academic collaboration, doctrinal review, or general inquiries, you can also reach us at [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com).

---

## 5. Related Open-Source Projects

### Direct Comparison with `lexifina/lean-us-law`

- **[`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)** focuses on broad automated shallow structural translation of U.S. federal statutes into Lean skeletons, without deep article-by-article executable semantic modeling or a systematic human doctrinal review loop.
- **LEAN-CHINA-LAW (this project)** pairs **100% baseline breadth with deep semantic rigor and human legal review**: alongside 100% baseline formalization of all 300 active national laws and a 584-regulation State Council static baseline, it integrates nationwide Z3 numerical boundary solving, thousands of pure-kernel deep semantic proofs (zero external math libraries), pre-enactment legislative draft stress-testing (e.g., the August 2026 *Enterprise Bankruptcy Law* Second-Reading Draft), an interactive online Defect Review Center, and dual-track Public & Research Reports.

### Chinese & Greater China Formal-Law Ecosystem

We follow and respect peer efforts across the Chinese and Greater China computational-law ecosystem (full license audit and integration log in [`reports/peer_ecosystem_integration.md`](reports/peer_ecosystem_integration.md)):

- **[`lexifina/china-law`](https://github.com/lexifina/china-law)**: Preserves historical revisions of PRC statutes in Git; our batch corpus loader stays data-compatible with its repository layout.
- **[`vespertinewater/PRCLaw`](https://github.com/vespertinewater/PRCLaw)** (MIT): Pure Lean 4.36.0 modeling of Civil Code movable-security priority pathologies and 3S-SLPA algebra; deeply re-engineered and integrated under MIT attribution (see [`NOTICE`](NOTICE)) in our [movable-security priority module](CnLaw/Semantics/CivilCommercial/Property/MovableSecurityPriority.lean).
- **[`hrf666666/china-tax-lean`](https://github.com/hrf666666/china-tax-lean)** (MIT): 18-tax registry and PRC tax-administration workflows; stripped of external math-library dependencies, aligned to statutory authority tiers, and deeply re-engineered under MIT attribution (see [`NOTICE`](NOTICE)) in our [tax administration module](CnLaw/Semantics/Economic/Taxation/PeerTaxAdministration.lean).
- **[`laubeing-droid/legal-math-modeling`](https://github.com/laubeing-droid/legal-math-modeling)**: Unified mathematical jurisprudence and cross-jurisdiction formal modeling.
- **[`ctf714/lean-china-law`](https://github.com/ctf714/lean-china-law)**: Sharded pure Lean 4 verification of central-level regulations, cross-references, and outdated agency names.
- **[`ai-yang/china-law-lean-atlas`](https://github.com/ai-yang/china-law-lean-atlas)**: Interactive knowledge atlas and cross-provision checks for the Civil Code and three tax laws.
- **[`OdeenChang/cn-law-lean`](https://github.com/OdeenChang/cn-law-lean)**: Large-scale cross-statute stale and cyclic citation checks in pure Lean 4.
- **[`futuremeng/OpenLaw`](https://github.com/futuremeng/OpenLaw)**: Go + SQLite offline open legal knowledge base and rule snapshots.
- **[`yanadsl/tw-law-lean`](https://github.com/yanadsl/tw-law-lean)**: Static statutory citation checker covering regulations in Taiwan.
- **[`Witmanyin/lean-macau-law`](https://github.com/Witmanyin/lean-macau-law)**: Lean formalization efforts exploring statutory texts of the Macao SAR.

---

## 6. Frequently Asked Questions (Q&A)

**Q1: How can a machine handle vague legal concepts like "public order and good morals" or "serious circumstances"—and don't ordinary words also turn ambiguous in new cases?**

We never ask a machine to decide what violates "public order and good morals." In our code, those flexible judgments are left as open inputs for human judges; once a judge supplies a "yes" or "no" determination, the prover checks whether the downstream consequences (such as invalidity, restitution, or interactions with other clauses) stay logically consistent.

We also recognize that even familiar everyday words can become ambiguous in unforeseen edge cases (like the famous dispute over whether a tomato counts as a vegetable for tariff purposes), so no keyword list can cover everything in advance. Our list of flexible phrases is only a basic indicator—in the actual models, real-world classification stays an external human input, and the machine checks the reasoning and math that follow ([Discussion #20](https://github.com/lean-cn-law/lean-cn-law/issues/20)).

**Q2: How do you make sure the Lean code faithfully reflects natural-language statutes—and avoid false positives when a model misses an implicit premise?**

This is the hardest part of the project. For the Riemann Hypothesis, a reviewer can read the mathematical statement alongside its formalization and check whether they say the same thing. Doing that by hand for thousands of statutory provisions takes far more work. A statute can also leave premises unstated, so its wording has to be read alongside judicial interpretations and legislative intent.

We use **funnel-style review**. We first use AI to cross-check the translation, then publish the counterexamples, arithmetic cliffs or conflicting citations we find, together with the source provision, model assumptions and reproducible proof. Legal scholars, practitioners, and the open-source community can then focus on concrete questions: could this situation arise in practice? Does the provision need clarification, or did our translation miss a premise?

For example, our first model of the simultaneous-death presumption in Civil Code Article 1121 checked whether one person had other heirs. Readers pointed out that the clause calls for comparing both people. That observation gives us a direct check on the code: take the other person's circumstances into account and see whether the model can still presume that each died first. See the [review in #19](https://github.com/lean-cn-law/lean-cn-law/issues/19) and the [proposed revision in #25](https://github.com/lean-cn-law/lean-cn-law/pull/25). Likewise, for the *Company Law* Articles 52 and 66 forfeiture voting denominator, legal reviewers pointed out both systematic interpretation and SAMR Notice GuoshijianzhuFa [2026] No. 5 Annex 2 (effective 1 May 2026), which excludes forfeited equity and uses remaining voting rights unless the articles provide otherwise. We promptly moved that entry out of confirmed totals and added our [generic multi-interpretation kernel](CnLaw/Kernel/Interpretation.lean) to prevent single-branch literal readings from being reported as unconditional defects (see [#160](https://github.com/lean-cn-law/lean-cn-law/issues/160), [#169](https://github.com/lean-cn-law/lean-cn-law/issues/169), and [Project Decisions](docs/decisions.md)).

**Q3: Can this project automatically decide cases or grade past court judgments?**

No, and we don't try to. Real court decisions involve evidence, fact-finding, fairness, and judicial discretion that go far beyond pure rule checking. This project focuses strictly on the **statutory text itself**—checking for logical contradictions, missing branches, arithmetic bugs, and outdated citations to support better lawmaking and legal research. That said, in Stage III review we do plan to cross-check guiding cases and publicly available anonymized judgments to **calibrate our own statutory models** (catching over-rigid false positives) and verify whether a flagged statutory edge case actually causes divergent court outcomes in practice.

**Q4: Does this only work for civil-law countries like China, or can it work in common-law systems too?**

Wherever there are written statutes, formal verification works—only the scope differs. Legal reasoning has two steps: first, *does this rule apply to this case?* and second, *if it applies, what follows?* In common-law systems, the first step relies heavily on precedent, but the second can still be checked rigorously by a machine to catch statutory contradictions and math bugs. In fact, this project was directly inspired by [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law) for U.S. federal law.

**Q5: Can it also check conflicts between the Constitution, national laws, administrative regulations, and local rules?**

Yes—very naturally. The hierarchy of laws set out in China's *Legislation Law* is a clear tiered system that fits formal logic well. Basic hierarchy checks are already in our core library, and we plan to bring in the *Legislation Law* and multi-tier regulations for cross-level conflict checks.

**Q6: Can I contribute if I don't know Lean or coding—or if I don't have a legal background?**

Absolutely. Readers with legal backgrounds can review whether our models match statutory intent, catch false positives, and nominate new laws; engineers and mathematicians can build parsers and proofs; and even with no coding background, you can follow our [3-Minute No-Code Participation Guide](CONTRIBUTING_EN.md) or paste the prompt in Section 4 into your AI assistant to make your first contribution.

**Q7: Legal expert systems in the 1980s largely failed. How is this project fundamentally different?**

Last century's legal expert systems ran into three structural walls: hand-coding statutes took years and could never keep up with amendments, brittle case-by-case `if-else` trees broke on edge cases, and ambitious attempts to automate judicial value judgments collided with legal open texture. Today's architecture differs on all three fronts:

- **Batch LLM compilation behind fail-closed gates**: Large language models compile structured drafts across hundreds of statutes in days instead of years, while deterministic fail-closed gates (valid structural path, verbatim statutory quote, and indexed citation closure) automatically reject hallucinations before anything reaches the proof layer.
- **Universal theorem proving instead of case-by-case branching**: Lean 4 proves universal mathematical properties over all valid inputs rather than patching individual `if-else` scenarios, exposing counterexamples hidden in narrow numerical or procedural crevices.
- **Explicit reservation of open texture for human judges**: Evaluative standards ("serious circumstances", "reasonable period") stay explicit human inputs by design—the prover checks formulas, deadlines, priority waterfalls, and cross-statute logic without ever trying to replace judges.

**Q8: Why use Lean 4 instead of writing plain Python scripts?**

Plain Python scripts only run finite test samples: even ten thousand test cases can miss a cliff hiding at an unexpected salary, shareholding, or voting threshold. Lean 4 provides three guarantees that ordinary scripts cannot:

- **Universal proofs over infinitely many inputs**: Lean 4 proves that an amendment patch eliminates severance or tax cliffs for *every* possible wage, tenure, equity split, or vote count—and proves discrete integer-ratio impossibility results (such as *Election Law* Article 31 differential candidate-ratio boundaries) across all natural numbers.
- **Static cross-statute citation closure**: Every internal and cross-statute reference across the corpus is verified at compile time rather than relying on whichever execution path a test suite happens to visit.
- **Type-level separation of binding vs. non-binding authority**: Statutes, administrative regulations, judicial interpretations, and non-binding commentary carry distinct authority types in the kernel, preventing lower rules or scholarly notes from silently overriding binding statutory law.

**Q9: Isn't legal practice mostly about human execution, evidence, and judicial discretion? What practical value does statutory formalization bring?**

Statutory formalization never replaces judicial discretion, advocacy, or human enforcement. Instead, it gives lawyers, legislators, and Legal AI a **zero-hallucination deterministic rule kernel** for the rigid backbone of the law. Standalone LLMs routinely give contradictory answers on the same statute, drop statutory provisos, miscalculate tax or severance formulas, or fabricate article numbers. Grounding legal tools in a theorem-prover-verified kernel eliminates those failures whenever checking claims, limitation periods, priority waterfalls, or statutory calculations. Over the longer horizon, formalizing evidence law, burdens of proof, and factual uncertainty through formal epistemology also opens an exciting research frontier.

**Q10: Won't publishing statutory loopholes publicly invite bad actors to exploit them?**

On the contrary. Sophisticated profit-seekers already exploit statutory gaps in the dark through information asymmetry. Bringing hidden arithmetic cliffs, procedural deadlocks, and penalty inversions into the open protects ordinary workers, taxpayers, and small parties from stumbling into unfair traps—and supplies lawmakers and courts with transparent, reproducible evidence to close those gaps promptly. That is the exact principle behind responsible disclosure in cybersecurity and public-comment rulemaking in modern legislation.

---

## 7. Contributors, License & Disclaimer

One commit, a single comment, a Discussion reply or a public project draft counts. Thank you to everyone who takes part! The [contributor list](site/assets/contributors.json) shows each person once, alphabetically by GitHub handle.

<a id="contributors"></a>

<!-- contributors:start -->
<table>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/1152405245hwc-coder">
        <img src="https://avatars.githubusercontent.com/u/279400421?v=4&amp;s=96" width="64" height="64" alt="1152405245hwc-coder" /><br />
        <sub><b>@1152405245hwc-coder</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Acfufu">
        <img src="https://avatars.githubusercontent.com/u/73582072?v=4&amp;s=96" width="64" height="64" alt="Acfufu" /><br />
        <sub><b>@Acfufu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/alan-yahya">
        <img src="https://avatars.githubusercontent.com/u/67372285?v=4&amp;s=96" width="64" height="64" alt="alan-yahya" /><br />
        <sub><b>@alan-yahya</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/alexfanzong">
        <img src="https://avatars.githubusercontent.com/u/252719942?v=4&amp;s=96" width="64" height="64" alt="alexfanzong" /><br />
        <sub><b>@alexfanzong</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/asecond001">
        <img src="https://avatars.githubusercontent.com/u/45568874?v=4&amp;s=96" width="64" height="64" alt="asecond001" /><br />
        <sub><b>@asecond001</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/Athanasy-uni">
        <img src="https://avatars.githubusercontent.com/u/72398914?v=4&amp;s=96" width="64" height="64" alt="Athanasy-uni" /><br />
        <sub><b>@Athanasy-uni</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/baiyu-bit">
        <img src="https://avatars.githubusercontent.com/u/369393859?v=4&amp;s=96" width="64" height="64" alt="baiyu-bit" /><br />
        <sub><b>@baiyu-bit</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Charlie-Wang-03">
        <img src="https://avatars.githubusercontent.com/u/133667618?v=4&amp;s=96" width="64" height="64" alt="Charlie-Wang-03" /><br />
        <sub><b>@Charlie-Wang-03</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/ChenfaZheng">
        <img src="https://avatars.githubusercontent.com/u/80394200?v=4&amp;s=96" width="64" height="64" alt="ChenfaZheng" /><br />
        <sub><b>@ChenfaZheng</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/congwen-dotcom">
        <img src="https://avatars.githubusercontent.com/u/319395646?v=4&amp;s=96" width="64" height="64" alt="congwen-dotcom" /><br />
        <sub><b>@congwen-dotcom</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/crazywoola">
        <img src="https://avatars.githubusercontent.com/u/100913391?v=4&amp;s=96" width="64" height="64" alt="crazywoola" /><br />
        <sub><b>@crazywoola</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/GarrisonDivision">
        <img src="https://avatars.githubusercontent.com/u/143795476?v=4&amp;s=96" width="64" height="64" alt="GarrisonDivision" /><br />
        <sub><b>@GarrisonDivision</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/HDH666">
        <img src="https://avatars.githubusercontent.com/u/64251988?v=4&amp;s=96" width="64" height="64" alt="HDH666" /><br />
        <sub><b>@HDH666</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/jiashenggu">
        <img src="https://avatars.githubusercontent.com/u/32376856?v=4&amp;s=96" width="64" height="64" alt="jiashenggu" /><br />
        <sub><b>@jiashenggu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/King-ty">
        <img src="https://avatars.githubusercontent.com/u/56447783?v=4&amp;s=96" width="64" height="64" alt="King-ty" /><br />
        <sub><b>@King-ty</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/laazy">
        <img src="https://avatars.githubusercontent.com/u/27678339?v=4&amp;s=96" width="64" height="64" alt="laazy" /><br />
        <sub><b>@laazy</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/LaugHan">
        <img src="https://avatars.githubusercontent.com/u/41116918?v=4&amp;s=96" width="64" height="64" alt="LaugHan" /><br />
        <sub><b>@LaugHan</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/LianghongMo">
        <img src="https://avatars.githubusercontent.com/u/119024240?v=4&amp;s=96" width="64" height="64" alt="LianghongMo" /><br />
        <sub><b>@LianghongMo</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/linbing110">
        <img src="https://avatars.githubusercontent.com/u/202642616?v=4&amp;s=96" width="64" height="64" alt="linbing110" /><br />
        <sub><b>@linbing110</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Luminous50">
        <img src="https://avatars.githubusercontent.com/u/367756206?v=4&amp;s=96" width="64" height="64" alt="Luminous50" /><br />
        <sub><b>@Luminous50</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/maix00">
        <img src="https://avatars.githubusercontent.com/u/59402841?v=4&amp;s=96" width="64" height="64" alt="maix00" /><br />
        <sub><b>@maix00</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/mengmengjiang1999">
        <img src="https://avatars.githubusercontent.com/u/37472162?v=4&amp;s=96" width="64" height="64" alt="mengmengjiang1999" /><br />
        <sub><b>@mengmengjiang1999</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/messyqokee">
        <img src="https://avatars.githubusercontent.com/u/59786486?v=4&amp;s=96" width="64" height="64" alt="messyqokee" /><br />
        <sub><b>@messyqokee</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Nimm0ny">
        <img src="https://avatars.githubusercontent.com/u/256015767?v=4&amp;s=96" width="64" height="64" alt="Nimm0ny" /><br />
        <sub><b>@Nimm0ny</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Penryn-wu">
        <img src="https://avatars.githubusercontent.com/u/317384188?v=4&amp;s=96" width="64" height="64" alt="Penryn-wu" /><br />
        <sub><b>@Penryn-wu</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/picasso250">
        <img src="https://avatars.githubusercontent.com/u/1884104?v=4&amp;s=96" width="64" height="64" alt="picasso250" /><br />
        <sub><b>@picasso250</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/RichardHuang0001">
        <img src="https://avatars.githubusercontent.com/u/92980576?v=4&amp;s=96" width="64" height="64" alt="RichardHuang0001" /><br />
        <sub><b>@RichardHuang0001</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/ripple-zhu">
        <img src="https://avatars.githubusercontent.com/u/367739163?v=4&amp;s=96" width="64" height="64" alt="ripple-zhu" /><br />
        <sub><b>@ripple-zhu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/SamirXueFCIPS">
        <img src="https://avatars.githubusercontent.com/u/369047295?v=4&amp;s=96" width="64" height="64" alt="SamirXueFCIPS" /><br />
        <sub><b>@SamirXueFCIPS</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/scruple2026">
        <img src="https://avatars.githubusercontent.com/u/281195729?v=4&amp;s=96" width="64" height="64" alt="scruple2026" /><br />
        <sub><b>@scruple2026</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/Sierror0908">
        <img src="https://avatars.githubusercontent.com/u/168181687?v=4&amp;s=96" width="64" height="64" alt="Sierror0908" /><br />
        <sub><b>@Sierror0908</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/sunyufeilaw">
        <img src="https://avatars.githubusercontent.com/u/135318101?v=4&amp;s=96" width="64" height="64" alt="sunyufeilaw" /><br />
        <sub><b>@sunyufeilaw</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/SZULIN02">
        <img src="https://avatars.githubusercontent.com/u/360780132?v=4&amp;s=96" width="64" height="64" alt="SZULIN02" /><br />
        <sub><b>@SZULIN02</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/taohuang1998th-droid">
        <img src="https://avatars.githubusercontent.com/u/269095561?v=4&amp;s=96" width="64" height="64" alt="taohuang1998th-droid" /><br />
        <sub><b>@taohuang1998th-droid</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/TingRubato">
        <img src="https://avatars.githubusercontent.com/u/29974463?u=90e21a077d5b1efdfafeeaac39060291cc8ec705&amp;v=4&amp;s=96" width="64" height="64" alt="TingRubato" /><br />
        <sub><b>@TingRubato</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/tongkeliu">
        <img src="https://avatars.githubusercontent.com/u/119164437?v=4&amp;s=96" width="64" height="64" alt="tongkeliu" /><br />
        <sub><b>@tongkeliu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Trut2110">
        <img src="https://avatars.githubusercontent.com/u/178450668?v=4&amp;s=96" width="64" height="64" alt="Trut2110" /><br />
        <sub><b>@Trut2110</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/vexpaer">
        <img src="https://avatars.githubusercontent.com/u/57309907?u=d3853c894a65da5f03e6b0f3231fe89f401f0f98&amp;v=4&amp;s=96" width="64" height="64" alt="vexpaer" /><br />
        <sub><b>@vexpaer</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/w1ndz321">
        <img src="https://avatars.githubusercontent.com/u/106135010?v=4&amp;s=96" width="64" height="64" alt="w1ndz321" /><br />
        <sub><b>@w1ndz321</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/weartem13">
        <img src="https://avatars.githubusercontent.com/u/146886523?v=4&amp;s=96" width="64" height="64" alt="weartem13" /><br />
        <sub><b>@weartem13</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/WenjieChenfromChina">
        <img src="https://avatars.githubusercontent.com/u/159882841?v=4&amp;s=96" width="64" height="64" alt="WenjieChenfromChina" /><br />
        <sub><b>@WenjieChenfromChina</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/xueli142">
        <img src="https://avatars.githubusercontent.com/u/186011366?v=4&amp;s=96" width="64" height="64" alt="xueli142" /><br />
        <sub><b>@xueli142</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/YinkaiYu">
        <img src="https://avatars.githubusercontent.com/u/104674783?v=4&amp;s=96" width="64" height="64" alt="YinkaiYu" /><br />
        <sub><b>@YinkaiYu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/youwei16">
        <img src="https://avatars.githubusercontent.com/u/40784982?v=4&amp;s=96" width="64" height="64" alt="youwei16" /><br />
        <sub><b>@youwei16</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/yuhaodi11-maker">
        <img src="https://avatars.githubusercontent.com/u/297318140?v=4&amp;s=96" width="64" height="64" alt="yuhaodi11-maker" /><br />
        <sub><b>@yuhaodi11-maker</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/zaenzhang">
        <img src="https://avatars.githubusercontent.com/u/23573175?v=4&amp;s=96" width="64" height="64" alt="zaenzhang" /><br />
        <sub><b>@zaenzhang</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Zhen1999">
        <img src="https://avatars.githubusercontent.com/u/64884652?v=4&amp;s=96" width="64" height="64" alt="Zhen1999" /><br />
        <sub><b>@Zhen1999</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/zhoukirk">
        <img src="https://avatars.githubusercontent.com/u/197412012?v=4&amp;s=96" width="64" height="64" alt="zhoukirk" /><br />
        <sub><b>@zhoukirk</b></sub>
      </a>
    </td>
  </tr>
</table>
<!-- contributors:end -->

- **License**: Code, formalizations, and documentation are licensed under **Apache License 2.0** ([`LICENSE`](LICENSE)). Verbatim PRC statutory and judicial texts in `corpus/` are public-domain state-organ documents under Article 5(1) of the PRC Copyright Law ([`NOTICE`](NOTICE)).
- **Disclaimer**: This repository is strictly for legislative research, legal scholarship, and educational purposes; it does not constitute formal legal, tax, or HR advice for any specific case.

## 8. Star History

[![GitHub stars over time](https://api.star-history.com/svg?repos=lean-cn-law/lean-cn-law&type=Date)](https://www.star-history.com/#lean-cn-law/lean-cn-law&Date)
