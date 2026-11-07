import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
/-! lens1 probe: the set whose closure is taken is a REAL subspace, not closed under `I •` by fiat. -/
noncomputable section
namespace PhysProof.Lens1Sub
open FreeScalarLocalAlgebras
variable (m : ℝ) (hm : 0 < m)
theorem localized_add {O : Set PauliJordan.Position} {v w : OneParticleSpace m hm}
    (hv : v ∈ localizedOneParticle m hm O) (hw : w ∈ localizedOneParticle m hm O) :
    v + w ∈ localizedOneParticle m hm O := by
  obtain ⟨f, hf, rfl⟩ := hv
  obtain ⟨g, hg, rfl⟩ := hw
  refine ⟨f + g, ?_, (massShellRestriction_add m hm f g).symm⟩
  intro x hx
  by_contra hxO
  apply hx
  have hf0 : f x = 0 := by
    by_contra h; exact hxO (hf h)
  have hg0 : g x = 0 := by
    by_contra h; exact hxO (hg h)
  simp [hf0, hg0]
theorem localized_smul {O : Set PauliJordan.Position} {v : OneParticleSpace m hm} (r : ℝ)
    (hv : v ∈ localizedOneParticle m hm O) : (r : ℂ) • v ∈ localizedOneParticle m hm O := by
  obtain ⟨f, hf, rfl⟩ := hv
  refine ⟨r • f, ?_, (massShellRestriction_smul m hm r f).symm⟩
  intro x hx
  apply hf
  intro h0
  apply hx
  simp [h0]
#print axioms localized_add
#print axioms localized_smul
#check @massShellRestriction_smul
end PhysProof.Lens1Sub
