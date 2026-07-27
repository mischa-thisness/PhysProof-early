/-
conjunct_independence_fixture.lean — planted advertised-arity fraud for
scripts/detect-conjunct-dependence.py.

Corpus conventions (README.md): positives tagged CORPUS-CONJUNCT-DEPENDENCE,
negative controls tagged CORPUS-CLEAN. This file is NOT built by lake — the
detector is a static text scanner.

The detector has two halves and the fixture exercises both:

  POSITIVE HALF — `CleanEarnedArity` is a three-condition predicate whose
  three conjuncts each have an all-but-one countermodel in this file, so its
  arity is EARNED. `FraudUnearnedArity` is a four-condition predicate with
  no countermodel anywhere, so its arity is UNAUDITED.

  FLAGGING HALF — duplicate conjuncts, head-occurs-in-sibling overlap,
  a single lemma discharging two advertised conjuncts, a structure with a
  repeated Prop field, and a canonical instance pointing two "vertices" at
  the same value.

Run: python3 scripts/detect-conjunct-dependence.py --self-test
-/

namespace ConjunctFixture

structure Widget where
  size  : Nat
  temp  : Nat
  label : Nat

def Alpha (w : Widget) : Prop := 0 < w.size
def Beta  (w : Widget) : Prop := 0 < w.temp
def Gamma (w : Widget) : Prop := 0 < w.label

-- ============================================================
-- POSITIVE HALF: an arity that is EARNED
-- ============================================================

-- CORPUS-CLEAN: three-condition predicate. Each conjunct below has an
-- all-but-one countermodel, so the detector must report ARITY EARNED and
-- must NOT list it under suspicious overlap.
def CleanEarnedArity (w : Widget) : Prop :=
  Alpha w ∧ Beta w ∧ Gamma w

def noAlphaWidget : Widget := ⟨0, 1, 1⟩
def noBetaWidget  : Widget := ⟨1, 0, 1⟩
def noGammaWidget : Widget := ⟨1, 1, 0⟩

theorem alpha_independent :
    ∃ w : Widget, (Beta w ∧ Gamma w) ∧ ¬ Alpha w :=
  ⟨noAlphaWidget, ⟨Nat.zero_lt_one, Nat.zero_lt_one⟩, by decide⟩

theorem beta_independent :
    ∃ w : Widget, (Alpha w ∧ Gamma w) ∧ ¬ Beta w :=
  ⟨noBetaWidget, ⟨Nat.zero_lt_one, Nat.zero_lt_one⟩, by decide⟩

theorem gamma_independent :
    ∃ w : Widget, (Alpha w ∧ Beta w) ∧ ¬ Gamma w :=
  ⟨noGammaWidget, ⟨Nat.zero_lt_one, Nat.zero_lt_one⟩, by decide⟩

-- ============================================================
-- POSITIVE HALF: an arity that is NOT earned
-- ============================================================

def Delta   (w : Widget) : Prop := w.size ≤ 9
def Epsilon (w : Widget) : Prop := w.temp ≤ 9
def Zeta    (w : Widget) : Prop := w.label ≤ 9
def Eta     (w : Widget) : Prop := w.size ≤ w.temp

-- CORPUS-CONJUNCT-DEPENDENCE: advertised as four conditions, but no
-- declaration anywhere in the corpus exhibits a model failing exactly one
-- of them. The detector must report `all_but_one = 0` — phrased as
-- "independence NOT established", never as "dependent".
def FraudUnearnedArity (w : Widget) : Prop :=
  Delta w ∧ Epsilon w ∧ Zeta w ∧ Eta w

-- ============================================================
-- FLAGGING HALF: duplicate + overlapping conjuncts
-- ============================================================

-- CORPUS-CONJUNCT-DEPENDENCE: identical-conjunct. Advertised as three
-- conditions; the first and third are byte-identical, so the real arity
-- is two.
def FraudDuplicateConjunct (w : Widget) : Prop :=
  Alpha w ∧ Beta w ∧ Alpha w

def AlphaAndBeta (w : Widget) : Prop := Alpha w ∧ Beta w

-- CORPUS-CONJUNCT-DEPENDENCE: head-occurs-in-sibling + definitional
-- overlap. `AlphaAndBeta` is defined in this file and its body mentions
-- both `Alpha` and `Beta`, so conjuncts 1 and 2 are already inside
-- conjunct 3.
def FraudHeadOccurs (w : Widget) : Prop :=
  Alpha w ∧ Beta w ∧ AlphaAndBeta w

-- CORPUS-CONJUNCT-DEPENDENCE: structure advertising three Prop fields
-- where two carry the identical proposition.
structure FraudStructureDuplicate where
  bound_lo    : 0 < 3
  bound_mid   : 0 < 3
  bound_hi    : 3 < 9

-- ============================================================
-- FLAGGING HALF: proof-level evidence
-- ============================================================

theorem widget_bound (w : Widget) : w.size ≤ w.size := Nat.le_refl w.size

-- CORPUS-CONJUNCT-DEPENDENCE: same-lemma-discharge. Three advertised
-- conjuncts, but the same lemma `widget_bound` closes two of them.
theorem fraud_shared_lemma_discharge (w : Widget) :
    w.size ≤ w.size ∧ 0 < 3 ∧ w.size ≤ w.size :=
  ⟨widget_bound w, Nat.zero_lt_succ 2, widget_bound w⟩

-- ============================================================
-- FLAGGING HALF: duplicate instance components (exact)
-- ============================================================

structure Triple where
  side_a : Nat
  side_b : Nat
  side_c : Nat

def measuredOne : Nat := 7
def measuredTwo : Nat := 8

-- CORPUS-CONJUNCT-DEPENDENCE: a "three-vertex" instance with only two
-- distinct vertices — the Triangle-family arity check. Exact syntactic
-- identity, no inference involved.
def fraudDuplicateInstance : Triple where
  side_a := measuredOne
  side_b := measuredTwo
  side_c := measuredOne

-- ============================================================
-- Negative controls (must NOT be flagged)
-- ============================================================

-- CORPUS-CLEAN: three genuinely distinct conjuncts, no shared heads, no
-- proof components at all.
def CleanDistinctConjuncts (w : Widget) : Prop :=
  Delta w ∧ Epsilon w ∧ Zeta w

-- CORPUS-CLEAN: three conjuncts closed by three distinct lemmas.
theorem clean_distinct_components (w : Widget) :
    Delta w ∨ True ∧ 0 < 3 ∧ 0 < 4 :=
  Or.inr ⟨trivial, Nat.zero_lt_succ 2, Nat.zero_lt_succ 3⟩

-- CORPUS-CLEAN: arity 2 is below the threshold and must never appear.
def CleanTwoConjuncts (w : Widget) : Prop :=
  Alpha w ∧ Alpha w

-- CORPUS-CLEAN: an acknowledged presentational arity. The suppression
-- comment must silence every finding for this declaration.
-- conjunct-dependence-by-design: the three clauses restate one condition
-- in three vocabularies for exposition; the redundancy is the point.
def SuppressedByDesign (w : Widget) : Prop :=
  Alpha w ∧ Alpha w ∧ Alpha w

-- CORPUS-CLEAN: a three-vertex instance with three distinct values.
def cleanDistinctInstance : Triple where
  side_a := measuredOne
  side_b := measuredTwo
  side_c := 9

end ConjunctFixture
