# Requirements: PhysProof Dashboard v3.0

**Defined:** 2026-03-20
**Core Value:** Fast, readable, and usable on any device -- linking formal proofs to their scientific foundations

## v3.0 Requirements

### Research Documentation

- [x] **REF-01**: Lean files use structured REFERENCES comment blocks with typed entries (PAPER, EXPERIMENT, TEXTBOOK, OPEN) and relevance text
- [x] **REF-02**: Reference scanner script extracts REFERENCES from all lean files and outputs structured JSON
- [x] **REF-03**: Scanner integrates with `make end` pipeline (runs after sorry-scan, before dashboard sync)
- [x] **REF-04**: References stored in KV and served via existing `/api/references` endpoint
- [x] **REF-05**: Node detail panel displays typed reference badges with clickable links and relevance text
- [x] **REF-06**: AI-generated narrative (Claude Opus 4.6) connects each file's formalization to its research references
- [x] **REF-07**: Narratives generated via separate `make narratives` command (not inside `make end`)
- [x] **REF-08**: Generated narratives cached in KV and displayed in node detail panel

### Polish

- [x] **FIX-01**: Graph view has no blank space gap on the left side
- [x] **OG-01**: OG preview image shows current proof stats
- [x] **FONT-01**: Critical fonts self-hosted (no Google Fonts CDN dependency)
- [x] **TOUCH-01**: SVG graph supports touch pan/zoom on mobile and tablet

## Future Requirements

### Research Documentation (v3.1+)

- **REF-09**: DOI metadata enrichment via CrossRef API (auto-fill author/year/title)
- **REF-10**: Reference search/filter in dashboard (find all nodes citing a specific paper)
- **REF-11**: Reference graph visualization (papers -> lean files bipartite graph)

## Out of Scope

| Feature | Reason |
|---------|--------|
| Runtime AI narrative generation in browser | Workers have 30s CPU limit; build-time caching is the correct pattern |
| workers-og/satori for PNG OG images | 500KB+ bundle size increase for minimal benefit; SVG works on most platforms |
| Framework migration (React, Svelte) | Vanilla JS Worker is simpler and working well |
| New API endpoints for external integrations | Existing API surface is sufficient |
| Inline base64 WOFF2 font embedding | Cloudflare Fonts is simpler if available; fallback only if CF Fonts doesn't work with Workers |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| REF-01 | Phase 09 | Complete |
| REF-02 | Phase 09 | Complete |
| REF-03 | Phase 09 | Complete |
| REF-04 | Phase 09 | Complete |
| REF-05 | Phase 10 | Complete |
| REF-06 | Phase 11 | Complete |
| REF-07 | Phase 11 | Complete |
| REF-08 | Phase 11 | Complete |
| FIX-01 | Phase 10 | Complete |
| OG-01 | Phase 10 | Complete |
| FONT-01 | Phase 10 | Complete |
| TOUCH-01 | Phase 10 | Complete |

**Coverage:**
- v3.0 requirements: 12 total
- Mapped to phases: 12
- Unmapped: 0

---
*Requirements defined: 2026-03-20*
*Last updated: 2026-03-20 after roadmap creation*
