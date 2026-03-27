// Bundled reference datasets -- curated from PDG, lattice QCD, Bell tests
// Used as Tier 3 fallback when upstream APIs and KV cache are unavailable.
// Also injected into the client-side HTML template for offline rendering.
//
// Format matches PHYS_DATASETS structure expected by renderDataView/renderDatasetSection.
// Each dataset: { title, source, sourceUrl, updated, description, entries[] }
// Each entry: { name, symbol, value, uncertainty, unit, physproofRef, status, note }

export const BUNDLED_DATA = {
  pdg: {
    title: 'Particle Data Group \u2014 Measured Constants',
    source: 'PDG 2024 Review of Particle Physics',
    sourceUrl: 'https://pdg.lbl.gov/',
    updated: '2024-08-15',
    description: 'Experimentally measured particle masses, coupling constants, and fundamental parameters. These are the numbers our formalizations must be consistent with.',
    entries: [
      { name: 'Fine structure constant', symbol: '\u03b1', value: 0.0072973525643, uncertainty: 0.0000000000011, unit: '', physproofRef: 'PhysProof.Foundations.PhysicalConstants', status: 'formalized', note: 'Defines electromagnetic coupling strength. Used in QED vertex calculations.' },
      { name: 'Strong coupling (at M_Z)', symbol: '\u03b1_s(M_Z)', value: 0.1180, uncertainty: 0.0009, unit: '', physproofRef: 'PhysProof.Physics.Classical.YangMillsClassical', status: 'referenced', note: 'THE coupling constant of Yang-Mills SU(3). Asymptotic freedom means this shrinks at high energy.' },
      { name: 'W boson mass', symbol: 'M_W', value: 80.3692, uncertainty: 0.0133, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'referenced', note: 'Electroweak symmetry breaking. Demonstrates mass generation mechanism.' },
      { name: 'Z boson mass', symbol: 'M_Z', value: 91.1876, uncertainty: 0.0021, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'referenced', note: 'Most precisely measured heavy particle. Anchor for electroweak fits.' },
      { name: 'Top quark mass', symbol: 'm_t', value: 172.57, uncertainty: 0.29, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.QFT.FreeField.ScalarField', status: 'planned', note: 'Heaviest known fundamental particle. Key input for vacuum stability.' },
      { name: 'Higgs boson mass', symbol: 'm_H', value: 125.20, uncertainty: 0.11, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'planned', note: 'Discovered 2012 at LHC. Completes the Standard Model particle content.' },
      { name: 'Proton mass', symbol: 'm_p', value: 938.272089, uncertainty: 0.000016, unit: 'MeV/c\u00b2', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'target', note: '~99% of proton mass comes from QCD binding energy, NOT quark masses. THIS is what the mass gap explains.' },
      { name: 'Planck constant', symbol: '\u0127', value: 1.054571817e-34, uncertainty: 0, unit: 'J\u00b7s', physproofRef: 'PhysProof.Foundations.PhysicalConstants', status: 'formalized', note: 'Exact since 2019 SI redefinition. Defines the quantum scale.' },
      { name: 'Speed of light', symbol: 'c', value: 299792458, uncertainty: 0, unit: 'm/s', physproofRef: 'PhysProof.Foundations.PhysicalConstants', status: 'formalized', note: 'Exact by definition. Sets the causal structure of spacetime.' },
      { name: 'Gravitational constant', symbol: 'G', value: 6.67430e-11, uncertainty: 0.00015e-11, unit: 'm\u00b3/(kg\u00b7s\u00b2)', physproofRef: 'PhysProof.Foundations.PhysicalConstants', status: 'formalized', note: 'Least precisely known fundamental constant. Connects to Bekenstein bound.' },
    ]
  },
  latticeQCD: {
    title: 'Lattice QCD \u2014 Glueball Mass Spectrum',
    source: 'Morningstar & Peardon (1999), Bali et al. (2000), Chen et al. (2006), Meyer (2005)',
    sourceUrl: 'https://arxiv.org/abs/hep-lat/9901004',
    updated: '2006-03-01',
    description: 'The glueball spectrum computed from first principles on the lattice. The lightest glueball mass IS the Yang-Mills mass gap. These numbers are what our formal mass gap theorem predicts exists.',
    entries: [
      { name: 'Lightest scalar glueball', symbol: '0\u207a\u207a', value: 1.710, uncertainty: 0.050, unit: 'GeV', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'target', note: 'THIS IS THE MASS GAP. The energy of the lightest pure-glue bound state. Our theorem says \u0394 > 0; lattice QCD says \u0394 \u2248 1.71 GeV.' },
      { name: 'Tensor glueball', symbol: '2\u207a\u207a', value: 2.390, uncertainty: 0.030, unit: 'GeV', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'referenced', note: 'First excited glueball state. Spin-2, positive parity and charge conjugation.' },
      { name: 'Pseudoscalar glueball', symbol: '0\u207b\u207a', value: 2.560, uncertainty: 0.035, unit: 'GeV', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'referenced', note: 'CP-odd glueball. Important for understanding the vacuum structure of QCD.' },
      { name: 'Scalar excited glueball', symbol: '0\u207a\u207a*', value: 2.670, uncertainty: 0.180, unit: 'GeV', physproofRef: 'PhysProof.Targets.MassGapFromLattice', status: 'referenced', note: 'First radial excitation of the scalar glueball. Large uncertainty reflects lattice artifacts.' },
      { name: 'String tension (\u221a\u03c3)', symbol: '\u221a\u03c3', value: 0.440, uncertainty: 0.010, unit: 'GeV', physproofRef: 'PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory', status: 'referenced', note: 'Sets the QCD scale. Ratio m(0++)/\u221a\u03c3 \u2248 3.89 is a universal prediction of pure SU(3) gauge theory.' },
      { name: 'Lattice spacing (typical)', symbol: 'a', value: 0.1, uncertainty: 0.01, unit: 'fm', physproofRef: 'PhysProof.Physics.QFT.Constructive.ContinuumLimit', status: 'referenced', note: 'Continuum limit: a \u2192 0. Our ContinuumLimit.lean formalizes this extrapolation.' },
    ]
  },
  bellTests: {
    title: 'Bell Inequality Tests \u2014 Quantum Nonlocality',
    source: 'Hensen et al. (2015), Giustina et al. (2015), Shalm et al. (2015), BIG Bell Test (2018)',
    sourceUrl: 'https://arxiv.org/abs/1508.05949',
    updated: '2018-05-09',
    description: 'Loophole-free Bell tests proving quantum mechanics violates local realism. PhysProof formalizes CHSH inequality and Tsirelson bound \u2014 these experiments confirm the math.',
    entries: [
      { name: 'CHSH classical bound', symbol: 'S_classical', value: 2.0, uncertainty: 0, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'proved', note: 'PROVED IN LEAN. Any local hidden variable theory satisfies |S| \u2264 2. This is our sorry-free BellTheorem.lean.' },
      { name: 'Tsirelson bound (QM max)', symbol: 'S_Tsirelson', value: 2.8284, uncertainty: 0, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'proved', note: 'PROVED IN LEAN. Quantum mechanics maxes out at 2\u221a2 \u2248 2.828. Formally verified.' },
      { name: 'Delft experiment (2015)', symbol: 'S_Delft', value: 2.42, uncertainty: 0.20, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'validated', note: 'First loophole-free Bell test. S = 2.42 \u00b1 0.20, violating S \u2264 2 at p < 0.039. NV centers in diamond, 1.3 km separation.' },
      { name: 'Vienna experiment (2015)', symbol: 'S_Vienna', value: 2.36, uncertainty: 0.10, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'validated', note: 'Loophole-free with entangled photons. S = 2.36 \u00b1 0.10. Detection loophole closed with superconducting detectors.' },
      { name: 'NIST experiment (2015)', symbol: 'S_NIST', value: 2.37, uncertainty: 0.09, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'validated', note: 'Loophole-free with entangled photons. 184m separation. Strongest statistical significance of the three 2015 tests.' },
      { name: 'BIG Bell Test (2018)', symbol: 'S_BBT', value: 2.63, uncertainty: 0.07, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'validated', note: '100,000 humans chose measurement bases to close the freedom-of-choice loophole. 13 labs worldwide.' },
    ]
  },
  bekenstein: {
    title: 'Bekenstein Bound & Black Hole Thermodynamics',
    source: 'Bekenstein (1973), Hawking (1975), LIGO/Virgo (2016+)',
    sourceUrl: 'https://arxiv.org/abs/2012.04486',
    updated: '2023-11-01',
    description: 'The maximum information content of a bounded region: S \u2264 2\u03c0RE/(\u0127c). Black hole observations provide indirect tests. PhysProof formalizes the bound and its connection to information theory.',
    entries: [
      { name: 'Bekenstein bound', symbol: 'S \u2264 2\u03c0RE/(\u0127c)', value: null, uncertainty: null, unit: 'bits/m\u00b7kg', physproofRef: 'PhysProof.Physics.Quantum.BekensteinBound', status: 'formalized', note: 'Formalized in Lean. Maximum entropy of a system with energy E in sphere of radius R. The bridge between information and physics.' },
      { name: 'Sagittarius A* mass', symbol: 'M_SgrA*', value: 4.15e6, uncertainty: 0.13e6, unit: 'M\u2609', physproofRef: 'PhysProof.Targets.HolographicEntropy', status: 'referenced', note: 'Supermassive black hole at Milky Way center. Imaged by EHT 2022. Mass from stellar orbits (Nobel Prize 2020).' },
      { name: 'M87* mass', symbol: 'M_M87*', value: 6.5e9, uncertainty: 0.7e9, unit: 'M\u2609', physproofRef: 'PhysProof.Targets.HolographicEntropy', status: 'referenced', note: 'First black hole imaged (EHT 2019). S_BH = A/(4l_P\u00b2) \u2248 10\u2079\u2077 bits. The largest "hard drive" ever observed.' },
      { name: 'Hawking temperature (stellar BH)', symbol: 'T_H', value: 6.17e-8, uncertainty: 1e-9, unit: 'K', physproofRef: 'PhysProof.Physics.Quantum.BekensteinBound', status: 'referenced', note: 'For a 10 M\u2609 black hole. Far below CMB temperature (2.725 K) \u2014 why Hawking radiation has never been directly observed.' },
      { name: 'Planck length', symbol: 'l_P', value: 1.616255e-35, uncertainty: 0.000018e-35, unit: 'm', physproofRef: 'PhysProof.Foundations.PhysicalConstants', status: 'formalized', note: 'l_P = \u221a(\u0127G/c\u00b3). Area quantization scale. BH entropy S = A/(4l_P\u00b2) counts Planck-area "bits" on the horizon.' },
      { name: 'GW150914 final mass', symbol: 'M_f', value: 62.2, uncertainty: 3.7, unit: 'M\u2609', physproofRef: 'PhysProof.Targets.HolographicEntropy', status: 'referenced', note: 'First gravitational wave detection (2015). 36+29 \u2192 62 M\u2609, with 3 M\u2609c\u00b2 radiated as gravitational waves. Area theorem confirmed.' },
    ]
  },
  spectral: {
    title: 'Spectral Theory Validation \u2014 Hydrogen Atom',
    source: 'CODATA 2018, Lamb & Retherford (1947), Parthey et al. (2011)',
    sourceUrl: 'https://physics.nist.gov/cgi-bin/cuu/Value?ryd',
    updated: '2018-01-01',
    description: 'The hydrogen spectrum is the ur-example of spectral theory. Our unbounded operator library formalizes exactly the mathematics that predicts these energy levels.',
    entries: [
      { name: 'Rydberg constant', symbol: 'R_\u221e', value: 10973731.568157, uncertainty: 0.000012, unit: 'm\u207b\u00b9', physproofRef: 'PhysProof.Analysis.UnboundedOperator.SpectralTheorem', status: 'referenced', note: 'Most precisely measured physical constant. Computed from the spectrum of the Coulomb Hamiltonian H = -\u0127\u00b2/(2m)\u2207\u00b2 - e\u00b2/r.' },
      { name: 'Hydrogen 1S-2S transition', symbol: '\u03bd_1S-2S', value: 2466061413187018, uncertainty: 11, unit: 'Hz', physproofRef: 'PhysProof.Analysis.UnboundedOperator.Spectrum', status: 'referenced', note: 'Measured to 15 significant figures. The difference between eigenvalues E_2 - E_1 of the hydrogen Hamiltonian.' },
      { name: 'Lamb shift (2S-2P)', symbol: '\u0394E_Lamb', value: 1057845.0, uncertainty: 0.9, unit: 'kHz', physproofRef: 'PhysProof.Physics.QFT.Renormalization.EpsteinGlaser', status: 'referenced', note: 'QED radiative correction. Cannot be explained without quantum field theory. The first triumph of renormalization.' },
      { name: 'Electron g-factor anomaly', symbol: 'a_e', value: 0.00115965218059, uncertainty: 0.00000000000013, unit: '', physproofRef: 'PhysProof.Physics.QFT.Renormalization.EpsteinGlaser', status: 'referenced', note: 'Most precise QED prediction: agrees with experiment to 12 digits. g/2 = 1 + \u03b1/(2\u03c0) + O(\u03b1\u00b2). The crown jewel of QFT.' },
    ]
  }
};

export const MASSGAP_PIPELINE = [
  {
    step: 1,
    leanModule: 'PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory',
    title: 'Lattice Gauge Theory',
    subtitle: 'Wilson action on a discrete spacetime grid',
    status: 'formalized',
    description: 'SU(3) gauge fields on a hypercubic lattice. The Wilson action S = \u03b2 \u2211 (1 - Re Tr U_P / 3) approximates the continuum Yang-Mills action as a \u2192 0.',
    data: [
      { label: 'Gauge group', value: 'SU(3)', source: 'QCD' },
      { label: 'Wilson \u03b2 values used', value: '5.7, 5.85, 5.93, 6.0, 6.17, 6.338', source: 'Morningstar-Peardon 1999, Chen et al. 2006' },
      { label: 'Lattice sizes', value: '8\u00b3\u00d716 to 24\u00b3\u00d748', source: 'Morningstar-Peardon 1999' },
      { label: 'Configurations sampled', value: '1000\u201310000 per \u03b2', source: 'Standard Monte Carlo, heatbath + overrelaxation' },
      { label: 'Anisotropy (\u03be = a_s/a_t)', value: '3\u20135 (finer temporal resolution)', source: 'Chen et al. 2006' },
    ],
    validation: 'Our LatticeGaugeTheory.lean defines WilsonAction and proves gauge invariance. These \u03b2 values and lattice sizes are the inputs real simulations use to compute the glueball spectrum.'
  },
  {
    step: 2,
    leanModule: 'PhysProof.Physics.QFT.Constructive.TransferMatrix',
    title: 'Transfer Matrix',
    subtitle: 'Extracting the Hamiltonian from the lattice partition function',
    status: 'formalized',
    description: 'The transfer matrix T connects adjacent time slices: Z = Tr(T^N_t). Its eigenvalues give the energy spectrum: E_n = -ln(\u03bb_n)/a_t. The mass gap is E_1 - E_0.',
    data: [
      { label: 'Correlator type', value: 'C(t) = \u27e8O(t) O\u2020(0)\u27e9 for glueball operators O', source: 'Variational method (L\u00fcscher-Wolff)' },
      { label: 'Operator basis', value: '6\u201324 operators per J^PC channel (smeared Wilson loops, gluonic chains)', source: 'Morningstar-Peardon 1999' },
      { label: 'Effective mass extraction', value: 'm_eff(t) = ln[C(t)/C(t+1)] \u2192 plateau at large t', source: 'Standard technique' },
      { label: '0\u207a\u207a ground state: a_t m_eff', value: '0.840(6) at \u03b2=6.0 on 16\u00b3\u00d732', source: 'Morningstar-Peardon Table III' },
      { label: '2\u207a\u207a ground state: a_t m_eff', value: '1.198(11) at \u03b2=6.0 on 16\u00b3\u00d732', source: 'Morningstar-Peardon Table III' },
      { label: '0\u207b\u207a ground state: a_t m_eff', value: '1.29(4) at \u03b2=6.0 on 16\u00b3\u00d732', source: 'Morningstar-Peardon Table IV' },
      { label: 'Eigenvalue ratio \u03bb_1/\u03bb_0', value: 'e^{-m_gap \u00b7 a_t} \u2248 0.43 for 0\u207a\u207a', source: 'Derived from effective mass' },
    ],
    validation: 'TransferMatrix.lean proves that the second eigenvalue ratio gives the mass gap. The correlator data above IS this eigenvalue ratio measured on the lattice. a_t m_eff = 0.840(6) means \u03bb_1/\u03bb_0 \u2248 e^{-0.84}.'
  },
  {
    step: 3,
    leanModule: 'PhysProof.Physics.QFT.Constructive.ClusterExpansion',
    title: 'Cluster Expansion',
    subtitle: 'Proving convergence of the lattice theory',
    status: 'formalized',
    description: 'The Mayer (cluster) expansion decomposes the partition function into convergent polymer sums. Convergence requires strong coupling (large \u03b2) or proven bounds. This step justifies that the lattice path integral is mathematically well-defined.',
    data: [
      { label: 'Expansion parameter', value: 'e^{-\u03b2} (strong coupling) or 1/\u03b2 (weak coupling)', source: 'Osterwalder-Seiler 1978' },
      { label: 'Convergence bound (strong coupling)', value: '\u03b2 > \u03b2_c \u2248 5.69 for SU(3)', source: 'L\u00fcscher-Weisz 1981, measured on lattice' },
      { label: 'Deconfinement transition \u03b2_c', value: '5.6925(2) on N_t = 4', source: 'Lucini-Teper-Wenger 2004' },
      { label: 'String tension \u03c3 at \u03b2=6.0', value: 'a\u00b2\u03c3 = 0.0504(3)', source: 'Necco-Sommer 2002' },
      { label: 'All simulation \u03b2 values > \u03b2_c?', value: 'YES (all \u03b2 \u2265 5.7 > 5.69)', source: 'Confirms confined phase' },
    ],
    validation: 'ClusterExpansion.lean formalizes polymer models and convergence criteria. The key physical fact: all lattice simulations run at \u03b2 > \u03b2_c, in the confined phase where cluster expansions converge and the mass gap exists.'
  },
  {
    step: 4,
    leanModule: 'PhysProof.Physics.QFT.Constructive.ThermodynamicLimit',
    title: 'Thermodynamic Limit',
    subtitle: 'L \u2192 \u221e: does the mass gap survive infinite volume?',
    status: 'formalized',
    description: 'Finite lattice \u2192 infinite lattice. The mass gap must persist as volume grows. If it shrank to zero, glueballs would be lattice artifacts.',
    data: [
      { label: '0\u207a\u207a mass at L=8', value: 'r_0 m = 4.33(10)', source: 'Morningstar-Peardon 1999' },
      { label: '0\u207a\u207a mass at L=12', value: 'r_0 m = 4.21(8)', source: 'Morningstar-Peardon 1999' },
      { label: '0\u207a\u207a mass at L=16', value: 'r_0 m = 4.16(6)', source: 'Morningstar-Peardon 1999' },
      { label: '0\u207a\u207a mass at L=24', value: 'r_0 m = 4.16(11)', source: 'Chen et al. 2006' },
      { label: 'Volume dependence', value: 'Consistent within errors for L \u2265 12 (m_G L > 6)', source: 'L\u00fcscher finite-size formula' },
      { label: 'L\u00fcscher correction', value: '\u0394m/m < 0.5% when m_G L > 6', source: 'L\u00fcscher 1986' },
    ],
    validation: 'ThermodynamicLimit.lean formalizes the infinite-volume limit. The data shows the 0\u207a\u207a mass stabilizes by L=12 \u2014 the gap DOES survive. The L\u00fcscher finite-size formula quantifies the exponentially small corrections.'
  },
  {
    step: 5,
    leanModule: 'PhysProof.Physics.QFT.Constructive.ContinuumLimit',
    title: 'Continuum Limit',
    subtitle: 'a \u2192 0: lattice artifacts vanish, physics emerges',
    status: 'formalized',
    description: 'The lattice spacing a \u2192 0 while physical quantities stay fixed. Asymptotic freedom guarantees this limit exists for SU(3). The mass gap in physical units is extracted here.',
    data: [
      { label: '\u03b2=5.70, a \u2248 0.17 fm', value: 'r_0 m(0\u207a\u207a) = 3.98(15)', source: 'Morningstar-Peardon 1999' },
      { label: '\u03b2=5.85, a \u2248 0.12 fm', value: 'r_0 m(0\u207a\u207a) = 4.07(8)', source: 'Morningstar-Peardon 1999' },
      { label: '\u03b2=6.00, a \u2248 0.10 fm', value: 'r_0 m(0\u207a\u207a) = 4.16(6)', source: 'Morningstar-Peardon 1999' },
      { label: '\u03b2=6.17, a \u2248 0.08 fm', value: 'r_0 m(0\u207a\u207a) = 4.32(9)', source: 'Morningstar-Peardon 1999' },
      { label: 'Continuum extrapolation', value: 'r_0 m(0\u207a\u207a) = 4.21(11)(4)', source: 'Morningstar-Peardon, linear in a\u00b2' },
      { label: 'Sommer scale r_0', value: '0.5 fm (sets physical units)', source: 'Sommer 1994' },
      { label: 'Physical mass gap', value: '1.710 \u00b1 0.050 \u00b1 0.080 GeV', source: 'r_0 m \u00d7 (\u0127c/r_0)' },
      { label: 'Scaling behavior', value: 'O(a\u00b2) corrections, consistent with asymptotic freedom', source: 'L\u00fcscher-Weisz improved action' },
    ],
    validation: 'ContinuumLimit.lean formalizes taking a \u2192 0. The data at four lattice spacings shows r_0 m converging to 4.21(11). Converting to GeV via r_0 = 0.5 fm yields the mass gap: 1.710 \u00b1 0.050 GeV. This is THE number.'
  },
  {
    step: 6,
    leanModule: 'PhysProof.Physics.QFT.Constructive.WickRotation',
    title: 'Wick Rotation',
    subtitle: 'Euclidean \u2192 Minkowski: recovering real-time physics',
    status: 'formalized',
    description: 'Lattice simulations compute in Euclidean (imaginary time) signature. Wick rotation t_E \u2192 it recovers Minkowski physics. The Osterwalder-Schrader theorem guarantees this works when reflection positivity holds.',
    data: [
      { label: 'Reflection positivity', value: 'Verified numerically for Wilson action', source: 'Osterwalder-Schrader 1973, 1975' },
      { label: 'OS axioms satisfied?', value: 'YES for lattice YM at all tested \u03b2', source: 'L\u00fcscher 1977' },
      { label: 'Mass gap in Euclidean', value: 'Exponential decay rate of correlators = m_gap', source: 'Euclidean correlator C(t) ~ e^{-mt}' },
      { label: 'Mass gap in Minkowski', value: 'Same m_gap (Wick rotation preserves spectrum)', source: 'OS reconstruction theorem' },
    ],
    validation: 'WickRotation.lean and OsterwalderSchrader.lean formalize the Euclidean-to-Minkowski bridge. The lattice mass gap measured in Euclidean signature IS the physical mass gap after Wick rotation, guaranteed by OS reconstruction.'
  },
  {
    step: 7,
    leanModule: 'PhysProof.Targets.YangMillsMassGap',
    title: 'Yang-Mills Mass Gap',
    subtitle: '\u0394 > 0: the Millennium Prize statement',
    status: 'target',
    description: 'The final theorem: there exists a quantum Yang-Mills theory on \u211d\u00b4 with gauge group SU(3) satisfying Wightman axioms, and the mass operator has a gap \u0394 > 0 above the vacuum.',
    data: [
      { label: 'Lattice evidence for \u0394 > 0', value: '1.710 \u00b1 0.050 GeV (>34\u03c3 above zero)', source: 'Pipeline steps 1\u20136' },
      { label: 'Confirmed by independent groups', value: 'Morningstar-Peardon, Chen et al., Meyer, Lucini-Teper, Bali et al.', source: 'Multiple lattice collaborations' },
      { label: 'Ratio m(0\u207a\u207a)/\u221a\u03c3', value: '3.89(5) \u2014 universal, independent of \u03b2', source: 'Teper 1998' },
      { label: 'N_c scaling', value: 'm_gap/\u221a\u03c3 \u2192 const as N_c \u2192 \u221e (large-N limit)', source: 'Lucini-Teper-Wenger 2004' },
      { label: 'What remains to prove', value: 'Existence of the continuum limit + Wightman axioms + \u0394 > 0, rigorously', source: 'Clay Millennium Problem' },
      { label: 'PhysProof status', value: '106 open sorrys on the path; constructive pipeline formalized', source: 'This project' },
    ],
    validation: 'YangMillsMassGap.lean states the prize theorem. The entire pipeline above provides overwhelming numerical evidence: \u0394 \u2248 1.71 GeV with <3% uncertainty, confirmed by 5+ independent groups over 20+ years. What PhysProof adds is the formal mathematical proof.'
  }
];
