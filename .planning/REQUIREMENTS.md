# Requirements: PhysProof Dashboard v4.0

**Defined:** 2026-03-25
**Core Value:** Fast, readable, usable on any device — the public face of PhysProof

## v4.0 Requirements

### Rendering

- [x] **RENDER-01**: Clicking "Paper" link in node detail panel opens a wide modal with the mathematical paper rendered in KaTeX with academic typography
- [x] **RENDER-02**: Papers display theorem/definition/proof/lemma environments with CSS auto-numbering and proper visual styling (indentation, italic theorem body, tombstone for QED)
- [x] **RENDER-03**: Paper body text renders in Latin Modern Roman font for academic readability
- [ ] **RENDER-04**: Long proof blocks are collapsible — user can click to expand/collapse individual proofs
- [x] **RENDER-05**: KaTeX auto-render processes `$...$` (inline) and `$$...$$` (display) delimiters throughout the paper HTML

### Generation

- [ ] **GEN-01**: Running `make papers` generates PhD-level mathematical papers for all graph nodes using Claude Opus API
- [ ] **GEN-02**: Each paper has three-depth structure: physics intuition (expository) → theorem statements with proof sketches (survey) → full mathematical arguments (full proofs where proved, open problems where sorry)
- [ ] **GEN-03**: A canonical notation table is injected into every generation prompt ensuring consistent mathematical notation across all 88+ papers
- [ ] **GEN-04**: Sorry'd theorems are rendered as structured "Open Problem" sections with difficulty rating, attempt history, and suggested strategies from sorry-db
- [ ] **GEN-05**: Papers include cross-references to related papers in the collection (clickable links to other node papers)
- [ ] **GEN-06**: Papers include a bibliography section populated from REFERENCES blocks in the Lean source files

### Pipeline

- [ ] **PIPE-01**: `make papers` is a standalone command independent of `make end` (API failures never block commits)
- [x] **PIPE-02**: Generated papers are stored in Cloudflare KV with `paper:<path>` keys, served via `/api/paper?path=...` endpoint
- [ ] **PIPE-03**: Content hash caching — papers are only regenerated when their source Lean file, references, or sorry-db status changes
- [ ] **PIPE-04**: Incremental generation — `make papers` generates only papers whose source changed, not all 88+ every run

## Previous Milestones

<details>
<summary>v3.0 Research Documentation (12 requirements — all complete)</summary>

- [x] **REF-01**: Structured REFERENCES comment blocks in lean files
- [x] **REF-02**: Reference scanner extracts JSON from lean files
- [x] **REF-03**: Scanner integrated with `make end` pipeline
- [x] **REF-04**: References stored in KV via `/api/references`
- [x] **REF-05**: Node detail panel displays typed reference badges
- [x] **REF-06**: AI-generated narratives via Claude Opus
- [x] **REF-07**: `make narratives` standalone command
- [x] **REF-08**: Narratives cached in KV and displayed in detail panel
- [x] **FIX-01**: Graph blank space fix
- [x] **OG-01**: Dynamic OG preview image
- [x] **FONT-01**: Self-hosted fonts
- [x] **TOUCH-01**: Touch pan/zoom on SVG graph

</details>

## Future Requirements

- Equation numbering with cross-references within papers
- Notation index aggregated across all papers
- Dependency mini-graphs embedded in papers
- Sticky section navigation sidebar for long papers
- PDF export via server-side rendering
- DOI metadata enrichment via CrossRef API
- Reference search/filter across all nodes

## Out of Scope

| Feature | Reason |
|---------|--------|
| Server-side PDF generation | Papers are HTML+KaTeX only — keeps Worker simple |
| Hand-authored papers | All content is AI-generated from Lean source |
| Real-time generation in Worker | Pre-generated via `make papers` (30-60s per paper) |
| MathJax or Typst | KaTeX already loaded for blueprints, no second engine |
| Replacing blueprints/narratives | Papers complement both as a third content layer |
| Framework migration | Vanilla JS Worker is working well |

## Traceability

| Requirement | Phase | Plan | Status |
|-------------|-------|------|--------|
| RENDER-01 | Phase 12 | — | Pending |
| RENDER-02 | Phase 12 | — | Pending |
| RENDER-03 | Phase 12 | — | Pending |
| RENDER-04 | Phase 14 | — | Pending |
| RENDER-05 | Phase 12 | — | Pending |
| GEN-01 | Phase 13 | — | Pending |
| GEN-02 | Phase 13 | — | Pending |
| GEN-03 | Phase 13 | — | Pending |
| GEN-04 | Phase 13 | — | Pending |
| GEN-05 | Phase 14 | — | Pending |
| GEN-06 | Phase 13 | — | Pending |
| PIPE-01 | Phase 13 | — | Pending |
| PIPE-02 | Phase 12 | — | Pending |
| PIPE-03 | Phase 13 | — | Pending |
| PIPE-04 | Phase 13 | — | Pending |

**Coverage:**
- v4.0 requirements: 15 total
- Mapped to phases: 15
- Unmapped: 0

---
*Requirements defined: 2026-03-25*
