# Approved finite-volume decay scope

This unit combines the existing actual covariance comparison and union-mark
connection tail. The cutoff is `SeparatedAt S T m` in the actual extended
plaquette-graph distance, and the geometric theorem requires disjoint supports.
No physical-distance comparison, positive cross-covariance, thermodynamic limit,
continuum result, or mass gap is part of the claim.

For q = activationBound (2 beta), r = degreeBound d * q, the complete generic
factor is 2 MF MG |touching S| q r^m / (1-r). In dimension four and |S| <= K,
incidence gives the rank- and volume-independent factor 12 K q / (1-20q).
For 0 < beta < 1/80, the rate -log(20q) is positive and its exponential equals
the geometric factor. The fixed interval 0 <= beta <= 1/160 gives q <= 1/40,
r <= 1/2, prefactor <= 3K/5 and rate log(2); the zero-coupling proof explicitly
uses the existing zero-covariance control and never assigns meaning to log(0)
as a positive rate.

Concrete controls use WilsonTorusGauge.originObservable/displacedObservable at
N=2,d=2,L=4, with their entire actual four-link plaquette supports. These supports
are disjoint, their touching sets are disjoint, and each touching set has five
plaquettes. Hence m=1 is a genuine separation witness. With beta=1/160 and q<=1/40,
the actual connection bound is 1/72 and covariance bound is 1/36. These are
upper bounds and make no nonzero cross-covariance claim.

Initial source preparation and atomic claim are explicitly unassigned. Both
session variables remain unset, LAKE_NO_EMIT=1, and cache/compiler hold remains
in place until the parent releases the shared slot.
