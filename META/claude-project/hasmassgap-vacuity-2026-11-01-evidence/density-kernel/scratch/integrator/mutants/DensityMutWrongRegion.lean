import DensitySkeleton
namespace PhysProof.DensityMut
open DensityProbe FreeScalarCompactLocalMode
-- The same proof term, offered for the unit box in place of the remote box. Must be rejected.
theorem wrong_region (m : ℝ) (hm : 0 < m) (n : ℕ) :
    shellVectors m hm box ⊆ closure (shellVectors m hm (FreeScalarFiniteTubeGeometry.tubeSequence n)) :=
  DensityRoute.oneParticleTubeDensity m hm n
end PhysProof.DensityMut
