---
name: science-audit
description: Unified scholarly literature, full-text JATS XML / arXiv TeX source, and molecular/proteomics/genomics audit workflow for PhysProof. Use when verifying experimental values in PhysProof/Validation/*Test.lean, resolving conflicting secondary-literature citations, auditing /- REFERENCES -/ blocks, or grounding biological/symbiogenesis/neuroscience/physical-chemistry claims in primary sources. Do not use for pure Lean tactic proofs that do not reference external literature or empirical benchmarks.
---

# Science Audit & Primary-Source Verification Skill

## When to Use / Don't Use

- **Use when:**
  - Auditing or updating experimental constants, uncertainties, or mutual-information / thermodynamic bounds in `PhysProof/Validation/*Test.lean` (e.g., [`CollectiveComputationTest.lean`](file:///home/mischa/projects/PhysProof/PhysProof/Validation/CollectiveComputationTest.lean), [`SolarComputeTest.lean`](file:///home/mischa/projects/PhysProof/PhysProof/Validation/SolarComputeTest.lean), [`COVibrationTest.lean`](file:///home/mischa/projects/PhysProof/PhysProof/Validation/COVibrationTest.lean)).
  - Resolving conflicting figures in secondary literature by pulling full-text JATS XML (Europe PMC / PMC BioC) or TeX e-print source bundles (`export.arxiv.org/e-print/`).
  - Enriching or auditing `/- REFERENCES -/` blocks and `Papers/*/paper.md` bibliographies via [`scripts/enrich-references.py`](file:///home/mischa/projects/PhysProof/scripts/enrich-references.py) while enforcing the session-738 anti-graft title-check guard.
  - Auditing molecular, symbiogenesis, viral domestication (`Arc`/`dArc1`/`Syncytin-A`), or nitroplast (`UCYN-A` / *Candidatus* Atelocyanobacterium thalassa) claims using the installed `science` plugin's Tier 1 & Tier 2 tools (`uniprot-database`, `ncbi-sequence-fetch`, `interpro-database`, `quickgo-database`, `pubchem-database`).
- **Don't use when:**
  - Closing pure mathematical or structural Lean 4 `sorry`s that have no empirical benchmark or external citation dependency.

## Prerequisites & Safe Credential Check

1. **Verify `uv` availability:**
   ```bash
   uv --version
   ```
2. **Zero-leak credential check (per `credentials` skill):**
   Never print `.env` files (`cat ~/.env` or `printenv` is forbidden). Check presence only via `grep -sq`:
   ```bash
   for var in USER_EMAIL NCBI_API_KEY OPENALEX_API_KEY S2_API_KEY; do
     grep -sq "^${var}=" ~/.env /home/mischa/projects/PhysProof/.env 2>/dev/null \
       && echo "$var: SET" || echo "$var: UNSET (using polite-pool fallback)"
   done
   ```
   [`scripts/scholarly-search.py`](file:///home/mischa/projects/PhysProof/scripts/scholarly-search.py) automatically paces requests across processes via `fcntl.flock` (`/tmp/physproof-rate-*.lock`) and `time.monotonic()`.

## Core Workflow

### Step 1: Multi-Source Identifier Resolution
Resolve every target paper across all 7 scholarly sources (`s2`, `arxiv`, `crossref`, `openalex`, `europepmc`, `pubmed`, `biorxiv`) to obtain its canonical `DOI`, `PMID`, `PMCID`, `arXiv ID`, and `OpenAlex Work ID`:
```bash
python3 scripts/scholarly-search.py lookup "10.1073/pnas.1315642110" --json
python3 scripts/scholarly-search.py lookup "PMID:29328916" --json
python3 scripts/scholarly-search.py lookup "arXiv:1201.0198" --json
```
For raw unlinked citations (`journal|year|volume|first_page|author_name|key|`), use NCBI's `ecitmatch.cgi`:
```bash
python3 scripts/scholarly-search.py match-citations "PNAS|2013|110|16301|Dubuis|dubuis2013|"
```

### Step 2: Primary Full-Text & TeX Source Extraction
Never rely on secondary summaries when primary full text is available:
1. **Europe PMC / PMC BioC JATS XML -> Structured Text (sections, figures, tables):**
   ```bash
   python3 scripts/scholarly-search.py fulltext "PMC3799354" --json
   ```
2. **arXiv E-Print TeX Source Bundle (for exact LaTeX equations, macros, and tables):**
   ```bash
   python3 scripts/scholarly-search.py download-source "arXiv:1201.0198" -o /tmp/arxiv_src_1201_0198
   ```
3. **Magic-Byte Verified PDF Download (`%PDF-` checked across Europe PMC, arXiv, and OpenAlex `locations[]`):**
   ```bash
   python3 scripts/scholarly-search.py download-pdf "PMC3799354" -o /tmp/paper.pdf
   ```

### Step 3: Cross-Database Biological & Molecular Grounding (Tier 2 Bridge)
When auditing biological computation, symbiogenesis (`Papers/heritable-whole/`), or molecular benchmarks (`PhysProof/Validation/COVibrationTest.lean`):
1. **PubMed Entrez ELink (`pubmed -> protein / gene / taxonomy / structure`):**
   ```bash
   python3 scripts/scholarly-search.py elink "29328916" --discover
   python3 scripts/scholarly-search.py elink "29328916" --db protein
   ```
2. **UniProt / InterPro / QuickGO / NCBI Sequence Fetch (via `science` plugin scripts):**
   - **UniProt (`uniprot-database`):**
     ```bash
     uv run /home/mischa/.gemini/config/plugins/science/skills/uniprot_database/scripts/uniprot_tools.py search --query "gene:ARC AND organism_id:9606" --reviewed
     ```
   - **InterPro Domain Architecture (`interpro-database`):**
     ```bash
     uv run /home/mischa/.gemini/config/plugins/science/skills/interpro_database/scripts/interpro_client.py entry IPR001878
     ```
   - **QuickGO Evidence-Code Audit (`quickgo-database`, distinguishing experimental `ECO:0000269` from electronic `ECO:0000501`):**
     ```bash
     uv run /home/mischa/.gemini/config/plugins/science/skills/quickgo_database/scripts/quickgo_tool.py annotations --gene-product-id UniProtKB:Q7L622
     ```

### Step 4: Reference Hygiene & Anti-Graft Verification
Before committing any citation or `/- REFERENCES -/` update:
1. Run deterministic self-tests on both scholarly tools:
   ```bash
   python3 scripts/scholarly-search.py --self-test
   python3 scripts/enrich-references.py --self-test
   ```
2. Run the offline untitled-enrichment blast-radius audit to ensure zero surname-only or topic-keyword mis-grafts (`MIN_TITLE_DICE = 0.60`, `MIN_TITLE_TOKENS = 2`):
   ```bash
   python3 scripts/enrich-references.py --audit-untitled
   ```
3. If any Lean file under `PhysProof/` was updated, verify compilation with `LAKE_NO_EMIT=1`:
   ```bash
   LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Validation.CollectiveComputationTest
   ```
