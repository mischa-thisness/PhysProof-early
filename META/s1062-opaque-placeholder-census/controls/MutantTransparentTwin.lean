/-
Negative control (must FAIL to compile). The census script `intros; exact trivial` is run
under `fail_if_success` on a goal whose head is a TRANSPARENT content-free definition with
the binders of `IsGloballyHyperbolicP`. The script succeeds there, so `fail_if_success`
reports an error. This is what each Part 1 example in `OpaquePlaceholderExamples.lean`
would report if its head were not opaque.
-/
set_option autoImplicit false

def TransparentTwin (_carrier : Type) (_dim : Nat) : Prop := True

example : ∀ (c : Type) (d : Nat), TransparentTwin c d := by
  fail_if_success (intros; exact trivial)
  exact fun _ _ => trivial
