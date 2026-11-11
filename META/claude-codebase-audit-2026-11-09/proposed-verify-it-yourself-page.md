# Outline: the smallest "Verify it yourself" page

Proposed home: `docs/VERIFY.md` in the repository, served on the site at `/verify`,
linked from README "Start with a question", from docs/QUICKSTART.md, from CONTRIBUTING.md,
and from every Research-results page ("check this statement yourself").
One page, one screen per level. Each level says what it costs and what it does and does not show.
Everything below was checked read-only at 768f3ac68 on 2026-11-09 unless marked TODO.

## 0. What you are checking (three sentences)

- A Lean theorem that compiles shows: the statement follows from its hypotheses and the axioms it uses.
- It does not show that the statement says what its name says, or that a project axiom is true.
- So the useful check is always two things: the exact statement, and the axiom list.

## 1. One minute, browser only

- Source at the published commit: https://git.sr.ht/~thisness-us/PhysProof-alpha
  (anonymous access works; `main` was 768f3ac68, the same commit as the private origin).
- Plain-language statement pages: https://physproof.thisness.us/results
  Example: the Yang-Mills page says the "unconditional" declaration rests on
  `constructive_yang_mills_existence_axiom` and is not a solution of the Clay problem.
- Exact Lean text: `PhysProof/Targets/YangMillsMassGap.lean` line 283 (conditional form),
  line 492 (the axiom), line 552 (the axiom-backed companion).

## 2. One minute, Python only (no Lean)

```sh
git clone --depth 1 https://git.sr.ht/~thisness-us/PhysProof-alpha && cd PhysProof-alpha
python3 -B scripts/release-audit.py --pillar yang-mills
python3 -B scripts/release-audit.py --version 4.0.0
```

- Today this prints `Verdict: BLOCKED (1 blocker(s))` for Yang-Mills. Say so on the page.
- Explain the two words: SHAPED = every scope axiom is named and every companion is done or tagged
  (bookkeeping); it never means "proved". BLOCKED = at least one named item is missing.
- Six pillar names: awareness, bootstrap, yang-mills, gup, riemann, quantum-cyclic-universe.
- TODO: confirm a `--depth 1` clone is enough for this script (the one tracked fresh-clone build
  receipt was a shallow clone, so builds work shallow).

## 3. About ten to twenty minutes: check ONE theorem with Lean

Cost box: Linux (macOS needs `flock`, or set `LAKE_NO_LOCK=1`); elan; about 7 GB for the Mathlib cache;
6 minutes of download on the owner's connection.

```sh
git clone --depth 1 https://git.sr.ht/~thisness-us/PhysProof-alpha && cd PhysProof-alpha
lake exe cache get                                   # pre-built Mathlib; never skip this
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.Quantum.BellTheorem
cat > /tmp/check.lean <<'EOF'
import PhysProof.Physics.Quantum.BellTheorem
#check @bells_theorem
#print axioms bells_theorem
EOF
lake env lean /tmp/check.lean
```

(Proposed wrapper: `make verify-one M=<module> T=<theorem>` doing exactly these steps.
It must pass the lakefile's Lean options; plain `lake env lean` ignores them.)

Table to print on the page (module closures measured from import lines; axiom lists from a kernel
probe against the compiled library at HEAD):

| Theorem | Module to build | Project modules compiled (of 1,216) | Expected `#print axioms` |
|---|---|---|---|
| `bells_theorem` (root namespace) | `PhysProof.Physics.Quantum.BellTheorem` | 2 | propext, Classical.choice, Quot.sound |
| `PhysProof.it_from_bit` | `PhysProof.Foundations.ItFromBit.ItFromBit` | 11 | propext, Classical.choice, Quot.sound |
| `PhysProof.Awareness.physproof_isAware` | `PhysProof.Foundations.Awareness.PhysProof` | TODO count | propext, Classical.choice, Quot.sound |
| `PhysProof.yang_mills_existence_and_mass_gap` | `PhysProof.Targets.YangMillsMassGap` | 110 | the three above + `compact_simple_classification`; conditional form: the theory and the gap are hypotheses |
| `PhysProof.yang_mills_existence_and_mass_gap_unconditional` | same | 110 | the three above + `compact_simple_classification` + `constructive_yang_mills_existence_axiom` |

Under the table, one honest caveat: on Lean 4.36.0-rc2 the stored axiom tables have a known upstream
defect (the project's honesty-validation record covers it), so the strict route in level 5 is the
stronger check. TODO: owner of that thread words this sentence.

## 4. About an hour and a half: build everything

```sh
lake exe cache get
LAKE_NO_EMIT=1 bash scripts/lake-build.sh
```

Cost box (measured): clone 1.3 GB full history; `.lake/packages` 7.2 GB; `.lake/build` 6.3 GB;
the one recorded fresh-clone run took 6 min (cache) + 60 min (build) on a 24-core, 62 GB machine,
on Lean 4.30 (2026-10-07). TODO: re-measure once on 4.36.0-rc2.
Do NOT run `make session` or `make end`: those are the integrator's lifecycle.
Say plainly whether `make integrity` is expected to pass today and, if not, which gate is red.

## 5. Strict route: selected theorems through six kernels

Link to docs/REPRODUCIBILITY.md "Selected theorem verification". State the entry cost up front:
Linux only, bubblewrap with user/PID/network namespaces, from-source rebuild of the import closure,
default two threads, 2 h timeout per step. Point at `verification/selected-theorems.json` as a
ready manifest (18 theorems; it includes `PhysProof.it_from_bit`, and no Yang-Mills target,
because the strict policy allows only the three standard axioms).

## 6. Latest receipt

One line, kept current by the integrator: commit, date, toolchain, fresh clone yes/no, passed yes/no,
failing step if any, link to the receipt JSON and its sha256.
Today the honest content would be: no receipt on Lean 4.36.0-rc2; the only fresh-clone receipt
(2026-10-07, commit 6c1b60b49, Lean 4.30) failed at the `integrity` step.

## 7. Found something wrong?

The contact route (to be decided by the owner: a SourceHut list/tracker or an e-mail address),
what to include (commit, declaration name, the three-line check file, output), and the licence
of anything you send (CC0, with the exceptions in NOTICE.md).

## What to remove from other files once this page exists

- README lines 500-527 ("Reproducing the audit verdicts", "Building"): shrink to a link plus the cost box.
- docs/QUICKSTART.md "Build it" and the "Run one session" bullet: replace with a link.
- CONTRIBUTING.md "Quickstart" lines 24-30: replace with a link and the worker path.
