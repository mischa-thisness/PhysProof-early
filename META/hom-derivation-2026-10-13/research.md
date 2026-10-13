# HOM derivation model and source boundary

Checked 2026-10-13 against primary author/publisher sources:

- Agata M. Brańczyk, *Hong-Ou-Mandel Interference*, arXiv:1711.00080,
  https://arxiv.org/html/1711.00080, sections 2–3. Equations 2a–2b specify
  the real beam-splitter matrix used here: transmission coefficient t,
  reflection coefficient r, and a minus sign on the second diagonal entry.
  Section 3 distinguishes identical polarizations from orthogonal polarizations;
  the balanced endpoint probabilities are zero and one-half respectively.
- C. K. Hong, Z. Y. Ou and L. Mandel, *Measurement of subpicosecond time
  intervals between two photons by interference*, Physical Review Letters 59,
  2044 (1987), https://doi.org/10.1103/PhysRevLett.59.2044. The publisher
  endpoint resolves. No new numerical observation is transcribed in this task.

The Lean construction uses ordered two-particle coordinates for the tensor
product of two finite spatial mode spaces and imposes bosonic exchange symmetry.
It proves the matrix and tensor action unitary under t²+r²=1, computes the output
of the normalized symmetric one-photon-per-port input, and sums the two mutually
exclusive ordered coincidence outcomes. Internal H/V labels are then included
in a normalized symmetric state with arbitrary complex polarization amplitudes;
the detector sums over those orthogonal internal labels. At balanced splitting,
the visibility relative to the derived nonzero distinguishable baseline is the
squared H overlap.

Every visibility in [0,1] has a constructed normalized input witness. This is
explicit model flexibility, not a fitted prediction or authentication of either
stored experimental visibility. No observation values, uncertainties, citations,
comparison bands or existing theorem types change. The modern on-chip record's
prior citation defect remains. The source's universal classical-field ceiling
is not established by this quantum calculation; the existing phase-average
calculation remains an attaining classical-model calculation. Continuous spectra,
time-delay dip profiles, loss, detector response, arbitrary mixed inputs and a
full Fock-space construction remain outside this finite model.
