# Research Summary: v3.0 Research Documentation Integration

**Domain:** Dashboard feature development -- linking formal proofs to scientific references
**Researched:** 2026-03-20
**Overall confidence:** HIGH (all findings from direct codebase analysis)

## Executive Summary

The PhysProof dashboard v3.0 milestone adds structured research documentation to the existing proof dependency graph. The core question -- "how does reference data flow from lean files to the dashboard detail panel?" -- has a clear answer because the existing architecture already provides most of the plumbing.

The sorry-scan pipeline already extracts `-- REFERENCE:` comments from 47 lean files (159 total occurrences) and stores them per-sorry in `.sorry-db`. The `@dashboard` blocks already contain `ref`, `url`, and `links[]` fields rendered in the detail panel (651 typed links across 83 nodes). The `/api/references` endpoint already exists in the Worker routes but is currently unpopulated. The client already fetches `refData` lazily and matches it to nodes by file path.

What is missing is: (1) a structured comment format for file-level scientific references (vs. sorry-level inline comments), (2) a scanner to extract them into `.references-db`, (3) pipeline integration to push this data through `/api/sync` to the `references` KV key, and (4) enhanced detail panel rendering with typed badges and auto-linking for DOIs/arXiv IDs.

The architecture is straightforward because it follows the exact same pattern as every other data source in the pipeline: scan lean files with a Python script, write a JSON sidecar file, include it in the sync payload, store in KV, fetch on client, render in detail panel. No new APIs, no new KV bindings, no framework changes needed.

## Key Findings

**Stack:** No new dependencies needed. Python for scanning, vanilla JS for rendering, existing esbuild + Cloudflare Worker infrastructure.

**Architecture:** Four-phase build order: (1) format + scanner, (2) pipeline plumbing, (3) dashboard rendering, (4) optional AI narratives. Each phase independently testable.

**Critical pitfall:** Do not run AI narrative generation inside `make end`. The pipeline must complete in < 60 seconds. Narrative generation is slow and should be a separate, optional command.

## Implications for Roadmap

Based on research, suggested phase structure:

1. **Reference Format + Scanner** - Define the `/- REFERENCES ... -/` block format and write `scripts/scan-references.py`. Ship REFERENCES blocks for 5-10 key files as examples. Integrate scanner into `end-session.sh` as step 1.5 (between sorry-scan and vacuous check).
   - Addresses: Structured reference extraction
   - Avoids: Over-engineering the format (keep it key-value, no DSL)

2. **Pipeline + KV Integration** - Modify `push-dashboard.sh` to include `.references-db` in sync payload. Modify `/api/sync` handler to store in `references` KV key. Verify `/api/references` returns data.
   - Addresses: Data availability on the dashboard
   - Avoids: Bloating `current-state` KV key (use separate `references` key)

3. **Dashboard Rendering** - Enhance `renderDetail()` in `shell.js` to show structured references with type badges (paper/textbook/experiment/open), auto-linked DOIs and arXiv IDs, and relevance text. Mobile-responsive.
   - Addresses: User-visible feature delivery
   - Avoids: Breaking existing reference display (additive, not replacement)

4. **AI Narratives (optional)** - Generate explanatory text connecting formalizations to their scientific context. Run as separate `make narratives` command, cache in KV.
   - Addresses: "Why does this math matter?" question for non-specialist readers
   - Avoids: Blocking make end pipeline with AI generation

**Phase ordering rationale:**
- Phase 1 has no dependencies on dashboard code -- can be developed and tested with just `python3 scripts/scan-references.py && cat .references-db | python3 -m json.tool`
- Phase 2 requires Phase 1 output (.references-db) but is a small change to two existing scripts
- Phase 3 requires Phase 2 (needs data in KV) and is the largest phase (detail panel HTML generation)
- Phase 4 is fully optional and can be deferred to a later milestone

**Research flags for phases:**
- Phase 1: Standard patterns, no research needed (regex parsing of structured comments)
- Phase 2: Standard patterns, no research needed (JSON plumbing)
- Phase 3: May need research on auto-linking strategies (DOI resolution, arXiv API for metadata enrichment)
- Phase 4: Needs research on narrative generation approach (LLM API, caching strategy, cost)

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | No new tech, all existing infrastructure |
| Features | HIGH | Clear from PROJECT.md requirements |
| Architecture | HIGH | Follows established patterns in codebase |
| Pitfalls | HIGH | Identified from direct code analysis of pipeline timing |

## Gaps to Address

- AI narrative generation approach (Phase 4) not fully specified -- needs its own research when that phase begins
- No analysis of DOI metadata enrichment APIs (CrossRef, DataCite) -- may be useful for Phase 3
- Touch pan/zoom and graph blank space fix are carryover items not researched here (separate concerns)
