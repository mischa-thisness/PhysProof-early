import PhysProof.Foundations.Complexity.CookLevin.ContextClosure
import PhysProof.Foundations.Complexity.CookLevin.MarkerParserMachine
import PhysProof.Foundations.Complexity.CookLevin.FrameDecoderMachine

/-! Small clean machines for dropping tags, reading tags, erasing words and
projecting framed pairs. Their time bounds include consuming the discarded data. -/
namespace PhysProof.CookLevin.Machines.WordSelectors
open Turing
open Complexity.Binary (Trace)
open Complexity.FiniteComposition

def tailMachine : Machine where
  K := Unit
  Γ _ := Bool
  input := ()
  output := ()
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Unit
  main := ()
  State := Unit
  initial := ()
  code _ := .pop () (fun _ _ => ()) .halt

theorem tailTrace (bits : List Bool) :
    Trace tailMachine.step 1 (tailMachine.initialCfg bits)
      (tailMachine.finalCfg bits.tail) := by
  apply Trace.cons _ (.refl _)
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k
  cases bits <;> simp [tailMachine, Machine.single]
  exact ⟨fun _ => rfl, fun _ => rfl⟩

noncomputable def tail : PolyProgram id id List.tail where
  machine := tailMachine
  time := 1
  outputs bits := ⟨1, by simp, tailTrace bits⟩

def eraseMachine : Machine where
  K := Unit
  Γ _ := Bool
  input := ()
  output := ()
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Unit
  main := ()
  State := Option Bool
  initial := none
  code _ := .pop () (fun _ b => b) (.branch Option.isSome
    (.load (fun _ => none) (.goto fun _ => ())) (.load (fun _ => none) .halt))

theorem eraseTrace (bits : List Bool) :
    Trace eraseMachine.step (bits.length + 1) (eraseMachine.initialCfg bits)
      (eraseMachine.finalCfg []) := by
  induction bits with
  | nil =>
    apply Trace.cons _ (.refl _)
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
    congr 2
  | cons b bits ih =>
    apply Trace.cons _ ih
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
    congr 2

noncomputable def erase : PolyProgram id id (fun _ : List Bool => []) where
  machine := eraseMachine
  time := Polynomial.X + 1
  outputs bits := ⟨bits.length + 1, by simp, eraseTrace bits⟩

def headMachine : Machine where
  K := Unit
  Γ _ := Bool
  input := ()
  output := ()
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Bool
  main := false
  State := Bool × Option Bool
  initial := (false, none)
  code label := if label then
    .pop () (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.load (fun s => (s.1, none)) (.goto fun _ => true))
      (.push () Prod.fst (.load (fun _ => (false, none)) .halt)))
    else .pop () (fun _ b => (b.getD false, none)) (.goto fun _ => true)

def headCfg (b : Bool) (bits : List Bool) : headMachine.Cfg :=
  ⟨some true, (b, none), fun _ => bits⟩

theorem headDrain (b : Bool) (bits : List Bool) :
    Trace headMachine.step (bits.length + 1) (headCfg b bits)
      (headMachine.finalCfg [b]) := by
  induction bits with
  | nil =>
    apply Trace.cons _ (.refl _)
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
    congr 2
  | cons a bits ih =>
    apply Trace.cons _ ih
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
    congr 2

theorem headTrace (bits : List Bool) :
    Trace headMachine.step (bits.tail.length + 2) (headMachine.initialCfg bits)
      (headMachine.finalCfg [bits.headD false]) := by
  apply Trace.cons _ (headDrain (bits.headD false) bits.tail)
  cases bits <;>
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _) <;>
    congr 2
  funext k
  cases k
  simp [headMachine, Machine.single]
  exact List.map_id _

noncomputable def head : PolyProgram id (fun b : Bool => [b]) (fun bits => bits.headD false) where
  machine := headMachine
  time := Polynomial.X + 2
  outputs bits := ⟨bits.tail.length + 2, by simp, headTrace bits⟩

/-- A failed tagged pair becomes the valid empty/empty frame, not malformed data. -/
def pairValueMachine : Machine where
  K := Unit
  Γ _ := Bool
  input := ()
  output := ()
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Unit
  main := ()
  State := Bool
  initial := false
  code _ := .pop () (fun _ b => b.getD false) (.branch id
    (.load (fun _ => false) .halt)
    (.push () (fun _ => false) (.load (fun _ => false) .halt)))

theorem pairValueTrace (p : Option (List Bool × List Bool)) :
    Trace pairValueMachine.step 1 (pairValueMachine.initialCfg (MarkerParserMachine.outputBits p))
      (pairValueMachine.finalCfg (pairBits (p.getD ([], [])))) := by
  apply Trace.cons _ (.refl _)
  cases p <;>
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _) <;>
    congr 2

noncomputable def pairValue :
    PolyProgram MarkerParserMachine.outputBits pairBits (fun p => p.getD ([], [])) where
  machine := pairValueMachine
  time := 1
  outputs p := ⟨1, by simp, pairValueTrace p⟩

noncomputable def pairValid :
    PolyProgram MarkerParserMachine.outputBits (fun b : Bool => [b]) Option.isSome :=
  ContextClosure.reindex head MarkerParserMachine.outputBits Option.isSome
    (fun _ => rfl) (fun p => by cases p <;> rfl)

noncomputable def wordValue :
    PolyProgram FrameDecoderMachine.outputBits id (fun p => p.getD []) :=
  ContextClosure.reindex tail FrameDecoderMachine.outputBits (fun p => p.getD [])
    (fun _ => rfl) (fun p => by cases p <;> rfl)

noncomputable def second : PolyProgram pairBits id Prod.snd := by
  let cleared := ContextClosure.mapFirst id erase
  let asWord : PolyProgram pairBits id (fun p => pairBits ([], p.2)) :=
    ContextClosure.reindex cleared id (fun p => pairBits ([], p.2))
      (fun _ => rfl) (fun _ => rfl)
  exact (asWord.comp tail).congr Prod.snd (fun p => by
    simp [pairBits, natBits])

#check second
assert_pure_kernel tail
assert_pure_kernel erase
assert_pure_kernel head
assert_pure_kernel pairValue
assert_pure_kernel pairValid
assert_pure_kernel wordValue
assert_pure_kernel second
end PhysProof.CookLevin.Machines.WordSelectors
