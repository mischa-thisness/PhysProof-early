#!/usr/bin/env python3
"""Build evidence-backed progress panels without running Lean or accessing the network.

Historical comparisons use the same named, authored declaration cohort in
declaring-module-v1 kernel censuses. Generated constants are outside this
denominator. Compiler reuse is a separate measurement of direct constant-use
edges, never import edges. This script cannot attest its own publication.
"""
from __future__ import annotations

import argparse
from collections import defaultdict
from datetime import datetime, timezone
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import sys
import tarfile

from _lean_comments import strip_comments_and_strings
from _lean_decl_re import DECL_RE
from _session_continuity import build_report
from _input_fingerprint import validation_build_reader

ROOT = Path(__file__).resolve().parents[1]
KERNEL = {"propext", "Classical.choice", "Quot.sound"}


def digest(data):
    return hashlib.sha256(data if isinstance(data, bytes) else data.encode()).hexdigest()


def read_json(path, default=None):
    try:
        return json.loads(Path(path).read_text())
    except (OSError, ValueError):
        return default


def local_build_evidence(root):
    """A matching full local build is distinct from replay and publication."""
    reader = validation_build_reader()
    try:
        source_hash = reader.fingerprint(root)
        path, receipt, matching = reader.build_receipt(root, source_hash)
    except (OSError, ValueError):
        matching = False
    if matching:
        return dict(status='available', revision=None, recorded_at=receipt.get('checked_at'),
                    fingerprint=source_hash,
                    reference=dict(file=path, line=1, name='Local full-build receipt'),
                    detail='Successful local full Lean build matches the current Lean sources and build configuration; retained log hash verified. No Git revision, independent replay or publication is attested.')
    exit_path = root / '.last-build-output.exit'
    try:
        build_exit = exit_path.read_text().strip()
        recorded_at = datetime.fromtimestamp(exit_path.stat().st_mtime, timezone.utc).isoformat()
    except OSError:
        build_exit, recorded_at = None, None
    return dict(status='partial' if build_exit == '0' else 'unavailable', revision=None,
                recorded_at=recorded_at,
                detail='Last build exited 0; this exit file has no Git revision binding. It is not an independent replay.'
                if build_exit == '0' else 'No matching successful local full-build receipt available.')


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], stderr=subprocess.PIPE, timeout=90)


def normalize_name(name):
    return re.sub(r"^_private\..*?\.\d+\.", "", name)


def reference(row, revision=None):
    r = {k: row[k] for k in ("name", "file", "line", "kind") if k in row}
    if revision:
        r["revision"] = revision
    return r


def assumption_reference(name, inv):
    row=inv.get(name) or inv.get(normalize_name(name))
    if not row or row.get("ambiguous"):
        return None
    private=re.match(r"^_private\.(.*?)\.\d+\.",name)
    if private and private[1]!=row.get("module"):
        return None
    return reference(row)


def scan_source(source, file):
    """Authored names only; namespace and section nesting are distinct.

    Signature hashes conservatively flag textual changes, not semantic
    equivalence. Strings in a signature are hashed from the original source
    so changing a string literal cannot look like the same statement.
    """
    clean = strip_comments_and_strings(source)
    lines = clean.splitlines(keepends=True)
    stack, rows, offset = [], [], 0
    contexts=[[]]
    context_continuation=False
    for num, line in enumerate(lines, 1):
        opening = re.match(r"^\s*(?:(?:noncomputable|public|private)\s+)?(namespace|section)\b\s*([^\s]*)", line)
        ending = re.match(r"^\s*end\b\s*([^\s]*)", line)
        if opening:
            stack.append((opening[1], opening[2]))
            contexts.append([])
            context_continuation=False
        elif ending and stack:
            if ending[1]:
                while stack:
                    popped = stack.pop()
                    contexts.pop()
                    if popped[1] == ending[1]:
                        break
            else:
                stack.pop()
                contexts.pop()
            context_continuation=False
        else:
            match = DECL_RE.match(line)
            if match:
                context_continuation=False
                short = match["name"]
                ns = ".".join(x[1] for x in stack if x[0] == "namespace")
                name = short[7:] if short.startswith("_root_.") else (ns + "." if ns else "") + short
                rows.append(dict(name=name, file=file, line=num, kind=match["kind"],
                                 module=file[:-5].replace("/", "."),
                                 context=" ".join(" ".join(c) for c in contexts),
                                 command_start=offset, start=offset + match.end("name")))
            elif re.match(r"^\s*(?:variables?|universes?|include|omit|open|attribute|set_option|local\s+(?:instance|notation)|scoped)\b",line):
                contexts[-1].append(line.strip())
                context_continuation=True
            elif context_continuation and (not line.strip() or line[0].isspace()):
                contexts[-1].append(line.strip())
            elif line.strip():
                context_continuation=False
        offset += len(line)
    out = {}
    for i, row in enumerate(rows):
        end = rows[i+1]["command_start"] if i+1 < len(rows) else len(clean)
        segment = clean[row["start"]:end]
        # Only a top-level :=/where starts the body; binders may have defaults.
        depth, cut = 0, len(segment)
        for m in re.finditer(r"[()\[\]{}]|:=|\bwhere\b|\n\s*(?:end|namespace|section|#\w+|open|variable)\b", segment):
            token = m[0]
            if token in "([{":
                depth += 1
            elif token in ")]}":
                depth = max(0, depth-1)
            elif depth == 0:
                cut = m.start(); break
        signature = segment[:cut]
        original = source[row["start"]:row["start"]+cut]
        # Include literal values that the comment/string masker removed.
        literals = re.findall(r'"(?:[^"\\]|\\.)*"', original)
        row["signature_hash"] = digest(" ".join(signature.split()) + json.dumps(literals)
                                       + " CONTEXT " + " ".join(row.pop("context").split()))
        row.pop("start")
        row.pop("command_start")
        if row["name"] in out:
            out[row["name"]]["ambiguous"] = True
        else:
            out[row["name"]] = row
    return out


def source_files(root, revision=None):
    if revision:
        commit=git(root,"rev-parse","--verify","--end-of-options",revision+"^{commit}").decode().strip()
        archive = git(root, "archive", commit, "PhysProof", "PhysProof.lean")
        with tarfile.open(fileobj=io.BytesIO(archive)) as tf:
            return {m.name: tf.extractfile(m).read() for m in tf.getmembers()
                    if m.isfile() and m.name.endswith(".lean")}
    paths = sorted((root / "PhysProof").rglob("*.lean"))
    if (root / "PhysProof.lean").exists():
        paths.append(root / "PhysProof.lean")
    return {str(p.relative_to(root)): p.read_bytes() for p in paths}


def source_fingerprint(files):
    return digest("\n".join(f"{n}\t{digest(b)}" for n,b in sorted(files.items())))


def inventory(files):
    result = {}
    for path, content in files.items():
        for name, row in scan_source(content.decode(), path).items():
            if name in result:
                result[name]["ambiguous"] = True
            else:
                result[name] = row
    return result


VALID_CENSUS_SCOPES = ("declaring-module-v1", "declaring-module-v2-all-constants")


def valid_census(census):
    if not isinstance(census, dict) or census.get("query_scope") not in VALID_CENSUS_SCOPES:
        return False
    try:
        modules = census["module_totals"]
        return (isinstance(census["impure"], dict)
                and sum(m["pure"] + m["impure"] for m in modules.values()) == census["scanned"]
                and sum(m["pure"] for m in modules.values()) == census["pure"]
                and len(census["impure"]) == census["impure_count"]
                and census["pure"]+len(census["impure"]) == census["scanned"]
                and all(isinstance(n,str) and isinstance(r,dict) and r.get("module") in modules
                        and isinstance(r.get("axioms"),list) and all(isinstance(a,str) for a in r["axioms"])
                        for n,r in census["impure"].items()))
    except (KeyError, TypeError):
        return False


def strict_census_status(root, census, pure=None):
    """Consult axiom-closure-census.census_status when content-binding metadata is present."""
    if not isinstance(census, dict):
        return None
    has_binding = ("binding" in census or "binding_sha256" in census
                   or (isinstance(pure, dict) and ("binding" in pure or "binding_sha256" in pure)))
    if not has_binding:
        return None
    script = root / "scripts/axiom-closure-census.py"
    if not script.exists():
        script = ROOT / "scripts/axiom-closure-census.py"
    if not script.exists():
        return None
    try:
        spec = importlib.util.spec_from_file_location("_progress_census_status", script)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        if not hasattr(mod, "census_status"):
            return None
        pure_arg = pure if isinstance(pure, dict) and pure else getattr(mod, "_UNSET", None)
        return mod.census_status(census, pure_arg, root=root)
    except Exception:
        return {"current": False, "status": "unverified", "reasons": ["census_status evaluation failed"]}


def review_matches_snapshot(review, side, revision, sources_hash, census):
    """Pin a reviewed historical pairing, not a fabricated generation receipt."""
    return bool(isinstance(review,dict)
                and review.get(side+"_revision")==revision
                and review.get(side+"_source_fingerprint")==sources_hash
                and review.get(side+"_census_fingerprint")==digest(json.dumps(census,sort_keys=True)))


class CensusView(dict):
    """Validated in-memory lookup; attributes are never read from input JSON."""
    def __init__(self, census):
        super().__init__(census)
        self.complete=valid_census(census)
        self.private_records=defaultdict(list)
        for name,rec in (census.get("impure",{}) if self.complete else {}).items():
            if name.startswith("_private."):
                self.private_records[(normalize_name(name),rec.get("module"))].append(rec)


def closure(name, inv, census):
    row = inv.get(name)
    complete=census.complete if isinstance(census,CensusView) else valid_census(census)
    if not row or row.get("ambiguous") or not complete:
        return None
    if row.get("module") not in census["module_totals"]:
        return None
    rec = census["impure"].get(name)
    if rec is None:
        # Private declaration names encode a compiler-local prefix.
        candidates = (census.private_records.get((name,row["module"]),[])
                      if isinstance(census,CensusView) else
                      [r for n,r in census["impure"].items()
                       if normalize_name(n) == name and r.get("module") == row["module"]])
        if len(candidates) > 1:
            return None
        rec = candidates[0] if candidates else None
    if rec is None and "_pure_names" in census and name not in census["_pure_names"]:
        return None
    if rec and (rec.get("module") != row["module"] or not isinstance(rec.get("axioms"),list)):
        return None
    return set(rec.get("axioms", [])) - KERNEL if rec else set()


def compare_snapshots(before, after, before_census, after_census):
    before_census,after_census=CensusView(before_census),CensusView(after_census)
    matched = set(before) & set(after)
    result = {k: [] for k in ("retired_axioms", "newly_pure", "reduced_assumptions", "regressions",
                               "unknown", "assumption_changes", "statement_changes")}
    result.update(introduced=[reference(after[n]) for n in sorted(set(after)-set(before))],
                  removed=[reference(before[n]) for n in sorted(set(before)-set(after))],
                  cohort=dict(matched=len(matched),before=len(before),after=len(after)))
    for name in sorted(matched):
        a, b = closure(name,before,before_census), closure(name,after,after_census)
        ref = reference(after[name])
        if a is None or b is None:
            result["unknown"].append(ref); continue
        if before[name].get("signature_hash") != after[name].get("signature_hash"):
            result["statement_changes"].append(ref); continue
        if a != b:
            change = dict(ref,removed=sorted(a-b),added=sorted(b-a))
            result["assumption_changes"].append(change)
            if b < a:
                result["reduced_assumptions"].append(change)
            if b-a:
                result["regressions"].append(change)
        retired = before[name]["kind"] == "axiom" and after[name]["kind"] in ("theorem","lemma","def") and name not in b
        if retired:
            result["retired_axioms"].append(ref)
        if a and not b:
            result["newly_pure"].append(dict(ref,promotion_kind="axiom_to_theorem" if retired else "existing_declaration"))
    result["cohort"]["measured_unchanged_statements"]=len(matched)-len(result["unknown"])-len(result["statement_changes"])
    return result


def compiler_edges(documents):
    consumers = defaultdict(set)
    for doc in documents:
        for key, ref in doc.get("references", {}).items():
            try:
                target = json.loads(key)["c"]
                name = normalize_name(target["n"])
                if not target.get("m", "").startswith("PhysProof"):
                    continue
            except (KeyError, TypeError, ValueError):
                continue
            for use in ref.get("usages", []) or []:
                if len(use) >= 5 and isinstance(use[4], str) and use[4]:
                    consumer = normalize_name(use[4])
                    if consumer != name:
                        consumers[name].add(consumer)
    return dict(consumers)


def compiler_source_current(root, rel, artifact):
    """An isolated checkout may share a read-only cache with identical source.

    New checkout mtimes alone do not invalidate those bytes. The cache-owning
    source must itself predate its compiler artifact, and bytes must match.
    A copied cache with no such binding remains stale.
    """
    source=root/rel
    try:
        if artifact.stat().st_mtime >= source.stat().st_mtime:
            return True
        lake=root/".lake"
        if lake.is_symlink():
            owner=lake.resolve().parent/rel
            return (owner.is_file() and artifact.stat().st_mtime >= owner.stat().st_mtime
                    and owner.read_bytes()==source.read_bytes())
    except OSError:
        pass
    return False


def load_compiler(root, files, inv):
    docs, missing, stale, malformed = [], [], [], []
    for rel, source in files.items():
        path = root / ".lake/build/lib/lean" / (rel[:-5] + ".ilean")
        doc = read_json(path)
        if doc is None:
            missing.append(rel); continue
        if not isinstance(doc,dict) or not isinstance(doc.get("references"),dict):
            malformed.append(rel); continue
        if not compiler_source_current(root,rel,path):
            stale.append(rel); continue
        docs.append(doc)
    # Enclosing generated constants are retained as concrete compiler references
    # but only source-resolvable authored consumers appear in this public view.
    raw = compiler_edges(docs)
    edges = {n: {c for c in consumers if c in inv and not inv[c].get("ambiguous")}
             for n, consumers in raw.items()}
    status = "unavailable" if not docs else "partial" if missing or stale or malformed else "available"
    return edges, status, dict(modules_measured=len(docs),missing_modules=missing,
                              stale_modules=stale,malformed_modules=malformed,
                              excluded_unresolved_consumers=sum(len(cs-edges.get(n,set())) for n,cs in raw.items()))


def domain(file):
    parts = file.split("/")
    return "/".join(parts[1:3]) if len(parts)>3 else (parts[1] if len(parts)>1 else "Other")


def reuse_item(ref, consumers, inv, status):
    if ref.get("name") not in inv or inv[ref["name"]].get("ambiguous"):
        status="unavailable"
    groups = defaultdict(list)
    for name in sorted(consumers.get(ref["name"],set())):
        if name in inv:
            groups[domain(inv[name]["file"])].append(reference(inv[name]))
    return dict(declaration=ref, consumer_count=None if status == "unavailable" else sum(map(len,groups.values())),
                domains=[dict(name=k,consumers=v) for k,v in sorted(groups.items())],
                status=status, limits=["Direct compiler constant-use references; deduplicated authored consumers, not imports or a transitive impact estimate."])


def frontier_delta(prerequisites, before, after, before_census, after_census):
    before_census,after_census=CensusView(before_census),CensusView(after_census)
    result={k:[] for k in ("cleared","became_blocked","unknown","introduced","removed")}
    for p in prerequisites:
        n=p["name"]
        if n not in before and n in after:
            result["introduced"].append(p); continue
        if n in before and n not in after:
            result["removed"].append(p); continue
        a,b=closure(n,before,before_census),closure(n,after,after_census)
        if a is None or b is None:
            result["unknown"].append(p)
        elif before[n].get("signature_hash") != after[n].get("signature_hash"):
            result["unknown"].append(p)
        elif a and not b:
            result["cleared"].append(p)
        elif not a and b:
            result["became_blocked"].append(p)
    return result


def publication_evidence(receipts, head):
    candidates=[r for r in receipts if isinstance(r,dict) and r.get("commit") and r.get("verified_at")]
    if not candidates:
        return dict(status="unavailable",revision=None,recorded_at=None,detail="No checked publication receipt is available.")
    last=max(candidates,key=lambda r:r["verified_at"])
    return dict(status="available" if last["commit"]==head else "stale",revision=last["commit"],
                recorded_at=last["verified_at"],reference=last.get("reference"),
                detail="Last separately recorded live verification; generating this payload does not verify its publication.")


_NOT_COMPARED=object()


def current_artifact_fingerprint(root):
    """`envcheck.sh --fingerprint` for `root`'s compiled artifacts, or None.

    The replay receipt binds compiled artifacts, not a Git revision, so the
    right currency test is this fingerprint (s920 R7 ii); about 0.5 s.
    """
    script=ROOT/"scripts/envcheck.sh"
    try:
        r=subprocess.run(["bash",str(script),"--fingerprint"],cwd=str(root),capture_output=True,text=True,timeout=120)
    except (OSError,subprocess.SubprocessError):
        return None
    out=r.stdout.strip()
    return out if r.returncode==0 and re.fullmatch(r"[0-9a-f]{64}",out) else None


def replay_evidence(text, head, current_fingerprint=_NOT_COMPARED):
    """Replay receipt status. build() passes the current artifact
    fingerprint (None when it cannot be computed): a CLEAN receipt about
    other artifacts is `stale`, a receipt that was not clean stays
    `unavailable` whatever it is about, and an uncomputable fingerprint is
    `unavailable`, never the `partial` badge a current CLEAN replay gets."""
    lines=text.splitlines()
    if len(lines)<3 or not lines[2].startswith("Environment replay:"):
        return dict(status="unavailable",revision=None,recorded_at=None,detail="No completed replay receipt found. A checker installation or build is not a replay verdict.")
    result=dict(status="partial" if "CLEAN (" in lines[2] else "unavailable",revision=None,
                recorded_at=lines[1],detail=lines[2]+"; cache binds compiled artifacts, not a recorded Git revision.",fingerprint=lines[0])
    if current_fingerprint is _NOT_COMPARED:
        return result
    if current_fingerprint is None:
        return dict(result,status="unavailable",current_fingerprint=None,
                    detail=lines[2]+"; review status unknown: the current artifact fingerprint could not be computed, so this receipt cannot be bound to the artifacts on disk.")
    result["current_fingerprint"]=current_fingerprint
    if current_fingerprint!=lines[0]:
        moved=" (receipt fingerprint "+lines[0][:12]+", current "+current_fingerprint[:12]+")."
        # s920 review D3: only a CLEAN receipt verified anything, so only a
        # CLEAN one about other artifacts becomes `stale`. A receipt that
        # was not clean stays `unavailable` and must not read as verified.
        if result["status"]!="partial":
            return dict(result,detail=lines[2]+"; not a clean replay, and about artifacts since rebuilt"+moved)
        return dict(result,status="stale",
                    detail=lines[2]+"; replay verified artifacts since rebuilt"+moved)
    return result


def panel(items, status="available", limits=None):
    return dict(status=status,items=items,limits=limits or [])


def limits_list(value):
    return value if isinstance(value,list) else [value] if value else []


def annotation_row(entry):
    return dict(entry,limits=limits_list(entry.get("limits")))


def resolve_ref(ref, inv, revision=None):
    if isinstance(ref,str):
        ref={"name":ref}
    if not isinstance(ref,dict):
        return {}
    if ref.get("revision") and not revision:
        return dict(ref)
    row=inv.get(ref.get("name"))
    return dict(ref,**reference(row,revision)) if row and not row.get("ambiguous") else dict(ref)


def recent_session_activity(root):
    """Authored outcomes remain records, never inferred proof promotions."""
    report=build_report(root)
    sessions=report.get('sessions',{})
    ids=sorted((sid for sid in sessions if sid.isdigit()),key=int,reverse=True)[:1]
    fields=('id','session_id','title','outcome','author','recorded_at','record_path',
            'investigation_id','evidence_valid','conflict')
    items=[{k:row.get(k) for k in fields} for sid in ids
           for row in reversed(sessions[sid].get('records',[sessions[sid]]))]
    followups=[{k:row.get(k) for k in ('id','author','recorded_at','summary','status',
                                     'evidence_valid','conflict')}
               for row in report.get('followups',[]) if row.get('session_id') in ids]
    return dict(status='available' if items else 'unavailable',items=items,
                followups=followups,
                latest_session=ids[0] if ids else None,
                limits=['Authored session outcomes are distinct from reviewed mathematical comparisons and verification receipts.'])


def build(root):
    annotation=read_json(root/"data/progress-evidence.json",{})
    if not isinstance(annotation,dict):
        annotation={}
    files=source_files(root)
    inv=inventory(files)
    head=git(root,"rev-parse","HEAD").decode().strip()
    source_hash=source_fingerprint(files)
    annotation_status="unavailable"
    if annotation.get("reviewed_revision"):
        try:
            reviewed_hash=source_fingerprint(source_files(root,annotation["reviewed_revision"]))
            annotation_status="available" if reviewed_hash==source_hash else "stale"
        except (OSError,ValueError,subprocess.SubprocessError):
            pass
    # s920 R7 i: how far HEAD has moved past the hand-reviewed revision
    # (`git rev-list --count <reviewed>..HEAD`); None when not measurable.
    review_lag_commits=None
    if annotation.get("reviewed_revision"):
        try:
            review_lag_commits=int(git(root,"rev-list","--count",annotation["reviewed_revision"]+"..HEAD").decode().strip())
        except (OSError,ValueError,subprocess.SubprocessError):
            review_lag_commits=None
    census=read_json(root/".axiom-closure-census.json",{})
    snapshots={}
    def snapshot(rev):
        if rev not in snapshots:
            commit=git(root,"rev-parse","--verify","--end-of-options",rev+"^{commit}").decode().strip()
            blobs=source_files(root,commit)
            c=json.loads(git(root,"show",commit+":.axiom-closure-census.json"))
            fingerprint=source_fingerprint(blobs)
            snapshots[rev]=(inv if fingerprint==source_hash else inventory(blobs),c,commit,fingerprint)
        return snapshots[rev]

    census_status="unavailable"
    census_binding=None
    pure=read_json(root/".axiom-closure-pure.json",{})
    if valid_census(census):
        strict=strict_census_status(root,census,pure)
        if isinstance(strict,dict):
            if strict.get("current") is True:
                census_status="available"; census_binding="content-binding"
            else:
                census_status="stale"
        else:
            newest=max((root/n).stat().st_mtime for n in files)
            if census.get("lean_max_mtime",0)>=newest:
                census_status="available"; census_binding="source-mtime"
            else:
                try:
                    recorded=git(root,"log","-1","--format=%H","--",".axiom-closure-census.json").decode().strip()
                    _i, old, commit, old_hash=snapshot(recorded)
                    reviewed=any(review_matches_snapshot(e.get("historical_census_review",{}),side,commit,old_hash,old)
                                 for e in annotation.get("comparisons",[]) for side in ("before","after"))
                    if old==census and old_hash==source_hash and reviewed:
                        census_status="available";census_binding=commit
                    else:
                        census_status="stale"
                except (OSError,ValueError,subprocess.SubprocessError):
                    census_status="stale"
    usable_census=dict(census) if census_status=="available" else {}
    pure_pair_match=(pure.get("census_id")==census.get("census_id")
                     if census.get("census_id")
                     else pure.get("lean_max_mtime")==census.get("lean_max_mtime"))
    if (usable_census and pure.get("query_scope")==census.get("query_scope")
            and pure_pair_match
            and isinstance(pure.get("pure_names"),list) and len(pure["pure_names"])==census.get("pure")):
        usable_census["_pure_names"]={normalize_name(n) for n in pure["pure_names"]}
    dividends=[]
    reviewed_snapshots=set()
    for event in annotation.get("comparisons",[]):
        item=annotation_row(event)
        try:
            a,ac,ar,ah=snapshot(event["before_revision"])
            b,bc,br,bh=snapshot(event["after_revision"])
            review=event.get("historical_census_review",{})
            if not (review_matches_snapshot(review,"before",ar,ah,ac)
                    and review_matches_snapshot(review,"after",br,bh,bc)):
                raise ValueError("No exact reviewed source/census pairing for these historical snapshots")
            reviewed_snapshots.update((ar,br))
            item.update(compare_snapshots(a,b,ac,bc))
            item.update(before_revision=ar,after_revision=br,status="available" if valid_census(ac) and valid_census(bc) else "unavailable")
            for key in ("retired_axioms","newly_pure","reduced_assumptions","introduced","removed","regressions","statement_changes","unknown","assumption_changes"):
                for r in item[key]:
                    r["revision"]=ar if key=="removed" else br
                    if r["name"] in inv and not inv[r["name"]].get("ambiguous"):
                        r["current_ref"]=reference(inv[r["name"]])
            item["limits"]+= ["Same authored names in kernel-scanned modules. Generated declarations are excluded. Header and local-context text changes, additions and removals are separate from promotions.",
                               "Historical census/source pairing was reviewed retrospectively and pinned to these hashes; the original census did not record a whole-source fingerprint. The textual signature guard is not elaborated-type equivalence; these milestone types were separately reviewed."]
        except (OSError,ValueError,KeyError,subprocess.SubprocessError) as exc:
            item.update(status="unavailable",limits=["Historical inputs unavailable: "+str(exc)[:180]])
        dividends.append(item)

    global_categories=annotation.get("assumption_categories",{})
    landmarks=[]
    for entry in annotation.get("landmarks",[]):
        row=annotation_row(entry);ref=resolve_ref(entry.get("declaration",{}),inv)
        axioms=closure(ref.get("name"),inv,usable_census)
        categories=dict(global_categories,**entry.get("assumption_categories",{})) if annotation_status=="available" else {}
        assumptions=[]
        for ax in sorted(axioms or []):
            category=categories.get(ax,"unclassified" if annotation_status!="available" else
                                    "open_proof" if ax=="sorryAx" else "compiler_trust" if "native_decide" in ax else "unclassified")
            assumptions.append(dict(name=ax,category=category,reference=assumption_reference(ax,inv)))
        row.update(declaration=ref,annotation_status=annotation_status,status="unknown" if axioms is None else "kernel_pure" if not axioms else "assumptions_remaining",
                   kernel_pure=None if axioms is None else not axioms,assumption_count=None if axioms is None else len(axioms),assumptions=assumptions)
        landmarks.append(row)

    scope=[]
    for entry in annotation.get("scope_gains",[]):
        row=annotation_row(entry)
        row["source"]=resolve_ref(entry.get("source",{}),inv)
        name=row["source"].get("name")
        row["status"]=("stale" if annotation_status=="stale" else "verified"
                       if annotation_status=="available" and name in inv and closure(name,inv,usable_census)==set() else "unknown")
        scope.append(row)

    edges,compiler_status,coverage=load_compiler(root,files,inv)
    reuse=[reuse_item(resolve_ref(r,inv),edges,inv,compiler_status)
           for r in annotation.get("reuse_candidates",[]) if isinstance(r,dict) and r.get("name")]

    frontier=[];movement=[]
    for entry in annotation.get("frontier",[]):
        row=annotation_row(entry);prereqs=[]
        for p in entry.get("prerequisites",[]):
            ref=resolve_ref(p,inv);ax=closure(ref.get("name"),inv,usable_census)
            prereqs.append(dict(ref,status="unknown" if ax is None else "cleared" if not ax else "assumptions_remaining"))
        row.update(target=resolve_ref(entry.get("target",{}),inv),prerequisites=prereqs,
                   cleared_count=sum(p["status"]=="cleared" for p in prereqs),
                   remaining_count=sum(p["status"]=="assumptions_remaining" for p in prereqs),
                   unknown_count=sum(p["status"]=="unknown" for p in prereqs))
        row["status"]="unknown" if row["unknown_count"] or not prereqs else "prerequisites_cleared" if not row["remaining_count"] else "prerequisites_remaining"
        frontier.append(row)
        base=entry.get("before_revision")
        if not base and entry.get("comparison_id"):
            base=next((e.get("before_revision") for e in dividends if e.get("id")==entry["comparison_id"]),None)
        change=dict(id=entry.get("id"),label=entry.get("label"),target=row["target"],from_revision=base,to_revision=head)
        if base:
            try:
                a,ac,ar,_=snapshot(base)
                if ar not in reviewed_snapshots:
                    raise ValueError("Historical frontier snapshot lacks an exact reviewed pairing")
                change.update(frontier_delta(entry.get("prerequisites",[]),a,inv,ac,usable_census),status="available",from_revision=ar)
            except (OSError,ValueError,subprocess.SubprocessError):
                change.update(status="unavailable",cleared=[],became_blocked=[],unknown=prereqs,introduced=[],removed=[])
        else:
            change.update(status="unavailable",cleared=[],became_blocked=[],unknown=prereqs,introduced=[],removed=[])
        movement.append(change)

    dead=[]
    for entry in annotation.get("dead_ends",[]):
        row=annotation_row(entry);ref=resolve_ref(entry.get("witness",{}),inv)
        ax=closure(ref.get("name"),inv,usable_census)
        row.update(witness=ref,verification_status="stale" if annotation_status=="stale" else "verified"
                   if annotation_status=="available" and ax==set() else "unknown")
        dead.append(row)

    receipts=[]
    for p in (root/"META").glob("*/publication-receipt.json"):
        receipt=read_json(p,{})
        if isinstance(receipt,dict):
            receipts.append(dict(receipt,reference={"file":str(p.relative_to(root)),"line":1,"name":"Publication receipt"}))
    # s920 R7 iii: the untracked, gitignored receipt push-dashboard.sh writes
    # after it has checked a publish live. Untracked on purpose: committing a
    # receipt moves HEAD past the commit it names.
    live_receipt=root/".publication-receipt.json"
    for receipt in limits_list(read_json(live_receipt,None)):
        if isinstance(receipt,dict):
            receipts.append(dict(receipt,reference={"file":live_receipt.name,"line":1,"name":"Publication receipt"}))
    try:
        clean_source=source_hash==source_fingerprint(source_files(root,head))
    except subprocess.SubprocessError:
        clean_source=False
    dirty=not clean_source or bool(git(root,"status","--porcelain","--untracked-files=no").strip())
    replay_text=(root/".envcheck-result").read_text() if (root/".envcheck-result").exists() else ""
    _rl=replay_text.splitlines()
    replay_receipt_shape=len(_rl)>=3 and _rl[2].startswith("Environment replay:")
    evidence=dict(source=dict(status="dirty" if dirty else "available",revision=head,recorded_at=None,
                             detail="Working tree differs from this commit." if dirty else "Committed source revision.",
                             lean_source_unchanged=clean_source,fingerprint=source_hash),
                  replay=replay_evidence(replay_text,head,current_artifact_fingerprint(root) if replay_receipt_shape else None),
                  publication=publication_evidence(receipts,head))
    evidence["build"]=local_build_evidence(root)
    for p in receipts:
        hashes=p.get("source_sha256",{})
        if hashes and all(n in files and digest(files[n])==h for n,h in hashes.items()) and p.get("dashboard_build_status")=="clean":
            evidence["build"].update(reference=p["reference"],verified_source_subset_revision=p.get("commit"),
                                      verified_source_subset_count=len(hashes),
                                      detail=evidence["build"]["detail"]+" Published source receipt matches "+str(len(hashes))+" current Lean files; this is a subset, not a whole-tree build attestation.")
    annotation_panel_status=census_status if annotation_status=="available" else annotation_status
    result=dict(schema_version=1,generated_at=datetime.now(timezone.utc).isoformat(),source_revision=head,
                session_activity=recent_session_activity(root),
                dividends=panel(dividends,"available" if dividends and all(e.get("status")=="available" for e in dividends) else "partial" if dividends else "unavailable"),
                landmarks=panel(landmarks,annotation_panel_status),scope_gains=panel(scope,annotation_panel_status),
                reuse=panel(reuse,compiler_status if annotation_status=="available" else annotation_status,["Coverage and stale compiler inputs are reported; partial counts are lower bounds."]),
                frontier=panel(frontier,annotation_panel_status,["Cleared means the recorded prerequisite has kernel-pure closure; it says nothing about feasibility or pending design decisions."]),
                dead_ends=panel(dead,annotation_panel_status),evidence=evidence,
                methodology=dict(kernel_pure="Only propext, Classical.choice and Quot.sound in the axiom closure. This is not a claim about physical truth, useful hypotheses, or statement quality.",
                                 comparison="Exact revision snapshots; common authored names in fully scanned modules. Statement text changes, additions, deletions and unknown evidence cannot become promotions.",
                                 reuse="Compiler .ilean references with enclosing declarations; deduplicated source-resolvable direct consumers, excluding self references. Domains are source-directory groups, not independently reviewed scientific disciplines.",
                                 frontier="Reviewed recorded prerequisites only; snapshot and historical movement remain separate. New prerequisites are additions, not cleared blockers.",
                                 coverage=coverage,census_status=census_status,census_binding=census_binding,
                                 census_query_scope=census.get("query_scope") if isinstance(census,dict) else None,
                                 census_scanned_scope=("all compiled module constants including private and generated internal constants"
                                                       if isinstance(census,dict) and census.get("query_scope")=="declaring-module-v2-all-constants"
                                                       else "authored module constants"
                                                       if isinstance(census,dict) and census.get("query_scope")=="declaring-module-v1"
                                                       else None),
                                 annotation_status=annotation_status,annotation_revision=annotation.get("reviewed_revision"),
                                 review_lag_commits=review_lag_commits,
                                 fingerprints=dict(lean_sources=source_hash,census=digest(json.dumps(census,sort_keys=True)),annotations=digest(json.dumps(annotation,sort_keys=True)))))
    movement_bases={e.get("from_revision") for e in movement if e.get("from_revision")}
    result["frontier"]["movement"]=dict(status="available" if movement and all(e["status"]=="available" for e in movement) else "partial" if movement else "unavailable",
                                         from_revision=next(iter(movement_bases)) if len(movement_bases)==1 else None,to_revision=head,items=movement,
                                         newly_exposed=annotation.get("newly_exposed",[]),
                                         limits=["Only explicit reviewed new gaps are listed; lack of a historical snapshot is unknown, not zero movement."])
    return result


def main():
    ap=argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root",type=Path,default=ROOT)
    ap.add_argument("--output",type=Path)
    args=ap.parse_args()
    output=args.output or args.root/".progress-observatory.json"
    result=build(args.root.resolve())
    output.write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
    print("Progress observatory: "+", ".join(k+"="+str(len(result[k]["items"]))+" ("+result[k]["status"]+")" for k in ("dividends","landmarks","scope_gains","reuse","frontier","dead_ends")))
    return 0


if __name__=="__main__":
    raise SystemExit(main())
