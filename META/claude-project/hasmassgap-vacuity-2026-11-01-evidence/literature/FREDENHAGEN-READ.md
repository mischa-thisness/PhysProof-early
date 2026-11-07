Read from the Project Euclid scan (Commun. Math. Phys. 97, 461-463), paraphrased, my reading.
Theorem (abstract, no regions): Hilbert space; H selfadjoint with sp H in {0} union [m,inf), m > 0;
Omega the unique normalized eigenvector with eigenvalue 0; A, B bounded; [e^{iHt} A e^{-iHt}, B] = 0
for |t| <= tau, tau > 0. Then
|(O,ABO) - (O,AO)(O,BO)| <= e^{-m tau} { ||A*O|| ||BO|| ||AO|| ||B*O|| }^{1/2}.
Proof: reduce to (O,AO) = 0 with A_0 = A - (O,AO)1, ||A_0 O|| <= ||AO||, ||A_0* O|| <= ||A*O||.
z -> (O, A e^{izH} B O) analytic for Im z > 0; z -> (O, B e^{-izH} A O) analytic for Im z < 0; continuous
boundary values coincide for |Re z| <= tau; edge of the wedge gives f analytic on the twofold cut plane
G_tau = {Im z != 0 or |Re z| < tau}. z = 2 y tau / (1+y^2) maps the unit disc conformally onto G_tau.
g(y) = f(2 y tau/(1+y^2)). Jensen: log|g(0)| <= (1/2pi) int log|g(r e^{i theta})| d theta. Spectrum and
(O,AO)=0 give |g(r e^{i th})| <= e^{-m tau lambda |sin th|/(1+lambda^2 cos^2 th)} times ||A*O|| ||BO|| on the upper half
circle and ||AO|| ||B*O|| on the lower, lambda = 2r/(1-r^2). Integrating: c(r) = (2/pi) arctan(2r/(1-r^2)) -> 1.
The introduction contrasts the older JLD estimate (Araki-Hepp-Ruelle), with wedge distance and a volume-dependent
constant c(tau), and says that estimate gives no information for more complicated geometry, e.g. A in a
double cone O1 and B commuting with a larger double cone O2. Ruelle's route uses the time-commutation
interval but only gives faster-than-any-power decay; Haag-Swieca gave a smaller rate lambda m.
No statement in terms of invariant distance between arbitrary regions appears in the theorem.
