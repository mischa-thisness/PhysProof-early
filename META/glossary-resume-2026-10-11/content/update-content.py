"""Bounded s938 glossary source review; no generated assets or lifecycle work."""
from pathlib import Path
import hashlib
import importlib.util
import html
import json
import re
import subprocess

ROOT = Path(__file__).resolve().parents[3]
SOURCE = ROOT / 'dashboard/src/data/glossary-entries.json'
EVIDENCE = 'META/glossary-resume-2026-10-11/content/source-review.json'
DATE = '2026-10-11'
REV = '87d6d9e4a339b244b6c828cc16175f4758bd300b'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip() == REV
original = SOURCE.read_bytes()
entries = json.loads(original)
by_id = {e['id']: e for e in entries}
assert len(entries) == 618
scope = ('Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. '
         'The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, '
         'or independent confirmation of every imported dependency.')
editorial_scope = ('Definition, visible qualifications, analogy and explicit matching phrases reviewed together; '
                   'formal model results kept separate from empirical claims and still-open targets.')
records = []


def body(id, definition, limits, intuition, sources, declarations):
    definition, limits, intuition = [re.sub(r'\$([^$]+)\$', lambda m: '$' + html.escape(m[1], quote=False) + '$', s)
                                     for s in (definition, limits, intuition)]
    return (f'<p class="entry-definition">{definition}</p>\n'
            f'<p class="entry-scope">{limits}</p>\n'
            f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{intuition}</p></div></details><!--/P-->\n'
            '<p>Reviewed source: ' + '; '.join(f'<code>{s}</code>' for s in sources) + '. '
            'Declarations: ' + ', '.join(f'<code>{d}</code>' for d in declarations) + '.</p>\n')


def reviewed(id, title, category, matches, definition, limits, intuition, sources, declarations, disposition):
    new = id not in by_id
    e = {'id': id, 'title': title, 'category': category, 'aliases': []} if new else by_id[id]
    e['html'] = body(id, definition, limits, intuition, sources, declarations)
    e['match_terms'] = matches
    e['review'] = {'date': DATE, 'source_revision': REV, 'source': sources[0],
                   'sources': sources[1:] + [EVIDENCE], 'scope': scope}
    e['editorial_review'] = {'date': DATE, 'scope': editorial_scope}
    e['source_references'] = sources + [EVIDENCE]
    if new:
        entries.append(e)
        by_id[id] = e
    records.append({'id': id, 'disposition': disposition, 'source_paths': sources,
                    'declarations_inspected': declarations, 'new_entry': new})


vocab = {'id': 'sec-vocab', 'title': 'Project vocabulary'}
info = {'id': 'sec-infocs', 'title': 'Information & computation'}
physics = {'id': 'sec-physics', 'title': 'Physics'}
graph = {'id': 'sec-graph', 'title': 'Graph and information theory'}
math = {'id': 'sec-math', 'title': 'Mathematical foundations'}
proof = 'PhysProof/Foundations/ProofEconomy/'
constructive = 'PhysProof/Physics/QFT/Constructive/'

reviewed('renewable-cycle', 'renewable cycle (open problems)', vocab,
 ['renewable cycle', 'renewal model', 'problem-renewal model'],
 r'A renewable cycle of mathematical problems replenishes a pool of open problems as work produces further questions. PhysProof models this by solving a fraction $s$ of a pool $P_t$ each step and adding $r$ follow-ups per problem solved: $P_{t+1}=[1-s(1-r)]P_t$. For fixed $r$, an undiscounted infinite-horizon harvest sums to $P_0/(1-r)$ when $0<s(1-r)<2$, independently of the admissible speed $s$.',
 r'This is a model developed for <a href="/math-2-0">Math 2.0, Compiled</a>, not a measured law of research. For $P_0>0$, nonnegative harvests no larger than the pool, and a nonnegative pool at every step, require $0\leq s\leq1$ and $s(1-r)\leq1$; convergence alone permits alternating negative pools. A negative $r$ represents net loss of further problems, not a literal negative count of new questions. The speed cancellation assumes fixed renewal per solution and no other inflow. Discounting future harvests or adding renewal from attempts changes the comparison. The model does not measure whether AI changes speed, renewal, the initial stock or the value of the problems.',
 'Solving a problem can suggest more questions, so the supply need not behave like a fixed checklist. The formula tracks one stipulated replenishment rule. It does not establish how real mathematical ideas are generated or valued.',
 [proof+'Renewal.lean', 'PhysProof/Foundations/Metatheory/TaoMath2.lean'],
 ['renewalRatio', 'pool_succ', 'harvest_hasSum', 'lifetime_yield_independent_of_speed', 'physical_iff', 'capability_drops_out'],
 'Retained the checked recurrence and speed-cancellation result; condensed historical attribution and moved the positive-stock, nonnegative-pool and modelling limits into visible scope.')

reviewed('red-team-blue-team', 'red team and blue team', vocab,
 ['red team', 'blue team', 'red-team review', 'blue-team construction'],
 'A blue team constructs a system or proposal; a red team tries to find its flaws. In PhysProof’s set model, the blue team contributes a union of vulnerabilities and the red team a union of findings. The residual is the vulnerabilities minus the findings. Adding a builder leaves that residual unchanged exactly when the red team already finds every vulnerability newly introduced by that builder.',
 'The model used in <a href="/math-2-0">Math 2.0, Compiled</a> has no review costs, interaction effects or attention limits, and treats a found flaw as corrected. Covering all of the new builder’s flaws is sufficient; only flaws absent from the existing blue team are necessary to cover for an unchanged residual. Adding reviewers can only shrink the residual in this model, but replacing reviewers can enlarge it. These set identities do not establish that any real reviewer is reliable or that every finding is actionable.',
 'The builder’s list of possible mistakes is compared with the reviewers’ list of detectable mistakes. Adding a reviewer extends the second list only in this simplified model; real review also consumes time and requires deciding whether a reported problem is valid.',
 [proof+'RedBlueTeam.lean'],
 ['blueVuln', 'redFound', 'residual', "blue_insert_residual_eq_iff'", 'blue_insert_safe_of_covered', 'blue_insert_residual_eq_iff_of_fresh', 'residual_antitone_red', 'replace_can_hurt'],
 'Preserved the exact residual-set criterion while separating it from recommendations about real teams, correction capability and costs; replaced a lengthy attribution-led definition with the concept.')

reviewed('filter-precision', 'filter precision', info,
 ['filter precision', 'false-pass rate', 'false pass rate'],
 r'Filter precision is the probability that an accepted item is good. If the input good fraction is $p$, good items pass with conditional probability $c$, and bad items pass with conditional probability $\varepsilon$, then precision is $pc/[pc+(1-p)\varepsilon]$, provided the acceptance probability in the denominator is positive. These quantities are probabilities in $[0,1]$ when the formula is read statistically.',
 r'With a sound filter ($\varepsilon=0$), $p>0$ and $c>0$, precision is one and therefore cannot distinguish different positive input success rates. The acceptance rate $pc$ determines $p$ only when $c$ is fixed and known, and measuring it requires the attempt count. The formula is a conditional-probability identity, not an assumption that successive items are independent; independent attempts enter the module’s separate repeated-search model. With no accepted items, statistical precision is undefined even though Lean’s totalized division returns zero. In the reporting model, success reports are complete and failure reports occur at rate $q$: for $0<p<1$, the reported rate equals $p$ exactly at $q=1$, while known $q>0$ permits recovery of $p$.',
 'A flawless pile of accepted answers shows that the filter worked on that pile. It does not reveal how many failed attempts came before it. The attempt count and the filter’s known tendency to accept good answers answer a different question.',
 [proof+'FilterPrecision.lean', 'PhysProof/Foundations/Metatheory/TaoMath2.lean'],
 ['precision', 'acceptRate', 'precision_sound', 'sound_acceptRate_injective', 'reportedRate_eq_iff_full', 'reportedRate_injOn', 'one_filter_two_questions'],
 'Corrected three omissions: positive acceptance for statistical precision, fixed known completeness for identifying the base rate, and independence belonging to repeated attempts rather than the one-item precision identity.')

reviewed('wilson-plaquette', 'Wilson plaquette and plaquette action', physics,
 ['Wilson plaquette', 'Wilson plaquettes', 'plaquette', 'plaquettes', 'Wilson action', 'plaquette action'],
 r'A plaquette is an elementary closed loop around one lattice square. Its holonomy $U_p$ is the ordered product of link variables, using inverses for reversed links. For $SU(N)$ with $N\geq1$, the normalized Wilson plaquette action is $s_p(U)=1-\operatorname{Re}\operatorname{tr}(U_p)/N$. The Wilson action sums these contributions over the chosen plaquettes; unitarity gives $0\leq s_p\leq2$.',
 r'The reviewed source proves the trace bounds and factorization of the finite Gibbs weight. Plaquettes sharing links are generally dependent: factorizing the weight does not factorize the probability measure. A general oriented edge four-tuple need not be a closed lattice loop; <code>WilsonPlaquetteGraph</code> supplies genuine torus plaquettes and proves the closed-loop correspondence. The formal zero-matrix-size case uses totalized division and is not a physical $SU(0)$ gauge model. These results do not supply an infinite-volume limit, correlation decay or a mass gap.',
 'Multiply the link transformations around a square and compare the result with doing nothing. The trace yields a local action contribution. Neighboring squares reuse links, so local contributions cannot automatically be treated as independent random variables.',
 [constructive+'WilsonPlaquetteBounds.lean', constructive+'WilsonGibbsMeasure.lean', constructive+'WilsonPlaquetteGraph.lean'],
 ['plaqHolonomy', 'plaqAction_eq_trace', 'plaqAction_nonneg', 'plaqAction_le_two', 'plaqAction_N_zero', 'exp_neg_wilsonGibbsAction_eq_prod', 'plaqTuple_isClosed'],
 'Added the local Wilson action with matrix-size, geometry, dependence and continuum limits.')

reviewed('gibbs-measure', 'Gibbs measure and Gibbs weight', physics,
 ['Gibbs measure', 'Gibbs measures', 'Gibbs weight', 'Gibbs weights', 'Gibbs density', 'Wilson–Gibbs measure', 'Wilson–Gibbs'],
 r'A finite-volume Gibbs measure weights configurations $U$ by $e^{-\beta S(U)}$ relative to a base measure $\mu$, then normalizes: $d\nu=Z^{-1}e^{-\beta S}d\mu$, where the <a href="#partition-function">partition function</a> is $Z=\int e^{-\beta S}\,d\mu$ and must satisfy $0<Z<\infty$. In the Wilson construction, the base is product Haar probability on finitely many $SU(N)$ links and $S$ is the Wilson action.',
 r'The reviewed construction proves integrability, positivity of $Z$ and total mass one using a continuous action on a compact configuration space with a probability base measure. It permits any real $\beta$ mathematically; the separate activation estimates assume $\beta\geq0$. Here $\beta$ is the parameter multiplying the normalized lattice action; its physical interpretation depends on conventions. Finite-volume normalization establishes neither a thermodynamic or continuum limit nor uniqueness, clustering or a mass gap in such a limit.',
 'Start with a reference distribution over configurations, change their weights using the action, and divide by the total weight. This creates a probability distribution once that total is finite and nonzero; it does not show how correlations behave as the lattice grows.',
 [constructive+'WilsonGibbsMeasure.lean', constructive+'WilsonPlaquetteBounds.lean'],
 ['partitionZ', 'gibbsDensity_integrable', 'partitionZ_pos', 'gibbsMeasure', 'gibbsMeasure_isProbability', 'wilsonGibbs_isProbability', 'activationProbability_plaqAction_le_uniform'],
 'Added the normalized finite-volume measure, with positivity/integrability requirements and a distinction between mathematical coupling and thermodynamic interpretation.')

reviewed('plaquette-adjacency-graph', 'Plaquette adjacency graph on a periodic lattice', graph,
 ['plaquette adjacency graph', 'plaquette graph', 'plaquette-graph degree', 'periodic lattice', 'torus lattice', 'torus plaquette', 'torus plaquettes', 'link–plaquette incidence'],
 r'On the periodic $d$-dimensional lattice of side $L\geq1$, sites have coordinates in $(\mathbb Z/L\mathbb Z)^d$. A plaquette is a site together with a coordinate plane $\mu<\nu$. The plaquette adjacency graph joins distinct plaquettes when they share a link. The reviewed construction counts $L^d\binom d2$ plaquettes and bounds the number through any link by $2(d-1)$. For $d\geq2$, each plaquette has at most $4[2(d-1)-1]$ neighbors, uniformly in $L$.',
 r'The degree bound is 20 in four dimensions and is attained on the reviewed side-three example. Small periodic lattices can identify candidate links or plaquettes, so the statements are upper bounds rather than a universal exact degree formula. The graph records shared-link dependence, not probabilistic independence. Combining its degree with a scalar activation bound is only a smallness estimate; it does not construct a joint activation measure, prove domination or establish correlation decay or a mass gap.',
 'Make each square a graph vertex and connect two vertices when the squares use a common link. Counting how many squares can touch a link limits the graph’s degree even as the periodic lattice becomes larger. Further probabilistic arguments are needed to turn this count into a decay theorem.',
 [constructive+'WilsonPlaquetteGraph.lean'],
 ['TorusPlaq', 'plaqGraph', 'card_torusPlaquettes_eq', 'card_plaqsThrough_le', 'degree_le', 'degree_four_three', 'degree_weight_lt_one_of_lt'],
 'Added the concrete periodic geometry and proved incidence/degree bounds without promoting them to a probabilistic or mass-gap result.')

reviewed('edge-isoperimetric-inequality', 'Edge isoperimetric inequality on the open grid', math,
 ['edge isoperimetric inequality', 'edge-isoperimetric inequality', 'edge isoperimetry', 'grid isoperimetry', 'boundary-squared entropy law', 'boundary-squared entropy bound'],
 r'An edge isoperimetric inequality relates a region’s size to the number of graph edges crossing from it to its complement. For a region $A$ in the open $L\times L$ square grid, PhysProof proves $2\min(|A|,|A^c|)\leq b(A)^2$, where $b(A)$ counts nearest-neighbor crossing edges once. Combining this with finite-dimensional entropy bounds gives $S(A)\leq(\log q/2)b(A)^2$ for every normalized pure grid state with local dimension $q$.',
 r'The constant is uniform in lattice size, but the entropy bound is quadratic in the boundary. It uses no Hamiltonian, ground-state or gap assumption and does not prove the open linear <a href="#entanglement-area-law">entanglement area-law</a> target. The region’s complement is taken within the finite open grid; edges to a hypothetical exterior are not counted. The nontrivial quantum interpretation has $q\geq2$; $q=1$ has zero entropy, and a normalized state is an explicit hypothesis.',
 'A grid region with many sites needs enough crossing edges to separate it from the other side. This geometric estimate limits the entropy by the square of the boundary. A linear entropy bound for a restricted class of states requires additional mathematics.',
 ['PhysProof/Targets/GridIsoperimetry.lean', 'PhysProof/Targets/GridCircuitBoundary.lean', 'PhysProof/Physics/Quantum/GridEntropy.lean'],
 ['two_mul_min_card_le_crossing_sq', 'two_mul_min_card_le_boundary_sq', 'vonNeumannEntropy_le_half_log_boundary_sq', 'isoperimetry_equality_two_by_two'],
 'Added the edge-boundary concept and its quadratic entropy consequence, keeping it distinct from the still-open linear area law.')

reviewed('living-network', 'Living network of mathematical results', vocab,
 ['living network', 'living networks', 'network retraction', 'inductive support'],
 'A living network of mathematical results records which results are present and which premises each one requires. In PhysProof’s model, a result is supported when it is present and all its premises are supported, using the least inductively generated support predicate. Adding results preserves existing support. Removing a result removes exactly the previously supported results whose dependency chains reach it, including the removed result itself.',
 'These properties depend on one fixed premise set per result, with no alternative derivations, conflicts or negative information. A dependency cycle supplies no support in this model, even if other premises are grounded. A real result with an independent proof can survive removal of a premise used by another proof. Support here means derivability under the recorded dependency rule; it does not validate a statement’s meaning or truth, or replace an audit of actual Lean dependencies.',
 'Think of a sheet of formulas, each with one fixed list of inputs. Removing an input breaks exactly its dependent formulas. The model does not give a cell a second formula that could rescue it, and it does not check whether the formulas describe the intended mathematics.',
 [proof+'LivingNetwork.lean'],
 ['Supported', 'Supported.mono', 'supported_diff_iff', 'retraction_iff', 'no_circular_support'],
 'Added least inductive support and exact retraction with the single-premise-set and non-semantic-support limits.')

reviewed('proof-length-frontier', 'Proof-length frontier and proof budget', info,
 ['proof-length frontier', 'proof-length budget', 'shortest-proof length', 'shortest proof length', 'unbounded proof length'],
 r'A proof-length budget $k$ allows proof strings with at most $k$ symbols in a fixed proof system. Its reach is the statements with such a proof; its proof-length frontier consists of provable statements beyond that budget. Over a finite alphabet, only finitely many strings fit any fixed budget. Thus, if infinitely many distinct statements are provable, infinitely many remain beyond every finite budget, and some larger budget always reaches a new statement.',
 'This is a counting theorem about the chosen encoding, not a measurement of research difficulty, value or AI capability. Longer shortest proofs may merely accompany longer statements. Increasing the budget enlarges the reach and shrinks the frontier; the reach need not grow at every step. An unbounded budget schedule reaches each provable statement at some time in this abstract model, but unbounded future budgets are a hypothesis, and no effective proof-search procedure or time bound is supplied. The finite-alphabet assumption is essential to the counting direction.',
 'There are only finitely many messages of bounded length over a finite alphabet. If the system has infinitely many distinct outputs, some require longer messages. This observation does not say whether those outputs are interesting or difficult relative to their own size.',
 [proof+'Frontier.lean'],
 ['Provable', 'ProvableWithin', 'reach_mono', 'frontier_antitone', 'provableWithin_finite', 'frontier_infinite', 'difficulty_unbounded_iff_infinite', 'schedule_eventually_reaches', 'natConcl_infinite_not_unbounded', 'echo_provableWithin_iff'],
 'Added the shortest-proof reading of frontier, distinguishing it from graph lenses, time complexity and claims about future research.')

all_sources = sorted({p for r in records for p in r['source_paths']})
source_records = []
for p in all_sources:
    content = (ROOT / p).read_bytes()
    source_records.append({'path': p, 'sha256': hashlib.sha256(content).hexdigest(),
                           'line_count': len(content.splitlines())})
out = json.dumps(entries, ensure_ascii=False, indent=2) + '\n'
evidence = {'date': DATE, 'session': 938, 'investigation': 'glossary-audit-2026-10-10',
            'source_revision': REV, 'scope': scope, 'entries': records, 'sources': source_records,
            'external_context_checked': [{'url': 'https://teorth.github.io/tao-web/ai-views.html',
              'scope': 'Checked reviewed-author summary provenance and red/blue-team attribution. The mathematical definitions and limits above are justified by local declarations; no external attribution is treated as their proof.'}],
            'external_context_unavailable': [{'url': 'https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf',
              'result': 'Web open returned inaccessible. No direct slide verification claimed; precise slide quotations removed from these concise glossary definitions.'}],
            'baseline': {'entries': 618, 'source_review_records': 111, 'editorial_review_records': 618, 'pending_source_verification': 507},
            'result': {'entries': len(entries), 'source_review_records': sum(e.get('review') is not None for e in entries),
                       'editorial_review_records': sum(e.get('editorial_review') is not None for e in entries),
                       'pending_source_verification': sum(e.get('review') is None for e in entries)},
            'catalog_sha256_before': hashlib.sha256(original).hexdigest(),
            'catalog_sha256_after': hashlib.sha256(out.encode()).hexdigest(),
            'unchanged_original_pending': 'The original 504 entries without deeper source-verification records remain pending; this bounded review makes no new verification claim about them.',
            'validation': 'No new Lean compilation, kernel replay, deployment or generated-asset mutation performed by this content review.'}
(ROOT / EVIDENCE).write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + '\n')
spec = importlib.util.spec_from_file_location('glossary_guard', ROOT / 'scripts/check-glossary-coverage.py')
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)
audit = guard.audit_entries(entries, ROOT)
assert not audit['errors'], audit['errors']
assert len(entries) == 624
assert audit['reviewed_entries'] == 120 and audit['editorial_reviewed_entries'] == 624
assert len(audit['pending_source_verification']) == 504
evidence['structural_validation'] = {k: v for k, v in audit.items() if k not in ('unreviewed_entries', 'pending_source_verification')}
(ROOT / EVIDENCE).write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + '\n')
SOURCE.write_text(out)
print(json.dumps({'entries': len(entries), 'source_review_records': audit['reviewed_entries'],
                  'editorial_review_records': audit['editorial_reviewed_entries'],
                  'pending': len(audit['pending_source_verification']), 'structural_errors': audit['errors'],
                  'modified_entries': [r['id'] for r in records]}, indent=2))
