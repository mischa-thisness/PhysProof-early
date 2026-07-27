#!/usr/bin/env python3
"""exposition-channel.py — measure the exposition channel on the PhysProof corpus.

*Proof Indigestion, Compiled* (Papers/proof-indigestion/) §7 proves that a
proof's DIFFICULTY PROFILE `d` and a writeup's APPARENT-difficulty profile `a`
determine a reader's attention cost as the cross-entropy `H(d,a)`, that the
excess over the optimum is exactly `D_KL(d‖a)` nats, and that a flattened
writeup costs `log n` for every `d`. §12 then says plainly:

    "Building an instrument that estimates d for a real proof would be a
     genuine research problem, and is not attempted here."

This is that instrument, at the crudest honest resolution. A FILE is the proof;
its DECLARATIONS are the steps.

    d  — where the difficulty actually was
    a  — where the writing spends its words (docstring characters)

Two independent difficulty proxies are computed, because neither is good:

    attempts  recorded proof attempts from .sorry-db. Direct evidence of
              struggle, but only exists for declarations that were once open,
              and 81% of those record exactly one attempt — so d is close to
              uniform for most files and the signal lives in a thin tail.
    prooflen  non-blank lines of the proof body. Available for every
              declaration, but measures how much WORK a step took, which is
              related to but not the same as where a READER's difficulty lies.

Neither proxy is validated against anything. They are reported side by side so
that agreement is evidence and disagreement is a finding.

THE NULL MATTERS MORE THAN THE NUMBER. A raw `D_KL(d‖a)` is uninterpretable —
any two profiles differ. The question is whether the docstrings carry
information about difficulty AT ALL, so for each file we permute `a` across its
declarations many times and compare the observed divergence to that null. If
observed ≈ null, the writing is informationless about difficulty — which is
exactly `flattening_carries_no_signal`, measured rather than assumed.

Usage:
    python3 scripts/exposition-channel.py                 # measure + write report
    python3 scripts/exposition-channel.py --top 20        # show N worst files
    python3 scripts/exposition-channel.py --proxy attempts|prooflen|both
    python3 scripts/exposition-channel.py --self-test     # unit tests (exit 0/2)
"""

from __future__ import annotations

import argparse
import json
import math
import os
import random
import re
import sys
from datetime import datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(ROOT, "PhysProof")
SORRY_DB = os.path.join(ROOT, ".sorry-db")
OUT_JSON = os.path.join(ROOT, ".exposition-channel.json")
OUT_MD = os.path.join(ROOT, "reports")

# Deterministic: the permutation null must be reproducible across runs, or the
# number in the paper cannot be checked by anyone else.
SEED = 20260726
N_PERMUTATIONS = 400
MIN_DECLS = 3          # a "proof" needs at least three steps to have a profile
SMOOTHING = 1.0        # additive smoothing, in characters, so `a` has full support

DECL_RE = re.compile(
    r'^(?:(?:private|protected|noncomputable|partial|unsafe)\s+)*'
    r'(theorem|lemma|def|abbrev|instance|structure|class)\s+'
    r'([A-Za-z_Α-ω][A-Za-z0-9_.\'₀-₉Α-ω]*)',
    re.MULTILINE)


# ── Extraction ────────────────────────────────────────────────

def _docstring_chars_before(lines, decl_idx):
    """Characters in the `/-- ... -/` docstring immediately preceding a decl.

    Attribute-only lines (`@[simp]`) and blank lines are skipped; anything else
    means the declaration has no docstring of its own.
    """
    i = decl_idx - 1
    while i >= 0:
        s = lines[i].strip()
        if not s or s.startswith('@['):
            i -= 1
            continue
        break
    if i < 0 or not lines[i].strip().endswith('-/'):
        return 0
    # Walk back to the opening `/--`.
    end = i
    while i >= 0 and '/--' not in lines[i]:
        i -= 1
    if i < 0:
        return 0
    body = '\n'.join(lines[i:end + 1])
    body = body.replace('/--', '').replace('-/', '')
    return len(re.sub(r'\s+', ' ', body).strip())


def _proof_body_lines(lines, decl_idx):
    """Non-blank, non-comment lines from a declaration until the next one."""
    n = 0
    for j in range(decl_idx, len(lines)):
        if j > decl_idx and DECL_RE.match(lines[j]):
            break
        s = lines[j].strip()
        if not s or s.startswith('--') or s.startswith('/-'):
            continue
        n += 1
    return n


def extract_declarations(lean_dir):
    """[{file, name, docchars, prooflen, line}] for every declaration."""
    out = []
    for root, _, files in os.walk(lean_dir):
        for f in sorted(files):
            if not f.endswith('.lean'):
                continue
            path = os.path.join(root, f)
            rel = os.path.relpath(path, ROOT)
            try:
                with open(path) as fh:
                    text = fh.read()
            except (IOError, UnicodeDecodeError):
                continue
            lines = text.split('\n')
            for idx, line in enumerate(lines):
                m = DECL_RE.match(line)
                if not m:
                    continue
                out.append({
                    'file': rel,
                    'name': m.group(2),
                    'kind': m.group(1),
                    'line': idx + 1,
                    'docchars': _docstring_chars_before(lines, idx),
                    'prooflen': _proof_body_lines(lines, idx),
                })
    return out


def load_attempts(sorry_db):
    """(file, decl_name) -> recorded attempts, for entries that have any."""
    if not os.path.exists(sorry_db):
        return {}
    with open(sorry_db) as fh:
        db = json.load(fh)
    att = {}
    for s in db.get('sorrys', []):
        n = s.get('attempts')
        if not isinstance(n, int) or n <= 0:
            continue
        decl = s.get('decl_name') or ''
        if not decl:
            # `name` is like "theorem foo"; take the last token.
            decl = (s.get('name') or '').split()[-1] if s.get('name') else ''
        if decl:
            att[(s.get('file', ''), decl)] = n
    return att


# ── The information theory ────────────────────────────────────

def normalize(weights, smoothing=0.0):
    """Weights -> a full-support probability vector."""
    w = [max(0.0, float(x)) + smoothing for x in weights]
    total = sum(w)
    if total <= 0:
        return [1.0 / len(w)] * len(w)
    return [x / total for x in w]


def entropy(p):
    return -sum(x * math.log(x) for x in p if x > 0)


def cross_entropy(d, a):
    return -sum(di * math.log(ai) for di, ai in zip(d, a) if ai > 0)


def kl(d, a):
    return cross_entropy(d, a) - entropy(d)


def permutation_null(d, a, n_perm=N_PERMUTATIONS, seed=SEED):
    """Mean D_KL when `a` is shuffled across the same steps.

    This is the "the writing knows nothing about the difficulty" baseline. It
    is NOT the flat baseline `log n` — shuffling preserves the shape of the
    emphasis and destroys only its alignment, which is exactly the hypothesis
    under test.
    """
    rng = random.Random(seed)
    shuffled = list(a)
    total = 0.0
    for _ in range(n_perm):
        rng.shuffle(shuffled)
        total += kl(d, shuffled)
    return total / n_perm


# ── Measurement ───────────────────────────────────────────────

def measure(proxy='attempts', min_decls=MIN_DECLS):
    decls = extract_declarations(LEAN_DIR)
    attempts = load_attempts(SORRY_DB)

    by_file = {}
    for dcl in decls:
        key = (dcl['file'], dcl['name'])
        dcl['attempts'] = attempts.get(key, 0)
        by_file.setdefault(dcl['file'], []).append(dcl)

    rows = []
    for fname, items in sorted(by_file.items()):
        if proxy == 'attempts':
            usable = [i for i in items if i['attempts'] > 0]
            weights = [i['attempts'] for i in usable]
        else:
            usable = [i for i in items if i['prooflen'] > 0]
            weights = [i['prooflen'] for i in usable]
        if len(usable) < min_decls:
            continue
        if len(set(weights)) == 1:
            # A flat difficulty profile makes D_KL(d‖a) minimal at a = uniform
            # regardless of the writing; there is nothing to detect. Excluded,
            # and counted, rather than silently averaged in.
            rows.append({'file': fname, 'n': len(usable), 'degenerate': True})
            continue
        d = normalize(weights)
        a = normalize([i['docchars'] for i in usable], smoothing=SMOOTHING)
        obs = kl(d, a)
        null = permutation_null(d, a)
        flat = math.log(len(usable)) - entropy(d)   # excess of a flat writeup
        rows.append({
            'file': fname,
            'n': len(usable),
            'degenerate': False,
            'H_d': entropy(d),
            'log_n': math.log(len(usable)),
            'kl_observed': obs,
            'kl_null_mean': null,
            'kl_flat': flat,
            'signal': null - obs,          # >0 ⇒ the writing beats chance
            'undocumented': sum(1 for i in usable if i['docchars'] == 0),
        })

    live = [r for r in rows if not r['degenerate']]
    degenerate = [r for r in rows if r['degenerate']]
    total_n = sum(r['n'] for r in live)
    agg = {
        'proxy': proxy,
        'files_measured': len(live),
        'files_degenerate': len(degenerate),
        'declarations': total_n,
        # Weighted by step count: a 20-step file should count more than a 3-step one.
        'kl_observed_mean': (sum(r['kl_observed'] * r['n'] for r in live) / total_n) if total_n else 0.0,
        'kl_null_mean': (sum(r['kl_null_mean'] * r['n'] for r in live) / total_n) if total_n else 0.0,
        'kl_flat_mean': (sum(r['kl_flat'] * r['n'] for r in live) / total_n) if total_n else 0.0,
        'files_beating_null': sum(1 for r in live if r['signal'] > 0),
        'files_worse_than_null': sum(1 for r in live if r['signal'] <= 0),
        'undocumented_declarations': sum(r['undocumented'] for r in live),
    }
    return agg, rows


def render(agg, rows, top=12):
    live = sorted((r for r in rows if not r['degenerate']),
                  key=lambda r: -r['kl_observed'])
    L = []
    L.append(f"# Exposition-channel measurement — proxy `{agg['proxy']}`\n")
    L.append(f"Files measured: **{agg['files_measured']}** "
             f"({agg['files_degenerate']} excluded as degenerate: flat difficulty "
             f"profile, nothing to detect)  ")
    L.append(f"Declarations: **{agg['declarations']}**, of which "
             f"**{agg['undocumented_declarations']}** carry no docstring\n")
    L.append("| quantity | nats/step | reading |")
    L.append("|---|---|---|")
    L.append(f"| `D_KL(d‖a)` observed | **{agg['kl_observed_mean']:.4f}** | "
             f"what the docstrings actually cost a reader above the optimum |")
    L.append(f"| `D_KL(d‖a)` shuffled | {agg['kl_null_mean']:.4f} | "
             f"same emphasis, alignment destroyed |")
    L.append(f"| flat-writeup excess | {agg['kl_flat_mean']:.4f} | "
             f"`log n − H(d)`: saying nothing at all |")
    signal = agg['kl_null_mean'] - agg['kl_observed_mean']
    vs_flat = agg['kl_observed_mean'] - agg['kl_flat_mean']
    L.append("")
    if signal > 0:
        L.append(f"**Signal: {signal:+.4f} nats/step.** The docstrings sit "
                 f"*below* the shuffled baseline, so their emphasis carries real "
                 f"information about where the difficulty is. They are not noise.")
    else:
        L.append(f"**Signal: {signal:+.4f} nats/step.** The docstrings do no "
                 f"better than the same words attached to the wrong steps — "
                 f"informationless about difficulty, which is "
                 f"`flattening_carries_no_signal` measured rather than assumed.")
    L.append("")
    if vs_flat > 0:
        L.append(f"**But worse than silence: {vs_flat:+.4f} nats/step above the "
                 f"flat baseline.** A reader who followed our docstrings' emphasis "
                 f"paid MORE than a reader who was told nothing and fell back on a "
                 f"uniform prior. Informative and misallocated at the same time — "
                 f"the `misleading_worse_than_flat` regime, measured.")
    else:
        L.append(f"**And better than silence: {vs_flat:+.4f} nats/step against the "
                 f"flat baseline.** The emphasis is not merely informative, it is "
                 f"well enough aligned to beat saying nothing.")
    L.append("")
    L.append(f"CAVEAT ON THE FLAT COMPARISON. `flat` is only "
             f"{agg['kl_flat_mean']:.4f} nats/step because the difficulty profile "
             f"is itself close to uniform (that number IS `log n − H(d)`, the "
             f"distance from `d` to uniform). When `d` is near-uniform a flat "
             f"writeup is near-optimal almost by construction, so 'worse than "
             f"flat' is a weaker verdict than it sounds. The shuffled baseline is "
             f"the load-bearing comparison; the flat one is context.")
    L.append(f"\nPer-file split: {agg['files_beating_null']} beat the shuffled "
             f"baseline, {agg['files_worse_than_null']} do not.\n")
    L.append(f"## Worst {min(top, len(live))} files by observed divergence\n")
    L.append("| file | steps | `D_KL` obs | shuffled | flat | signal | undoc |")
    L.append("|---|---|---|---|---|---|---|")
    for r in live[:top]:
        L.append(f"| `{r['file'].replace('PhysProof/', '')}` | {r['n']} | "
                 f"{r['kl_observed']:.3f} | {r['kl_null_mean']:.3f} | "
                 f"{r['kl_flat']:.3f} | {r['signal']:+.3f} | {r['undocumented']} |")
    L.append("\n### How to read this\n")
    L.append("A high `D_KL` is not automatically a defect: a file whose hardest "
             "step is genuinely short to state will score badly and be fine. "
             "What is actionable is a high observed divergence *together with* a "
             "negative signal — the words are there, and they are pointed at the "
             "wrong steps.\n")
    L.append("### What this does not measure\n")
    L.append("- `attempts` counts *recorded* attempts, which depends on session "
             "logging discipline, not intrinsic difficulty. 81% of measurable "
             "declarations record exactly one.\n"
             "- `prooflen` measures work done, not where a reader's confusion "
             "lands.\n"
             "- Docstring characters are a proxy for emphasis that cannot "
             "distinguish a long *statement* from a long *explanation*.\n"
             "- Only declarations that once carried a `sorry` have attempt data, "
             "so the `attempts` corpus is selected for difficulty.\n"
             "- Neither proxy has been validated against a human judgement of "
             "where a proof is hard. That validation is the actual research "
             "problem; this is an instrument, not an answer.\n")
    return '\n'.join(L)


# ── Self-test ─────────────────────────────────────────────────

def _self_test():
    fails = []

    def check(name, cond):
        if not cond:
            fails.append(name)

    # Gibbs: cross-entropy is minimised at a = d, and D_KL is then 0.
    d = normalize([3, 1, 1])
    check('kl self is zero', abs(kl(d, d)) < 1e-12)
    check('cross-entropy self equals entropy',
          abs(cross_entropy(d, d) - entropy(d)) < 1e-12)
    # Gibbs inequality on a mismatched pair.
    a = normalize([1, 1, 3])
    check('kl nonneg', kl(d, a) > 0)
    # Flat writeup costs log n whatever d is (the readingCost_flat theorem).
    n = 4
    flat = [1.0 / n] * n
    for w in ([1, 2, 3, 4], [10, 1, 1, 1], [1, 1, 1, 1]):
        p = normalize(w)
        check(f'flat costs log n for {w}',
              abs(cross_entropy(p, flat) - math.log(n)) < 1e-12)
    # Permutation null is deterministic across calls.
    d2, a2 = normalize([5, 2, 1, 1]), normalize([1, 1, 2, 6])
    check('null deterministic',
          permutation_null(d2, a2, 50) == permutation_null(d2, a2, 50))
    # Smoothing gives full support, so cross-entropy stays finite.
    a3 = normalize([0, 0, 5], smoothing=SMOOTHING)
    check('smoothing gives full support', all(x > 0 for x in a3))
    check('finite cost under smoothing', math.isfinite(cross_entropy(normalize([1, 1, 1]), a3)))
    # Docstring extraction.
    src = ['/-- A docstring with words. -/', 'theorem foo : True := trivial', '']
    check('docstring measured', _docstring_chars_before(src, 1) > 10)
    check('no docstring measured zero', _docstring_chars_before(['theorem b : True := trivial'], 0) == 0)

    if fails:
        print('exposition-channel self-test: FAILED')
        for f in fails:
            print(f'  ✗ {f}')
        return 2
    print('exposition-channel self-test: 11/11 OK')
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--proxy', choices=['attempts', 'prooflen', 'both'], default='both')
    ap.add_argument('--top', type=int, default=12)
    ap.add_argument('--self-test', action='store_true')
    ap.add_argument('--no-write', action='store_true')
    args = ap.parse_args()

    if args.self_test:
        sys.exit(_self_test())

    proxies = ['attempts', 'prooflen'] if args.proxy == 'both' else [args.proxy]
    payload = {'generated': datetime.now().isoformat(timespec='seconds'),
               'seed': SEED, 'permutations': N_PERMUTATIONS,
               'min_declarations': MIN_DECLS, 'measurements': {}}
    for pr in proxies:
        agg, rows = measure(pr)
        payload['measurements'][pr] = {'aggregate': agg, 'files': rows}
        print(render(agg, rows, top=args.top))
        print()
        if not args.no_write:
            os.makedirs(OUT_MD, exist_ok=True)
            stamp = datetime.now().strftime('%Y%m%d')
            path = os.path.join(OUT_MD, f'exposition-channel-{pr}-{stamp}.md')
            with open(path, 'w') as fh:
                fh.write(render(agg, rows, top=40))
            print(f"  → wrote {os.path.relpath(path, ROOT)}\n")

    if not args.no_write:
        with open(OUT_JSON, 'w') as fh:
            json.dump(payload, fh, indent=2)
        print(f"→ wrote {os.path.relpath(OUT_JSON, ROOT)}")


if __name__ == '__main__':
    main()
