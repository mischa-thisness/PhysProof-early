#!/usr/bin/env python3
"""zero-consumer-scan.py — which declarations in a list have no CODE uses?

WHY THIS EXISTS AS A SCRIPT (s902). Three ad-hoc versions of this question were
written in one session and all three over-reported deletability:

  1. a grep with a hand-rolled "is this line a comment?" test — missed every name
     mentioned inside a docstring that opened a few hundred characters earlier,
     reporting 7 of 15;
  2. a comment-stripping version that excluded dot-preceded matches (to avoid
     qualified names of other declarations) — which also excludes every
     `E.foo` / `Namespace.foo` USE;
  3. the same version with a "bare name on its own line" filter meant to skip the
     acknowledged-carrier list in `PhysProof.lean` — which also skips every
     term-mode proof line that APPLIES the declaration at the start of a line,
     the single most common shape in this codebase.

Every one of those failures was in the flattering direction: they said "unused",
which invites deletion. The Lean build caught (3); nothing but the build would
have caught it. Treat this script's output as a hypothesis to be tested by
deletion, never as a licence.

AND THE FINDING THAT MATTERS MORE THAN THE COUNT: zero consumers is evidence of
deadness for an INTERMEDIATE lemma and is the EXPECTED STATE for a TERMINAL one.
The s902 run returned `stones_theorem_forward` and the two `spectralGenerator`
theorems — Clay-road spine results. Never automate this into a deletion.

Usage:
    python3 scripts/zero-consumer-scan.py NAME [NAME ...]
    python3 scripts/zero-consumer-scan.py --carriers   # read .warrant-empty-report.json
    python3 scripts/zero-consumer-scan.py --self-test
"""
import json, io, re, os, sys

ROOT = 'PhysProof'
ACK_FILE = 'PhysProof.lean'   # the only file with bare-name declaration lists


def strip_comments(src: str) -> str:
    """Blank Lean comment content, preserving line structure."""
    out = []
    i, n, depth, line_comment = 0, len(src), 0, False
    while i < n:
        c = src[i]
        if line_comment:
            out.append(c if c == '\n' else ' ')
            if c == '\n':
                line_comment = False
            i += 1
            continue
        if depth > 0:
            if src.startswith('/-', i):
                depth += 1; out.append('  '); i += 2; continue
            if src.startswith('-/', i):
                depth -= 1; out.append('  '); i += 2; continue
            out.append('\n' if c == '\n' else ' '); i += 1; continue
        if src.startswith('--', i):
            line_comment = True; out.append('  '); i += 2; continue
        if src.startswith('/-', i):
            depth = 1; out.append('  '); i += 2; continue
        out.append(c); i += 1
    return ''.join(out)


def _def_re(nm):
    return re.compile(
        r'^\s*(@\[[^\]]*\]\s*)?(private\s+|protected\s+|noncomputable\s+)*'
        r'(theorem|lemma|def|abbrev|instance|axiom|structure)\s+' + re.escape(nm) + r'\b')


_GUARD = re.compile(r'^\s*assert_[A-Za-z_]+\b')


def uses(nm, stripped):
    """Lines that USE `nm`. Dot-notation counts; a bare name alone on a line in
    the acknowledged-list file does not."""
    hits = []
    # NOTE: no negative lookbehind on '.', so `E.nm` and `NS.nm` are counted.
    pat = re.compile(r'(?<![A-Za-z0-9_\'])' + re.escape(nm) + r'(?![A-Za-z0-9_\'])')
    for path, src in stripped.items():
        for m in pat.finditer(src):
            ls = src.rfind('\n', 0, m.start()) + 1
            le = src.find('\n', m.start())
            le = le if le != -1 else len(src)
            line = src[ls:le]
            if _def_re(nm).match(line):
                continue
            if _GUARD.match(line):
                continue
            # bare-name list entry: ONLY in the acknowledged-list file, and the
            # line must be nothing but the (possibly qualified) name.
            if path.endswith(ACK_FILE) and re.fullmatch(r'\s*[A-Za-z0-9_.\']+\s*', line):
                continue
            hits.append((path, src[:m.start()].count('\n') + 1, line.strip()))
    return hits


def load_sources():
    out = {}
    for root, _, fs in os.walk(ROOT):
        for f in fs:
            if f.endswith('.lean'):
                p = os.path.join(root, f)
                out[p] = strip_comments(io.open(p, encoding='utf-8').read())
    return out


def self_test() -> int:
    """Each case is a shape a previous version of this scanner got wrong."""
    cases = [
        ("docstring mention is not a use",
         "/-- see `foo` for details -/\ntheorem bar : True := trivial\n", 0),
        ("line comment mention is not a use",
         "-- foo does the work\ntheorem bar : True := trivial\n", 0),
        ("nested block comment is not a use",
         "/- outer /- inner foo -/ still comment -/\ntheorem bar : True := trivial\n", 0),
        ("dot notation IS a use",
         "theorem bar : True := E.foo x\n", 1),
        ("qualified name IS a use",
         "theorem bar : True := Namespace.foo x\n", 1),
        ("term-mode application at line start IS a use",
         "theorem bar : True :=\n    foo E f C\n", 1),
        ("the definition site is not a use",
         "private theorem foo (x : Nat) : True := trivial\n", 0),
        ("an assert guard is not a use",
         "assert_no_sorry foo\n", 0),
        ("substring is not a use",
         "theorem bar : True := foo_bar x\n", 0),
    ]
    bad = 0
    for label, src, want in cases:
        got = len(uses('foo', {'t.lean': strip_comments(src)}))
        if got != want:
            print(f"  FAIL [{label}]: expected {want} use(s), got {got}")
            bad += 1
    if bad:
        print(f"zero-consumer-scan self-test: {bad}/{len(cases)} FAILED")
        return 1
    print(f"zero-consumer-scan self-test: {len(cases)} case(s) OK")
    return 0


def main():
    args = sys.argv[1:]
    if not args or args[0] == '--self-test':
        return self_test()
    if args[0] == '--carriers':
        d = json.load(io.open('.warrant-empty-report.json', encoding='utf-8'))
        names = [c['decl'].split('.0.')[-1].split('.')[-1]
                 for c in d['carriers'] if not c['is_refutation_artifact']]
    else:
        names = args
    stripped = load_sources()
    zero = []
    for nm in sorted(set(names)):
        h = uses(nm, stripped)
        if not h:
            zero.append(nm)
        else:
            print(f"{nm}: {len(h)} use(s) — e.g. {h[0][0]}:{h[0][1]}")
    print(f"\nZERO CODE USES ({len(zero)} of {len(set(names))}):")
    for nm in zero:
        print("  ", nm)
    print("\nNOT A LICENCE TO DELETE. Zero consumers is the EXPECTED state for a")
    print("terminal result. Read each against 'what is this declaration for?',")
    print("and let the build, not this script, be the check.")
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
