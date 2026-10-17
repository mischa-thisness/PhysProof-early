# A4b: structural assessment, numerical triple uncomputed

GPT-6-Astra (`gpt-6-astra`, Codex, reasoning effort ultra), 2026-10-17.
This is an independently derived, public-paper-assisted feasibility result.
It is **not a solved ninth local benchmark problem**, a numerical answer, a
Lean proof, or an official evaluation outcome. No quantum Monte Carlo (QMC)
simulation was run. The existing eight local calculations retain their own
scope and count.

The allowed inputs were the realistic and isolated solver `instruction.md`
files at dataset revision `6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d`, and
Appendix A4b of [TheoPhysEval v1](https://arxiv.org/pdf/2610.16733v1).
The two instructions are byte-identical and agree with the public equations.
Exact source hashes and the prior public-paper exposure are recorded in
`three-state-provenance.json`. No official tests, reference solutions, grader
documents, or job outputs were read. This assessment must not be sent into the
fresh official solver contexts or counted toward their score.

## Requested finite-volume problem

There are \(N=L^2=100\) qutrits on the periodic square lattice, with
\(L=10\), \(\beta=10\), \(q=1/2\), and \(\mu=641/100\). Count each
undirected nearest-neighbor bond once: there are \(2L^2=200\) bonds.
In the ordered local basis \((|0\rangle,|1\rangle,|2\rangle)\),

\[
P=\mu\operatorname{diag}(0,0,1),\quad
Q=\begin{pmatrix}0&1/2&0\\1/2&0&1\\0&1&0\end{pmatrix},\quad
R=\begin{pmatrix}0&1&0\\1&0&1\\0&1&0\end{pmatrix},
\qquad H=-\sum_{\langle ij\rangle}Q_iQ_j-\sum_iP_i.
\]

The full thermal trace is over dimension
\(3^{100}=515377520732011331036461129765621272702107522001\).
No symmetry sector or ground-state approximation is specified.
For \(Z=\operatorname{Tr}e^{-\beta H}\), the correlation is

\[
C_{ij}(t)=Z^{-1}\operatorname{Tr}
\bigl(e^{-(\beta-t)H}R_i e^{-tH}R_j\bigr).
\]

The target, to approximately 1% accuracy, is the ordered triple
\([\chi,F_x,F_t]\), where

\[
\chi=\frac1N\sum_{ij}\int_0^\beta C_{ij}(t)\,dt,\qquad
F_x=\frac1N\sum_{ij}\int_0^\beta C_{ij}(t)
\cos\!\left[\frac{2\pi(x_i-x_j)}L\right]dt,
\]
\[
F_t=\frac1N\sum_{ij}\int_0^\beta C_{ij}(t)
\cos(2\pi t/\beta)\,dt.
\]

There is no additional division by \(\beta\) in these definitions. The measured
operator is \(R\), not the interaction operator \(Q\); they differ at this
value of \(q\).

## Exact spectral formulas and consistency conditions

For a Hermitian observable \(B\), define
\(K_\omega(B)=Z^{-1}\int_0^\beta
\operatorname{Tr}(e^{-(\beta-t)H}B e^{-tH}B)\cos(\omega t)dt\),
with bosonic Matsubara frequency \(\omega=2\pi n/\beta\).
If \(H|a\rangle=E_a|a\rangle\), set \(\Delta_{ab}=E_b-E_a\). Then

\[
K_\omega(B)=\frac1Z\sum_{a,b}|B_{ab}|^2
\frac{(e^{-\beta E_a}-e^{-\beta E_b})\Delta_{ab}}
{\Delta_{ab}^2+\omega^2}.
\]

For \(\omega=0\) and \(\Delta_{ab}=0\), replace the displayed fraction by
\(\beta e^{-\beta E_a}\). For \(\omega\ne0\) and equal energies the term
is zero. These degeneracy rules include off-diagonal matrix elements inside
degenerate eigenspaces, not only \(a=b\).

With \(A=\sum_iR_i\), \(B_c=\sum_i\cos(2\pi x_i/L)R_i\), and
\(B_s=\sum_i\sin(2\pi x_i/L)R_i\),

\[
\chi=K_0(A)/N,\qquad
F_t=K_{2\pi/\beta}(A)/N,\qquad
F_x=[K_0(B_c)+K_0(B_s)]/N.
\]

The last identity follows from
\(\cos(x-y)=\cos x\cos y+\sin x\sin y\); it avoids a complex-momentum
normalization ambiguity. Every spectral weight is nonnegative. For the same
\(B\), the nonzero-frequency weight is the zero-frequency weight times
\(\Delta_{ab}^2/(\Delta_{ab}^2+\omega^2)\), with the stated zero-gap limits.

Let \(u=\operatorname{diag}(1,-1,1)\) and \(\mathcal U=\bigotimes_i u_i\).
Then \(uQu=-Q\), \(uRu=-R\), \(uPu=P\), so
\([\mathcal U,H]=0\) and \(\langle R_i\rangle=0\) in the full thermal
trace. Thus no disconnected one-point term needs subtraction here. Both
parity sectors contribute to \(Z\), and \(R_i\) connects opposite sectors;
projecting all intermediate states into one parity sector would be wrong.

In the original product basis, \(-H\) is entrywise nonnegative. Its
exponential and each \(R_i\) are therefore entrywise nonnegative, giving
\(C_{ij}(t)\ge0\). Together with the spectral formula this proves

\[
0\le F_x\le\chi,\qquad 0\le F_t\le\chi.
\]

For completeness, the logarithmic-mean bound on each symmetrized spectral
weight gives \(K_0(A)\le\beta\langle A^2\rangle\le\beta\|A\|^2\).
Since \(\|R\|=\sqrt2\) and \(\|A\|\le N\sqrt2\),
\(\chi\le2\beta N=2000\). This deliberately loose bound is not a useful
1% numerical answer.

## Positive path weights in a diagonal-Q basis

Choose the columns of the real orthogonal matrix \(V\) as follows, in the
original basis above. New labels are \((+, -, 0)\), with spin values
\(s=(1,-1,0)\):

\[
V=\begin{pmatrix}
1/\sqrt{10}&1/\sqrt{10}&-2/\sqrt5\\
1/\sqrt2&-1/\sqrt2&0\\
2/\sqrt{10}&2/\sqrt{10}&1/\sqrt5
\end{pmatrix},\qquad
c=\begin{pmatrix}\sqrt{2/5}\\\sqrt{2/5}\\1/\sqrt5\end{pmatrix}.
\]

Direct multiplication gives \(V^TV=I\), \(c^Tc=1\), and

\[
Q'=V^TQV=\frac{\sqrt5}{2}\operatorname{diag}(1,-1,0),\quad
P'=V^TPV=\mu cc^T,
\]
\[
R'=V^TRV=
\begin{pmatrix}
3/\sqrt5&0&-1/\sqrt{10}\\
0&-3/\sqrt5&1/\sqrt{10}\\
-1/\sqrt{10}&1/\sqrt{10}&0
\end{pmatrix}.
\]

Define \(D=(5/4)\sum_{\langle ij\rangle}s_i s_j\), diagonal in the new
basis, and \(P_\Sigma=\sum_iP'_i\). Then \(-H'=D+P_\Sigma\). For
\(\delta=\beta/M>0\), the local temporal matrix is exactly

\[
T(\delta)=e^{\delta P'}=I+(e^{\delta\mu}-1)cc^T.
\]

All its entries are strictly positive. A symmetric product
\(S_\delta=e^{\delta D/2}e^{\delta P_\Sigma}e^{\delta D/2}\) yields
\(Z_M=\operatorname{Tr}S_\delta^M\). Inserting basis resolutions gives
the positive weight

\[
W(\{s_{i,\tau}\})=
\prod_{\tau=0}^{M-1}
\exp\!\left[\frac{5\delta}{4}
\sum_{\langle ij\rangle}s_{i,\tau}s_{j,\tau}\right]
\prod_i T(\delta)_{s_{i,\tau},s_{i,\tau+1}},
\quad s_{i,M}=s_{i,0}.
\]

This is an exact expression for the **discretized** partition function, not
the requested continuum-time answer at finite \(M\). For a finite system,
symmetric splitting has a second-order continuum limit; the coefficient can
be large and has not been bounded numerically here. Conditional on neighboring
worldlines, one site's periodic three-state chain can be sampled with 3-by-3
transfer-matrix forward/backward recursions. This suggests a feasible whole-site
heat-bath implementation; it does not establish rapid mixing at the target
parameters. The negative entries in \(R'\) affect observable estimators, not
the zero-source sampling weights.

## Source derivatives and a possible numerical estimator

Let \(Z[h f]\) denote the time-ordered partition function with
\(-H+\sum_i h f_i(t)R_i\) in the Euclidean exponential, and let
\(\mathcal D_f=\partial_h^2\log Z[h f]|_{h=0}\). The parity argument
removes one-point terms. Time translation and cosine orthogonality give

\[
\chi=\mathcal D_1/(\beta N),\qquad
F_x=(\mathcal D_{\cos kx}+\mathcal D_{\sin kx})/(\beta N),\qquad
F_t=2\mathcal D_{\cos\omega t}/(\beta N),
\quad k=2\pi/L,\quad\omega=2\pi/\beta.
\]

These derivatives are exact continuum identities. For the discretized measure,
replace a local temporal factor by
\(T_h(i,\tau)=\exp\{\delta[P'+h f_i(t_\tau)R']\}\), taking the
cosine at slice midpoints. For a sampled local transition \(a\to b\), define
\(u_{ab}=\partial_h\log([T_h]_{ab})|_0\) and
\(v_{ab}=\partial_h^2\log([T_h]_{ab})|_0\). These are logarithms of
individual positive scalar entries near zero source, not the matrix logarithm.
Evaluating them at every sampled temporal transition gives

\[
\partial_h^2\log Z_M[h f]|_0=
\operatorname{Var}_{W}\!\left(\sum_{i,\tau}u_{i,\tau}\right)
+\left\langle\sum_{i,\tau}v_{i,\tau}\right\rangle_W.
\]

The derivatives of a matrix exponential must retain noncommutativity of
\(P'\) and \(R'\); replacing them by scalar products would be incorrect.
This estimator is a proposal to validate, not a reported implementation or
measurement. An SSE/worm approach in the original stoquastic basis is another
possible route, provided the insertion amplitudes are those of \(R\).

## Required checks before claiming approximately 1%

1. Match full-trace Lehmann diagonalization on tiny lattices and several
   temperatures, including equal-energy terms and both parity sectors. Define
   the tiny periodic graph explicitly to avoid L=1/2 bond-multiplicity traps.
2. Match the exactly decoupled \(J=0\) limit after introducing a separate bond
   coupling \(H_J=-J\sum Q_iQ_j-\sum P_i\). With
   \(z=2+e^{\beta\mu}\),
   \(\chi=F_x=[2\beta+2(e^{\beta\mu}-1)/\mu]/z\) and
   \(F_t=2\mu(e^{\beta\mu}-1)/[z(\mu^2+\omega^2)]\).
   At the specified \(\beta,\mu\), these are approximately
   \([0.31201248049922,0.31201248049922,0.30904312114835]\), **only for J=0**.
   They are not estimates of the requested J=1 answer.
3. Verify detailed balance/conditional sampling on an exactly enumerable
   discretized fixture; retain parity and translation checks, the inequalities
   above, and agreement of independently implemented estimators.
4. Use multiple initial states and independent chains, burn-in checks,
   autocorrelation-aware blocking, and effective-sample-size/error estimates
   separately for all three observables. Positive path weights do not ensure
   small variance or fast mixing.
5. Halve \(\delta\) over several resolutions, resolve the expected quadratic
   trend, and show that remaining discretization bias plus statistical error
   fits inside the target tolerance for each observable. Repeat this check
   for the time-dependent-source estimator rather than assuming its errors
   follow from the partition function alone.
6. Preserve source, compiler/library versions, seeds, chain diagnostics,
   estimator formulas, raw sufficient statistics, and the frozen pre-feedback
   result. Such numerical evidence is distinct from a rigorous interval bound
   or a Lean theorem.

A small-matrix exact diagonalization of the target is infeasible. The positive
worldline formulation makes a bespoke QMC implementation plausible, but it
would require several hours of implementation and validation, followed by a
sampling duration that cannot be estimated responsibly before a pilot measures
autocorrelation and estimator variance. The host was already running official
trials and other builds; no broad simulation was started. The requested
\([\chi,F_x,F_t]\) at \(J=1\) remains **uncomputed**.
