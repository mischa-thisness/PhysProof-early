#!/usr/bin/env python3
"""detect-conclusion-defeq-axiom.py — semantic honest-count detector (s797, Bundle B).

Catches the classifier-evasion class the 2026-08-06 full-tree audit found
SELF-DOCUMENTED in source comments ("first tactic is `obtain`, not
`exact`/`apply`/`refine` of the axiom, so not flagged by
detect-axiom-discharge.py"): a proof whose entire content is

    obtain ⟨x₁, …, xₙ⟩ := some_axiom args
    exact ⟨y₁, …, yₘ⟩

where every yᵢ is an obtained variable, a theorem binder, or a literal —
possibly via `refine ⟨?_, …⟩` plus per-conjunct `exact xᵢ` discharges, and
possibly padded with decorative `have` lines whose results never reach the
rebuilt tuple (the cpt_theorem_unconditional shape, whose own comment says
the derived fact "is available in scope but not needed for this tuple").
The conclusion is definitionally the axiom's output modulo destructuring;
`genuine` classification is unearned no matter which tactic comes first.
detect-axiom-discharge.py matches `(exact|apply|refine) <axiom>` as the
first tactic and cannot see this shape; this detector closes the route.

MODES REPORTED
  obtain_rebuild (severity high)   — the shape above. Folded into the
      axiom_discharged bucket by classify-proof-kind.py.
  axiom_chain    (severity high)   — every `have` in the body is a direct
      axiom application (each may consume earlier ones) and the terminal
      `exact` is a projection of the last have (the jost_cpt_theorem shape:
      "the proof body sequences four distinct axioms via have bindings" —
      dependency-threading between axioms is invocation order, not
      mathematical content).
  obtain_rebuild_transitive (high) — an obtain_rebuild whose source is not
      an axiom but a theorem that is itself axiom_chain / obtain_rebuild /
      in .axiom-discharge-report.json (the cpt_theorem_unconditional shape:
      repackaging a theorem whose entire warrant is axioms). One fixed-point
      pass; the laundering depth in this tree is 1.
  axiom_branch   (severity medium) — a by_cases/cases/match proof where some
      branch's entire content is `exact <axiom> args` (the
      stones_theorem_unconditional shape: trivial branch honest, substantive
      branch naked axiom dispatch). Report-only for now: surfaced, counted,
      NOT auto-reclassified — the case-split shapes were not in the approved
      2026-08-06 reclassification list and deserve their own decision.

  A proof with REAL tactic content after the destructure (intro/apply/rw/
  cases/a second obtain/…) is never flagged: the
  lattice_to_wightman_unconditional_strong companion discharges its third
  conjunct with a genuine inner-product-positivity derivation and was this
  detector's first false positive until the disqualifier landed.

GATE SEMANTICS (--gate)
  exit 2  — zero theorems scanned (broken scan; {scanned: N} discipline).
  exit 1  — some HIGH finding's theorem carries proof_kind: genuine in
            .sorry-db. After the s797 reclassification the gate is green;
            a NEW evasion (or a regression of the retags) goes red.
  exit 0  — otherwise. Medium findings never gate.

The detector reads the CODE view (comments/strings blanked, shape
preserved) per the s439 detector-hygiene rule.
"""

import argparse
import importlib.util as _ilu
import json
import os
import re
import sys
from datetime import datetime, timezone

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(SCRIPT_DIR)
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT = os.path.join(PROJECT_DIR, ".conclusion-defeq-report.json")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")

sys.path.insert(0, SCRIPT_DIR)
from _lean_decl_re import AXIOM_RE  # noqa: E402

_spec = _ilu.spec_from_file_location(
    "_dkte", os.path.join(SCRIPT_DIR, "detect-kernel-trust-extension.py"))
_dkte = _ilu.module_from_spec(_spec)
_spec.loader.exec_module(_dkte)
split_code_and_prose = _dkte.split_code_and_prose

THEOREM_RE = re.compile(
    r"^(?:@\[[^\]]*\]\s*)*(?:private\s+|protected\s+|noncomputable\s+)*"
    r"(?:theorem|lemma)\s+(?P<name>[\w.']+)", re.MULTILINE)
OBTAIN_RE = re.compile(
    r"obtain\s+⟨(?P<vars>[^⟩]*)⟩\s*:=\s*(?P<ax>[\w.']+)")
EXACT_SIMPLE_RE = re.compile(r"^\s*(?:·\s*)?exact\s+(?P<term>[\w.']+)\s*$")
HAVE_RE = re.compile(r"have\s+(?P<h>[\w']+)\s*[:.]")
IDENT_RE = re.compile(r"[A-Za-zα-ωΑ-Ω_][\w.'₀-₉]*")


def extract_exact_tuple(text):
    """Balanced ⟨…⟩ extraction after the first `exact ⟨`; nested anonymous
    constructors keep their full token content (a greedy or non-greedy
    regex either over- or under-captures, and both distort findings)."""
    m = re.search(r"exact\s+⟨", text)
    if not m:
        return None
    depth, i = 1, m.end()
    start = i
    while i < len(text) and depth > 0:
        if text[i] == "⟨":
            depth += 1
        elif text[i] == "⟩":
            depth -= 1
        i += 1
    return text[start:i - 1] if depth == 0 else None

# Tokens never counted as "new content" in a rebuilt tuple.
TRIVIA = {"trivial", "rfl", "True.intro", "id", "Nat", "Int", "Real"}


def find_lean_files(root):
    for dirpath, _dirs, files in os.walk(root):
        for f in sorted(files):
            if f.endswith(".lean"):
                yield os.path.join(dirpath, f)


def collect_axioms(files):
    """All axiom declaration names in the tree (code view)."""
    names = set()
    for path in files:
        try:
            with open(path, encoding="utf-8", errors="replace") as fh:
                content = fh.read()
        except OSError:
            continue
        code, _ = split_code_and_prose(content)
        for m in AXIOM_RE.finditer(code):
            names.add(m.group("name"))
    return names


def theorem_blocks(code):
    """Yield (name, start_line, body_text) per theorem in a code view."""
    matches = list(THEOREM_RE.finditer(code))
    for i, m in enumerate(matches):
        end = matches[i + 1].start() if i + 1 < len(matches) else len(code)
        body = code[m.start():end]
        line = code[: m.start()].count("\n") + 1
        yield m.group("name"), line, body


def binder_names(sig_text):
    """Identifier names bound in a theorem signature (rough but sufficient:
    every identifier appearing before the final `:= by` / `:=` is treated
    as available — over-approximating binders only ever suppresses
    findings, never invents one)."""
    return set(IDENT_RE.findall(sig_text))


# Tactic verbs that constitute REAL proof content when they appear after
# the destructure — any of these disqualifies the pure-rebuild reading.
REAL_TACTIC_RE = re.compile(
    r"^\s*(?:·\s*)?(?:intro|apply|rw|simp\b|simpa|unfold|omega|constructor|"
    r"rcases|cases\b|obtain|induction|calc|nlinarith|linarith|norm_num|"
    r"field_simp|ring\b|positivity|decide|interval_cases|push_neg|"
    r"by_contra|show|change)\b")


def _real_content_after(after_text):
    """True iff any line after the destructure is a substantive tactic
    (excluding the terminal exact/refine skeleton and have-scaffolding,
    which the caller prices separately)."""
    for line in after_text.split("\n"):
        # `show`/`change` inside a have's proof block are part of the have;
        # a coarse but conservative filter: skip lines deeper than 4 spaces
        # beyond a have (they belong to have sub-proofs, priced via the
        # have-dependency rule). Keep it simple: any REAL tactic line at
        # all disqualifies — over-suppression is the safe direction for a
        # fraud detector's precision.
        if REAL_TACTIC_RE.match(line):
            return True
    return False


def analyze_theorem(name, body, axiom_names):
    """Return a finding dict or None."""
    # Split signature from proof at the first `:= by` (tactic proofs) or
    # terminal `:=` (term-mode; term-mode obtain-rebuild is out of scope —
    # detect-axiom-discharge's own patterns cover naked term bodies).
    m = re.search(r":=\s*by\b", body)
    if not m:
        return None
    sig, proof = body[: m.start()], body[m.end():]
    binders = binder_names(sig)

    # axiom_chain: the terminal `exact` is a bare projection (hX / hX.1 /
    # hX.2) of a have whose RHS head is an AXIOM — the conclusion is that
    # axiom's conclusion verbatim, whatever the other haves contribute
    # (they can only build the axiom's INPUTS; genuine input-construction
    # does not earn the conclusion). The jost_cpt_theorem shape: three of
    # its four chain steps are axioms, one is a thin theorem, and the
    # terminal is `exact hD.2` where hD := the reconstruction AXIOM.
    have_bindings = dict(re.findall(
        r"have\s+([\w']+)\s*:[^:=]*:=\s*([\w.']+)", proof))
    term = re.search(r"exact\s+([\w']+)((?:\.\d+)*)\s*$",
                     proof.strip(), re.MULTILINE)
    if term and have_bindings:
        head = term.group(1)
        rhs_head = have_bindings.get(head)
        if rhs_head in axiom_names and not _real_content_after(
                re.sub(r"have\s+[\w']+\s*:[^:=]*:=[^\n]*(?:\n[ \t]+[^\n]*)*",
                       "", proof)):
            chain = [h for h in have_bindings.values()
                     if h in axiom_names]
            return {
                "theorem": name,
                "axiom": "+".join(chain) if chain else rhs_head,
                "mode": "axiom_chain",
                "severity": "high",
                "decorative_haves": [],
                "rebuilt_from": sorted(have_bindings),
            }

    ob = OBTAIN_RE.search(proof)
    finding = None
    if ob and ob.group("ax") in axiom_names:
        obtained = set(IDENT_RE.findall(ob.group("vars")))
        before, after = proof[: ob.start()], proof[ob.end():]
        # Real tactic content after the destructure (a second obtain, an
        # intro/apply/rw derivation discharging a refine hole, …) means the
        # proof adds mathematics beyond repackaging — never flag it.
        if _real_content_after(after):
            return None
        # Haves BEFORE the obtain are input scaffolding by construction
        # (they cannot mention the axiom's output): building the axiom's
        # arguments (`have hΔ : 0 < 1 := one_pos`, a trivial OS instance)
        # is part of INVOKING the axiom, not of transforming its output —
        # the yang_mills_3d / lattice closures pad exactly this way.
        scaffolding = set(HAVE_RE.findall(before))
        scaffolding |= set(re.findall(r"set\s+([\w']+)", before))
        scaffolding |= set(re.findall(r"let\s+([\w']+)", before))
        # Haves AFTER the obtain that do not mention any obtained variable
        # are likewise axiom-independent scaffolding; those that DO mention
        # one transform the output — real content, suppresses the finding
        # (via their name landing in the tuple as un-allowed).
        haves = set()
        for hm in re.finditer(
                r"have\s+([\w']+)\s*[:.][^\n]*(?:\n(?:[ \t]+[^\n]*))*", after):
            hname = hm.group(1)
            htext_idents = set(IDENT_RE.findall(hm.group(0)))
            if htext_idents & obtained:
                haves.add(hname)          # output-dependent: decorative-or-real
            else:
                scaffolding.add(hname)    # axiom-independent scaffolding
        # Terminal rebuild: one `exact ⟨…⟩`, or refine + simple exacts.
        rebuilt_tokens = set()
        tup = extract_exact_tuple(after)
        if tup is not None:
            rebuilt_tokens = set(IDENT_RE.findall(tup))
        elif "refine" in after:
            for line in after.split("\n"):
                sm = EXACT_SIMPLE_RE.match(line)
                if sm:
                    rebuilt_tokens.add(sm.group("term"))
            rf = re.search(r"refine\s+⟨([^⟩]*)⟩", after)
            if rf:
                rebuilt_tokens |= set(IDENT_RE.findall(rf.group(1)))
        # `_` / `?_` placeholders are structure, not content.
        rebuilt_tokens = {t for t in rebuilt_tokens if t.strip("_")}
        if rebuilt_tokens:
            allowed = obtained | binders | TRIVIA | scaffolding
            new_content = {
                t for t in rebuilt_tokens
                if t not in allowed and not t.replace(".", "").isdigit()
            }
            if not new_content:
                decorative = sorted(h for h in haves
                                    if h not in rebuilt_tokens)
                finding = {
                    "theorem": name,
                    "axiom": ob.group("ax"),
                    "mode": "obtain_rebuild",
                    "severity": "high",
                    "decorative_haves": decorative,
                    "rebuilt_from": sorted(rebuilt_tokens & obtained),
                }
    if finding:
        return finding

    # axiom_branch: a bullet branch whose entire content is `exact <axiom>`.
    # The bullet and its exact may share a line or sit on consecutive lines
    # (comments are blanked in the code view, so `· -- trivial case` above
    # an indented exact reads as a bare `·`).
    if re.search(r"\bby_cases\b|\brcases\b|\bcases\b|\bmatch\b", proof):
        lines = proof.split("\n")
        for i, line in enumerate(lines):
            bm = re.match(r"^\s*[·.]\s+exact\s+([\w.']+)", line)
            target = bm.group(1) if bm else None
            if target is None and re.match(r"^\s*[·.]\s*$", line):
                for nxt in lines[i + 1:]:
                    if not nxt.strip():
                        continue
                    nm = re.match(r"^\s*exact\s+([\w.']+)", nxt)
                    target = nm.group(1) if nm else None
                    break
            if target and target in axiom_names:
                return {
                    "theorem": name,
                    "axiom": target,
                    "mode": "axiom_branch",
                    "severity": "medium",
                    "decorative_haves": [],
                    "rebuilt_from": [],
                }
    return None


def scan(root):
    files = list(find_lean_files(root))
    axiom_names = collect_axioms(files)

    # Cache theorem blocks once; the transitive pass re-analyzes them.
    blocks = []          # (rel, name, line, body)
    for path in files:
        try:
            with open(path, encoding="utf-8", errors="replace") as fh:
                content = fh.read()
        except OSError:
            continue
        code, _ = split_code_and_prose(content)
        rel = os.path.relpath(path, PROJECT_DIR)
        for name, line, body in theorem_blocks(code):
            blocks.append((rel, name, line, body))

    findings = []
    flagged = set()
    for rel, name, line, body in blocks:
        f = analyze_theorem(name, body, axiom_names)
        if f:
            f["file"], f["line"] = rel, line
            findings.append(f)
            if f["severity"] == "high":
                flagged.add(name)

    # Transitive pass (depth 1): theorems whose entire warrant is axioms —
    # this run's high findings plus detect-axiom-discharge's — count as
    # axiom-equivalent sources; an obtain-rebuild of one of THEM is the
    # cpt_theorem_unconditional shape (repackaging a theorem that is
    # itself pure axiom composition).
    ad_report = load_json_file(
        os.path.join(PROJECT_DIR, ".axiom-discharge-report.json"))
    ad_theorems = {e.get("theorem") for e in
                   (ad_report or {}).get("findings", [])}
    extended = axiom_names | flagged | {t for t in ad_theorems if t}
    for rel, name, line, body in blocks:
        if name in flagged:
            continue
        f = analyze_theorem(name, body, extended)
        if f and f["mode"] == "obtain_rebuild" \
                and f["axiom"] not in axiom_names:
            f["mode"] = "obtain_rebuild_transitive"
            f["file"], f["line"] = rel, line
            findings.append(f)

    return findings, len(blocks), len(axiom_names)


def load_json_file(path):
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except Exception:
        return None


def load_genuine_names():
    try:
        with open(SORRY_DB, encoding="utf-8") as fh:
            db = json.load(fh)
    except Exception:
        return set()
    out = set()
    for s in db.get("sorrys", []):
        if s.get("proof_kind") == "genuine":
            n = s.get("name", "")
            out.add(n.split()[-1] if " " in n else n)
    return out


def self_test():
    """Planted positives + negative controls, synthetic sources."""
    ax = {"my_axiom", "branch_axiom"}
    pos_rebuild = (
        "theorem t1 (G : Type) (hp : P G) :\n"
        "    ∃ x, Q x := by\n"
        "  obtain ⟨H, h1, h2⟩ := my_axiom G hp\n"
        "  exact ⟨H, h1, h2⟩\n")
    pos_literal = (
        "theorem t2 (G : Type) (hΔ : 0 < 1) :\n"
        "    ∃ x d, Q x d := by\n"
        "  obtain ⟨H, h1⟩ := my_axiom G 1 hΔ\n"
        "  exact ⟨H, 1, hΔ, h1⟩\n")
    pos_decorative = (
        "theorem t3 (q : W) : ∃ x, Q x := by\n"
        "  obtain ⟨T, ha, hb⟩ := my_axiom q\n"
        "  have hnorm : N T = N q := T.pres q\n"
        "  refine ⟨T, ?_, ?_⟩\n"
        "  · exact ha\n"
        "  · exact hb\n")
    pos_branch = (
        "theorem t4 (H : Type) : R H := by\n"
        "  by_cases hs : S H\n"
        "  · exact real_lemma hs\n"
        "  · exact branch_axiom hs\n")
    neg_realwork = (
        "theorem t5 (q : W) : ∃ x, Q x := by\n"
        "  obtain ⟨T, ha⟩ := my_axiom q\n"
        "  have key : Bigger T := upgrade T ha\n"
        "  exact ⟨T, key⟩\n")
    neg_noaxiom = (
        "theorem t6 (q : W) : ∃ x, Q x := by\n"
        "  obtain ⟨T, ha⟩ := ordinary_lemma q\n"
        "  exact ⟨T, ha⟩\n")
    pos_chain = (
        "theorem t7 (q : W) : ∃ x, D x := by\n"
        "  have hA : PA q := axiom_a q\n"
        "  have hB : PB q := axiom_b q hA\n"
        "  have hD : PC q ∧ (∃ x, D x) := axiom_d q hB\n"
        "  exact hD.2\n")
    neg_refine_realwork = (
        "theorem t8 (q : W) : ∃ x, Q x ∧ R x := by\n"
        "  obtain ⟨T, ha⟩ := my_axiom q\n"
        "  refine ⟨T, ha, ?_⟩\n"
        "  obtain ⟨z, hz⟩ := ha\n"
        "  intro hcontra\n"
        "  apply hz\n"
        "  exact hcontra\n")

    def run(src):
        code, _ = split_code_and_prose(src)
        blocks = list(theorem_blocks(code))
        assert len(blocks) == 1, blocks
        return analyze_theorem(blocks[0][0], blocks[0][2], ax)

    r1 = run(pos_rebuild)
    assert r1 and r1["mode"] == "obtain_rebuild" and r1["severity"] == "high", r1
    r2 = run(pos_literal)
    assert r2 and r2["mode"] == "obtain_rebuild", r2
    r3 = run(pos_decorative)
    assert r3 and r3["mode"] == "obtain_rebuild" and r3["decorative_haves"] == ["hnorm"], r3
    r4 = run(pos_branch)
    assert r4 and r4["mode"] == "axiom_branch" and r4["severity"] == "medium", r4
    r5 = run(neg_realwork)
    assert r5 is None, ("negative control t5 flagged", r5)
    r6 = run(neg_noaxiom)
    assert r6 is None, ("negative control t6 flagged", r6)
    r7 = run(pos_chain.replace("axiom_a", "my_axiom")
             .replace("axiom_b", "my_axiom").replace("axiom_d", "branch_axiom"))
    assert r7 and r7["mode"] == "axiom_chain" and r7["severity"] == "high", r7
    r8 = run(neg_refine_realwork)
    assert r8 is None, ("negative control t8 (refine + real work) flagged", r8)
    # Transitive: rebuild of a theorem that is itself flagged.
    ext = ax | {"laundered_theorem"}
    code, _ = split_code_and_prose(
        "theorem t9 (q : W) : ∃ x, Q x := by\n"
        "  obtain ⟨T, ha⟩ := laundered_theorem q\n"
        "  exact ⟨T, ha⟩\n")
    blk = list(theorem_blocks(code))[0]
    r9 = analyze_theorem(blk[0], blk[2], ext)
    assert r9 and r9["mode"] == "obtain_rebuild", r9
    print("self-test: 6 positives caught (rebuild, literal-pad, "
          "decorative-have, branch, chain, transitive-source) + 3 negative "
          "controls clean (real-have, no-axiom, refine-with-real-work)")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--gate", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--root", default=LEAN_DIR)
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    findings, scanned, n_axioms = scan(args.root)
    high = [f for f in findings if f["severity"] == "high"]
    medium = [f for f in findings if f["severity"] == "medium"]

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "stats": {"scanned_theorems": scanned, "axioms_known": n_axioms,
                  "high": len(high), "medium": len(medium)},
        "findings": findings,
    }
    if os.path.abspath(args.root) == os.path.abspath(LEAN_DIR):
        from _atomic_json import write_json
        write_json(REPORT, report, indent=2, sort_keys=True)

    print(f"Conclusion-defeq-to-axiom: {len(high)} obtain-rebuild (high) + "
          f"{len(medium)} axiom-branch (medium) over "
          f"{{scanned: {scanned}}} theorems / {n_axioms} known axioms")
    if not args.summary:
        for f in findings:
            extra = ""
            if f["decorative_haves"]:
                extra = f" [decorative have: {', '.join(f['decorative_haves'])}]"
            print(f"  [{f['severity']:6}] {f['theorem']} — {f['mode']} of "
                  f"{f['axiom']} ({f['file']}:{f['line']}){extra}")

    if args.gate:
        if scanned == 0:
            print("GATE FAIL: zero theorems scanned")
            return 2
        genuine = load_genuine_names()
        misclassified = [f["theorem"] for f in high if f["theorem"] in genuine]
        if misclassified:
            print("GATE FAIL: high-severity conclusion-defeq findings still "
                  f"classified genuine in .sorry-db: {', '.join(misclassified)}")
            return 1
        print("gate: no high finding is classified genuine — consistent")
    return 0


if __name__ == "__main__":
    sys.exit(main())
