// Data pipeline route handlers: /api/data/:dataset
// Three-tier resolution: live API > KV cache > bundled fallback
// Per D-01 through D-09 from CONTEXT.md

import { corsHeaders } from './cors.js';
import { BUNDLED_DATA } from '../lib/bundled-data.js';

var apiHeaders = { ...corsHeaders, "Cache-Control": "no-cache, no-store" };

// Cache TTLs per dataset (D-03)
var TTLS = {
  pdg: 30 * 86400,      // 30 days
  codata: 90 * 86400,   // 90 days
  hepdata: 7 * 86400,   // 7 days
  cern: 90 * 86400,     // 90 days (curated from publications)
  ligo: 90 * 86400,     // 90 days (curated from publications)
  neutrino: 90 * 86400, // 90 days (curated from publications)
};

// Cache version for cache-busting (D-04)
var DATA_VERSION = 'v1';

// Valid dataset names
var VALID_DATASETS = ['pdg', 'codata', 'hepdata', 'cern', 'ligo', 'neutrino'];

// PDG API endpoint IDs for particle data
var PDG_IDS = {
  strong_coupling:  { pdgid: 'S016ASZ', name: 'Strong coupling (at M_Z)', symbol: '\u03b1_s(M_Z)', physproofRef: 'PhysProof.Physics.Classical.YangMillsClassical', status: 'referenced', note: 'THE coupling constant of Yang-Mills SU(3). Asymptotic freedom means this shrinks at high energy.' },
  w_boson_mass:     { pdgid: 'S043M',   name: 'W boson mass', symbol: 'M_W', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'referenced', note: 'Electroweak symmetry breaking. Demonstrates mass generation mechanism.' },
  z_boson_mass:     { pdgid: 'S044M',   name: 'Z boson mass', symbol: 'M_Z', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'referenced', note: 'Most precisely measured heavy particle. Anchor for electroweak fits.' },
  top_quark_mass:   { pdgid: 'Q007M',   name: 'Top quark mass', symbol: 'm_t', physproofRef: 'PhysProof.Physics.QFT.FreeField.ScalarField', status: 'planned', note: 'Heaviest known fundamental particle. Key input for vacuum stability.' },
  higgs_mass:       { pdgid: 'S126M',   name: 'Higgs boson mass', symbol: 'm_H', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'planned', note: 'Discovered 2012 at LHC. Completes the Standard Model particle content.' },
  proton_mass:      { pdgid: 'S016M',   name: 'Proton mass', symbol: 'm_p', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'target', note: '~99% of proton mass comes from QCD binding energy, NOT quark masses. THIS is what the mass gap explains.' },
};

// NIST CODATA constants we care about (filter from the ~350 in allascii.txt)
var CODATA_FILTER = [
  'fine-structure constant',
  'Planck constant',
  'speed of light in vacuum',
  'Newtonian constant of gravitation',
  'electron mass',
  'proton mass',
  'Boltzmann constant',
  'Avogadro constant',
  'elementary charge',
  'Bohr radius',
  'Rydberg constant',
  'molar gas constant',
  'Stefan-Boltzmann constant',
  'Compton wavelength',
  'classical electron radius',
  'Fermi coupling constant',
  'muon mass',
  'neutron mass',
  'atomic mass constant',
  'reduced Planck constant',
];

// ============================================================
// Main route handler
// ============================================================

export async function handleDataRequest(request, env, path, url) {
  var match = path.match(/^\/api\/data\/(\w+)(\/refresh)?$/);
  if (!match) {
    return Response.json({ error: 'Not found' }, { status: 404, headers: apiHeaders });
  }

  var dataset = match[1];
  var isRefresh = match[2] === '/refresh';

  if (VALID_DATASETS.indexOf(dataset) === -1) {
    return Response.json({ error: 'Unknown dataset: ' + dataset + '. Valid: ' + VALID_DATASETS.join(', ') }, { status: 404, headers: apiHeaders });
  }

  // POST /api/data/:dataset/refresh -- force fresh fetch (D-08)
  if (isRefresh) {
    if (request.method !== 'POST') {
      return new Response('Method not allowed', { status: 405, headers: apiHeaders });
    }

    // Rate limit: 1 per dataset per minute (D-09)
    var rateCheck = await checkRateLimit(env, dataset);
    if (rateCheck.limited) {
      return Response.json(
        { error: 'Rate limited. Try again in ' + rateCheck.retryAfter + ' seconds.' },
        { status: 429, headers: { ...apiHeaders, 'Retry-After': String(rateCheck.retryAfter) } }
      );
    }

    // Record the refresh timestamp BEFORE the upstream fetch (write-then-
    // fetch). Recording it after resolveData left a multi-second TOCTOU
    // window (fetchPDG alone serializes 6 requests with 600ms delays) in
    // which concurrent unauthenticated POSTs all passed checkRateLimit and
    // each fired a full upstream fetch burst at pdgapi.lbl.gov / NIST. A
    // failed refresh now costs at most a 1-minute lockout (the key has a
    // 120s TTL anyway), which is the safer trade.
    await recordRefresh(env, dataset);

    try {
      var result = await resolveData(env, dataset, true);
      return Response.json(result, { headers: apiHeaders });
    } catch (err) {
      return Response.json(
        { error: 'Refresh failed: ' + err.message, data: null, meta: { source: 'error' } },
        { status: 502, headers: apiHeaders }
      );
    }
  }

  // GET /api/data/:dataset -- normal cache-first resolution (D-05)
  try {
    var result = await resolveData(env, dataset, false);
    return Response.json(result, { headers: apiHeaders });
  } catch (err) {
    return Response.json(
      { error: 'Data fetch failed: ' + err.message, data: null, meta: { source: 'error' } },
      { status: 502, headers: apiHeaders }
    );
  }
}

// ============================================================
// Three-tier resolution: KV cache > upstream API > bundled (D-05)
// ============================================================

async function resolveData(env, dataset, forceRefresh) {
  var cacheKey = 'data:' + dataset + ':' + DATA_VERSION;

  // Tier 1: KV cache (skip if force refresh)
  if (!forceRefresh) {
    try {
      var cached = await env.PHYSPROOF.getWithMetadata(cacheKey, 'json');
      if (cached && cached.value) {
        return {
          data: cached.value,
          meta: {
            source: 'cached',
            cached_at: cached.metadata ? cached.metadata.cached_at : null,
            ttl: TTLS[dataset],
            dataset: dataset,
          }
        };
      }
    } catch (e) {
      // KV read failure -- fall through to upstream
    }
  }

  // Tier 2: Upstream API fetch
  try {
    var fetcher = FETCHERS[dataset];
    if (!fetcher) throw new Error('No fetcher for dataset: ' + dataset);
    var data = await fetcher();

    // Store in KV with TTL (D-03)
    try {
      await env.PHYSPROOF.put(cacheKey, JSON.stringify(data), {
        expirationTtl: TTLS[dataset],
        metadata: {
          cached_at: new Date().toISOString(),
          dataset: dataset,
          version: DATA_VERSION,
        }
      });
    } catch (e) {
      // KV write failure -- non-fatal, still return live data
    }

    return {
      data: data,
      meta: {
        source: 'live',
        cached_at: new Date().toISOString(),
        ttl: TTLS[dataset],
        dataset: dataset,
      }
    };
  } catch (err) {
    // Tier 3: Bundled fallback (D-06)
    var fallbackMap = { codata: 'pdg', hepdata: 'bellTests', cern: 'cernLHC', ligo: 'gravitationalWaves', neutrino: 'neutrinoPhysics' };
    var fallbackKey = fallbackMap[dataset] || dataset;
    var bundled = BUNDLED_DATA[fallbackKey];
    if (bundled) {
      return {
        data: bundled,
        meta: {
          source: 'bundled',
          error: err.message,
          dataset: dataset,
        }
      };
    }
    throw err;
  }
}

// ============================================================
// Rate limiting via KV timestamps (D-09)
// ============================================================

async function checkRateLimit(env, dataset) {
  var key = 'data-refresh-ts:' + dataset;
  try {
    var lastRefresh = await env.PHYSPROOF.get(key);
    if (lastRefresh) {
      var elapsed = Date.now() - new Date(lastRefresh).getTime();
      if (elapsed < 60000) {
        return { limited: true, retryAfter: Math.ceil((60000 - elapsed) / 1000) };
      }
    }
  } catch (e) {
    // KV read failure -- allow the refresh
  }
  return { limited: false };
}

async function recordRefresh(env, dataset) {
  var key = 'data-refresh-ts:' + dataset;
  try {
    await env.PHYSPROOF.put(key, new Date().toISOString(), {
      expirationTtl: 120, // auto-expire after 2 minutes
    });
  } catch (e) {
    // Non-fatal
  }
}

// ============================================================
// Upstream API fetchers
// ============================================================

var FETCHERS = {
  pdg: fetchPDG,
  codata: fetchCODATA,
  hepdata: fetchHEPData,
  cern: fetchBundled.bind(null, 'cernLHC'),
  ligo: fetchBundled.bind(null, 'gravitationalWaves'),
  neutrino: fetchBundled.bind(null, 'neutrinoPhysics'),
};

// Fetch particle data from PDG REST API (D-01)
async function fetchPDG() {
  var entries = [];

  // First, copy non-PDG entries from bundled data (fine structure, planck, c, G)
  var bundledPdg = BUNDLED_DATA.pdg;
  if (bundledPdg && bundledPdg.entries) {
    var pdgNames = {};
    Object.keys(PDG_IDS).forEach(function(k) { pdgNames[PDG_IDS[k].name] = true; });
    bundledPdg.entries.forEach(function(e) {
      if (!pdgNames[e.name]) {
        entries.push(e);
      }
    });
  }

  // Fetch each PDG ID with serialized requests + 600ms delay (rate limit protection)
  var pdgKeys = Object.keys(PDG_IDS);
  for (var i = 0; i < pdgKeys.length; i++) {
    var info = PDG_IDS[pdgKeys[i]];
    try {
      var resp = await fetch('https://pdgapi.lbl.gov/summaries/' + info.pdgid, {
        signal: AbortSignal.timeout(10000),
        headers: { 'Accept': 'application/json' },
      });
      if (!resp.ok) throw new Error('PDG API ' + resp.status + ' for ' + info.pdgid);
      var data = await resp.json();
      var val = data.pdg_values && data.pdg_values[0];
      if (val) {
        entries.push({
          name: info.name,
          symbol: info.symbol,
          value: val.value,
          uncertainty: Math.max(Math.abs(val.error_positive || 0), Math.abs(val.error_negative || 0)),
          unit: val.unit || '',
          physproofRef: info.physproofRef,
          status: info.status,
          note: info.note,
        });
      } else {
        // No values -- use bundled entry if available
        var bundledEntry = findBundledEntry(bundledPdg, info.name);
        if (bundledEntry) entries.push(bundledEntry);
      }
    } catch (e) {
      // Individual fetch failed -- use bundled for this entry
      var bundledEntry = findBundledEntry(bundledPdg, info.name);
      if (bundledEntry) entries.push(bundledEntry);
    }

    // 600ms delay between requests (PDG rate limit: <2 req/s)
    if (i < pdgKeys.length - 1) {
      await new Promise(function(r) { setTimeout(r, 600); });
    }
  }

  return {
    title: 'Particle Data Group \u2014 Measured Constants',
    source: 'PDG REST API (pdgapi.lbl.gov)',
    sourceUrl: 'https://pdg.lbl.gov/',
    updated: new Date().toISOString().slice(0, 10),
    description: 'Live particle masses, coupling constants, and fundamental parameters fetched from the PDG REST API.',
    entries: entries,
  };
}

// Fetch fundamental constants from NIST CODATA allascii.txt (D-02)
async function fetchCODATA() {
  var resp = await fetch('https://physics.nist.gov/cuu/Constants/Table/allascii.txt', {
    signal: AbortSignal.timeout(10000),
  });
  if (!resp.ok) throw new Error('NIST returned ' + resp.status);
  var text = await resp.text();

  var entries = [];
  var lines = text.split('\n');

  for (var i = 0; i < lines.length; i++) {
    var line = lines[i];
    // Skip empty lines, header lines, and separator lines
    if (!line.trim() || line.indexOf('---') === 0) continue;
    if (line.trim().indexOf('Quantity') === 0) continue;

    // Fixed-width columns: quantity (~60 chars), value (~25 chars), uncertainty (~25 chars), unit (rest)
    var quantity = line.substring(0, 60).trim();
    var valueStr = line.substring(60, 85).trim();
    var uncertStr = line.substring(85, 110).trim();
    var unit = line.substring(110).trim();

    if (!quantity || !valueStr) continue;

    // Check if this is one of the constants we want
    var wanted = false;
    for (var j = 0; j < CODATA_FILTER.length; j++) {
      if (quantity.toLowerCase().indexOf(CODATA_FILTER[j].toLowerCase()) !== -1) {
        wanted = true;
        break;
      }
    }
    if (!wanted) continue;

    // Strip internal spaces from numbers: "7.297 352 5643 e-3" -> "7.2973525643e-3"
    var value = parseFloat(valueStr.replace(/\s/g, ''));
    var uncertainty = uncertStr === '(exact)' ? 0 : parseFloat(uncertStr.replace(/\s/g, ''));

    if (!isNaN(value)) {
      entries.push({
        name: quantity,
        symbol: '',
        value: value,
        uncertainty: isNaN(uncertainty) ? null : uncertainty,
        unit: unit || '',
        exact: uncertStr === '(exact)',
        physproofRef: 'PhysProof.Foundations.PhysicalConstants',
        status: 'formalized',
        note: '',
      });
    }
  }

  // Validate: we should have at least the core constants
  if (entries.length < 5) {
    throw new Error('NIST parsing returned only ' + entries.length + ' entries (expected 10+). Format may have changed.');
  }

  return {
    title: 'NIST/CODATA Fundamental Constants',
    source: 'NIST CODATA 2022 (allascii.txt)',
    sourceUrl: 'https://physics.nist.gov/cuu/Constants/',
    updated: new Date().toISOString().slice(0, 10),
    description: 'Fundamental physical constants from the NIST/CODATA internationally recommended values. Parsed from the official ASCII data file.',
    entries: entries,
  };
}

// Fetch experimental measurements from HEPData (D-01)
async function fetchHEPData() {
  var resp = await fetch('https://www.hepdata.net/search/?q=CHSH+Bell+test&format=json', {
    signal: AbortSignal.timeout(10000),
  });
  if (!resp.ok) throw new Error('HEPData returned ' + resp.status);
  var data = await resp.json();

  var entries = [];
  var results = data.results || [];
  var limit = Math.min(results.length, 10);

  for (var i = 0; i < limit; i++) {
    var item = results[i];
    entries.push({
      name: item.title || 'Untitled',
      symbol: '',
      value: null,
      uncertainty: null,
      unit: '',
      physproofRef: 'PhysProof.Physics.Quantum.BellTheorem',
      status: 'referenced',
      note: (item.collaborations ? item.collaborations.join(', ') : '') +
            (item.year ? ' (' + item.year + ')' : '') +
            (item.journal ? ' ' + item.journal : ''),
    });
  }

  // If we got 0 results, fall back to bundled Bell test data structure
  if (entries.length === 0) {
    throw new Error('HEPData search returned 0 results');
  }

  return {
    title: 'HEPData \u2014 Experimental Measurements',
    source: 'HEPData (hepdata.net)',
    sourceUrl: 'https://www.hepdata.net/',
    updated: new Date().toISOString().slice(0, 10),
    description: 'Curated experimental measurements from high-energy physics, including Bell test results and precision measurements.',
    entries: entries,
  };
}

// ============================================================
// Helpers
// ============================================================

// Fetch from bundled data (for curated datasets without live APIs)
async function fetchBundled(bundledKey) {
  var data = BUNDLED_DATA[bundledKey];
  if (!data) throw new Error('No bundled data for key: ' + bundledKey);
  return data;
}

function findBundledEntry(dataset, name) {
  if (!dataset || !dataset.entries) return null;
  for (var i = 0; i < dataset.entries.length; i++) {
    if (dataset.entries[i].name === name) return dataset.entries[i];
  }
  return null;
}
