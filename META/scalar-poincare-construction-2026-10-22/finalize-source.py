from pathlib import Path
import json
meta=Path(__file__).resolve().parent
p=meta.parent.parent/'PhysProof/Physics/QFT/FreeField/ScalarField.lean'
s=p.read_text()
edits=[
 {'old':'WithLp.toLp 2 ((sl2c_to_lorentz g.2).val.transpose *ᵥ\n        WithLp.ofLp (massShellEmbed m hm p))','new':'WithLp.toLp 2 ((sl2c_to_lorentz g.2).val.transpose.mulVec\n        (WithLp.ofLp (massShellEmbed m hm p)))','reason':'Explicit matrix mulVec avoids inactive notation scope'},
 {'old':'rw [UnboundedOperator.phaseL2_norm, MeasureTheory.Lp.norm_compMeasurePreserving]\n','new':'rw [UnboundedOperator.phaseL2_norm, MeasureTheory.Lp.norm_compMeasurePreserving]\n    rfl\n','reason':'Finish definitionally equal L2 norm instance paths'},
 {'old':'  change u (φ p) = massShellRestrictionFn m hm f (φ p) at hup\n','new':'','reason':'Preserve composition spelling for AE equality rewrite'}]
def edit(old,new,reason):
 global s
 assert s.count(old)==1,(old[:70],s.count(old))
 s=s.replace(old,new)
 edits.append(dict(old=old,new=new,reason=reason))
edit('vacuum uniqueness. The six remaining named model assumptions are representation\ndata, vacuum invariance, covariance, locality, the joint spectral measure and\nits spectral condition.',
 'vacuum uniqueness. The representation is now constructed by second quantization\nof the actual positive-phase and Lorentz mass-shell pullback; vacuum invariance\nand covariance are proved. The three remaining named model assumptions are\nlocality, the joint spectral measure and its spectral condition.', 'Update current remaining-assumption summary')
a=s.index('The sorry\'d fields of `freeScalarField` below are each a well-known QFT\nfact')
b=s.index('\nReferences:',a)
edit(s[a:b],'''Session 239 replaced incomplete structure fields by named private axioms so that
assumptions remained visible in dependency reports. Subsequent work constructed
the one-particle Hilbert space, completed Fock space, and finite-particle Segal
field. Separability is a theorem; cyclicity, bounded covariance and spatial weak
mixing proved the group laws, domain invariance and vacuum uniqueness, and
strongly continuous translations supplied the actual energy-momentum generators.

The 2026-10-22 construction now provides the representation itself by second
quantization of positive-phase multiplication and the measure-preserving
transpose Lorentz action on the positive mass shell. Its vacuum invariance and
field covariance are theorems with the original names and types. All these
constructions have only the standard kernel axioms in their closure. The three
remaining model assumptions are locality, the joint spectral measure and its
spectral condition. The full `freeScalarField` constructor retains exactly those
three dependencies; the remaining work is not claimed complete here.
'''.rstrip(), 'Replace obsolete missing-infrastructure account by exact constructed/remaining boundary')
edit('any axiom about the opaque Poincaré maps.', 'any assumption about the Poincaré maps.', 'Cyclicity remains independent of representation construction')
edit('is exactly the completed finite-sector cutoff. Boundedness of the opaque\n    representation therefore extends this invariance to every finite-particle\n    vector. Only covariance and vacuum invariance remain as model assumptions;\n    neither multiplication nor domain invariance is assumed in the proof.',
 'is exactly the completed finite-sector cutoff. Boundedness of the constructed\n    representation extends this invariance to every finite-particle vector.\n    Covariance and vacuum invariance are now proved above; neither multiplication\n    nor domain invariance is assumed in this unchanged proof.', 'Update domain theorem provenance without changing proof')
edit('The actual opaque representation has continuous coordinate-translation', 'The constructed representation has continuous coordinate-translation', 'Update continuity documentation')
old=next(l for l in s.splitlines() if l.startswith('This file is the rulebook for the simplest imaginable quantum instrument'))
edit(old,'''This file constructs a free massive scalar field on completed Fock space. The
field creates and annihilates particles, and the constructed Poincaré action
moves the field with the laboratory while preserving the vacuum and inner
products. The exact group laws, coordinate-translation generators and uniqueness
of the invariant vacuum are proved. Locality, a joint spectral measure and its
spectral condition remain explicit assumptions, so the full Wightman theory and
its mass-gap headline remain conditional on those three facts.''', 'Refresh plain-language current status')
edit('assert_uses_axiom_matching freeScalarField uses "PhysProof.freeScalarField_jointSpectralMeasure_axiom"',
 'assert_uses_axiom_matching freeScalarField\n  uses "PhysProof.freeScalarField_jointSpectralMeasure_axiom"', 'Wrap new strict-dependency guard')
edit('assert_pure_kernel scalarOneParticle_spatial_nonidentity\n', '''assert_pure_kernel scalarOneParticle_spatial_nonidentity
#check @scalarOneParticlePoincare_restriction
#check @scalarOneParticle_coordinateTranslation_phase
#check @scalarOneParticle_spatial_nonidentity
''', 'Expose genuine control signatures in final compiler evidence')
p.write_text(s)
(meta/'finalization-edits.json').write_text(json.dumps(edits,indent=2)+'\n')
