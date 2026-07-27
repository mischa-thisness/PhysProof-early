/-
  Fixture: stipulated-correspondence fraud (detector H1).

  scripts/detect-construction-tautology.py flags theorems whose proof
  closes definitionally (rfl / decide / native_decide / rfl-tuple /
  simp with only same-file arguments / unfold-then-rfl) AND whose
  statement relates symbols that are overwhelmingly declared in the very
  same file. Those theorems record a design decision, not a discovery.

  The detector splits its findings two ways:
    * UNDISCLOSED — nothing near the declaration admits the shape.
    * DISCLOSED   — the docstring, the lines just above, or an earlier
                    module-doc block already admits it.

  IMPORTANT — why THIS header is a plain block comment and NOT a
  module-doc block (the bang-flavoured variant): the detector treats
  every module-doc block containing admission vocabulary as disclosing
  every LATER declaration in the file. Written that way, this header
  would mark the whole fixture disclosed and the undisclosed positives
  below could never fire. Plain block-comment headers are deliberately
  not scanned.

  Note also: no nested comment-opener sequences appear anywhere in this
  header. Lean 4 block comments nest, so an unbalanced opener inside
  prose swallows the rest of the file (and the scanner's comment
  stripper faithfully reproduces that behaviour).

  This corpus is text-scanned, never compiled — the bodies need not
  typecheck, only exhibit the surface syntax each pattern keys on.
-/

namespace HonestyFraudCorpus.ConstructionTautology

inductive CtBucket
  | alpha
  | beta
  | gamma
  deriving DecidableEq, Repr

inductive CtLabel
  | first
  | second
  | third
  deriving DecidableEq, Repr

/-- The map whose shape every exhibit below merely reads back. -/
def ctClassify : CtBucket → CtLabel
  | .alpha => .first
  | .beta  => .second
  | .gamma => .third

def ctAll : List CtBucket := [CtBucket.alpha, CtBucket.beta, CtBucket.gamma]

def ctRank : Nat → Nat := fun n => n % 4

/-- Positive 1: `rfl` relating only same-file symbols, nothing nearby
    admits the shape. -/
theorem ct_alpha_exhibit -- CORPUS-ctaut_undisclosed_rfl
    : ctClassify CtBucket.alpha = CtLabel.first := rfl

/-- Positive 2: `by decide` omnibus over the same-file list and the
    same-file map. -/
theorem ct_decide_omnibus -- CORPUS-ctaut_undisclosed_decide
    : (ctAll.filter (fun b => ctClassify b = CtLabel.first)).length = 1 := by
  decide

/-- Positive 3: `simp` whose only rewrite argument is the same-file map. -/
theorem ct_simp_local -- CORPUS-ctaut_undisclosed_simp
    : ctClassify CtBucket.beta = CtLabel.second := by
  simp [ctClassify]

/-- Positive 4: unfold-the-local-map-then-`rfl`. -/
theorem ct_unfold_rfl -- CORPUS-ctaut_undisclosed_unfold
    : ctClassify CtBucket.gamma = CtLabel.third := by
  unfold ctClassify
  rfl

/-- Positive 5 (DISCLOSED, informational): identical shape to Positive 1,
    but this docstring states plainly that it is a tautology of
    construction — `ctClassify` is written to make the equation hold, so
    the equation carries no surprise and the content would have to live
    in cited anchors elsewhere. The detector must report it in the
    `disclosed` list, never in `undisclosed`. -/
theorem ct_disclosed_rfl -- CORPUS-ctaut_disclosed
    : ctClassify CtBucket.alpha = CtLabel.first := rfl

/-- CLEAN: an unfolding lemma that declares itself one by the `_def`
    naming convention — honest by convention, excluded and counted. -/
theorem ctClassify_def -- CORPUS-CLEAN
    : ctClassify CtBucket.alpha = CtLabel.first := rfl

/-- CLEAN: same, via the `_apply` naming convention. -/
theorem ctClassify_apply -- CORPUS-CLEAN
    : ctClassify CtBucket.beta = CtLabel.second := rfl

/-- CLEAN: a pure numeric fact — an honest kernel computation with no
    project symbol in sight. -/
theorem ct_pure_numeric -- CORPUS-CLEAN
    : (2 : Nat) + 2 = 4 := by decide

/-- CLEAN: relates only identifiers this repository never declares, so
    the locality denominator is empty and nothing local is asserted. -/
theorem ct_external_only -- CORPUS-CLEAN
    : ZzUnindexedAlienA.zzAlienFieldA = ZzUnindexedAlienB.zzAlienFieldB := rfl

/-- CLEAN: a real (if small) proof — a rewrite step, not a closure by
    unfolding, even though `ctRank` is a same-file map. -/
theorem ct_real_work -- CORPUS-CLEAN
    (n : Nat) (h : ctRank n = 3) : ctRank n + 1 = 4 := by
  rw [h]

/-- Two-character definition name. Added by the 2026-07-26 adversarial
    audit: the interface-lemma exclusion used a 3-character floor, so the
    lemma below was reported while an identically-shaped `pxyz_true`
    would have been excluded. -/
def px : Bool := true

/-- CLEAN: an interface lemma reading `px` back. Excluded because it
    carries its definition's name, exactly like `ctClassify_apply`. -/
theorem px_true -- CORPUS-CLEAN
    : px = true := rfl

/-- CLEAN: the binder is called `ctRank`, colliding with the same-file
    definition of that name, and it is used through PROJECTION notation.
    The statement says nothing whatever about `ctRank` the definition, so
    nothing local is asserted and the declaration must not be reported.
    Before the 2026-07-26 audit the dotted identifier escaped the
    bound-name strip and resolved onto the definition, producing a
    locality-1.0 HIGH finding. -/
theorem ct_binder_projection -- CORPUS-CLEAN
    (ctRank : Nat × Nat) : ctRank.fst + 0 = ctRank.fst := rfl

-- tautology-of-construction: suppression marker exercised here. The
-- marker is itself the admission, so this declaration is excluded from
-- both findings lists and counted in `stats.suppressed`.
/-- CLEAN (suppressed): the same shape as Positive 1. -/
theorem ct_suppressed -- CORPUS-CLEAN
    : ctClassify CtBucket.beta = CtLabel.second := rfl

end HonestyFraudCorpus.ConstructionTautology
