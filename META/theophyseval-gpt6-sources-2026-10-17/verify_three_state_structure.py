"""Tiny exact matrix checks only; no interacting-lattice calculation or QMC."""

from fractions import Fraction as F
import json
import math


# Q(sqrt(2),sqrt(5)); coefficient masks represent 1,sqrt(2),sqrt(5),sqrt(10).
def scalar(value=0, mask=0):
    return tuple(F(value) if i == mask else F(0) for i in range(4))


def add(x, y):
    return tuple(a + b for a, b in zip(x, y))


def mul(x, y):
    result = [F(0)] * 4
    for i, a in enumerate(x):
        for j, b in enumerate(y):
            factor = (2 if i & j & 1 else 1) * (5 if i & j & 2 else 1)
            result[i ^ j] += a * b * factor
    return tuple(result)


def matmul(a, b):
    return [[sum_field(mul(x, y) for x, y in zip(row, col))
             for col in zip(*b)] for row in a]


def sum_field(values):
    result = scalar()
    for value in values:
        result = add(result, value)
    return result


def transpose(a):
    return list(map(list, zip(*a)))


def diagonal(values):
    return [[values[i] if i == j else scalar() for j in range(3)] for i in range(3)]


def scale(a, value):
    return [[mul(x, value) for x in row] for row in a]


def check():
    z = scalar()
    one = scalar(1)
    v = [[scalar(F(1, 10), 3), scalar(F(1, 10), 3), scalar(F(-2, 5), 2)],
         [scalar(F(1, 2), 1), scalar(F(-1, 2), 1), z],
         [scalar(F(1, 5), 3), scalar(F(1, 5), 3), scalar(F(1, 5), 2)]]
    q = [[z, scalar(F(1, 2)), z], [scalar(F(1, 2)), z, one], [z, one, z]]
    r = [[z, one, z], [one, z, one], [z, one, z]]
    projector = diagonal([z, z, one])
    identity = diagonal([one] * 3)
    c = [[scalar(F(1, 5), 3)], [scalar(F(1, 5), 3)], [scalar(F(1, 5), 2)]]
    rp = [[scalar(F(3, 5), 2), z, scalar(F(-1, 10), 3)],
          [z, scalar(F(-3, 5), 2), scalar(F(1, 10), 3)],
          [scalar(F(-1, 10), 3), scalar(F(1, 10), 3), z]]
    parity = diagonal([one, scalar(-1), one])
    checks = {
        "basis_is_orthogonal": matmul(transpose(v), v) == identity,
        "Q_transformation": matmul(matmul(transpose(v), q), v) == diagonal(
            [scalar(F(1, 2), 2), scalar(F(-1, 2), 2), z]),
        "R_transformation": matmul(matmul(transpose(v), r), v) == rp,
        "P_over_mu_transformation": matmul(matmul(transpose(v), projector), v) == matmul(c, transpose(c)),
        "c_normalized": matmul(transpose(c), c) == [[one]],
        "Q_parity_odd": matmul(matmul(parity, q), parity) == scale(q, scalar(-1)),
        "R_parity_odd": matmul(matmul(parity, r), parity) == scale(r, scalar(-1)),
        "P_parity_even": matmul(matmul(parity, projector), parity) == projector,
        "R_cubic_identity": matmul(matmul(r, r), r) == scale(r, scalar(2)),
    }
    assert all(checks.values()), checks
    beta, mu = 10.0, 6.41
    exp_minus = math.exp(-beta * mu)
    omega = 2 * math.pi / beta
    chi = (2 * beta * exp_minus + 2 * (1 - exp_minus) / mu) / (1 + 2 * exp_minus)
    ft = 2 * mu * (1 - exp_minus) / ((1 + 2 * exp_minus) * (mu * mu + omega * omega))
    return {"scope": "Exact 3x3 algebra over rational radical coefficients; floating-point decoupled-limit smoke only.",
            "checks": checks, "hilbert_dimension": 3**100,
            "J0_only_not_requested_J1_answer": [chi, chi, ft],
            "J1_numerical_triple": None, "qmc_run": False,
            "lean_checked": False, "official_grader_or_results_read": False}


if __name__ == "__main__":
    print(json.dumps(check(), indent=2))
