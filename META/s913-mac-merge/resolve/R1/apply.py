#!/usr/bin/env python3
"""R1 apply — heartbeats.md + .heartbeat-signals.json under the owner decision "Mac numbers stand".

WHAT IT BUILDS
  merged heartbeats.md = THEIRS2's file (39e63df19) byte-for-byte, plus six entries inserted
  directly above "### Heartbeat 679", in this file order:
      685 <- CODEX 677     684 <- CODEX 676     683 <- CODEX 675     682 <- CODEX 674
      681 <- OURS  673     680 <- OURS  672
  For each of the six: the header number changes, ONE provenance blockquote line is added directly
  under the bold date line, and (OURS' two only) the date-line session label 913 becomes 917.
  Every other byte of every body is kept. Nothing of THEIRS2 is changed or removed.

  .heartbeat-signals.json is regenerated from the merged file with THEIRS2's own
  scripts/extract-heartbeat-signals.py, run in a fenced scratch tree outside every git worktree.

MODES
  dry run (default):   apply.py --out DIR
        writes DIR/heartbeats.md, DIR/.heartbeat-signals.json, DIR/CHECK.out and evidence files.
        Touches nothing else.
  apply:               apply.py --out DIR --apply --worktree /home/mischa/projects/.physproof-merge-s913
        same as the dry run, and if (and only if) every check passes, writes
        <worktree>/heartbeats.md and <worktree>/.heartbeat-signals.json. It never runs git add,
        commit, fetch or push; it prints the `git add` line for the orchestrator.

OPTIONS
  --merge-date YYYY-MM-DD   date written into the six provenance lines. Default 2026-10-05, the date the
                            orchestrator fixed for the merge commit (the deliverable is built with it).
                            If the run-time LOCAL date differs, the script says so loudly and continues;
                            pass the true merge-commit date then (nothing is backdated)
  --linux-session N         session the Linux seat's work is recorded under (default 917); used for
                            the "merged sN" tag and the date-line label of OURS' two entries
  --xrefs                   also apply the two cross-reference edits of xrefs.tsv to
                            .process-experiments.jsonl ("heartbeat": 672 -> 680, 673 -> 681)
  --with-heartbeats-json    also generate the gitignored heartbeats.json (extract-heartbeats.py)
  --scratch DIR             where repository scripts are executed; must be outside every git worktree
                            (default: a fresh directory under the system temp dir)
  --repo PATH               repository whose object database is read (default the main checkout);
                            read-only: git show / rev-parse / archive / ls-files only

READ-ONLY GUARDS RE-DERIVED AT EVERY RUN (never frozen)
  * the four heartbeats.md inputs still hash to the pinned sha256 values;
  * refs/heads/main, sourcehut/main and the codex branch still carry the pinned heartbeats.md blobs
    (a heartbeat written on either seat after this unit was built stops the script);
  * the main checkout's working heartbeats.md equals the committed OURS blob (no uncommitted heartbeat);
  * the five parser scripts at THEIRS2 still have the blob ids that were read by this unit's author.
  NOT checked (no network here): whether the REMOTE sourcehut main has moved since the last fetch.

Exit status: 0 = all checks passed (and files written when --apply); 1 = a check or guard failed.
"""
from __future__ import annotations

import argparse
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

DEFAULT_REPO = "/home/mischa/projects/PhysProof"
UNIT_DIR = Path(__file__).resolve().parent

PIN = {
    "BASE": dict(commit="93871365e95fe721ca68badb823ccc74be14ed03",
                 blob="75578935caec5c81626d4e68b9ff7148f033e2df",
                 sha256="67a6eaf8b49e5c8b196f58a7f6ead84b34dc8a6ab9d171c49ea3af576bd8d817", entries=670),
    "OURS": dict(commit="fa82c1040671766f7d8db3a61dba8cbed1644aa0",
                 blob="b6c458877207c0d9b20a4d65e3f5be53305244a5",
                 sha256="3e3faf622de4dfd273c0d1555121fe4c6b2c5e23fd87bf53cf061309defc2a05", entries=672),
    "THEIRS2": dict(commit="39e63df195091d87b8829e7a62c4c1ccb5e77f15",
                    blob="56e3a204dfa92fcd03c85ac0349826b7bb618a2e",
                    sha256="b40a50bde5a21d29cbf7ac6bd8f731d637e1394317e4cfff91cf7b10baf47dac", entries=678),
    "CODEX": dict(commit="d9a7e1e9bb87492708d08beae483f150e129150b",
                  blob="3bc201bfc79c3fbc5551b15fe4d397ff7bc028d8",
                  sha256="f04a2268cc48db255ef76795c69ea3cd39b8546bdd17a1507bf75b7fbe366367", entries=676),
}
LIVE_REFS = {
    "OURS": "refs/heads/main",
    "THEIRS2": "refs/remotes/sourcehut/main",
    "CODEX": "refs/remotes/sourcehut/codex/session-replay-strong-convergence",
}
# Parser scripts, pinned to the blobs read in full by this unit's author (identical on all four trees).
SCRIPT_PINS = {
    "scripts/_heartbeat_re.py": "9af534c269349918ce12cb866bc464584f347500",
    "scripts/extract-heartbeats.py": "03eecaaf87efdfcab9a1bc3dd80cae851bf38e90",
    "scripts/extract-heartbeat-signals.py": "6983080b821c9c1e1cca82b110842c3dcccfcb16",
    "scripts/heartbeat-lint.py": "bba05d91f7c9a85ede5f62dc0de62d02ea66ee9d",
    "scripts/plg_lib.py": "c083e5cfad7605d1624bdde7bf37632990618f1d",
}
SCRATCH_EXTRA = ["Claude.Nature.md"]  # heartbeat-lint reads it for the (advisory) koan backlog

# The canonical header regex, copied verbatim from scripts/_heartbeat_re.py (blob 9af534c2...).
HB_HEADER_RE = re.compile(
    r"^###\s+Heartbeat\s+(?:\(sub-agent\s+(?P<sub>[^)]+)\)\s+)?(?P<num>[0-9]+)\b(?P<rest>.*)$",
    re.MULTILINE,
)
HB_HEADER_BASH_RE = re.compile(r"^### Heartbeat [0-9]+", re.MULTILINE)

DEFAULT_MERGE_DATE = "2026-10-05"  # local (MDT) date of the merge commit, fixed by the orchestrator
OLD_LINUX_LABEL = 913  # working label of the Linux seat's unclosed session
HISTORICAL_DUPLICATE_NUMBERS = [1, 2, 3, 31, 92, 208]

# File order, top to bottom. `pub` / `note` are per-entry clauses, each a measured statement:
#   CODEX 674, 675: JOURNAL/mac-continuation-912-2026-09-28.md (at d9a7e1e9b) lines 274-286
#   CODEX 677:      META/session-912-continuation/validation.json "live_heartbeat": {"label": "677", "http_status": 200}
#   CODEX 676:      META/session-912-continuation/validation.json AT COMMIT c7aa7663b "live_heartbeat": {"label": "676", "http_status": 200}
#                   (overwritten by the 677 receipt at the branch tip)
#   OURS 672, 673:  main checkout .sync-heartbeats.log, "2026-09-29T16:52:11Z OK http=200" ... "2026-09-29T17:34:07Z OK http=200"
PLAN = [
    dict(src="CODEX", old=677, new=685,
         pub="; that branch's validation receipt records the public dashboard serving it under that number"),
    dict(src="CODEX", old=676, new=684,
         pub="; that branch's validation receipt at commit c7aa7663b recorded the public dashboard serving it under that number"),
    dict(src="CODEX", old=675, new=683,
         pub="; that branch's journal records it read back from the public dashboard under that number the same day"),
    dict(src="CODEX", old=674, new=682,
         pub="; that branch's journal records it read back from the public dashboard under that number the same day"),
    dict(src="OURS", old=673, new=681, sync="2026-09-29T17:33:57Z",
         note="Its session arithmetic (\"five hundred and seventy-seven sessions\", \"828 sessions on\") "
              "counts up to that working label."),
    dict(src="OURS", old=672, new=680, sync="2026-09-29T16:52:11Z",
         note="\"s913\" and \"session 913\" in its text and diagram are that working label, "
              "not the Mac seat's session 913."),
]


# --------------------------------------------------------------------------------------- helpers
def die(msg: str) -> "None":
    print("R1 apply: STOP — " + msg, file=sys.stderr)
    sys.exit(1)


def git(repo: str, *args: str, binary: bool = False):
    p = subprocess.run(["git", "-C", repo, *args], capture_output=True)
    if p.returncode != 0:
        raise RuntimeError("git %s failed: %s" % (" ".join(args), p.stderr.decode("utf-8", "replace").strip()))
    return p.stdout if binary else p.stdout.decode("utf-8")


def sha256(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def split(text: str):
    """-> (preamble, [(num, header_line, rest)]); rest starts with the newline after the header
    and runs to the next header (or EOF), so preamble + sum(header + rest) == text exactly."""
    ms = list(HB_HEADER_RE.finditer(text))
    pre = text[: ms[0].start()]
    blocks = []
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        blocks.append((int(m.group("num")), m.group(0), text[m.end(): end]))
    return pre, blocks


def inside_git_worktree(path: Path):
    """Return the first ancestor (or self) that holds a `.git` entry, else None."""
    p = path.resolve()
    for q in [p, *p.parents]:
        if (q / ".git").exists():
            return q
    return None


# --------------------------------------------------------------------------------- provenance text
def prov_prefix(sess: int) -> str:
    return "> **Provenance (merged s%d, " % sess


def provenance_line(item: dict, sess: int, merge_date: str) -> str:
    head = "%s%s).** " % (prov_prefix(sess), merge_date)
    if item["src"] == "OURS":
        return (
            head
            + "Written on the *Linux seat* line as heartbeat %d, under the working label \"session %d\", "
              "on the date above; the Linux seat's local sync log (untracked, it keeps its last 200 lines) recorded "
              "an HTTP 200 heartbeat sync at %s, within a minute of that time. " % (item["old"], OLD_LINUX_LABEL, item["sync"])
            + "The Mac seat line independently wrote heartbeats 672–679 (672–673 under the label of session 912, "
              "674–679 in its sessions 913–916), and those keep their numbers (owner decision, 2026-10-04). "
            + "This seat's two were renumbered 672→680 and 673→681 at the merge because heartbeat numbers have "
              "to stay unique (six more duplicate numbers would trip the strict lint, and the dashboard attaches "
              "follow-ups by number), and the work they describe is recorded as session %d. " % sess
            + item["note"] + " "
            + "The date above is when it was written: later than 672–673 and 682–685, earlier than 674–679. "
            + "Provenance line added by Claude Fable (Linux seat)."
        )
    return (
        head
        + "Written on the *Mac seat* branch `codex/session-replay-strong-convergence` as heartbeat %d "
          "(session label 912 is that branch's own: its 2026-09-28 continuation of session 912)%s. "
          % (item["old"], item["pub"])
        + "The branch never reached the Mac seat's main line, which later gave the numbers 674–677 to four "
          "different heartbeats (its sessions 913–914); those keep their numbers (owner decision, 2026-10-04). "
        + "When the branch was brought in at this merge its four were renumbered 674–677 → 682–685 because "
          "heartbeat numbers have to stay unique (six more duplicate numbers would trip the strict lint, and the "
          "dashboard attaches follow-ups by number). "
        + "The date above is when it was written: later than 672–673, earlier than 674–681. "
        + "Provenance line added by Claude Fable (Linux seat)."
    )


# ------------------------------------------------------------------------------------------ build
def build(texts: dict, sess: int, merge_date: str):
    pre_t, bt = split(texts["THEIRS2"])
    src_blocks = {k: {b[0]: b for b in split(texts[k])[1][: PIN[k]["entries"] - PIN["BASE"]["entries"]]}
                  for k in ("OURS", "CODEX")}
    assert sorted(src_blocks["OURS"]) == [672, 673], sorted(src_blocks["OURS"])
    assert sorted(src_blocks["CODEX"]) == [672, 673, 674, 675, 676, 677], sorted(src_blocks["CODEX"])
    assert bt[0][0] == 679 and max(b[0] for b in bt) == 679, "THEIRS2 newest is not 679"
    new_blocks, table = [], []
    for item in PLAN:
        n, hdr, rest = src_blocks[item["src"]][item["old"]]
        assert hdr == "### Heartbeat %d" % item["old"], hdr
        lines = rest.split("\n")
        assert lines[0] == "" and lines[1].startswith("**") and lines[1].endswith("**") and lines[2] == "", lines[:3]
        assert rest.endswith("\n\n") and not rest.endswith("\n\n\n"), "unexpected block ending"
        date_old = lines[1]
        if item["src"] == "OURS":
            tag_old, tag_new = "· session %d ·" % OLD_LINUX_LABEL, "· session %d ·" % sess
            assert date_old.count(tag_old) == 1, date_old
            date_new = date_old.replace(tag_old, tag_new, 1)
        else:
            assert date_old.count("· session 912 ·") == 1, date_old
            date_new = date_old
        prov = provenance_line(item, sess, merge_date)
        assert "\n" not in prov
        new_rest = "\n".join([lines[0], date_new, prov] + lines[2:])
        new_blocks.append((item["new"], "### Heartbeat %d" % item["new"], new_rest))
        table.append(dict(merged_number=item["new"], source=item["src"], original_number=item["old"],
                          source_commit=PIN[item["src"]]["commit"], date_line_original=date_old,
                          date_line_merged=date_new, provenance_line=prov))
    insert = "".join(h + r for _, h, r in new_blocks)
    merged = pre_t + insert + texts["THEIRS2"][len(pre_t):]
    return merged, insert, len(pre_t), table


# ------------------------------------------------------------------------------------------ check
def norm_body(rest: str, sess: int, strip_terminal_newlines: bool) -> str:
    """Hash input for one entry. `rest` already excludes the header line. Ignored, and nothing else:
       (1) the provenance line this merge adds (exact prefix, only directly under the date line);
       (2) the session label on the bold date line.
       With strip_terminal_newlines the run of newlines that ends the block (separator before the
       next header, or EOF) is not counted as body; without it the comparison is strict."""
    lines = rest.split("\n")
    if len(lines) > 2 and lines[2].startswith(prov_prefix(sess)):
        del lines[2]
    if len(lines) > 1 and lines[1].startswith("**") and re.search(r"\d{4}-\d{2}-\d{2}", lines[1]):
        lines[1] = re.sub(r"· session \d+[a-z]? ·", "· session # ·", lines[1], count=1)
    out = "\n".join(lines)
    return out.rstrip("\n") if strip_terminal_newlines else out


def run_checks(texts: dict, merged: str, insert: str, cut: int, sess: int, out_dir: Path):
    P, ok = [], True

    def line(s=""):
        P.append(s)

    def check(cond: bool, label: str):
        nonlocal ok
        ok = ok and bool(cond)
        line("  [%s] %s" % ("PASS" if cond else "FAIL", label))
        return cond

    spl = {k: split(v) for k, v in texts.items()}
    pre_m, bm = split(merged)
    T = texts["THEIRS2"]

    line("== 1. THEIRS2 is preserved byte-for-byte ==")
    check(merged[:cut] == T[:cut] and merged[cut + len(insert):] == T[cut:] and merged[cut: cut + len(insert)] == insert,
          "merged == THEIRS2[:%d] + INSERT(%d bytes, %d lines) + THEIRS2[%d:]"
          % (len(T[:cut].encode()), len(insert.encode()), insert.count("\n"), len(T[:cut].encode())))
    check(sha256((merged[:cut] + merged[cut + len(insert):]).encode()) == PIN["THEIRS2"]["sha256"],
          "merged with the inserted block removed has sha256 %s (= THEIRS2 blob)" % PIN["THEIRS2"]["sha256"])
    check(merged.endswith("\n") and not merged.endswith("\n\n") and T[-40:] == merged[-40:],
          "EOF bytes equal THEIRS2's (single final newline; the Mac line's EOF is kept): %r" % merged[-24:])
    (out_dir / "THEIRS2.heartbeats.md").write_text(T, encoding="utf-8")
    (out_dir / "heartbeats.md").write_text(merged, encoding="utf-8")
    d = subprocess.run(["diff", str(out_dir / "THEIRS2.heartbeats.md"), str(out_dir / "heartbeats.md")],
                       capture_output=True)
    dtext = d.stdout.decode("utf-8", "replace")
    (out_dir / "diff-THEIRS2-vs-merged.diff").write_text(dtext, encoding="utf-8")
    dl = dtext.split("\n")
    hunks = [x for x in dl if re.match(r"^\d", x)]
    n_lt = sum(1 for x in dl if x.startswith("<"))
    n_gt = sum(1 for x in dl if x.startswith(">"))
    first_line = T[:cut].count("\n") + 1
    exp_hunk = "%da%d,%d" % (first_line - 1, first_line, first_line + insert.count("\n") - 1)
    line("  `diff THEIRS2 merged`: exit %d, hunks %s, '<' lines %d, '>' lines %d, 'No newline' notes %d"
         % (d.returncode, hunks, n_lt, n_gt, dtext.count("No newline")))
    check(d.returncode == 1 and hunks == [exp_hunk] and n_lt == 0 and n_gt == insert.count("\n")
          and "No newline" not in dtext,
          "diff shows exactly one hunk %s: %d added lines, 0 removed, 0 changed" % (exp_hunk, insert.count("\n")))

    line()
    line("== 2. entry counts and numbers ==")
    counts = {k: len(v[1]) for k, v in spl.items()}
    line("  entries: BASE=%(BASE)d OURS=%(OURS)d THEIRS2=%(THEIRS2)d CODEX=%(CODEX)d" % counts + " MERGED=%d" % len(bm))
    check(all(counts[k] == PIN[k]["entries"] for k in PIN), "source entry counts equal the pinned counts")
    check(len(bm) == counts["THEIRS2"] + 6, "MERGED = THEIRS2 + 6 = %d" % (counts["THEIRS2"] + 6))
    nums = [b[0] for b in bm]
    check(nums[:8] == [685, 684, 683, 682, 681, 680, 679, 678], "first eight numbers, file order: %s" % nums[:8])
    check(nums[6:] == [b[0] for b in spl["THEIRS2"][1]], "numbers after the six new entries equal THEIRS2's sequence")
    dup = sorted(n for n, c in Counter(nums).items() if c > 1)
    dup_t = sorted(n for n, c in Counter(b[0] for b in spl["THEIRS2"][1]).items() if c > 1)
    check(dup == dup_t == HISTORICAL_DUPLICATE_NUMBERS,
          "duplicate numbers in MERGED %s == in THEIRS2 %s == the 6 historical ones" % (dup, dup_t))
    check(all(Counter(nums)[n] == 1 for n in range(672, 686)), "each of 672..685 occurs exactly once")
    check(max(nums) == 685 and nums[0] == 685, "max number 685 is the first entry (emit-heartbeat's next label = 686)")
    check(len(list(HB_HEADER_RE.finditer(merged))) == len(list(HB_HEADER_BASH_RE.finditer(merged))),
          "canonical header count == bash/grep header count == %d" % len(bm))
    check(pre_m == spl["THEIRS2"][0] == spl["OURS"][0] == spl["CODEX"][0] == spl["BASE"][0],
          "preamble identical in BASE, OURS, THEIRS2, CODEX and MERGED (sha256 %s...)" % sha256(pre_m.encode())[:16])

    line()
    line("== 3. every body of OURS, THEIRS2 and CODEX appears exactly once in MERGED ==")
    line("  hash = sha256 of the entry text after its header line, ignoring ONLY (a) the provenance line this merge")
    line("  adds (prefix %r, directly under the date line) and (b) the session label on the bold date line."
         % prov_prefix(sess))
    for mode, strip in (("STRICT (terminal newlines counted)", False), ("BODY (terminal newline run not counted)", True)):
        hm = Counter(sha256(norm_body(r, sess, strip).encode()) for _, _, r in bm)
        line("  -- %s --" % mode)
        union = {}
        for k in ("OURS", "THEIRS2", "CODEX"):
            hs = [(n, sha256(norm_body(r, sess, strip).encode())) for n, _, r in spl[k][1]]
            inner_dup = sum(1 for c in Counter(h for _, h in hs).values() if c > 1)
            bad = [(n, hm[h]) for n, h in hs if hm[h] != 1]
            for n, h in hs:
                union.setdefault(h, []).append((k, n))
            line("     %-7s %d entries; body hashes repeated inside the source itself: %d; "
                 "found exactly once in MERGED: %d; not exactly once: %s"
                 % (k, len(hs), inner_dup, len(hs) - len(bad), bad))
            if strip:
                check(not bad and inner_dup == 0, "%s: all %d bodies appear exactly once in MERGED" % (k, len(hs)))
            else:
                exp_bad = [] if k != "OURS" else [(1, 0)]
                # OURS' final block (the last "### Heartbeat 1" in the file) ends "\n\n"; THEIRS2/CODEX/MERGED end "\n".
                last_ours = spl["OURS"][1][-1]
                if k == "OURS":
                    line("     (expected single strict miss: OURS' final block #%d ends %r, MERGED's final block ends %r)"
                         % (last_ours[0], last_ours[2][-14:], bm[-1][2][-13:]))
                check([b for b in bad] == exp_bad and inner_dup == 0,
                      "%s strict: misses == %s" % (k, exp_bad))
        stray = [n for n, _, r in bm if sha256(norm_body(r, sess, strip).encode()) not in union]
        line("     distinct body hashes in OURS ∪ THEIRS2 ∪ CODEX: %d; MERGED entries: %d; "
             "MERGED entries whose body is in no source: %s" % (len(union), len(bm), stray))
        if strip:
            check(len(union) == len(bm) and not stray,
                  "the union has exactly %d distinct bodies and MERGED holds each once, nothing else" % len(bm))
        else:
            check(len(union) == len(bm) + 1 and not stray,
                  "strict: union has %d = MERGED + 1 (the one EOF-newline variant of the final block)" % len(union))
    lo, lm = spl["OURS"][1][-1], bm[-1]
    check(lo[0] == lm[0] and lo[1] == lm[1] and lo[2] == lm[2] + "\n",
          "that one strict difference is exactly one extra '\\n' at EOF in OURS (BASE has it too; the Mac line deleted it)")

    line()
    line("== 4. the six renumbered entries: what changed, line by line ==")
    src = {"OURS": {b[0]: b for b in spl["OURS"][1][:2]}, "CODEX": {b[0]: b for b in spl["CODEX"][1][:6]}}
    mb = {b[0]: b for b in bm[:6]}
    for item in PLAN:
        _, shdr, srest = src[item["src"]][item["old"]]
        _, mhdr, mrest = mb[item["new"]]
        sl, ml = srest.split("\n"), mrest.split("\n")
        prov_ok = ml[2].startswith(prov_prefix(sess)) and sum(1 for x in ml if x.startswith(prov_prefix(sess))) == 1
        ml2 = ml[:2] + ml[3:]
        diff_idx = [i for i, (a, b) in enumerate(zip(sl, ml2)) if a != b]
        exp_idx = [1] if item["src"] == "OURS" else []
        h_s = sha256(norm_body(srest, sess, False).encode())
        h_m = sha256(norm_body(mrest, sess, False).encode())
        line("  %d <- %s %d | header %r -> %r | body lines %d -> %d (+1 provenance) | differing source line indexes %s"
             % (item["new"], item["src"], item["old"], shdr, mhdr, len(sl), len(ml), diff_idx))
        if diff_idx:
            line("        date line:  %s" % sl[1])
            line("               ->  %s" % ml2[1])
        line("        strict body sha256 %s (source) == %s (merged): %s" % (h_s[:16], h_m[:16], h_s == h_m))
        check(prov_ok and len(ml) == len(sl) + 1 and diff_idx == exp_idx and h_s == h_m
              and mhdr == "### Heartbeat %d" % item["new"] and shdr == "### Heartbeat %d" % item["old"],
              "%d: only the header number%s and one added provenance line differ from %s %d"
              % (item["new"], ", the date-line session label" if exp_idx else "", item["src"], item["old"]))
    check(all(src["OURS"][n][2].split("\n")[1].count("session %d" % OLD_LINUX_LABEL) == 1 for n in (672, 673))
          and all("· session %d ·" % sess in mb[n][2].split("\n")[1] for n in (680, 681))
          and all("· session 912 ·" in mb[n][2].split("\n")[1] for n in (682, 683, 684, 685)),
          "date-line labels: 680, 681 carry session %d; 682..685 carry session 912" % sess)

    line()
    line("== 5. every THEIRS2 entry (672..679 and all older) is byte-identical, header included ==")
    same = sum(1 for a, b in zip(bm[6:], spl["THEIRS2"][1]) if a == b)
    check(same == len(spl["THEIRS2"][1]) == len(bm) - 6, "%d/%d THEIRS2 blocks identical in MERGED" % (same, len(spl["THEIRS2"][1])))
    for n in (679, 678, 677, 676, 675, 674, 673, 672):
        b = next(x for x in bm if x[0] == n)
        line("     %d  %s" % (n, b[2].split("\n")[1]))
    check(next(x for x in bm if x[0] == 678)[2].split("\n")[1]
          == "**2026-10-04 14:35 · session 915 · The count can stay still**",
          "heartbeat 678 still carries `session 915` (needed by tests/session-continuity-browser.js)")
    return ok, P


# ------------------------------------------------------------------------------- scratch-tree runs
def make_scratch(repo: str, scratch_root: Path, name: str, heartbeats_text: str) -> Path:
    d = scratch_root / name
    d.mkdir(parents=True)
    paths = list(SCRIPT_PINS) + SCRATCH_EXTRA
    ar = subprocess.run(["git", "-C", repo, "archive", PIN["THEIRS2"]["commit"], *paths], capture_output=True, check=True)
    subprocess.run(["tar", "-x", "-C", str(d)], input=ar.stdout, check=True)
    (d / "heartbeats.md").write_text(heartbeats_text, encoding="utf-8")
    return d


def run_in(scratch: Path, *argv: str):
    env = {k: v for k, v in os.environ.items() if not k.startswith("PHYSPROOF_")}
    env["GIT_CEILING_DIRECTORIES"] = str(scratch.parent)
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    p = subprocess.run([sys.executable, *argv], cwd=str(scratch), env=env, capture_output=True)
    return p.returncode, p.stdout.decode("utf-8", "replace"), p.stderr.decode("utf-8", "replace")


def parser_checks(repo: str, texts: dict, merged: str, sess: int, scratch_root: Path, out_dir: Path, want_hb_json: bool):
    P, ok = [], True

    def line(s=""):
        P.append(s)

    def check(cond: bool, label: str):
        nonlocal ok
        ok = ok and bool(cond)
        line("  [%s] %s" % ("PASS" if cond else "FAIL", label))
        return cond

    line("== 6. scratch trees (THEIRS2's own parser scripts; outside every git worktree) ==")
    line("  scratch root: %s" % scratch_root)
    trees = {k: make_scratch(repo, scratch_root, k.lower(), v) for k, v in
             (("MERGED", merged), ("THEIRS2", texts["THEIRS2"]), ("OURS", texts["OURS"]), ("CODEX", texts["CODEX"]))}
    for rel, blob in SCRIPT_PINS.items():
        got = git(repo, "hash-object", str(trees["MERGED"] / rel)).strip()
        check(got == blob, "%s in the scratch tree has the pinned blob id %s" % (rel, blob[:12]))

    line()
    line("== 7. scripts/extract-heartbeats.py (dashboard feed) ==")
    ex = {}
    for k, d in trees.items():
        rc, so, se = run_in(d, "scripts/extract-heartbeats.py", "--json")
        if rc != 0:
            check(False, "extract-heartbeats.py --json on %s exit %d: %s" % (k, rc, se[-300:]))
            return ok, P, None
        ex[k] = json.loads(so)
    M, T, O, C = ex["MERGED"], ex["THEIRS2"], ex["OURS"], ex["CODEX"]
    line("  MERGED: count %d, latest_label %s, latest %s" % (M["count"], M["latest_label"], json.dumps(M["latest"], ensure_ascii=False)))
    line("  THEIRS2: count %d, latest_label %s" % (T["count"], T["latest_label"]))
    check(M["count"] == T["count"] + 6 == 684 and M["latest_label"] == "685", "684 entries, latest label 685")
    check(M["entries"][6:] == T["entries"], "all %d THEIRS2 entries are JSON-identical in the merged feed, same order" % len(T["entries"]))
    for s in ("913", "914", "915", "916"):
        a = [e for e in M["entries"] if e["session"] == s]
        b = [e for e in T["entries"] if e["session"] == s]
        check(a == b and len(a) > 0, "entries with session %s: %d in MERGED, identical to THEIRS2's (labels %s)"
              % (s, len(a), [e["label"] for e in a]))
    e678 = [e for e in M["entries"] if e["label"] == "678"]
    check(len(e678) == 1 and e678[0]["session"] == "915" and e678[0]["title"] == "The count can stay still",
          "feed entry 678: session '915', title 'The count can stay still'")
    srcmap = {("OURS", e["label"]): e for e in O["entries"][:2]}
    srcmap.update({("CODEX", e["label"]): e for e in C["entries"][:4]})
    for item, e in zip(PLAN, M["entries"][:6]):
        s = srcmap[(item["src"], str(item["old"]))]
        exp_sess = str(sess) if item["src"] == "OURS" else "912"
        same = all(e[f] == s[f] for f in ("subagent", "date", "time", "title", "authorship", "svg", "haiku")) \
            and e.get("plg") == s.get("plg") and e.get("svg_mobile") == s.get("svg_mobile")
        body_ok = e["body_md"].startswith(prov_prefix(sess)) and e["body_md"].split("\n", 1)[1].lstrip("\n") == s["body_md"]
        check(e["n"] == item["new"] and e["label"] == str(item["new"]) and e["session"] == exp_sess and same and body_ok,
              "feed %d (<- %s %d): session '%s', date %s %s, title %r; date/time/title/svg/haiku/plg equal the source; "
              "body_md = provenance line + source body_md"
              % (item["new"], item["src"], item["old"], e["session"], e["date"], e["time"], e["title"]))
    if want_hb_json:
        rc, so, se = run_in(trees["MERGED"], "scripts/extract-heartbeats.py")
        check(rc == 0 and (trees["MERGED"] / "heartbeats.json").exists(), "heartbeats.json generated: %s" % so.strip())
        shutil.copyfile(trees["MERGED"] / "heartbeats.json", out_dir / "heartbeats.json")

    line()
    line("== 8. scripts/extract-heartbeat-signals.py (.heartbeat-signals.json) ==")
    sig = {}
    for k, d in trees.items():
        rc, so, se = run_in(d, "scripts/extract-heartbeat-signals.py")
        if rc != 0 or not (d / ".heartbeat-signals.json").exists():
            check(False, "extract-heartbeat-signals.py on %s exit %d: %s" % (k, rc, se[-300:]))
            return ok, P, None
        sig[k] = json.loads((d / ".heartbeat-signals.json").read_text(encoding="utf-8"))
        if k == "MERGED":
            (out_dir / "signals-brief.out").write_text(so, encoding="utf-8")
    signals_bytes = (trees["MERGED"] / ".heartbeat-signals.json").read_bytes()
    (out_dir / ".heartbeat-signals.json").write_bytes(signals_bytes)
    for k in ("THEIRS2", "OURS", "CODEX"):
        committed = json.loads(git(repo, "show", "%s:.heartbeat-signals.json" % PIN[k]["commit"]))
        a = dict(committed); b = dict(sig[k]); a.pop("generated_at"); b.pop("generated_at")
        check(a == b, "%s: its committed .heartbeat-signals.json == regeneration from its heartbeats.md, except generated_at "
              "(the file is purely derived)" % k)
    SM, ST = sig["MERGED"], sig["THEIRS2"]
    line("  MERGED: total_heartbeats %d, most_recent_number %s, total_words %d (THEIRS2 %d, %d, %d)"
         % (SM["total_heartbeats"], SM["most_recent_number"], SM["total_words"],
            ST["total_heartbeats"], ST["most_recent_number"], ST["total_words"]))
    check(SM["total_heartbeats"] == 684 and SM["most_recent_number"] == 685, "684 entries, most recent 685")
    delta = len(merged.split("\n")) - len(texts["THEIRS2"].split("\n"))
    old_m = [h for h in SM["heartbeats"] if h["number"] < 680]
    shifted = [dict(h, line_start=h["line_start"] + delta) for h in ST["heartbeats"]]
    check(old_m == shifted, "all %d THEIRS2 signal rows are identical in MERGED except line_start + %d (the inserted lines)"
          % (len(shifted), delta))
    ssrc = {("OURS", h["number"]): h for h in sig["OURS"]["heartbeats"][:2]}
    ssrc.update({("CODEX", h["number"]): h for h in sig["CODEX"]["heartbeats"][:4]})
    new_m = {h["number"]: h for h in SM["heartbeats"] if h["number"] >= 680}
    for item in PLAN:
        m, s = new_m[item["new"]], ssrc[(item["src"], item["old"])]
        exp_sess = sess if item["src"] == "OURS" else 912
        same = all(m[f] == s[f] for f in ("date", "title", "files_cited", "patterns", "affect", "sections"))
        check(same and m["session"] == exp_sess,
              "signals %d (<- %s %d): session %s; date/title/files_cited/patterns/affect/sections equal the source "
              "(the provenance wording adds no affect or pattern token); word_count %d -> %d"
              % (item["new"], item["src"], item["old"], m["session"], s["word_count"], m["word_count"]))

    line()
    line("== 9. scripts/heartbeat-lint.py ==")
    lint = {}
    for k, args in (("MERGED --strict", ("MERGED", ["--strict"])), ("THEIRS2 --strict", ("THEIRS2", ["--strict"])),
                    ("OURS --strict", ("OURS", ["--strict"])), ("MERGED --strict --recent 6", ("MERGED", ["--strict", "--recent", "6"])),
                    ("MERGED --check", ("MERGED", ["--check"])), ("THEIRS2 --check", ("THEIRS2", ["--check"]))):
        rc, so, se = run_in(trees[args[0]], "scripts/heartbeat-lint.py", *args[1])
        lint[k] = (rc, so, se)
        (out_dir / ("lint-%s.out" % k.replace(" ", "").replace("--", "-"))).write_text(
            "$ python3 scripts/heartbeat-lint.py %s   (scratch tree: %s)\nexit %d\n--- stdout\n%s--- stderr\n%s"
            % (" ".join(args[1]), args[0], rc, so, se), encoding="utf-8")
        struct = [x.strip() for x in so.split("\n") if re.search(r"BODYLESS|PLG MISSING|DUPLICATE n|CROSS-PATH|bodyless:|PLG \(|duplicate n:|cross-path count", x)]
        line("  %-28s exit %d | %s" % (k, rc, " | ".join(struct) if struct else so.strip()))
    check(lint["MERGED --strict --recent 6"][0] == 0, "the six new entries pass the strict lint on their own (--recent 6, exit 0)")
    check("DUPLICATE n: 1×2, 2×3, 3×3, 31×2, 92×2, 208×2" in lint["MERGED --strict"][1]
          or "DUPLICATE n" in lint["MERGED --strict"][1] and "DUPLICATE n" in lint["THEIRS2 --strict"][1]
          and [x for x in lint["MERGED --strict"][1].split("\n") if "DUPLICATE n" in x]
          == [x for x in lint["THEIRS2 --strict"][1].split("\n") if "DUPLICATE n" in x],
          "duplicate-number line identical to THEIRS2's (no new duplicate)")
    check("cross-path count: canonical=bash=684" in lint["MERGED --strict"][1], "cross-path count: canonical=bash=684")
    miss_m = re.findall(r"PLG MISSING: .*", lint["MERGED --strict"][1])
    miss_t = re.findall(r"PLG MISSING: .*", lint["THEIRS2 --strict"][1])
    line("  default 20-entry window: MERGED exit %d %s ; THEIRS2 exit %d %s"
         % (lint["MERGED --strict"][0], miss_m, lint["THEIRS2 --strict"][0], miss_t))
    ids = lambda xs: set(re.findall(r"#(\d+)", " ".join(xs)))
    check(ids(miss_m) <= ids(miss_t) and not any(int(n) >= 672 for n in ids(miss_m)),
          "every strict-lint finding on MERGED is already a finding on THEIRS2's own file; none concerns 672..685")
    return ok, P, signals_bytes


# ------------------------------------------------------------------------------------------ xrefs
XREF_EDITS = [("pexp-913-01", 672, 680), ("pexp-913-02", 673, 681)]


def apply_xrefs(text: str):
    """.process-experiments.jsonl: change the originating-heartbeat field of the two Linux-seat rows.
    Byte-preserving: only the substring '"heartbeat": OLD' inside the one line whose id matches."""
    lines = text.split("\n")
    notes = []
    for pid, old, new in XREF_EDITS:
        idx = [i for i, ln in enumerate(lines) if ln.strip() and json.loads(ln).get("id") == pid]
        if len(idx) != 1:
            raise RuntimeError("expected exactly one row with id %s, found %d" % (pid, len(idx)))
        ln = lines[idx[0]]
        cur = json.loads(ln).get("heartbeat")
        if cur == new:
            notes.append("%s line %d: already \"heartbeat\": %d" % (pid, idx[0] + 1, new))
            continue
        needle = '"heartbeat": %d' % old
        if cur != old or ln.count(needle) != 1:
            raise RuntimeError("%s line %d: expected exactly one %r, heartbeat field is %r" % (pid, idx[0] + 1, needle, cur))
        lines[idx[0]] = ln.replace(needle, '"heartbeat": %d' % new, 1)
        assert json.loads(lines[idx[0]])["heartbeat"] == new
        notes.append("%s line %d: \"heartbeat\": %d -> %d" % (pid, idx[0] + 1, old, new))
    return "\n".join(lines), notes


# ------------------------------------------------------------------------------------------- main
def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", required=True, help="directory for the built files and evidence (created)")
    ap.add_argument("--apply", action="store_true", help="write the two files into --worktree (after all checks pass)")
    ap.add_argument("--worktree", help="merge worktree to write into (required with --apply)")
    ap.add_argument("--repo", default=DEFAULT_REPO)
    ap.add_argument("--merge-date", default=None)
    ap.add_argument("--linux-session", type=int, default=917)
    ap.add_argument("--scratch", default=None)
    ap.add_argument("--xrefs", action="store_true")
    ap.add_argument("--with-heartbeats-json", action="store_true")
    ap.add_argument("--allow-main", action="store_true", help="permit --worktree to be the main checkout (it holds sync credentials)")
    ap.add_argument("--force", action="store_true", help="overwrite a worktree heartbeats.md whose content is not recognised")
    a = ap.parse_args()

    merge_date = a.merge_date or DEFAULT_MERGE_DATE
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", merge_date):
        die("--merge-date must be YYYY-MM-DD")
    sess = a.linux_session
    if sess == 905 or sess <= 916:
        die("--linux-session must be a session number above the Mac line's 916 (got %d)" % sess)
    if a.apply and not a.worktree:
        die("--apply needs --worktree")
    repo = a.repo
    out_dir = Path(a.out).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    log = []

    def say(s=""):
        log.append(s)
        print(s)

    say("R1 apply — %s — %s" % ("APPLY" if a.apply else "DRY RUN", datetime.datetime.now().astimezone().isoformat(timespec="seconds")))
    say("repo %s | out %s | merge date %s | linux session %d" % (repo, out_dir, merge_date, sess))
    today = datetime.date.today().isoformat()
    if merge_date != today:
        say("WARNING: merge date %s is not today's local date %s. The provenance lines date the MERGE COMMIT; "
            "if it is created on another day pass --merge-date with that day." % (merge_date, today))
    say()
    say("== 0. inputs and freshness guards (re-derived now) ==")
    guard_ok = True

    def guard(cond: bool, label: str):
        nonlocal guard_ok
        guard_ok = guard_ok and bool(cond)
        say("  [%s] %s" % ("PASS" if cond else "FAIL", label))
        return cond

    texts = {}
    for k, p in PIN.items():
        raw = git(repo, "show", "%s:heartbeats.md" % p["commit"], binary=True)
        guard(sha256(raw) == p["sha256"], "%-7s %s:heartbeats.md sha256 %s... (%d bytes)" % (k, p["commit"][:9], p["sha256"][:16], len(raw)))
        texts[k] = raw.decode("utf-8")
        guard(texts[k].encode("utf-8") == raw and "\r" not in texts[k], "%-7s decodes as UTF-8 losslessly, no CR" % k)
    for k, ref in LIVE_REFS.items():
        try:
            tip = git(repo, "rev-parse", ref).strip()
            blob = git(repo, "rev-parse", "%s:heartbeats.md" % ref).strip()
        except RuntimeError as e:
            guard(False, "%s unreadable: %s" % (ref, e))
            continue
        moved = "" if tip == PIN[k]["commit"] else " (ref now at %s, pinned %s)" % (tip[:9], PIN[k]["commit"][:9])
        guard(blob == PIN[k]["blob"], "%s carries the pinned heartbeats.md blob %s%s" % (ref, PIN[k]["blob"][:12], moved))
    main_file = Path(repo) / "heartbeats.md"
    if main_file.exists():
        guard(sha256(main_file.read_bytes()) == PIN["OURS"]["sha256"],
              "main checkout working file heartbeats.md == committed OURS blob (no uncommitted heartbeat on this seat)")
    else:
        guard(False, "main checkout heartbeats.md not found at %s" % main_file)
    for rel, blob in SCRIPT_PINS.items():
        guard(git(repo, "rev-parse", "%s:%s" % (PIN["THEIRS2"]["commit"], rel)).strip() == blob,
              "THEIRS2 %s is the blob that was read (%s)" % (rel, blob[:12]))
    say("  NOT CHECKED: the remote sourcehut repository itself (no fetch is made here). If the Mac seat has")
    say("               published a heartbeat 680 since the last fetch, the numbers below collide again.")
    if not guard_ok:
        (out_dir / "CHECK.out").write_text("\n".join(log) + "\nRESULT: FAIL (guards)\n", encoding="utf-8")
        die("a freshness guard failed; nothing built. See %s" % (out_dir / "CHECK.out"))

    merged, insert, cut, table = build(texts, sess, merge_date)
    say()
    say("built: %d bytes, %d lines, sha256 %s" % (len(merged.encode()), merged.count("\n"), sha256(merged.encode())))
    say("inserted block: %d bytes, %d lines, placed at line %d (directly above '### Heartbeat 679')"
        % (len(insert.encode()), insert.count("\n"), merged[:cut].count("\n") + 1))
    for t in table:
        say("  %d <- %-5s %d | %s" % (t["merged_number"], t["source"], t["original_number"], t["date_line_merged"]))
    say()
    ok1, lines1 = run_checks(texts, merged, insert, cut, sess, out_dir)
    for x in lines1:
        say(x)

    if a.scratch:
        scratch_root = Path(a.scratch).resolve()
        scratch_root.mkdir(parents=True, exist_ok=True)
        scratch_root = Path(tempfile.mkdtemp(prefix="r1-run-", dir=str(scratch_root)))
    else:
        scratch_root = Path(tempfile.mkdtemp(prefix="r1-scratch-"))
    holder = inside_git_worktree(scratch_root)
    if holder is not None:
        die("scratch dir %s is inside the git worktree %s; pass --scratch DIR outside every worktree" % (scratch_root, holder))
    say()
    ok2, lines2, signals_bytes = parser_checks(repo, texts, merged, sess, scratch_root, out_dir, a.with_heartbeats_json)
    for x in lines2:
        say(x)

    # mapping record for other units (session-numbering record, journals)
    for t in table:
        t["body_sha256_strict"] = sha256(norm_body(
            next(b for b in split(merged)[1] if b[0] == t["merged_number"])[2], sess, False).encode())
    (out_dir / "heartbeat-renumbering.json").write_text(json.dumps({
        "policy": "Mac numbers stand (owner decision 2026-10-04)", "merge_date": merge_date, "linux_session": sess,
        "unchanged": "heartbeats 672..679 and all older entries: byte-identical to %s" % PIN["THEIRS2"]["commit"],
        "renumbered": sorted(table, key=lambda t: t["merged_number"])}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    xref_text, xref_notes, xref_src = None, [], None
    ok3 = True
    if a.xrefs:
        say()
        say("== 10. --xrefs: .process-experiments.jsonl ==")
        if a.worktree and (Path(a.worktree) / ".process-experiments.jsonl").exists():
            xref_src = str(Path(a.worktree) / ".process-experiments.jsonl")
            src_text = Path(xref_src).read_text(encoding="utf-8")
        else:
            xref_src = "%s:.process-experiments.jsonl" % PIN["OURS"]["commit"]
            src_text = git(repo, "show", xref_src)
        try:
            xref_text, xref_notes = apply_xrefs(src_text)
            changed = sum(1 for x, y in zip(src_text.split("\n"), xref_text.split("\n")) if x != y)
            say("  source %s; %d line(s) changed, %d lines total (unchanged count: %s)"
                % (xref_src, changed, len(src_text.split("\n")), len(src_text.split("\n")) == len(xref_text.split("\n"))))
            for n in xref_notes:
                say("  " + n)
            (out_dir / ".process-experiments.jsonl").write_text(xref_text, encoding="utf-8")
        except Exception as e:  # noqa: BLE001
            ok3 = False
            say("  [FAIL] %s" % e)

    ok = ok1 and ok2 and ok3
    deliverable = UNIT_DIR / "heartbeats.merged.md"
    say()
    if deliverable.exists():
        dtxt = deliverable.read_text(encoding="utf-8")
        if dtxt == merged:
            say("this build is byte-identical to the unit deliverable %s" % deliverable)
        else:
            dl, ml = dtxt.split("\n"), merged.split("\n")
            nd = sum(1 for x, y in zip(dl, ml) if x != y) if len(dl) == len(ml) else -1
            say("NOTE: this build differs from the unit deliverable %s in %s line(s) — expected only when "
                "--merge-date / --linux-session differ from the deliverable's (it was built with 2026-10-05 / 917); "
                "then exactly the 6 provenance lines (and 2 date lines for another session) differ."
                % (deliverable, nd if nd >= 0 else "a different number of"))
    say("RESULT: %s" % ("PASS" if ok else "FAIL"))

    (out_dir / "CHECK.out").write_text("\n".join(log) + "\n", encoding="utf-8")  # kept even if the apply step stops
    wrote = []
    if ok and a.apply:
        wt = Path(a.worktree).resolve()
        top = Path(git(str(wt), "rev-parse", "--show-toplevel").strip()).resolve()
        if top != wt:
            die("--worktree %s is not a git worktree top level (top level is %s)" % (wt, top))
        if wt == Path(repo).resolve() and not a.allow_main:
            die("--worktree is the main checkout, which holds dashboard sync credentials; refusing without --allow-main")
        target = wt / "heartbeats.md"
        stages = git(str(wt), "ls-files", "-u", "--", "heartbeats.md").strip().split("\n")
        stages = [s.split() for s in stages if s.strip()]
        cur = sha256(target.read_bytes()) if target.exists() else None
        if stages:
            got = {s[2]: s[1] for s in stages}
            exp = {"1": PIN["BASE"]["blob"], "2": PIN["OURS"]["blob"], "3": PIN["THEIRS2"]["blob"]}
            if got != exp and not a.force:
                die("worktree heartbeats.md is unmerged with unexpected stages %s (expected %s)" % (got, exp))
            say("worktree heartbeats.md: unmerged, stages 1/2/3 = BASE/OURS/THEIRS2 blobs as pinned")
        else:
            known = {PIN["THEIRS2"]["sha256"]: "THEIRS2", PIN["OURS"]["sha256"]: "OURS", sha256(merged.encode()): "this build"}
            if cur not in known and not a.force:
                die("worktree heartbeats.md is not unmerged and its content (sha256 %s) is none of THEIRS2/OURS/this build; "
                    "refusing without --force" % cur)
            say("worktree heartbeats.md: not unmerged, current content = %s" % known.get(cur, "unrecognised (forced)"))
        todo = [(target, merged.encode("utf-8")), (wt / ".heartbeat-signals.json", signals_bytes)]
        if a.xrefs and xref_text is not None:
            todo.append((wt / ".process-experiments.jsonl", xref_text.encode("utf-8")))
        if a.with_heartbeats_json:
            todo.append((wt / "heartbeats.json", (out_dir / "heartbeats.json").read_bytes()))
        for path, data in todo:
            tmp = path.with_name(path.name + ".r1tmp")
            tmp.write_bytes(data)
            os.replace(tmp, path)
            wrote.append(path)
            say("WROTE %s (%d bytes, sha256 %s)" % (path, len(data), sha256(data)))
        tracked = [str(p.relative_to(wt)) for p in wrote if p.name != "heartbeats.json"]
        say("next (orchestrator, not run here): git -C %s add -- %s" % (wt, " ".join(tracked)))
    elif a.apply:
        say("NOT APPLIED: a check failed.")
    else:
        say("dry run: nothing written outside %s and the scratch dir %s" % (out_dir, scratch_root))

    (out_dir / "CHECK.out").write_text("\n".join(log) + "\n", encoding="utf-8")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
