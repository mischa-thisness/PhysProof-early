#!/usr/bin/env python3
"""Tiny-system checks of A4b estimators; NOT the requested 100-qutrit answer.

This uses only the official solver prompt/public paper's model. The production
thermal problem is not simulated here. Small graphs validate normalization,
parity, spectral degeneracies and the analyst's proposed transformed basis.
"""
import argparse
import json
from pathlib import Path

import numpy as np
from scipy.linalg import eigh, expm


Q = np.array([[0, 0.5, 0], [0.5, 0, 1], [0, 1, 0]], dtype=float)
R = np.array([[0, 1, 0], [1, 0, 1], [0, 1, 0]], dtype=float)
P = np.diag([0.0, 0.0, 1.0])
MU, BETA = 6.41, 10.0


def embed(a, i, n):
    result = np.ones((1, 1))
    for j in range(n):
        result = np.kron(result, a if i == j else np.eye(3))
    return result


def thermal_model(n, bonds):
    qs = [embed(Q, i, n) for i in range(n)]
    rs = [embed(R, i, n) for i in range(n)]
    h = -MU * sum(embed(P, i, n) for i in range(n))
    for i, j, coupling in bonds:
        h -= coupling * qs[i] @ qs[j]
    energies, vectors = eigh(h)
    energies -= energies.min()
    weights = np.exp(-BETA * energies)
    weights /= weights.sum()
    parity = np.ones((1, 1))
    for _ in range(n):
        parity = np.kron(parity, np.diag([1.0, -1.0, 1.0]))
    return h, energies, vectors, weights, rs, parity


def spectral(energies, vectors, weights, b, omega):
    transformed = vectors.T @ b @ vectors
    gap = energies[None, :] - energies[:, None]
    difference = weights[:, None] - weights[None, :]
    if omega == 0:
        same = np.abs(gap) < 1e-10
        kernel = np.divide(difference, gap, out=np.zeros_like(gap), where=~same)
        kernel[same] = np.broadcast_to(BETA * weights[:, None], gap.shape)[same]
    else:
        kernel = difference * gap / (gap * gap + omega * omega)
    return float(np.sum(np.abs(transformed) ** 2 * kernel))


def direct_integral(energies, vectors, b, omega):
    transformed_sq = np.abs(vectors.T @ b @ vectors) ** 2
    z = np.exp(-BETA * energies).sum()
    nodes, weights = np.polynomial.legendre.leggauss(256)
    result = 0.0
    for tau, weight in zip((nodes + 1) * BETA / 2, weights * BETA / 2):
        thermal = np.exp(-(BETA - tau) * energies[:, None] - tau * energies[None, :])
        result += weight * np.cos(omega * tau) * np.sum(thermal * transformed_sq) / z
    return float(result)


def log_partition(h, field, b):
    energies = eigh(h - field * b, eigvals_only=True)
    smallest = energies.min()
    return float(-BETA * smallest + np.log(np.exp(-BETA * (energies - smallest)).sum()))


def static_source_estimator(h, b, n, field):
    return (log_partition(h, field, b) + log_partition(h, -field, b)
            - 2 * log_partition(h, 0, b)) / (BETA * n * field * field)


def time_source_estimator(h, b, n, field, slices):
    # Midpoint time dependence with exact exponential per interval; this checks
    # the source derivative's factor2, not a production worldline algorithm.
    h = h - np.eye(len(h)) * eigh(h, eigvals_only=True).min()
    delta = BETA / slices
    omega = 2 * np.pi / BETA
    def log_z(amplitude):
        product = np.eye(len(h))
        for k in range(slices):
            source = amplitude * np.cos(omega * delta * (k + 0.5))
            product = expm(-delta * (h - source * b)) @ product
        return float(np.log(np.trace(product)))
    return 2 * (log_z(field) + log_z(-field) - 2 * log_z(0)) / (BETA * n * field * field)


def run():
    u = np.array([[1 / np.sqrt(10), 1 / np.sqrt(10), -2 / np.sqrt(5)],
                  [1 / np.sqrt(2), -1 / np.sqrt(2), 0],
                  [2 / np.sqrt(10), 2 / np.sqrt(10), 1 / np.sqrt(5)]])
    c = np.array([np.sqrt(2 / 5), np.sqrt(2 / 5), 1 / np.sqrt(5)])
    expected_r = np.array([[3 / np.sqrt(5), 0, -1 / np.sqrt(10)],
                           [0, -3 / np.sqrt(5), 1 / np.sqrt(10)],
                           [-1 / np.sqrt(10), 1 / np.sqrt(10), 0]])
    basis_errors = {'orthogonality': float(np.max(np.abs(u.T @ u - np.eye(3)))),
                    'Q_diagonalization': float(np.max(np.abs(u.T @ Q @ u - np.sqrt(5) / 2 * np.diag([1, -1, 0])))),
                    'P_rank_one': float(np.max(np.abs(u.T @ P @ u - np.outer(c, c)))),
                    'R_transform': float(np.max(np.abs(u.T @ R @ u - expected_r))),
                    'temporal_transfer': float(np.max(np.abs(expm(0.1 * MU * u.T @ P @ u)
                        - np.eye(3) - np.expm1(0.1 * MU) * np.outer(c, c))))}
    assert max(basis_errors.values()) < 2e-14
    omega = 2 * np.pi / BETA
    checks = []
    for n, bonds in [(1, []), (2, []), (2, [(0, 1, 1.0)])]:
        h, energies, vectors, weights, rs, parity = thermal_model(n, bonds)
        a = sum(rs)
        bc = sum(np.cos(2 * np.pi * i / n) * rs[i] for i in range(n))
        bs = sum(np.sin(2 * np.pi * i / n) * rs[i] for i in range(n))
        chi = spectral(energies, vectors, weights, a, 0) / n
        ft = spectral(energies, vectors, weights, a, omega) / n
        fx = (spectral(energies, vectors, weights, bc, 0)
              + spectral(energies, vectors, weights, bs, 0)) / n
        error = max(abs(spectral(energies, vectors, weights, b, w)
                        - direct_integral(energies, vectors, b, w))
                    for b in [a, bc, bs] for w in [0, omega])
        assert error < 2e-11
        assert np.max(np.abs(parity @ h - h @ parity)) == 0
        assert max(np.max(np.abs(parity @ r + r @ parity)) for r in rs) == 0
        assert np.min(-h) >= 0
        assert -1e-12 <= min(fx, ft) <= max(fx, ft) <= chi + 1e-12 <= 2 * BETA * n + 1e-12
        if not bonds:
            e = np.exp(-BETA * MU)
            analytic_chi = (2 * BETA * e + 2 * (1 - e) / MU) / (1 + 2 * e)
            analytic_ft = 2 * MU * (1 - e) / ((MU * MU + omega * omega) * (1 + 2 * e))
            assert abs(chi - analytic_chi) < 2e-13 and abs(ft - analytic_ft) < 2e-13
        source_errors = [abs(static_source_estimator(h, a, n, field) - chi)
                         for field in [0.002, 0.001]]
        assert source_errors[-1] < 1e-6
        temporal = [time_source_estimator(h, a, n, 0.001, slices) for slices in [40, 80, 160]]
        assert abs(temporal[-1] - ft) < abs(temporal[0] - ft)
        checks.append({'sites': n, 'Hilbert_dimension': 3 ** n, 'undirected_bonds': bonds,
                       'illustrative_graph_only': True, 'chi': chi, 'Ft': ft, 'Fx': fx,
                       'spectral_vs_quadrature_max_error': error,
                       'static_source_absolute_errors_h_002_001': source_errors,
                       'time_source_midpoint_40_80_160': temporal,
                       'time_source_final_absolute_error': abs(temporal[-1] - ft)})
    # Deliberately diagonal observable checks the degenerate contribution,
    # which vanishes at nonzero Matsubara frequency but not at zero frequency.
    h, energies, vectors, weights, _, _ = thermal_model(1, [])
    b = np.eye(3)
    assert abs(spectral(energies, vectors, weights, b, 0) - BETA) < 1e-13
    assert abs(spectral(energies, vectors, weights, b, omega)) < 1e-13
    return {'scope': 'Small-graph estimator and basis checks only; N100 numerical triple uncomputed.',
            'production_problem_solved': False, 'mu': MU, 'beta': BETA,
            'basis_errors': basis_errors, 'degenerate_zero_frequency_check': 'passed',
            'checks': checks}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    value = run()
    args.output.write_text(json.dumps(value, indent=2) + '\n')
    print(json.dumps(value, indent=2))
