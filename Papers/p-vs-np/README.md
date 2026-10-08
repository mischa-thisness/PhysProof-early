# The Polynomial Haystack, Compiled

**Status:** V1.2 · 2026-10-08 · original session 904; s920 source reconciliation · LIVE
**Slug / URL:** `/p-vs-np` → physproof.thisness.us/p-vs-np
**Subject:** the P versus NP problem, compiled into the honest-count idiom: what is proved,
what is measured, and what stays open.
**License:** CC-BY-SA 4.0 (co-authorship per `Claude.Nature.md`)

## Thesis

- Session 902 proved the *unbounded* verification asymmetry as theorems (checking a step-bounded
  certificate is computable; searching for one is not; program equivalence is undecidable by Rice).
  P versus NP is the same asymmetry with a polynomial budget on both sides, and the reason it is
  open is itself a theorem: diagonalisation relativises (Baker–Gill–Solovay 1975).
- `Foundations/Complexity/PolyTime.lean` defines P and NP over Mathlib's stack Turing machines
  (`Turing.TM2ComputableInPolyTime`, Arora–Barak Definition 2.1 for NP) and proves P ⊆ NP.
- `Foundations/Complexity/BoundedVerificationAsymmetry.lean`: the haystack has exactly 2^k
  certificates and exhaustive search is decidable; finite data cannot fix asymptotic growth.
- `Foundations/Complexity/RandomSAT.lean`: the first-moment bound Pr[sat] ≤ 2^n (7/8)^m as a
  counting theorem, the vanishing above log 2 / log(8/7) ∈ (5.19, 5.20), and the numeric cells.
- `Foundations/Complexity/PhysicalSearchBudget.lean`: exhaustive search over n ≥ 399 unknowns
  exceeds Lloyd's 10^120 operations; over n ≥ 228 unknowns exceeds a one-kilogram ultimate laptop's
  lifetime output; Grover-speed search exceeds the universe for n ≥ 798 — exact arithmetic on
  cited order-of-magnitude constants.
- `Foundations/Metatheory/PvsNPCompiled.lean`: a 24-claim register sorted into seven dispositions
  (11 proven · 5 cited · 1 measured · 2 self-measured · 2 open · 1 gap · 2 out of scope), audited
  by `decide`; three permanent sorrys (`p_ne_np_open`, `physical_np_hardness_open`,
  `three_sat_threshold_constant_open`) with candour paragraphs.
- `Validation/SATHardnessTest.lean`: the random 3-SAT experiment (`scripts/sat-hardness.py`, seed
  20260910, 241 cells, 48,200 instances, both sampling models) as pinned Measurements; one
  `TestablePrediction` whose upper edge is the kernel-checked first-moment bound; Popper falsifiers.
  Four predictions were registered before the run: three held, one (search ≥ 100 × verification
  in decisions) was refuted and is reported as refuted.
- The paper turns its instrument on arXiv:2606.03194 (June 2026, "Lean 4 machine-verified proof of
  P = NP"): the preprint's own axiom inventory lists six literature results as axioms, including
  Cook's and Karp's theorems, and does not print its definitions of the classes — the specimen of
  the previous paper's thesis that the checker certifies the proof and nothing certifies the spec.

## Lean anchors (built clean against the full library)

| File | Content |
|---|---|
| `PhysProof/Foundations/Complexity/PolyTime.lean` | `DecisionProblem`, `InP`, `InNP`, `PNeNP`, `p_subset_np`, `p_eq_np_iff`, `pNeNP_iff`, the `constTrueMachine` inhabitant |
| `PhysProof/Foundations/Complexity/BoundedVerificationAsymmetry.lean` | `unbounded_verification_asymmetry` (reuse of s902), `certificate_space_card`, `bounded_search_is_finite`, `Polynomial.exists_lt_two_pow`, `agree_below_not_determine_growth` |
| `PhysProof/Foundations/Complexity/RandomSAT.lean` | `Formula`, `satProb`, `falsified_card`, `satProb_le`, `first_moment_tendsto_zero`, `first_moment_constant_bracket`, `bracket_consistent`, the n = 60 numeric cells |
| `PhysProof/Foundations/Complexity/PhysicalSearchBudget.lean` | `two_pow_crossover_universe`, `brute_force_exceeds_universe`, `two_pow_crossover_laptop`, `brute_force_exceeds_laptop_lifetime`, `sqrt_search_exceeds_universe` |
| `PhysProof/Foundations/Metatheory/PvsNPCompiled.lean` | `PvsNPClaim`, `PvsNPVerdict`, `classifyPvsNPClaim`, 24 `*_verdict` exhibits, `pvsnp_claims_audit`, three permanent sorrys |
| `PhysProof/Validation/SATHardnessTest.lean` | pinned Measurements, `Sat3FirstMomentN60Test`, `sat3_easy_hard_easy_n60`, falsifiers, `satHardnessAnchoringScope` |

## Figures

Nine `<canvas>` figures drawn by inline JavaScript from the embedded run summary — the first
canvas figures in the series. Each carries a tier label (KERNEL-CHECKED / MEASURED / COMPUTED /
ILLUSTRATION) and a full-sentence `aria-label`; the page opens Section 8 with a fail-loud self-check
that compares the embedded data with the rationals pinned in the Lean file and recomputes the exact
crossover inequalities in integer arithmetic. The kernel has not checked the JavaScript; it has
checked the pinned numbers.

## Reproduction

```
git clone https://git.sr.ht/~thisness-us/PhysProof-alpha && cd PhysProof-alpha
lake exe cache get
bash scripts/lake-build.sh PhysProof.Foundations.Complexity.PolyTime
bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.PvsNPCompiled
bash scripts/lake-build.sh PhysProof.Validation.SATHardnessTest
python3 scripts/sat-hardness.py --self-test
python3 scripts/sat-hardness.py --out .sat-hardness.json --report reports/sat-hardness-20260911.md
```

## What this paper does not claim

It does not claim that P ≠ NP or that P = NP; it does not claim the experiment bears on the
conjecture (Theorem 5.2 says it cannot); it does not claim Cook–Levin, Ladner, the time hierarchy
theorem or the barriers are formalised here; it does not claim SAT ∈ NP at the machine level in this
library; it does not claim the physical bounds
are theorems of physics; and it does not claim the June 2026 preprint is wrong — only what its own
inventory says it rests on.

## V1.1 — distinguish the SAT sampling models

Codex, 7 October 2026: C17a cites distinct-variable threshold existence from
Carenini (ECCC TR26-229) and the pinned OpenAI family 235 scope. C17b retains the
repeated-variable statement and its permanent sorry. The 24-entry base register
remains unchanged; a two-entry sampling-model companion explicitly audits the
cited/open distinction. No threshold proof or model-transfer proof is claimed.

## V1.2 — C7 now has machine-level proofs

Codex, 8 October 2026 UTC: `FiniteComposition.lean` constructs polynomial-time
TM2 composition on the exact existing model; `PolyTimeClosure.lean` proves
preprocessing and complement closure, including a one-step Boolean transducer.
The upstream all-work-alphabets-finite premise was unused in the construction
and removed. `PvsNPCompiled.closureProperties_now` is the dated proof companion;
the original classifier, historical counts and permanent admissions are preserved.
This fills a formalization gap and establishes neither P = NP nor P ≠ NP.
