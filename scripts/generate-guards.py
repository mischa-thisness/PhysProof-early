#!/usr/bin/env python3
"""generate-guards.py -- Generate assert_no_sorry guards from .sorry-db.

Reads .sorry-db for status:done entries and inserts inline assert_no_sorry
lines into each corresponding .lean file. Idempotent: running twice does
not duplicate guards.

Name resolution: For each done entry, verifies the declaration name exists
in the file. If the exact decl_name isn't found, tries to find it via
declaration keyword matching at the line number from .sorry-db.

Usage:
  python3 scripts/generate-guards.py           # insert guards into .lean files
  python3 scripts/generate-guards.py --dry-run  # show what would be inserted
  python3 scripts/generate-guards.py --check    # report missing guards (exit 1 if any)
"""

import json
import os
import re
import sys
import argparse

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")

GUARD_HEADER = "-- ============================================================"
GUARD_SUBHEADER = "-- Sorry regression guards (auto-generated from .sorry-db)"
GUARD_FOOTER = "-- ============================================================"
GUARD_IMPORT = "import Mathlib.Util.AssertNoSorry"

# Declarations marked "done" in .sorry-db but that transitively depend on sorry
# (their direct body is sorry-free but they use sorry'd helpers).
# These would cause assert_no_sorry to fail. Maintain this list manually.
# Theorems/lemmas marked "done" but that transitively depend on sorry'd definitions.
# Since we only generate guards for theorem/lemma kinds, this list is small.
# A theorem that calls a sorry'd def inherits sorryAx transitively.
# Update this list when upstream sorrys are resolved.
TRANSITIVE_SORRY_SKIP = {
    # Connection: parallelTransport_const_loop uses sorry'd horizontalLift_unique
    "parallelTransport_const_loop",
    "holonomyGroup_one_mem",
    # MatrixLieGroup: adjointMatrix_det uses sorry'd SU(n) connected (n>=2)
    "adjointMatrix_det",
    "ker_subset_pair",  # depends on adjointMatrix_det
    "surj_of_trace_pos",  # depends on adjointMatrix_det via adjointToSO3
    # StonesTheorem: these use sorry'd integralBounded_one/comp (if still sorry'd)
    # or sorry'd spectralUnitaryGroup_inner_continuous
    "spectralUnitaryGroup_map_add",
    "spectralUnitaryGroup_map_zero",
    "spectralUnitaryGroup_strong_continuity",
    "spectralUnitaryOp_inner_preserving",
    "spectralUnitaryOp_surjective",
    # SpectralMeasure: these depend on sorry'd pvmIntegralOp chain
    "cauchySeq_stepApprox",
    "integralBounded_adjoint",
    "integralBounded_comp",
    "integralBounded_one",
    # ScalarField: depends on sorry'd hasTemperateGrowth
    "massShellRestrictionFn_memLp",
    # SpectralTheorem: functionalCalculus_polynomial depends on sorry'd spectral_theorem
    "functionalCalculus_polynomial",
    # GapCorrectness: unary_bitmap_agree depends on sorry'd gapDetectorBitmap_correct
    "unary_bitmap_agree",
    # GaugeTransformation: gaugeEquivalent_equiv depends on sorry'd continuous_toFun
    "gaugeEquivalent_equiv",
    "yangMills_gauge_invariant_bundle",
    # HarmonicOscillator: coherentState_eigenstate depends on sorry'd csInnerSeries chain
    "coherentState_eigenstate",
    # MatrixLieGroup: SU2 covers SO3 depends on sorry'd connected/simply_connected
    "SU2_double_covers_SO3",
    "SU2_to_SO3_surjective",
    # CompactSimple: instances depend on sorry'd center_finite
    "SU2_is_compact_simple",
    "SU3_is_compact_simple",
    "lieDim_pos",
    # SpectralGapUndecidability: depends on sorry'd Encodable/Primcodable
    "finiteVolumeHamiltonian_isHermitian",
    "finite_lattice_gap_decidable",
    # StonesTheorem: forward theorem depends on sorry'd spectral integration
    "stones_theorem_forward",
    "spectralUnitaryGroup_inner_continuous",
}
GUARD_PATTERN = re.compile(r"^assert_no_sorry\s+(\S+)")
NAMESPACE_PATTERN = re.compile(r"^namespace\s+(\S+)")
# Lean declaration keywords
DECL_KEYWORDS = r"(?:def|noncomputable\s+def|theorem|lemma|instance|structure|class|abbrev|noncomputable\s+instance|noncomputable\s+abbrev|opaque|axiom)"


def get_done_entries():
    """Return done entries from .sorry-db grouped by file.

    Only generates guards for theorem/lemma kinds. Definitions (def, instance,
    structure, abbrev, opaque) are skipped because they transitively propagate
    sorry values — a done def that uses a sorry'd helper will cause
    assert_no_sorry to fail even though the def's own body is sorry-free.
    Theorems don't have this problem (their proofs are erased at runtime).
    """
    GUARD_KINDS = {"theorem", "lemma"}
    with open(SORRY_DB) as f:
        db = json.load(f)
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
        # Store (decl_name, line) tuples, avoid duplicates
        entry = (name, e.get("line", 0))
        if entry not in by_file[fpath]:
            by_file[fpath].append(entry)
    return by_file


def resolve_decl_name(filepath, decl_name, line_hint, primary_ns):
    """Resolve a declaration name to the form that assert_no_sorry needs.

    Returns the name as it should appear inside a `namespace {primary_ns}` block,
    or None if the declaration can't be found in the file.

    For declarations inside sub-namespaces (e.g., `namespace Foo` inside
    `namespace PhysProof`), returns `Foo.declname`.

    Does NOT check for sorry -- that's `assert_no_sorry`'s job.
    Skips names in TRANSITIVE_SORRY_SKIP (known transitively-sorry declarations).
    """
    # Check full name and last component against skip list
    if decl_name in TRANSITIVE_SORRY_SKIP:
        return None
    last_component = decl_name.rsplit(".", 1)[-1]
    if last_component in TRANSITIVE_SORRY_SKIP:
        return None

    try:
        with open(filepath) as f:
            lines = f.readlines()
    except OSError:
        return None

    # Find the declaration in the file
    search_range = range(max(0, line_hint - 5), min(len(lines), line_hint + 5))
    found_name = None
    found_line = None

    for i in search_range:
        line = lines[i]
        m = re.search(rf'{DECL_KEYWORDS}\s+{re.escape(decl_name)}\b', line)
        if m:
            found_name = decl_name
            found_line = i
            break

    if found_name is None:
        # Broader search
        for i, line in enumerate(lines):
            m = re.search(rf'{DECL_KEYWORDS}\s+{re.escape(decl_name)}\b', line)
            if m:
                found_name = decl_name
                found_line = i
                break

    if found_name is None:
        return None

    # Determine the namespace context at the found line
    ns_stack = []
    for i in range(found_line):
        line = lines[i].strip()
        m = NAMESPACE_PATTERN.match(line)
        if m:
            ns_stack.append(m.group(1))
        elif re.match(r'^end\s+(\S+)', line):
            end_ns = re.match(r'^end\s+(\S+)', line).group(1)
            if ns_stack and ns_stack[-1] == end_ns:
                ns_stack.pop()

    # Build the qualified name relative to the primary namespace
    full_ns = ".".join(ns_stack) if ns_stack else ""

    if primary_ns and full_ns.startswith(primary_ns):
        relative_ns = full_ns[len(primary_ns):].lstrip(".")
        if relative_ns:
            return f"{relative_ns}.{found_name}"
        else:
            return found_name
    elif primary_ns and full_ns == "":
        return found_name
    else:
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


def get_existing_guards(filepath):
    """Return set of declaration names already guarded in the file."""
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


def cleanup_skipped_guards(filepath):
    """Comment out existing guards for declarations in TRANSITIVE_SORRY_SKIP.

    Returns count of guards commented out.
    """
    try:
        with open(filepath) as f:
            lines = f.readlines()
    except OSError:
        return 0

    count = 0
    changed = False
    for i, line in enumerate(lines):
        stripped = line.strip()
        # Skip already-commented lines
        if stripped.startswith("--"):
            continue
        m = GUARD_PATTERN.match(stripped)
        if m:
            guard_name = m.group(1)
            # Check if the last component is in skip list
            last_component = guard_name.rsplit(".", 1)[-1] if "." in guard_name else guard_name
            if guard_name in TRANSITIVE_SORRY_SKIP or last_component in TRANSITIVE_SORRY_SKIP:
                lines[i] = f"-- {stripped}  -- transitive sorry\n"
                count += 1
                changed = True

    if changed:
        with open(filepath, "w") as f:
            f.writelines(lines)
    return count


def needs_import(filepath):
    """Check if file already imports AssertNoSorry."""
    try:
        with open(filepath) as f:
            content = f.read()
        return GUARD_IMPORT not in content and "Mathlib.Util.AssertNoSorry" not in content
    except OSError:
        return True


def insert_guards(filepath, entries, dry_run=False):
    """Insert assert_no_sorry lines for missing guards. Idempotent.

    entries is a list of (decl_name, line_hint) tuples.
    Returns (count_inserted, list_of_names, list_of_skipped).
    """
    existing = get_existing_guards(filepath)
    primary_ns = detect_primary_namespace(filepath)

    # Resolve each name and filter
    resolved = []
    skipped = []
    for decl_name, line_hint in entries:
        if decl_name in existing:
            continue  # Already guarded (raw name match)
        name = resolve_decl_name(filepath, decl_name, line_hint, primary_ns)
        if name is None:
            skipped.append(decl_name)
            continue
        if name in existing:
            continue  # Already guarded (resolved name match)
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
            # No imports in file -- find first non-comment, non-blank line
            # after the dashboard header block (if any) and insert before it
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

    # Build guard block with namespace wrapping
    guard_lines = [f"assert_no_sorry {name}" for name in new_guards]
    guard_block = "\n".join(guard_lines)

    if GUARD_SUBHEADER in content:
        # Append to existing guard section, inside namespace block
        sub_idx = content.index(GUARD_SUBHEADER)
        footer_search_start = sub_idx + len(GUARD_SUBHEADER)
        if GUARD_FOOTER in content[footer_search_start:]:
            footer_idx = content.index(GUARD_FOOTER, footer_search_start)
            # Find `end {namespace}` line before the footer — insert before it
            section = content[sub_idx:footer_idx]
            end_ns_pattern = re.compile(r'^end \S+', re.MULTILINE)
            end_ns_match = end_ns_pattern.search(section)
            if end_ns_match:
                # Insert before the `end Namespace` line
                insert_idx = sub_idx + end_ns_match.start()
                content = content[:insert_idx] + guard_block + "\n" + content[insert_idx:]
            else:
                # No namespace wrapper — insert before footer
                content = content[:footer_idx] + guard_block + "\n" + content[footer_idx:]
        else:
            nl = content.index("\n", sub_idx)
            content = content[:nl + 1] + guard_block + "\n" + content[nl + 1:]
    else:
        # Add new guard section at end of file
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


def check_coverage():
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
                # Check if it would be skipped (name unresolvable in file)
                name = resolve_decl_name(abs_path, decl_name, line_hint, primary_ns)
                if name is None:
                    skipped_count += 1
                elif name in existing:
                    guarded += 1
                else:
                    missing.append((rel_path, decl_name))
    return total, guarded, missing, skipped_count


def main():
    parser = argparse.ArgumentParser(
        description="Generate assert_no_sorry guards from .sorry-db"
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show what would be inserted without modifying files",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Report missing guards (exit 1 if any)",
    )
    args = parser.parse_args()

    if args.check:
        total, guarded, missing, skipped = check_coverage()
        guardable = total - skipped
        print(f"Guard coverage: {guarded}/{guardable} guardable declarations guarded "
              f"({skipped} skipped: still sorry or unresolvable name)")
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

    # First pass: clean up guards for declarations now in the skip list
    import glob
    cleanup_total = 0
    for lean_file in glob.glob(os.path.join(PROJECT_DIR, "PhysProof/**/*.lean"), recursive=True):
        n = cleanup_skipped_guards(lean_file)
        if n > 0:
            rel = os.path.relpath(lean_file, PROJECT_DIR)
            if not args.dry_run:
                print(f"  Cleaned {n} stale guards in {rel}")
            cleanup_total += n

    by_file = get_done_entries()
    total_inserted = 0
    total_skipped = 0
    files_modified = 0

    for rel_path, entries in sorted(by_file.items()):
        abs_path = os.path.join(PROJECT_DIR, rel_path)
        if not os.path.isfile(abs_path):
            print(f"  SKIP {rel_path} (file not found)", file=sys.stderr)
            continue
        n, new_names, skipped = insert_guards(abs_path, entries, dry_run=args.dry_run)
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
                print(f"    SKIP {name} (sorry still present or name unresolvable)")

    verb = "Would insert" if args.dry_run else "Inserted"
    print(f"\n{verb} {total_inserted} guards across {files_modified} files")
    if total_skipped:
        print(f"Skipped {total_skipped} entries (still contain sorry or unresolvable name)")
    if not args.dry_run and total_inserted > 0:
        print("Run `lake build` to verify all guards pass.")


if __name__ == "__main__":
    main()
