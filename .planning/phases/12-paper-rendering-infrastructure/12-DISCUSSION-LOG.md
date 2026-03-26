# Phase 12: Paper Rendering Infrastructure - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-25
**Phase:** 12-paper-rendering-infrastructure
**Areas discussed:** Paper typography, Modal sizing, Paper trigger UX, Math delimiters

---

## Paper Typography

### Theorem Environment Styling

| Option | Description | Selected |
|--------|-------------|----------|
| Classic LaTeX | Bold "Theorem 1.2" header, italic body, indented. QED tombstone. Looks like a printed math textbook. | ✓ |
| Modern academic | Subtle left border + shaded background. Sans-serif labels, serif body. Closer to a well-designed math blog. | |
| You decide | Claude picks based on existing dashboard visual language | |

**User's choice:** Classic LaTeX
**Notes:** User wants the paper to look like a real mathematical publication.

### Theorem Numbering

| Option | Description | Selected |
|--------|-------------|----------|
| Sequential per paper | Theorem 1, Theorem 2, Definition 3... Simple sequential within each paper | ✓ |
| By section | Theorem 1.1, Definition 1.2, Theorem 2.1... Numbered by section | |
| By type | Theorem 1, Theorem 2 separate from Definition 1, Definition 2 | |

**User's choice:** Sequential per paper

### Sorry Styling

| Option | Description | Selected |
|--------|-------------|----------|
| Red-bordered block | Visually distinct — red/amber left border, "OPEN PROBLEM" header, difficulty badge | ✓ |
| Same as theorems | Same environment with small "unproved" tag | |
| Dedicated section | All open problems collected at end of paper | |

**User's choice:** Red-bordered block

---

## Modal Sizing

| Option | Description | Selected |
|--------|-------------|----------|
| 900px (Recommended) | Slightly wider than blueprint modal (800px). Comfortable reading width for math text. | ✓ |
| 1100px | Generous width. Better for wide equations but may feel sparse for prose. | |
| Same as blueprint (800px) | Visual consistency with existing modal. | |

**User's choice:** 900px

---

## Paper Trigger UX

| Option | Description | Selected |
|--------|-------------|----------|
| Two links | Title stays as blueprint link. Add "Paper" button beside it. Both always visible. | |
| Tab switcher | Single modal with "Blueprint | Paper" tabs at top. | |
| Replace blueprint | Title click opens paper instead of blueprint. Blueprint moves to secondary link. | ✓ |

**User's choice:** Replace blueprint
**Notes:** Paper is the primary content layer — math over code.

---

## Math Delimiters

| Option | Description | Selected |
|--------|-------------|----------|
| Auto-render (Recommended) | KaTeX auto-render scans $...$ and $$...$$. Simpler for AI generation. 12KB extra script. | ✓ |
| Data-tex spans | Same pattern as blueprints. More control, but AI must generate HTML with data attributes. | |
| Both | Auto-render for papers, data-tex for blueprints. Two rendering paths coexist. | |

**User's choice:** Auto-render

---

## Claude's Discretion

- Font size and line spacing for paper body text
- CSS color values for theorem environment borders/backgrounds
- Mobile behavior for paper modal

## Deferred Ideas

None
