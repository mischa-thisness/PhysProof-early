# Technology Stack: v3.0 Research Documentation

**Project:** PhysProof Dashboard v3.0
**Researched:** 2026-03-20

## Recommended Stack

No new dependencies. The entire feature set builds on existing infrastructure.

### Existing Infrastructure (Unchanged)

| Technology | Version | Purpose | Status |
|------------|---------|---------|--------|
| Cloudflare Worker | ES2022 | Dashboard backend + SPA serving | Existing |
| Cloudflare KV | N/A | Data storage (sorry-db, sessions, references) | Existing |
| esbuild | ^0.25.12 | Module bundling (23 ES modules -> single worker) | Existing |
| Vanilla JS (ES5 browser) | N/A | Client-side rendering in shell.js | Existing |
| Python 3 | 3.x | Scanner scripts (sorry-scan, reference-scan) | Existing |
| CSS custom properties | N/A | Theming via `light-dark()` | Existing |

### New Components (No New Dependencies)

| Component | Language | Purpose | Why No New Dep |
|-----------|----------|---------|---------------|
| `scripts/scan-references.py` | Python 3 | Parse REFERENCES blocks from .lean files | Regex + json stdlib only |
| `.references-db` | JSON | Cached reference data | File format, not a dependency |
| Detail panel reference renderer | Vanilla JS | Render structured refs with badges | Inline in shell.js |
| Auto-linker for DOI/arXiv | Vanilla JS | Convert IDs to clickable links | Simple string replacement |

### Why No New Dependencies

The reference scanner is pure regex over text files -- the same approach used by `sorry-scan.sh`, `detect-vacuous.py`, `audit-scan.sh`, and every other scanner in the project. Python's `re`, `json`, `glob`, and `os` modules are all that's needed.

The dashboard rendering is vanilla JS string concatenation in shell.js's `renderDetail()` function -- the same approach used for sorrys, audit findings, documentation, and existing links. No template engine, no component framework.

Auto-linking DOIs and arXiv IDs is simple pattern matching:
- DOI: `10.XXXX/...` -> `https://doi.org/10.XXXX/...`
- arXiv: `XXXX.XXXXX` -> `https://arxiv.org/abs/XXXX.XXXXX`
- ISBN: render as-is (no standard URL format, but could link to WorldCat)

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Reference format | Lean block comments `/- REFERENCES ... -/` | YAML frontmatter, separate `.bib` files, JSON sidecar files | Lean block comments keep references co-located with code. BibTeX adds a parser dependency. YAML needs a parser. JSON sidecars scatter across the tree. |
| Scanner language | Python 3 | Lean metaprogram, Node.js, Bash | Python matches all other scanners in the project. Lean metaprograms are slow to compile. Node.js would add a runtime dependency to the scan pipeline. |
| Storage format | Separate `.references-db` JSON | Embed in `.sorry-db`, embed in node `@dashboard` blocks | `.sorry-db` is already large (~200KB). Embedding in nodes duplicates data and couples two concerns. Separate file matches the pattern of `.audit-db`. |
| KV storage | Separate `references` key | Embed in `current-state` | `/api/references` endpoint already exists and is wired in client. Separate key avoids bloating main state payload. |
| Narrative generation | Deferred to Phase 4 / separate command | Inline in scanner, real-time on Worker | Scanner should be fast (< 5s). Worker CPU time is limited (50ms per request on free plan, 30s on paid). Neither is suitable for AI generation. |

## Installation

```bash
# No installation needed. All tools already present.
# Verify:
python3 --version    # Python 3.x (any version with re, json, glob)
cd dashboard && npm run build   # esbuild bundles as before
make deploy          # deploys as before
```

## Sources

- Direct analysis of existing `scripts/` directory (14 Python scripts, all using stdlib only)
- Direct analysis of `dashboard/package.json` (esbuild + wrangler only)
- Direct analysis of `dashboard/wrangler.toml` (single KV namespace binding)
- Cloudflare Worker limits: 25MB KV value size, 128MB Worker size, 50ms CPU (free) / 30s CPU (paid)
