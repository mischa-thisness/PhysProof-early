# Authored reflection for the integrator

The empty-mark control fixes the meaning of connection: it must reduce exactly to overlap of the original link supports. Starting the cluster from activated tiles alone would drop isolated source links and miss that case. Conversely, disjoint links on one activated plaquette need a stationary plaquette path, whose support has one tile despite its zero graph length.

The one-site torus makes another hidden assumption visible: its four oriented tuple entries use only two distinct links. Defining every step through the existing link finite set lets the general bridge work without a four-distinct-links premise. A separate nonempty-mark control keeps an isolated link disconnected from the marked tile.

The proved cluster is also the least closed link set, giving the wholly-inside-or-disjoint condition needed for a subsequent swap construction. That condition supplies a combinatorial prerequisite; it does not yet establish measure invariance or covariance comparison.

Plain-language gloss: begin with every link the observable reads, then flood across each active tile touching a reached link. When this flood reaches the other support without initial overlap, erase loops from its tile route to obtain distinct active tiles. Analogy confidence: 95/100; the flood is an auxiliary construction, and the covariance theorem remains to be proved.
