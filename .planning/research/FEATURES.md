# Feature Landscape: v3.0 Research Documentation

**Domain:** Linking formal Lean proofs to scientific literature in a dashboard
**Researched:** 2026-03-20

## Table Stakes

Features required for the v3.0 milestone to be considered complete per PROJECT.md.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Structured REFERENCES blocks in lean files | PROJECT.md active requirement | Medium | Format design + scanner script + example blocks in 5-10 files |
| Reference scanner in make end pipeline | PROJECT.md active requirement | Low | Single step addition to end-session.sh |
| Node detail panel displays references | PROJECT.md active requirement | Medium | Enhance existing renderDetail() in shell.js |
| One-click links for DOIs/arXiv/URLs | PROJECT.md active requirement | Low | Pattern matching + href generation |
| Type badges (paper/textbook/experiment/open) | Implied by "structured REFERENCES blocks" | Low | CSS badge styling already exists in detail panel |

## Differentiators

Features that enhance the experience beyond minimum requirements.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| AI-generated narratives | Explains why formalizations connect to empirical science for non-specialists | High | Requires LLM API, caching, cost management |
| Relevance text per reference | Each reference explains WHY it matters to this file | Low | Just a `relevance:` field in the block format |
| Auto-enrichment from CrossRef/DataCite | Fetch author lists, abstracts, citation counts for DOIs | Medium | Network calls during scan, needs error handling |
| Reference count badges on graph nodes | Visual indicator of how well-documented a node is | Low | Count refs in .references-db, add to node rendering |
| Cross-reference linking | "Also cited in: StonesTheorem.lean, SpectralMeasure.lean" | Low | Inverted index from .references-db |
| Sorry-to-reference linking | Connect individual sorry comments to file-level references | Low | Match sorry `-- REFERENCE:` text against REFERENCES entries |

## Anti-Features

Features to explicitly NOT build.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| BibTeX parser | Adds dependency (Python biblib or custom parser), overkill for 50-200 references | Simple key-value format in Lean comments |
| Real-time narrative generation on Worker | Exceeds Worker CPU limits, unpredictable latency, expensive | Pre-generate and cache narratives |
| Full-text paper display | Copyright issues, massive storage, not our value-add | Link to original sources (arXiv, DOI) |
| Citation graph visualization | Complex UI, niche audience, hard to make useful | Flat list with type badges and relevance text |
| Automated reference discovery | "Find papers related to this file" is unreliable and noisy | Manual curation via REFERENCES blocks |
| Reference editing UI on dashboard | Dashboard is read-only; references live in source control | Edit .lean files directly, scanner picks up changes |

## Feature Dependencies

```
REFERENCES block format definition
    |
    v
scan-references.py (scanner script)
    |
    v
end-session.sh integration (pipeline step)
    |
    v
push-dashboard.sh modification (sync payload)
    |
    v
/api/sync handler modification (KV storage)
    |
    v
renderDetail() enhancement (detail panel rendering)
    |
    +---> Type badges (paper/textbook/experiment/open)
    +---> Auto-linking (DOI, arXiv, URL)
    +---> Relevance text display
    +---> Cross-reference links (optional)

AI narrative generation (independent track)
    |
    v
Narrative display in detail panel
```

## MVP Recommendation

Prioritize:
1. **REFERENCES block format + scanner** -- the foundation everything else depends on
2. **Pipeline integration** -- makes scanner output available to dashboard
3. **Detail panel rendering with type badges + auto-links** -- visible user value
4. **Relevance text display** -- high value, zero additional complexity (just another line in rendering)

Defer:
- **AI narratives**: High complexity, uncertain value. Ship references first, then evaluate whether narratives add enough to justify the work.
- **Auto-enrichment from CrossRef**: Nice-to-have but not needed for MVP. Manual `year:` and `doi:` fields are sufficient.
- **Reference count badges on graph nodes**: Easy but low priority. References are visible in detail panel.

## Sources

- PROJECT.md active requirements section (lines 34-37)
- Existing detail panel rendering analysis (shell.js lines 2297-2660)
- Existing sorry reference data (159 `-- REFERENCE:` comments across 47 files)
- Existing @dashboard link data (651 links across 83 nodes)
