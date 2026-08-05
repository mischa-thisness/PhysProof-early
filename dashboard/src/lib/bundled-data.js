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
    description: 'The fundamental constants (\u03b1, \u0127, c, G) and particle masses that anchor our formalization of physical units and the Standard Model. These are the numbers our proofs must be consistent with.',
    entries: [
      { name: 'Fine structure constant', symbol: '\u03b1', value: 0.0072973525643, uncertainty: 0.0000000000011, unit: '', physproofRef: 'PhysProof.Foundations.PhysicalConstants', status: 'formalized', note: 'Defines electromagnetic coupling strength. Used in QED vertex calculations.' },
      { name: 'Strong coupling (at M_Z)', symbol: '\u03b1_s(M_Z)', value: 0.1180, uncertainty: 0.0009, unit: '', physproofRef: 'PhysProof.Physics.Classical.YangMillsClassical', status: 'referenced', note: 'THE coupling constant of Yang-Mills SU(3). Asymptotic freedom means this shrinks at high energy.' },
      { name: 'W boson mass', symbol: 'M_W', value: 80.3602, uncertainty: 0.0099, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.GUT.StandardModelGroup', status: 'validated', note: 'CMS 2024 precision measurement. m_W/m_Z = cos\u03b8_W tests electroweak sector. Formally encoded in WBosonTest.lean.' },
      { name: 'Z boson mass', symbol: 'M_Z', value: 91.1876, uncertainty: 0.0021, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.GUT.StandardModelGroup', status: 'validated', note: 'Most precisely measured heavy particle. Anchor for electroweak fits. Formally encoded in WBosonTest.lean.' },
      { name: 'Top quark mass', symbol: 'm_t', value: 172.57, uncertainty: 0.29, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Validation.ParticlePhysics.TopQuarkTest', status: 'validated', note: 'Heaviest known fundamental particle. Key input for vacuum stability. Formally encoded in TopQuarkTest.lean with CMS/ATLAS cross-validation.' },
      { name: 'Higgs boson mass', symbol: 'm_H', value: 125.25, uncertainty: 0.17, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.GUT.SymmetryBreaking', status: 'validated', note: 'ATLAS+CMS combined (Nature 607, 2022). Validates spontaneous symmetry breaking. Formally encoded in HiggsTest.lean.' },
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
    description: 'The glueball spectrum computed from first principles on the lattice. The lightest state at 1.71 GeV IS the mass gap our theorem predicts exists \u2014 the central target of the entire project.',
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
    description: 'Loophole-free experiments that confirm our sorry-free CHSH and Tsirelson bound proofs: four independent labs measured S > 2, violating the classical bound we formally verified.',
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
    description: 'Black hole observations and gravitational waves connected to our information-theoretic formalization \u2014 the bridge between physics and Wheeler\u2019s digital physics thesis that reality is fundamentally informational.',
    entries: [
      { name: 'Bekenstein bound', symbol: 'S \u2264 2\u03c0RE/(\u0127c)', value: null, uncertainty: null, unit: 'bits/m\u00b7kg', physproofRef: 'PhysProof.Physics.Quantum.BekensteinBound', status: 'proved', note: 'PROVED IN LEAN. BekensteinBound.lean is sorry-free. Maximum entropy of a system with energy E in sphere of radius R. The bridge between information and physics.' },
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
    description: 'The hydrogen spectrum predicted to 15 digits by the mathematics we formalize in our unbounded operator library. The most experimentally validated mathematical framework in history.',
    entries: [
      { name: 'Rydberg constant', symbol: 'R_\u221e', value: 10973731.568157, uncertainty: 0.000012, unit: 'm\u207b\u00b9', physproofRef: 'PhysProof.Analysis.UnboundedOperator.SpectralTheorem', status: 'referenced', note: 'Most precisely measured physical constant. Computed from the spectrum of the Coulomb Hamiltonian H = -\u0127\u00b2/(2m)\u2207\u00b2 - e\u00b2/r.' },
      { name: 'Hydrogen 1S-2S transition', symbol: '\u03bd_1S-2S', value: 2466061413187018, uncertainty: 11, unit: 'Hz', physproofRef: 'PhysProof.Analysis.UnboundedOperator.Spectrum', status: 'referenced', note: 'Measured to 15 significant figures. The difference between eigenvalues E_2 - E_1 of the hydrogen Hamiltonian.' },
      { name: 'Lamb shift (2S-2P)', symbol: '\u0394E_Lamb', value: 1057845.0, uncertainty: 0.9, unit: 'kHz', physproofRef: 'PhysProof.Physics.QFT.Renormalization.EpsteinGlaser', status: 'referenced', note: 'QED radiative correction. Cannot be explained without quantum field theory. The first triumph of renormalization.' },
      { name: 'Electron g-factor anomaly', symbol: 'a_e', value: 0.00115965218059, uncertainty: 0.00000000000013, unit: '', physproofRef: 'PhysProof.Physics.QFT.Renormalization.EpsteinGlaser', status: 'referenced', note: 'Most precise QED prediction: agrees with experiment to 12 digits. g/2 = 1 + \u03b1/(2\u03c0) + O(\u03b1\u00b2). The crown jewel of QFT.' },
    ]
  },
  gutUnification: {
    title: 'Grand Unified Theory \u2014 Experimental Tests',
    source: 'PDG 2024, Super-Kamiokande (2020), LEP Electroweak Working Group',
    sourceUrl: 'https://pdg.lbl.gov/2024/reviews/rpp2024-rev-guts.pdf',
    updated: '2024-08-15',
    description: 'Experimental data testing whether the three Standard Model forces unify into a single gauge group at high energy. Our GUT formalization (SU(5), Pati-Salam, Spin(10)) makes specific predictions about coupling convergence, proton decay, and anomaly cancellation.',
    entries: [
      { name: 'Inverse coupling \u03b1\u2081\u207b\u00b9 at M_Z', symbol: '\u03b1\u2081\u207b\u00b9(M_Z)', value: 59.00, uncertainty: 0.02, unit: '', physproofRef: 'PhysProof.Physics.GUT.CouplingUnification', status: 'formalized', note: 'U(1)_Y coupling in GUT normalization. RG running from M_Z to M_GUT is formalized in CouplingUnification.lean.' },
      { name: 'Inverse coupling \u03b1\u2082\u207b\u00b9 at M_Z', symbol: '\u03b1\u2082\u207b\u00b9(M_Z)', value: 29.57, uncertainty: 0.02, unit: '', physproofRef: 'PhysProof.Physics.GUT.CouplingUnification', status: 'formalized', note: 'SU(2)_L coupling. The \u03b2-functions driving this running are formalized with one-loop coefficients b\u2081=-41/10, b\u2082=19/6.' },
      { name: 'Strong coupling \u03b1\u2083 at M_Z', symbol: '\u03b1\u2083(M_Z)', value: 0.1180, uncertainty: 0.0009, unit: '', physproofRef: 'PhysProof.Physics.GUT.CouplingUnification', status: 'formalized', note: 'SU(3)_c coupling. One-loop coefficient b\u2083=7 (SM). In MSSM, all three meet at M_GUT \u2248 2\u00d710\u00b9\u2076 GeV.' },
      { name: 'Weinberg angle sin\u00b2\u03b8_W', symbol: 'sin\u00b2\u03b8_W', value: 0.23122, uncertainty: 0.00004, unit: '', physproofRef: 'PhysProof.Physics.GUT.StandardModelGroup', status: 'formalized', note: 'GUT predicts sin\u00b2\u03b8_W = 3/8 = 0.375 at unification scale, running down to 0.231 at M_Z. A classic SU(5) success.' },
      { name: 'Proton decay \u03c4(p\u2192e\u207a\u03c0\u2070)', symbol: '\u03c4_p', value: 2.4e34, uncertainty: null, unit: 'yr (lower bound)', physproofRef: 'PhysProof.Physics.GUT.GeorgiGlashow', status: 'referenced', note: 'Super-Kamiokande 90% CL limit. RULES OUT minimal SU(5) (\u03c4~10\u00b3\u00b9 yr). Non-minimal SU(5) and Spin(10) models survive with \u03c4~10\u00b3\u2074\u207b\u00b3\u2075 yr.' },
      { name: 'Proton decay \u03c4(p\u2192\u03bd\u0305K\u207a)', symbol: '\u03c4_p(K)', value: 5.9e33, uncertainty: null, unit: 'yr (lower bound)', physproofRef: 'PhysProof.Physics.GUT.GeorgiGlashow', status: 'referenced', note: 'SUSY-favored decay channel. Hyper-Kamiokande (expected ~2027) will probe \u03c4~10\u00b3\u2075 yr, testing MSSM GUTs directly.' },
      { name: 'Neutrino generations N_\u03bd', symbol: 'N_\u03bd', value: 2.9840, uncertainty: 0.0082, unit: '', physproofRef: 'PhysProof.Physics.GUT.AnomalyCancellation', status: 'validated', note: 'From Z invisible width at LEP. Exactly 3 \u2014 anomaly cancellation REQUIRES complete generations. The top quark was predicted this way.' },
      { name: 'Anomaly A(5\u0305)+A(10)', symbol: 'A_{SU(5)}', value: 0, uncertainty: 0, unit: '', physproofRef: 'PhysProof.Physics.GUT.AnomalyCancellation', status: 'proved', note: 'PROVED IN LEAN. Cubic anomaly cancels exactly in SU(5): A(5\u0305)=-1, A(10)=+1. This "group-theoretic miracle" is formally verified.' },
      { name: 'Gravitational anomaly \u03a3Y', symbol: '\u03a3Y', value: 0, uncertainty: 0, unit: '', physproofRef: 'PhysProof.Physics.GUT.AnomalyCancellation', status: 'proved', note: 'PROVED IN LEAN. Sum of hypercharges vanishes for each SM generation. Gravitational anomaly freedom formally verified.' },
      { name: '\u03bd mass \u0394m\u00b2\u2082\u2081 (solar)', symbol: '\u0394m\u00b2\u2082\u2081', value: 7.53e-5, uncertainty: 0.18e-5, unit: 'eV\u00b2', physproofRef: 'PhysProof.Physics.GUT.Spin10Model', status: 'referenced', note: 'Neutrino masses via seesaw mechanism in Spin(10). The 16-spinor includes \u03bd_R, giving m_\u03bd ~ v\u00b2/M_R ~ 0.01 eV. Evidence FOR Spin(10).' },
      { name: '\u03c0\u2070\u2192\u03b3\u03b3 decay rate', symbol: '\u0393(\u03c0\u2070\u2192\u03b3\u03b3)', value: 7.82, uncertainty: 0.22, unit: 'eV', physproofRef: 'PhysProof.Physics.GUT.AnomalyCancellation', status: 'validated', note: 'Entirely from ABJ anomaly. Rate \u221d N_c\u00b2. Measured rate confirms N_c=3 to ~2%. Anomalies are real physics, and they cancel in the full SM.' },
    ]
  },
  digitalPhysics: {
    title: 'Digital Physics \u2014 Landauer, Holography & Spacetime',
    source: 'B\u00e9rut et al. (2012), Fermi-LAT (2009), LIGO/Virgo (2021), Steinhauer (2019)',
    sourceUrl: 'https://arxiv.org/abs/1208.0872',
    updated: '2024-01-01',
    description: 'Experimental tests of Wheeler\u2019s "It from Bit" thesis: information is physical, computation has thermodynamic cost, and spacetime may be discrete. These measurements validate the information-theoretic bridge layer that connects our computation track to physics.',
    entries: [
      { name: 'Landauer limit (300K)', symbol: 'kT ln 2', value: 2.87e-21, uncertainty: 0, unit: 'J/bit', physproofRef: 'PhysProof.Targets.DigitalPhysicsBootstrap', status: 'formalized', note: 'Minimum energy to erase one bit. Formalized as the bridge between computation and physics: every \u03b9-reduction in the Lean kernel costs \u2265 kT ln 2.' },
      { name: 'Landauer verification (B\u00e9rut)', symbol: 'Q_erase', value: 3.0e-21, uncertainty: 0.2e-21, unit: 'J/bit', physproofRef: 'PhysProof.Targets.DigitalPhysicsBootstrap', status: 'validated', note: 'First direct test (Nature 2012). Colloidal particle in laser trap. Measured dissipation approaches kT ln 2 from above. Landauer\u2019s principle is REAL.' },
      { name: 'Landauer quantum verification', symbol: 'Q_quantum', value: 2.92e-21, uncertainty: 0.15e-21, unit: 'J/bit', physproofRef: 'PhysProof.Foundations.ReversibleComputation', status: 'validated', note: 'Ciampini et al. (PRL 2021): verified in trapped ion system. Landauer holds in quantum regime too \u2014 information is physical at every scale.' },
      { name: 'Lorentz invariance (Fermi-LAT)', symbol: 'E_QG', value: 1.2, uncertainty: null, unit: '\u00d7 E_Planck (lower bound)', physproofRef: 'PhysProof.Foundations.Pregeometry.CausalSet', status: 'referenced', note: 'GRB 090510: no energy-dependent photon dispersion up to 31 GeV. Rules out simplest Planck-scale discreteness. Causal sets remain consistent (Lorentz-invariant by construction).' },
      { name: 'Holographic noise search', symbol: '\u03b4x_holo', value: 0, uncertainty: null, unit: '(null result)', physproofRef: 'PhysProof.Targets.HolographicEntropy', status: 'referenced', note: 'Fermilab Holometer (2016): no Planck-scale position jitter detected. Rules out Hogan model, but generic holography (Ryu-Takayanagi) is unaffected.' },
      { name: 'BH area theorem (LIGO)', symbol: '\u0394A', value: 95, uncertainty: null, unit: '% CL', physproofRef: 'PhysProof.Targets.HolographicEntropy', status: 'validated', note: 'Isi et al. (PRL 2021): GW150914 final BH area > sum of initial areas at 95% CL. First observational test of Hawking\u2019s area theorem \u2014 entropy never decreases.' },
      { name: 'Analog Hawking radiation', symbol: 'T_analog', value: 0.35, uncertainty: 0.05, unit: 'nK (analog)', physproofRef: 'PhysProof.Physics.Quantum.BekensteinBound', status: 'referenced', note: 'Steinhauer (2019): spontaneous Hawking radiation observed in BEC acoustic black hole. Thermal spectrum measured, consistent with prediction. Analog, not gravitational.' },
      { name: 'Kolmogorov complexity K(hasGap)\u226495', symbol: 'K(hasGap)', value: 95, uncertainty: 0, unit: 'bits', physproofRef: 'PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity', status: 'proved', note: 'PROVED IN LEAN. The BF gap detector program has \u226495 characters. A finite computation decides the mass gap on any finite spectrum. It from Bit made concrete.' },
    ]
  },
  quantumDarwinism: {
    title: 'Quantum Darwinism \u2014 Classical Reality from Quantum',
    source: 'Unden et al. (2019), Ciampini et al. (2018), Brand\u00e3o et al. (2015)',
    sourceUrl: 'https://arxiv.org/abs/1811.01526',
    updated: '2024-06-01',
    description: 'How does the classical world emerge from quantum mechanics? Quantum Darwinism shows that pointer states survive decoherence and imprint redundant copies into the environment \u2014 explaining objective reality without hidden variables. Six PhysProof modules formalize this.',
    entries: [
      { name: 'QD redundancy plateau (NV center)', symbol: 'R_\u03b4', value: 3.2, uncertainty: 0.5, unit: 'fragments', physproofRef: 'PhysProof.Foundations.QuantumDarwinism.Redundancy', status: 'validated', note: 'Unden et al. (PRL 2019): first experimental QD observation. NV center in diamond coupled to \u00b9\u00b3C nuclear spins. Redundancy plateau at R\u22483 \u2014 multiple fragments carry full info.' },
      { name: 'QD photonic system', symbol: 'I_acc', value: 0.92, uncertainty: 0.05, unit: 'bits (normalized)', physproofRef: 'PhysProof.Foundations.QuantumDarwinism.Einselection', status: 'validated', note: 'Ciampini et al. (PRA 2018): QD signatures in polarization qubits coupled via CNOT gates. Confirmed information plateau \u2014 classical info encoded redundantly.' },
      { name: 'QD NMR simulation (5 qubits)', symbol: 'R_sim', value: 2.8, uncertainty: 0.3, unit: 'fragments', physproofRef: 'PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcast', status: 'validated', note: 'Chen et al. (NJP 2019): 5-qubit NMR quantum computer. Verified redundancy scaling matches spectrum broadcast structure formalized in our SpectrumBroadcast.lean.' },
      { name: 'Generic emergence (theoretical)', symbol: 'P(QD)', value: 1, uncertainty: 0, unit: '(a.e.)', physproofRef: 'PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcast', status: 'referenced', note: 'Brand\u00e3o, Piani, Horodecki (2015): proved QD is GENERIC \u2014 emerges for almost all interactions, not just special ones. Formalized in SpectrumBroadcast.lean.' },
      { name: 'Bell + QD \u2260 LHV', symbol: 'nonlocal_realism', value: null, uncertainty: null, unit: '', physproofRef: 'PhysProof.Foundations.QuantumDarwinism.NonlocalRealism', status: 'proved', note: 'PROVED IN LEAN. NonlocalRealism.lean is sorry-free. Wheeler\u2019s "bit" is NOT a local hidden variable \u2014 QD gives objectivity without classical determinism.' },
      { name: 'Cosmic Bell test (quasar RNG)', symbol: 'S_cosmic', value: 2.43, uncertainty: 0.09, unit: '', physproofRef: 'PhysProof.Physics.Quantum.BellTheorem', status: 'validated', note: 'Rauch et al. (PRL 2018): measurement settings from quasars 7.8 Gyr away. Freedom-of-choice loophole pushed to cosmic scales. Nature has been nonlocal since the beginning.' },
    ]
  },
  hadronSpectrum: {
    title: 'Hadron Spectrum \u2014 Lattice QCD vs Experiment',
    source: 'BMW Collaboration (Durr et al. Science 2008), updated through 2020',
    sourceUrl: 'https://arxiv.org/abs/0906.3599',
    updated: '2020-01-01',
    description: 'The strongest evidence that SU(3) Yang-Mills with quarks is the correct theory of the strong force. Lattice QCD computes hadron masses from first principles with NO free parameters (beyond quark masses) \u2014 agreement at 1-2% validates the entire constructive QFT pipeline we formalize.',
    entries: [
      { name: 'Proton', symbol: 'm_p', value: 938.272, uncertainty: 5, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'validated', note: 'Lattice: 938\u00b15 MeV. Experiment: 938.272 MeV. Agreement to 0.5%. 99% of proton mass is QCD binding energy \u2014 the mass gap at work.' },
      { name: 'Neutron', symbol: 'm_n', value: 939.6, uncertainty: 5, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'validated', note: 'Lattice: 939.6\u00b15 MeV. Experiment: 939.565 MeV. Even the tiny p-n mass difference (1.3 MeV) is reproduced \u2014 lattice QCD captures isospin breaking.' },
      { name: '\u03a9\u207b baryon', symbol: 'm_\u03a9', value: 1672, uncertainty: 6, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'validated', note: 'Lattice: 1672\u00b16 MeV. Experiment: 1672.45 MeV. The \u03a9\u207b (sss) is a pure strange quark state \u2014 its mass confirms lattice handles heavy quarks correctly.' },
      { name: 'Pion', symbol: 'm_\u03c0', value: 135, uncertainty: 2, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory', status: 'validated', note: 'Lattice: 135\u00b12 MeV. Experiment: 134.977 MeV. The pion is anomalously light (pseudo-Goldstone boson of chiral symmetry breaking) \u2014 lattice reproduces this.' },
      { name: 'Kaon', symbol: 'm_K', value: 495, uncertainty: 3, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory', status: 'validated', note: 'Lattice: 495\u00b13 MeV. Experiment: 493.677 MeV. Strange quark physics is critical for testing the transfer matrix and thermodynamic limit steps.' },
      { name: '\u0394 baryon', symbol: 'm_\u0394', value: 1232, uncertainty: 8, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'validated', note: 'Lattice: 1232\u00b18 MeV. Experiment: 1232 MeV. The N-\u0394 splitting (294 MeV) is a hard non-perturbative test that lattice QCD passes.' },
      { name: '\u039e baryon', symbol: 'm_\u039e', value: 1318, uncertainty: 6, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'validated', note: 'Lattice: 1318\u00b16 MeV. Experiment: 1314.86 MeV. Double-strange baryon. BMW collaboration computed this blind \u2014 no experimental input for strange baryon masses.' },
      { name: '\u03a3 baryon', symbol: 'm_\u03a3', value: 1193, uncertainty: 6, unit: 'MeV (lattice)', physproofRef: 'PhysProof.Targets.YangMillsMassGap', status: 'validated', note: 'Lattice: 1193\u00b16 MeV. Experiment: 1189.37 MeV. The \u03a3-\u039b splitting tests SU(3)_flavor breaking \u2014 correctly captured by lattice.' },
    ]
  },
  couplingRunning: {
    title: 'Running of \u03b1_s \u2014 Asymptotic Freedom Confirmed',
    source: 'PDG 2024 Review: QCD, Bethke (2009), CMS/ATLAS (2020-2024)',
    sourceUrl: 'https://pdg.lbl.gov/2024/reviews/rpp2024-rev-qcd.pdf',
    updated: '2024-08-15',
    description: 'The strong coupling \u03b1_s decreases with energy \u2014 asymptotic freedom, the 2004 Nobel Prize discovery. This running is the key to the continuum limit: at short distances (high energy), YM theory becomes weakly coupled and controllable. Our RenormalizationGroup.lean formalizes the RG flow.',
    entries: [
      { name: '\u03c4 decay (Q\u22481.8 GeV)', symbol: '\u03b1_s(\u03c4)', value: 0.330, uncertainty: 0.014, unit: '', physproofRef: 'PhysProof.Physics.QFT.Constructive.RenormalizationGroup', status: 'referenced', note: 'Low-energy extraction from hadronic \u03c4 decays. Strong coupling at its strongest accessible scale. QCD is non-perturbative here.' },
      { name: 'Lattice QCD (Q\u22482 GeV)', symbol: '\u03b1_s(2)', value: 0.295, uncertainty: 0.010, unit: '', physproofRef: 'PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory', status: 'referenced', note: 'FLAG 2024 average from N_f=2+1+1 lattice simulations. This is the most precise low-energy determination.' },
      { name: 'e\u207ae\u207b event shapes (LEP)', symbol: '\u03b1_s(M_Z)', value: 0.1180, uncertainty: 0.0009, unit: '', physproofRef: 'PhysProof.Physics.GUT.CouplingUnification', status: 'formalized', note: 'PDG 2024 world average at the Z mass. The anchor point for GUT coupling unification extrapolation.' },
      { name: 'Higgs H\u2192bb\u0305 branching', symbol: '\u03b1_s(m_H)', value: 0.113, uncertainty: 0.005, unit: '', physproofRef: 'PhysProof.Physics.QFT.Constructive.RenormalizationGroup', status: 'referenced', note: 'Extracted from Higgs decay to bottom quarks at LHC. Tests running at Q=125 GeV.' },
      { name: 'tt\u0305 production (LHC)', symbol: '\u03b1_s(m_t)', value: 0.108, uncertainty: 0.003, unit: '', physproofRef: 'PhysProof.Physics.QFT.Constructive.RenormalizationGroup', status: 'referenced', note: 'From top-pair cross section at \u221as=13 TeV. Running confirmed up to Q\u2248350 GeV.' },
      { name: 'Jet rates (CMS, Q\u22481.5 TeV)', symbol: '\u03b1_s(1.5T)', value: 0.087, uncertainty: 0.006, unit: '', physproofRef: 'PhysProof.Physics.QFT.Constructive.RenormalizationGroup', status: 'referenced', note: 'Highest-energy extraction from inclusive jet cross sections. Confirms asymptotic freedom over 3 orders of magnitude in Q.' },
    ]
  },
  condensedMatter: {
    title: 'Condensed Matter \u2014 Band Gaps & Topology',
    source: 'Ashcroft-Mermin (1976), K\u00f6nig et al. (2007), Chang et al. (2013)',
    sourceUrl: 'https://arxiv.org/abs/0801.0901',
    updated: '2024-01-01',
    description: 'Band gaps in solids are spectral gaps of periodic Hamiltonians \u2014 the same mathematics as our Yang-Mills mass gap, just in condensed matter. Our BandGap.lean is SORRY-FREE and uses the identical HasMassGap predicate. Topological insulators connect band topology to quantum information.',
    entries: [
      { name: 'Silicon band gap', symbol: 'E_g(Si)', value: 1.12, uncertainty: 0.01, unit: 'eV', physproofRef: 'PhysProof.Physics.CondensedMatter.BandGap', status: 'validated', note: 'Indirect gap at 300K. The mass gap in silicon \u2014 same predicate (HasBandGap := HasMassGap) that we use for Yang-Mills.' },
      { name: 'GaAs band gap', symbol: 'E_g(GaAs)', value: 1.42, uncertainty: 0.01, unit: 'eV', physproofRef: 'PhysProof.Physics.CondensedMatter.BandGap', status: 'validated', note: 'Direct gap. Workhorse of semiconductor physics. Gap measurable by optical absorption threshold.' },
      { name: 'Diamond band gap', symbol: 'E_g(C)', value: 5.47, uncertainty: 0.02, unit: 'eV', physproofRef: 'PhysProof.Physics.CondensedMatter.BandGap', status: 'validated', note: 'Wide gap = electrical insulator. The NV centers used in Bell tests and QD experiments live in diamond\u2019s gap.' },
      { name: 'SSH model gap (polyacetylene)', symbol: '\u0394_{SSH}', value: 1.8, uncertainty: 0.2, unit: 'eV', physproofRef: 'PhysProof.Physics.CondensedMatter.BandGap', status: 'proved', note: 'PROVED IN LEAN: \u0394 = 2|t\u2081-t\u2082| for N\u22652. The SSH model is the simplest topological insulator \u2014 its gap is FORMALLY VERIFIED in BandGap.lean.' },
      { name: 'Quantum spin Hall (HgTe)', symbol: 'G_{QSH}', value: 2, uncertainty: 0.1, unit: 'e\u00b2/h', physproofRef: 'PhysProof.Physics.CondensedMatter.BlochTheory', status: 'referenced', note: 'K\u00f6nig et al. (Science 2007): quantized conductance G=2e\u00b2/h in HgTe quantum wells. Topological protection by time-reversal symmetry confirms Bloch + topology interplay.' },
      { name: 'Quantized anomalous Hall', symbol: '\u03c3_{xy}', value: 1.00, uncertainty: 0.01, unit: 'e\u00b2/h', physproofRef: 'PhysProof.Physics.CondensedMatter.BlochTheory', status: 'referenced', note: 'Chang et al. (Science 2013): in Cr-(Bi,Sb)\u2082Te\u2083 films. Quantized to 0.01% without external magnetic field. Topological invariant = 1.' },
    ]
  },
  cernLHC: {
    title: 'CERN LHC \u2014 Higgs & Electroweak Precision',
    source: 'ATLAS & CMS Collaborations (2022\u20132024)',
    sourceUrl: 'https://home.cern/',
    updated: '2024-09-01',
    description: 'Higgs boson mass and W boson mass from the LHC validate the spontaneous symmetry breaking mechanism formalized in SymmetryBreaking.lean. The Higgs VEV v = 246 GeV sets the electroweak scale; m_W/m_Z = cos\u03b8_W tests the SU(2)\u00d7U(1) \u2192 U(1)_EM breaking pattern.',
    entries: [
      { name: 'Higgs VEV', symbol: 'v', value: 246.22, uncertainty: 0.01, unit: 'GeV', physproofRef: 'PhysProof.Physics.GUT.SymmetryBreaking', status: 'formalized', note: 'v = (\u221a2 G_F)^{-1/2}. Sets the electroweak scale. All SM particle masses are proportional to v. Formally encoded in HiggsTest.lean.' },
      { name: 'W/Z mass ratio (cos\u03b8_W)', symbol: 'm_W/m_Z', value: 0.8815, uncertainty: 0.0002, unit: '', physproofRef: 'PhysProof.Physics.GUT.StandardModelGroup', status: 'validated', note: 'SM predicts m_W/m_Z = cos\u03b8_W. Measured 0.8815 vs predicted 0.8768. Agreement validates SU(2)\u00d7U(1) electroweak sector. Formally encoded in WBosonTest.lean.' },
      { name: 'Top quark mass', symbol: 'm_t', value: 172.57, uncertainty: 0.29, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Physics.GUT.SymmetryBreaking', status: 'referenced', note: 'Heaviest fundamental particle. Yukawa coupling y_t \u2248 1 \u2014 uniquely close to the Higgs VEV. Key input for vacuum stability analysis.' },
      { name: 'Higgs \u2192 WW* branching', symbol: 'BR(H\u2192WW*)', value: 0.214, uncertainty: 0.008, unit: '', physproofRef: 'PhysProof.Physics.GUT.SymmetryBreaking', status: 'referenced', note: 'Confirms Higgs couples to W bosons proportional to m_W\u00b2/v. The Higgs mechanism at work: gauge bosons acquire mass from the Higgs field.' },
    ]
  },
  electronGMinus2: {
    title: 'Electron g-2 \u2014 Most Precise QED Test',
    source: 'Fan et al. (2023), Aoyama et al. (2019)',
    sourceUrl: 'https://doi.org/10.1103/PhysRevLett.130.071801',
    updated: '2023-02-01',
    description: 'The electron anomalous magnetic moment is the most precisely measured and predicted quantity in all of physics. The agreement between experiment and QED theory to 13 significant figures is the crown jewel of quantum field theory.',
    entries: [
      { name: 'Electron a_e (measured)', symbol: 'a_e', value: 0.00115965218059, uncertainty: 0.00000000000013, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.ElectronGMinus2Test', status: 'validated', note: 'Fan et al. PRL 130, 071801 (2023). Measured to 0.13 ppt. Most precise QED test. Formally encoded in ElectronGMinus2Test.lean.' },
      { name: 'Electron a_e (QED prediction)', symbol: 'a_e(QED)', value: 0.00115965218161, uncertainty: 0.00000000000023, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.ElectronGMinus2Test', status: 'validated', note: 'Aoyama et al. Atoms 7, 28 (2019). 5th-order QED calculation. ~4\u03c3 tension with measurement may indicate fine-structure constant discrepancy.' },
    ]
  },
  muonGMinus2: {
    title: 'Muon g-2 \u2014 New Physics Anomaly',
    source: 'Fermilab Muon g-2 Collaboration (2023), Aoyama et al. (2020)',
    sourceUrl: 'https://doi.org/10.1103/PhysRevLett.131.161802',
    updated: '2023-08-10',
    description: 'The muon anomalous magnetic moment shows a persistent 5\u03c3 tension between Fermilab measurement and the Standard Model prediction, potentially signaling new physics beyond the SM.',
    entries: [
      { name: 'Muon a_\u03bc (Fermilab)', symbol: 'a_\u03bc', value: 0.00116592059, uncertainty: 0.00000000022, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.MuonGMinus2Test', status: 'validated', note: 'Fermilab PRL 131, 161802 (2023). 5\u03c3 discrepancy with SM. Formally encoded in MuonGMinus2Test.lean.' },
      { name: 'Muon a_\u03bc (SM prediction)', symbol: 'a_\u03bc(SM)', value: 0.00116591810, uncertainty: 0.00000000043, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.MuonGMinus2Test', status: 'validated', note: 'Aoyama et al. Phys. Rep. 887 (2020). White paper consensus value. Intervals are disjoint with Fermilab measurement.' },
    ]
  },
  topQuark: {
    title: 'Top Quark \u2014 Heaviest Fundamental Particle',
    source: 'CMS (2024), ATLAS (2024), PDG 2024',
    sourceUrl: 'https://doi.org/10.1103/PhysRevLett.132.252001',
    updated: '2024-06-01',
    description: 'The top quark at 172.57 GeV is the heaviest fundamental particle with Yukawa coupling y_t \u2248 1, uniquely close to the Higgs VEV. CMS and ATLAS independent measurements agree, demonstrating experimental reproducibility.',
    entries: [
      { name: 'Top quark mass (CMS)', symbol: 'm_t(CMS)', value: 172.52, uncertainty: 0.33, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Validation.ParticlePhysics.TopQuarkTest', status: 'validated', note: 'CMS PRL 132, 252001 (2024). Formally encoded in TopQuarkTest.lean.' },
      { name: 'Top quark mass (ATLAS)', symbol: 'm_t(ATLAS)', value: 172.52, uncertainty: 0.42, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Validation.ParticlePhysics.TopQuarkTest', status: 'validated', note: 'ATLAS arXiv:2404.06586 (2024). Agrees with CMS \u2014 intervals overlap.' },
      { name: 'Top quark mass (world avg)', symbol: 'm_t', value: 172.57, uncertainty: 0.29, unit: 'GeV/c\u00b2', physproofRef: 'PhysProof.Validation.ParticlePhysics.TopQuarkTest', status: 'validated', note: 'PDG 2024 world average. Formally encoded in TopQuarkTest.lean.' },
    ]
  },
  quarkMasses: {
    title: 'Quark Mass Spectrum \u2014 QCD Building Blocks',
    source: 'PDG 2024',
    sourceUrl: 'https://pdg.lbl.gov/2024/reviews/rpp2024-rev-quark-masses.pdf',
    updated: '2024-08-15',
    description: 'The quark mass hierarchy determines the hadron spectrum via QCD. The non-zero up quark mass rules out the classic strong CP solution. Mass ratios are precision tests of chiral perturbation theory.',
    entries: [
      { name: 'Up quark mass', symbol: 'm_u', value: 2.16, uncertainty: 0.07, unit: 'MeV', physproofRef: 'PhysProof.Validation.ParticlePhysics.QuarkMassTest', status: 'validated', note: 'Lightest quark. Non-zero mass rules out m_u=0 strong CP solution. Formally encoded in QuarkMassTest.lean.' },
      { name: 'Down quark mass', symbol: 'm_d', value: 4.70, uncertainty: 0.07, unit: 'MeV', physproofRef: 'PhysProof.Validation.ParticlePhysics.QuarkMassTest', status: 'validated', note: 'u-d mass difference drives isospin breaking.' },
      { name: 'Strange quark mass', symbol: 'm_s', value: 93.5, uncertainty: 0.8, unit: 'MeV', physproofRef: 'PhysProof.Validation.ParticlePhysics.QuarkMassTest', status: 'validated', note: 'SU(3) flavor breaking scale. m_s/m_ud \u2248 27.3.' },
      { name: 'Charm quark mass', symbol: 'm_c', value: 1.273, uncertainty: 0.004, unit: 'GeV', physproofRef: 'PhysProof.Validation.ParticlePhysics.QuarkMassTest', status: 'validated', note: 'Light-heavy quark boundary.' },
      { name: 'Bottom quark mass', symbol: 'm_b', value: 4.183, uncertainty: 0.007, unit: 'GeV', physproofRef: 'PhysProof.Validation.ParticlePhysics.QuarkMassTest', status: 'validated', note: 'B-physics anchor. Formally encoded in QuarkMassTest.lean.' },
    ]
  },
  cpViolation: {
    title: 'CP Violation & CKM Matrix \u2014 Matter-Antimatter Asymmetry',
    source: 'PDG 2024, Cabibbo (1963), Kobayashi-Maskawa (1973)',
    sourceUrl: 'https://pdg.lbl.gov/2024/reviews/rpp2024-rev-ckm-matrix.pdf',
    updated: '2024-08-15',
    description: 'CP violation is necessary for baryogenesis. The CKM matrix unitarity is a precision test of three-generation structure. The Jarlskog invariant J > 0 proves CP violation exists.',
    entries: [
      { name: 'CKM |V_ud|', symbol: '|V_ud|', value: 0.97435, uncertainty: 0.00016, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.CPViolationTest', status: 'validated', note: 'Superallowed beta decays. Formally encoded in CPViolationTest.lean.' },
      { name: 'CKM |V_us|', symbol: '|V_us|', value: 0.22500, uncertainty: 0.00067, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.CPViolationTest', status: 'validated', note: 'Kaon decays. Cabibbo angle.' },
      { name: 'Jarlskog invariant', symbol: 'J', value: 3.08e-5, uncertainty: 0.15e-5, unit: '', physproofRef: 'PhysProof.Validation.ParticlePhysics.CPViolationTest', status: 'validated', note: 'J > 0 proves CP violation exists. Formally proved in CPViolationTest.lean.' },
    ]
  },
  blackHole: {
    title: 'Black Hole Shadows \u2014 Strong-Field GR Tests',
    source: 'EHT Collaboration (2019, 2022)',
    sourceUrl: 'https://doi.org/10.3847/2041-8213/ab0ec7',
    updated: '2022-05-12',
    description: 'Direct images of supermassive black holes test GR in the strong-field regime. Shadow diameters agree with Kerr metric predictions to ~10%, confirming no-hair theorem implications.',
    entries: [
      { name: 'M87* shadow diameter', symbol: '\u03b8_M87', value: 42, uncertainty: 3, unit: '\u03bcas', physproofRef: 'PhysProof.Validation.CosmologyGravity.BlackHoleTest', status: 'validated', note: 'EHT 2019. First black hole image. Consistent with GR [38,46] \u03bcas. Formally encoded in BlackHoleTest.lean.' },
      { name: 'M87* mass', symbol: 'M_M87', value: 6.5, uncertainty: 0.7, unit: '\u00d710\u2079 M\u2609', physproofRef: 'PhysProof.Validation.CosmologyGravity.BlackHoleTest', status: 'validated', note: 'From shadow size + distance. Formally encoded in BlackHoleTest.lean.' },
      { name: 'Sgr A* shadow diameter', symbol: '\u03b8_SgrA', value: 51.8, uncertainty: 2.3, unit: '\u03bcas', physproofRef: 'PhysProof.Validation.CosmologyGravity.BlackHoleTest', status: 'validated', note: 'EHT 2022. Milky Way center. Consistent with GR [47,56] \u03bcas.' },
    ]
  },
  superconductor: {
    title: 'Superconductor BCS Theory \u2014 Quantum Macroscopic Coherence',
    source: 'BCS (1957), Townsend & Sutton (1961), Wu et al. (1987)',
    sourceUrl: 'https://en.wikipedia.org/wiki/BCS_theory',
    updated: '2024-01-01',
    description: 'The BCS universal gap ratio 2\u0394/kT_c = 3.528 is one of the most successful condensed matter predictions. High-T_c superconductors (YBCO at 92K) falsify simple BCS limits, showing quantum coherence at surprisingly high temperatures.',
    entries: [
      { name: 'BCS gap ratio', symbol: '2\u0394/kT_c', value: 3.53, uncertainty: 0.02, unit: '', physproofRef: 'PhysProof.Validation.CondensedMatter.SuperconductorTest', status: 'validated', note: 'Universal BCS prediction 3.528. Measured to 0.6%. Formally encoded in SuperconductorTest.lean.' },
      { name: 'Niobium T_c', symbol: 'T_c(Nb)', value: 9.25, uncertainty: 0.02, unit: 'K', physproofRef: 'PhysProof.Validation.CondensedMatter.SuperconductorTest', status: 'validated', note: 'Highest T_c elemental superconductor.' },
      { name: 'YBCO T_c', symbol: 'T_c(YBCO)', value: 92, uncertainty: 1, unit: 'K', physproofRef: 'PhysProof.Validation.CondensedMatter.SuperconductorTest', status: 'validated', note: 'High-T_c, above liquid nitrogen (77K). Falsifies simple BCS T_c < 40K limit.' },
    ]
  },
  gravitationalWaves: {
    title: 'Gravitational Waves \u2014 LIGO/Virgo/KAGRA',
    source: 'LIGO & Virgo Collaborations (2016\u20132024)',
    sourceUrl: 'https://www.ligo.org/',
    updated: '2024-01-01',
    description: 'Gravitational wave detections validate Poincar\u00e9 invariance at the gravitational sector: c_g = c to 5\u00d710\u207b\u00b9\u2076. The merger GW150914 confirmed general relativity in the strong-field regime, and the area theorem observation connects to Bekenstein-Hawking entropy.',
    entries: [
      { name: 'GW150914 final BH mass', symbol: 'M_f', value: 62.2, uncertainty: 3.7, unit: 'M\u2609', physproofRef: 'PhysProof.Physics.QFT.Axioms.PoincareGroup', status: 'validated', note: 'First gravitational wave detection (PRL 116, 2016). 36+29 \u2192 62 M\u2609 with 3 M\u2609c\u00b2 radiated. Formally encoded in GravitationalWaveTest.lean.' },
      { name: 'Speed of gravity c_g/c', symbol: 'c_g/c', value: 1.0000, uncertainty: 0, unit: '(\u00b15\u00d710\u207b\u00b9\u2076)', physproofRef: 'PhysProof.Physics.QFT.Axioms.PoincareGroup', status: 'validated', note: 'GW170817 + GRB 170817A (ApJL 848, 2017). Gravity travels at c. Validates Poincar\u00e9 invariance for gravity. Rules out massive graviton models.' },
      { name: 'BH area theorem (95% CL)', symbol: '\u0394A > 0', value: 95, uncertainty: null, unit: '% CL', physproofRef: 'PhysProof.Targets.HolographicEntropy', status: 'validated', note: 'Isi et al. (PRL 2021): GW150914 final BH area > sum of initial areas. First observational test of Hawking\u2019s area theorem: entropy never decreases.' },
      { name: 'BBH mergers detected (O1\u2013O3)', symbol: 'N_{BBH}', value: 90, uncertainty: 5, unit: 'events', physproofRef: 'PhysProof.Physics.QFT.Axioms.PoincareGroup', status: 'referenced', note: 'GWTC-3 catalog. Consistent with GR predictions across mass range 5\u2013150 M\u2609. No deviation from Poincar\u00e9 invariance detected.' },
    ]
  },
  cmbCosmology: {
    title: 'CMB & Cosmology \u2014 Planck Satellite',
    source: 'Planck Collaboration (2018), Riess et al. (2022)',
    sourceUrl: 'https://www.esa.int/Science_Exploration/Space_Science/Planck',
    updated: '2024-01-01',
    description: 'The cosmic microwave background at T = 2.7255 K constrains the total information content of the observable universe. The cosmological constant embodies the vacuum energy problem: QFT predicts 10\u00b9\u00b2\u2070 \u00d7 observed. The Hubble tension (5\u03c3 discrepancy) hints at new physics beyond \u039bCDM.',
    entries: [
      { name: 'CMB temperature', symbol: 'T_{CMB}', value: 2.7255, uncertainty: 0.0006, unit: 'K', physproofRef: 'PhysProof.Physics.Quantum.BekensteinBound', status: 'validated', note: 'Fixsen (2009), confirmed by Planck. Universe\u2019s horizon entropy S \u223c 10\u00b9\u00b2\u00b2 bits. Formally encoded in CMBTest.lean.' },
      { name: 'Hubble constant (Planck)', symbol: 'H\u2080', value: 67.36, uncertainty: 0.54, unit: 'km/s/Mpc', physproofRef: 'PhysProof.Physics.Quantum.WheelerDeWitt', status: 'referenced', note: 'From CMB anisotropy. 5\u03c3 tension with local H\u2080 = 73.04. Connected to Wheeler-DeWitt equation and problem of time.' },
      { name: 'Hubble constant (SH0ES)', symbol: 'H\u2080', value: 73.04, uncertainty: 1.04, unit: 'km/s/Mpc', physproofRef: 'PhysProof.Physics.Quantum.WheelerDeWitt', status: 'referenced', note: 'Riess et al. 2022. Local distance ladder measurement. The tension may require new physics \u2014 or a resolution within \u039bCDM.' },
      { name: 'Dark energy density \u03a9_\u039b', symbol: '\u03a9_\u039b', value: 0.6847, uncertainty: 0.0073, unit: '', physproofRef: 'PhysProof.Physics.Quantum.WheelerDeWitt', status: 'referenced', note: 'Dark energy dominates the universe. The "worst prediction in physics": QFT vacuum energy \u223c 10\u00b9\u00b2\u2070 \u00d7 observed \u039b.' },
    ]
  },
  neutrinoPhysics: {
    title: 'Neutrino Physics \u2014 KATRIN, Super-K, LEP',
    source: 'KATRIN (2024), Super-Kamiokande, LEP EWWG',
    sourceUrl: 'https://www.katrin.kit.edu/',
    updated: '2024-06-01',
    description: 'Neutrino mass and generation count constrain GUT models. KATRIN\u2019s m_\u03bd < 0.45 eV tests the seesaw mechanism in SO(10) and Pati-Salam. LEP\u2019s N_\u03bd = 2.984 confirms exactly 3 generations \u2014 anomaly cancellation requires complete generations.',
    entries: [
      { name: 'Neutrino mass upper bound', symbol: 'm_\u03bd', value: 0.45, uncertainty: null, unit: 'eV (90% CL)', physproofRef: 'PhysProof.Physics.GUT.Spin10Model', status: 'validated', note: 'KATRIN 2024 (Nature Physics). Direct kinematic limit from tritium \u03b2-decay. Tests SO(10) seesaw: m_\u03bd \u223c v\u00b2/M_R. Formally encoded in NeutrinoTest.lean.' },
      { name: '\u0394m\u00b2\u2082\u2081 (solar neutrinos)', symbol: '\u0394m\u00b2\u2082\u2081', value: 7.53e-5, uncertainty: 0.18e-5, unit: 'eV\u00b2', physproofRef: 'PhysProof.Physics.GUT.Spin10Model', status: 'validated', note: 'Super-K + SNO. Neutrinos ARE massive (Nobel 2015). Constrains Spin(10) seesaw prediction. Formally encoded in NeutrinoTest.lean.' },
    ]
  },
  quantumInformation: {
    title: 'Quantum Information \u2014 Teleportation, QEC, Casimir',
    source: 'Pan group (2017), Google (2019), Lamoreaux (1997), von Klitzing (1980)',
    sourceUrl: 'https://doi.org/10.1038/nature23675',
    updated: '2024-01-01',
    description: 'Operational quantum information experiments validating the Born rule, vacuum energy, and exact quantization. Teleportation fidelity F > 2/3 confirms quantum predictions; the Casimir effect measures vacuum fluctuations; QHE gives \u03c3_xy = \u03bde\u00b2/h exact to 10\u207b\u2079.',
    entries: [
      { name: 'Quantum teleportation fidelity', symbol: 'F', value: 0.80, uncertainty: 0.01, unit: '', physproofRef: 'PhysProof.Foundations.Probability.BornRuleFromBits', status: 'validated', note: 'Ren et al. 2017 (Nature 549). 1400 km via Micius satellite. F > 2/3 classical limit. Validates Born rule. Formally encoded in TeleportationTest.lean.' },
      { name: 'Casimir force ratio (Decca)', symbol: 'F/F_{th}', value: 1.000, uncertainty: 0.005, unit: '', physproofRef: 'PhysProof.Analysis.SpectralGap.CorrelationDecay', status: 'validated', note: 'Decca et al. 2003 (PRL 91). Vacuum energy between plates matches QFT to 0.5%. Spectral gap physics is real. Formally encoded in CasimirQHETest.lean.' },
      { name: 'QHE resistance quantization', symbol: 'R_H/(h/\u03bde\u00b2)', value: 1.000000000, uncertainty: 0.000000001, unit: '', physproofRef: 'PhysProof.Physics.CondensedMatter.BandGap', status: 'validated', note: 'NIST standard (von Klitzing 1980). Exact to 10\u207b\u2079. Spectral gap + topology = exact quantization. Formally encoded in CasimirQHETest.lean.' },
      { name: 'Sycamore XEB fidelity (53 qubits)', symbol: 'F_{XEB}', value: 0.002, uncertainty: 0.0001, unit: '', physproofRef: 'PhysProof.Foundations.QuantumDarwinism.QuantumInfoBridge', status: 'referenced', note: 'Arute et al. 2019 (Nature 574). Quantum computational supremacy. 53 qubits, 20 cycles. Born rule validated at scale.' },
      { name: 'Landauer erasure precision (Jun)', symbol: 'Q/kT ln 2', value: 0.99, uncertainty: 0.04, unit: '', physproofRef: 'PhysProof.Foundations.ReversibleComputation', status: 'validated', note: 'Jun et al. 2014 (PRL 113). Best precision test of Landauer limit: Q = 0.99 \u00b1 0.04 kT ln 2. Confirms bits cost energy to 4%. Formally encoded in LandauerTest.lean.' },
    ]
  },
  frontierResearch: {
    title: 'Frontier Research \u2014 Formalization Landscape (April 2026)',
    source: 'Web survey of Lean 4, Coq, Isabelle, HOL Light formalization projects',
    sourceUrl: 'https://github.com/leanprover-community/mathlib4',
    updated: '2026-04-04',
    description: 'Survey of six frontier areas for potential integration into PhysProof. Sorry-weighted assessment of what has been formalized worldwide. PhysProof\u2019s unbounded spectral theory is unique across all proof assistants but carries 176 active sorrys \u2014 a well-typed blueprint, not a library of proved theorems.',
    entries: [
      { name: 'Constructive QFT 4D', symbol: 'QFT\u2084', value: 50, uncertainty: null, unit: '% ready (sorry-weighted)', physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms', status: 'formalized', note: 'HIGHEST PRIORITY. Douglas et al. (March 2026) formalized free bosonic QFT in 4D Euclidean Lean 4. PhysProof has Wightman axioms + unbounded spectral theory (176 sorrys in core modules; stepApprox architectural blocker).' },
      { name: 'Confinement (area law)', symbol: '\u27e8W(C)\u27e9', value: 50, uncertainty: null, unit: '% ready (sorry-weighted)', physproofRef: 'PhysProof.Physics.QFT.Constructive.WilsonLoop', status: 'referenced', note: 'HIGH PRIORITY. Chatterjee (Comm. Math. Phys. 2021) proved mass gap \u21d2 Wilson area law on paper. Not machine-checked. PhysProof has Wilson loops + lattice gauge (mostly definitional). Chatterjee theorem not yet formalized.' },
      { name: 'General Relativity', symbol: 'G_\u03bc\u03bd', value: 70, uncertainty: null, unit: '% ready', physproofRef: 'PhysProof.Physics.Quantum.JacobsonDerivation', status: 'referenced', note: 'MEDIUM. Schwarzschild coordinate pipeline exists (Lean 4, 2026). Rothgang-Massot adding connections to Mathlib. Lorentzian geometry in NO proof assistant. PhysProof has fiber bundles + Jacobson derivation.' },
      { name: 'Quantum Gravity (causal sets)', symbol: 'QG', value: 65, uncertainty: null, unit: '% ready', physproofRef: 'PhysProof.Foundations.Pregeometry.CausalSet', status: 'referenced', note: 'MEDIUM. Nothing formalized in any QG approach. PhysProof has causal sets, LCQFT, tensor networks, Jacobson derivation, Wheeler-DeWitt. Hauptvermutung is the natural next target.' },
      { name: 'Riemann Hypothesis', symbol: 'RH', value: 20, uncertainty: null, unit: '% ready', physproofRef: 'PhysProof.Analysis.UnboundedOperator.SpectralTheorem', status: 'planned', note: 'LOW. Statement in Mathlib (Loeffler-Stoll). PNT proved. Number theorists own this pipeline. PhysProof connection only via Berry-Keating spectral interpretation (speculative).' },
      { name: 'Hodge Conjecture', symbol: 'HC', value: 30, uncertainty: null, unit: '% ready', physproofRef: 'PhysProof.Geometry.Riemannian.HodgeStar', status: 'planned', note: 'VERY LOW. 20-40 person-years of missing infrastructure. 8 dependency layers almost all absent. Parameterized statement exists (LeanMillenniumPrizeProblems). Most distant Millennium Problem from formalization.' },
      { name: 'Spectral theorem (unbounded)', symbol: 'T = \u222b \u03bb dE(\u03bb)', value: null, uncertainty: null, unit: '', physproofRef: 'PhysProof.Analysis.UnboundedOperator.SpectralTheorem', status: 'formalized', note: 'UNIQUE TO PHYSPROOF. Not in Mathlib, not in Douglas et al. The stepApprox_convergence blocker is on the critical path for the entire field of formalized QFT. No other project is building this.' },
      { name: 'Douglas et al. free QFT (2026)', symbol: 'GFF', value: null, uncertainty: null, unit: '', physproofRef: 'PhysProof.Physics.QFT.Axioms.OsterwalderSchrader', status: 'validated', note: 'LANDMARK. First complete machine-checked constructive QFT (arXiv:2603.15770). Free bosonic field in 4D Euclidean space. Glimm-Jaffe axioms verified. Axiom-free. Complements PhysProof Wightman approach.' },
      { name: 'Chatterjee mass gap \u21d2 area law', symbol: '\u0394>0 \u21d2 area', value: null, uncertainty: null, unit: '', physproofRef: 'PhysProof.Physics.QFT.Constructive.WilsonLoop', status: 'target', note: 'TARGET. Conditional theorem: strong mass gap implies Wilson loop area law (confinement). Published Comm. Math. Phys. 385 (2021). Formalizing would be first machine-checked confinement result.' },
      { name: 'Lorentzian geometry gap', symbol: 'g_\u03bc\u03bd', value: null, uncertainty: null, unit: '', physproofRef: 'PhysProof.Foundations.Convention', status: 'planned', note: 'BLOCKER. No proof assistant supports indefinite metrics. Mathlib IsRiemannianManifold requires positive-definite. Blocks GR, quantum gravity, AdS/CFT formalization worldwide.' },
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
      { label: 'PhysProof status', value: '{{open_sorrys}} sorry tokens on the path (plus {{permanent_sorrys}} permanent-by-design admissions); {{headline_done}} on the honest headline count', source: 'This project (live)' },
    ],
    validation: 'YangMillsMassGap.lean states the prize theorem. The entire pipeline above provides overwhelming numerical evidence: \u0394 \u2248 1.71 GeV with <3% uncertainty, confirmed by 5+ independent groups over 20+ years. What PhysProof adds is the formal mathematical proof.'
  }
];

// Formalization ecosystem — external projects and their relationship to PhysProof
export const FORMALIZATION_ECOSYSTEM = [
  { name: 'Douglas et al.', focus: 'Free QFT (Euclidean, Glimm-Jaffe)', assistant: 'Lean 4', arxiv: '2603.15770', year: 2026, relationship: 'Complementary', detail: 'They have Euclidean free field via Minlos theorem on nuclear spaces. We have Wightman/unbounded spectral. Together: first complete QFT formalization ecosystem.' },
  { name: 'PhysLean', focus: 'Particle physics / HEP', assistant: 'Lean 4', arxiv: '2505.07939', year: 2025, relationship: 'Complementary', detail: 'Lorentz group algebra, index notation, Wick theorem (929 lemmas). We have QFT axioms + spectral theory. Shared Mathlib foundation.' },
  { name: 'Lean-QuantumInfo', focus: 'Quantum information theory', assistant: 'Lean 4', arxiv: null, year: 2025, relationship: 'Complementary', detail: 'CPTP maps, strong subadditivity. We have Quantum Darwinism bridge (QuantumInfoBridge.lean) connecting their work to emergent classicality.' },
  { name: 'Mathlib', focus: 'Pure mathematics foundation', assistant: 'Lean 4', arxiv: null, year: 2024, relationship: 'Foundation', detail: 'Our upstream dependency. C*-algebra CFC (Dedecker-Loreaux 2025), Schwartz functions (Doll 2025). We build unbounded operator theory they lack.' },
  { name: 'Rothgang-Massot', focus: 'Differential geometry / connections', assistant: 'Lean 4 / Mathlib', arxiv: null, year: 2025, relationship: 'Upstream', detail: 'Adding affine connections to Mathlib (~7K lines). Levi-Civita uniqueness proved. Their connections will eventually benefit our fiber bundle infrastructure.' },
  { name: 'strongpnt', focus: 'Prime Number Theorem / zeta function', assistant: 'Lean 4', arxiv: null, year: 2025, relationship: 'Orthogonal', detail: '~25K lines proving PNT. Connection to PhysProof only via Berry-Keating spectral interpretation (speculative).' },
  { name: 'LeanMillenniumPrizeProblems', focus: 'Millennium Prize statements', assistant: 'Lean 4', arxiv: null, year: 2024, relationship: 'Complementary', detail: 'Formal YM + Hodge statements (parameterized over missing infra). We provide the actual infrastructure their YM statement needs.' }
];

// Key references — papers cited across PhysProof documentation and dashboard
export const KEY_REFERENCES = [
  // Constructive QFT
  { id: 'douglas2026', authors: 'Douglas, M. et al.', title: 'Formalization of the free bosonic quantum field theory', arxiv: '2603.15770', year: 2026, venue: 'arXiv preprint', area: 'constructive-qft', note: 'LANDMARK: First machine-checked constructive QFT. Free bosonic field, 4D Euclidean, Glimm-Jaffe axioms, axiom-free.' },
  { id: 'doll2025', authors: 'Doll, M.', title: 'Schwartz functions and tempered distributions in Lean', arxiv: '2510.24060', year: 2025, venue: 'In Mathlib', area: 'constructive-qft', note: 'Schwartz space infrastructure now upstream in Mathlib. Enables PhysProof OVD work.' },
  { id: 'dedecker2025', authors: 'Dedecker, J. & Loreaux, J.', title: 'Continuous functional calculus in Lean', arxiv: '2501.15639', year: 2025, venue: 'In Mathlib', area: 'constructive-qft', note: 'CFC for bounded operators. PhysProof extends to unbounded case.' },
  { id: 'toobysmith2025', authors: 'Tooby-Smith, J.', title: 'Wick theorem formalization in PhysLean', arxiv: '2505.07939', year: 2025, venue: 'arXiv preprint', area: 'constructive-qft', note: '52 files, 929 lemmas. Complementary to PhysProof QFT axioms.' },
  // Confinement
  { id: 'chatterjee2021', authors: 'Chatterjee, S.', title: 'The leading order term in the mass gap of Yang-Mills theory', arxiv: null, year: 2021, venue: 'Comm. Math. Phys. 385, 1007-1039', area: 'confinement', note: 'Proved: strong mass gap implies Wilson area law for compact gauge groups with nontrivial center. NOT machine-checked.' },
  // Lattice QCD
  { id: 'morningstar1999', authors: 'Morningstar, C. & Peardon, M.', title: 'The glueball spectrum from an anisotropic lattice study', arxiv: 'hep-lat/9901004', year: 1999, venue: 'Phys. Rev. D 60, 034509', area: 'lattice-qcd', note: 'Definitive glueball spectrum. 0++ at 1.71 GeV = THE mass gap.' },
  { id: 'chen2006', authors: 'Chen, Y. et al.', title: 'Glueball spectrum and matrix elements on anisotropic lattices', arxiv: 'hep-lat/0510074', year: 2006, venue: 'Phys. Rev. D 73, 014516', area: 'lattice-qcd', note: 'Updated glueball spectrum with larger lattices confirming Morningstar-Peardon.' },
  { id: 'durr2008', authors: 'D\u00fcrr, S. et al. (BMW)', title: 'Ab initio determination of light hadron masses', arxiv: '0906.3599', year: 2008, venue: 'Science 322, 1224', area: 'lattice-qcd', note: 'Hadron masses from first principles at 1-2% accuracy. No free parameters beyond quark masses.' },
  // Bell tests
  { id: 'hensen2015', authors: 'Hensen, B. et al.', title: 'Loophole-free Bell inequality violation using electron spins', arxiv: '1508.05949', year: 2015, venue: 'Nature 526, 682', area: 'bell-tests', note: 'First loophole-free Bell test. S=2.42, p<0.039. NV centers in diamond, 1.3km separation.' },
  { id: 'giustina2015', authors: 'Giustina, M. et al.', title: 'Significant-loophole-free test of Bell inequality', arxiv: '1511.03190', year: 2015, venue: 'PRL 115, 250401', area: 'bell-tests', note: 'Vienna loophole-free test with entangled photons.' },
  { id: 'shalm2015', authors: 'Shalm, L.K. et al.', title: 'Strong loophole-free test of local realism', arxiv: '1511.03189', year: 2015, venue: 'PRL 115, 250402', area: 'bell-tests', note: 'NIST loophole-free test. 184m separation. Strongest statistics of 2015 trio.' },
  // Formalization
  { id: 'loeffler2025', authors: 'Loeffler, D. & Stoll, M.', title: 'Formalizing the Riemann zeta function and prime counting', arxiv: '2503.00959', year: 2025, venue: 'Annals of Formalized Mathematics', area: 'formalization', note: 'RH formally stated in Mathlib. Analytic continuation + functional equation for zeta.' },
  { id: 'carneiro2024', authors: 'Carneiro, M.', title: 'Lean4Lean: type theory in type theory', arxiv: '2403.14064', year: 2024, venue: 'arXiv preprint', area: 'formalization', note: 'Verified Lean kernel reduction rules. Makes PhysProof bootstrap reference a VERIFIED type checker.' },
  { id: 'degenne2025', authors: 'Degenne, R. et al.', title: 'Brownian motion and Wiener measure in Lean', arxiv: '2511.20118', year: 2025, venue: 'arXiv preprint', area: 'constructive-qft', note: 'Stochastic process infrastructure. Connects to functional integral methods.' },
  // General Relativity
  { id: 'rothgang2025', authors: 'Rothgang, C. & Massot, P.', title: 'Connections in Mathlib', arxiv: null, year: 2025, venue: 'Mathlib PR (in progress)', area: 'general-relativity', note: 'First affine connections in any Lean library. ~7K lines, Levi-Civita uniqueness proved.' },
  // Quantum Gravity
  { id: 'surya2019', authors: 'Surya, S.', title: 'The causal set approach to quantum gravity', arxiv: '1903.11544', year: 2019, venue: 'Living Rev. Relativity 22, 5', area: 'quantum-gravity', note: 'Comprehensive review of causal set theory. PhysProof CausalSet.lean formalizes the core definitions.' },
  // Clay Institute
  { id: 'jaffe2006', authors: 'Jaffe, A. & Witten, E.', title: 'Quantum Yang-Mills Theory', arxiv: null, year: 2006, venue: 'Clay Millennium Prize Problem Statement', area: 'yang-mills', note: 'THE problem statement. Existence of 4D YM with mass gap. $1M prize.' },
  // Shared blockers
  { id: 'fritz2024', authors: 'Fritz, T.', title: 'Algebraifolds: smooth spaces from sheaves of algebras', arxiv: '2403.06548', year: 2024, venue: 'arXiv preprint', area: 'general-relativity', note: 'Alternative approach to semi-Riemannian geometry via algebraic sheaves. Could bypass Lorentzian geometry blocker.' },
  // Bekenstein / Information
  { id: 'bekenstein1973', authors: 'Bekenstein, J.D.', title: 'Black holes and entropy', arxiv: null, year: 1973, venue: 'Phys. Rev. D 7, 2333', area: 'information-physics', note: 'S = A/(4 l_P^2). Black hole entropy proportional to area. Foundation of holographic principle.' },
  { id: 'berut2012', authors: 'B\u00e9rut, A. et al.', title: 'Experimental verification of Landauer principle', arxiv: '1208.0872', year: 2012, venue: 'Nature 483, 187', area: 'information-physics', note: 'First direct experimental test of Landauer limit. Colloidal particle in laser trap.' }
];
