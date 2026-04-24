# Session 268 Audits

## Part A: Layered-fallback pipeline audit

### Summary

Audited every `yaml.safe_load` / `yaml.YAMLError` site under `scripts/` for
the session 267 failure mode (YAML parse fails silently, regex fallback
omits a field that downstream consumers actually read). Three scripts
parse YAML; of these, the session-267 fix in `extract-experiment-benchmark.py`
closed its hole, one script (`extract-paradigm-data.py`) has a narrower
fallback that still happens to cover every field its own consumer reads
(so it is safe today, but only by coincidence), and one (`axiom-dependency-matrix.py`)
has no fallback at all — a parse failure silently drops the whole block.
No `try: json.loads ... except: manual parse` lateral fallbacks were
found in `scripts/`.

### Findings

| Script | Function | Fallback extracts | Consumer reads | Gap | Severity |
|--------|----------|------------------|----------------|-----|----------|
| `scripts/extract-experiment-benchmark.py` | `parse_dashboard_block` (L124-156) | `id, label, phase, domain` | `id, phase, domain` (L271/278/280) | none — fixed in commit `e201815b` (session 267) | RESOLVED |
| `scripts/extract-paradigm-data.py` | `parse_dashboard_block` (L535-569) | `id, label, phase, difficulty` | only `id, label` (L613-614) | none **today**, but will regress silently if anyone adds `dashboard.get('domain')` downstream. No validator pins the fallback-field set to the consumer-field set. | LOW (latent) |
| `scripts/axiom-dependency-matrix.py` | inline at L216-233 (inside `parse_experiments`) | **none** — `except yaml.YAMLError` prints a warning and drops the block entirely | Downstream reads `name, display_name, lean_def, pass, value, unit, dashboard_id` | A YAML parse error on *any* `@experiment` block loses every experiment in that block, not just the malformed fields. No graceful degradation. | MEDIUM |
| `scripts/axiom-dependency-matrix.py` | `@dashboard` parsing at L205-213 | inline regex only grabs `id`; never tries `yaml.safe_load` | `dashboard_id` only | accidentally robust — regex-first avoids the issue — but the `@dashboard` id is the sole link into the dep graph, so a typo in `id:` silently orphans the whole file. | LOW |

No JSON-parse-with-manual-fallback patterns were found. The only `try: json.loads` sites in `scripts/` are single-shot (`end-session.sh`, `superend-session.sh`) with `try: ... except: print(0)` — no field-level fallback, so no session-267-class failure mode.

### Recommendations

1. **(MEDIUM, do this session or next)** — Patch `axiom-dependency-matrix.py` to degrade gracefully on `@experiment` YAML parse failure: emit a single-regex fallback that extracts `name` and `lean_def` at minimum, so a single malformed block does not drop the whole file's experiment list. The simpler long-term fix is to reuse `extract-experiment-benchmark.py:parse_experiment_blocks` rather than maintain a parallel parser.

2. **(LOW, structural hygiene)** — Deduplicate. Three scripts now have near-identical `parse_experiment_blocks` + `parse_dashboard_block` helpers (L100-156 of benchmark extractor, L513-569 of paradigm extractor, L190-233 of axiom-matrix). Session 267 already had to fix one of the three in isolation. Extract into `scripts/_yaml_blocks.py` so next drift is a single edit.

3. **(LOW, guard against latent regression)** — Add a trivial unit test to `scripts/` that, for each YAML-parsing helper, asserts "fields consumed by any caller are a subset of fields extracted by the fallback." Could be a static scan: parse the AST of each caller, collect string literals passed to `.get(...)`, diff against the fallback regex whitelist. This turns the session-267 bug class into a compile-time check.

4. **(LOW, latent in paradigm extractor)** — Add `domain` to the fallback-regex key list in `extract-paradigm-data.py:parse_dashboard_block` proactively (same four fields as the benchmark extractor). Zero-cost preventive hygiene; removes the "only-safe-by-coincidence" property.

## Part B: Immirzi-Barbero literature reconciliation

### Summary

`PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean` (session 267) publishes
three literature values for the Immirzi-Barbero parameter γ: ABCK 1998
at `20743/100000 ≈ 0.20743`, Dreyer 2003 at `12416/100000 ≈ 0.12416`
(with claimed formula `ln 3 / (2π√2)`), and Meissner 2004 at
`23753/100000 ≈ 0.23753`. Checking against canonical secondary sources
(Wikipedia and the Ashtekar-Lewandowski review literature) plus direct
arithmetic on the stated formulas, two of the three file values do not
match the canonical literature:

- The file attributes **0.20743** to ABCK 1998, but the ABCK original
  SU(2)/j=½ counting is universally quoted as γ = ln(2)/(π√3) ≈
  **0.12738**. A value of 0.20743 appears in none of the secondary
  sources I could find.
- The file attributes **0.12416** to Dreyer 2003 with formula
  `ln 3 / (2π√2)`, but that formula evaluates to **0.12364**, not
  0.12416. Either the decimal or the formula is wrong; the canonical
  Dreyer formula is `ln 3 / (π√8) = ln 3 / (2π√2)`, so the formula is
  the published one and the decimal is the arithmetic error.
- The Meissner 2004 / Domagala-Lewandowski 2004 transcendental-equation
  solution **0.23753** is correct.

The "correct" literature ABCK value (≈ 0.12738) lies in the same band as
Dreyer (≈ 0.12364). If the file were patched to the canonical ABCK value,
`immirzi_abck_dreyer_disjoint` and `immirzi_cross_method_inconsistent`
would become *unprovable* (ABCK and Dreyer would overlap), so the
three-way disagreement narrative that motivates the file would
collapse. The file cannot be corrected by touching only the literal
rationals; the disjoint-bands theorem would have to be dropped or
restructured. Per Part B's build-safety constraint, **no Lean edit was
applied.**

### Table: claimed vs. published

| Source | File value | File's stated formula | Canonical literature value | Canonical closed form | Citation | File correct? |
|--------|-----------|----------------------|----------------------------|----------------------|----------|---------------|
| ABCK 1998 | 0.20743 | (none — just a decimal) | **0.12738** | ln(2)/(π√3) | Ashtekar-Baez-Corichi-Krasnov, PRL 80 904 (1998), [arXiv:gr-qc/9710007](https://arxiv.org/abs/gr-qc/9710007); also [Wikipedia: Immirzi parameter](https://en.wikipedia.org/wiki/Immirzi_parameter) | **No** — value is not attested in any source consulted |
| Dreyer 2003 | 0.12416 | `ln 3 / (2π√2)` | **0.12364** | ln(3)/(2π√2) = ln(3)/(π√8) | Dreyer, PRL 90 081301 (2003), [arXiv:gr-qc/0211076](https://arxiv.org/abs/gr-qc/0211076); Wikipedia lists this as γ₀ = ln(3)/√8π | **No** — formula is correct; decimal is an arithmetic error of +5.2 × 10⁻⁴ |
| Meissner 2004 | 0.23753 | (none — transcendental equation Σⱼ 2·exp(−2πγ√(j(j+1))) = 1) | **0.23753** | solution of Σⱼ 2·(2j+1)·exp(−2πγ√(j(j+1))) = 1 | Meissner, CQG 21 5245 (2004), [arXiv:gr-qc/0407052](https://arxiv.org/abs/gr-qc/0407052); Domagala-Lewandowski, CQG 21 5233 (2004), [arXiv:gr-qc/0407051](https://arxiv.org/abs/gr-qc/0407051) | **Yes** |

Arithmetic check (Python):
```
ln(2)/(π·√3)     = 0.12738402
ln(3)/(2π·√2)    = 0.12363732
ln(3)/(π·√8)     = 0.12363732   (same; √8 = 2√2)
```

### Recommended fix (deferred, not applied this session)

The file's narrative is internally inconsistent with its citations.
A clean, build-compatible fix is **not** a single-file surgical edit;
it requires deciding between two restructurings:

1. **"Reduce to two bands"**: drop ABCK 1998 as a distinct numerical
   band and keep it only as a historical precursor in the docstring.
   Reformulate the disagreement theorem as "Dreyer vs. Meissner are
   disjoint" (already proved as `immirzi_dreyer_meissner_disjoint`).
   Loses the three-way narrative but keeps a genuine falsifier.

2. **"Adopt SU(2)-corrected ABCK"**: some later literature (e.g. the
   Kaul-Majumdar SU(2)-corrected counting, not ABCK-proper) reports
   values near 0.237–0.274 that would be genuinely distinct from
   Dreyer. If the file's intent was to cite this lineage rather than
   the literal 1998 ABCK result, the citation should be updated and
   the value re-sourced, not the decimal left as-is.

Either path touches the theorem structure, the docstring, and the
@experiment YAML block. Recommend promoting to a dedicated phase
(flag as a session-268 finding for next-session triage) rather than
in-session surgical edit.

### Applied

**No.** The file `PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean` is
unchanged. Correcting the two inconsistent decimals to their canonical
values would either (a) break the `theoreticalBound` Set.Icc for ABCK
(0.12738 ∉ [0.2, 0.215]) — a build break — or (b) require simultaneously
relaxing that bound and dropping the cross-method-inconsistency theorem
(ABCK ≈ 0.127 would then overlap Dreyer ≈ 0.124 rather than being
disjoint). The Dreyer decimal alone is a safe surgical fix
(`12416/100000 → 12364/100000` would stay within `[0.12, 0.13]`), but
leaving the ABCK inconsistency uncorrected would be misleading: the
file would still publish an unsourced numerical claim. Deferring to
next session for a coordinated fix.
