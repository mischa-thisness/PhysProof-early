import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.DiagonalOperator

/-! s918 nelson-inventory scout: #check the existing lemmas toward retiring
`nelson_analytic_vector_ess_self_adjoint_axiom`, and #print axioms on the
load-bearing ones. Read-only; nothing here is a proof of the target. -/

open PhysProof PhysProof.UnboundedOperator

-- target
#check @nelson_analytic_vector_ess_self_adjoint_axiom
-- definitions
#check @AnalyticOrbit
#check @HasDenseAnalyticVectors
#check @UnboundedOperator.IsEssSelfAdjoint
#check @UnboundedOperator.IsSymmetric
-- step 1/2: series, expOrbit, derivative
#check @AnalyticOrbit.summable_complex_smul
#check @AnalyticOrbit.summable_at_smaller_radius
#check @AnalyticOrbit.summable_shifted_at_half_radius
#check @AnalyticOrbit.shift
#check @AnalyticOrbit.hasDerivAt_expOrbit_general
#check @AnalyticOrbit.hasDerivAt_kthExpOrbit
#check @AnalyticOrbit.exists_kth_shift_strong
#check @AnalyticOrbit.seq_eq_of_same_basepoint
#check @AnalyticOrbit.expOrbit_eq_of_same_basepoint
-- isometry chain (step 5)
#check @AnalyticOrbit.norm_expOrbit_unitary
#check @AnalyticOrbit.inner_x_tsum
#check @AnalyticOrbit.inner_x_expOrbit_unitary
#check @AnalyticOrbit.continuousAt_unitary_orbit
-- closed-graph bridge + ODE
#check @closedOp_mem_graph_of_seq_tendsto
#check @AnalyticOrbit.expOrbit_mem_graph_shift
#check @AnalyticOrbit.hasDerivAt_expOrbit_eq_T
-- group law
#check @AnalyticOrbit.expOrbit_add_param
-- Stage 4 (global isometry, conditional on radius-bounded density)
#check @candidateU_global
#check @exists_global_isometry_of_dense_uniform_analytic
#check @HasDenseUniformAnalyticVectorsAbove
#check @hasDenseUniformAnalyticVectorsAbove_zero_of_hasDense
-- closure toolkit (Closure.lean)
#check @UnboundedOperator.closure
#check @closure_graph
#check @closure_isClosed
#check @closure_isExtension
#check @closure_isMinimal
#check @isEssSelfAdjoint_of_closure_isSelfAdjoint
#check @isEssSelfAdjoint_iff_closure_isSelfAdjoint
-- adjoint-side criteria
#check @isSelfAdjoint_of_isSymmetric_of_adjointDomain_le
#check @UnboundedOperator.adjoint_isClosed
#check @UnboundedOperator.le_adjoint_adjoint
-- Spectrum.lean: (T - z) and the symmetric lower bound
#check @UnboundedOperator.shiftByScalar
#check @UnboundedOperator.IsSymmetric.norm_shiftByScalar_le
#check @UnboundedOperator.IsSelfAdjoint.range_shiftByScalar_orthogonal_eq_zero
#check @UnboundedOperator.spectrum_real
-- Stone: the inline symmetric + Ran(A±i)=H => self-adjoint core
#check @PhysProof.stones_theorem_reverse
-- consumers
#check @diagOp_isEssSelfAdjoint
#check @numberOperator_isEssSelfAdjoint

-- axiom audits on the load-bearing pieces
#print axioms AnalyticOrbit.norm_expOrbit_unitary
#print axioms AnalyticOrbit.expOrbit_mem_graph_shift
#print axioms AnalyticOrbit.expOrbit_add_param
#print axioms exists_global_isometry_of_dense_uniform_analytic
#print axioms isEssSelfAdjoint_of_closure_isSelfAdjoint
#print axioms isSelfAdjoint_of_isSymmetric_of_adjointDomain_le
#print axioms UnboundedOperator.spectrum_real
#print axioms PhysProof.stones_theorem_reverse
#print axioms diagOp_isEssSelfAdjoint
