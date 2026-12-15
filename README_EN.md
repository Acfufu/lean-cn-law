<p><img src="site/assets/logo.svg" height="40" alt="LEAN-CHINA-LAW — 谕示裁定枢机"></p>

# Formal Verification and Legislative Analysis of PRC Law

[**Online Portal**](https://lean-cn-law.com/en/) | [**Progress Dashboard**](https://lean-cn-law.com/en/docs/dashboard.html) | [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) | [**About Lean**](https://lean-cn-law.com/en/docs/about-lean.html) | [**Public Reports**](https://lean-cn-law.com/en/public/index.html) | [**Research Reports**](https://lean-cn-law.com/en/research/index.html) | [**Roadmap**](https://lean-cn-law.com/en/docs/roadmap.html) | [**简体中文**](README.md)

[![CI](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law/ci.yml?branch=main&label=CI&labelColor=181830)](https://github.com/lean-cn-law/lean-cn-law/actions/workflows/ci.yml)
[![Pages](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law.github.io/pages.yml?branch=main&label=Pages&labelColor=181830)](https://lean-cn-law.com/en/)
[![Lean 4.36.0](https://img.shields.io/badge/Lean-4.36.0-1854C0?labelColor=181830)](lean-toolchain)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-1B8CA8?labelColor=181830)](LICENSE)
[![GitHub Stars](https://img.shields.io/github/stars/lean-cn-law/lean-cn-law?style=flat&label=Stars&labelColor=181830&color=B49060&logo=github&logoColor=DFBD7E)](https://github.com/lean-cn-law/lean-cn-law/stargazers)

<p>
  <a href="https://www.gigalean.org"><picture><source media="(prefers-color-scheme: dark)" srcset="site/assets/badges/gigalean-en-dark.svg"><img alt="MIT Global Lean Index: #3 Overall, #2 Growth, behind Google and DeepMind" src="site/assets/badges/gigalean-en-light.svg" height="70"></picture></a>
  <a href="https://github.com/lexifina/awesome-formal-law"><picture><source media="(prefers-color-scheme: dark)" srcset="site/assets/badges/awesome-formal-law-en-dark.svg"><img alt="Global Formal Law Directory: #1 China, #4 Worldwide across 282 Projects" src="site/assets/badges/awesome-formal-law-en-light.svg" height="70"></picture></a>
  <a href="https://lszoszk.github.io/lean-law-map/#china-lean-cn-law"><picture><source media="(prefers-color-scheme: dark)" srcset="site/assets/badges/momentum-en-dark.svg"><img alt="Global Lean Law Community: #1 Contributors & Forks, 1,200+ Merged PRs, 14k+ Proofs" src="site/assets/badges/momentum-en-light.svg" height="70"></picture></a>
</p>

LEAN-CHINA-LAW is **China's first open-source initiative to formalize statutory law in Lean 4**, turning the rigid rules of PRC statutes, administrative regulations, and judicial interpretations into machine-checkable mathematical models to expose hidden arithmetic cliffs, textual blind spots, and logical contradictions, and to test draft amendments before they take effect.

> Passed **100 stars in under 61 hours**, **1,200+ merged PRs**, and **14,000+ public Lean theorems** in its launch week, with 100% of China's 300 national laws baseline-formalized and **over 80%** under deep modeling.
>
> Ranked **#2 in 24-hour growth** and **#3 overall** on [MIT's global Lean leaderboard (GigaLean)](https://www.gigalean.org) (behind only Google and Google DeepMind, ahead of Lean 4 itself), entering the Global Top 10 across all three boards—Overall, Star Growth, and Proof Activity—and ranking **#1 in Law & Policy on all three**. Among single-jurisdiction Lean formal-law communities worldwide, ranked **#1 in contributors**, **#1 in forks**, and **#1 in merged PRs**. [See rankings & citations →](#rankings-research-citations-and-international-listings)

Current progress at a glance (full breakdowns on the [Progress Dashboard](https://lean-cn-law.com/en/docs/dashboard.html) and [Defect Review Center](https://lean-cn-law.com/en/defects/index.html)):

<!-- status-summary:start -->
| Dimension | Progress | Overview |
|---|---|---|
| **300 National Laws: Baseline Formalization** | `██████████` **100%** | All **300 / 300** active national laws structured and screened (**23,256** articles, **48,546** rules), plus **584** State Council administrative regulations |
| **Topic-Level Modeling (Lean 4)** | `████████░░` **82.0%** | **246 / 300** national laws have a rule model and proof for at least one topic (each law counts once), plus 36 judicial interpretations, 17 administrative regulations, and 38 departmental and local rules (14,318 public Lean proofs in total). |
| **Article-Level Machine Verification** | `█░░░░░░░░░` **0.35%** | **82 / 23,249** active numbered articles passed full verbatim text-to-rule machine verification (96 article groups checked; partial or uncertain items excluded). |
| **Defect Discovery & Human Legal Review** | `█░░░░░░░░░` **2.2%** | **16** confirmed by legal review · **711** machine-screened candidates awaiting review (**501** backed by Lean 4 proofs) |
<!-- status-summary:end -->

---

## 1. What Is Lean & Legal Formalization—and Why Now?

- **What Lean 4 Is**: Lean 4 is an **interactive theorem prover** at the frontier of mathematics and verification—vividly demonstrated in late 2026 when mathematician Levent Alpöge and Claude produced a ~17-million-line Lean 4 formal proof of the **Riemann Hypothesis and Generalized Riemann Hypothesis** independently verified within days, before advancing AI-assisted formalization toward the **abc conjecture**. Unlike conventional testing (which only checks samples) or standalone LLMs (which remain prone to hallucination), Lean proves properties across **all possible inputs**—or pinpoints exact counterexamples hiding at a 1 RMB boundary.
- **Legal Formalization with Restraint**: We translate rigid statutory mechanics—formulas, caps, thresholds, priority orders, and cross-references—into unambiguous mathematical models checked by Lean. Evaluative clauses (such as "serious circumstances" or "reasonable period") stay explicit human inputs; the machine never replaces judges.
- **Four-Layer Verification Architecture**: (1) **Verified Official Text Layer** pinning verbatim official statutes against tampering; (2) **Baseline Structure & Nationwide Screening Layer** checking contiguous article numbering and live cross-references across all 300 active national laws; (3) **Deep Modeling & Multi-Interpretation Layer** replacing floating-point math with exact integers and fractions while separating competing legal readings and statutory hierarchy levels to test both loopholes and draft amendments; and (4) **Pure-Kernel Axiom Audit Layer** running pure Lean 4.36.0 with zero external math-library dependencies, zero unproven placeholders, and automated axiom checks across every public proof.
- **Why Now (LLMs × Lean 4)**: For centuries, formalizing an entire national statute book by hand was prohibitively expensive. Large language models break that manual cost barrier, while Lean 4's kernel eliminates LLM hallucination with 100% mathematical certainty—making nationwide statutory health checks and pre-enactment legislative stress-testing practical for the first time. Read the full interactive guide: [What Is Lean: Principles, Architecture & Vision](https://lean-cn-law.com/en/docs/about-lean.html).

---

## 2. What Can This Project Do?

In plain terms, we translate the rigid rules of active PRC statutes into machine-checkable logic to do four things:

- **Health-check active statutes**: Automatically verify article numbering, catch stale cross-references and hierarchy conflicts, and check eligibility rules, priority waterfalls, voting thresholds, and tax or severance formulas across all inputs to expose procedural deadlocks and "earn 1 RMB more, lose hundreds of thousands" cliffs.
- **Pre-flight test draft amendments**: Mathematically verify whether a proposed statutory revision or judicial interpretation genuinely closes a loophole without breaking settled cases.
- **Build a zero-hallucination backbone for Legal AI**: Keep rigid rules cleanly separated from judicial discretion so future Legal AI calculates accurately, cites accurately, and never drops statutory provisos.
- **Power a separate derivative ecosystem of practical tools**: Tools for lawyers and the public (such as MCP servers and workflow skills) are incubated in separate derivative repositories under the `lean-cn-law` organization consuming this verified kernel, keeping the main repository strictly pure and research-grade.

### A Real Example: Unsecured Creditors Unanimously Vote "No," Yet a Bankruptcy Resolution Passes at "150%"

Two provisions in China's active 2006 *Enterprise Bankruptcy Law* each look straightforward on their own:

- **Article 59(3)**: Creditors holding security over specific debtor property are excluded from voting **only** on settlement agreements and estate-distribution plans—on all other general matters (such as property realization or management plans), they **retain full voting rights**.
- **Article 64(1)**: A creditors' meeting resolution passes by a headcount majority of voting creditors present whose represented claims account for **at least one half of total unsecured claims**.

Put the two articles together and a sharp cross-provision mismatch emerges: **the numerator includes voting secured creditors, while the denominator counts only unsecured claims.**

Suppose all five eligible creditors attend a vote on a property realization plan: three secured creditors (RMB 5 million each, RMB 15 million total) vote **yes**, and two unsecured creditors (RMB 6 million and RMB 4 million, RMB 10 million total) unanimously vote **no**. Two textually plausible readings produce opposite outcomes on the exact same ballot:

- **Reading A (count all affirmative voters in the numerator)**: Headcount is 3/5 (> 50%), and affirmative claims are 15M ÷ 10M = **150% ≥ 50%**, so the resolution **passes**—with zero unsecured creditor support and a ratio exceeding 100%.
- **Reading B (restrict the numerator to unsecured claims)**: The numerator drops to 0 and the resolution **fails**—stripping secured creditors of all claim-amount weight even though Article 59(3) grants them voting rights.

Using Lean 4, we proved this divergence under the active 2006 Act and pre-flight tested **Article 81 of the August 2026 Second-Reading Revision Draft**:

- **Exact logical divergence**: Proved that the two readings inevitably produce opposite outcomes on the exact same ballot.
- **Draft fix verified with zero regression**: Draft Article 81 aligns the denominator with total claims eligible to vote on that motion; Lean 4 proves the approval ratio can never exceed 100% and agrees with the 2006 Act whenever no secured creditors vote.
- **New boundary uncovered in advance**: Adding one absent creditor holding RMB 10 million flips the outcome depending on whether that absent creditor is eligible to vote on the motion (denominator 25M vs. 35M).

For more machine-verified findings and draft proposals, see the [Phase-2 Research Report](https://lean-cn-law.com/en/research/phase-2.html).

---

## 3. Reading Guide

All reports and interactive tools are available directly on the [**Online Portal (lean-cn-law.com/en/)**](https://lean-cn-law.com/en/) (bilingual EN / ZH, mobile-friendly):

- **Start Here**: [What Is Lean: Principles, Architecture & Interactive Demos](https://lean-cn-law.com/en/docs/about-lean.html)
- **Public Reports** (accessible, example-driven essays): [Phase 1: Three Everyday Statutes](https://lean-cn-law.com/en/public/phase-1.html) · [Phase 2: Mathematical Health Check of 300 National Laws](https://lean-cn-law.com/en/public/phase-2.html)
- **Research Reports** (for legal scholars & lawmakers, with proofs and draft amendments): [Phase 1](https://lean-cn-law.com/en/research/phase-1.html) · [Phase 2 (Civil Code, Commercial & Criminal Law)](https://lean-cn-law.com/en/research/phase-2.html) · [Phase 3 (Nationwide 300-Statute Extension)](https://lean-cn-law.com/en/research/phase-3.html)
- **Live Progress & Review**: [Progress Dashboard](https://lean-cn-law.com/en/docs/dashboard.html) · [Defect Review Center](https://lean-cn-law.com/en/defects/index.html)
- **Roadmap & Audit Log**: [Evolution Roadmap](https://lean-cn-law.com/en/docs/roadmap.html) · [Independent Audit Log](https://lean-cn-law.com/en/docs/audit-log.html) · [Contributing Guide](CONTRIBUTING_EN.md)

---

## 4. How to Contribute

Legal scholars, lawmakers, practitioners, and developers are all welcome to participate:

### Option 1: No-Code Legal Review or Defect Leads

- **No coding or GitHub account needed**: Open [Review by Question](https://lean-cn-law.com/en/review.html) or [Try Three Questions](https://lean-cn-law.com/en/pilot.html), search for a statute you know, and note one real-world exception, missing premise, or judicial interpretation—you choose how to be credited; if you already use a legal AI or knowledge base, your assistant can [prepare a batch](docs/en/developer-guide.md) for your review.
- **On GitHub**: Submit leads, legal reviews, or statute nominations via [Issue Templates](https://github.com/lean-cn-law/lean-cn-law/issues/new/choose), claim tracks on the [Projects Board](https://github.com/orgs/lean-cn-law/projects/1), or join discussions in [Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions).

### Option 2: Three-Sentence Prompt — Contribute with an AI Assistant

Paste the three sentences below into any AI assistant that can read the repository (Claude Code, Codex, Cursor, Antigravity, OpenCode, WorkBuddy, Qianwen, DeepSeek, Doubao, etc.). **No coding or legal background is required**; optionally add “I practice employment law and can answer one question”:

```text
Read AGENTS.md and .agents/skills/lean-cn-law-start/SKILL.md on the latest main of https://github.com/lean-cn-law/lean-cn-law.
Check the roadmap and community work for overlap, then complete and verify one substantive contribution, using the available evidence even if access is partial.
Ask when you need my judgment and confirm before publishing on my behalf.
```

The repository's [official Agent Skills suite](.agents/skills/README.md) adapts automatically to your setup: coding agents check for overlap, implement, and verify, while browser-only readers can review legal questions directly.

### Option 3: Join the Community WeChat Group & Discussions

Legal specialists, practitioners, and open-source maintainers are warmly invited to scan the QR code below to join the community WeChat group (click the image if it has expired to view the latest live QR code):

<p>
  <a href="https://lean-cn-law.com/wechat/"><img src="site/assets/wechat-group-qr.png" width="200" alt="Lean CN Law Community WeChat Group QR Code"></a>
</p>

If you have contributed to the community or find this project valuable and haven't starred it yet, clicking ★ at the top right helps more legal scholars, practitioners, and engineers discover this open-source effort—and we welcome you to exchange ideas anytime in the WeChat group and [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions). For general inquiries and electronic certificates, email [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com); to join as a Maintainer or domain lead, email [`join@lean-cn-law.com`](mailto:join@lean-cn-law.com); for institutional partnerships, email [`partners@lean-cn-law.com`](mailto:partners@lean-cn-law.com).

---

## 5. Global Recognition & Open-Source Ecosystem

### Rankings, Research Citations, and International Listings

**MIT Global Lean Leaderboard ([GigaLean](https://www.gigalean.org))**

- **#3 Overall & #2 in 24-Hour Growth**: Behind only Google and Google DeepMind, ahead of Lean 4 itself; held Top 4 for 10 consecutive updates alongside OpenAI, Google DeepMind, and Google.
- **Global Top 10 Across All Three Boards**: Simultaneously in the Global Top 10 out of 1,800+ Lean repositories on Overall Trending, Star Growth, and Proof Activity.
- **#1 in Law & Policy Across All Three Boards**: Ranked #1 in the Law & Policy category on Overall Trending, Star Growth, and Proof Activity (the only legal project in the Global Top 25 for both Overall and Proof Activity).

**Global Formal-Law Community & GitHub Rankings**

- **Single-Jurisdiction Lean Legal Repositories ([Lean Law Map](https://lszoszk.github.io/lean-law-map/#china-lean-cn-law))**:
  - **#1 worldwide in contributors**
  - **#1 worldwide in forks**
  - **#1 worldwide in merged PRs** (1,000+ merged in under 5 days, 1,200+ in launch week)
- **GitHub Global & Topic Fork Rankings**:
  - **#2 worldwide by forks among Lean repositories created in December 2026** (out of 8,700+ repositories, behind only Google DeepMind)
  - **#1 worldwide by forks among Lean repositories created in its launch week**
  - **#1 worldwide by forks in the `computational-law` topic**
  - **#1 worldwide by forks in the `china-law` topic**
  - **#1 worldwide by forks among Lean repositories in the `legal-tech` topic**
- **Flagship Chinese Project in Global Directories**: Ranked **#1 in China and #4 worldwide** across 282 jurisdiction projects on [Awesome Formal Law](https://github.com/lexifina/awesome-formal-law); featured as China's biggest project in the 64-country [World Laws in Lean](https://github.com/kaminskypavel/lean-world-laws) atlas; listed by [Legalese](https://github.com/legalese/legal-formalization-resources), [Silent Stars](https://github.com/capuz/silentstars), and [Ssalmukstar](https://git.ssalmukstar.com/en/c/learn/).

**Cross-Jurisdiction Adoption, Academic Citations & Benchmarks**

- **Methodology Adoption**: U.S. immigration-law project [lean-us-immigration](https://github.com/TingRubato/lean-us-immigration) formally credits our proof discipline and corpus review workflow in its `NOTICE`.
- **Academic Citations**: The [StatuteCert-CN](https://github.com/ctf714/lean-china-law) research paper formally cites LEAN-CHINA-LAW as having **pioneered** Lean 4 formalization of Chinese statutory law; [LawDiff](https://github.com/hhr2449/LawDiff) and [Policy-Comparison](https://github.com/sgly2004/Policy-Comparison) also cite our methods and cases directly.
- **Benchmarks & Corpora**: Included in [vjeux/slean](https://github.com/vjeux/slean)'s Lean 4.36 legal test suite and MIT's [GigaLean Corpus](https://github.com/ricfulop/mit-cba-gigalean-corpus) (1,939 formalization files); all six official Agent Skills are indexed by [AI SOTA Feed](https://github.com/FutureGadget/ai-sota-feed-bot).

### Direct Comparison with `lexifina/lean-us-law`

- **[`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)** focuses on broad automated shallow structural translation of U.S. federal statutes into Lean skeletons, without deep article-by-article executable rule modeling or a systematic human legal review loop.
- **LEAN-CHINA-LAW** pairs **nationwide breadth with deep mathematical rigor and human legal review**: alongside baseline screening of all 300 active national laws and 584 State Council administrative regulations, it delivers over 14,000 Lean 4 proofs, pre-enactment legislative draft stress-testing (such as the August 2026 *Enterprise Bankruptcy Law* Second-Reading Draft), a no-code online Defect Review Center, and Public & Research Reports.

### Chinese & Greater China Formal-Law Ecosystem

We follow and respect peer efforts across the Chinese and Greater China computational-law community (full MIT attribution in [`NOTICE`](NOTICE)):

- **[`lexifina/china-law`](https://github.com/lexifina/china-law)**: Archives historical revisions of PRC statutes in Git; our batch loader stays data-compatible with its repository layout.
- **[`vespertinewater/PRCLaw`](https://github.com/vespertinewater/PRCLaw)** (MIT): Models Civil Code movable-security priority rules; re-engineered and integrated under MIT attribution.
- **[`hrf666666/china-tax-lean`](https://github.com/hrf666666/china-tax-lean)** (MIT): Models China's 18-tax registry and tax administration workflows; re-engineered and integrated under MIT attribution.
- **[`laubeing-droid/legal-math-modeling`](https://github.com/laubeing-droid/legal-math-modeling)**: Unified mathematical jurisprudence and cross-jurisdiction formal modeling.
- **[`ctf714/lean-china-law`](https://github.com/ctf714/lean-china-law)**: Sharded pure Lean 4 verification of central-level regulations, cross-references, and outdated agency names.
- **[`ai-yang/china-law-lean-atlas`](https://github.com/ai-yang/china-law-lean-atlas)**: Interactive knowledge atlas and cross-provision checks for the Civil Code and three tax laws.
- **[`OdeenChang/cn-law-lean`](https://github.com/OdeenChang/cn-law-lean)**: Large-scale cross-statute stale and cyclic citation checks in pure Lean 4.
- **[`futuremeng/OpenLaw`](https://github.com/futuremeng/OpenLaw)**: Go + SQLite offline open legal knowledge base and rule snapshots.
- **[`yanadsl/tw-law-lean`](https://github.com/yanadsl/tw-law-lean)**: Static statutory citation checker covering regulations in Taiwan.
- **[`Witmanyin/lean-macau-law`](https://github.com/Witmanyin/lean-macau-law)**: Lean formalization efforts exploring statutory texts of the Macao SAR.

---

## 6. Frequently Asked Questions (Q&A)

**Q1: How can a machine handle vague concepts like "public order and good morals" or "serious circumstances"—and don't ordinary words also turn ambiguous in new cases?**

We never ask a machine to decide what violates "public order and good morals." In our models, those flexible judgments stay open inputs for human judges; once a human supplies a "yes" or "no" determination, Lean strictly checks whether the downstream consequences (invalidity, restitution, clause interactions) stay logically consistent. Even ordinary words can turn ambiguous in unforeseen edge cases (such as the famous dispute over whether a tomato counts as a vegetable for tariff purposes), so real-world classification always stays an external human input while the machine verifies the reasoning and math that follow.

**Q2: How do you ensure the Lean code faithfully reflects natural-language statutes and avoid false positives?**

We use a funnel of **AI cross-checks, reproducible counterexamples, and open legal review**. Every candidate finding publishes its exact statutory basis, model assumptions, and reproducible counterexample so lawyers and scholars can judge directly whether a statute truly needs revision or our model missed an implicit premise or judicial interpretation—as community reviews promptly corrected on *Civil Code* Article 1121 and *Company Law* forfeiture voting rules, shaping our multi-interpretation framework to avoid false positives from single literal readings.

**Q3: Can this project automatically decide cases or grade past court judgments?**

No, and we never try to. Real court decisions involve evidence, fact-finding, fairness, and judicial discretion that belong strictly to human judges. This project focuses on the **statutory text itself**—checking for logical contradictions, missing branches, arithmetic cliffs, and outdated citations to support better lawmaking and research, while using guiding cases and anonymized judgments to calibrate our models against over-rigid false positives.

**Q4: Does this only work for civil-law countries like China, or can it work in common-law systems too?**

Wherever there are written statutes, formal verification works—only the scope differs. Legal reasoning has two steps: first, *does this rule apply to this case?* and second, *if it applies, what follows?* Even when common-law precedent governs step one, step two can still be rigorously verified by a theorem prover—in fact, this project was directly inspired by `lexifina/lean-us-law` for U.S. federal law.

**Q5: Can it also check conflicts between the Constitution, national laws, administrative regulations, and local rules?**

Yes—very naturally. The hierarchy of laws in China's *Legislation Law* is a clear tiered rule system that fits formal logic well. Basic hierarchy checks are already in our core library, and we are expanding coverage across multi-tier regulations for cross-level conflict checks.

**Q6: Can I contribute without knowing Lean, coding, or law?**

Absolutely. Legal practitioners can review questions, spot false positives, and nominate statutes online with zero code; engineers and mathematicians can write models and proofs; and anyone can paste the three-sentence prompt in Section 4 into an AI assistant or read the [Contributing Guide](CONTRIBUTING_EN.md) to get started.

**Q7: Legal expert systems in the 1980s largely failed. What is fundamentally different today?**

Earlier expert systems hit three walls: hand-coding statutes took years, brittle `if-else` trees missed edge cases, and attempts to automate value judgments failed. Today, LLMs compress years of initial modeling into days behind verbatim-quote and citation checks, Lean 4 proves universal properties over infinitely many inputs, and human judicial discretion is explicitly preserved outside the machine.

**Q8: Why use Lean 4 instead of writing plain Python scripts?**

Scripts only run finite sample tests—even ten thousand test cases can miss a cliff hiding at an unexpected salary, shareholding, or voting threshold. Lean 4 is a mathematical theorem prover: it proves that a legislative fix eliminates a defect across **all possible valid inputs**, checks thousands of cross-statute references at compile time, and separates binding laws, administrative regulations, judicial interpretations, and non-binding notes in its type system.

**Q9: Isn't legal practice mostly about human execution and judicial discretion? What practical value does statutory formalization bring?**

Statutory formalization never replaces judicial discretion, advocacy, or human enforcement. Instead, it supplies a **zero-hallucination deterministic rule backbone** for the rigid mechanics of the law. Standalone LLMs routinely contradict themselves, miscalculate tax or severance formulas, drop statutory provisos, or fabricate citations; grounding legal tools in a theorem-prover-verified kernel eliminates those failures whenever checking claims, limitation periods, priority waterfalls, or statutory formulas.

**Q10: Won't publishing statutory loopholes publicly invite bad actors to exploit them?**

On the contrary. Sophisticated actors already exploit statutory gaps quietly through information asymmetry. Publishing reproducible boundary cliffs, procedural deadlocks, and penalty inversions protects ordinary workers, taxpayers, and small parties while giving lawmakers clear evidence to close those gaps promptly.

---

## 7. Contributors, License & Disclaimer

One commit, a single comment, a discussion reply, or a legal review counts—listed alphabetically by GitHub handle. Thank you to everyone who takes part!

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
    <td align="center" width="145">
      <a href="https://github.com/crazywoola">
        <img src="https://avatars.githubusercontent.com/u/100913391?v=4&amp;s=96" width="64" height="64" alt="crazywoola" /><br />
        <sub><b>@crazywoola</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/laazy">
        <img src="https://avatars.githubusercontent.com/u/27678339?v=4&amp;s=96" width="64" height="64" alt="laazy" /><br />
        <sub><b>@laazy</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/maix00">
        <img src="https://avatars.githubusercontent.com/u/59402841?v=4&amp;s=96" width="64" height="64" alt="maix00" /><br />
        <sub><b>@maix00</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/picasso250">
        <img src="https://avatars.githubusercontent.com/u/1884104?v=4&amp;s=96" width="64" height="64" alt="picasso250" /><br />
        <sub><b>@picasso250</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/Sierror0908">
        <img src="https://avatars.githubusercontent.com/u/168181687?v=4&amp;s=96" width="64" height="64" alt="Sierror0908" /><br />
        <sub><b>@Sierror0908</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/tongkeliu">
        <img src="https://avatars.githubusercontent.com/u/119164437?v=4&amp;s=96" width="64" height="64" alt="tongkeliu" /><br />
        <sub><b>@tongkeliu</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/WenjieChenfromChina">
        <img src="https://avatars.githubusercontent.com/u/159882841?v=4&amp;s=96" width="64" height="64" alt="WenjieChenfromChina" /><br />
        <sub><b>@WenjieChenfromChina</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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
    <td align="center" width="145">
      <a href="https://github.com/zaenzhang">
        <img src="https://avatars.githubusercontent.com/u/23573175?v=4&amp;s=96" width="64" height="64" alt="zaenzhang" /><br />
        <sub><b>@zaenzhang</b></sub>
      </a>
    </td>
  </tr>
  <tr>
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

Passed 100 stars in under 61 hours and 1,200+ merged PRs in its launch week; ranked #2 worldwide by forks among Lean repositories created in December 2026 (behind only Google DeepMind), held Top 4 for 10 consecutive updates on MIT's global Lean leaderboard, and entered the Global Top 10 across all three boards (Overall, Star Growth, and Proof Activity) as #1 in Law & Policy on all three.

[![GitHub stars over time](https://api.star-history.com/svg?repos=lean-cn-law/lean-cn-law&type=Date)](https://www.star-history.com/#lean-cn-law/lean-cn-law&Date)
