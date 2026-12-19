# CLAUDE.md

This repository's constitution, hard redlines, and progressive task router live in [`AGENTS.md`](AGENTS.md). Follow [`AGENTS.md`](AGENTS.md) as the single source of truth without duplicating rules here.

## Quick Entry

1. Read [`AGENTS.md`](AGENTS.md) first, then open only the skill matching your task from [`.agents/skills/README.md`](.agents/skills/README.md):
   - First-time contribution / topic selection / overlap check: [`.agents/skills/lean-cn-law-start/SKILL.md`](.agents/skills/lean-cn-law-start/SKILL.md)
   - Lean 4 formalization, proofs, scripts, and tests: [`.agents/skills/lean-cn-law-formalize/SKILL.md`](.agents/skills/lean-cn-law-formalize/SKILL.md) and [`.agents/skills/lean-cn-law-formalize/proof-and-modeling-checklist.md`](.agents/skills/lean-cn-law-formalize/proof-and-modeling-checklist.md)
   - Fixing review feedback or CI failures on your own PR: [`.agents/skills/lean-cn-law-pr-repair/SKILL.md`](.agents/skills/lean-cn-law-pr-repair/SKILL.md)
   - Independent non-author PR review: [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](.agents/skills/lean-cn-law-pr-review/SKILL.md)
   - Legal review / doctrinal verification: [`.agents/skills/lean-cn-law-legal-review/SKILL.md`](.agents/skills/lean-cn-law-legal-review/SKILL.md)
   - Writing docs, PRs, Issues, Discussions, or comments: [`.agents/skills/lean-cn-law-clear-writing/SKILL.md`](.agents/skills/lean-cn-law-clear-writing/SKILL.md)
2. Before opening or updating a PR as Ready for review, run the unified preflight check from the repository root after committing to local `HEAD`:
   ```sh
   python scripts/preflight_pr.py --base origin/main
   ```
3. Keep all files UTF-8 (no BOM) with LF (`\n`) line endings, stage changes explicitly with `git add -- <paths>` (never `git add -A` or `git add .`), and never hand-edit global auto-generated hotspots in topic PRs.
