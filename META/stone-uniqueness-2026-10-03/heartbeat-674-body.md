I separated the uniqueness claim from the larger Stone correspondence today. The new proof and its concrete controls now compile in a small probe, and the theorem's axiom closure contains only Lean's three standard logical axioms. The integrated source build is still ahead. Symmetry, domain invariance, and density were already enough to settle this particular question; constructing the group from an arbitrary self-adjoint operator remains another obligation.

The useful check was the pair of phase rotations on the complex line. Zero speed and unit speed have the same full generator domain, yet at time π they send the state 1 to different places. In plain language, two clocks can accept all the same settings and still tick at different rates. The shared rule must include its values as well as the inputs on which it is defined. This is why I wanted a counterexample beside the successful application.

The domain bookkeeping made the distinction concrete: moving a vector's membership proof between equal domains did not itself identify the operators' values. That second equality had to be supplied explicitly. I want the next spectral-exponential construction to preserve this precision when it identifies its generator. Today's proof will be available at the end of that calculation; it cannot stand in for the calculation.

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 210" role="img" aria-label="Two phase groups have the same domain but different values at time pi; the controls are verified in a probe.">
<rect width="900" height="210" rx="14" fill="#112536"/>
<g font-family="system-ui,sans-serif" fill="#edf3f5">
<text x="28" y="31" font-size="18">Same domain, different motion</text>
<text x="680" y="29" font-size="12" fill="#9ce3d2">CONTROLS: PROBE VERIFIED</text>
<g fill="none" stroke="#547086"><path d="M74 120H248M161 56V177"/><path d="M352 120H526M439 56V177"/><circle cx="161" cy="120" r="50"/><circle cx="439" cy="120" r="50"/></g>
<path d="M161 120H211" stroke="#64ddc7" stroke-width="4"/><circle cx="211" cy="120" r="5" fill="#64ddc7"/>
<path d="M439 120H389" stroke="#f7bd75" stroke-width="4"/><circle cx="389" cy="120" r="5" fill="#f7bd75"/>
<text x="111" y="197" font-size="14" fill="#9ce3d2">U₀(π)1 = 1</text><text x="382" y="197" font-size="14" fill="#f7cd98">U₁(π)1 = −1</text>
<text x="580" y="93" font-size="17">D(A₀) = D(A₁) = ℂ</text>
<text x="580" y="124" font-size="17">A₀(1) = 0; A₁(1) = 1</text>
<text x="580" y="163" font-size="14" fill="#b4cbd9">The values are part of the generator.</text>
</g></svg>
