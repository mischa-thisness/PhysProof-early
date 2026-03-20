# Domain Pitfalls: v3.0 Research Documentation

**Domain:** Integrating reference scanning into an existing build pipeline and dashboard
**Researched:** 2026-03-20

## Critical Pitfalls

Mistakes that would cause rework or break existing functionality.

### Pitfall 1: AI Generation in make end Pipeline
**What goes wrong:** Adding LLM-based narrative generation as a step in `end-session.sh`. The pipeline currently runs 11 steps in ~30-60 seconds. An AI generation step could add 30-120 seconds per file, making session end take 10+ minutes. If the API is down or rate-limited, the pipeline fails entirely.
**Why it happens:** The PROJECT.md says "generated at build/sync time, cached" -- easy to interpret as "run during make end."
**Consequences:** Every session end becomes painfully slow. Pipeline failures block git commits and dashboard sync. Developers stop running make end.
**Prevention:** Make AI narrative generation a separate command (`make narratives`), never a pipeline step. Run it manually or on a cron, not in the critical path.
**Detection:** Pipeline taking > 90 seconds is a red flag.

### Pitfall 2: Breaking Existing Reference Display
**What goes wrong:** Replacing the existing reference rendering in `renderDetail()` instead of augmenting it. The current panel already shows: (a) `node.ref` + `node.url` as primary source, (b) `node.links[]` as typed badges, (c) `matchedSources` from `refData`. If new code replaces rather than adds to this, 651 existing links and 83 primary references vanish.
**Why it happens:** Developer reads "add structured references" and rewrites the entire References section.
**Consequences:** All existing manually-curated @dashboard links disappear from the UI.
**Prevention:** The new REFERENCES block data is a FOURTH source in the rendering order, not a replacement. Existing rendering code stays, new code appends below it.
**Detection:** After deployment, click any node and verify existing links still appear.

### Pitfall 3: Sync Payload Size Explosion
**What goes wrong:** Including full reference data in the `current-state` KV key alongside sorry-db. The `push-dashboard.sh` script has a 5MB guard (line 118). If references grow to 200-300KB and sorry-db is already ~200KB with CLAUDE.md at ~50KB, we're getting close to limits.
**Why it happens:** Adding references to the main sync payload seems simpler than using a separate KV key.
**Consequences:** Sync starts failing intermittently, or works now but breaks when more files get REFERENCES blocks.
**Prevention:** Store references in the separate `references` KV key via `/api/sync`. The endpoint already exists. The client already fetches it separately.
**Detection:** Monitor `push-dashboard.sh` payload size output.

## Moderate Pitfalls

### Pitfall 4: Comment Block Parsing Fragility
**What goes wrong:** The regex for `/- REFERENCES ... -/` blocks interacts badly with Lean's nested block comments. Lean allows `/- ... /- ... -/ ... -/` nesting. If a REFERENCES block contains a nested comment (unlikely but possible), the regex `r'/- REFERENCES\s*\n(.*?)-/'` with DOTALL would match incorrectly.
**Prevention:** Use the same nesting-aware parser approach as `extract_code()` in sorry-scan.sh (character-level scanning with depth tracking). Or, simpler: match `/- REFERENCES` then count nesting depth until the matching `-/` is found.

### Pitfall 5: Duplicate Reference Data
**What goes wrong:** The same reference appears in three places: (a) `@dashboard links:` block, (b) `-- REFERENCE:` comment on a sorry, (c) `/- REFERENCES ... -/` block. The detail panel shows all three, creating visual noise.
**Prevention:** The scanner should note overlap. The renderer should deduplicate by matching DOI or title similarity. At minimum, group all three sources under a single "References" heading with clear provenance labels (source vs. literature vs. cited by).

### Pitfall 6: Empty/Malformed REFERENCES Blocks
**What goes wrong:** A REFERENCES block with typos, missing colons, wrong indentation, or unknown types causes the scanner to silently skip entries or crash.
**Prevention:** The scanner should report warnings for malformed entries (to stderr, not failing the pipeline). Include a `--lint` mode that reports all parsing issues. Add a few REFERENCES blocks to existing files as canonical examples.

### Pitfall 7: KV Key Not Updated After Format Change
**What goes wrong:** The `references` KV key has old-format data (e.g., `{ sources: [] }` from a previous attempt). The client code expects new-format data (e.g., `{ files: {...} }`). Rendering breaks silently.
**Prevention:** The scanner + sync should always write the complete `.references-db`, and `/api/sync` should always overwrite the `references` KV key. Include a `version` field in the JSON for future format migrations.

## Minor Pitfalls

### Pitfall 8: arXiv ID Format Variations
**What goes wrong:** arXiv IDs have two formats: old (`hep-th/9905111`) and new (`1502.04573`). Auto-linking that only handles the new format misses older papers common in mathematical physics.
**Prevention:** Handle both formats: `/^\d{4}\.\d{4,5}(v\d+)?$/` for new, `/^[a-z-]+\/\d{7}$/` for old.

### Pitfall 9: Mobile Rendering of Long Reference Lists
**What goes wrong:** A file with 10+ references produces a very long detail panel section on mobile (< 600px width). Scrolling past references to see sorrys becomes tedious.
**Prevention:** Collapse the references section by default when there are more than 5 entries. Add a "Show all N references" toggle. Or move references below the sorry list in the rendering order since sorrys are the primary actionable content.

### Pitfall 10: Scanner Performance with Large Files
**What goes wrong:** Some lean files are 500+ lines with complex comment structures. A naive regex pass over all files adds startup time to `make end`.
**Prevention:** Not actually a concern at current scale (47 files with references, < 1s total). But design the scanner to skip files with no `/- REFERENCES` marker early (single-pass grep check before full parsing).

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| REFERENCES format design | Over-engineering (nested structures, inline markup) | Keep it flat key-value. The `relevance:` field is plain text. |
| Scanner script | Fragile regex for nested comments | Use character-level depth tracking or rely on `/- REFERENCES` always being top-level (not nested inside another comment) |
| Pipeline integration | Blocking make end on scanner failure | Wrap in `|| true`, log warnings only |
| push-dashboard.sh modification | Payload too large | Use separate `references` KV key, not embedded in current-state |
| Detail panel rendering | Replacing existing links instead of augmenting | Additive change: new section AFTER existing links |
| AI narratives | Running in pipeline, slow API, high cost | Separate `make narratives` command, never in make end |
| Auto-linking | Missing old arXiv format, broken DOI URLs | Handle both arXiv formats, validate DOI pattern before linking |

## Sources

- `scripts/end-session.sh` analysis: 11 steps, 30-60 second runtime target
- `scripts/push-dashboard.sh` analysis: 5MB payload guard at line 118
- `scripts/sorry-scan.sh` analysis: character-level comment parser (lines 179-217)
- `dashboard/src/html/shell.js` analysis: existing reference rendering (lines 2525-2590)
- `dashboard/src/api/routes.js` analysis: `/api/references` endpoint (lines 132-135)
- arXiv ID format: https://info.arxiv.org/help/arxiv_identifier.html
