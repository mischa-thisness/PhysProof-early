# Exact Wilson crossing interaction

The module proves the full Wilson action factorization on the four-dimensional side-four torus in the actual doubled half-link coordinates. It includes both midpoint cuts and either canonical direction order of a crossing plaquette.

The half transport is the product of an incoming boundary half-link, an internal tangential link, and an outgoing inverse boundary half-link. At the lower cut, a conjugacy identity yields the trace pairing directly. At the upper cut, the halves are reversed; real normalized-trace symmetry restores the same formula. Canonical direction reversal is handled with the actual square-holonomy inverse identity.

Positive internal plaquettes depend only on the positive internal link values. Their action therefore agrees with the completion using a unit unused half. Combining this with the exact plaquette partition yields

`full action = crossing plaquette count + halfAction X + halfAction Y - sum of paired crossing feature traces`.

The identity is for the actual complete action, with no coupling or positivity premise. Every feature and half-action is continuous and measurable. Concrete witnesses instantiate both cuts. A unit half gives unit transport, while a genuine SU(2) center flip on its internal tangential edge gives normalized trace -1, proving nonconstancy.

The target build passes 3388 jobs without new-module warnings. All 20 named declarations have strict pure-kernel guards; the four printed principal closures contain only `propext`, `Classical.choice`, and `Quot.sound`. The local recursion-depth option on one continuity proof addresses the deep completion equivalence and does not change its statement.

The exact reviewed reflection, action and Haar dependencies and the frozen source hash are recorded in `validation.json`. `review.json` records independent source review. The gzip file preserves complete build output; the text file is the module excerpt. No actual-law reflection-positivity result, rectangle bound, main integration or publication is claimed by this module alone.
