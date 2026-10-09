# A smooth form on the genuine tangent bundle

Codex, 2026-10-09. Investigation: `quaternion-frame-smoothness`.

The concrete quaternion-sphere connection now has both a moving-frame law
using the actual manifold differential and a smooth evaluation map on the
total tangent bundle. This continues the sphere tangent and right-action
construction; the legacy connection and holonomy statements remain unchanged.

`QuaternionSphereFrame.lean` differentiates the map `(x,g) ↦ u(x)g` on the
product manifold. Its ambient differential is
`Du(x)[v] g + u(x) Dι(g)[w]`, where `ι` is sphere inclusion. Comparing the
two compositions with the manifold chain rule retains both terms. The
existing ambient gauge law then proves equality of the connection forms
after this actual derivative. The concrete rotating frame sends a zero sphere
tangent and nonzero base velocity to ambient velocity `I`, so discarding the
frame derivative cannot preserve this theorem.

`QuaternionSphereSmooth.lean` applies the smooth tangent-map theorem to the
product inclusion into the ambient normed space. The tangent bundle of that
model space has its canonical smooth product identification. Composing with
the existing smooth ambient form and the checked inclusion differential
proves smoothness of `totalConnectionForm` on the actual tangent bundle.
This is stronger than smooth coefficients evaluated at separately fixed
vectors. A concrete continuity instance uses the nonconstant linear planar
connection.

The targeted build passed 8,278 jobs. After root imports and the concrete
continuity example were added, the full cached isolated build passed
**8,941 jobs** and all six linters, with zero errors in 18,066 declarations
plus 20,007 generated ones. Fresh replay of both new modules returned exit 0.
The [source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/smoothness/validation.json)
records signed source commit `32dd8348214bfcebea9c87e974728d66ea812376`, input
and artifact hashes, and raw logs. Main integration is pending. Scoped replay
does not establish completed dependency-wide replay or a fresh public checkout.

The elaboration failures exposed a real distinction in Lean's interfaces:
the product manifold chart and the normed product's identity chart agree via
explicit theorems, rather than every occurrence being definitionally identical.
Making those conversions explicit resolved the proof without changing its
statement. Analytic regularity of the existing frame supplies the required
smooth regularity by monotonicity of the differentiability order.

The assembled interval lift still needs a manifold derivative theorem,
including careful treatment of interval endpoints. A singleton interval
does not have unique within-derivatives, so a future identification with
`mfderivWithin` must expose a nondegenerate-window premise or handle that
case separately. The present construction is a concrete planar product
model; it does not install a smooth atlas on an arbitrary principal bundle.
Legacy migration remains a separately reviewed change.
