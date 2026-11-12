# Evidence for the 2026-11-09 codebase audit

Report: `META/claude-project/codebase-audit-2026-11-09.md`. Audited tree: `768f3ac68`.
Read-only audit; nothing in the repository or on the site was changed by it.

## Files

| File | What it is |
|---|---|
| `findings-index.md` | All 259 findings, one line each, grouped by area, with severity and status. Start here. |
| `findings.json` | Full text of every finding: claim, evidence (path, line, quote), the command that reproduces it, impact, proposed fix, size, level, known overlap, any skeptic verdict, and my re-check note. |
| `critic-issues.json` | The 81 problems three critic agents found in the draft report, with their evidence and suggested wording. The report was rewritten from them; a few minor wording notes were not taken. |
| `proposed-readme-outline.md` | The replacement outline for README.md (553 lines to about 150). |
| `proposed-verify-it-yourself-page.md` | Outline for a newcomer "check it yourself" page. |
| `echo-switch-rich-grade.lean.txt` | Kernel probe: a two-state echo switch satisfies `IsAwareRich`. |
| `typecheck-sound.lean.txt` | Kernel probe: the statement of the axiom `typeCheck_sound` is provable today. Not new: the source already labels it a degenerate statement kept by owner decision (session 919). |
| `paper-manifests-light.png` | `/paper-manifests` in the light colour scheme, 2026-11-11. |

The two probes are stored as `.txt` so the build never picks them up. To re-run one, copy it
to a scratch directory outside every checkout as a `.lean` file and compile it against the
built library (set `LEAN_PATH` to the main checkout's `.lake/build/lib/lean` plus each
`.lake/packages/*/.lake/build/lib/lean`, then `elan run leanprover/lean4:v4.36.0-rc2 lean FILE`).
Both printed only standard axioms on 2026-11-11 (`typecheck-sound` also lists `IsDefEq`, a
project axiom that the statement's own type mentions).

## How the findings were produced

1. Twenty-seven auditor agents each read one area (twelve of Lean, seven of the dashboard,
   five of documentation, three of tooling) under read-only rules and returned ranked findings
   with file and line. A twenty-eighth area, repository hygiene, never ran.
2. Independent skeptic agents were to reproduce and stress every finding. The weekly usage
   limit stopped that pass after 18 findings: 9 confirmed, 9 corrected.
3. On 2026-11-11 the thread owner re-opened the evidence for 81 findings with direct commands
   (64 fully, 17 in part; 7 of them among the skeptics' 18). Each note is in `findings.json`
   under `recheck`. That leaves 92 findings with a second look and 167 with none.
4. Three critic agents then attacked the draft report: two fact-checkers re-opened 182
   statements and one read it as the owner would. Their 81 issues are in `critic-issues.json`.

## What the status words mean

- **rechecked**: I re-opened the cited evidence at `768f3ac68` and reproduced it.
- **rechecked-partly**: the core reproduced; the note says which part was not re-derived.
- **agent-confirmed / agent-partly**: an independent skeptic agent's verdict. For "partly",
  use the corrected claim in `findings.json`, not the original.
- **single-source**: one auditor, exact evidence, not independently re-checked (167 findings).
  Treat these as leads. Re-open the cited line before acting.

## Limits

- No build was run. Lean checks used the main checkout's compiled library, read-only.
- The machine rebooted during the limit pause and the session's temporary directory was lost.
  Findings were recovered from the workflow journal, which holds every auditor's full return.
  Auditors' working files (minor-observation lists, two per-document verdict tables, most
  probes, screenshots) were lost, except those listed above, which were recovered from the
  agents' transcripts.
- One recount disagrees with its auditor (`dash-legibility-pages-01`, the count-history page).
  Its note says so.
- Three Gemini branches submitted on 2026-11-11 were not reviewed and may already address
  some single-source items (page weight, an Argon fallback, the Mathlib-debt registry, worktree
  setup).
