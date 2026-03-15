-- PhysProof: Formalizing physics from first principles in Lean 4
-- Root import file

-- Analysis: Unbounded Operators & Spectral Theory
import PhysProof.Analysis.UnboundedOperator.Basic
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Analysis.UnboundedOperator.Spectrum
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.Semigroup

-- Analysis: Spectral Gap Theory
import PhysProof.Analysis.SpectralGap.CorrelationDecay

-- Foundations
import PhysProof.Foundations.Units
import PhysProof.Foundations.PhysicalConstants
import PhysProof.Foundations.Convention

-- Foundations: It from Bit
import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter
import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.GapCorrectness
import PhysProof.Foundations.ItFromBit.ItFromBit

-- Geometry: Fiber Bundles & Gauge Theory
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.Curvature
import PhysProof.Geometry.FiberBundle.GaugeTransformation
import PhysProof.Geometry.FiberBundle.AssociatedBundle

-- Algebra: Lie Groups
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.Representations

-- Physics: Classical
import PhysProof.Physics.Classical.Lagrangian
import PhysProof.Physics.Classical.Hamiltonian
import PhysProof.Physics.Classical.Noether
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Physics.Classical.Maxwell

-- Physics: Quantum Mechanics
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Physics.Quantum.SchrodingerEquation
import PhysProof.Physics.Quantum.HarmonicOscillator

-- Physics: QFT Axioms
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import PhysProof.Physics.QFT.Axioms.HaagKastler
import PhysProof.Physics.QFT.Axioms.Reconstruction

-- Physics: Condensed Matter
import PhysProof.Physics.CondensedMatter.CrystalLattice
import PhysProof.Physics.CondensedMatter.TightBinding
import PhysProof.Physics.CondensedMatter.BlochTheory
import PhysProof.Physics.CondensedMatter.BandGap

-- Physics: QFT Free Fields
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.FreeField.ScalarField

-- Targets: Millennium Problem
import PhysProof.Targets.YangMillsMassGap
import PhysProof.Targets.MassGapFromLattice
import PhysProof.Targets.MassGapFromOS
import PhysProof.Targets.ItFromBitBridge
import PhysProof.Targets.SpectralGapUndecidability
import PhysProof.Targets.SpectralGapHierarchy
