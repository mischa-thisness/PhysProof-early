#!/usr/bin/env python3
"""detect-unrealized-clause.py — the eleventh rigor detector (session 859).

Asks: **does every enumerated clause in a structure's docstring have a
field behind it?**

Origin. `Pregeometry.FaithfulEmbedding` promises two conditions —

    1. The embedding preserves causal order
    2. The density of embedded points matches the spacetime volume

— and carries three fields, all three of which realise clause 1. Clause 2
has no field at all. That absence is why a target spacetime with
`volume ≡ 0` satisfies `FaithfulEmbedding`, why the s440 closure of
`bits_to_geometry_unconditional` could pick that witness, and why the
s647 audit had to disclose the vacuity in prose. One missing field, three
downstream findings.

What this is NOT. The first rule tried was arithmetic — flag when the
clause count exceeds the field count. Run against its own founding
instance it reads 2 claimed vs 3 fields and stays silent: the mismatch
was never a count. All the fields sit on one clause and the other is
empty. The signal is **lexical footprint**: does any field name or field
*type* mention what the clause is about?

    clause 1  order / causal / preserv…  ->  `order_preserving`,
                                             `M.causalOrder`   FOUND
    clause 2  density / volume           ->  (nothing)          MISSING

Deliberate limits, stated because a detector that oversells is the exact
failure this suite exists to catch:

* **Lexical, not semantic.** A field realising a clause under different
  vocabulary reads as missing. Every finding is a reading prompt, never a
  verdict — this ships report-form only, per the house
  never-gate-on-a-first-run rule.
* **Numbered clauses only.** Prose conditions with no `N.` marker are
  invisible. Narrowing to the explicit list is what keeps the false-
  positive rate readable.
* **Docstring-adjacent structures only.** A structure with no `/-- -/`
  above it is skipped, not flagged.

Suppression idiom: `unrealized-clause-by-design` in a comment within 4
lines above the `structure` line, for a docstring whose enumeration is
deliberately about something other than the fields (a proof sketch, a
physics recap, a list of downstream consumers).

CALIBRATION (first live run, s859)
----------------------------------
The house rule is that a new detector's first run measures the DETECTOR.
It did. Five mechanical bugs, each found by reading the hits rather than
the count, and the arc was 12 -> 8 -> 7 -> 4 -> 5 findings:

1. Field DOCSTRINGS were in the haystack, so clause 2 of the founding
   instance scored a hit on `embedding` from `/-- The embedding map -/`
   and the detector was silent on the one case it was built from.
2. A clause's hit could rest on a word every sibling clause shares.
   Scoring now uses only the words that DISCRIMINATE this clause.
3. Pure-symbol clauses (`T(0) = I`, `p_i > 0 with sum p_i = 1`) have no
   content words, so "no field mentions them" was vacuously true. Three
   false positives; now skipped and reported as `clauses_symbolic`.
4. `extends` parents were invisible — `CausalSet extends PartialOrder,
   LocallyFiniteOrder` read as failing both of its inherited clauses.
5. A clause can be realised through a TYPE, not a field name:
   `limitTheory : OSTheory` carries the OS axioms because `OSTheory`
   does. A cross-declaration field index fixed that and PolymerModel.

Fix 5 then over-reached in the other direction, and this is the part
worth carrying forward: folding *parameter* binders into the haystack
dropped `FaithfulEmbedding` off the list entirely — the target manifold
has a `volume` field, so clause 2 read as realised — **while the
self-test stayed green**, because the fixture never defined
`LorentzianManifold` and so the index path was never exercised. A
green self-test over a fixture that avoids the code path is not a test
of that path. The fixture now carries the index, and only INSTANCE
binders (`[PolymerType g]`, which supply laws) are folded in, never
parameter binders (which merely index).

First-run precision, every hit read against source: **4 of 5 genuine**.

  FaithfulEmbedding          TRUE   no density field (founding instance)
  BlockSpinTransformation    TRUE   docstring: 4 RG steps; type: 2 numbers
  LocMorphism                TRUE   "isometric embedding" with no isometry
                                    field — and the two it has default to
                                    `.placeholder` axioms
  QuantumToClassicalChain    TRUE   clause 4 (Objectivity) has no field
  C0Semigroup                FALSE  the semigroup law IS `map_add`; the
                                    only content word is the structure's
                                    own name  [FIXED s864, see below]

SECOND RUN (s864): the false positive was a RULE bug, and is fixed
-----------------------------------------------------------------
s859 left `C0Semigroup` unsuppressed on purpose — suppressing a finding
in a file that session had no other business in is how a reading list
quietly becomes a list of things someone already agreed with. The right
repair was never a suppression comment; the clause is not "unrealized by
design", it is *realized*, in an equation.

Bug 6, then: a clause whose only discriminating content word is the
STRUCTURE's own name is naming the structure, not promising a field.
`semigroup` in `C0Semigroup`, with `map_add : T(s+t) = (T s).comp (T t)`
carrying the law where no lexical footprint reaches. Such clauses now
join the pure-symbol ones as **unjudgeable**, reported as
`clauses_selfnamed` rather than counted as missing. 5 -> 4 findings.

The self-test carries a mutation control for this: `fixture_selfnamed`
is silent only because of the rule, and replacing the rule's guard with
`False` makes the self-test fail with exactly the live false positive.
A green fixture that would stay green without the code it certifies is
not a test of that code (s861).

Residual precision, every hit read against source: **4 of 4 genuine**.

Usage:
    python3 scripts/detect-unrealized-clause.py [--json OUT] [--self-test]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPORT = ROOT / ".unrealized-clause-report.json"
SUPPRESS = "unrealized-clause-by-design"

# Words that carry no discriminating content: if a clause's footprint rests
# only on these it tells us nothing about which field would realise it.
STOPWORDS = {
    "the", "a", "an", "and", "or", "of", "to", "in", "on", "for", "is",
    "are", "be", "that", "this", "it", "its", "with", "as", "by", "from",
    "at", "we", "our", "each", "every", "all", "any", "some", "no", "not",
    "if", "then", "else", "so", "such", "which", "what", "when", "where",
    "there", "here", "must", "may", "can", "will", "would", "should",
    "has", "have", "had", "does", "do", "did", "into", "onto", "over",
    "under", "up", "down", "out", "same", "other", "than", "two", "three",
    "four", "five", "one", "both", "condition", "conditions", "property",
    "properties", "means", "gives", "give", "makes", "make", "i.e", "e.g",
    "note", "see", "also", "well", "very", "just", "only", "still", "yet",
    "thus", "hence", "therefore", "because", "since", "while", "whether",
    "type", "types", "data", "structure", "class", "field", "fields",
    "axiom", "axioms", "satisfy", "satisfies", "satisfied", "hold", "holds",
    "exist", "exists", "given", "consists", "captures", "carries",
}

CLAUSE_RE = re.compile(r"^\s*(\d+)\.\s+(.*)$")
STRUCT_RE = re.compile(r"^(structure|class)\s+([A-Za-z_][\w.']*)")
# A field line inside a structure body: indented `name : type` or
# `name  {implicit} : type`, not a docstring and not a comment.
FIELD_RE = re.compile(r"^\s+([a-z_][\w']*)\s*(?:[({\[][^:]*[)}\]]\s*)*:")


def words(text: str) -> set[str]:
    """Content words of a clause, lowercased and stemmed crudely."""
    raw = re.findall(r"[A-Za-z][A-Za-z_']{2,}", text)
    out = set()
    for w in raw:
        lw = w.lower().strip("'")
        if lw in STOPWORDS:
            continue
        out.add(lw)
        # crude stem so `preserves`/`preserving`/`preserved` unify
        for suf in ("ing", "ed", "es", "s"):
            if lw.endswith(suf) and len(lw) - len(suf) >= 4:
                out.add(lw[: -len(suf)])
                break
    return out


def strip_docstrings(body: str) -> str:
    """Field names and types only.

    A field's own docstring is prose, and prose promising a condition is
    exactly what this detector declines to accept as evidence that the
    condition is carried. Counting it was the first run's bug: clause 2 of
    `FaithfulEmbedding` scored a hit on `embedding` from the *docstring*
    `/-- The embedding map -/` and the finding vanished."""
    out = []
    in_block = False
    for ln in body.splitlines():
        s = ln.strip()
        if in_block:
            if "-/" in s:
                in_block = False
            continue
        if s.startswith("/--") or s.startswith("/-"):
            if "-/" not in s:
                in_block = True
            continue
        if s.startswith("--"):
            continue
        out.append(ln)
    return "\n".join(out)


def haystack_words(text: str) -> set[str]:
    """Content words of the structure body (field names + types), with
    camelCase and snake_case split so `causalOrder` matches `causal`."""
    out: set[str] = set()
    for tok in re.findall(r"[A-Za-z][A-Za-z_']*", strip_docstrings(text)):
        parts = re.findall(r"[A-Z]?[a-z']+|[A-Z]+(?![a-z])", tok)
        for p in [tok] + parts:
            lp = p.lower().strip("'")
            if len(lp) < 3:
                continue
            out.add(lp)
            for suf in ("ing", "ed", "es", "s"):
                if lp.endswith(suf) and len(lp) - len(suf) >= 4:
                    out.add(lp[: -len(suf)])
                    break
    return out


def match(clause_words: set[str], hay: set[str]) -> set[str]:
    """Which clause words the field names/types cover.

    Exact hit, or a field word that is a prefix of the clause word at
    length >= 4 — `symm` covers `symmetric`, `supp` covers `supports`,
    `convex` covers `convexity`. First-run calibration: all three were
    clause-level false positives before this. The relaxation only ever
    REMOVES findings, which is the right direction for a reading list."""
    out = set()
    for cw in clause_words:
        if cw in hay:
            out.add(cw)
            continue
        for h in hay:
            if len(h) >= 4 and (cw.startswith(h) or h.startswith(cw)):
                out.add(cw)
                break
    return out


def parse_structures(path: Path, text: str):
    """Yield (name, kind, line, docstring, body) for each documented
    structure/class in the file."""
    lines = text.splitlines()
    for idx, line in enumerate(lines):
        m = STRUCT_RE.match(line)
        if not m:
            continue
        kind, name = m.group(1), m.group(2)

        # suppression comment within 4 lines above
        window = "\n".join(lines[max(0, idx - 4): idx])
        if SUPPRESS in window:
            continue

        # docstring immediately above (allow blank lines between)
        j = idx - 1
        while j >= 0 and lines[j].strip() == "":
            j -= 1
        if j < 0 or not lines[j].rstrip().endswith("-/"):
            continue
        k = j
        while k >= 0 and not lines[k].lstrip().startswith("/--"):
            k -= 1
        if k < 0:
            continue
        doc = "\n".join(lines[k: j + 1])

        # body: from the `where` to the first line at column 0 that is not
        # blank and not part of the signature continuation
        b = idx
        while b < len(lines) and "where" not in lines[b]:
            if lines[b].strip() and not lines[b].startswith((" ", "\t")) and b > idx:
                break
            b += 1
        body_start = b + 1
        e = body_start
        while e < len(lines):
            ln = lines[e]
            if ln.strip() and not ln.startswith((" ", "\t")):
                break
            e += 1
        body = "\n".join(lines[body_start:e])
        # The signature line(s) carry `extends P, Q` — a class inheriting
        # `PartialOrder` genuinely carries the partial-order clause, so the
        # parents belong in the haystack. Missing this made `CausalSet`
        # (extends PartialOrder, LocallyFiniteOrder) a first-run false
        # positive on both of its inherited clauses.
        sig = "\n".join(lines[idx:body_start])
        ext = ""
        if "extends" in sig:
            ext = sig.split("extends", 1)[1].split("where", 1)[0]
        # INSTANCE binders only. `[PolymerType γ]` genuinely supplies laws
        # about γ, so `PolymerModel` does carry `size`. An explicit
        # parameter binder does not: `FaithfulEmbedding … (M :
        # LorentzianManifold)` is *indexed by* M and carries none of M's
        # fields as obligations of its own. Folding parameter binders in
        # dropped the detector's own founding instance — `M.volume` exists,
        # so clause 2 read as realised — while the self-test stayed green,
        # because its fixture never defined `LorentzianManifold` and so the
        # index path was never exercised. Both are fixed.
        head = sig.split("where", 1)[0]
        ext = ext + "\n" + "\n".join(re.findall(r"\[[^\]]*\]", head))
        yield name, kind, idx + 1, doc, body, ext


def field_names(body: str) -> list[str]:
    out = []
    for ln in body.splitlines():
        s = ln.strip()
        if s.startswith("/--") or s.startswith("--") or s.startswith("-/"):
            continue
        m = FIELD_RE.match(ln)
        if m:
            out.append(m.group(1))
    return out


def clauses(doc: str) -> list[tuple[int, str]]:
    """Numbered clauses in a docstring, joining hanging continuations."""
    out: list[tuple[int, str]] = []
    for ln in doc.splitlines():
        m = CLAUSE_RE.match(ln)
        if m:
            out.append((int(m.group(1)), m.group(2).rstrip(" -/")))
        elif out and ln.startswith("   ") and ln.strip() and not ln.strip().startswith("/"):
            n, t = out[-1]
            out[-1] = (n, t + " " + ln.strip().rstrip(" -/"))
    # A genuine enumeration starts at 1 and is contiguous.
    if not out or out[0][0] != 1:
        return []
    for i, (n, _) in enumerate(out):
        if n != i + 1:
            return out[:i]
    return out


def analyse(path: Path, text: str, index: dict[str, set[str]] | None = None):
    findings = []
    for name, kind, line, doc, body, ext in parse_structures(path, text):
        cls = clauses(doc)
        if len(cls) < 2:
            continue
        hay = haystack_words(body) | haystack_words(ext)
        if index:
            hay = expand(hay, index, body + "\n" + ext)
        all_words = [words(t) for _, t in cls]
        name_words = haystack_words(name)
        realized, missing, symbolic, selfnamed = [], [], [], []
        for i, (n, t) in enumerate(cls):
            shared: set[str] = set()
            for j, w in enumerate(all_words):
                if j != i:
                    shared |= w
            # discriminating words: this clause's, minus every sibling's
            cw = all_words[i] - shared
            if not cw:
                cw = all_words[i]
            if not cw:
                # Pure-symbol clause (`T(0) = I`, `pᵢ > 0 with Σ pᵢ = 1`).
                # No lexical signal either way — first-run false positives on
                # C0Semigroup, StronglyContUnitaryGroup, SpectrumBroadcast.
                symbolic.append({"n": n, "text": t})
                continue
            if match(cw, name_words) == cw:
                # Self-naming clause: every discriminating word is already in
                # the STRUCTURE's own name, so the clause is saying what the
                # structure is called, not promising a separate field.
                # `C0Semigroup` clause 2 is `T(s+t) = T(s)T(t) (semigroup
                # property)` — all symbols but the word `semigroup`, and
                # `map_add` realises it in the equation, where no lexical
                # footprint can see it. Flagging that was a live false
                # positive (s864). Unjudgeable, not unrealized.
                selfnamed.append({"n": n, "text": t, "content_words": sorted(cw)})
                continue
            hits = sorted(match(cw, hay))
            (realized if hits else missing).append(
                {"n": n, "text": t, "hits": hits, "content_words": sorted(cw)}
            )
        if missing and realized:
            findings.append({
                "structure": name,
                "kind": kind,
                "file": str(path.relative_to(ROOT)),
                "line": line,
                "fields": field_names(body),
                "clauses_claimed": len(cls),
                "clauses_unrealized": [m["n"] for m in missing],
                "severity": "high" if len(missing) * 2 >= len(cls) else "medium",
                "clauses_symbolic": [c["n"] for c in symbolic],
                "clauses_selfnamed": [c["n"] for c in selfnamed],
                "missing": missing,
                "realized": [
                    {"n": r["n"], "text": r["text"], "hits": r["hits"]}
                    for r in realized
                ],
            })
    return findings


def build_field_index(root: Path, preloaded: list[tuple[Path, str]] | None = None) -> dict[str, set[str]]:
    """name -> content words of that structure's own fields.

    A clause can be realised through a *type*, not only through a field
    name: `InfiniteVolumeLimitData.limitTheory : OSTheory` carries the OS
    axioms because `OSTheory` does, and `PolymerModel [PolymerType γ]`
    carries `size` because `PolymerType` does. First-run false positives
    on both until this index existed."""
    index: dict[str, set[str]] = {}
    if preloaded is None:
        preloaded = []
        for p in sorted(root.rglob("*.lean")):
            try:
                preloaded.append((p, p.read_text(encoding="utf-8")))
            except (OSError, UnicodeDecodeError):
                continue
    for _p, text in preloaded:
        lines = text.splitlines()
        for idx, line in enumerate(lines):
            m = STRUCT_RE.match(line)
            if not m:
                continue
            b = idx
            while b < len(lines) and "where" not in lines[b]:
                b += 1
                if b - idx > 12:
                    break
            e = b + 1
            while e < len(lines):
                if lines[e].strip() and not lines[e].startswith((" ", "\t")):
                    break
                e += 1
            body = "\n".join(lines[b + 1:e])
            index.setdefault(m.group(2).split(".")[-1], set()).update(
                haystack_words(body))
    return index


def expand(hay: set[str], index: dict[str, set[str]], raw: str,
           depth: int = 1) -> set[str]:
    """Fold in the fields of every structure the text names."""
    out = set(hay)
    for tok in re.findall(r"[A-Za-z][\w.']*", raw):
        nm = tok.split(".")[-1]
        if nm in index:
            out |= index[nm]
    return out


def scan(root: Path):
    findings = []
    files = 0
    preloaded: list[tuple[Path, str]] = []
    for p in sorted(root.rglob("*.lean")):
        files += 1
        try:
            preloaded.append((p, p.read_text(encoding="utf-8")))
        except (OSError, UnicodeDecodeError):
            continue
    index = build_field_index(root, preloaded=preloaded)
    for p, text in preloaded:
        findings.extend(analyse(p, text, index))
    return findings, files


def self_test() -> int:
    """Two-sided against the founding instance.

    POSITIVE  FaithfulEmbedding clause 2 (density/volume) must be flagged.
    CONTROL   FaithfulEmbedding clause 1 (order) must NOT be flagged.
    CONTROL   the arithmetic rule must be shown insufficient: the founding
              instance claims fewer clauses than it has fields.
    CONTROL   a structure whose every clause has a field must be silent.
    CONTROL   the suppression idiom must silence a finding.
    MUTATION  a self-naming clause must be silent, and must NOT be silent
              if the s864 rule is removed — see `fixture_selfnamed`.
    """
    ok = True

    fixture_pos = '''
/-- A faithful embedding of a causal set into a Lorentzian manifold.

This captures the two conditions for a causal set to approximate
a continuum spacetime:
1. The embedding preserves causal order
2. The density of embedded points matches the spacetime volume -/
structure FaithfulEmbedding (C : Type*) [CausalSet C] (M : LorentzianManifold) where
  /-- The embedding map -/
  map : C -> M.carrier
  /-- The map is injective -/
  injective : Function.Injective map
  /-- Order-preserving -/
  order_preserving : forall x y, x <= y <-> M.causalOrder (map x) (map y)

end Foo
'''
    fixture_neg = '''
/-- A widget with two conditions:
1. The widget preserves causal order
2. The widget records the spacetime volume -/
structure Widget where
  /-- order -/
  order_preserving : Prop
  /-- volume -/
  volume_recorded : Prop

end Foo
'''
    fixture_suppressed = '''
-- unrealized-clause-by-design: the enumeration is a proof sketch.
/-- A gadget:
1. First we bound the norm
2. Then we take the limit -/
structure Gadget where
  /-- a -/
  a : Prop
  /-- b -/
  b : Prop

end Foo
'''
    fixture_selfnamed = """
/-- A strongly continuous one-parameter semigroup:
1. T(0) = I
2. T(s + t) = T(s) T(t) for all s, t >= 0 (semigroup property)
3. For each x, the map t -> T(t)x is continuous -/
structure C0Semigroup (H : Type*) where
  /-- family -/
  T : Nonneg -> H
  /-- initial -/
  map_zero : Prop
  /-- law -/
  map_add : Prop
  /-- strong -/
  strong_continuity : Prop

end Foo
"""
    tmp = ROOT / ".unrealized-clause-selftest.lean"

    # An index that DOES know the parameter's type, so the founding
    # instance is judged on the real code path. Before this the fixture
    # ran index-free and a live regression on FaithfulEmbedding passed.
    index = {
        "LorentzianManifold": haystack_words(
            "  carrier : Type\n  dim : Nat\n  causalOrder : carrier -> carrier -> Prop\n"
            "  volume : Set carrier -> Real\n"),
        "CausalSet": haystack_words("  countable : Countable C\n"),
    }

    def run(src):
        tmp.write_text(src, encoding="utf-8")
        try:
            return analyse(tmp, src, index)
        finally:
            tmp.unlink(missing_ok=True)

    f = run(fixture_pos)
    if len(f) != 1 or f[0]["clauses_unrealized"] != [2]:
        print(f"FAIL positive: expected clause 2 flagged, got {f}")
        ok = False
    else:
        r1 = f[0]["realized"][0]
        if r1["n"] != 1 or not r1["hits"]:
            print(f"FAIL control: clause 1 should have hits, got {r1}")
            ok = False
        # the arithmetic rule the design started from, shown insufficient
        if not (f[0]["clauses_claimed"] < len(f[0]["fields"])):
            print("FAIL control: founding instance should claim FEWER "
                  "clauses than it has fields (that is why counting fails)")
            ok = False

    if run(fixture_neg):
        print("FAIL control: fully-realized structure must be silent")
        ok = False

    if run(fixture_suppressed):
        print("FAIL control: suppression idiom must silence the finding")
        ok = False

    # MUTATION CONTROL (s864). This fixture is silent only because of the
    # self-naming rule: clause 2's sole content word is `semigroup`, which is
    # the structure's own name, and `map_add` realises the clause in an
    # EQUATION that no lexical footprint can see. Delete the rule in
    # `analyse()` and this assertion fires — which is the point: a green
    # fixture that would stay green without the code it certifies is not a
    # test of that code.
    fn = run(fixture_selfnamed)
    if fn:
        print("FAIL control: self-naming clause must not be flagged "
              f"(the `semigroup` false positive is back): {fn}")
        ok = False

    print("self-test: PASS" if ok else "self-test: FAIL")
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", default=str(REPORT))
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--verbose", "-v", action="store_true")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    findings, files = scan(ROOT / "PhysProof")
    findings.sort(key=lambda f: (f["severity"] != "high", f["file"], f["line"]))

    high = sum(1 for f in findings if f["severity"] == "high")
    print(f"Unrealized docstring clauses: {len(findings)} findings "
          f"[{high} high / {len(findings) - high} medium] "
          f"over {files} files")

    shown = findings if args.verbose else findings[:12]
    for f in shown:
        print(f"\n  [{f['severity']}] {f['structure']}  "
              f"{f['file']}:{f['line']}")
        print(f"    fields: {', '.join(f['fields']) or '(none)'}")
        for m in f["missing"]:
            print(f"    clause {m['n']} UNREALIZED: {m['text'][:88]}")
            print(f"       no field mentions: {', '.join(m['content_words'][:8])}")
        for r in f["realized"]:
            print(f"    clause {r['n']} ok via: {', '.join(r['hits'][:5])}")
    if not args.verbose and len(findings) > 12:
        print(f"\n  … {len(findings) - 12} more; --verbose for the full list, "
              f"or read {args.json}")

    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from _atomic_json import write_json
    write_json(
        Path(args.json),
        {"findings": findings, "files_scanned": files,
         "stats": {"total": len(findings), "high": high}},
        indent=1,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
