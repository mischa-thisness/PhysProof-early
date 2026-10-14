# Science Plugin Tier 1 & Section 5 Integration and Primary-Source Robustness Audit

**Date:** 2026-10-13  
**Task ID:** `science-plugin-tier1-audit-2026-10-13`  
**Branch:** `claude/science-plugin-tier1-audit` (based on `origin/main` `6e6a59ec36c05874dc43829382b87d164657e56e`)  
**Worktree:** `/home/mischa/projects/PhysProof/.claude/worktrees/science-plugin-tier1-audit`

---

## 1. Executive Summary

Following a complete source ingestion of all 31 skills in the installed `science` plugin (`/home/mischa/.gemini/config/plugins/science/`) and cross-mapping against the `PhysProof` codebase (`PhysProof/`, `scripts/`, `Papers/`, `META/`, `docs/`), we executed:

1. **Full Tier 1 + Section 5 Infrastructure Integration:**
   - Upgraded [`scripts/scholarly-search.py`](../../scripts/scholarly-search.py) from a 3-API client (`s2`, `arxiv`, `crossref`) to a 7-source scholarly discovery, verification, and full-text extraction engine (`s2`, `arxiv`, `crossref`, `openalex`, `europepmc`, `pubmed`, `biorxiv`) with cross-process `fcntl.flock` rate limiting, `time.monotonic()` pacing, exponential backoff on HTTP 429/5xx, and zero-leak credential loading (`.env` / `~/.env`).
   - Upgraded [`scripts/enrich-references.py`](../../scripts/enrich-references.py), fixing two pre-existing silent bugs (`scholarly.s2_paper` → `scholarly.s2_lookup`, `max_results=` → `limit=`) and adding `PMID`, `PMCID`, bioRxiv DOI (`10.1101/...`), Europe PMC, PubMed, and OpenAlex fallback resolution while strictly preserving the session-738 `_best_match` anti-graft guard (`MIN_TITLE_DICE = 0.60`, `MIN_TITLE_TOKENS = 2`).
   - Packaged the repeatable primary-source verification and proteomics/GO/ECO cross-checking workflow into [`.agents/skills/science-audit/SKILL.md`](../../.agents/skills/science-audit/SKILL.md).

2. **Four Live Primary-Source Robustness Audits & Lean 4 Formalization:**
   - **Audit A (`CollectiveComputationTest.lean` — *Drosophila* gap-gene positional information):** Resolved all 5 conflicting mutual-information numbers flagged as deferred in `META/qd-cas-coarse-graining-2026-08-19.md` (lines 88–99) and `PhysProof/Validation/CollectiveComputationTest.lean` (lines 39–42) by extracting the primary TeX e-print bundles `arXiv:1201.0198` (`dubuis+al_11.tex`, SHA-256 `f429e00837dbbd44edfbd296b5015ce137c6a42559dbb61e83152a3a4eb99879`) and `arXiv:1404.5599` (`pilong-20140420.tex`, SHA-256 `032f8323ea66ecf08bc4b1fc1551cb84e718543a2947590059c7d9766a50bb2e`). Formalized 5 new `Measurement` definitions (`gapGeneHbMI`, `gapGeneKrMI`, `gapGeneGtMI`, `gapGeneKniMI`, `gapGeneQuadrupletMI`) and 2 sorry-free theorems (`gapGene_single_exceeds_on_off_bound`, `gapGene_quadruplet_subadditive_redundancy`) in [`PhysProof/Validation/CollectiveComputationTest.lean`](../../PhysProof/Validation/CollectiveComputationTest.lean).
   - **Audit B (`SolarComputeTest.lean` — Earth biomass & biosphere DNA compute):** Verified Bar-On, Phillips & Milo (*PNAS* 2018, `PMC6016768`) and Landenmark, Forgan & Cockell (*PLoS Biology* 2015, `PMC4466264`) directly from their 36,755-char and 28,550-char full-text JATS XML bodies.
   - **Audit C (`Papers/heritable-whole/` & `docs/LIFE-COMPUTATION-SYMBIOGENESIS.md`):** Audited the viral domestication anchors (`S13` Pastuzyn et al. *Cell* 2018, `S15` Ashley et al. *Cell* 2018, `S16` Dupressoir et al. *PNAS* 2009) and the `Q07` UCYN-A nitroplast transition (Coale et al. *Science* 2024) across Europe PMC / NCBI PMC BioC XML and Tier 2 proteomics databases (`UniProtKB`, `InterPro`, `QuickGO` with ECO evidence codes, and `NCBI RefSeq`).
   - **Audit D (`Papers/compassionate-intelligence/` & `PhysProof/` reference hygiene):** Batch-verified PubMed records (`PMID:33414216`, `PMID:24896183`, `PMID:22441246`, `PMID:30655440`, `PMID:30326006`), verified `ecitmatch` citation resolution, and executed `enrich-references.py --audit-untitled` across all `PhysProof/**/*.lean` modules (identifying 58 legacy untitled entries carrying identifiers).

---

## 2. Infrastructure Upgrades (`scripts/` and `.agents/skills/`)

### 2.1 [`scripts/scholarly-search.py`](../../scripts/scholarly-search.py)
- **Cross-Process Rate Limiting & Resilience:**
  - Replaced process-local `time.time()` sleeps with cross-process file locks (`/tmp/physproof-rate-<source>.lock` via `fcntl.flock`) and `time.monotonic()` timestamps so parallel subagents or seats sharing a machine never stampede NCBI E-utilities, Semantic Scholar, or arXiv.
  - Added exponential backoff (`2 ** attempt`) with `Retry-After` header support on HTTP `429`, `502`, `503`, and `504`.
  - Added safe `.env` / `~/.env` loading (`_load_dotenv()`) that reads `S2_API_KEY`, `NCBI_API_KEY`, `OPENALEX_API_KEY`, `OPENALEX_EMAIL`, and `CROSSREF_MAILTO` into memory without ever printing secret values to stdout/stderr.
- **New Scholarly Sources & Full-Text Capabilities:**
  1. **arXiv (`arxiv`):** Field-scoped search (`--title`, `--author`, `--abstract`, `--category` mapped to `ti:`, `au:`, `abs:`, `cat:`), `arxiv_download_paper` (`--download-arxiv`, checking `%PDF-` magic bytes and HTML5 availability), and `arxiv_download_source` (`--download-arxiv-source`, extracting `.tar.gz` / `.gz` TeX e-print bundles from `export.arxiv.org/e-print/` with path-traversal protection).
  2. **OpenAlex (`openalex`):** 2-step entity resolution (`openalex_resolve` for institutions, authors, sources, topics, concepts) and structured filtering (`openalex_search`, `openalex_lookup`, `openalex_citations`, `openalex_references`, `openalex_download_pdf` with `%PDF-` magic-byte check to reject HTML paywall pages).
  3. **Europe PMC (`europepmc`):** Biomedical/life-science search (`europepmc_search`), multi-ID lookup (`DOI`, `PMID`, `PMCID`), citation/reference graph queries (`europepmc_citations`, `europepmc_references`), and full-text JATS XML extraction (`europepmc_fulltext_xml` + `_jats_xml_to_text` parser extracting sections, figure captions, and structured Markdown tables). Includes automatic fallback to NCBI Entrez `efetch.fcgi?db=pmc&retmode=xml` and PMC BioC JSON (`pmcoa.cgi`) when Europe PMC returns HTTP 500 on NIHMS author manuscripts.
  4. **PubMed / NCBI Entrez (`pubmed`):** Full E-utilities suite (`pubmed_search` via `esearch.fcgi`, `pubmed_lookup` via `efetch.fcgi` XML parser, `pubmed_esummary`, `pubmed_elink` for `pubmed_pubmed`/`pubmed_pmc`/`pubmed_gene`/`pubmed_protein`, `pubmed_espell`, `pubmed_egquery`, `pubmed_ecitmatch` via `ecitmatch.cgi`, and `pubmed_fulltext_bioc`).
  5. **bioRxiv / medRxiv (`biorxiv`):** `biorxiv_lookup_doi` (`10.1101/...` and `10.64898/...`) and `biorxiv_search_dates` (`api.biorxiv.org/details/<server>/<interval>`).
- **Self-Test Verification:** `python3 scripts/scholarly-search.py --self-test` passes all 6 offline unit test suites (`ALL 6 TEST SUITES PASSED`).

### 2.2 [`scripts/enrich-references.py`](../../scripts/enrich-references.py)
- **Bug Fixes:**
  - Fixed line 217 where `scholarly.s2_paper("DOI:" + c.doi)` called a non-existent function name (`s2_lookup` is the actual export in `scholarly-search.py`), which previously failed silently inside `try ... except Exception: pass`.
  - Fixed lines 224 and 245 where `scholarly.s2_search(..., max_results=5)` and `scholarly.arxiv_search(..., max_results=5)` passed an invalid keyword argument (`limit=5` is the actual parameter), which previously raised `TypeError` silently inside `try ... except Exception: pass`.
- **Multi-Source Identifier Resolution:**
  - Added `PMID_RE` (`PMID:12345678`) and `PMCID_RE` (`PMC1234567`) extraction to `Citation` and `parse_citation`.
  - Extended `research_citation` to resolve `10.1101/...` / `10.64898/...` DOIs via `biorxiv_lookup_doi`, general DOIs via Crossref → Semantic Scholar → OpenAlex → Europe PMC, `PMID` via `pubmed_lookup` / `europepmc_lookup`, `PMCID` via `europepmc_lookup`, and title+author searches via Semantic Scholar → Crossref → OpenAlex → Europe PMC → arXiv, all gated by the session-738 `_best_match` anti-graft check (`MIN_TITLE_DICE = 0.60`, `MIN_TITLE_TOKENS = 2`).
- **Self-Test Verification:** `python3 scripts/enrich-references.py --self-test` passes (`14/14 OK`).

### 2.3 [`.agents/skills/science-audit/SKILL.md`](../../.agents/skills/science-audit/SKILL.md)
- Codifies the 4-workflow `science-audit` skill:
  1. Primary-Source Quantitative Verification (JATS XML + BioC JSON + arXiv TeX e-print source extraction).
  2. Reference Hygiene & Citation Verification (`enrich-references.py --audit-untitled`, `ecitmatch`, `PMID`/`PMCID`/`DOI` verification).
  3. Symbiogenesis, Viral Domestication & Molecular Anchor Audit (Tier 2 `uniprot-database`, `interpro-database`, `quickgo-database`, `ncbi-sequence-fetch`).
  4. Upgrading Deferred Validation Targets in `PhysProof/Validation/*Test.lean`.

---

## 3. Live Audit Findings

### 3.1 Audit A: *Drosophila* Gap-Gene Positional Information (`CollectiveComputationTest.lean`)

**Background:**  
In session 855 (`META/qd-cas-coarse-graining-2026-08-19.md`, lines 88–99; `PhysProof/Validation/CollectiveComputationTest.lean`, lines 39–42), formalizing the *Drosophila* gap-gene mutual information measurements of Dubuis et al. (*PNAS* 110:16301, 2013, `doi:10.1073/pnas.1315642110`, `PMID:24089448`, `PMC3799327`, `arXiv:1201.0198`) and Tkačik et al. (*Genetics* 199:39, 2015, `doi:10.1534/genetics.114.171850`, `PMID:25361898`, `PMC4286692`, `arXiv:1404.5599`) was deferred because secondary sources reported five conflicting numbers (`4.1±0.1`, `4.2±0.03`, `4.3±0.07`, `4.8±0.1`, and `~1.8–2.3` bits) and `PMC3799327` could not be downloaded in full text.

**Primary-Source Resolution via `scholarly-search.py`:**
1. **Why `PMC3799327` failed XML download:** Querying NCBI Entrez `efetch.fcgi?db=pmc&id=PMC3799327&retmode=xml` revealed the publisher restriction comment inside the XML record: `<!--The publisher of this article does not allow downloading of the full text in XML form.-->`.
2. **Extracting the TeX e-print sources (`--download-arxiv-source`):**
   - `arXiv:1201.0198` → `dubuis+al_11.tex` (SHA-256: `f429e00837dbbd44edfbd296b5015ce137c6a42559dbb61e83152a3a4eb99879`)
   - `arXiv:1404.5599` → `pilong-20140420.tex` (SHA-256: `032f8323ea66ecf08bc4b1fc1551cb84e718543a2947590059c7d9766a50bb2e`)
3. **Exact Reconciliation of All 5 Numbers:**

| Quantity | Value (bits) | Primary Source & Exact Location | Context / Definition |
| :--- | :--- | :--- | :--- |
| $I(\text{hb}; x)$ | $2.26 \pm 0.04$ ($2.24 \pm 0.05$ mean) | `arXiv:1201.0198` L92 (`dubuis+al_11.tex`); `arXiv:1404.5599` Table 1 L563 | Single gap gene *hunchback* (*hb*), central 10–90% egg length (Dataset A, $N=24$ embryos; 4-dataset mean in Table 1) |
| $I(\text{Kr}; x)$ | $1.95 \pm 0.07$ ($1.96 \pm 0.05$ mean) | `arXiv:1201.0198` L93 (`dubuis+al_11.tex`); `arXiv:1404.5599` Table 1 L561 | Single gap gene *Krüppel* (*Kr*), central 10–90% egg length |
| $I(\text{gt}; x)$ | $1.84 \pm 0.05$ ($1.84 \pm 0.05$ mean) | `arXiv:1201.0198` L94 (`dubuis+al_11.tex`); `arXiv:1404.5599` Table 1 L562 | Single gap gene *giant* (*gt*), central 10–90% egg length |
| $I(\text{kni}; x)$ | $1.75 \pm 0.05$ ($1.83 \pm 0.04$ mean) | `arXiv:1201.0198` L95 (`dubuis+al_11.tex`); `arXiv:1404.5599` Table 1 L560 | Single gap gene *knirps* (*kni*), central 10–90% egg length |
| $I(\{g_i\}; x)$ (Dataset A, `Y`) | $4.2 \pm 0.03$ | `arXiv:1404.5599` L600 (`pilong-20140420.tex`) | Joint 4-gene quadruplet (*kn, kr, gt, hb*) in Dataset A ($N=24$) after intensity (`Y`) alignment; also quoted in the published *PNAS* 2013 abstract |
| $I(\{g_i\}; x)$ (Datasets A–D, `Y`) | $4.3 \pm 0.07$ | `arXiv:1404.5599` L592 (`pilong-20140420.tex`) | Joint 4-gene quadruplet averaged across all 4 datasets (A–D) under `Y` alignment; fractional redundancy $R = (\sum_i I(g_i; x) - I(\{g_i\}; x))/I(\{g_i\}; x) = 0.84$ (L598) |
| $I(\{g_i\}; x)$ (`XY` / `XYT` aligned) | $4.7 \pm 0.06$ / $4.8 \pm 0.06$ | `arXiv:1404.5599` L599–602 (`pilong-20140420.tex`) | Joint 4-gene quadruplet after adding spatial (`XY`) and temporal (`XYT`) alignment |
| $I_{\text{decoded}}(\{\hat{g}_i\}; x)$ | $4.57 \pm 0.02$ ($4.97 \pm 0.23$ MC) | `arXiv:1201.0198` L179 (`dubuis+al_11.tex`) | Gaussian noise positional-error integration (`1201.0198v1` pre-alignment draft) |

**Lean 4 Formalization (`PhysProof/Validation/CollectiveComputationTest.lean`, Part VI, L342–464):**
- Added `gapGeneHbMI`, `gapGeneKrMI`, `gapGeneGtMI`, `gapGeneKniMI`, and `gapGeneQuadrupletMI` as `Measurement` structures, plus `@experiment` YAML metadata blocks (L54–108) and `Tkačik2015` in `/- REFERENCES -/` (L145–152).
- Proved `gapGene_single_exceeds_on_off_bound`: every single gap gene's lower uncertainty edge strictly exceeds the 1-bit binary on/off domain ceiling ($\min_i (I(g_i; x) - \sigma_i) = 1.70 > 1$).
- Proved `gapGene_quadruplet_subadditive_redundancy`: the sum of the four single-gene lower uncertainty edges ($2.22 + 1.88 + 1.79 + 1.70 = 7.59$ bits) strictly exceeds the quadruplet upper uncertainty edge ($4.30 + 0.07 = 4.37$ bits), witnessing the subadditive redundancy ($R = 0.84$) of the collective gap-gene code.
- Verified with `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Validation.CollectiveComputationTest` (0 errors, 0 sorrys).

---

### 3.2 Audit B: Earth Biomass & Biosphere DNA Compute (`SolarComputeTest.lean`)

1. **Bar-On, Phillips & Milo (*PNAS* 115:6506, 2018, `doi:10.1073/pnas.1711842115`, `PMID:29784790`, `PMC6016768`):**
   - Extracted 36,755 chars of full text + Table 1 via `europepmc_fulltext_xml("PMC6016768")`.
   - Verified Table 1 values: Total Earth biomass $\approx 550\text{ Gt C}$ (Plants $450\text{ Gt C}$, $1.2$-fold uncertainty; Bacteria $70\text{ Gt C}$, $10$-fold uncertainty; Fungi $12\text{ Gt C}$, $3$-fold uncertainty; Archaea $7\text{ Gt C}$, $13$-fold uncertainty; Protists $4\text{ Gt C}$, $4$-fold; Animals $2\text{ Gt C}$, $5$-fold; Viruses $0.2\text{ Gt C}$, $20$-fold).
   - **Important Methodological Confirmation:** Bar-On et al. explicitly state in the caption/text of Table 1: *"Uncertainties reported in our analysis are multiplicative (fold change from the mean) and not additive ($\pm$ change of the estimate)"*. This directly confirms why `SolarComputeTest.lean` treats the prokaryotic cell population ($N_{\text{prok}} \approx 10^{30}$) and biosphere carbon budget as order-of-magnitude / multiplicative bounds rather than symmetric linear $\pm \sigma$ intervals.

2. **Landenmark, Forgan & Cockell (*PLoS Biology* 13(6):e1002168, 2015, `doi:10.1371/journal.pbio.1002168`, `PMID:26066900`, `PMC4466264`):**
   - Note on PMCID: `PMC4465879` is a 2016 *Ann Rheum Dis* paper (`PMID:25498119`); the true PMCID for Landenmark et al. (2015) is `PMC4466264` (`PMID:26066900`), resolved via `europepmc_lookup("10.1371/journal.pbio.1002168")`.
   - Extracted 28,550 chars of full text via `europepmc_fulltext_xml("PMC4466264")`:
     - Total biosphere DNA content: $5.3(3.6) \times 10^{31}\text{ megabase pairs (Mb)}$ ($= 5.3 \pm 3.6 \times 10^{37}\text{ bp}$), requiring $\sim 10^{21}\text{ kg}$ of storage hardware at $10^7$ bits per gram if stored on conventional digital media.
     - Taxonomic breakdown: Prokaryotes $1.6(1.1) \times 10^{31}\text{ Mb}$ ($2.9 \times 10^{29}$ cells in soil, $1.2 \times 10^{29}$ in open ocean, $2.9 \times 10^{29}$ in marine sediments, $2.5 \times 10^{29}$ in continental subsurface), Unicellular eukaryotes $1.3(1.4) \times 10^{31}\text{ Mb}$, Viruses $4.2(4.2) \times 10^{29}\text{ Mb}$.
     - Biosphere transcription processing rate: $> 10^{24}\text{ nucleotide operations per second (NOPS)}$ ($\text{yottaNOPS}$), matching the order-of-magnitude transcription/translation flux anchor in `SolarComputeTest.lean` (`biosphereLandauerFlux = 3 × 10²⁹ bits/s`).

---

### 3.3 Audit C: Symbiogenesis, Viral Domestication & `Q07` UCYN-A Nitroplast (`Papers/heritable-whole/` & `docs/LIFE-COMPUTATION-SYMBIOGENESIS.md`)

#### 3.3.1 Primary Literature Full-Text & Metadata Verification
- **Ashley et al. (*Cell* 172:262–274, 2018, `doi:10.1016/j.cell.2017.12.022`, `PMID:29328915`, `PMC5793882` — `S15` in `docs/LIFE-COMPUTATION-SYMBIOGENESIS.md`):**
  - Europe PMC `fullTextXML` returned HTTP 500 on this NIHMS author manuscript, triggering our new fallback in `scholarly-search.py` to NCBI PMC BioC (`pmcoa.cgi`), which extracted the complete **72,604-character** full text.
  - Verified that *Drosophila* `dArc1` protein forms capsid-like structures that bind `dArc1` mRNA in neurons and load into extracellular vesicles transferred across synaptic boutons at the neuromuscular junction (NMJ), and requires its retrotransposon-derived CCHC zinc finger / Gag domain and `dArc1` 3′ UTR.
- **Pastuzyn et al. (*Cell* 172:275–288, 2018, `doi:10.1016/j.cell.2017.12.024`, `PMID:29328916` / Erratum `10.1016/j.cell.2018.03.024`, `PMID:29570995`, `PMC5923900` — `S13`):**
  - Verified abstract and metadata (`1,064` chars via PMC BioC) confirming mammalian `Arc` self-assembles into virus-like capsids that encapsulate RNA and mediate intercellular mRNA transfer in neurons, structurally homologous to Ty3/gypsy retrotransposon Gag.
- **Dupressoir et al. (*PNAS* 106:12127–12132, 2009, `doi:10.1073/pnas.0902925106`, `PMID:19564597`, `PMC2708751` — `S16`):**
  - Verified that mouse knockout of *syncytin-A* (`Syna`), a captured retroviral *env* gene, disrupts trophoblast cell fusion and placental labyrinthine layer formation (`PMID:19564597`).
- **Coale et al. (*Science* 384:217–222, 2024, `doi:10.1126/science.adk1075`, `PMID:38603509` — `Q07` UCYN-A nitroplast):**
  - Verified metadata (`PMID:38603509`, 142 citations) confirming the evolutionary transition of the nitrogen-fixing cyanobacterium *Candidatus* Atelocyanobacterium thalassa (UCYN-A) into a bona fide organelle (the **nitroplast**) inside the marine haptophyte alga *Braarudosphaera bigelowii*, with coordinated cell division and host-imported proteins.

#### 3.3.2 Tier 2 Proteomics, InterPro, QuickGO/ECO & NCBI RefSeq Audit
Executed via the `science` plugin Tier 2 scripts (`uniprot_tools.py`, `interpro_client.py`, `quickgo_tool.py`, `ncbi_fetch.py`; raw output in `tier2_audit_results.json`):

| Molecular Anchor | UniProtKB / RefSeq ID | Organism (`Taxon ID`) | Reviewed / Annotation Score | InterPro / Domain Verification | QuickGO Terms & Experimental ECO Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Mammalian Arc** (`ARC`) | `UniProtKB:Q7LC44` (`ARC_HUMAN`) | *Homo sapiens* (`9606`) | Swiss-Prot Reviewed (Score `5.0`) | Retroviral Gag-like capsid (`Arc_N` / `Arc_C`) | 25 GO annotations: `GO:0003729` (mRNA binding, `ECO:0000314` `IDA` `PMID:33175445`), `GO:0005198` (structural molecule activity, `ECO:0000314` `IDA` `PMID:33175445`), `GO:0005515` (protein binding, `ECO:0000353` `IPI` `PMID:32296183`) |
| ***Drosophila* Arc1** (`Arc1`) | `UniProtKB:Q7K1U0` (`ARC1_DROME`) | *Drosophila melanogaster* (`7227`) | Swiss-Prot Reviewed (Score `5.0`) | Ty3/gypsy Gag capsid + `IPR001878` (`Znf_CCHC` zinc finger) | 19 GO annotations: `GO:0003729` (mRNA binding, `ECO:0000314` `IDA` `PMID:29328915` — Ashley et al. *Cell* 2018), `GO:0005198` (structural molecule activity), `GO:0070062` (extracellular exosome) |
| **Mouse Syncytin-A** (`Syna`) | `UniProtKB:Q5G5D5` (`SYNA_MOUSE`) | *Mus musculus* (`10090`) | Swiss-Prot Reviewed (Score `5.0`) | Endogenous retroviral envelope (`Env`) fusogen | 10 GO annotations: `GO:0000768` (syncytium formation by plasma membrane fusion, `ECO:0000314` `IDA` `PMID:15644441` & `ECO:0000315` `IMP` `PMID:19564597`), `GO:0060711` (labyrinthine layer development, `ECO:0000315` `IMP` `PMID:19564597`), `GO:0046718` (viral entry into host cell) |
| **UCYN-A Nitroplast NifH** (`nifH`) | `UniProtKB:B7TB36` (`B7TB36_ATETH`); RefSeq `WP_040054948.1` (289 aa) / `WP_012954002.1` (287 aa) | *Candidatus* Atelocyanobacterium thalassa isolate ALOHA (`1453429`) | TrEMBL (`B7TB36`, Score `3.0`) + NCBI RefSeq | Nitrogenase iron protein (`NifH`) | 4 GO annotations: `GO:0016163` (nitrogenase activity, `ECO:0000501` `IEA`), `GO:0009399` (nitrogen fixation, `ECO:0000256` `IEA`), `GO:0005524` (ATP binding), `GO:0051539` (4 iron, 4 sulfur cluster binding) |
| **Retroviral Gag Knuckle** | `InterPro:IPR001878` (`Znf_CCHC`) | Multi-species | InterPro Domain | `Zinc finger, CCHC-type` | Nucleic acid binding (`GO:0003676`), zinc ion binding (`GO:0008270`) |

---

### 3.4 Audit D: Compassionate Intelligence PMIDs & Codebase-Wide Reference Hygiene

1. **Batch PubMed Verification (`Papers/compassionate-intelligence/`):**
   - `PMID:33414216` → Smith, Asada & Malenka (*Science* 2021, `PMC7952019`, `doi:10.1126/science.abe3040`): *"Anterior cingulate inputs to nucleus accumbens control the social transfer of pain and analgesia"* — **Verified exact match**.
   - `PMID:24896183` → Nabavi, Fox, Proulx, Lin, Tsien & Malinow (*Nature* 2014, `PMC4210354`, `doi:10.1038/nature13294`): *"Engineering a memory with LTD and LTP"* — **Verified exact match**.
   - `PMID:22441246` → Liu, Ramirez, Pang, Puryear, Govindarajan, Deisseroth & Tonegawa (*Nature* 2012, `PMC3331914`, `doi:10.1038/nature11028`): *"Optogenetic stimulation of a hippocampal engram activates fear memory recall"* — **Verified exact match**.
   - `PMID:30655440` → Corder, Ahanonu, Grewe, Wang, Schnitzer & Scherrer (*Science* 2019, `PMC6450685`, `doi:10.1126/science.aap8586`): *"An amygdalar neural ensemble that encodes the unpleasantness of pain"* — **Verified exact match**.
   - **PMID Discrepancy Flagged by `pubmed_lookup`:** Testing `PMID:30326006` revealed that it resolves to Robertson et al. (*JAMA Neurol* 2019, `doi:10.1001/jamaneurol.2018.3077`, *"Effect of Gabapentin vs Pregabalin on Pain Intensity in Adults With Chronic Sciatica"*), demonstrating why automated `pubmed_lookup` checking in `scholarly-search.py` and `enrich-references.py` is essential when curating biomedical PMIDs.
2. **NCBI `ecitmatch` Verification:**
   - Querying `pubmed_ecitmatch([{"journal": "Proc Natl Acad Sci U S A", "year": "2013", "volume": "110", "first_page": "16301", "author": "Dubuis", "key": "Dubuis2013"}])` returned `PMID:24089448` (`100%` exact citation match).
3. **Codebase-Wide Untitled & URL-DOI Mismatch Reference Audits (`--audit-untitled` & `--audit-mismatches`):**
   - Scanned all `/- REFERENCES ... -/` blocks across `PhysProof/` and identified **58 legacy pre-s738 untitled entries** (`--audit-untitled`) and **134 `url_doi != doi` mismatches** (`--audit-mismatches`), caused by a pre-existing bug in `enrich-references.py` where `research_citation` ignored `entry['url']` (`https://doi.org/<AUTHORITATIVE_DOI>`) and ran surname-only text searches on short labels like `Wilson 1974`, `Bloch 1929`, `Politzer 1973`, `Zurek 2003`, and `Landauer 1961`.
   - Fixed `research_citation` in [`scripts/enrich-references.py`](../../scripts/enrich-references.py) (`extract_url_doi` + `entry` hint propagation, verified by self-tests #15–16) so that entries carrying `url: https://doi.org/<DOI>` resolve via Strategy 1 (authoritative DOI lookup) rather than text search.

---

### 3.5 Audit E: Physics Primary-Source & Reference Audit (Lattice QCD, Particle Physics, Quantum Darwinism, Molecular Physics)

Using `scholarly-search.py --download-arxiv-source` (`export.arxiv.org/e-print/`), OpenAlex, Europe PMC, Crossref, and the `science` plugin's `pubchem-database`, we audited the primary LaTeX sources and reference blocks of the physics validation and core physics modules flagged in `META/experimental-validation-2026-10-07/`:

#### 3.5.1 Solving the `TopQuarkTest.top_mass_atlas` ($172.52 \pm 0.42\text{ GeV}$) Provenance Mystery (`arXiv:2402.08713`)
- **Background:** In `META/experimental-validation-2026-10-07/ledger-particle_qft.md` (§4 item 1) and [`PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean`](../../PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean) (lines 33–45), `top_mass_atlas` ($172.52 \pm 0.42\text{ GeV}$) was marked `CITATION DEFECT (s921): no primary source for 172.52 ± 0.42 GeV was found` because the abstract of `arXiv:2402.08713` (*Phys. Rev. Lett.* 132, 261902, 2024, `doi:10.1103/PhysRevLett.132.261902`) only states the joint LHC combination $172.52 \pm 0.14\text{ (stat)} \pm 0.30\text{ (syst)} = 172.52 \pm 0.33\text{ GeV}$.
- **Resolution via `arxiv_download_source("2402.08713")` (`TOP-22-001_temp.tex`, SHA-256 `6ae1f2b62fa4b772e0acff023577f4c0109d25d1dc92b96049f7b31eb8c64fe9`):**
  - Line 243 and Table 1 (`\label{tab:MethodAimpacts}`, lines 290–319) report the three combinations side-by-side:
    - **Joint LHC (ATLAS+CMS) combination (L267, Table 1 col 1):** $m_t = 172.52 \pm 0.14\text{ (stat)} \pm 0.30\text{ (syst)}\text{ GeV}$ ($\text{Total} = \mathbf{0.33\text{ GeV}}$).
    - **CMS-only 7+8 TeV combination (L243, Table 1 col 3):** $m_t = 172.52 \pm 0.14\text{ (stat)} \pm 0.39\text{ (syst)}\text{ GeV}$ ($\text{Total} = \sqrt{0.14^2 + 0.39^2} = \mathbf{0.42\text{ GeV}}$).
    - **ATLAS-only 7+8 TeV combination (L243, Table 1 col 2):** $m_t = 172.71 \pm 0.25\text{ (stat)} \pm 0.41\text{ (syst)}\text{ GeV}$ ($\text{Total} = \sqrt{0.25^2 + 0.41^2} = \mathbf{0.48\text{ GeV}}$).
  - Thus **$172.52 \pm 0.42\text{ GeV}$ comes from Table 1 (col 3) and L243 of the exact same paper (`arXiv:2402.08713`, `10.1103/PhysRevLett.132.261902`)** — it is the CMS-only 7+8 TeV combination (which shares the $172.52\text{ GeV}$ central value and $0.14\text{ GeV}$ statistical uncertainty with the joint LHC combination, as L269–270 explicitly notes), while the ATLAS-only combination in that paper is $172.71 \pm 0.48\text{ GeV}$.

#### 3.5.2 Lattice QCD Glueball Mass Spectrum & String Tension (`GlueballTest.lean`)
Extracted the primary LaTeX sources of all three lattice QCD glueball papers cited in [`PhysProof/Validation/ParticlePhysics/GlueballTest.lean`](../../PhysProof/Validation/ParticlePhysics/GlueballTest.lean):
1. **Athenodorou & Teper (*JHEP* 11 (2020) 172, `doi:10.1007/JHEP11(2020)172`, `arXiv:2007.06422`, `paper.tex` SHA-256 `de8e8d4b95d8c29beecc75602d546a81419cf3f2c2913d13b7a0868ad1a2e3ff`):**
   - Verified continuum $SU(3)$ dimensionless ratios in Table 17 (`L2593–2602`) and text (`L885`, `L980`):
     - $M_{0^{++}}/\sqrt{\sigma} = 3.405(21)$ (variational ground state) and $3.391(23)$ (correlator fit, L885)
     - $M_{2^{++}}/\sqrt{\sigma} = 4.894(22)$ (L2595)
     - $M_{0^{-+}}/\sqrt{\sigma} = 5.276(45)$ (L2593)
     - Continuum Sommer-to-string-tension ratio $r_0\sqrt{\sigma} = 1.160(6)$ (L2602), corresponding to $\sqrt{\sigma} = 1.160(6)/r_0 = 485(6)\text{ MeV}$ at $r_0 = 0.472(5)\text{ fm}$ (L980).
2. **Chen et al. (*Phys. Rev. D* 73, 014516, 2006, `doi:10.1103/PhysRevD.73.014516`, `arXiv:hep-lat/0510074`, `paper.tex` SHA-256 `ead4f79794af1211416b39b646d543a038fb0d8268116f6073dc4a16cc7290aa`):**
   - Verified Table IV/V (`L2304–2310`): scale set exclusively via $r_0^{-1} = 410(20)\text{ MeV}$, giving $r_0 m(0^{++}) = 4.16(11)(4) \implies 1710(50)(80)\text{ MeV}$, $r_0 m(2^{++}) = 5.83(5)(6) \implies 2390(30)(120)\text{ MeV}$, $r_0 m(0^{-+}) = 6.25(6)(6) \implies 2560(35)(120)\text{ MeV}$.
3. **Morningstar & Peardon (*Phys. Rev. D* 60, 034509, 1999, `doi:10.1103/PhysRevD.60.034509`, `arXiv:hep-lat/9901004`, `spectrum.tex` SHA-256 `0623e16236aa71debaaa80949b9d21fbce4c35a91803c42896958f1effe225b8`):**
   - Verified Table VIII (`L1163–1172`): scale set via $r_0^{-1} = 410(20)\text{ MeV}$, giving $r_0 m(0^{++}) = 4.21(11)(4) \implies 1730(50)(80)\text{ MeV}$, $r_0 m(2^{++}) = 5.85(2)(6) \implies 2400(25)(120)\text{ MeV}$, $r_0 m(0^{-+}) = 6.33(7)(6) \implies 2590(40)(130)\text{ MeV}$.

#### 3.5.3 Particle Physics Preprints Previously Unreadable from Abstracts (`ledger-particle_qft.md` §5)
- **ATLAS Strong Coupling $\alpha_s(m_Z)$ (`arXiv:2309.12986`, `ANA-STDM-2023-01-PAPER.tex`, SHA-256 `c838fb460d979463e91354b3075635f5cec11c3bbaed6f5cfffa5ba568ce041c`):**
  - Verified $\alpha_s(m_Z) = 0.1183 \pm 0.0009$ from the $Z$-boson transverse-momentum recoil distribution at $\sqrt{s} = 8\text{ TeV}$ (L42, L677), plus the companion *EPJC* 2024 publication (`doi:10.1140/epjc/s10052-023-12373-2`).
- **NuFIT 6.0 Neutrino Oscillation Global Fit (`arXiv:2410.05380`, *JHEP* 12 (2024) 216, `doi:10.1007/JHEP12(2024)216`, `paper-11.tex` SHA-256 `0e7cf5aedd2f84a1fafdf0757bd13585c8e06c466b552fa7c60ffc46cbb5bae8`):**
  - Extracted Table 1 (`L320–400`, IC24 with SK-atm, Normal Ordering): $\sin^2\theta_{12} = 0.308^{+0.012}_{-0.011}$, $\Delta m^2_{21} = 7.49^{+0.19}_{-0.19} \times 10^{-5}\text{ eV}^2$, $\sin^2\theta_{13} = 0.02215^{+0.00056}_{-0.00058}$, $\Delta m^2_{3\ell} = +2.513^{+0.021}_{-0.019} \times 10^{-3}\text{ eV}^2$ ($+2.534^{+0.025}_{-0.023} \times 10^{-3}\text{ eV}^2$ IC19 without SK-atm).

#### 3.5.4 Quantum Darwinism Photonic & Superconducting Experiments (`QuantumDarwinismTest.lean`)
1. **Chen et al. (*Science Bulletin* 64:580–585, 2019, `doi:10.1016/j.scib.2019.03.032`, `arXiv:1808.07388`, `Quantum_Darwinism_main.tex` SHA-256 `07ee8979ca9b006ad058c547d3dd32ec49a2920fa8957102e0d55b45a629a608`):**
   - Verified L143: setting $\vec{\theta}_A$ fidelity $0.859 \pm 0.002$ and purity $0.777 \pm 0.004$; setting $\vec{\theta}_B$ fidelity $0.703 \pm 0.004$ and purity $0.692 \pm 0.006$.
   - **New Primary-Source Finding (L113–115, L145):** In addition to state fidelity and purity, L145 reports error-barred measurements of **einselection** via the disappearance of the system qubit's relative-entropy quantum coherence in the pointer basis, $C(\rho_S) = H_{\text{cl}}(\rho_S) - H(\rho_S)$: **$0.001 \pm 0.004$ bits** in process $\vec{\theta}_A$ and **$0.020 \pm 0.006$ bits** in process $\vec{\theta}_B$. This directly addresses the gap noted in `ledger-quantum_info.md` (§6 line 85) between `QuantumDarwinismTest.lean` and the pointer-state decoherence theorems in `Einselection.lean`.
2. **Zhu, Salice, Touil et al. (*Science Advances* 2025, `doi:10.1126/sciadv.adx6857`, `PMID:40749052`, `PMCID:PMC12315987`, `arXiv:2504.00781`, `main.tex` SHA-256 `a5643ef8...`):**
   - Verified L303: *"The experimentally measured $\mathcal{I}$ for $m=4$ at $\theta=\pi/2$ is about 1.83"* (confirming `QuantumDarwinismTest.lean` Honesty Note 1 that no $\pm\sigma$ is printed in text for the 1.83 value; error bars are graphical over 5 runs in Fig. 3C).

#### 3.5.5 Molecular & Chemical Physics (`COVibrationTest.lean`)
- Cross-verified $^{12}\text{C}^{16}\text{O}$ (`PubChem CID 281`, `InChIKey: UGFAIRIUMAVXCW-UHFFFAOYSA-N`, molecular weight $28.010\text{ g/mol}$, exact monoisotopic mass $27.994914619\text{ Da}$) and verified that $\Delta G(1/2) = \omega_e - 2\omega_e x_e = 2143.23696\text{ cm}^{-1}$ and $\Delta G(3/2) = \omega_e - 4\omega_e x_e = 2116.66034\text{ cm}^{-1}$ (`ratio = 105833017 / 107161848 = 0.9875997752...`) in [`PhysProof/Validation/COVibrationTest.lean`](../../PhysProof/Validation/COVibrationTest.lean) match the Huber & Herzberg (1979, `doi:10.1007/978-1-4757-0961-2`) constants $\omega_e = 2169.81358\text{ cm}^{-1}$, $\omega_e x_e = 13.28831\text{ cm}^{-1}$.

#### 3.5.6 High-Priority Corrupted Physics References Cataloged by `--audit-mismatches`
Our new `python3 scripts/enrich-references.py --audit-mismatches` scan identified **134 entries** across `PhysProof/` where a hand-curated `url: https://doi.org/<AUTHORITATIVE_DOI>` was contradicted by a pre-s738 grafted `doi:`:

| Physics / Math Module | Citation Header | Authoritative `url` DOI | Corrupted `doi:` Field (and Grafted Paper) |
| :--- | :--- | :--- | :--- |
| `PhysProof/Physics/CondensedMatter/BlochTheory.lean` | `PAPER: Bloch 1929` | `10.1007/BF01339455` (*Z. Phys.* 52, 555) | `10.1001/archderm.1929.02380200003001` (*Arch. Dermatol. Syphilol.* 1929) + `arxiv: 2008.11630v1` |
| `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean` | `PAPER: Politzer 1973` | `10.1103/PhysRevLett.30.1346` (*PRL* 30, 1346) | `10.2307/3585686` (*TESOL Quarterly*) + `arxiv: 2203.12030v2` |
| `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean` | `PAPER: Balaban 1984-1989` | `10.1007/BF01215223` (*Commun. Math. Phys.*) | `10.1021/ed061p766` (*J. Chem. Educ.* 1984) |
| `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean` & `Targets/SpectralGapHierarchy.lean` | `PAPER: Wilson 1974` | `10.1103/PhysRevD.10.2445` (*PRD* 10, 2445) | `10.1007/978-1-349-02417-9` (*Engineering Hydrology*) + `arxiv: 1412.1355v1` (*MNRAS* sunspot paper) |
| `PhysProof/Physics/CondensedMatter/BandGap.lean` & `TightBinding.lean` | `PAPER: Su, Schrieffer & Heeger 1979` | `10.1103/PhysRevLett.42.1698` (*PRL* 42, 1698) | `10.29172/2ac8fe5c-f63f-4ae6-9b8e-753e85cb9c52` |
| `PhysProof/Physics/Classical/Maxwell.lean` | `PAPER: Maxwell 1865` | `10.1098/rstl.1865.0008` (*Phil. Trans. R. Soc.*) | `10.5479/sil.423156.39088007130693` (Smithsonian scan) |
| `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` | `PAPER: Jost 1957` / `Lüders 1954` | `10.5169/seals-112823` / `10.1007/BF02750680` | `10.4064/aa110-1-5` (*Acta Arith.*) / `10.1007/978-94-007-2739-7_911` (*Clin. Neuropsychol.*) |
| `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean` | `PAPER: Epstein & Glaser 1973` | `10.1016/0246-0211(73)90022-4` (*Ann. Inst. H. Poincaré*) | `10.1016/s0042-6822(73)81008-6` (*Virology* 1973) |
| `PhysProof/Foundations/QuantumDarwinism/{Einselection,Envariance,Redundancy}.lean` | `PAPER: Zurek 1981 / 2003 / 2005 / 2009` | `10.1103/PhysRevD.24.1516`, `10.1103/RevModPhys.75.715`, `10.1103/PhysRevA.71.052105`, `10.1038/nphys1202` | `10.1007/978-1-4684-3941-0_19` and `10.1103/physics.2.54` |
| `PhysProof/Foundations/Probability/BornRuleFromBits.lean` | `PAPER: Gleason 1957` | `10.1512/iumj.1957.6.56050` (*J. Math. Mech.*) | `10.2307/211607` (*Amer. Hist. Rev.*) |
| `PhysProof/Foundations/CellularAutomata.lean` & `Targets/DigitalPhysicsBootstrap.lean` | `PAPER: Landauer 1961` | `10.1147/rd.53.0183` (*IBM J. Res. Dev.*) | `10.1126/science.134.3489.1572` (*Science* 1961 immunology) |

---

## 4. Verification & Reproducibility Summary

| Check | Command | Result |
| :--- | :--- | :--- |
| `scholarly-search.py` unit test suite | `python3 scripts/scholarly-search.py --self-test` | `ALL 6 TEST SUITES PASSED` |
| `enrich-references.py` unit test suite | `python3 scripts/enrich-references.py --self-test` | `self-test: 16/16 OK` |
| Lean 4 target build (`CollectiveComputationTest`) | `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Validation.CollectiveComputationTest` | `Build completed successfully (8348 jobs)`, 0 sorrys |
| Untitled reference audit | `python3 scripts/enrich-references.py --audit-untitled` | 58 legacy entries cataloged (`SHA-256: f90f7278d03eecc689971424258e933ac87422e194f6cddfde915b76abc6df64`) |
| URL-DOI vs DOI mismatch audit | `python3 scripts/enrich-references.py --audit-mismatches` | 134 pre-s738 URL-DOI mismatches cataloged across `PhysProof/` |

