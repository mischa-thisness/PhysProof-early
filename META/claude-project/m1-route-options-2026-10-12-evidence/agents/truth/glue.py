"""Exact SU(2) Haar link integration for products of traces of words.

A term = (coef, [word, ...]); a word is a list of (link, +1/-1), read cyclically,
and stands for tr(product).  Rules (SU(2), fundamental, Haar):
  link appearing once / odd times in total      -> 0  (centre flip)
  tr(U X) tr(U^-1 Y)  -> 1/2 tr(X Y)
  tr(U X) tr(U Y)     -> 1/2 tr(X Y^-1)
  tr(U X U^-1 Y)      -> 1/2 tr(X) tr(Y)
  tr(U X U Y)         -> -1/2 tr(X Y^-1)
Empty word = tr(1) = 2.  Links that appear >= 4 times are left; the remaining
integral is estimated by Monte Carlo (or is empty -> exact)."""
from fractions import Fraction
import numpy as np
from lattice import qmul, qconj, haar

def inv(w):
    return [(e, -s) for (e, s) in reversed(w)]

def reduce_word(w):
    out = []
    for t in w:
        if out and out[-1][0] == t[0] and out[-1][1] == -t[1]:
            out.pop()
        else:
            out.append(t)
    # cyclic reduction
    while len(out) >= 2 and out[0][0] == out[-1][0] and out[0][1] == -out[-1][1]:
        out = out[1:-1]
    return out

def rotate_to(w, i):
    return w[i:] + w[:i]

def counts(words):
    c = {}
    for w in words:
        for e, s in w:
            c[e] = c.get(e, 0) + 1
    return c

def normalize(coef, words):
    ws = []
    for w in words:
        w = reduce_word(w)
        if not w:
            coef *= 2
        else:
            ws.append(w)
    return coef, ws

def glue_once(coef, words):
    """returns (coef, words, done_flag) ; coef==0 -> zero term"""
    c = counts(words)
    if any(v % 2 for v in c.values()):
        return Fraction(0), [], True
    two = [e for e, v in c.items() if v == 2]
    if not two:
        return coef, words, True
    e = two[0]
    occ = [(wi, i) for wi, w in enumerate(words) for i, (f, s) in enumerate(w) if f == e]
    (w1, i1), (w2, i2) = occ
    if w1 != w2:
        a = rotate_to(words[w1], i1)
        b = rotate_to(words[w2], i2)
        sa, sb = a[0][1], b[0][1]
        if sa == -1:  # make first occurrence +1 by inverting word (trace invariant for SU(2))
            a = rotate_to(inv(a), len(a) - 1)
            # after inversion the link sits at the end with +1; rotate to front
        if sb == -1:
            b = rotate_to(inv(b), len(b) - 1)
        assert a[0] == (e, 1) and b[0] == (e, 1), (a[0], b[0])
        X, Y = a[1:], b[1:]
        new = X + inv(Y)          # tr(UX)tr(UY) -> 1/2 tr(X Y^-1)
        rest = [w for k, w in enumerate(words) if k not in (w1, w2)]
        coef, ws = normalize(coef * Fraction(1, 2), rest + [new])
        return coef, ws, False
    w = rotate_to(words[w1], i1)
    if w[0][1] == -1:
        w = rotate_to(inv(w), len(w) - 1)
    assert w[0] == (e, 1)
    j = [k for k in range(1, len(w)) if w[k][0] == e][0]
    X, Y = w[1:j], w[j + 1:]
    rest = [ww for k, ww in enumerate(words) if k != w1]
    if w[j][1] == -1:            # tr(U X U^-1 Y) -> 1/2 tr X tr Y
        coef, ws = normalize(coef * Fraction(1, 2), rest + [X, Y])
    else:                        # tr(U X U Y) -> -1/2 tr(X Y^-1)
        coef, ws = normalize(coef * Fraction(-1, 2), rest + [X + inv(Y)])
    return coef, ws, False

def glue(coef, words):
    coef, words = normalize(Fraction(coef), words)
    while True:
        coef, words, done = glue_once(coef, words)
        if coef == 0 or done:
            return coef, words

def mc_value(coef, words, nsamp=2_000_000, seed=1, chunk=500_000):
    """E[ coef * prod tr(word) ] over remaining links."""
    if coef == 0:
        return 0.0, 0.0
    if not words:
        return float(coef), 0.0
    links = sorted({e for w in words for e, s in w})
    idx = {e: i for i, e in enumerate(links)}
    rng = np.random.default_rng(seed)
    acc = []
    done = 0
    while done < nsamp:
        n = min(chunk, nsamp - done)
        U = haar(rng, (n, len(links)))
        val = np.ones(n)
        for w in words:
            H = None
            for e, s in w:
                f = U[:, idx[e], :]
                if s == -1:
                    f = qconj(f)
                H = f if H is None else qmul(H, f)
            val *= 2 * H[:, 0]
        acc.append(val)
        done += n
    v = np.concatenate(acc) * float(coef)
    return v.mean(), v.std() / np.sqrt(len(v))
