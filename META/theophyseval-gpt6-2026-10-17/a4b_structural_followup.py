#!/usr/bin/env python3
"""Exercise off-diagonal degeneracy and both Fourier modes on tiny fixtures.

Append-only followup to the frozen A4b checks. No production lattice is solved.
"""
import argparse
import hashlib
import json
from pathlib import Path

import numpy as np

from a4b_structural_checks import BETA, R, spectral, thermal_model, direct_integral


def run():
    omega = 2 * np.pi / BETA
    energies, vectors, probabilities = np.zeros(3), np.eye(3), np.ones(3) / 3
    k0 = spectral(energies, vectors, probabilities, R, 0)
    kw = spectral(energies, vectors, probabilities, R, omega)
    assert abs(k0 - 4 * BETA / 3) < 1e-13
    assert abs(kw) < 1e-13
    assert abs(direct_integral(energies, vectors, R, 0) - k0) < 1e-12
    assert abs(direct_integral(energies, vectors, R, omega) - kw) < 1e-12
    _, energies, vectors, probabilities, rs, _ = thermal_model(3, [])
    a = sum(rs)
    bc = sum(np.cos(2 * np.pi * i / 3) * rs[i] for i in range(3))
    bs = sum(np.sin(2 * np.pi * i / 3) * rs[i] for i in range(3))
    assert np.linalg.norm(bc) > 1 and np.linalg.norm(bs) > 1
    chi = spectral(energies, vectors, probabilities, a, 0) / 3
    fc = spectral(energies, vectors, probabilities, bc, 0) / 3
    fs = spectral(energies, vectors, probabilities, bs, 0) / 3
    assert abs(fc - chi / 2) < 1e-13 and abs(fs - chi / 2) < 1e-13
    errors = [abs(spectral(energies, vectors, probabilities, b, 0)
                  - direct_integral(energies, vectors, b, 0)) for b in [bc, bs]]
    assert max(errors) < 2e-11
    return {'scope': 'Additional tiny fixtures only; N100 interacting answer remains uncomputed.',
            'production_problem_solved': False,
            'zero_H_off_diagonal_degeneracy': {'dimension': 3, 'K0': k0,
                'expected_K0': 4 * BETA / 3, 'K_nonzero_frequency': kw},
            'three_decoupled_sites_both_spatial_modes': {'dimension': 27,
                'chi': chi, 'cos_contribution': fc, 'sin_contribution': fs,
                'sum_matches_chi': bool(abs(fc + fs - chi) < 1e-13),
                'spectral_vs_quadrature_max_error': max(errors)}}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    value = run()
    base = Path(__file__).resolve().parent
    value['source_sha256'] = {n: hashlib.sha256((base / n).read_bytes()).hexdigest()
                              for n in ['a4b_structural_checks.py', 'a4b_structural_followup.py']}
    args.output.write_text(json.dumps(value, indent=2) + '\n')
    print(json.dumps(value, indent=2))
