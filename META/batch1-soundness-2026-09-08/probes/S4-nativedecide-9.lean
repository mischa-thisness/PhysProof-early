import PhysProof.Foundations.ItFromBit.Interpreter
import PhysProof.Util.AssertPureKernel

namespace PhysProof
namespace S4Probe9

set_option maxRecDepth 100000

/-! ## Proposed repair text, validated verbatim -/

/-- Three instructions: step left off the origin, increment, output.
    The spec tape is `Int → UInt8`, so cell `-1` exists and is written. -/
def bfNegCellWitness : List BFInstruction :=
  [BFInstruction.moveLeft, BFInstruction.increment, BFInstruction.output]

/-- **Kernel fact.** The spec interpreter writes at cell `-1` and reads it back. -/
theorem bfRunOnInput_bfNegCellWitness :
    bfRunOnInput bfNegCellWitness [] 10 = some [1] := by
  decide +kernel

/-- **Hypothesis-form refutation of what `@[implemented_by bfRunOnInputImplFast]`
    silently asserted.**  Any implementation that answers `some [0]` on
    `bfNegCellWitness` is not extensionally equal to `bfRunOnInput`.  Stated over
    an abstract `impl` so that it survives deletion of the fast interpreter. -/
theorem nonneg_window_impl_agreement_yields_false
    (impl : List BFInstruction → List UInt8 → Nat → Option (List UInt8))
    (hagree : ∀ prog inp fuel, impl prog inp fuel = bfRunOnInput prog inp fuel)
    (hwindow : impl bfNegCellWitness [] 10 = some [0]) : False := by
  rw [hagree, bfRunOnInput_bfNegCellWitness] at hwindow
  exact absurd hwindow (by decide)

assert_pure_kernel bfRunOnInput_bfNegCellWitness
assert_pure_kernel nonneg_window_impl_agreement_yields_false

#print axioms bfRunOnInput_bfNegCellWitness
#print axioms nonneg_window_impl_agreement_yields_false

/-! ## Can the kernel evaluate the ByteArray fast interpreter?
    (decides whether an in-tree refutation may name `bfRunImplFast` directly) -/

structure BFStateFastCopy where
  cells     : ByteArray
  pointer   : Int
  inputBuf  : List UInt8
  outputBuf : List UInt8

def BFStateFastCopy.tapeSize : Nat := 4096

def BFStateFastCopy.getCurrent (sf : BFStateFastCopy) : UInt8 :=
  let idx := sf.pointer.toNat
  if sf.pointer ≥ 0 && idx < sf.cells.size then sf.cells.get! idx else 0

def BFStateFastCopy.writeCurrent (sf : BFStateFastCopy) (v : UInt8) : BFStateFastCopy :=
  if h : sf.pointer ≥ 0 ∧ sf.pointer.toNat < sf.cells.size then
    { sf with cells := sf.cells.set sf.pointer.toNat v h.2 }
  else sf

def BFStateFastCopy.initial (inp : List UInt8) : BFStateFastCopy :=
  { cells := ByteArray.mk (Array.replicate BFStateFastCopy.tapeSize 0)
    pointer := 0, inputBuf := inp, outputBuf := [] }

def bfExecOneFastCopy (prog : List BFInstruction) (sf : BFStateFastCopy) :
    Option (List BFInstruction × BFStateFastCopy) :=
  match prog with
  | [] => none
  | BFInstruction.moveRight :: rest => some (rest, { sf with pointer := sf.pointer + 1 })
  | BFInstruction.moveLeft :: rest  => some (rest, { sf with pointer := sf.pointer - 1 })
  | BFInstruction.increment :: rest => some (rest, sf.writeCurrent (sf.getCurrent + 1))
  | BFInstruction.decrement :: rest => some (rest, sf.writeCurrent (sf.getCurrent - 1))
  | BFInstruction.output :: rest    => some (rest, { sf with outputBuf := sf.outputBuf ++ [sf.getCurrent] })
  | BFInstruction.input :: rest =>
    match sf.inputBuf with
    | b :: bs => some (rest, { (sf.writeCurrent b) with inputBuf := bs })
    | [] => some (rest, sf.writeCurrent 0)
  | BFInstruction.loop body :: rest =>
    if sf.getCurrent == 0 then some (rest, sf)
    else some (body ++ [BFInstruction.loop body] ++ rest, sf)

def bfRunFastCopy (prog : List BFInstruction) (sf : BFStateFastCopy) :
    Nat → Option BFStateFastCopy
  | 0 => if prog.isEmpty then some sf else none
  | fuel + 1 =>
    match bfExecOneFastCopy prog sf with
    | none => some sf
    | some (prog', sf') => bfRunFastCopy prog' sf' fuel

def bfRunOnInputImplFastCopy (prog : List BFInstruction) (inp : List UInt8)
    (fuel : Nat) : Option (List UInt8) :=
  (bfRunFastCopy prog (BFStateFastCopy.initial inp) fuel).map BFStateFastCopy.outputBuf

theorem fastCopy_gives_zero :
    bfRunOnInputImplFastCopy bfNegCellWitness [] 10 = some [0] := by
  decide +kernel

#print axioms fastCopy_gives_zero


/-- Unconditional function-level disproof, in the shape proposed for the tree. -/
theorem implFast_ne_bfRunOnInput :
    bfRunOnInputImplFastCopy ≠ bfRunOnInput := by
  intro h
  have hc := congrFun (congrFun (congrFun h bfNegCellWitness) []) 10
  rw [fastCopy_gives_zero, bfRunOnInput_bfNegCellWitness] at hc
  exact absurd hc (by decide)

assert_pure_kernel implFast_ne_bfRunOnInput
#print axioms implFast_ne_bfRunOnInput

/-- Private variant, to check that `assert_pure_kernel` and a private target
    coexist (the real `bfRunOnInputImplFast` is `private`). -/
private theorem privFast_ne : bfRunOnInputImplFastCopy ≠ bfRunOnInput :=
  implFast_ne_bfRunOnInput

assert_pure_kernel privFast_ne

end S4Probe9
end PhysProof
