# Validation and integration handoff

The actual Pauli–Jordan distribution now has the required testwise causal
support for arbitrary real Schwartz tests, and the imaginary mass-shell inner
product vanishes under the original spacelike-separation hypothesis. The
analytical locality input is proved without a compact-test restriction,
solution-support assumption, or density/tail premise.

## Exact endpoints

```lean
theorem timeKernel_eq_zero_of_closedBall (m : ℝ) (hm : 0 < m)
    (t : ℝ) (h : SpatialSchwartz)
    (hzero : ∀ y ∈ Metric.closedBall (0 : Momentum) |t|, h y = 0) :
    timeKernel m hm t h = 0

theorem distribution_eq_zero_of_spacelike (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4)
    (hspace : ∀ z : Position, f z ≠ 0 →
      lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0) :
    distribution m hm f = 0

theorem im_massShell_inner_eq_zero_of_spacelike (m : ℝ) (hm : 0 < m)
    (f g : SchwartzSpace4)
    (hsep : ∀ x y : Position, f x ≠ 0 → g y ≠ 0 →
      lorentzInner (WithLp.ofLp x - WithLp.ofLp y)
        (WithLp.ofLp x - WithLp.ofLp y) > 0) :
    (@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm f) (massShellRestriction m hm g)).im = 0
```

The reflection bridge is explicit. Apply classical finite propagation at zero
to `reflectedTranslation 0 h`, whose value at y is h(-y). Negation preserves
the closed ball centered at zero. The actual classical/time-kernel identity
then applies a second reflection, proved pointwise to return h.

The actual Lorentz-coordinate identity is `norm(y)^2-t^2`. If norm(y)<=|t|,
this square is nonpositive, so a spacelike-only nonzero test must vanish there,
including the lightlike boundary. Each actual spatial slice therefore satisfies
the time-kernel theorem. The already proved arbitrary-Schwartz time-slicing
identity supplies the integrability and Fubini bridge; its time integral is
pointwise zero. Applying this to `correlation f g`, with
`correlation_spacelike` and `distribution_correlation`, proves the exact
imaginary inner-product endpoint. No closure-separation claim is inferred from
the correlation's nonzero-point support lemma.

## Nonzero controls

An actual compact smooth bump centered at `(0,4,0,0)`, inner radius one half and
outer radius one, has value one at its center. Every nonzero point has absolute
time coordinate less than one and first spatial coordinate greater than three,
so its Lorentz square is strictly positive. The actual distribution annihilates
this nonzero test. An inline mass-one instance checks the same statement.

The existing nonzero time-kernel theorem is also instantiated and guarded. It
was independently proved from a compact spatial bump with initial velocity
`2*pi`, so the time family is not identically zero. This leaf does not claim a
new separate theorem that the four-dimensional distribution is nonzero.

## Ownership and checks

Author: Codex Pauli-Jordan worker. Assigned session: **1014**.
Task/branch: `pauli-jordan-causal-support-2026-10-23` /
`codex/pauli-jordan-causal-support-2026-10-23`.
Exact reviewed dependency/base: `pauli-jordan-finite-propagation-2026-10-23`,
`5202ce9e2fe6cdf6081acedc9d3977b4845dd7f4`.
Actual managed worktree:
`/home/mischa/.codex/worktrees/pauli-jordan-causal-support/PhysProof`.

Only the new source leaf and matching META directory changed. All original
statements, predecessor sources, scalar scope, Fourier sign, shell density and
mass normalization remain unchanged. ScalarField's foreign ownership remains
respected; its original locality axiom is still declared.

Source SHA-256:
`459e390c890c4abf179f2837f3c64cbc452f76f5f4d7cc7202274bb660f8d296`.
The JSON receipt binds final source, dependencies/configuration, command, raw
log and resulting olean.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper | Exit 0; 8353 jobs; new leaf 18 s | `validation.json`, `build-success.log` |
| Nine pure-kernel guards | Eight new declarations plus nonzero time kernel passed | Checked source |
| Four printed closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf | `honesty-checks.json` |
| Attempt record | First source-bound attempt passed | `attempts.json` |
| Preserved original scope | All predecessors unchanged | Exact-base diff |

No new warnings, elaboration options or heartbeat-limit increases were needed.
Six directory-wide low-confidence unused-hypothesis findings are preexisting
elsewhere. Private writable cache artifacts were reflinked from the validated
finite-propagation worktree; dependencies replayed and only this leaf compiled.
The wrapper used two threads and `LAKE_NO_EMIT=1`. Raw logs remain locally with
hashes. Worktree creation recovered from a first app timeout; the already
in-flight retry completed normally, with no duplicate or CLI fallback checkout.

## Integration boundary

Requested root import:
`import PhysProof.Physics.QFT.FreeField.PauliJordanCausalSupport`, after
`PauliJordanFinitePropagation`. Integration, full combined checks, canonical
reports, lifecycle, main and publication belong to the named integrator.

This targeted incremental result is not a full-project build, independent
kernel replay, integration receipt or public readback. No axiom was removed in
this leaf. The analytical identity is now proved, while final retirement of
`freeScalarField_locality_axiom` requires the separately coordinated acyclic
extraction/assembly described in `next-step.md`.
