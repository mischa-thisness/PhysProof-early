# Moving frames over real normed bases — 2026-10-09

`NormedBaseFrame.lean` constructs smooth gauge transformations of open-domain
connections on any real normed base. The continuous-linear transformed form
includes the actual Fréchet derivative of the frame. Differentiating the
unitary identity proves its skew symmetry; its smoothness is proved as a map
into the normed space of continuous-linear maps.

For quaternion fibres, the total coordinate change is an actual manifold
diffeomorphism. Its differential has both the base and fibre contributions,
and the connection form is covariant under its genuine tangent map. The
corresponding product rule preserves interval solutions, which gives
covariance of the manifold horizontal curve condition.

The concrete moving frame depends on the first coordinate of a four-dimensional
base. Its derivative at the origin in that direction is the nonzero quaternion
`i`; the manifold tangent calculation gives the same result. The transformed
proper-domain connection supports the earlier four-coordinate path from every
initial sphere point.

Source commit `964b5cafda64b9181cee770885f0c193494e7f7b` passed the targeted
8,284-job build, thirteen pure-kernel guards, the full 8,947-job cached isolated
build and fresh one-module replay. Six linters find zero errors in 18,205
declarations plus 20,122 generated declarations. The
[source-bound receipt](../META/normed-base-transport-2026-10-09/frame/validation.json)
retains hashes and compressed logs. Main integration is pending.

These frames are globally smooth functions on the normed base. General local
transition functions, arbitrary manifold atlases and legacy migration are
separate work. No existing statement or admission is changed.
