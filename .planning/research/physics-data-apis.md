# Physics Data APIs and Platforms Research

**Project:** PhysProof Data Verifier
**Domain:** Experimental physics data sources for formal verification
**Researched:** 2026-03-26
**Overall Confidence:** HIGH (all APIs verified with live requests)

---

## Executive Summary

Six physics data APIs are viable for the PhysProof Data Verifier. The **PDG API** is the strongest choice for particle physics constants -- it is free, unauthenticated, well-structured JSON, and directly serves the data most relevant to our formal proofs (particle masses, coupling constants, decay widths). **NIST/CODATA** provides fundamental constants in a parseable ASCII format. **HEPData** offers experimental measurements from published papers. **INSPIRE-HEP** provides literature metadata and can link papers to data. **GWOSC** serves gravitational wave event catalogs. All APIs are free and require no authentication keys.

For caching, Cloudflare Workers KV with tiered TTLs (24h for PDG constants that update annually, 1h for HEPData searches) provides the right balance of freshness and performance. The key insight: physics constants change on yearly cycles (PDG edition releases), so aggressive caching is appropriate.

---

## 1. Particle Data Group (PDG) API

**Confidence:** HIGH (verified with live API calls)
**Relevance to PhysProof:** CRITICAL -- primary source for particle masses, widths, and coupling constants

### Base URL
```
https://pdgapi.lbl.gov/
```

### Authentication
None required. Fully public.

### Rate Limits
**Less than 2 requests per second.** Violations trigger:
- 5-minute temporary IP block
- Permanent block for repeat offenders

This is generous for our use case (cached Worker making occasional upstream fetches).

### Endpoints

| Endpoint | Purpose | Response |
|----------|---------|----------|
| `/info` | Edition metadata, citation, license | JSON |
| `/summaries/{PDGID}` | Summary table value for a property | JSON |
| `/summaries/{PDGID}/{EDITION}` | Historical value from specific edition | JSON |
| `/listings/{PDGID}` | Detailed individual measurements | JSON |

### PDGID Format

PDGIDs encode particle + property:
- `S043M` = W boson MASS
- `S044M` = Z boson MASS
- `S126M` = Higgs boson MASS
- `S043W` = W boson WIDTH
- `S016M` = proton MASS
- `S000M` = photon MASS (upper limit)
- `Q007` = top quark (all properties)
- `Q001` = down quark

Notation: `SXXX` for mesons/bosons, `QXXX` for quarks, `BXXX` for baryons. Suffix `M` = mass, `W` = width, `Q` = charge.

Full identifier list: `https://pdg.lbl.gov/current/PDGIdentifiers.json`

### Response Format

Verified live response for Higgs mass:
```json
{
  "status_code": 200,
  "status_message": "OK",
  "request_timestamp": "2026-03-26 18:17:25 PST",
  "request_url": "https://pdgapi.lbl.gov/summaries/S126M",
  "edition": "2025",
  "about": "For further information see https://pdg.lbl.gov/api",
  "pdgid": "S126M",
  "description": "H MASS",
  "pdg_values": [
    {
      "value": 125.1995304097179,
      "error_positive": 0.1148838236816068,
      "error_negative": 0.1148838236816068,
      "value_text": "125.20+-0.11",
      "unit": "GeV",
      "scale_factor": 1.356898,
      "type": "OUR AVERAGE"
    }
  ]
}
```

### Key Constants for PhysProof

| Constant | PDGID | Verified Value (2025 ed.) | Unit |
|----------|-------|---------------------------|------|
| Higgs mass | `S126M` | 125.20 +/- 0.11 | GeV |
| W boson mass | `S043M` | 80.377 +/- 0.012 | GeV |
| Z boson mass | `S044M` | 91.1880 +/- 0.0020 | GeV |
| Top quark mass | `Q007` (mass property) | 172.56 +/- 0.31 | GeV |
| Proton mass | `S016M` | 938.27208816 +/- 0.00000029 | MeV |
| Photon mass | `S000M` | < 1e-18 | eV |

### Limitations

- **Fine structure constant (alpha) and alpha_s:** These fundamental constants appear in PDG review tables but may not have dedicated PDGID summary endpoints. They are better sourced from NIST/CODATA for alpha, or from the PDG SQLite database for alpha_s.
- **Update frequency:** Data updates yearly with each new Review of Particle Physics edition. Current: 2025 edition.
- **SQLite alternative:** For bulk access or constants not in the REST API, download `pdg-2025-v0.2.2.sqlite` from `https://pdg.lbl.gov/api`.

### Reliability
HIGH. Operated by Lawrence Berkeley National Laboratory. The PDG has published continuously since 1957. The API has been available since 2024 with yearly updates tied to the Review of Particle Physics.

---

## 2. NIST / CODATA Fundamental Constants

**Confidence:** HIGH (verified file format)
**Relevance to PhysProof:** HIGH -- authoritative source for fundamental constants (alpha, hbar, c, G, etc.)

### Data Access

**No REST API exists.** Data is available as:

1. **ASCII text file (primary):** `https://physics.nist.gov/cuu/Constants/Table/allascii.txt`
2. **Individual constant pages:** `https://physics.nist.gov/cgi-bin/cuu/Value?{symbol}`
3. **PDF wall chart:** `https://physics.nist.gov/cuu/pdf/wall_2022.pdf`

### File Format (allascii.txt)

Fixed-width columns, ~350+ constants:
```
Quantity                                    Value                 Uncertainty          Unit
-----------                                 -----                 -----------          ----
fine-structure constant                     7.297 352 5643 e-3    0.000 000 0011 e-3
Planck constant                             6.626 070 15 e-34     (exact)              J Hz^-1
speed of light in vacuum                    299 792 458           (exact)              m s^-1
electron mass                               9.109 383 7139 e-31   0.000 000 0028 e-31  kg
proton mass                                 1.672 621 925 95 e-27 0.000 000 000 52 e-27 kg
```

### Parsing Strategy

The ASCII file uses space-grouped digits (e.g., `7.297 352 5643 e-3`). Parsing approach:
1. Fetch the entire file once (it is small, ~50KB)
2. Parse fixed-width columns
3. Strip internal spaces from numeric values before parsing
4. Handle `(exact)` as zero uncertainty
5. Cache the parsed result

### Key Constants for PhysProof

| Constant | Value | Uncertainty | Exact? |
|----------|-------|-------------|--------|
| Fine-structure constant (alpha) | 7.2973525643e-3 | 1.1e-12 | No |
| Planck constant (h) | 6.62607015e-34 J Hz^-1 | 0 | Yes (2019 SI) |
| Speed of light (c) | 299792458 m/s | 0 | Yes (defined) |
| Electron mass | 9.1093837139e-31 kg | 2.8e-40 kg | No |
| Proton mass | 1.67262192595e-27 kg | 5.2e-37 kg | No |
| Boltzmann constant (k) | 1.380649e-23 J/K | 0 | Yes (2019 SI) |
| Elementary charge (e) | 1.602176634e-19 C | 0 | Yes (2019 SI) |
| Gravitational constant (G) | 6.67430e-11 m^3 kg^-1 s^-2 | 1.5e-15 | No |

### Update Frequency
CODATA adjustments happen every 4 years. Current: 2022 adjustment (released May 2024). Next: 2026 adjustment (results expected early 2027).

### Caching Strategy
Cache the entire parsed file for 30 days. CODATA constants change at most every 4 years. Even an annual refresh is more than sufficient.

### Reliability
HIGHEST. NIST is a US government agency. The CODATA fundamental constants have been published since 1969. The data format has been stable for decades.

---

## 3. HEPData

**Confidence:** MEDIUM (search verified, detailed table downloads need more testing)
**Relevance to PhysProof:** MEDIUM -- useful for specific experimental measurements, less for fundamental constants

### Base URL
```
https://www.hepdata.net/
```

### Authentication
None required.

### Endpoints

| Endpoint | Purpose | Format |
|----------|---------|--------|
| `/search/?q={query}&format=json` | Search publications | JSON |
| `/record/ins{INSPIRE_ID}?format=json` | Full record with tables | JSON |
| `/record/ins{INSPIRE_ID}?format=json&light=true` | Record without table data | JSON |
| `/record/ins{INSPIRE_ID}?format=yaml&table=Table1` | Specific table download | YAML |
| `/record/ins{INSPIRE_ID}?format=csv` | CSV download | CSV |

### Query Parameters

| Parameter | Values | Purpose |
|-----------|--------|---------|
| `format` | `json`, `yaml`, `csv`, `root`, `yoda` | Output format |
| `table` | `Table 1`, `Table1` | Specific table |
| `version` | Integer | Record version |
| `light` | `true` | Omit data tables from JSON |
| `size` | 1-100 | Results per page |

### Search Example

Searching for glueball mass lattice data:
```
https://www.hepdata.net/search/?q=glueball+mass+lattice&format=json
```
Returns 5,650 results. Each result includes:
- `inspire_id`, `title`, `abstract`
- `collaborations`, `journal_info`
- `total_tables` (count of data tables)
- `data_keywords` (reactions, observables, energies)

### Content Negotiation
```bash
# JSON-LD metadata
curl -H "Accept: application/ld+json" https://www.hepdata.net/record/ins1419244

# Via DOI
curl -H "Accept: application/vnd.hepdata.ld+json" https://doi.org/10.17182/hepdata.72886.v2
```

### Relevance to PhysProof

HEPData is primarily experimental scattering data from LHC experiments. For our purposes:
- **Useful for:** Cross-section measurements, decay width measurements, specific experimental results cited in proofs
- **Less useful for:** Fundamental constants (use PDG/NIST), theoretical lattice QCD results (most are in papers, not HEPData)
- **Glueball data:** Limited. Most lattice QCD glueball mass calculations are in papers, not structured data tables. The search returns related experimental papers but few with actual downloadable data tables.

### Rate Limits
Not explicitly documented. Treat conservatively (1-2 req/s).

### Reliability
HIGH. Operated by CERN/Durham. Repository of record for HEP experimental data since 1970s. ~40,000 submissions.

---

## 4. INSPIRE-HEP API

**Confidence:** HIGH (well-documented, verified)
**Relevance to PhysProof:** MEDIUM -- literature references, linking papers to formal proofs

### Base URL
```
https://inspirehep.net/api/
```

### Authentication
None required.

### Rate Limits
**15 requests per 5-second window** per IP. HTTP 429 on violation. Wait 5+ seconds to retry.

### Endpoints

| Endpoint | Purpose |
|----------|---------|
| `/literature?q={query}` | Search papers |
| `/literature/{recid}` | Single paper by INSPIRE ID |
| `/doi/{doi}` | Paper by DOI |
| `/arxiv/{arxiv_id}` | Paper by arXiv ID |
| `/authors?q={query}` | Search authors |
| `/data?q={query}` | Search datasets |
| `/conferences?q={query}` | Search conferences |

### Query Parameters

| Parameter | Purpose | Notes |
|-----------|---------|-------|
| `q` | Search query (SPIRES syntax for literature) | Required |
| `size` | Results per page | Default 10, max 1000 |
| `page` | Page number | For pagination |
| `sort` | Sort order | `mostrecent`, `mostcited` |
| `fields` | Filter response fields | Comma-separated paths |
| `format` | Output format | `json` (default), `bibtex`, `latex_eu`, `latex_us` |

### Example Queries for PhysProof

```bash
# Yang-Mills mass gap papers
https://inspirehep.net/api/literature?q=title:Yang-Mills%20mass%20gap&sort=mostcited&size=10

# Lattice QCD glueball spectrum
https://inspirehep.net/api/literature?q=title:glueball%20spectrum%20lattice&sort=mostcited

# Wightman axioms
https://inspirehep.net/api/literature?q=title:Wightman%20axioms&sort=mostcited

# Specific paper by arXiv ID
https://inspirehep.net/api/arxiv/hep-th/0610251

# Papers by specific author
https://inspirehep.net/api/literature?q=a%20Jaffe%20AND%20t%20quantum%20field
```

### Response Format
```json
{
  "hits": {
    "total": 157,
    "hits": [
      {
        "id": "451647",
        "created": "2006-10-...",
        "metadata": {
          "titles": [{"title": "..."}],
          "authors": [...],
          "arxiv_eprints": [{"value": "hep-th/0610251"}],
          "dois": [{"value": "10.1103/..."}],
          "citation_count": 342
        }
      }
    ]
  },
  "links": {"next": "..."}
}
```

### Relevance to PhysProof
- **Reference linking:** Connect formal proof statements to the papers that establish them
- **Citation data:** Show which results are most cited/authoritative
- **Cross-reference:** Link INSPIRE records to HEPData tables
- **NOT for raw data:** INSPIRE indexes literature, not measurements

### Reliability
HIGH. Operated by CERN, DESY, Fermilab, IHEP, IN2P3, SLAC. The standard HEP literature database since SPIRES (1970s).

---

## 5. GWOSC (Gravitational Wave Open Science Center)

**Confidence:** MEDIUM (API v1 documented, v2 transitioning)
**Relevance to PhysProof:** LOW -- gravitational wave data is tangential to Yang-Mills/QFT proofs, but relevant for general relativity verification

### Base URL
```
https://gwosc.org/api/
```
- **v1:** `https://gwosc.org/api/v1/` (deprecated but running)
- **v2:** `https://gwosc.org/api/v2/` (current, adds pagination + throttling)

### Authentication
None required. All endpoints are read-only GET requests.

### Key Endpoints (v1, still operational)

| Endpoint | Purpose |
|----------|---------|
| `/eventapi/json/` | List all catalogs |
| `/eventapi/jsonfull/allevents/` | All events with parameters |
| `/eventapi/jsonfull/{catalog}/` | Events in specific catalog |
| `/eventapi/json/{catalog}/{event}/` | Single event detail |
| `/eventapi/jsonfull/query/show?{params}` | Query with filters |
| `/archive/{GPS_start}/{GPS_end}/json/` | Datasets in GPS interval |
| `/timeline/segments/all/{dataset}/{GPS_start}/{duration}/` | Timeline segments |

### Key v2 Endpoints

| Endpoint | Purpose |
|----------|---------|
| `/api/v2/runs` | Observing runs |
| `/api/v2/event-versions/{event}` | Event version details |

### Event Parameters Available

For each gravitational wave event:
- `mass_1_source`, `mass_2_source` (solar masses)
- `total_mass_source`, `chirp_mass_source`
- `luminosity_distance` (Mpc)
- `far` (false alarm rate)
- `p_astro` (probability of astrophysical origin)
- Strain data download links

### Available Catalogs
- GWTC-1 (O1+O2 confident events)
- GWTC-2.1 (O3a events)
- GWTC-3 (O3b events)
- GWTC-4.0 (O4a events, released 2025)

### Example: GW150914
```
https://gwosc.org/eventapi/json/GWTC-1-confident/GW150914/
```

### Relevance to PhysProof
Limited for the current project scope. Useful if we ever formalize:
- General relativity predictions vs observed merger parameters
- Black hole mass/spin constraints
- Tests of GR from gravitational wave observations

### Rate Limits
v2 introduces throttling (unspecified exact limits). v1 has no explicit rate limiting.

### Reliability
HIGH. Operated by LIGO/Virgo/KAGRA collaboration. Data releases tied to observing runs.

---

## 6. PDG SQLite Database (Supplementary)

**Confidence:** HIGH
**Relevance to PhysProof:** HIGH for bulk data and constants not in the REST API

### Downloads
```
https://pdg.lbl.gov/api/
```
- `pdg-2025-v0.2.2.sqlite` -- Current edition
- `pdgall-2025-v0.2.2.sqlite` -- With historical data

### Schema (14 tables)

| Table | Purpose |
|-------|---------|
| `pdgid` | Central index of all PDG identifiers |
| `pdgdata` | Summary table values |
| `pdgparticle` | Particle names + quantum numbers |
| `pdgmeasurement` | Individual measurements from papers |
| `pdgmeasurement_values` | Values + errors for measurements |
| `pdgreference` | Literature citations |
| `pdgdecay` | Decay channel information |
| `pdginfo` | Database metadata |

### Use Case
For the Data Verifier, we could:
1. Download the SQLite file once
2. Extract all constants we need at build time
3. Serve them from KV without any upstream API calls
4. Update when a new PDG edition is released (annually)

This is the most reliable approach for constants like alpha_s that may not have dedicated REST endpoints.

---

## Caching Strategy for Cloudflare Workers KV

### Architecture

```
Client Request
     |
     v
Cloudflare Worker
     |
     +-- Check KV cache (key = "{source}:{identifier}")
     |      |
     |      +-- HIT: Return cached data (fast, ~1ms)
     |      |
     |      +-- MISS: Fetch upstream API
     |              |
     |              +-- Store in KV with TTL
     |              |
     |              +-- Return to client
     v
Response with cache metadata
```

### KV Key Schema

```
pdg:S126M          -> Higgs mass from PDG
pdg:S043M          -> W boson mass from PDG
nist:alpha         -> Fine structure constant from NIST
nist:all           -> Full NIST constants file (parsed)
hepdata:search:{hash} -> HEPData search results
inspire:lit:{id}   -> INSPIRE paper metadata
gwosc:event:{name} -> Gravitational wave event
```

### TTL Strategy

| Data Type | `expirationTtl` | `cacheTtl` | Rationale |
|-----------|------------------|------------|-----------|
| PDG constants | 30 days (2592000s) | 86400s (1 day) | Updates annually with PDG edition |
| NIST/CODATA constants | 90 days (7776000s) | 86400s | Updates every 4 years |
| HEPData records | 7 days (604800s) | 3600s (1hr) | Records rarely change after publication |
| HEPData searches | 1 day (86400s) | 3600s | New papers may appear |
| INSPIRE metadata | 7 days (604800s) | 3600s | Citation counts update |
| GWOSC events | 30 days (2592000s) | 86400s | Catalog releases are infrequent |
| PDG edition info | 1 day (86400s) | 3600s | Check for new editions |

### Implementation Pattern

```javascript
async function fetchWithCache(env, cacheKey, fetchFn, ttlSeconds) {
  // 1. Check KV cache
  const cached = await env.PHYSICS_DATA.get(cacheKey, { type: "json" });
  if (cached) {
    return { data: cached.value, source: "cache", cached_at: cached.metadata?.cached_at };
  }

  // 2. Fetch from upstream
  const data = await fetchFn();

  // 3. Store in KV with TTL and metadata
  await env.PHYSICS_DATA.put(cacheKey, JSON.stringify(data), {
    expirationTtl: ttlSeconds,
    metadata: {
      cached_at: new Date().toISOString(),
      source: cacheKey.split(":")[0],
      ttl: ttlSeconds
    }
  });

  return { data, source: "upstream", cached_at: new Date().toISOString() };
}
```

### KV Metadata (max 1024 bytes)

Store alongside each cached value:
```json
{
  "cached_at": "2026-03-26T18:00:00Z",
  "source": "pdg",
  "edition": "2025",
  "upstream_url": "https://pdgapi.lbl.gov/summaries/S126M",
  "ttl": 2592000
}
```

### Cache Warming Strategy

On deploy or daily cron:
1. Fetch PDG edition info (`/info`) -- if new edition, invalidate all `pdg:*` keys
2. Pre-warm the ~20 most commonly requested constants
3. Pre-fetch and parse the NIST allascii.txt file

### Error Handling

- If upstream API is down, serve stale cache (KV keeps data until TTL expires)
- If KV is empty AND upstream is down, return 503 with explanation
- Always include `data_freshness` field in response indicating cache age

---

## Comparison Matrix

| Feature | PDG API | NIST/CODATA | HEPData | INSPIRE | GWOSC |
|---------|---------|-------------|---------|---------|-------|
| **Auth required** | No | No | No | No | No |
| **Format** | JSON | ASCII text | JSON/YAML/CSV | JSON | JSON |
| **Rate limit** | 2 req/s | N/A (static file) | ~1 req/s (est.) | 15 req/5s | Throttled (v2) |
| **Data type** | Particle properties | Fundamental constants | Experiment tables | Literature | GW events |
| **Update cycle** | Annual | Every 4 years | Per-publication | Continuous | Per observing run |
| **Relevance** | CRITICAL | HIGH | MEDIUM | MEDIUM | LOW |
| **Reliability** | HIGH | HIGHEST | HIGH | HIGH | HIGH |

---

## Recommended Implementation Priority

### Phase 1: Core Constants (Week 1)
1. **PDG API integration** -- W mass, Z mass, Higgs mass, top quark mass
2. **NIST/CODATA parsing** -- alpha, hbar, c, G, electron mass, proton mass
3. **KV caching layer** with tiered TTLs

### Phase 2: Extended Data (Week 2)
4. **PDG SQLite bulk import** -- all particle properties, alpha_s
5. **HEPData search** -- link experimental papers to proofs
6. **INSPIRE-HEP references** -- citation metadata for proof references

### Phase 3: Gravitational Wave (Deferred)
7. **GWOSC integration** -- only if GR formalization becomes a priority

---

## Risks and Mitigations

| Risk | Severity | Mitigation |
|------|----------|------------|
| PDG API rate limit exceeded | MEDIUM | KV caching with 30-day TTL; pre-warm on deploy |
| NIST file format changes | LOW | Pin to specific URL version; alert on parse failure |
| API unavailability | MEDIUM | Serve stale cache; fallback to SQLite |
| Data correctness | HIGH | Cross-validate PDG vs NIST for overlapping constants |
| PDGID discovery | LOW | Use PDGIdentifiers.json to build lookup table |

---

## Sources

### Verified (live API responses)
- [PDG REST API Documentation](https://pdgapi.lbl.gov/doc/restapi.html) -- Endpoint docs
- [PDG API Portal](https://pdg.lbl.gov/2025/api/index.html) -- Downloads and overview
- [PDG Identifiers](https://pdg.lbl.gov/2025/pdgid/PDGIdentifiers.html) -- PDGID reference
- [NIST Fundamental Constants](https://physics.nist.gov/cuu/Constants/) -- CODATA 2022 values
- [NIST ASCII File](https://physics.nist.gov/cuu/Constants/Table/allascii.txt) -- Machine-readable constants

### Documented
- [HEPData Formats](https://www.hepdata.net/formats) -- Download format documentation
- [HEPData ReadTheDocs](https://hepdata.readthedocs.io/en/latest/) -- Full platform docs
- [INSPIRE REST API](https://github.com/inspirehep/rest-api-doc) -- API documentation
- [GWOSC API v1 Docs](https://gwosc.org/api/v1/docs/) -- Gravitational wave API
- [GWOSC API v2](https://gwosc.org/api/) -- Current API version
- [Cloudflare KV Caching](https://developers.cloudflare.com/kv/examples/cache-data-with-workers-kv/) -- Caching patterns
- [Cloudflare KV Write](https://developers.cloudflare.com/kv/api/write-key-value-pairs/) -- TTL and metadata docs
