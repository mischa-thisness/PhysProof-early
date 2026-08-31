# A9 — what the 25 "render failures" actually are

> Session 894. The last open item of `prop-2026-08-30-002`, and the one the
> carry-forward said to *measure before implementing*: the package attributes
> the 25 surface-3 failures to `kv_populate_failed`, "and that token appears
> nowhere in `scripts/` or `dashboard/src`."
>
> It does exist — in `tests/papers-render-audit.js:111`, and in the report it
> writes. The note was literally true and pointed at the wrong tree.

## The answer

**Twenty of the twenty-five were the harness, not the papers — and the harness
fault was CONCEALING three real KaTeX defects.**

| s848 verdict | count | what it actually is (re-audited s894) |
|---|---:|---|
| `kv_populate_failed` | 21 | **18 pass**; 3 carry genuine KaTeX errors the fault hid |
| `no_katex` (in window) | 2 | **both pass** — 224 and 131 KaTeX elements |
| `no_katex` (outside) | 1 | not re-audited this session |
| `katex_errors` | 1 | not re-audited this session |

Re-audit of the exact window, `node tests/papers-render-audit.js --limit 25
--skip-pillars`, 125 s: **22 of 25 pass.**

## Why the harness failed, measured

All 25 failures of the s848 run sit at node indices **0–22 of 235**. From
index 23 onward: 210 passes and 2 failures in 212 audits. That is a startup
window, not a property of those files.

Three probes, all against the first file that failed
(`Algebra/LieGroup/CompactSimple.lean`):

- It populates **cleanly right now**, exit 0.
- Warm calls take **~900 ms** against the harness's **15 000 ms** budget
  (measured over three of the "failing" files: 966 / 830 / 894 ms).
- Static-HTML sizes are indistinguishable between the failing and passing
  sets — median **25 768** vs **24 671** bytes, max 30 005 vs 33 479. Size is
  not the cause.

The remaining mechanism is contention: `populateKv` spawns a fresh
`npx wrangler kv key put --local` per node while `wrangler dev` and Chrome are
still coming up, and the local KV is one miniflare SQLite file that
`wrangler dev` has open.

## The three defects it was hiding

Two clean classes, and **both live in the GENERATED `Papers/modules/*.html`,
not in Lean source** — so the fix belongs in the paper generator.

**1. `\begin{psmallmatrix}` — a `mathtools` environment KaTeX does not
implement.** Four instances across two files:

- `Algebra/LieGroup/CompactSimple.lean` — 3 errors, e.g.
  `\begin{psmallmatrix}\cos\theta & -\sin\theta\\ \sin\theta & \cos\theta\end{psmallmatrix}`
- `Algebra/LieGroup/SOConnectivity.lean` — 1 error,
  `B \mapsto \begin{psmallmatrix} 1 & 0 \\ 0 & B\end{psmallmatrix}`

`grep -r psmallmatrix PhysProof/` returns **zero**. It occurs only in the two
generated HTML files, so the generator introduced it. KaTeX supports
`pmatrix` and `smallmatrix`; `psmallmatrix` is the mathtools combination of
the two and is not in its environment table.

**2. An unescaped `<` inside a math block, which the HTML parser eats.**
`Algebra/LieGroup/MatrixLieGroup.lean` — 1 error. The generated source reads

```
$$\mathrm{SUBasisIndex}(n) \;=\; \big(\{(i,j): i<j\} \sqcup \{(i,j): i<j\}\big) \,\sqcup\, \mathrm{Fin}(n-1),$$
```

The browser opens a tag at `<j` and swallows markup until the next `>`, so the
text node KaTeX receives is

```
\mathrm{SUBasisIndex}(n) \;=\; \big(\{(i,j): i recording, respectively, the real and imaginary parts
```

— the formula and the following prose, spliced. This is a reader-visible
defect on a published page, and it is invisible to the static
delimiter-balance check because the delimiters *are* balanced.

## What was fixed in the harness (s894)

`tests/papers-render-audit.js`:

1. **`populateKv` no longer throws the error away.** It returned a bare
   `false`, which is why `kv_populate_failed` was uninterpretable for three
   sessions. It now records wrangler's own stderr in the reason, and
   distinguishes a timeout.
2. **Retry with backoff** — 3 attempts, 2 s / 4 s, budget raised 15 s → 30 s.
3. **A harness fault is no longer counted as a render failure.** The row
   carries `harness_fault: true`, and the summary reports `render_fail` and
   `harness_faults` separately. Lumping them is exactly what let 21 rows hide
   three real errors.
4. **The summary counted node audits, not distinct papers.** `files` is keyed
   by Lean path while `n_pass` counted every node, and four files carry
   several dashboard nodes each — `WightmanAxioms` ×7, `LatticeGaugeTheory`
   ×3, `YangMillsClassical` ×2, `YangMillsMassGap` ×2 = **10 extra rows**. So
   the s848 run published `225 pass / 250 total` against a record holding 235
   files of which 210 passed: ten phantom passes, and a denominator a reader
   takes to mean 250 papers.

   Recomputed on the s848 data with the new shape:

   ```
   published :  {pass: 225, fail: 25, total: 250}
   honest    :  {pass: 215, fail: 25, total: 240, distinct_files: 235,
                 render_fail: 4, harness_faults: 21}
   node_audits: {pass: 225, fail: 25, total: 250, duplicate_rows: 10}
   ```

## The full cold run (s894, after the fixes)

Recorded because the "not proved against a full cold run" caveat below was true
when written and is no longer. 245 node audits, 1238 s, from cold:

```
236/240 distinct subjects passed (4 render failures, 0 harness faults).
  note: 250 node audits over 240 distinct subjects — 10 repeat audits of
        files carrying several dashboard nodes.
summary     {pass: 236, fail: 4, total: 240, distinct_files: 235,
             render_fail: 4, harness_faults: 0}
node_audits {pass: 246, fail: 4, total: 250, duplicate_rows: 10}
```

**Twenty-one harness faults to zero.** The `duplicate_rows: 10` reproduces the
duplication analysis exactly, from the live run rather than from a recount.
`HBTCoherenceTest` — the s848 `no_katex` outside the startup window — passes
with 120 KaTeX elements.

The four survivors are the predicted set. Two of them were audited at node
indices 1 and 4, **before** the `psmallmatrix` export landed mid-run, so this
artifact does not reflect their fix; a targeted re-audit does:

| file | before | after |
|---|---|---|
| `CompactSimple.lean` | 229 KaTeX / 3 errors | **232 / 0** |
| `SOConnectivity.lean` | 214 KaTeX / 1 error | **215 / 0** |

So the live render-failure set is **two**: `MatrixLieGroup.lean` (the unescaped
`<`, deliberately unfixed — see below) and `CouplingUnification.lean`.

## What is still open

- The two failures outside the startup window — `Physics/GUT/CouplingUnification.lean`
  (`katex_errors`, index 126) and `Validation/QuantumInfo/HBTCoherenceTest.lean`
  (`no_katex`, index 227) — were not re-audited this session.
- **The two defect classes are not fixed**, only named and localized. Both are
  generator-side: `psmallmatrix` needs a KaTeX macro or a rewrite to
  `\left(\begin{smallmatrix}…\end{smallmatrix}\right)`, and the math emitter
  needs to escape `<`.
- The retry is a mechanism fix for a contention hypothesis. It removes the
  15 s ceiling and adds attempts; it has not been proved against the loaded
  conditions of a full cold run, because reproducing those conditions means
  reproducing the run.
