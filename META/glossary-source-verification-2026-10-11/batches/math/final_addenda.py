from review_support import *
p=HERE/'entries/reflection-positivity.json';x=json.loads(p.read_text());e=x['entry']
old='Its standalone measure predicate uses a totalized integral over measurable functionals without an integrability premise, so that predicate alone does not establish a finite sesquilinear Hilbert-space pairing.'
new=old+' Moreover, OSTheoryCollapse proves that the all-function linearity and translation-covariance fields force every positive-degree Schwinger function to vanish. This is a defect of that record; it does not apply to the standard OS axioms or the separate ReflectionPositive Hilbert-space construction.'
if new not in e['html']:e['html']=e['html'].replace(old,new)
s=local('PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean','161–244','Existing theorem: all positive-degree Schwinger functions vanish, OSTheory is subsingleton and its mass-gap predicate is positivity of Δ.')
if s['path_or_url'] not in e['source_references']:
 x['evidence']['sources'].append(s);e['source_references'].append(s['path_or_url']);e['review']['sources'].append(s['path_or_url'])
 e['html']+=f'<p class="entry-references">Additional source: <code>{s["path_or_url"]}</code>.</p>\n'
 x['evidence']['findings'].append('Independent physics crosscheck located the existing OSTheoryCollapse proof; batch owner read its statement/proof and added this stronger carrier defect explicitly without generalizing it to other reflection-positive APIs.')
p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n')
fp=HERE/'source-findings.json';f=json.loads(fp.read_text());seen={(x['path'],x['line']) for x in f['findings']}
def add(path,line,claim,problem,correction,evidence,status='Read-only finding for integrator; glossary scope corrected. No Lean modification.'):
 if (path,line) in seen:return
 f['findings'].append({'path':path,'line':line,'sha256':hashlib.sha256((ROOT/path).read_bytes()).hexdigest(),'claim':claim,'problem':problem,'proposed_correction':correction,'evidence':evidence,'status':status})
add('PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean',407,
'cluster_expansion_convergence is the full convergent connected-cluster expansion of log Z.',
'pressure at356 is only a Finset sum of absolute activities. The theorem407–423 bounds it using sizeFunction_nonneg; it does not use kp_bound or define log Z, connected clusters or an infinite series. The distance449 is constant1.',
'Describe this result as a finite activity estimate; reserve convergence/correlation-decay claims for actual cluster coefficients, partition function identity and analytic estimates.',
'Direct source356–424,449–454,490–537 and583–607; standard expansion Fernández–Procacci Section2 equations2.2,2.7.')
add('PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean',240,
'The local incompatibility relation and kp_bound directly model standard hard-core Kotecký–Preiss convergence.',
'The record requires self-compatibility. Standard hard-core KP includes each polymer itself in the incompatibility sum. A one-polymer model with no incompatible pairs allows arbitrary activity and zero sizeFunction in this record, so the usual convergence criterion cannot simply be imported.',
'Distinguish the current off-diagonal finite bound from hard-core KP; a strengthened API needs self-exclusion or a mathematically proved translation with the corresponding self-activity restriction.',
'Local229–299; Fernández–Procacci https://webspace.science.uu.nl/~ferna107/papers/ferpro07.pdf Section2 equations2.12–2.18 explicitly includes self-incompatibility.')
add('PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean',609,
'Measurability alone ensures the reflection pairing integral is well-defined as a physical finite form.',
'The Lean Bochner integral is totalized; a nonintegrable product may yield0. The predicate requires only nonnegative real part and does not itself assume reflection-invariance or reality.',
'Specify an integrable positive-time observable domain and conditions giving a Hermitian sesquilinear pairing, or state clearly that this predicate alone is insufficient for reconstruction.',
'Direct definition609–618; separate ReflectionPositive record and OSHilbertSpace construction should retain their own precise scope.')
add('PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean',161,
'Glossary may identify OSTheory with the full standard Osterwalder–Schrader system.',
'The existing proof shows all positive-degree Schwinger functions vanish from its all-function linearity and covariance, and every OSTheory equals the trivial one. Its hasMassGap predicate therefore reduces to0<Δ.',
'Keep this known record limitation visible in glossary and downstream interpretations; substantive OS reconstruction requires a correctly restricted test-function space and full axioms.',
'Direct proof161–244 and OsterwalderSchrader400–500.',
'Existing explicitly proved source limitation, not a newly discovered hidden defect. No Lean edits; do not generalize to standard OS or standalone ReflectionPositive.')
add('PhysProof/Foundations/Probability/BornRuleFromBits.lean',188,
'Mathlib complex inner product is linear in the first argument.',
'The pinned Mathlib inner_smul_left conjugates the scalar; inner_smul_right is linear. The source comment reverses its convention.',
'Say conjugate-linear in the first argument and linear in the second; squared norms remain unchanged by swapping conjugate overlap convention.',
'Mathlib/Analysis/InnerProductSpace/Defs.lean248–252 at Git revision0c154d67103f74be3a0f2c509f72ccbf5be9f2a7.')
add('PhysProof/Validation/PageWoottersTimeEmergenceTest.lean',212,
'Moreva external observer sees oscillatory evolution while the internal observer sees stationary reduced-state fidelity to a fully mixed state.',
'Moreva states the reverse observer roles. Its Figure3b fidelity compares the reconstructed global joint state to the initial entangled state. Extraction of stored0.85±0.10 and0.95±0.05 was not established from the inspected primary paper.',
'Correct observer labels and fidelity object, then separately document the exact numerical extraction or relabel the benchmarks as unverified project inputs. Preserve historical names through explicit migration if they are API consumers.',
'Local212–255,310–352; primary https://arxiv.org/html/1310.4691 observer/super-observer discussion,Figure3caption,experimental setup. Independently read by physics reviewer and batch owner.')
add('PhysProof/Physics/QFT/Axioms/LCQFT.lean',394,
'LocCovQFTTheory carries full observable-algebra Einstein causality.',
'LocCovQFT assigns bare types and functions. einsteinCausality concludes push f1 a1=push f1 a1; there is no multiplication or commutation test. Source already documents this placeholder. Base geometry also uses opaque defaults.',
'Describe a structural interface, preserving the distinction from BFV observable-algebra functors; implement algebra and genuine causal/geometric conditions in a separately scoped proof change.',
'Direct306–436; BFV primary https://arxiv.org/html/math-ph/0112041 Section2.2 and Definition2.1.',
'Documented API limitation; no claim that source conceals the placeholder. Glossary corrected, no Lean edit.')
add('PhysProof/Physics/Quantum/WheelerDeWitt.lean',176,
'The record’s first differentiability plus totalized second-derivative equation gives a full nonzero physical WDW state.',
'There is no twice-differentiability or nonzero/normalization premise, so the record does not establish those physical or analytic conditions. Separate comments conflate HΨ=0 with H=0.',
'Keep the record’s exact fields visible; require the necessary derivative regularity and physical-state conditions for a stronger ODE interpretation, and distinguish the kernel of a constraint operator from the zero operator.',
'Direct176–204,217–231; Kiefer–Sandhöfer https://arxiv.org/html/0804.0672 Sections2–3 and appendix Hamiltonian constraint.')
fp.write_text(json.dumps(f,ensure_ascii=False,indent=2)+'\n')
refresh()
