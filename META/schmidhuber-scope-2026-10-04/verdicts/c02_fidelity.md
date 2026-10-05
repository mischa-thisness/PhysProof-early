# c02 fidelity / duplication / novelty checkpoint (2026-10-04)
Role: fidelity, duplication and novelty skeptic for c02 curiosity_budget_eq_compressibility. Read-only.

## F1 Paper sentences (short paper, pdftotext line numbers of sicejl_48_21.txt)
- S2 principle 3 (lines 103-106, 60-61): "Monitor the improvements of the adaptive data compressor: whenever it learns to reduce the number of bits required to encode the historic data, generate an intrinsic reward signal or curiosity reward signal in proportion to the compression progress, that is, the number of saved bits."
- S3.5 (lines 194-205): "In front of a screen full of white noise ... it will experience highly unpredictable and fundamentally incompressible data. In both cases the data is boring as it does not allow for further compression progress."
- The short paper has NO formula for the reward and NO statement about cumulative/total reward. "Formal details are left to the Appendices of previous papers" (line ~70). The formal reward is eq. (5) of the long version (lit/src_arxiv_0812.4360v2.txt:861): r_int(t+1) = f[C(p(t),h(<=t+1)), C(p(t+1),h(<=t+1))], f(a,b)=a-b "most obvious" (:864); C_l(p,h)=l(p) eq. (3) (:833), limit K*(h(<=t)) (:837).

## F2 Fidelity by component
- TwoPartLearner.reward = codeLen t (t+1) - codeLen (t+1)(t+1): FAITHFUL to long-version eq. (5) with f(a,b)=a-b. Not in the short paper as a formula.
- codeLen s t = m s + Klen (V s)(hist t): a DESIGN CHOICE, not eq. (3). Eq. (3) sets C = l(p) for "p able to compress h(<=t)" and gives no value to C(p(t), h(<=t+1)) when p(t) does not output the new observation. The (decoder, charge) split with a free m : N -> N unconnected to V (only m 0 and m n constrained, per prober note 2) is PhysProof's repair. ADJACENT.
- hraw (raw fallback, slack exactly 1) and hcharged (CanSimulateBits U (V n) (m n + c)): hypotheses the paper never states. Added structure.
- noise_progress_bounded_of / ncard_curiosityRich_le vs S3.5 "white noise ... does not allow for further compression progress": ADJACENT. Formal says: per fixed history with n <= K_U + d, total <= C00 + c + d; and <= 2^(n-d) histories exceed it. Paper speaks of a noise SOURCE and of no FURTHER progress; formal is a finite-string counting statement, plain (not prefix) complexity, IsUniversal = surjectivity only (MartinLofRandomness.lean:371).
- curiosity_budget_eq_compressibility (total <= n - K_U, attained by procrastinator): ABOUT-THE-PAPER-NOT-IN-IT. Neither the short paper nor the long version (grep by lit digest, prior_art.md:40, :230) states a summed/telescoped reward or a budget n - K.
- Claimed fault ("without model charge a memorizer earns 1 bit/step on every sequence"): does NOT survive as a fault of the paper. Eq. (3) C_l = l(p) already charges the whole program (lit/prior_art.md:41), and S4.2 of the short paper itself says noise gives error but no lasting improvement. The mutants are necessity witnesses for PhysProof's own hypotheses, legitimately aimed only at one-part (pure predictive log-loss) implementations S4.1-4.2. Candidate's risk field already says this; keep it.
- Dark room: budget theorem gives the dark room the LARGEST budget (n - K large), collectable once (procrastinator_darkroom). Consistent with "soon totally predictable", but the theorem does not prove dark rooms boring; do not cite it for that half of S3.5.

## F3 Duplicate in tree
Searches (git grep -i over PhysProof/): "compression progress", curiosity, compressibilit, bitLen, natToBits, bitsToNat, "Nat.log 2", Nat.size, two.part/twoPart, IsUniversal, incompressible, telescop, prequential, memoriz, rawInterp, CanSimulate, Schmidhuber.
- Budget / reward / learner / telescoping-of-code-lengths: NONE FOUND. No "compression progress", no "prequential", no curiosity reward anywhere in PhysProof/.
- PARTIAL DUPLICATES (re-clothing, must be cited as such):
  * ncard_compressible_le is the bit-unit restatement of kraft_counting_restricted (MartinLofRandomness.lean:459) / compressible_at_length_bounded (:400); proof is a 10-line reduction to :400. Index-valued K_bits < 2^(n-d) vs bitLen(K) + d < n.
  * Klen_le_of_canSimulateBits is the bit-unit analogue of kolmogorov_simulate_le (KolmogorovComplexity.lean:357).
  * CanSimulateBits mirrors CanSimulate (:345).
- GENUINELY ABSENT in tree: any inhabitant of IsUniversal (git grep IsUniversal outside MartinLofRandomness.lean: none; only bfInterpreter :195 and private auxInterp :271 are concrete interpreters) -> exists_universal is new but thin (countability, no machine). Bit-valued K (bitLen/Klen): new; StarvationBound.lean:198-228 uses Nat.log 2 for a different purpose.

## F4 Mathlib overlap
- Telescoping core: Finset.sum_range_succ_sub_sum (used at Mathlib/Algebra/BigOperators/Module.lean:37) / sum_range_sub make the fixed-evaluation telescoping a one-liner; the two-index identity progress_eq_prequential_sub_hindsight is induction + ring (3 lines). Not in Mathlib as stated, trivially derivable.
- bitLen p = Nat.log 2 (p+1): Mathlib has Nat.size / Nat.bits with size_eq_bits_len (Mathlib/Data/Nat/Size.lean:104), size_le (:79), lt_size_self (:72). natToBits/bitsToNat is the bijective base-2 numeration N ~ List Bool; Mathlib has Denumerable (List a) (Mathlib/Logic/Equiv/List.lean:150) but I did not find the length-lex bijection with a length = log lemma (not exhaustively checked).
- No Kolmogorov complexity / incompressibility in Mathlib (grep -i "kolmogorov complexity|incompressib" over Mathlib: no hits).
- exists_universal: one step from exists_surjective_nat (Mathlib countability).

## F5 Prior art / novelty
- Own web searches: NOT RUN. Two WebSearch calls (cumulative compression progress bounded by Kolmogorov complexity; Schmidhuber finite total intrinsic reward / randomness deficiency) both failed with a session-limit error. Everything below rests on lit/prior_art.md (fetched by the lit agents, not re-fetched by me) and on textbook knowledge marked as such.
- Ingredients, each known: telescoping of signed progress on a fixed audit set, in Lean 4 (Mittal-Gupta 2026, prior_art.md:178-189, fetched by lit agent); prequential-minus-final quantity (Blier-Ollivier 2018, Finzi et al. 2026 eq. (8), prior_art.md:9-15, :84-99); n - K(x) as compressibility / randomness deficiency and the 2^(n-d) counting (textbook, Li-Vitanyi incompressibility method; primary UNFETCHED by me); memorizer needing model charge = two-part MDL principle and Bennett 1982 "verbatim copy" apparatus (prior_art.md:149-157, :224).
- Not found in print by the lit agents (prior_art.md:97, :220, :229-230): the sum of eq.-(5) rewards on a GROWING history bounded by n - K with exact attainment. Absence of evidence only; I could not extend the search.
- Grade: NEW-PACKAGING. A short consequence of telescoping + one sum_le_sum + one K lemma (prober note 4). No first-formalisation claim (Mittal-Gupta). Not plausibly-new as mathematics; the pairing "budget = n - K, tight, three hypotheses each with a compiled exploit" is new as a package as far as the digest shows.

## F6 Honest-count bucket and register
- Bucket if landed as is: GENUINE (c02.out: 26 #print axioms lines, standard three; 0 sorry; not conditional-form: the conclusion is not among the binders; non-vacuity witnesses compiled, incl. noise_bound_nonvacuous at every IsUniversal U). I did not recompile; c02_skeptic_recompile.out exists (not re-read line by line).
- Caveats that bound the WARRANT, not the bucket: (a) IsUniversal is surjectivity, so "universal" results have a thin model; (b) at U = rawInterp the budget is identically 0 (budget_at_rawInterp), so content lives only in the choice of U; (c) tightness witness knows the horizon; (d) ncard_compressible_le / Klen_le_of_canSimulateBits are re-clothings of in-tree lemmas and should not be counted as independent new results.
- Register verdict (papers-index idiom not loaded; stated in plain terms): the reward definition is "compiled from ref. 62 eq. (5)"; the noise bound is "math real, adjacent to the S3.5 sentence, under three added hypotheses"; the budget equality is "PhysProof's own corollary about the framework, not a claim of the paper". Do not title it as a proof of a Schmidhuber claim.

## F7 Numbers
- The statement contains no empirical number. Exact constants only: raw-fallback slack 1, counting bound 2^(n-d) out of 2^n (denominator present; ncard_bool_lists_length gives 2^n <= count), memorizer totals n and 0. All are kernel-checked counts, not measurements: VERIFIED by compilation (prober), no primary source applicable.
- The S2 storage arithmetic (3e9 s, 1e10 neurons, 1e4 synapses, 6 bits, 1e5 bits/s) is not part of c02: not checked here.
- Literature items Bennett 1982, Finzi 2026, Mittal-Gupta 2026: UNFETCHED by me (fetched per lit digest).
DONE
