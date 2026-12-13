---
description: Review branch vs main per docs/ai-context/code_review.md and save the report to work/review.md. For a neutral branch summary use /com_read_branch.
---

Delegate to the reviewer agent: review all changes in this branch vs main and write
`work/review.md` against `docs/ai-context/code_review.md`: its severity levels
(🔴 Blocking / 🟡 Mild / 🟢 Suggestion / 💬 Comment) and rule IDs (ARCH/BLOC/EXC/UI/NAME/FILE/PAG/MODEL/REUSE/TEST/STYLE).
One table per rule group with (N) code blocks below it, "No issues found." for a clean
group, counts per severity, and a final Verdict line. Skip rules tagged `[lint]` —
those are auto-enforced by `starter_lints` / the analyzer, not manual review.

The reviewer must first read `docs/ai-context/code_review.md`, `rules.md`,
`architecture.md`, `bloc.md`, `exception.md`, `pagination.md`, `polymorphism.md`,
`testing.md` and `mocking.md`, then analyze each changed file
against all rule groups.

In this conversation return only: the path, counts per severity, the Verdict, and any
🔴 Blocking findings verbatim.
