---
name: project_narratives_db_cache_key_stale
description: "s704 — `.narratives-db` cache key hashes .sorry-db counts NOT live file tokens, so plain regeneration is a no-op for improved files; clear stale narratives by EVICT-then-regen"
metadata: 
  node_type: memory
  type: project
  originSessionId: 3abb69bd-b3a2-4352-99ea-26eec29ba69d
---

**2026-07-03 (s704)** — When `make narrative-audit` shows DRIFT ("narrative says
N sorry(s), file has 0" = a file improved past its stored narrative), the s701
carry-forward's instinct "run `make regenerate`" is WRONG — it's a no-op.

**Why:** `scripts/generate-narratives.py`'s cache key is
`compute_input_hash(file_refs, sorry_summary)` where `sorry_summary` comes from
`.sorry-db` counts (`sorry_summary_for_file`), NOT from the live file's sorry/axiom
tokens. So a file that got proved keeps the SAME hash (the refs + sorry-db entry
didn't change the way the hash sees them) → the generator reports `[cached]` and
the stale narrative survives every regeneration. The invalidation input is itself
a cache.

**The fix (evict-then-regen):**
```python
import json, subprocess, re
out = subprocess.run(['python3','scripts/narrative-audit.py'],capture_output=True,text=True).stdout
stale = re.findall(r'stale: (\S+\.lean)', out)
db = json.load(open('.narratives-db'))
for f in stale: db.get('files',{}).pop(f, None)   # EVICT
json.dump(db, open('.narratives-db','w'), indent=2)
# then: python3 scripts/generate-narratives.py   (regenerates only the holes)
```
Then commit `.narratives-db` + regenerated entries.

**Companion matcher hardening (same session):** the audit itself false-positived
on honest RESOLVED prose. Added exclusions to `scripts/narrative-audit.py`:
resolved-phrasing ("all five sorrys are marked done" → claims 0-open via
`_RESOLVED_POST`), the `-free` suffix ("five are sorry-free" binds to the ZERO
fallback not a count), "OS axioms" (added "os" to `_DOMAIN_WORDS`), and
rules-out/checks-against meta-verbs (guard tooling prose, not decls). ALWAYS
adversarial-spot-check the OVERCLAIM direction still fires after touching the
matcher — a 10-case suite (resolved→0, sorry-free→0, genuine-open-count→N,
genuine-axiom→N, past-context-skip, math-conditions-skip) keeps it honest.

The deploy gate (`narrative-audit --gate`) blocks only on OVERCLAIM (narrative
claims FEWER sorrys/axioms than the file has); stale UNDERclaims are non-blocking
but should still be cleared. See [[project_narrative_audit]], [[heartbeats-data-source]].
