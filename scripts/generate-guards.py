#!/usr/bin/env python3
"""generate-guards.py -- Generate assert_no_sorry guards from .sorry-db.

Reads .sorry-db for status:done entries and inserts inline assert_no_sorry
lines into each corresponding .lean file. Idempotent: running twice does
not duplicate guards.

Skip list is computed automatically from .contagion-db — no manual
maintenance needed. Declarations poisoned by transitive sorry chains
are skipped until their upstream dependencies are resolved.

HARD ERROR if .contagion-db is older than .sorry-db — run `make contagion` first.

Usage:
  python3 scripts/generate-guards.py              # insert guards into .lean files
  python3 scripts/generate-guards.py --dry-run     # show what would be inserted
  python3 scripts/generate-guards.py --check       # report missing guards (exit 1 if any)
  python3 scripts/generate-guards.py --prune       # remove guards for reverted sorrys
  python3 scripts/generate-guards.py --audit       # cross-reference guards/contagion/sorry-db
"""

import json
import os
import re
import sys
import argparse
import glob as globmod

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONTAGION_DB = os.path.join(PROJECT_DIR, ".contagion-db")

GUARD_HEADER = "-- ============================================================"
GUARD_SUBHEADER = "-- Sorry regression guards (auto-generated from .sorry-db)"
GUARD_FOOTER = "-- ============================================================"
GUARD_IMPORT = "import Mathlib.Util.AssertNoSorry"

GUARD_PATTERN = re.compile(r"^assert_no_sorry\s+(\S+)")
COMMENTED_GUARD_PATTERN = re.compile(r"^--\s*assert_no_sorry\s+(\S+)")
NAMESPACE_PATTERN = re.compile(r"^namespace\s+(\S+)")
SECTION_PATTERN = re.compile(r"^section\s*(\S*)")
END_PATTERN = re.compile(r"^end\s+(\S+)")
END_BARE_PATTERN = re.compile(r"^end\s*$")
DECL_KEYWORDS = r"(?:def|noncomputable\s+def|theorem|lemma|instance|structure|class|abbrev|noncomputable\s+instance|noncomputable\s+abbrev|opaque|axiom)"


# ============================================================
# Transitive sorry skip list — computed from .contagion-db
# ============================================================

def load_contagion_skip_set():
    """Build skip set from .contagion-db automatically.

    Returns a set of declaration names that are transitively poisoned
    by sorry'd definitions. These are theorem/lemma names that appear
    as downstream users of sorry'd defs in the contagion graph.

    Falls back to empty set if .contagion-db doesn't exist or is stale.
    """
    if not os.path.isfile(CONTAGION_DB):
        print("  WARNING: .contagion-db not found — run `make contagion` first",
              file=sys.stderr)
        print("  Proceeding without transitive skip list (guards may fail on build)",
              file=sys.stderr)
        return set()

    try:
        with open(CONTAGION_DB) as f:
            db = json.load(f)
    except (json.JSONDecodeError, OSError) as e:
        print(f"  WARNING: .contagion-db unreadable ({e})", file=sys.stderr)
        return set()

    # Collect all names transitively poisoned by sorry'd definitions.
    # The contagion-db stores chains where each chain is a sorry'd def
    # with its direct_user_names (declarations that use the sorry'd value).
    # We need the FULL transitive closure, but direct_user_names already
    # includes the full downstream set per the contagion analyzer.
    poisoned = set()
    for chain in db.get("chains", []):
        for name in chain.get("direct_user_names", []):
            poisoned.add(name)
        # The sorry'd def itself is also poisoned (if it's somehow marked done)
        poisoned.add(chain.get("name", ""))

    poisoned.discard("")
    return poisoned


def load_sorry_db():
    """Load and return the sorry-db as a dict."""
    with open(SORRY_DB) as f:
        return json.load(f)


def get_done_decl_names():
    """Return set of all decl_names with status:done in sorry-db."""
    db = load_sorry_db()
    return {e.get("decl_name", "") for e in db.get("sorrys", [])
            if e.get("status") == "done"} - {""}


def get_open_decl_names():
    """Return set of all decl_names with status != done in sorry-db."""
    db = load_sorry_db()
    return {e.get("decl_name", "") for e in db.get("sorrys", [])
            if e.get("status") != "done"} - {""}


# ============================================================
# Sorry-db queries
# ============================================================

def get_done_entries():
    """Return done entries from .sorry-db grouped by file.

    Only generates guards for theorem/lemma kinds. Definitions (def, instance,
    structure, abbrev, opaque) are skipped because they transitively propagate
    sorry values — a done def that uses a sorry'd helper will cause
    assert_no_sorry to fail even though the def's own body is sorry-free.
    """
    GUARD_KINDS = {"theorem", "lemma"}
    db = load_sorry_db()
    by_file = {}
    for e in db.get("sorrys", []):
        if e.get("status") != "done":
            continue
        kind = e.get("kind", "unknown")
        if kind not in GUARD_KINDS:
            continue
        fpath = e.get("file", "")
        name = e.get("decl_name", "")
        if not fpath or not name:
            continue
        if fpath not in by_file:
            by_file[fpath] = []
        entry = (name, e.get("line", 0))
        if entry not in by_file[fpath]:
            by_file[fpath].append(entry)
    return by_file


# ============================================================
# Namespace resolution
# ============================================================

def parse_scope_stack(lines, up_to_line):
    """Parse namespace/section/end to build scope stack at a given line.

    Handles:
      - `namespace Foo` ... `end Foo`
      - `section Name` ... `end Name`
      - `section` ... `end` (anonymous sections)
    """
    stack = []  # list of (kind, name) where kind is "namespace" or "section"
    for i in range(up_to_line):
        line = lines[i].strip()
        m = NAMESPACE_PATTERN.match(line)
        if m:
            stack.append(("namespace", m.group(1)))
            continue
        m = SECTION_PATTERN.match(line)
        if m:
            stack.append(("section", m.group(1) or ""))
            continue
        m = END_PATTERN.match(line)
        if m:
            end_name = m.group(1)
            # Pop matching entry from stack (search from top)
            for j in range(len(stack) - 1, -1, -1):
                if stack[j][1] == end_name:
                    stack.pop(j)
                    break
            continue
        if END_BARE_PATTERN.match(line):
            # Anonymous end — pop the last anonymous section
            for j in range(len(stack) - 1, -1, -1):
                if stack[j][0] == "section" and stack[j][1] == "":
                    stack.pop(j)
                    break
    return stack


def resolve_decl_name(filepath, decl_name, line_hint, primary_ns, skip_set):
    """Resolve a declaration name to the form that assert_no_sorry needs.

    Returns the name as it should appear inside a `namespace {primary_ns}` block,
    or None if the declaration can't be found or is in the skip set.
    """
    if decl_name in skip_set:
        return None
    last_component = decl_name.rsplit(".", 1)[-1]
    if last_component in skip_set:
        return None

    try:
        with open(filepath) as f:
            lines = f.readlines()
    except OSError:
        return None

    # Find the declaration — first try near the hint, then full file
    found_name = None
    found_line = None

    search_range = range(max(0, line_hint - 5), min(len(lines), line_hint + 5))
    for i in search_range:
        if re.search(rf'{DECL_KEYWORDS}\s+{re.escape(decl_name)}\b', lines[i]):
            found_name = decl_name
            found_line = i
            break

    if found_name is None:
        for i, line in enumerate(lines):
            if re.search(rf'{DECL_KEYWORDS}\s+{re.escape(decl_name)}\b', line):
                found_name = decl_name
                found_line = i
                break

    if found_name is None:
        return None

    # Determine namespace context using proper scope parsing
    stack = parse_scope_stack(lines, found_line)
    # Build namespace path from only namespace entries (not sections)
    ns_parts = [name for kind, name in stack if kind == "namespace" and name]
    full_ns = ".".join(ns_parts)

    if primary_ns and full_ns.startswith(primary_ns):
        relative_ns = full_ns[len(primary_ns):].lstrip(".")
        return f"{relative_ns}.{found_name}" if relative_ns else found_name
    return found_name


def detect_primary_namespace(filepath):
    """Detect the outermost namespace used in the file (typically 'PhysProof')."""
    try:
        with open(filepath) as f:
            for line in f:
                m = NAMESPACE_PATTERN.match(line.strip())
                if m:
                    return m.group(1)
    except OSError:
        pass
    return None


# ============================================================
# Guard reading/writing
# ============================================================

def get_existing_guards(filepath):
    """Return set of declaration names already guarded in the file (active only)."""
    guards = set()
    try:
        with open(filepath) as f:
            for line in f:
                m = GUARD_PATTERN.match(line.strip())
                if m:
                    guards.add(m.group(1))
    except OSError:
        pass
    return guards


def get_all_guards(filepath):
    """Return set of all guard names including commented-out ones."""
    guards = set()
    try:
        with open(filepath) as f:
            for line in f:
                stripped = line.strip()
                m = GUARD_PATTERN.match(stripped)
                if m:
                    guards.add(m.group(1))
                m = COMMENTED_GUARD_PATTERN.match(stripped)
                if m:
                    guards.add(m.group(1))
    except OSError:
        pass
    return guards


def needs_import(filepath):
    """Check if file already imports AssertNoSorry."""
    try:
        with open(filepath) as f:
            content = f.read()
        return GUARD_IMPORT not in content and "Mathlib.Util.AssertNoSorry" not in content
    except OSError:
        return True


def insert_guards(filepath, entries, skip_set, dry_run=False):
    """Insert assert_no_sorry lines for missing guards. Idempotent.

    entries is a list of (decl_name, line_hint) tuples.
    Returns (count_inserted, list_of_names, list_of_skipped).
    """
    existing = get_existing_guards(filepath)
    all_known = get_all_guards(filepath)  # includes commented-out guards
    primary_ns = detect_primary_namespace(filepath)

    resolved = []
    skipped = []
    for decl_name, line_hint in entries:
        if decl_name in all_known:
            continue
        name = resolve_decl_name(filepath, decl_name, line_hint, primary_ns, skip_set)
        if name is None:
            skipped.append(decl_name)
            continue
        if name in all_known:
            continue
        resolved.append(name)

    if not resolved:
        return 0, [], skipped

    new_guards = sorted(set(resolved))

    if dry_run:
        return len(new_guards), new_guards, skipped

    with open(filepath) as f:
        content = f.read()

    # Add import if needed
    if needs_import(filepath):
        lines = content.split("\n")
        last_import_idx = -1
        for i, line in enumerate(lines):
            if line.startswith("import "):
                last_import_idx = i
        if last_import_idx >= 0:
            lines.insert(last_import_idx + 1, GUARD_IMPORT)
        else:
            insert_idx = 0
            in_dash_block = False
            for i, line in enumerate(lines):
                stripped = line.strip()
                if stripped.startswith("/- @dashboard"):
                    in_dash_block = True
                    continue
                if in_dash_block:
                    if stripped == "-/":
                        in_dash_block = False
                        insert_idx = i + 1
                    continue
                if stripped and not stripped.startswith("--"):
                    insert_idx = i
                    break
            lines.insert(insert_idx, GUARD_IMPORT)
        content = "\n".join(lines)

    guard_lines = [f"assert_no_sorry {name}" for name in new_guards]
    guard_block = "\n".join(guard_lines)

    if GUARD_SUBHEADER in content:
        sub_idx = content.index(GUARD_SUBHEADER)
        footer_search_start = sub_idx + len(GUARD_SUBHEADER)
        if GUARD_FOOTER in content[footer_search_start:]:
            footer_idx = content.index(GUARD_FOOTER, footer_search_start)
            section = content[sub_idx:footer_idx]
            end_ns_pattern = re.compile(r'^end \S+', re.MULTILINE)
            end_ns_match = end_ns_pattern.search(section)
            if end_ns_match:
                insert_idx = sub_idx + end_ns_match.start()
                content = content[:insert_idx] + guard_block + "\n" + content[insert_idx:]
            else:
                content = content[:footer_idx] + guard_block + "\n" + content[footer_idx:]
        else:
            nl = content.index("\n", sub_idx)
            content = content[:nl + 1] + guard_block + "\n" + content[nl + 1:]
    else:
        section = "\n\n" + GUARD_HEADER + "\n" + GUARD_SUBHEADER + "\n"
        if primary_ns:
            section += f"namespace {primary_ns}\n"
        section += guard_block + "\n"
        if primary_ns:
            section += f"end {primary_ns}\n"
        section += GUARD_FOOTER + "\n"
        content = content.rstrip() + section

    with open(filepath, "w") as f:
        f.write(content)
    return len(new_guards), new_guards, skipped


# ============================================================
# Prune: remove guards for sorrys that reverted to open
# ============================================================

def prune_guards(dry_run=False):
    """Remove guards for declarations no longer marked done in sorry-db.

    Also removes guards for declarations that are now in the contagion
    skip set (newly discovered transitive sorry dependency).

    Returns (files_modified, guards_removed, guards_uncommented).
    """
    done_names = get_done_decl_names()
    skip_set = load_contagion_skip_set()

    files_modified = 0
    total_removed = 0
    total_uncommented = 0

    for lean_file in globmod.glob(os.path.join(PROJECT_DIR, "PhysProof/**/*.lean"),
                                  recursive=True):
        try:
            with open(lean_file) as f:
                lines = f.readlines()
        except OSError:
            continue

        new_lines = []
        changed = False
        removed_in_file = []
        uncommented_in_file = []

        # Track if we're inside the guard section
        in_guard_section = False
        guard_section_empty = True

        for line in lines:
            stripped = line.strip()

            if GUARD_SUBHEADER in stripped:
                in_guard_section = True

            if in_guard_section and GUARD_FOOTER in stripped:
                in_guard_section = False

            # Active guard line
            m = GUARD_PATTERN.match(stripped)
            if m:
                guard_name = m.group(1)
                last_comp = guard_name.rsplit(".", 1)[-1] if "." in guard_name else guard_name

                if last_comp not in done_names and guard_name not in done_names:
                    # Declaration reverted — remove the guard entirely
                    removed_in_file.append(guard_name)
                    changed = True
                    continue
                elif last_comp in skip_set or guard_name in skip_set:
                    # Transitively poisoned — comment it out
                    new_lines.append(
                        f"-- {stripped}  -- skip: transitive sorry (auto)\n")
                    uncommented_in_file.append(guard_name)
                    changed = True
                    if in_guard_section:
                        guard_section_empty = False
                    continue
                else:
                    if in_guard_section:
                        guard_section_empty = False

            # Commented-out guard — check if it can be re-activated
            cm = COMMENTED_GUARD_PATTERN.match(stripped)
            if cm:
                guard_name = cm.group(1)
                last_comp = guard_name.rsplit(".", 1)[-1] if "." in guard_name else guard_name
                in_done = last_comp in done_names or guard_name in done_names
                in_skip = last_comp in skip_set or guard_name in skip_set

                if in_done and not in_skip:
                    # Upstream sorry resolved — re-activate the guard
                    new_lines.append(f"assert_no_sorry {guard_name}\n")
                    uncommented_in_file.append(f"+{guard_name}")
                    changed = True
                    if in_guard_section:
                        guard_section_empty = False
                    continue
                elif not in_done:
                    # Not done anymore — remove entirely
                    removed_in_file.append(guard_name)
                    changed = True
                    continue
                else:
                    if in_guard_section:
                        guard_section_empty = False

            new_lines.append(line)

        if changed:
            rel = os.path.relpath(lean_file, PROJECT_DIR)
            if not dry_run:
                with open(lean_file, "w") as f:
                    f.writelines(new_lines)

            files_modified += 1
            total_removed += len(removed_in_file)
            total_uncommented += len(uncommented_in_file)

            verb = "Would" if dry_run else "Did"
            if removed_in_file:
                print(f"  {verb} remove {len(removed_in_file)} guards in {rel}")
                for name in removed_in_file:
                    print(f"    - {name}")
            if uncommented_in_file:
                for name in uncommented_in_file:
                    if name.startswith("+"):
                        print(f"    reactivated: {name[1:]}")
                    else:
                        print(f"    commented: {name}")

    return files_modified, total_removed, total_uncommented


# ============================================================
# Cleanup: comment out guards for currently-poisoned declarations
# ============================================================

def cleanup_poisoned_guards(skip_set, dry_run=False):
    """Comment out existing guards for declarations in the skip set.

    Returns count of guards commented out.
    """
    total = 0
    for lean_file in globmod.glob(os.path.join(PROJECT_DIR, "PhysProof/**/*.lean"),
                                  recursive=True):
        try:
            with open(lean_file) as f:
                lines = f.readlines()
        except OSError:
            continue

        count = 0
        changed = False
        for i, line in enumerate(lines):
            stripped = line.strip()
            if stripped.startswith("--"):
                continue
            m = GUARD_PATTERN.match(stripped)
            if m:
                guard_name = m.group(1)
                last_component = guard_name.rsplit(".", 1)[-1] if "." in guard_name else guard_name
                if guard_name in skip_set or last_component in skip_set:
                    lines[i] = f"-- {stripped}  -- skip: transitive sorry (auto)\n"
                    count += 1
                    changed = True

        if changed:
            rel = os.path.relpath(lean_file, PROJECT_DIR)
            if not dry_run:
                with open(lean_file, "w") as f:
                    f.writelines(lines)
                print(f"  Commented {count} poisoned guards in {rel}")
            else:
                print(f"  Would comment {count} poisoned guards in {rel}")
            total += count
    return total


# ============================================================
# Audit: cross-reference guards, sorry-db, contagion-db
# ============================================================

def audit():
    """Cross-reference all data sources and report anomalies."""
    skip_set = load_contagion_skip_set()
    done_names = get_done_decl_names()
    open_names = get_open_decl_names()

    # Collect all active guards across all files
    all_active_guards = {}  # name -> filepath
    all_commented_guards = {}  # name -> filepath
    for lean_file in globmod.glob(os.path.join(PROJECT_DIR, "PhysProof/**/*.lean"),
                                  recursive=True):
        rel = os.path.relpath(lean_file, PROJECT_DIR)
        try:
            with open(lean_file) as f:
                for line in f:
                    stripped = line.strip()
                    m = GUARD_PATTERN.match(stripped)
                    if m:
                        all_active_guards[m.group(1)] = rel
                    m = COMMENTED_GUARD_PATTERN.match(stripped)
                    if m:
                        all_commented_guards[m.group(1)] = rel

        except OSError:
            pass

    issues = []

    # 1. Active guards for non-done declarations (will fail build)
    for name, filepath in sorted(all_active_guards.items()):
        last_comp = name.rsplit(".", 1)[-1] if "." in name else name
        if last_comp not in done_names and name not in done_names:
            if last_comp in open_names or name in open_names:
                issues.append(("CRITICAL", f"Guard for OPEN sorry: {name} in {filepath}"))
            else:
                issues.append(("WARNING", f"Guard for unknown decl: {name} in {filepath}"))

    # 2. Active guards for poisoned declarations (will fail build)
    for name, filepath in sorted(all_active_guards.items()):
        last_comp = name.rsplit(".", 1)[-1] if "." in name else name
        if last_comp in skip_set or name in skip_set:
            issues.append(("CRITICAL",
                           f"Active guard for poisoned decl: {name} in {filepath} "
                           f"(should be commented out)"))

    # 3. Commented guards that could be reactivated (upstream resolved)
    for name, filepath in sorted(all_commented_guards.items()):
        last_comp = name.rsplit(".", 1)[-1] if "." in name else name
        in_done = last_comp in done_names or name in done_names
        in_skip = last_comp in skip_set or name in skip_set
        if in_done and not in_skip:
            issues.append(("INFO",
                           f"Reactivatable guard: {name} in {filepath} "
                           f"(upstream sorry resolved)"))

    # 4. Done theorems/lemmas with no guard at all
    by_file = get_done_entries()
    for rel_path, entries in sorted(by_file.items()):
        abs_path = os.path.join(PROJECT_DIR, rel_path)
        primary_ns = detect_primary_namespace(abs_path)
        for decl_name, line_hint in entries:
            if decl_name in skip_set:
                continue
            last_comp = decl_name.rsplit(".", 1)[-1] if "." in decl_name else decl_name
            if last_comp in skip_set:
                continue
            # Check if any form of the name has a guard
            has_guard = (decl_name in all_active_guards or
                         last_comp in all_active_guards or
                         decl_name in all_commented_guards or
                         last_comp in all_commented_guards)
            if not has_guard:
                name = resolve_decl_name(abs_path, decl_name, line_hint,
                                         primary_ns, skip_set)
                if name and name not in all_active_guards:
                    issues.append(("MISSING", f"No guard for done theorem: {decl_name} "
                                              f"in {rel_path}"))

    # 5. Contagion-db staleness check
    if os.path.isfile(CONTAGION_DB):
        with open(CONTAGION_DB) as f:
            cdb = json.load(f)
        contagion_time = cdb.get("generated", "")
        db = load_sorry_db()
        sorry_time = db.get("generated", "")
        if contagion_time and sorry_time and contagion_time < sorry_time:
            print(f"ERROR: .contagion-db ({contagion_time}) is older than "
                  f".sorry-db ({sorry_time}) — run `make contagion` first")
            sys.exit(1)

    # Print report
    severity_order = {"CRITICAL": 0, "MISSING": 1, "WARNING": 2, "INFO": 3}
    issues.sort(key=lambda x: severity_order.get(x[0], 99))

    counts = {}
    for sev, msg in issues:
        counts[sev] = counts.get(sev, 0) + 1
        print(f"  [{sev}] {msg}")

    print(f"\nAudit summary: {len(all_active_guards)} active guards, "
          f"{len(all_commented_guards)} commented guards, "
          f"{len(skip_set)} in contagion skip set")
    for sev in ["CRITICAL", "MISSING", "WARNING", "INFO"]:
        if sev in counts:
            print(f"  {sev}: {counts[sev]}")

    if not issues:
        print("  All guards consistent.")

    return counts.get("CRITICAL", 0)


# ============================================================
# Check mode
# ============================================================

def check_coverage(skip_set):
    """Report done entries without guards. Returns (total_done, guarded, missing, skipped)."""
    by_file = get_done_entries()
    total = 0
    guarded = 0
    missing = []
    skipped_count = 0
    for rel_path, entries in sorted(by_file.items()):
        abs_path = os.path.join(PROJECT_DIR, rel_path)
        existing = get_existing_guards(abs_path)
        primary_ns = detect_primary_namespace(abs_path)
        for decl_name, line_hint in entries:
            total += 1
            if decl_name in existing:
                guarded += 1
            else:
                name = resolve_decl_name(abs_path, decl_name, line_hint,
                                         primary_ns, skip_set)
                if name is None:
                    skipped_count += 1
                elif name in existing:
                    guarded += 1
                else:
                    missing.append((rel_path, decl_name))
    return total, guarded, missing, skipped_count


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Generate assert_no_sorry guards from .sorry-db"
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Show what would change without modifying files",
    )
    parser.add_argument(
        "--check", action="store_true",
        help="Report missing guards (exit 1 if any)",
    )
    parser.add_argument(
        "--prune", action="store_true",
        help="Remove guards for sorrys that reverted to open; "
             "reactivate guards whose upstream resolved",
    )
    parser.add_argument(
        "--audit", action="store_true",
        help="Cross-reference guards/contagion/sorry-db for anomalies",
    )
    args = parser.parse_args()

    # Load skip set from contagion-db (replaces manual TRANSITIVE_SORRY_SKIP)
    skip_set = load_contagion_skip_set()
    if skip_set:
        print(f"  Contagion skip set: {len(skip_set)} poisoned declarations")

    if args.audit:
        critical = audit()
        sys.exit(1 if critical > 0 else 0)

    if args.prune:
        files_mod, removed, toggled = prune_guards(dry_run=args.dry_run)
        verb = "Would modify" if args.dry_run else "Modified"
        print(f"\n{verb} {files_mod} files: "
              f"{removed} guards removed, {toggled} toggled")
        sys.exit(0)

    if args.check:
        total, guarded, missing, skipped = check_coverage(skip_set)
        guardable = total - skipped
        print(f"Guard coverage: {guarded}/{guardable} guardable declarations guarded "
              f"({skipped} skipped: poisoned or unresolvable)")
        if missing:
            print(f"Missing {len(missing)} guards:")
            for rel_path, name in missing[:20]:
                print(f"  {rel_path}: {name}")
            if len(missing) > 20:
                print(f"  ... and {len(missing) - 20} more")
            sys.exit(1)
        else:
            print("All guardable resolved declarations have assert_no_sorry guards.")
            sys.exit(0)

    # Default mode: cleanup poisoned guards, then insert new ones

    # Step 1: Comment out guards for currently-poisoned declarations
    cleanup_count = cleanup_poisoned_guards(skip_set, dry_run=args.dry_run)
    if cleanup_count:
        print(f"  Commented {cleanup_count} poisoned guards")

    # Step 2: Insert new guards for clean done theorems
    by_file = get_done_entries()
    total_inserted = 0
    total_skipped = 0
    files_modified = 0

    for rel_path, entries in sorted(by_file.items()):
        abs_path = os.path.join(PROJECT_DIR, rel_path)
        if not os.path.isfile(abs_path):
            print(f"  SKIP {rel_path} (file not found)", file=sys.stderr)
            continue
        n, new_names, skipped = insert_guards(abs_path, entries, skip_set,
                                              dry_run=args.dry_run)
        if n > 0:
            files_modified += 1
            total_inserted += n
            verb = "Would insert" if args.dry_run else "Inserted"
            print(f"  {verb} {n} guards in {rel_path}")
            for name in new_names:
                print(f"    + assert_no_sorry {name}")
        if skipped:
            total_skipped += len(skipped)
            for name in skipped:
                print(f"    SKIP {name} (poisoned or unresolvable)")

    verb = "Would insert" if args.dry_run else "Inserted"
    print(f"\n{verb} {total_inserted} guards across {files_modified} files")
    if total_skipped:
        print(f"Skipped {total_skipped} entries (poisoned or unresolvable)")
    if not args.dry_run and total_inserted > 0:
        print("Run `lake build` to verify all guards pass.")


if __name__ == "__main__":
    main()
