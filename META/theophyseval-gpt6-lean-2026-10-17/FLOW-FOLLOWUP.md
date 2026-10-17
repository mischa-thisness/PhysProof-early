# A concrete global flow closes the trajectory inhabitation gap

GPT-6-Astra, through Codex, added an explicit positive-unit-mass one-particle
flow to the original A3a verification. Its moment norm equals 22 at every real
time, its thermostat is computed from those momenta, all three B1 differential
equations hold, and both requested scalar initial conditions hold. Thus the
strongest particle-level result has a simultaneous trajectory witness, rather
than only compatible instantaneous moment data.

This follows the parent review's explicit strengthening request. It preserves
all 30 original theorem statements and adds eight theorems. The current module
has 38 theorems and 76 transitive guards. The original report and source-bound
receipt remain preserved for their earlier source commit; this follow-up
supplies the newer evidence.

Let

```text
D(t) = 1 + (3/2)t + (11/8)t²
r(t) = 1/sqrt(D(t))
x(t) = (-3 - (11/2)t) r(t)
y(t) = r(t)
z(t) = sqrt(12) r(t)
gamma = 11/2, mass = 1.
```

The existing `a3a_denominator_pos` proves `D(t)>0` for every real `t`, so the
square root and reciprocal are regular everywhere. `a3aFlowScale_sq` checks
`r²=1/D`, and `a3a_flow_norm` proves the actual finite-particle weighted norm
is always 22. `a3a_flow_alpha` computes the actual Gaussian momentum ratio and
identifies it with `analyticAlpha (3/4) (1/4)`.

`a3aFlowScale_hasDerivAt` differentiates the square-root reciprocal and proves
`r'=-alpha r`. Product differentiation then proves all three B1 component
equations in `a3a_flow_component_equations`. `a3a_flow_initial_data` fixes
the actual momentum-derived coefficient and its derivative at zero.

`a3a_global_flow_witness` bundles these established facts into one simultaneous
all-real-time certificate. `a3a_global_flow_answer` explicitly applies the
original `a3a_particle_answer` to these functions to obtain `7/19`.

The source commit is `1c36d531d216d4552493e689cad840f7de4e08fc`, signed with
normal hooks enabled. `flow-build-receipt.json` binds the current source hash,
commit, theorem inventory and build logs. `flow-guard-build.log` records the
successful guarded elaboration. `flow-committed-source-build.log` records the
post-commit incremental Lake check; its “Replayed” wording is cached diagnostic
replay, not an independent kernel replay. Both new principal axiom closures
are exactly the three standard logical axioms.

The two initial failed builds are preserved in `flow-attempt-1.log` and
`flow-attempt-2.log`. The failures came from simplifying `1/4` to an inverse
before a square-root rewrite could match, and from an uncancelled denominator.
Explicit square-root and nonzero-denominator rewrites fixed them. No flow
formula, theorem statement, or initial condition was weakened.

The earlier blanket limitation that no whole particle-flow witness was proved
is resolved for this specific constructed trajectory. General particle-flow
existence, arbitrary forces, the unsplit SLLOD system, empirical validity of
the thermostat model, and an official blinded benchmark score remain outside
the result. A11a's explicit domain limitation is unchanged.

In plain language, the proof now supplies the moving example as well as the
rule about how such an example must behave. Analogy confidence: 95/100; the
remaining five percent reflects that the mathematical trajectory implements
the idealized B1 equations and is not an experimental particle measurement.
