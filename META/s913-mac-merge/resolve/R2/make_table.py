#!/usr/bin/env python3
"""R2 make_table (READ-ONLY): TABLE.tsv from apply.py's plan, versions.tsv, a dry run's
MANIFEST.tsv / COUNTS.tsv and S1's regenerate commands.   python3 make_table.py DRYRUN_DIR > TABLE.tsv"""
import csv, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apply as A
U = os.path.dirname(os.path.abspath(__file__))
dry = sys.argv[1]
ver = {r["path"]: r for r in csv.DictReader(open(os.path.join(U, "versions.tsv")), delimiter="\t")}
man = {r["path"]: r for r in csv.DictReader(open(os.path.join(dry, "MANIFEST.tsv")), delimiter="\t")}
cnt = {r["store"]: r for r in csv.DictReader(open(os.path.join(dry, "COUNTS.tsv")), delimiter="\t")}
s1 = {r["path"]: r for r in csv.DictReader(open(os.path.join(U, "..", "..", "understand", "S1", "TABLE.csv")))}
EXC = {  # REGENERATE.md exception list: static generator, named, NOT run by this unit
 ".sorry-db", ".references-db", ".audit-db", ".axiom-stratification.json", ".axiom-dependency-matrix.json",
 ".module-import-graph.json", ".axiom-discharge-report.json", ".conditional-form-report.json",
 ".exfalso-vacuous-report.json", ".unused-hypothesis-report.json", ".conclusion-defeq-report.json",
 ".construction-tautology-report.json", ".degenerate-witness-report.json", ".dimensional-consistency-report.json",
 ".totalised-operator-axiom-report.json", ".allsets-quantification-report.json",
 ".sketch-db.json", ".statement-validation.json", ".triage-report.json", ".mathlib-gaps.json",
 ".effort-summary.json", "data/experiment-benchmark.json"}
WHO = {
 "JOURNAL/activity.log": "appended by scripts/emit.sh on every emit and by lifecycle scripts; this machine's daemons append about 4 lines a minute; landing step appends the post-snapshot tail (LANDING.md)",
 ".proof-kind-history.jsonl": "scripts/push-dashboard.sh:995-1040 upserts the row keyed by .session-number at every push (first: session-917 close-out; it replaces the re-keyed 917 row)",
 ".retrospective.json": "scripts/retrospective.py at make end (keeps last 100: the 5 oldest records leave the file at the session-917 close-out, as after precedent 8b0a50c80)",
 ".proof-metrics-db": "scripts/proof-metrics.sh at make session / make end (appends, keeps last 100)",
 ".process-experiments.jsonl": "scripts/process-experiment.py log/measure/record (only writer; rewrites all rows, keeps unknown fields)",
 ".sorry-db": "bash scripts/sorry-scan.sh (make scan; make session/end); carries sorrys[] history from the existing file, re-derives nodes[]/stats/line/blocks from the Lean tree. EXCEPTION LIST (REGENERATE.md #1)",
 ".session-number": "scripts/start-session.sh:190 writes N at a session start; that session's close-out commits it. Merge commit = 916; landing writes 917 into main's working tree (LANDING.md step 4)",
 ".sysmetrics.lock": "scripts/emit-sysmetrics.py:35 (singleton pid lock of this machine's running daemon, pid 7194)",
 ".daemon-registry.json": "scripts/emit-sysmetrics.py:33, push-inverter.sh, daemon-supervisor.py:49 (rewritten every 30-60 s by the running daemons)",
 ".auto-emit-state.json": "scripts/auto-emit-thinking.py:43 (this machine's emitted-key cursor)",
 ".emit-stats-done": "scripts/emit.sh:492-497 (`date -Iseconds >` after each stats delivery; rewritten every minute here)",
 ".last-build-emit": "scripts/lake-build.sh:235 (stamp of this machine's last build emit)",
 ".journal-quality.json": "scripts/journal-quality.py at make end (adds the entry for the closing session; 917 at this machine's close-out)",
 ".emission-compliance.json": "scripts/emission-compliance.py at make end (appends the closing session's record, keeps last 50)",
 ".proposals.json": "scripts/proposal-queue.py (governance; not run here)",
 ".mathlib-contributions.json": "hand-maintained tracker (Mac line edited it; no generator)",
 ".architecture-layers-baseline.json": "hand ratchet, gate: make architecture-layers",
 "data/progress-evidence.json": "hand-authored by the Mac line (new file)",
 "JOURNAL/TEMPLATE.md": "hand-authored (Mac line's session-916 lifecycle rewrite)",
 ".papers-db": "scripts/papers-db tooling at paper work; only OURS changed it",
 ".briefing-section-manifest.json": "python3 scripts/sync-briefing-doc.py --write (scripts/sync-briefing-doc.py:39,154); hand-triggered when the briefing composer changes",
 ".session-continuity.json": "python3 scripts/build-session-continuity.py (Mac-added; rebuilt by make deploy, published as-is by make end per fleet-2 X1b); must be rebuilt if another unit adds JOURNAL/continuity records — not on R2's exception list (see REGENERATE.md, not-listed table)",
 ".claude/skills/papers-index/SKILL.md": "hand-authored; no generator",
}
CLASS = {}
for p in A.BUILT: CLASS[p] = "HISTORY-BEARING (union built)"
CLASS["JOURNAL/activity.log"] = "HISTORY-BEARING append-only log (built)"
CLASS[".sorry-db"] = "HISTORY-BEARING sorrys[] + REGENERABLE nodes[]/stats (built)"
for p in A.THEIRS_CHECK_ONLY: CLASS[p] = "SESSION NUMBER (check only)"
for p in A.RUNTIME_OURS: CLASS[p] = "RUNTIME"
for p in A.OURS_ONLY: CLASS[p] = "HAND-AUTHORED, changed by OURS only"
CLASS[".papers-db"] = "HISTORY-BEARING, changed by OURS only"
for p in A.THEIRS_HISTORY: CLASS[p] = "HISTORY-BEARING (union == THEIRS2)" if p.startswith(".") and p not in (".mathlib-contributions.json", ".architecture-layers-baseline.json") else "HAND-AUTHORED, changed by the Mac line only"
for p in A.REGEN_THEIRS: CLASS[p] = "REGENERABLE" + (" [exception list]" if p in EXC else "")
RULE = {
 "JOURNAL/activity.log": "THEIRS2's file + the lines main added since BASE, in order; session markers 913 -> 917 on the listed lines only (activity-rewrites.tsv)",
 ".proof-kind-history.jsonl": "union keyed by session: THEIRS2 rows verbatim (Mac 913..916 stand); main's local row 913 re-keyed 917 with merge_rekey; differing dates of row 912 (main, CODEX) kept in merge_variants",
 ".retrospective.json": "sessions[] union keyed by session of BASE, main, THEIRS2 (no conflict, no re-key needed); other fields THEIRS2's; updated = latest",
 ".proof-metrics-db": "union keyed by timestamp of BASE, main, THEIRS2, CODEX; ascending",
 ".process-experiments.jsonl": "main's rows (THEIRS2 == BASE); created_session/measured_session 913 -> 917 and heartbeat 672/673 -> 680/681 on the local records, with merge_rekey; ids unchanged",
 ".sorry-db": "THEIRS2's file; per (record, field) main's change is taken where THEIRS2 kept BASE's value (2 `blocks` fields)",
 ".session-number": "THEIRS2's blob (916), already in the worktree; NOT written by apply.py",
}
print("path\tclass\tsources compared (blob ids BASE / OURS / THEIRS2 / CODEX / main working file; main dirty?)\tmerged content rule\t"
      "rows/records before -> after\twho regenerates it and when")
for p in sorted(ver):
    v = ver[p]
    src = f"{v['BASE']} / {v['OURS']} / {v['THEIRS2']} / {v['CODEX']} / {v['MAIN_WT']} ({v['main_dirty']})"
    if p in A.NOT_R2:
        print("\t".join([p, "NOT R2's", src, A.NOT_R2[p], "", ""])); continue
    m = man[p]
    rule = RULE.get(p) or {"OURS blob (RUNTIME)": "OURS' committed blob: the merge commit does not change the path, so landing leaves main's live copy alone",
                           "OURS blob (only OURS changed)": "OURS' blob (THEIRS2 == BASE, checked)",
                           "THEIRS2 blob (union == THEIRS2)": "THEIRS2's blob; guard: main holds no record THEIRS2 lacks (CHECK.out)",
                           "THEIRS2 blob (REGENERABLE)": "THEIRS2's blob = the Mac line's published session-916 close-out value; it describes the Mac tree at 39e63df19, not the merged tree; main's dirty copy not taken"}[m["rule"]]
    if p in cnt:
        c = cnt[p]
        rows = f"{c['unit']}: BASE {c['BASE']}, OURS {c['OURS']}, MAIN {c['MAIN_DIRTY']}, THEIRS2 {c['THEIRS2']}" + (f", CODEX {c['CODEX']}" if c['CODEX'] else "") + f" -> MERGED {c['MERGED']} ({c['note']})"
    else:
        rows = f"blob copy: {m['bytes']} bytes, {m['lines']} lines"
    who = WHO.get(p)
    if who is None:
        if p.startswith("Papers/"):
            print("\t".join([p, CLASS[p], src, rule, rows, "hand-authored paper source / exported page; no generator run by the lifecycle"])); continue
        cmd = s1.get(p, {}).get("regenerate_command", "") or "(see writers-scan.txt)"
        who = f"{cmd} — at this machine's session-917 close-out (make end) or the next make session" + ("; EXCEPTION LIST: may be regenerated in the worktree before the merge commit (REGENERATE.md)" if p in EXC else "")
    print("\t".join([p, CLASS[p], src, rule, rows, who]))
