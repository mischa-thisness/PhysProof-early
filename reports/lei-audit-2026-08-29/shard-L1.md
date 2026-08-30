# LEI audit 2026-08-29 — shard L1 (surface: lean · rater: L1)

Primary persona: **peer** — a physicist / Lean developer who knows the mathematics but has
not read the project's internal history. Sub-scores: legibility {statement_readability,
orientation} · educational {plg_fidelity_honest, why_present} · interestingness {stakes,
surprise}. Integrity-conservative default: when unsure, the lower score is justified.
Reading protocol per PROMPT-TEMPLATE: head ~150 lines, then middle and tail samples.

## PhysProof/Foundations/Awareness/Core.lean  (ANCHOR)

Definitions-only module for the four-condition `IsAware ε` predicate; the cleanest statement
surface in the shard, whose A4 docstring admits the paper's own predicate is mis-shaped.

| axis | score | sub-scores |
|---|---|---|
| legibility | 91 | statement_readability=94: every predicate is one line — `∃ code, ∀ p, S.f.interp code (S.f.enc p) = S.f.f p` (l.174), `0 < S.P.temperature` (l.191), `∀ e ∈ …, \|e.predicted - e.measured\| ≤ ε * e.errorBound` (l.234); every structure field documented · orientation=88: the module doc (l.49–70) says "Definitions only" and "What this module does _not_ provide" in the first screen; the deduction is the insider trail (`s706`, `s314`, `s340`, `Rich.lean`, `Markers.lean`) in the `@dashboard` desc (l.8) and `IsAware` docstring (l.240–248) that a peer must skip over. |
| educational | 74 | plg_fidelity_honest=62: stated 78, my own confidence 60 (|Δ|=18, inside ±20 but at the edge). The one named break (inspector is external vs A1 needs no external map-maker, l.26) is real; two unnamed inversions remain — "the inspector marks at least one dish as honestly passing instead of rubber-stamping the whole menu" (l.24) is backwards, since a classifier that rubber-stamps every derivation `.genuine` SATISFIES A3 (l.209–210), and "the fridge is genuinely cold" maps `0 < T`, which says nothing about cold · why_present=88: each predicate's docstring gives the reason (A1 "dissolves Lerchner's mapmaker requirement" l.170; A2 "vacuous at T = 0 and nonsensical at T < 0" l.180; A3 non-vacuity l.195–197; A4 "falsifiable rather than self-certifying" l.20) and the "Shape caveat" (l.222–232) explains why the stated A4 is kept despite being the wrong shape. |
| interestingness | 66 | stakes=70: a kernel-checked definition of "awareness" that the paper claims the project itself satisfies, bounded from above by the explicit "AWARENESS is not consciousness" (l.66–69) · surprise=64: the in-file reversal at l.222–227 — read with σ as `errorBound`, A4 "is *unsatisfiable* for any real high-precision point prediction" (Rydberg misses by ~1e11 σ) and "collapses to the tautology `predicted = measured`" for recorded constants; the definition file admits its own headline predicate is the stub-capstone target, not the intended witness. |

A peer can state what the file is for after one screen: five supporting structures, Definition
4.1 (`PhysicalAwareSystem`, l.152), four predicates, Definition 4.2 (l.249). The `@dashboard`
block and NARRATIVE (l.19–20) are complete but dense with session ids the persona cannot
decode. The PLAIN analogy is vivid and its "delicious"/consciousness caveat (l.24) is exactly
right, but its A3 clause inverts the predicate's direction, and the stated confidence of 78 is
generous by roughly the width of that error. The honesty of the A4 caveat is the most
interesting thing in the file and would be the first thing a peer reviewer asks about.

## PhysProof/Analysis/UnboundedOperator/Adjoint.lean

Textbook Reed–Simon Ch. VIII done carefully and sorry-free: adjoint domain via Riesz,
symmetric vs self-adjoint, Hellinger–Toeplitz, `T ⊆ T**`; excellent orientation, low surprise
for a peer.

| axis | score | sub-scores |
|---|---|---|
| legibility | 91 | statement_readability=92: `adjointDomain` carrier is written out as `{ y \| ∃ z, ∀ x : T.domain, ⟪y, T x⟫ = ⟪z, x⟫ }` (l.186–187); `IsSymmetric`/`IsSelfAdjoint`/`IsEssSelfAdjoint` (l.310/330/348), `hellinger_toeplitz (f : H →ₗ[ℂ] H)` (l.548), `le_adjoint_adjoint` (l.582) are the names a peer expects; the explicit `@inner ℂ H _` spelling is the only noise · orientation=90: module doc at l.29–71 has "Main definitions", "Key results", "Important note" (symmetric ≠ self-adjoint), "Connection to Yang-Mills"; a peer knows what the file is for by l.50. Deductions: the REFERENCES block repeats the same Reed–Simon DOI three times (l.128–141) and a stray "gemini-suggest … STATUS: ACCEPTED" comment (l.216–217) is an internal artifact. |
| educational | 84 | plg_fidelity_honest=80: stated 76, my own confidence 72 (|Δ|=4). The "well-behaved machine that accepts every input is secretly tame … must keep a gate on the door" (l.74) is Hellinger–Toeplitz stated correctly for a lay reader, and the named break ("loses what symmetric, boundedness, and T ⊆ T** precisely mean", l.76) is exactly the right caveat · why_present=90: the `adjoint` docstring says why closability is required ("D(T*) is dense if and only if T is closable (Reed & Simon Vol I, Theorem VIII.1)", l.210–214); the "Important note" (l.52–61) says why only self-adjoint operators get a spectral decomposition; `adjointDomain` (l.178–184) explains the Riesz step. |
| interestingness | 40 | stakes=55: "Self-adjointness of the Yang-Mills Hamiltonian is the single most important analytic property needed for the mass gap problem" (l.65–66) is a real stake, but this file is the textbook layer beneath it, and says so · surprise=28: nothing here surprises a peer who knows Ch. VIII; the closest thing is the aside that `diagOpMax_isSelfAdjoint` has a "Nelson-free proof" (l.369), which points elsewhere. |

The header is 164 lines of `@dashboard` / module doc / PLAIN / REFERENCES / NARRATIVE before
`noncomputable section` (l.166), but the module doc a peer needs sits at l.29 so the length
does not hurt. The proofs are annotated step-by-step (e.g. the `WithLp 2 (H × H)` transfer at
l.230–251) which makes them auditable rather than opaque. The file is honest about being
scaffolding ("A toy" is not claimed, but "Connection to Yang-Mills" is about what is *needed*,
not what is done), and the `#check` lines at l.627–628 are the only inline tests.

## PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean  (ANCHOR)

The spine of the spectral pipeline: a 5606-line file whose header still says "the remaining
sorry … is the irreducible analytical bottleneck" while its body (from l.1819, l.1991) kernel-checks
that the load-bearing axiom is refuted and, at general `H`, inconsistent — the most interesting
and the worst-oriented file in the shard.

| axis | score | sub-scores |
|---|---|---|
| legibility | 47 | statement_readability=62: `pvmIntegralMap` (l.96–100) carries a five-hypothesis signature with an explicit `hconv : ∀ x, ∃ l, Tendsto …`; the load-bearing axiom's statement, reproduced at l.2440–2453, is a 14-line quantifier stack over `Finset.sum (Finset.range (2 * m * 2^m)) (fun k => let ik := …; let val := …)` that a peer cannot take in at a glance; the refutation lemmas (`dSeq`, `tv`, `floor_two_pow_third`, l.2031–2075) are by contrast crisp · orientation=35: the `@dashboard` block (l.1–23; `integrity: 100 · findings: 0 · contagion: 0 · auditDate: 2026-04-04`), the module doc (l.24–35) and the NARRATIVE (l.37–48, "The remaining sorry …") describe a state the file itself has since overturned — "SESSION 211 iter7 REFACTOR: sorry → axiom" (l.1819), "Kernel-checked refutation of the statement above (s800)" (l.1986), "the general form is inconsistent, not merely false at one instance" (l.2400). The first true description of the file's state is ~1800 lines in, and there is no `/-! #` section header at all before l.1991. |
| educational | 56 | plg_fidelity_honest=30 (FLAG |Δ|=30): stated 70, my own confidence 40. The coins-into-bins staircase (l.51) is the right picture of `stepApprox`, but it asserts "makes the steps infinitely fine so the staircase settles onto the true smooth curve" — precisely the convergence the file refutes for bounded measurable `f` (l.1999–2007: "Left-endpoint dyadic sampling of a bounded measurable symbol does not converge … the Borel calculus does") and proves only on the continuous path; the "2×3 = 6" multiplicativity it advertises is `integralBounded_comp`, which the tail guard skips for "transitive sorry via stepApprox_convergence" (l.5581–5582). The named break (bins are projections; drawing omits multiplicativity) misses the real one · why_present=82: the axiom docstring (l.1819–1868) is a full "Why this is still an axiom" history with attempts listed; the refutation docstrings explain why hypothesis form ("Writing that discharge into the library would put a closed proof of `False` in the environment", l.2413–2416), why "containment, not repair" (l.2436); even the tail comments say why each `assert_no_sorry` is commented out (l.5557–5564, 5591–5595). |
| interestingness | 92 | stakes=92: "Every declaration whose axiom closure reaches `weighted_stepFun_L2_convergence` is derivable from `False` and therefore establishes nothing … 54 declarations, spanning the spectral bridge (`SpectralMeasure.Represents`, a *definition*, so the axiom sits in statements and not only in proofs), Stone's theorem, the Osterwalder–Schrader road and the Riemann pillar" (l.2419–2432) · surprise=92: a named, kernel-checked reversal — the countermodel is the Dirac PVM at θ = 1/3, "no Liouville number is needed … the mechanism is not approximation quality but pure oscillation" (l.2000–2003); a second sub-axiom was earlier found FALSE by "indicator of dyadic rationals" (l.1833–1836); and the file corrects its own prior sentence in place ("s801 correction to the sentence that used to end this paragraph … Neither half held", l.2017–2028). |

Secondary persona delta: the project's own agent reader, who knows s800/s801, would score
legibility roughly +20 — the orientation failure is specific to a reader who trusts the header.
The mechanical pre-score (legibility 73) reads the `@dashboard` body at l.23 as "exposition";
for this persona that exposition is the problem, not the remedy. The proofs sampled at
l.3300–3360 are well annotated ("DIRECT proof (s573): mirror … rather than bridging through …
which drags in the axiom"). This file needs a header that states what its own l.2400 states.

## PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean

A multiplication operator with `σ = {0} ∪ [Δ, ∞)`, sorry-free and axiom-clean, that says three
times over that it is a toy and not Yang–Mills — model orientation, modest stakes.

| axis | score | sub-scores |
|---|---|---|
| legibility | 94 | statement_readability=95: `gapSymbolReal Δ x = if x ≤ 0 then 0 else x + Δ` (l.98), `gapSet Δ = {0} ∪ {z \| z.im = 0 ∧ Δ ≤ z.re}` (l.104), `essRange_gapSymbol` (l.140–141), `gappedOperator_continuousSpectrum … = {z \| z.im = 0 ∧ Δ ≤ z.re}` (l.484–485) — every headline is one line · orientation=93: the copyright-header module doc (l.4–31) gives the symbol, the spectrum, and "What this is and is not" — "It is *not* progress on the Yang–Mills mass gap — the YM Hamiltonian is **not** a multiplication operator" (l.20–22) — before any code; the session ids s635/s636/s637 are explained inline ("s635 proved the unbounded spectral theorem", l.6). The only deduction is that the disclaimer is restated three times (l.19–24, l.46, l.62–63). |
| educational | 90 | plg_fidelity_honest=88: stated 85, my own confidence 82 (|Δ|=3). The lobby-at-0 / ramp-from-Δ / nowhere-in-between picture (l.66) is exactly point spectrum `{0}` with an honest eigenfunction (`1_{(-1,0)}`, l.60) plus continuous spectrum `[Δ, ∞)`, and the named break ("on the ramp only approximate states exist at each height", l.68) is the right one · why_present=92: `essRange_gapSymbol`'s docstring gives both directions with the reason ("a `z ∉ {0} ∪ [Δ, ∞)` has positive `infDist` to that closed set; since *every* value of `φ` lies in the set …", l.134–139); `gappedOperator_continuousSpectrum`'s docstring names its three conjuncts and why each holds (l.474–483). |
| interestingness | 42 | stakes=55: "the cleanest formal statement of 'a spectral gap'" (l.19–20) and "a machine-checked witness that the in-house framework can express a gap" (l.24) — a clarity stake, honestly bounded · surprise=30: no reversal; the result is what σ(M_φ) = essRange φ predicts. The only non-obvious work is the dense-range argument "via window-indicator orthogonality testing" (l.46, l.380–440), and `#print axioms` at l.540 verifies the axiom-clean claim rather than asserting it. |

The `#check` battery (l.531–539) plus `#print axioms` is exactly CLAUDE.md principle 6 done
right. For a peer this is the file to read first in `UnboundedOperator/` — it demonstrates the
framework's vocabulary on one worked example and refuses to oversell.

## PhysProof/Foundations/Awareness/Sun.lean

Applies `IsAware` to the Sun and proves the Sun is NOT aware; excellent orientation and honesty
in the docstrings, but the PLAIN block describes a different file's energy ledger and inverts
the direction of the headline inequality.

| axis | score | sub-scores |
|---|---|---|
| legibility | 91 | statement_readability=92: `sun_fails_core_A3 : ¬ HonestlyClassifies sunAwareSystem` (l.181–182), `sun_not_isAware (ε) : ¬ IsAware sunAwareSystem ε` (l.193), the capacity conjunction at l.205–208 and the iff at l.219–222 are all one screen; even the permanent sorrys' statements (l.253–258, 280–284, 306–310) read plainly · orientation=90: the module doc's "The honest verdict" bullets (l.85–98: A2 holds genuinely · A3 fails as-is · A1/A3/A4 intrinsic organization is open) orient a peer in thirty seconds; insider terms ("HonestGaps/ChiangTest idiom", "s646 idiom", `assert_pure_kernel`) are present but each is explained where used (l.225–235). |
| educational | 60 | plg_fidelity_honest=30 (FLAG |Δ|=39): stated 74, my own confidence 35. The PLAIN block (l.49) says "the sunlight actually reaching Earth falls short by many orders of magnitude — only if you could turn the Sun's *entire mass-energy* into computation would you have enough" and the SVG caption reads "sunlight ≪ needed" (l.66). This file's headline theorem says the opposite direction: `biosphereNeuronalRate_ops_per_s < sunLandauerRate_ops_per_s ∧ biosphereInfo_bits < sunBekensteinCapacity_bits` (l.207–208), "dwarf the biosphere by 19–44 OOM" (l.90). I checked `SolarComputeSubstrate.lean`: every theorem there is `sun_*_exceeds_biosphere`; the "falls short" ledger belongs to `GaiaSimulation.lean` (its l.302 pointer). The analogy never mentions A1–A4 or the verdict except in its "breaks" line, which is honest about consciousness but not about the subject · why_present=92: every declaration says why — `sunClassifier` "deliberately **never `.genuine`**" with the reason (l.136–141), the CANDOR paragraphs on each permanent sorry explain why the literal Prop is provable with degenerate witnesses and why the sorry is kept anyway (l.246–250, 274–277, 300–303). |
| interestingness | 66 | stakes=62: the paper's provocative headline versus "the honest punchline the paper's provocative headline must not obscure" (l.191–192) — the Sun has the capacity and lacks the organization · surprise=70: a file whose dashboard label begins "AWARENESS audit of the Sun" proves `sun_not_isAware` (l.193–195); and its three open questions are admitted to be "provable with degenerate witnesses" — `selfCode := []` closes A1 "by `rfl`" (l.246–248) — so the sorry is "a symbolic permanent marker" rather than a mathematical gap. The quiet aside that this classifier is "strictly more honest than the silicon witness's empty-derivation-is-genuine classifier" (l.140–141) tells a peer that the PhysProof instance's own A3 witness is degenerate. |

The mechanical pre-score (educational 100) counts the PLAIN block as present and the two
`example`s (l.332, l.335) as tests; it cannot see that the analogy is aimed at the wrong file.
The inline `example : ThermodynamicGrounding sunAwareSystem ∧ ¬ IsAware sunAwareSystem 0.03`
(l.335) is the thesis as a pair and is the best single line in the file.

## PhysProof/Analysis/UnboundedOperator/Spectrum.lean

Resolvent set, spectrum, and the point/continuous/residual decomposition for unbounded
operators, with `spectrum_real`, the resolvent identity and Neumann-series openness — clean
textbook material, fully proved, no surprise.

| axis | score | sub-scores |
|---|---|---|
| legibility | 93 | statement_readability=93: `spectrum = resolventSetᶜ` (l.197–198), `pointSpectrum = {z \| ∃ x : T.domain, x ≠ 0 ∧ T.shiftByScalar z x = 0}` (l.207–208), `continuousSpectrum` and `residualSpectrum` as three-clause set-builders (l.213–221); `resolventSet` (l.190–194) encodes "bounded inverse" as `∃ R, ∀ y, ∃ x, shift x = y ∧ R y = x`, which a peer will parse but would have written as `R ∘ shift = id` · orientation=92: "Main definitions" / "Key results" / "Connection to Yang-Mills" (l.30–65) then NARRATIVE (l.135–156); the REFERENCES block carries auto-enricher oddities ("PAPER: Reed & Simon Vol I, Theorem III.12 … cited_by: 349", l.121–124) that a peer will skip. |
| educational | 81 | plg_fidelity_honest=74: stated 77, my own confidence 68 (|Δ|=9). The tuning-dial picture (l.68) gets the Neumann series right ("summing smaller and smaller correction terms") and the YM picture right ("one lone reachable note at zero, then a whole reachable band beyond a forbidden gap"), and the break line admits it "blurs the resolvent set … with the spectrum itself"; but the phrase "no allowed note sits right on the edge of a forbidden one" describes openness of the *resolvent* set inverted, and the block never mentions `spectrum_real`, the most physical result in the file · why_present=88: `resolventSet`'s docstring lists the three conditions and why (l.184–189); `continuousSpectrum` says "so the inverse exists but is unbounded" (l.210–212); `closed_bijective_boundedInverse` names the closed-graph route (l.224–229); NARRATIVE ties real spectrum to real measurement outcomes (l.149–152). |
| interestingness | 38 | stakes=55: "The mass gap is a spectral property: … σ(H) = {0} ∪ [Δ, ∞) with Δ > 0" (l.60–61) is the definitional stake, stated once and plainly · surprise=25: nothing a peer does not expect from Reed–Simon VII.11; the NARRATIVE's note that three previously-sorry'd declarations "are now complete" (l.152–155) is a closure, not a reversal. |

The long proof of `resolventSet_isOpen` (l.847–975) is annotated at every step ("Chain:
↑(a-b) = ↑xab = R₀((T-z₀)(a-b)) …", l.947–948), which makes an otherwise dense Neumann-series
argument auditable. The `#check`s at l.684–686 and l.737 are the inline tests.

## PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean

Billed as "THE main theorem of the Computable Physics infrastructure"; the statements are
readable and honest about their session-204 vacuity, but a peer sees within a minute that the
"bootstrap" ignores its `_pred` argument and the flagship witness is the 2×2 zero Hamiltonian
at precision 1.

| axis | score | sub-scores |
|---|---|---|
| legibility | 75 | statement_readability=80: `physical_predictions_are_computable` (l.187–191) is one existential with an equation and an error bound, readable at a glance; `digital_physics_prediction_bootstrap (_pred : PhysicalPrediction) : ∃ steps hs T hT, 0 < landauerBound steps T hT` (l.237–243) is readable — and its underscore binder tells a peer the prediction plays no role; `it_from_bit_for_predictions` (l.386–400) is a three-way conjunction with a comment per conjunct · orientation=70: the module doc (l.21–55: "Main theorems", "The argument" in seven steps, "Wheeler's 'It from Bit' closure") is clear about what is *claimed*; the session-205/206 notes ("was vacuous in session 204", l.170–177, l.293–300) are clear about what was *wrong*; the reader has to reconcile the two, and the header does not help. |
| educational | 49 | plg_fidelity_honest=38 (FLAG |Δ|=33): stated 78, my own confidence 45. The break line (l.76: "only the structural pipeline and the error bound are proved (true eigenvalue convergence is still deferred)") is honest and important — but the analogy itself still says "a finite recipe pins the spectral gap to any precision", and the file's own comment says agreement with the true eigenvalues "is sorry'd in `bisectNth_converges_to_ith`" (l.217–218), so what is proved is that a `ComputableReal` named `computableSpectralGap` approximates *itself* within its own `error_bound`. "Running that recipe is itself a physical act that costs a little energy" maps to a theorem that never looks at the recipe (`_pred`, l.238). A stated 78 sits on top of a break line that already concedes the analogy's core · why_present=60: "Physics interpretation" (l.162–169) and the seven-step argument (l.36–47) explain why the *intended* result matters; the `digital_physics_prediction_bootstrap` docstring says "This theorem proves step 3: any prediction computation has a strictly positive energy cost" (l.246–248), which the statement does not establish — the why is present and partly misleading. |
| interestingness | 42 | stakes=45: the intended claim — every finite-dimensional rational-Hamiltonian prediction is computable without `Classical.choice` — is a real stake; the delivered theorems carry a small part of it, and the file says so in the s205/s206 notes · surprise=40: the specific reversal a peer meets is that the capstone's concrete witness is `⟨2, le_refl 2, ⟨fun _ _ => 0, fun _ _ => rfl⟩, 1, one_pos⟩` (l.404–405) — the zero Hamiltonian at precision 1 — and the bootstrap reduces to `landauerBound_pos 1 one_pos 1 one_pos` (l.252). Informative, but as an anti-climax. |

The file is honest at the comment level ("STATEMENT STRENGTHENED AND PROVED: session 207",
l.408; the vacuity post-mortems) and overclaims at the header level ("capstone", "closes
Wheeler's loop"). For this persona the honesty wins on legibility and loses on education: the
PLAIN analogy and the bootstrap docstring both describe the theorem the file wanted rather than
the one it has.

## PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean

Frame conditions for one Brainfuck scan-loop iteration: one structural lemma
(`bfExecOne_tape_away`) plus five `native_decide` checks at 15,872 runs each — small, honest
about its trust base, and carrying a specific s787 correction of a false blanket justification.

| axis | score | sub-scores |
|---|---|---|
| legibility | 77 | statement_readability=82: `bfExecOne_tape_away … (hi : i ≠ s.pointer) : s'.tape i = s.tape i` (l.127–130) is the frame lemma in one line; `scan_iter_frame_0 : scanIterFrameCheck 0 0 0 = true := by native_decide` (l.221) is readable but its meaning lives in the 13-line `Bool` def (l.195–207) — a peer must read the def to know what "frame condition" covers · orientation=72: the `@dashboard` desc (l.8) and NARRATIVE (l.20–31) say exactly what and why in two sentences; deductions for the TRUST BASE preamble (l.61–80) that says "the prose below describes the pre-s787 state" and then describes a state that still holds, for the same 12-line docstring pasted verbatim five times (l.209–277), and for a REFERENCES entry that attaches a Bloomsbury DOI to "GapDetector.lean lines 484-504" (l.54–56). |
| educational | 86 | plg_fidelity_honest=84: stated 85, my own confidence 80 (|Δ|=5). The robot that only changes the box it stands on (l.34) is the frame condition; "by reasoning about each move and by exhaustively re-running it" is the structural-lemma / `native_decide` split; the named break ("distant cells are inferred never-visited because they survive both extremes", l.36) is the two-value argument of l.119–123, stated correctly · why_present=88: the two-value argument is explained (l.119–123), the split-from rationale is given ("exit code 134 crashes when too many native_decide proofs are compiled together", l.90–92), and the trust decision comes with its number ("Kernel `decide` spends ~33 minutes and then dies at `whnf` (500000 heartbeats)", l.213–214). |
| interestingness | 49 | stakes=40: "These five frame checks are the largest compiler-trusted goals left in the repository" (l.214–215) — a trust-base stake, small in scope · surprise=58: the s787 measurement — "the old blanket justification — 'the kernel cannot run a Brainfuck interpreter over thousands of fuel steps' — was measured in s787 and is false below roughly 10^3 interpreter steps and true above roughly 10^6 … two sites out of twenty carried a twenty-minute build that fell to seven seconds once they were reverted. The underlying error was reading *fuel* as a step count" (l.70–76). |

A peer will trust this file more than most because its remaining trust is quantified rather than
excused. The five-fold docstring repetition is the one editorial defect: it triples the file's
length without adding a fact.

## PhysProof/Foundations/Pregeometry/SpinNetwork.lean

Spin networks on `SimpleGraph` with the area eigenvalue formula; proves `area_gap_pos` and
leaves the volume operator, triangulation duality and holonomy as opaque-Prop placeholders
discharged by same-named axioms — honest about it, but the four `assert_no_sorry` guards on
axiom-backed theorems are vacuous.

| axis | score | sub-scores |
|---|---|---|
| legibility | 82 | statement_readability=78: `SpinNetwork` (l.150–160) and `areaEigenvalue gamma_lP2 edges = 8 * π * gamma_lP2 * Σ sqrt(j(j+2)/4)` (l.191–193) are clean; `area_gap_pos` (l.236–237) is one line. Deduction because `theorem volumeOperator_selfAdjoint : VolumeOperatorSelfAdjointHolds := VolumeOperatorSelfAdjointHolds.placeholder` (l.374–375) and its two siblings (l.401–402, 424–425) are theorems whose statements are `opaque … : Prop` — readable in the sense that a peer sees at once they carry no content · orientation=86: NARRATIVE (l.20–32) says what is proved and that the rest is "typed placeholders pending deeper representation theory infrastructure"; the module doc (l.82–126) gives the area and volume formulas and the pregeometry link; the `diffRationale` still says "True placeholders" (l.10), one session behind the s243 opaque upgrade. |
| educational | 83 | plg_fidelity_honest=82: stated 66, my own confidence 75 (|Δ|=9) — the fishnet with stamped strands and a cut whose size is a sum over crossed strands (l.35) is the area operator faithfully, and the block itself says the grand claims are "named placeholders rather than finished proofs"; the named break (stamps hide SU(2) irreps and the Casimir `j(j+2)/4`, l.37) is correct. A stated 66 is, if anything, conservative · why_present=84: the twice-spin encoding is explained (l.187–189, citing A&L Thm 3.1); `area_gap`'s docstring says why it is "the fundamental prediction of LQG" (l.219–224); `areaSpectrum_discrete`'s docstring explains why only a surrogate is stated ("requires the Ashtekar-Lewandowski measure, which is not yet in Mathlib", l.264–270) and that it replaced "a silent axiom-discharge" (l.272–273); each placeholder carries DIFFICULTY and REFERENCE lines. |
| interestingness | 36 | stakes=45: "the most concrete prediction of any quantum gravity approach: there exists a minimum nonzero area" (l.9) is the stake; what is proved is that `8π·γ·√(3/4) > 0` when `γ > 0` (l.236–247), and a peer sees the distance · surprise=28: none mathematical; the one thing a peer notices is that `assert_no_sorry spinNetwork_from_triangulation` etc. (l.435–438) guard theorems whose bodies are axioms, so the guards cannot fail — the honest-count framework's own blind spot, visible in one file. |

A clean, modest file whose header and PLAIN block are more honest than its guard block.

## PhysProof/Mathlib/MatrixMeasurableSpace.lean

A 56-line shim: Mathlib at the pin gives `Matrix m n ℂ` a topology but no `MeasurableSpace`,
so the Borel σ-algebra, its `BorelSpace` certificate, and second-countability are declared
here — three instances, no theorems, no PLAIN block, and every line says why it exists.

| axis | score | sub-scores |
|---|---|---|
| legibility | 95 | statement_readability=96: `instance matrixMeasurableSpace … : MeasurableSpace (Matrix m n ℂ) := borel _` (l.41–42), `matrixBorelSpace := ⟨rfl⟩` (l.45–46), `matrixSecondCountable := inferInstanceAs (SecondCountableTopology (m → n → ℂ))` (l.52–54) — nothing to decode · orientation=94: the module doc (l.21–29) states the gap ("the type synonym does not inherit the pi `MeasurableSpace`"), the consumer ("what every measure on a matrix group needs") and the exit condition ("if Mathlib grows its own instance at a future pin, this file retires in the bump") in eight lines; the `@dashboard` refs to "road-003 U2" and a `META/` audit file are insider pointers a peer will skip. |
| educational | 66 | plg_fidelity_honest=40: no PLAIN block is present — the item states no analogy and no confidence, so there is nothing to be honest about; scored low rather than N/A per the rubric, with the note that for a three-instance shim the absence is reasonable · why_present=92: each instance's docstring gives its reason and its consumer ("Needed by `Pi.borelSpace` when the configuration space `E → SU(N)` asks for its Borel certificate", l.48–51; "The declared σ-algebra IS the Borel one — by construction", l.44). |
| interestingness | 32 | stakes=35: "the Haar measure on matrix groups cannot even be typed" without this (l.13) — a small, concrete stake on the Wilson–Gibbs road · surprise=30: a peer Lean developer may be mildly surprised that the pinned Mathlib has no `MeasurableSpace (Matrix m n ℂ)`; that is the whole content. |

Exactly what a shim should look like. The mechanical educational score of 0 (no PLAIN, no
examples) penalises the file for not having a story; for this persona the "why" is complete.

## PhysProof/Physics/CondensedMatter/JosephsonRelation.lean

Flux quantization `Φ = n·h/(2e)` derived as a genuine iff from `Complex.exp_eq_one_iff`, the
femtoweber value enclosed in a kernel-checked rational band, and the exact metrology triangle
`K_J·Φ₀ = 10⁶`, `K_J²·R_K = 4/h` over the two CODATA literals — a small file with an unusually
clear "derived vs asserted" ledger.

| axis | score | sub-scores |
|---|---|---|
| legibility | 94 | statement_readability=94: `condensate_singlevalued_iff : exp(I·(q/ℏ·Φ)) = 1 ↔ ∃ n : ℤ, q/ℏ·Φ = 2π·n` (l.100–102), `flux_quantized … : ∃ n : ℤ, Φ = n * (2π / qOverHbar)` (l.133–135), `fluxQuantumFemtoWeber ∈ Icc (206/100) (208/100)` (l.198–199), `josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6` (l.243–244) — every headline is one line and unit conventions are spelled out · orientation=94: the module doc's "What is derived vs. asserted (honest)" (l.54–72) separates Part A (genuine iff) from Part B ("*not* a first-principles derivation of the number: it is exact arithmetic on the CODATA-2018 *defined* values") before any code. |
| educational | 89 | plg_fidelity_honest=86: stated 76, my own confidence 80 (|Δ|=4). The hand-around-a-clock-face that must land after whole turns (l.19) is exactly `exp_eq_one_iff`; the named break ("not why the quantum is h/2e specifically (the 2 = Cooper-pair charge), and the … AC Josephson relation … is not depicted", l.21) is the right caveat · why_present=92: unit collapses are written out "so the three hidden powers of ten are auditable" (l.203–206); the reason for the exact triangle is stated with its provenance — "a drift in any one definition breaks two identities, even when every band still passes (the s705 flip test showed a 9th-digit drift in `h` is band-invisible but exactness-fatal)" (l.268–271); the non-vacuity `example` at l.123–124 says why it is there ("Confirms the `iff` is not vacuous"). |
| interestingness | 52 | stakes=50: textbook physics, but a real methodological stake — "Previously the validation node JosephsonTest asserted 2.0678 fWb as a hand-entered literal in a docstring; this module instead DERIVES the winding structure" (l.10), a witness-depth upgrade · surprise=55: the specific finding that tolerance bands cannot see a 9th-digit literal drift while exact identities can (l.9, l.268–271) — a small, named reversal about what a "passing" validation proves. |

The `#print axioms` battery (l.309–316) backs the axiom-cleanliness claim rather than
asserting it. Nothing here is deep; everything here is checkable, which is the point.

## PhysProof/Foundations/Metatheory/Soundness.lean

Lean4Lean's metatheorems as axioms, a Gödel encoding of `VExpr`, and the self-referential
`self_verification_chain` — reopened as an honest sorry in s647 after its sorry-free form was
found to verify nothing, and in s803 shown by Cantor's diagonal that its planned repair is
unwritable at the current type.

| axis | score | sub-scores |
|---|---|---|
| legibility | 84 | statement_readability=84: the axioms read as standard metatheory — `IsDefEq env n ctx e e' α → e.Closed ctx.length ∧ …` (l.204–207), `IsDefEq … → IsDefEq env n (ctx ++ ctx') e e' α` (l.229–232); `self_verification_chain` (l.562–583) is three commented link hypotheses and a conclusion a peer can hold in one screen; `no_injective_venv_byte_encoder (enc : VEnv → List UInt8) : ¬ Function.Injective enc` (l.754–755) is one line · orientation=84: the module doc (l.31–64) lays out the metatheorems, the four-step kernel–BF bridge and the tie to `make envcheck`; the NARRATIVE (l.114–140) states the weak-sense caveat plainly ("they witness that SOME register machine or BF program halts on all inputs, not that it computes the same result as `typeCheck`; their names overstate their types"). High insider density (s242/s253/s647/s803, `Lean4LeanAdapter`) but each reference is explained in place. |
| educational | 87 | plg_fidelity_honest=82: stated 67, my own confidence 72 (|Δ|=5). The inspector who stamps documents and the question whether the stamping job can be written as a toy-machine recipe (l.67) is the right picture; the block itself says the closing claim "is honestly left unfinished", and the break line names both softenings (the dashed loop is the sorry; the green stamp hides that the metatheorems are imported axioms). A stated 67 is fair; the s803 Cantor result postdates the analogy and is not depicted · why_present=92: why axiomatize rather than reproduce (l.176–179), a discharge target per axiom (l.198–201, 223–226), why the flagship was reopened (l.535–546), why its degeneracy was made kernel-checked ("for 156 sessions the warning was prose", l.597–600), and "What this does and does not license" on the Cantor theorem (l.746–752). |
| interestingness | 76 | stakes=65: "PhysProof proves that BF can simulate the very typechecker that verifies PhysProof … a CONSISTENCY CHECK" (l.530–533), with the honest admission that the marquee theorem is currently a sorry · surprise=82: two named reversals. s647: the previous sorry-free `self_verification_chain` "closed the marquee self-reference claim sorry-free while verifying nothing about the chain" — `h_sound` and `h_itfrombit` unused, `h_bf` containing the conclusion, the docstring claiming "a sorry that did not exist" (l.535–546). s803: the docstring's repair plan ("pin `inp` to a concrete encoding of `(env, decl, fuel)`") is impossible at the current type — `VEnv.defeqs : VDefEq → Prop` makes `VEnv` uncountable, so "the pinned encoding is not unwritten, it is unwritable until `VEnv` changes shape" (l.669–676), proved via `Function.cantor_injective` (l.754–759). The echo program `,.` satisfies the flagship's conclusion (`self_verification_chain_conclusion_degenerate`, l.655–663), kept as "a two-sided tripwire". |

The REFERENCES block carries its own s647 note that the auto-enricher had attached "a LiDAR
semantic-segmentation abstract" to Carneiro 2024 (l.105–112) — the same enrichment defect
visible in other files of this shard, here caught and documented.

## PhysProof/Geometry/FiberBundle/AssociatedBundle.lean

The associated bundle `P ×_G F` with the function/equivariant-map correspondence proved in
full at the set level; total space, adjoint bundle, covariant derivative and frame bundle are
declared placeholder types and say so.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | statement_readability=85: `functions_equiv_equivariant_maps … : Nonempty ((M → F) ≃ (EquivariantMap PB F rho))` (l.261–268) with `hrho_one`/`hrho_mul` spelled out; the placeholders are transparently placeholders — `CovariantDerivativeAssoc … : Type _ := (M → F) → M → TangentData M → F` (l.437–445), `FrameBundle (_E) n M := M × (Fin n → Fin n → ℝ)` (l.472–474, with `_E` unused) · orientation=84: "Connection to Yang-Mills" / "Main definitions" / "Physics background" (l.38–62) and a NARRATIVE that says which definitions "remain placeholder types (P x F, M x matrix, and a function signature respectively)" (l.140–145). Deductions: a `-- gemini-suggest … STATUS: ACCEPTED` exchange sits inside the module doc (l.31–32); the REFERENCES block attaches a *Science* DOI and `cited_by: 1` to Kobayashi–Nomizu (l.94–97); and the header does not say that the correspondence is purely set-theoretic — the "section σ" is `choose σ hσ using PB.proj_surjective` (l.270), a choice function, and no topology on `M → F` is involved, so a peer expecting the smooth statement must find that in the proof. |
| educational | 82 | plg_fidelity_honest=82: stated 68, my own confidence 72 (|Δ|=4). Paint on a curved wall described either pointwise (section) or by a twist rule on a scaffold (equivariant map), equal "once you fix one reference rung" (l.65) — accurate, and "A few supporting pieces … are still rough sketches" is the honest note; the named break (hides ρ(g) and free/transitive action, l.67) is right · why_present=82: the `AssocTotalSpace` docstring says why the quotient is not taken ("enforced structurally via `EquivariantMap` and `AssocSection`", l.161–163); the NARRATIVE says why the correspondence is "the formal backbone of gauge theory" (l.137–140); `FrameBundle`'s docstring says what a proper implementation would do (l.469–471). |
| interestingness | 33 | stakes=40: "Matter fields in Yang-Mills theory are sections of associated bundles" (l.40) is the stake; what is delivered is a set-level equivalence over product types · surprise=25: none; given a choice of fiber representatives the equivalence is the standard trivialization argument, and the proof's step comments (l.274–300) make that visible. |

Honest about its placeholders, silent about its topology-free scope. The `#check` battery
(l.484–490) is present.

## PhysProof/Physics/QFT/Axioms/Reconstruction.lean

Osterwalder–Schrader reconstruction: a genuine, sorry-free contraction/Cauchy–Schwarz pipeline
under a top-level bridge that is an axiom, an inhabitation-form "unconditional" companion
discharged by the free field without using `os`, one honest sorry, and a kernel-checked
tripwire proving that sorry's conclusion from `0 < Δ` alone.

| axis | score | sub-scores |
|---|---|---|
| legibility | 76 | statement_readability=72: the pipeline theorems (`OS_cauchy_schwarz` l.941, `OS_contraction_property` l.1254) read cleanly; the load-bearing ones are readable *as* what they are — `OS_reconstruction (_os) … (qft : WightmanTheory Unit H_space) (hnt : qft.isNontrivial) : ∃ … qft.isNontrivial := ⟨H_space, hnag, hips, hcs, qft, hnt⟩` (l.1513–1531) is the conditional-form pattern and its comment says so; `OS_timeSemigroup_c0 (_os)` (l.1433–1439) is inhabited by "the trivial identity semigroup on ℂ". The `OSTheory.toReflectionPositive` body (l.259–300+) repeats an eight-line `let e := WithLp.equiv …` block four times and is hard to read · orientation=80: the module doc's "Sorry status" (l.67–85) and the NARRATIVE (l.170–197) give an accurate, corrected picture — "the top-level reconstruction and forward mass-gap transfer are axiom-backed; the C_0-semigroup and Wightman-to-OS statements are disclosed trivial-witness closes"; the `@dashboard` block (l.1–28: `milestone: true`, `integrity: 100`, `auditDate: 2026-03-17`) predates the two audits the body describes and a peer reading only it would be misled. |
| educational | 85 | plg_fidelity_honest=80: stated 63, my own confidence 62 (|Δ|=1). The photographic negative (Euclidean) that must be printed into the full-colour photo (Minkowski), with the reflection-positivity "ruler" and its Cauchy–Schwarz check drawn solid and the Wick rotation dashed (l.88), is what the file does and does not do; the break line ("the dashed hop reads as a routine mechanical step, but it is the genuinely hard unsolved analytic continuation", l.90) is exactly right. The one softening: "the one honest open gap" — the file has one sorry but also an axiom and several inhabitation closes, so "one" undercounts · why_present=90: "Why iter-11 cannot retire this axiom" (l.1826–1837), why the sorry must stay (l.2040–2051), why the tripwire is a theorem and not a comment ("A prose note cannot fire; this can", l.2094–2098), and why `Wightman_to_OS` cannot be used as a bridge (l.2068–2072). |
| interestingness | 78 | stakes=85: "THE bridge between lattice/Euclidean approaches and Minkowski QFT … the likely attack strategy for the millennium problem" (l.10), and the file says the span of that bridge is an axiom · surprise=72: `OS_massGap_existential_is_hypothesis_free {Δ} (hΔ : 0 < Δ) : ∃ os : OSTheory, os.hasMassGap Δ := ⟨trivialOSTheory, …⟩` (l.2102–2104) — the mass-gap transfer theorem's conclusion follows from `0 < Δ` alone, kernel-checked, and "if a future revision strengthens either one so the zero-kernel theory no longer counts as having a gap, **this theorem stops compiling**" (l.2094–2097); `OS_reconstruction_unconditional` is discharged by `freeScalarField 1 one_pos` "without using `os`" (l.1540–1544); and the s797 correction runs the honest way round: "This section previously said 'all proofs are sorry-filled'; that has not been true for hundreds of sessions" (l.69–71). |

A peer would leave this file trusting its prose more than its dashboard block. The guard
comments in the tail (l.2176–2181) explain why one `assert_no_sorry` is deliberately disabled,
which is the right way to leave a disabled guard.

## PhysProof/Targets/ItFromBitUAT.lean

Wheeler's "It from Bit" for continuous physics as a four-line corollary of the in-house
Universal Approximation Theorem: model orientation and a candid "does NOT claim" section, but a
peer sees at once that the "bits" are real-valued weight matrices.

| axis | score | sub-scores |
|---|---|---|
| legibility | 95 | statement_readability=95: `DigitalEncoding` is five fields (l.162–172); `it_from_bit_uat … : ∃ e : DigitalEncoding, ∀ x ∈ Set.Icc a b, \|e.decode x - f x\| ≤ ε` (l.216–218) is one line; `digitalApproximants_dense` (l.244–247) and `every_continuous_observable_is_digital` (l.261–264) are the same statement re-wrapped, and say so · orientation=94: the module doc (l.27–95) — Wheeler quote, "The observation", "What this module proves", "Physical import", "What this module does NOT claim" — orients a peer in under a minute. |
| educational | 87 | plg_fidelity_honest=84: stated 77, my own confidence 78 (|Δ|=1). Matching a hand-drawn curve with straight folds captured by "a short list of numbers plus a fixed recipe" (l.111) is single-hidden-layer ReLU exactly; the break line makes the decisive admission — "The green markers are genuine real-valued weights (only a literal bit-string once a precision is fixed)" (l.113) · why_present=90: "The observation" (l.35–53) explains why an MLP is a program; "Physical import" (l.71–83) explains what the result does and does not replace ("it re-expresses it"); "What this module does NOT claim" (l.85–94) is a model why-not; the kernel theorem's docstring carries a "Genuine-proof verdict" with its reasons (l.210–213). |
| interestingness | 37 | stakes=45: "the most striking formalization of Wheeler's 'It from Bit' for continuous physics" (l.10) is claimed and then honestly bounded ("This does not replace the Yang-Mills continuum problem — it re-expresses it", l.79–80) · surprise=30: none — the proof is `obtain ⟨m, W₁, b₁, W₂, b₂, huat⟩ := universal_approximation_scalar_unconditional …; refine ⟨⟨m, W₁, b₁, W₂, b₂⟩, ?_⟩` (l.219–223) and the file calls it "a one-line corollary" (l.102). The philosophically live point — that `W₁ : Matrix (Fin m) (Fin 1) ℝ` makes this "It from ℝ" until a precision is fixed — is conceded in the PLAIN break and in l.43–44 but never confronted by a theorem. |

Everything a reader needs is in the first screen, and the honesty is complete; the mathematics
is a renaming.

## PhysProof/Validation/FundamentalConstantsTest.lean

CODATA 2022 constants as rationals with band-membership proofs, the 3.1σ α shift between
adjustments proved as interval disjointness, and later passes that cross-lock the exact
literals (MS̄-above-on-shell, GUT-normalized Weinberg formula, a swap-exclusion negative
control).

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | statement_readability=92: every theorem is rational arithmetic in the open — `sin_sq_thetaW_onshell < sin2_theta_w.value - sin2_theta_w.uncertainty` (l.607–608), `weinbergAngle_running … ∈ Set.Icc (2310/10000) (2315/10000)` (l.640–643), `… ∉ Set.Icc (22/100) (24/100)` (l.654–656) · orientation=84: 116 lines of `@dashboard` + `@experiment` YAML (l.1–116) precede any prose; the module doc's "Highlights" (l.143–150) and the NARRATIVE (l.159–176) then say what the file is in two paragraphs; later section titles ("Pass 28", "hb-419 shared-literal sweep") are insider labels. |
| educational | 85 | plg_fidelity_honest=82: stated 80, my own confidence 78 (|Δ|=2). The notarized almanac with two error bars side by side (l.119) is the content, and the break line carries the key caveat — "the seal certifies a human-chosen tolerance band, not physical correctness" (l.121). The phrase "rebuild the hydrogen-atom energy scale from scratch rather than copying it in" overstates `rydbergEnergy_derived` (l.524–531), which is a consistency check between two recorded constants · why_present=88: "Flip semantics: a future scheme mix-up … breaks this build, while a legitimate MS̄ refresh survives — exactly what the wide `[0.22, 0.24]` band cannot see" (l.603–606); the "Honest scope (mandatory …)" paragraph on the GUT lock says what is derived and what is a recorded numeral (l.626–632); the swap-exclusion says why argument order is "flip-sensitive, not decorative" (l.650–653). |
| interestingness | 49 | stakes=50: "one of the few places where a real-world tension in the metrology record is a machine-checkable theorem rather than a narrative claim in a review" (l.168–170) — the 3.1σ α shift · surprise=48: the quiet admission that "the two MS̄ literals differ by 2σ, absorbed by the shared `[0.2310, 0.2315]` band" (l.636–638) — two in-repo values for the same quantity disagree and the band hides it — plus the negative control that the swapped formula gives 0.5449 (l.650–653). |

The pattern of this file — bands catch gross errors, exact identities catch literal drift — is
the same one `JosephsonRelation.lean` states; here it is applied across eight constants.

## PhysProof/Validation/CosmologyGravity/CMBTest.lean

Planck/SH0ES cosmological measurements as rationals; the Hubble tension proved as 1σ-interval
disjointness and its significance pinned to `[4.8, 4.9)` combined-σ — with the docstring noting
that a "5σ" claim on the encoded literals would be false.

| axis | score | sub-scores |
|---|---|---|
| legibility | 89 | statement_readability=92: `hubble_tension_disjoint : hubble_planck.disjointFrom hubble_shoes` (l.236–237), `hubble_no_common_value : ¬∃ x, x ∈ hubble_planck.interval ∧ x ∈ hubble_shoes.interval` (l.244–245), the squared-form significance bracket (l.274–280), and the falsifier schema `steady_state_falsified (T : Prop) (hT : T → cmb_temperature.consistentWith (Set.Icc 0 (1/2))) : ¬ T` (l.290–291) all read at a glance · orientation=85: 76 lines of `@dashboard` + `@experiment` YAML (l.1–76) precede any prose and the module doc (l.99–108) is thin; the NARRATIVE (l.110–122) then gives the whole picture in one paragraph. |
| educational | 84 | plg_fidelity_honest=90: stated 85, my own confidence 85 (|Δ|=0). Two independently built rulers whose green bands "never touch" with a proved ≈ 4 km/s/Mpc bracket (l.79) is exactly the content, and the break line correctly says the picture omits the rest of the file · why_present=78: `hubble_tension_disjoint`'s docstring explains why interval disjointness is "the rigorous statement — not just that central values differ" (l.229–235); `hubble_tension_ge_four_sigma`'s docstring explains the quadrature convention, its "Honest scope", and why the bracket is two-sided (l.248–272). The `@dashboard` relevance ties the file to the Bekenstein bound and Wheeler–DeWitt (l.10–14), which nothing in the file uses. |
| interestingness | 38 | stakes=45: the Hubble tension is a live open problem; the file proves that two published intervals are disjoint — a stake by proxy · surprise=30: for a peer, `73.04 − 1.04 > 67.36 + 0.54` is arithmetic; the one specific finding is that "a '5σ' claim on these two encoded literals would be FALSE (25·σ_c² = 34.33 > Δ² = 32.2624)" while the cited paper's headline says 5σ (l.257–262). |

The falsification chains (`compromise_h0_*`, l.300–345) give the file a second idea — a
split-the-difference H₀ is inconsistent with *both* measurements — which the PLAIN block
mentions and the header does not.

## PhysProof/Validation/QuantumInfo/AharonovBohmTest.lean

Tonomura 1986 as a benchmark (measured/predicted phase ratio `1.0 ± 0.03` in `[0.9, 1.1]`), a
falsifier for "the potential is unphysical", and the exact `π`-per-fluxon identity derived from
`JosephsonRelation`'s `h/2e` — a short file that says which formula is input and which is
derived.

| axis | score | sub-scores |
|---|---|---|
| legibility | 93 | statement_readability=94: `aharonov_bohm_no_effect_falsified : ¬ (aharonov_bohm_phase_ratio.consistentWith (Set.Icc 0 (1/2)))` (l.133–134), `ab_phase_one_fluxon … : (e / ℏ) * fluxQuantumNatural (2 * e) ℏ = Real.pi` (l.152–153), the even/odd parity theorems (l.165–175) — all one-liners · orientation=92: the module doc (l.62–88) gives the physics, the experiment, "Main definitions" and "Theorems"; the file is honest that the recorded quantity is a constructed ratio ("We record the dimensionless ratio of the measured relative phase to the AB prediction", l.77–79). |
| educational | 86 | plg_fidelity_honest=84: stated 76, my own confidence 82 (|Δ|=6). Two hikers circling a fenced-off field they never enter "yet returning able to tell the field was there" (l.23) is the standard and correct picture of holonomy; the named break (loses the Wilson-loop connection and the 0/π quantization, l.25) is honest · why_present=88: the s711 section states what is input and what is derived — "The AB phase formula Δφ = eΦ/ℏ is the MODELING INPUT here (the holonomy ∮A·dl is not derived in this file); the π is DERIVED from that input plus the winding-derived h/2e Cooper-pair fluxon" — and why the answer is π, not 2π ("The electron charge e in the prefactor vs the pair charge 2e in the fluxon", l.142–148). |
| interestingness | 40 | stakes=50: "the abelian prototype of the non-abelian Wilson loop at the heart of Yang-Mills gauge theory" (l.10) — a stake by analogy; what is delivered is a band check and `(e/ℏ)·(2πℏ/2e) = π` by `field_simp` · surprise=32: the e-vs-2e origin of π is a nice small "why" (l.146–148) but not news to a peer. |

A clean validation node whose best feature is the input/derived ledger at l.140–148.

## PhysProof/Foundations/Metatheory/HonestGaps.lean  (ANCHOR)

Three "permanent sorrys" marking the in-verse-elephant §8 admissions, each with a CANDOR
paragraph naming the degenerate witness that would close the literal Prop — the sorry is a
marker, not a gap, and the file says so in three different places.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | statement_readability=88: the three statements (l.144–153, 188–198, 238–245) are readable and each carries an inline "This shape is a weak shadow" comment; `vagueness_ontological_gap : ∀ bench, ∀ e ∈ bench.experiments, ∃ r : ℝ, e.measured = r` (l.238–245) is one a peer solves by `⟨e.measured, rfl⟩` on sight, and the docstring says so (l.226–228) · orientation=92: the module doc (l.51–115) has "Design: why typed `sorry`, not `axiom`", "Candor", and "Policy: DO NOT DISCHARGE"; a peer knows within a minute what the file is and what it is not. The NARRATIVE (l.24) is one 400-word paragraph; insider terms (Jaimungal phenomenon B, the s573 trap, s646) are present but explained. |
| educational | 90 | plg_fidelity_honest=86: stated 77, my own confidence 78 (|Δ|=1). A notebook whose last three entries are left blank on purpose, each stamped with why (l.28), and the break line makes the decisive point itself — "the literal Props are technically provable with degenerate witnesses, so the gap lives in what the type cannot say" (l.30) · why_present=94: why sorry rather than axiom (l.67–75); why the literal Props are not open problems (l.77–92); why not to discharge and what to do instead (l.94–106); per-theorem CANDOR paragraphs naming the degenerate witnesses — `moral_output := fun _ => True` (l.133–136), "flip the model at the borderline string" (l.178–180), `fun _ e _ => ⟨e.measured, rfl⟩` (l.226–228). |
| interestingness | 66 | stakes=60: a machine-visible admission of what the framework cannot express, with the policy that discharging one "would falsify the paper's admission" (l.24) — a stake about what a sorry means · surprise=72: the s646 reversal in `predicate_extension_gap`: the original crisp typing `(∀ x, model x = true ↔ pred x) → model1 = model2` was "provable in the direction that REFUTES the documented 'Williamson says NO' reading … a future discharge would have 'proved extensions unique', falsifying §8 on the project's own terms" (l.170–178); and `vagueness_ontological_gap` cannot even state its subject — "the type forecloses it, and that foreclosure is the cleanest exhibit of the gap" (l.229–231). |

The mechanical pre-score (educational 100) sees a PLAIN block and an `example`; the judged
score agrees for a different reason — the file explains, three times over, why its own
theorems are not what they look like. A peer who dislikes symbolic sorrys will still leave
knowing exactly what was and was not claimed.

## PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean

Three measured `α_s` values at rising scales proved strictly decreasing with disjoint error
bars, conjoined with the proved sign of the SU(3) beta coefficient, plus a one-loop slope lock
whose docstring is a six-heading honesty ledger (DERIVED / CITED / ASSERTED / CONVENTION /
PRECISION / FLIP).

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | statement_readability=92: `asymptotic_freedom_full : α_s(1 TeV) < α_s(M_Z) ∧ α_s(M_Z) < α_s(m_τ)` (l.296–298), `asymptotic_freedom_matches_derived` conjoining the ordering with `0 < Constructive.betaCoefficient_SUN 3` (l.501–505), and the slope lock's two band memberships (l.538–542) are all one screen · orientation=84: 90 lines of YAML (l.1–90) precede the PLAIN block, module doc (l.109–125) and NARRATIVE (l.127–140), after which a peer has the picture; the `alpha_s_tau` provenance paragraph (l.186–203: s724/s726, "the value-picks-the-edition polarity rule") is 17 lines of insider history a peer must wade through to reach a `def`. |
| educational | 86 | plg_fidelity_honest=82: stated 80, my own confidence 78 (|Δ|=2). The rubber band that loosens as quarks approach (l.93) is the textbook picture, and the break line is unusually candid that the metaphor "inverts the elastic intuition (a real band pulls harder when stretched)" (l.95); "bolts the measured trend onto its theoretical cause" slightly oversells `asymptotic_freedom_matches_derived`, which is a conjunction of the ordering with `β₀ > 0`, not a derivation · why_present=90: the `matches_derived` docstring performs a self-audit — "the `asymptotic_freedom_long_chain_*` bundle above cites the negative SU(3) beta function in its docstring but its *body* never references `betaCoefficient_SUN`; this theorem supplies the genuine link" (l.498–501) — and the slope lock's ledger says what is derived, cited, asserted, a convention, and what would flip it (l.519–536). |
| interestingness | 47 | stakes=50: "confinement at low energies requires the coupling to grow, which is the flip side of asymptotic freedom" (l.13–14) — a Yang–Mills stake carried by three published numbers in decreasing order · surprise=45: the slope lock's named fragilities — "with the top threshold (n_f = 6 above m_t ≈ 172.7 GeV) the one-loop value drops to ≈ 2.736 — still in-band, margin 0.036, so the band floor must NOT be ratcheted above ≈ 2.73" and "this is a central-value lock, not an uncertainty-weighted fit" (l.527–533) — and the admission that a docstring cited a theorem its body never used. |

The file shows the validation genre at its best (a ledger per theorem) and its cost (a hundred
lines of YAML and provenance before the first `def`).

## PhysProof/Physics/QFT/FreeField/FockSpace.lean

A 7364-line in-house construction of bosonic/fermionic Fock space on Mathlib's `lp`, with
sector inner products (Gram permanent / Gram determinant) that Mathlib lacks, zero sorry
tokens, five named private axioms, and a CCR theorem whose docstring refutes its own former
axiom with an explicit `Ψₙ = v̂ₙ/(n+1)` counterexample.

| axis | score | sub-scores |
|---|---|---|
| legibility | 64 | statement_readability=66: the headline statements are recognizable — `ccr (f g) (Ψ) (hΨ : ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0) : a(f)(a†(g)Ψ) − a†(g)(a(f)Ψ) = ⟨f,g⟩ • Ψ` (l.5210–5214), `FermiFockSpace.car`, `pauli_exclusion`; the working statements are eight-line `Fin.cons`/`succAbove` sums (e.g. `bosonGramPerm_cons_self_decomp`, l.3627–3634) that a peer can parse but not skim · orientation=62: the module doc (l.31–128) is thorough and current — "Mathlib status (historical)", "Main definitions", a "Sorry status" corrected in place ("code had outrun the documentation; this paragraph previously said the sector structure was sorry'd", l.56–58, 110–113) — but the body is 50+ `/-! ###` sections titled by session and rung ("Rung 2 (session 331)", "Stage 4b (session 333)", l.5501–5922) with no table of contents pointing to where `ccr` (l.5210) or `car` (l.6812) live; the fact that "the unrestricted form is refutable" is a subordinate clause at l.122–123; the REFERENCES block maps Reed & Simon Vol. II to a DTIC report DOI (l.167–169) and a Mathlib module to a Springer DOI (l.179–181); the `@dashboard` block's `auditDate: 2026-03-17` predates the s651–s654 and s797 corrections the body describes. |
| educational | 84 | plg_fidelity_honest=82: stated 70, my own confidence 72 (|Δ|=2). The tower whose floor n houses n identical tenants, with creation bumping up a floor and fermions never sharing (l.147), is the standard picture; the named break — "the in-then-out bookkeeping is proved exactly only on finite-particle states, not all of Fock space" (l.149) — is the finite-particle domain of `ccr` (l.5211), stated correctly (it lumps in the CAR, which per l.124–125 holds on all of `lp²`) · why_present=86: why instances are bundled ("Lean's typeclass resolution cannot follow recursive definitions", l.250–254); why `CompleteSpace` fails for algebraic tensor products (l.241–247); why the sector inner products are built in-house (l.66–92); why the former CCR axiom was false, with the counterexample (l.5178–5195); why bosons and fermions differ ("the commutator-vs-anticommutator sign is the root cause of the asymmetry", l.5194–5196); the tail guards explain each re-enabling (l.7341–7362). |
| interestingness | 66 | stakes=65: "The free Yang-Mills field (before interaction) is constructed on a Fock space" (l.9), and the file builds the Sym^n / Λ^n inner products that Mathlib does not have (l.55–64) · surprise=66: the session-239 `ccr_axiom` "was FALSE and has been removed" (l.5178–5179): with `Ψₙ = v̂ₙ/(n+1)` both `a†(g)Ψ` and `a(f)Ψ` escape `lp²` and the `dite … else 0` sends them to `0`, so the commutator is `0` while `⟨f,g⟩·Ψ ≠ 0` (l.5183–5188) — a formalization artefact that made the naïve axiom refutable; the fermionic CAR "does NOT have this problem" because the operators are uniformly bounded by `‖f‖` (l.5189–5193). |

For a peer the file's problem is navigation, not honesty: the header tells the truth, the body
is a construction log. The middle sample (l.3600–3660) shows the proofs are step-commented
("Step 1: Laplace expand …"), which keeps a 7000-line file auditable one lemma at a time.
