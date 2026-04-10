---
phase: 06-editor-advanced-features
plan: 03
subsystem: ui
tags: [vscode, deep-link, gutter, monaco, leptos]
---

# Plan 06-03 Summary: VS Code Deep-Linking

## What was built
VS Code deep-linking from gutter icons on declaration lines in the Monaco editor. Every theorem/def/lemma/instance/class/structure line gets a subtle external-link icon in the gutter margin. Clicking opens the file at that line in VS Code via `vscode://file/` URI scheme, with a fallback tooltip showing `code --goto` command and Copy button.

## Key files modified
- `dashboard/.planning/physproof-studio/js/editor-island.js` — 4 new exports: getDeclarationLines (regex scanner), addGutterDecorations (createDecorationsCollection), setupGutterClickHandler (URI + fallback tooltip), refreshGutterDecorations (convenience wrapper). Auto-refresh on marker changes and file open.
- `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` — 4 wasm-bindgen extern declarations + setup_gutter_click_handler call in EditorIsland initialization
- `dashboard/.planning/physproof-studio/index.html` — CSS style block for .vscode-link-gutter-icon with SVG data URI (opacity 0.3 → 0.8 on hover)

## Results
- All acceptance criteria verified via grep
- T-06-08 threat mitigation: safe path regex validation before URI construction
- Human verification: approved

## Deviations
1. Worktree merge collision with parallel session 179 — reset to clean state and re-applied 06-03 changes inline instead of using worktree commit

## Self-Check: PASSED
- [x] 4 JS exports present in editor-island.js
- [x] CSS with SVG data URI in index.html (3 occurrences of vscode-link-gutter-icon)
- [x] 4 Rust wasm-bindgen declarations in editor_island.rs
- [x] setup_gutter_click_handler called in EditorIsland initialization
- [x] Human verification approved
