#!/usr/bin/env python3
"""Audit glossary structure, explicit concept coverage, and corpus growth.

--gate fails on malformed entries, broken references, ambiguous automatic
match terms, missing required concepts, and unregistered papers, source domains,
modules and manuals. --require-reviewed also rejects pending or stale reviews.
--corpus additionally inventories prose occurrences (not semantic completeness).
The stable legacy result keys are retained for regime/end-session consumers.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from datetime import date
import hashlib
from html.parser import HTMLParser
import importlib.util
import json
from pathlib import Path
import re
import sys
import unicodedata
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parent.parent
_manual_spec = importlib.util.spec_from_file_location("glossary_manual_contract", ROOT / "scripts/mandatory_docs.py")
_manual_contract = importlib.util.module_from_spec(_manual_spec)
_manual_spec.loader.exec_module(_manual_contract)
ENTRY_PATH = "dashboard/src/data/glossary-entries.json"
MAP_PATH = "dashboard/src/data/glossary-coverage.json"
GLOSSARY_PATH = "dashboard/src/html/glossary.js"
STALENESS_SESSIONS = 60
ACCEPTED_REVIEW_DISPOSITIONS = {
    "source-reviewed", "new-source-reviewed-concept", "source-verified",
    "corrected-source-verified", "source-reviewed-retained",
    "corrected-and-source-reviewed", "inherited-source-review-with-identity-check",
    "source-review-renewed-after-policy-delta",
}
KNOWN_NON_SLUGS = {"anchor"}  # shell.js route-comment placeholder, not a link
H3_ID_RE = re.compile(r'<h3\s+id="([^"]+)"')
UI_REF_RE = re.compile(r'glossary#([a-z0-9][a-z0-9-]*)')
CL_TAG_RE = re.compile(r'<span class="cl-tag">([^<]+)</span>')
SLUG_RE = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*\Z")
LIMITS = (
    "Concept mappings are authored coverage requirements, not a proof that every "
    "idea has a glossary entry. Source inventory discovers additions; occurrence "
    "counts measure lexical mentions only. Scientific accuracy and analogy "
    "fidelity require source review; source-path existence is not that review."
)


def normalize_prose(value: str) -> str:
    value = unicodedata.normalize("NFC", value)
    value = re.sub(r"[‐‑‒–—−]", "-", value)
    return " ".join(re.sub(r"\s*-\s*", "-", value).split())


def normalize_term(value: str) -> str:
    # Keep collision detection aligned with createGlossaryMatcher in the browser.
    return normalize_prose(value).lower()


class EntryHTML(HTMLParser):
    """Extract definitions and links, and reject malformed definition markup."""
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.definitions: list[list[str]] = []
        self.links: list[str] = []
        self.ids: list[str] = []
        self.definition_open = False
        self.errors: list[str] = []
        self.excluded = 0
        self.text: list[str] = []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"):
            self.ids.append(a["id"])
        if tag == "a" and "href" in a:
            self.links.append(a["href"])
        if tag in {"script", "style", "svg"}:
            self.excluded += 1
        if "entry-definition" in a.get("class", "").split():
            if tag != "p":
                self.errors.append("entry-definition must be a paragraph")
            if self.definition_open:
                self.errors.append("nested entry-definition")
            self.definitions.append([])
            self.definition_open = True
        elif tag == "p" and self.definition_open:
            self.errors.append("unclosed entry-definition paragraph")
            self.definition_open = False

    def handle_endtag(self, tag):
        if tag == "p":
            self.definition_open = False
        if tag in {"script", "style", "svg"} and self.excluded:
            self.excluded -= 1

    def handle_data(self, data):
        if not self.excluded:
            self.text.append(data)
            if self.definition_open and self.definitions:
                self.definitions[-1].append(data)

    def close(self):
        super().close()
        if self.definition_open:
            self.errors.append("unclosed entry-definition paragraph")


def parse_html(text: str) -> EntryHTML:
    parser = EntryHTML()
    parser.feed(text)
    parser.close()
    return parser


def glossary_ids(text: str | None = None, root: Path = ROOT) -> set[str]:
    return set(H3_ID_RE.findall(text if text is not None else (root / GLOSSARY_PATH).read_text()))


def latest_changelog_session(text: str | None = None, root: Path = ROOT) -> int | None:
    if text is None:
        text = (root / GLOSSARY_PATH).read_text()
    nums = [int(n) for tag in CL_TAG_RE.findall(text) for n in re.findall(r"\d+", tag)]
    return max(nums) if nums else None


def current_session(root: Path = ROOT) -> int | None:
    nums = [int(m[1]) for p in (root / "JOURNAL").glob("session-*.md")
            if (m := re.fullmatch(r"session-(\d+)\.md", p.name))]
    return max(nums) if nums else None


def ui_anchor_refs(root: Path = ROOT) -> dict[str, list[str]]:
    refs: dict[str, list[str]] = defaultdict(list)
    for path in sorted((root / "dashboard/src").rglob("*.js")):
        if path == root / GLOSSARY_PATH:
            continue
        for slug in sorted(set(UI_REF_RE.findall(path.read_text())) - KNOWN_NON_SLUGS):
            refs[slug].append(path.relative_to(root).as_posix())
    return dict(refs)


def discover(root: Path = ROOT) -> dict[str, list[str]]:
    """Inventory every paper container, source directory/module, and current manual."""
    modules = sorted(p.relative_to(root).as_posix() for p in (root / "PhysProof").rglob("*.lean"))
    domains = sorted({str(Path(p).parent) for p in modules if Path(p).parent != Path("PhysProof")})
    # Include intermediate directories, so a new field cannot hide inside a known parent.
    domains = sorted(set(domains) | {str(parent) for p in modules for parent in Path(p).parents
                                    if parent not in {Path("."), Path("PhysProof")}})
    papers = sorted(p.relative_to(root).as_posix() for p in (root / "Papers").iterdir()
                    if p.is_dir() and not p.name.startswith(".") and p.name not in {"__pycache__", "node_modules"}) if (root / "Papers").exists() else []
    papers += sorted(p.relative_to(root).as_posix() for p in (root / "dashboard/src/assets").glob("*.js")
                     if p.stem.endswith(("-paper", "-essay")))
    # Reuse the reading contract so root-level manuals cannot silently fall
    # outside the glossary audit. Include the supplied root's docs for fixtures
    # and callers auditing another checkout; existence is checked in that root.
    docs = sorted({p for p in _manual_contract.all_docs() if (root / p).is_file()} |
                  {p.relative_to(root).as_posix() for p in (root / "docs").glob("*.md")})
    return {"papers": papers, "domains": domains, "modules": modules, "documents": docs}


def safe_source(root: Path, value: str, *, require_exists: bool = True) -> bool:
    """Validate a contained source locator, optionally requiring current existence."""
    if value.startswith("https://"):
        return bool(urlsplit(value).netloc)
    path = Path(value)
    return (not path.is_absolute() and root.resolve() in (root / path).resolve().parents
            and (not require_exists or (root / path).exists()))


def entry_fingerprint(entry: dict) -> str:
    """Bind a review to the reader-facing wording and automatic match forms.

    Review/editorial metadata and source locators may be appended without
    pretending that the entry's scientific content was reviewed again.
    """
    content = {k: entry.get(k, [] if k == "code_terms" else None)
               for k in ("id", "title", "category", "html", "aliases", "match_terms", "code_terms")}
    return hashlib.sha256(json.dumps(content, ensure_ascii=False, sort_keys=True,
                                     separators=(",", ":")).encode()).hexdigest()


def review_freshness(entry: dict, root: Path = ROOT) -> dict:
    """Check evidence identity, not whether a human's source judgment is sound.

    Version 1 records retain their historical status. Version 2 adds an exact
    entry fingerprint, immutable authored receipt, and inspected local source
    snapshots. HTTPS citations remain dated reviews, not live verification.
    """
    review = entry.get("review")
    result = {"bound": False, "errors": [], "stale": []}
    if isinstance(review, dict):
        secondary = review.get("sources", [])
        for source in [review.get("source")] + (secondary if isinstance(secondary, list) else []):
            if (isinstance(source, str) and not source.startswith("https://")
                    and safe_source(root, source, require_exists=False) and not (root / source).exists()):
                result["stale"].append("source missing: " + source)
    if not isinstance(review, dict) or review.get("schema_version", 1) == 1:
        return result
    if review.get("schema_version") != 2:
        result["errors"].append("unsupported source-review schema version")
        return result
    result["bound"] = True
    fingerprint = review.get("content_sha256")
    if not isinstance(fingerprint, str) or not re.fullmatch(r"[0-9a-f]{64}", fingerprint):
        result["errors"].append("content_sha256 must be a SHA-256 digest")
    elif fingerprint != entry_fingerprint(entry):
        result["stale"].append("entry wording or matching forms changed after review")
    receipt = review.get("receipt")
    authored_sources = {}
    authored_local = {}
    if not isinstance(receipt, dict):
        result["errors"].append("review requires an authored receipt path and sha256")
    else:
        path, digest = receipt.get("path"), receipt.get("sha256")
        if not isinstance(path, str) or path.startswith("https://") or not safe_source(root, path) or not (root / path).is_file():
            result["errors"].append("review receipt must be an existing repository file")
        elif not isinstance(digest, str) or not re.fullmatch(r"[0-9a-f]{64}", digest):
            result["errors"].append("review receipt requires sha256")
        elif hashlib.sha256((root / path).read_bytes()).hexdigest() != digest:
            result["errors"].append("authored review receipt changed")
        else:
            try:
                record = json.loads((root / path).read_text())
                if record.get("id") != entry.get("id") or entry_fingerprint(record.get("entry", {})) != fingerprint:
                    result["errors"].append("authored receipt does not bind the reviewed entry")
                authored_review = record.get("entry", {}).get("review")
                if not isinstance(authored_review, dict) or any(
                    authored_review.get(key) != review.get(key)
                    for key in ("date", "source_revision", "source", "sources", "scope")
                ):
                    result["errors"].append("review metadata differs from authored receipt")
                evidence = record.get("evidence")
                if not isinstance(evidence, dict) or evidence.get("disposition") not in ACCEPTED_REVIEW_DISPOSITIONS or not evidence.get("findings"):
                    result["errors"].append("receipt requires a completed authored source-review disposition and findings")
                sources = evidence.get("sources") if isinstance(evidence, dict) else None
                if not isinstance(sources, list) or not sources:
                    result["errors"].append("receipt requires scoped source evidence")
                    sources = []
                for source in sources:
                    if not isinstance(source, dict):
                        result["errors"].append("invalid authored source evidence")
                        continue
                    source_path = source.get("path_or_url")
                    if (not isinstance(source_path, str) or not safe_source(root, source_path, require_exists=False)
                            or not source.get("lines_or_sections") or not source.get("supports")
                            or not source.get("revision_or_access_date")):
                        result["errors"].append("authored sources require a valid path, locator, support and revision/date")
                        continue
                    # One file can support several separately cited sections.
                    # Their inspected bytes must still agree.
                    if source_path in authored_sources and source.get("sha256_if_local") != authored_sources[source_path].get("sha256_if_local"):
                        result["errors"].append("conflicting authored source hashes: " + source_path)
                    authored_sources[source_path] = source
                    if not source_path.startswith("https://"):
                        source_digest = source.get("sha256_if_local")
                        if not isinstance(source_digest, str) or not re.fullmatch(r"[0-9a-f]{64}", source_digest):
                            result["errors"].append("authored local source requires sha256: " + source_path)
                        else:
                            authored_local[source_path] = source_digest
            except (ValueError, AttributeError, TypeError):
                result["errors"].append("review receipt must contain the entry ID and reviewed entry")
    snapshots = review.get("source_snapshots")
    if not isinstance(snapshots, list):
        result["errors"].append("source_snapshots must list inspected local files")
        snapshots = []
    seen = set()
    for snapshot in snapshots:
        if not isinstance(snapshot, dict):
            result["errors"].append("invalid source snapshot")
            continue
        path, digest = snapshot.get("path"), snapshot.get("sha256")
        if not isinstance(path, str) or path.startswith("https://") or not safe_source(root, path, require_exists=False):
            result["errors"].append("snapshot source must be a repository file path")
        elif path in seen:
            result["errors"].append("duplicate source snapshot: " + path)
        elif not isinstance(digest, str) or not re.fullmatch(r"[0-9a-f]{64}", digest):
            result["errors"].append("snapshot requires sha256: " + path)
        else:
            seen.add(path)
            if authored_local.get(path) != digest:
                result["errors"].append("source snapshot differs from authored evidence: " + path)
            if not (root / path).exists():
                missing = "source missing: " + path
                if missing not in result["stale"]: result["stale"].append(missing)
            elif not (root / path).is_file():
                result["errors"].append("snapshot source must be a regular file: " + path)
            elif hashlib.sha256((root / path).read_bytes()).hexdigest() != digest:
                result["stale"].append("source changed: " + path)
    if seen != set(authored_local):
        result["errors"].append("source snapshots must cover every authored local source")
    secondary = review.get("sources", [])
    if not isinstance(secondary, list):
        secondary = []  # audit_entries separately reports malformed metadata.
    for source in [review.get("source")] + secondary:
        if not isinstance(source, str) or source not in authored_sources:
            result["errors"].append("review source lacks authored evidence: " + str(source))
    return result


def audit_entries(entries: object, root: Path = ROOT) -> dict:
    errors: list[dict] = []
    warnings: list[dict] = []
    def error(code, term, detail):
        errors.append({"code": code, "term": term, "detail": detail})
    if not isinstance(entries, list):
        return {"errors": [{"code": "entries-type", "term": "", "detail": "entries must be an array"}],
                "warnings": [], "reviewed_entries": 0, "unreviewed_entries": [],
                "pending_source_verification": [], "editorial_reviewed_entries": 0, "match_terms": 0, "code_terms": 0,
                "stale_reviews": [], "evidence_bound_reviews": 0, "unbound_source_reviews": []}
    ids = Counter(e.get("id") for e in entries if isinstance(e, dict) and isinstance(e.get("id"), str))
    anchors = set(ids)
    template = root / "dashboard/src/html/glossary-template.html"
    if template.exists():
        anchors.update(parse_html(template.read_text()).ids)
    for e in entries:
        if isinstance(e, dict) and isinstance(e.get("category"), dict) and isinstance(e["category"].get("id"), str):
            anchors.add(e["category"]["id"])  # revealGlossaryEntry handles category hashes.
        if isinstance(e, dict) and isinstance(e.get("html"), str):
            anchors.update(parse_html(e["html"]).ids)
    if template.exists():
        for href in parse_html(template.read_text()).links:
            parsed = urlsplit(href)
            if href.startswith("#") and parsed.fragment not in anchors:
                error("broken-template-reference", "glossary-template", href)
    for id, count in ids.items():
        if count > 1:
            error("duplicate-id", id, f"{count} entries share this ID")
    matches: dict[str, set[str]] = defaultdict(set)
    prose_terms: set[str] = set()
    code_terms: set[str] = set()
    unreviewed = []
    stale_reviews = []
    bound_reviews = 0
    unbound_reviews = []
    editorial_reviewed = 0
    categories: dict[str, str] = {}
    for i, entry in enumerate(entries):
        if not isinstance(entry, dict):
            error("entry-type", str(i), "entry must be an object")
            unreviewed.append(f"row-{i}")
            continue
        id = entry.get("id", f"row-{i}")
        if not isinstance(id, str) or not SLUG_RE.fullmatch(id):
            error("invalid-id", str(id), "expected a nonempty lowercase hyphenated ID")
        for field in ("title", "html"):
            if not isinstance(entry.get(field), str) or not entry[field].strip():
                error("empty-field", str(id), f"{field} must be a nonempty string")
        category = entry.get("category")
        if not isinstance(category, dict) or not all(isinstance(category.get(k), str) and category[k].strip() for k in ("id", "title")):
            error("invalid-category", str(id), "category requires id and title")
        elif category["id"] in categories and categories[category["id"]] != category["title"]:
            error("category-title-drift", str(id), category["id"])
        else:
            categories[category["id"]] = category["title"]
        for field in ("aliases", "match_terms", "code_terms"):
            values = entry.get(field, [] if field == "code_terms" else None)
            if not isinstance(values, list) or any(not isinstance(x, str) or not x.strip() for x in values):
                error("invalid-" + field, str(id), f"{field} must be an array of nonempty strings")
                continue
            if field in ("match_terms", "code_terms"):
                for value in values:
                    normalized = normalize_term(value)
                    if field == "match_terms" and len(normalized) < 3 and not re.fullmatch(r"(?:[A-Z]{2}|\dσ)", value):
                        error("short-match-term", str(id), value)
                    if field == "code_terms" and len(normalized) < 2:
                        error("short-code-term", str(id), value)
                    if re.search(r"[$<>]", value):
                        error("unsupported-match-term", str(id), value)
                    (prose_terms if field == "match_terms" else code_terms).add(normalized)
                    # Inline code enables both vocabularies, so a code-only
                    # label must not ambiguously name another prose entry.
                    matches[normalized].add(str(id))
        if isinstance(entry.get("html"), str):
            markup = parse_html(entry["html"])
            if len(markup.definitions) != 1 or not any("".join(d).strip() for d in markup.definitions):
                error("definition-count", str(id), "expected exactly one nonempty entry-definition paragraph")
            for detail in markup.errors:
                error("definition-markup", str(id), detail)
            for href in markup.links:
                target = urlsplit(href)
                if href.startswith("#") or (not target.netloc and target.path in ("/glossary", "glossary")):
                    if target.fragment and unquote(target.fragment) not in anchors:
                        error("broken-cross-reference", str(id), href)
            if re.search(r"\{\{(?!integrity-checks\}\}|proof-kind-labels\}\})", entry["html"]):
                error("unknown-template-token", str(id), "unrecognized generator placeholder")
        editorial = entry.get("editorial_review")
        if editorial is not None:
            before = len(errors)
            if not isinstance(editorial, dict):
                error("invalid-editorial-review", str(id), "editorial_review must be an object or null")
            else:
                try:
                    date.fromisoformat(editorial.get("date", ""))
                except (ValueError, TypeError):
                    error("invalid-editorial-date", str(id), str(editorial.get("date")))
                if not isinstance(editorial.get("scope"), str) or not editorial["scope"].strip():
                    error("invalid-editorial-scope", str(id), "scope must describe the editorial work")
            editorial_reviewed += len(errors) == before
        references = entry.get("source_references", [])
        if not isinstance(references, list):
            error("invalid-source-references", str(id), "source_references must be an array")
        else:
            for source in references:
                if not isinstance(source, str) or not safe_source(root, source, require_exists=False):
                    error("missing-source-reference", str(id), str(source))
                elif not safe_source(root, source):
                    warnings.append({"code": "stale-source-reference", "term": str(id), "detail": source})
        review = entry.get("review")
        if review is None:
            unreviewed.append(str(id))
        elif not isinstance(review, dict):
            unreviewed.append(str(id))
            error("invalid-review", str(id), "review must be an object or null")
        else:
            before = len(errors)
            try:
                date.fromisoformat(review.get("date", ""))
            except (ValueError, TypeError):
                error("invalid-review-date", str(id), str(review.get("date")))
            if not re.fullmatch(r"[0-9a-f]{7,40}", str(review.get("source_revision", ""))):
                error("invalid-review-revision", str(id), "source_revision must identify a Git revision")
            sources = review.get("sources", [])
            if not isinstance(sources, list):
                error("invalid-review-sources", str(id), "sources must be an array")
                sources = []
            for source in [review.get("source")] + sources:
                if not isinstance(source, str) or not safe_source(root, source, require_exists=False):
                    error("missing-review-source", str(id), str(source))
            freshness = review_freshness(entry, root)
            for detail in freshness["errors"]:
                error("invalid-review-evidence", str(id), detail)
            if freshness["stale"]:
                stale_reviews.append(str(id))
                warnings.append({"code": "stale-source-review", "term": str(id), "detail": "; ".join(freshness["stale"])})
            if len(errors) != before or freshness["stale"]:
                unreviewed.append(str(id))
            elif freshness["bound"]:
                bound_reviews += 1
            else:
                unbound_reviews.append(str(id))
    for term, targets in sorted(matches.items()):
        if len(targets) > 1:
            error("ambiguous-match-term", ", ".join(sorted(targets)), term)
    if unreviewed:
        warnings.append({"code": "pending-source-verification", "detail": f"{len(unreviewed)} entries have no valid source-verification record; editorial review is counted separately"})
    if unbound_reviews:
        warnings.append({"code": "unbound-source-review", "detail": f"{len(unbound_reviews)} legacy reviews lack authored evidence binding; strict completion rejects them"})
    return {"errors": errors, "warnings": warnings, "reviewed_entries": len(entries) - len(unreviewed),
            "unreviewed_entries": unreviewed, "pending_source_verification": unreviewed,
            "editorial_reviewed_entries": editorial_reviewed, "match_terms": len(prose_terms),
            "code_terms": len(code_terms), "stale_reviews": stale_reviews,
            "evidence_bound_reviews": bound_reviews, "unbound_source_reviews": unbound_reviews}


def audit_mapping(mapping: object, ids: set[str], inventory: dict, root: Path = ROOT) -> dict:
    errors, warnings = [], []
    result = {"errors": errors, "warnings": warnings, "new_papers": [], "new_domains": [], "new_modules": [], "new_documents": []}
    if not isinstance(mapping, dict) or mapping.get("schema_version") != 1:
        errors.append({"code": "invalid-coverage-map", "detail": "expected coverage map schema_version 1"})
        return result
    for kind, section in (("papers", "papers"), ("domains", "source_domains"), ("documents", "documents")):
        rows = mapping.get(section, {})
        if not isinstance(rows, dict):
            errors.append({"code": "invalid-coverage-section", "detail": section})
            rows = {}
        for path, record in rows.items():
            if not safe_source(root, path):
                errors.append({"code": "missing-coverage-source", "detail": path})
            terms = record.get("terms") if isinstance(record, dict) else None
            if not isinstance(terms, list) or not terms or any(not isinstance(t, str) for t in terms):
                errors.append({"code": "empty-concept-map", "detail": path})
                continue
            for term in terms:
                if term not in ids:
                    errors.append({"code": "missing-required-concept", "detail": path, "term": term})
            if not isinstance(record.get("scope"), str) or not record["scope"].strip():
                errors.append({"code": "missing-map-scope", "detail": path})
        new = sorted(set(inventory[kind]) - set(rows))
        result["new_" + kind] = new
        for path in new:
            issue = {"code": "unmapped-" + kind.rstrip("s"), "detail": path}
            errors.append(issue)
    old_modules = mapping.get("module_inventory", [])
    if not isinstance(old_modules, list) or any(not isinstance(x, str) for x in old_modules):
        errors.append({"code": "invalid-module-inventory", "detail": "expected an array of source module paths"})
        old_modules = []
    result["new_modules"] = sorted(set(inventory["modules"]) - set(old_modules))
    for path in result["new_modules"]:
        errors.append({"code": "new-module-review", "detail": path})
    result["retired_modules"] = sorted(set(old_modules) - set(inventory["modules"]))
    return result


def term_pattern(terms: list[str]) -> re.Pattern | None:
    """Compile precise terms as a prefix trie, longest first at every branch.

    A flat thousand-term alternation tests every term at each prose boundary.
    The trie keeps a full historical corpus scan practical without changing the
    longest-match rule used to avoid double-counting nested vocabulary.
    """
    if not terms:
        return None
    trie: dict = {}
    for term in terms:
        node = trie
        for char in term:
            node = node.setdefault(char, {})
        node[""] = {}
    def expression(node):
        branches = [re.escape(char) + expression(child) for char, child in sorted(node.items()) if char]
        if "" in node:
            branches.append("")
        return branches[0] if len(branches) == 1 else "(?:" + "|".join(branches) + ")"
    return re.compile(r"(?<!\w)" + expression(trie) + r"(?!\w)", re.I)


def corpus_report(entries: list, root: Path = ROOT) -> dict:
    """Lexical discovery receipt; read-only and never an assertion of universal coverage."""
    paths = set((root / "JOURNAL").rglob("*.md")) | set((root / "docs").rglob("*.md"))
    paths |= set((root / "Papers").rglob("*.md")) | set((root / "Papers").rglob("*.html"))
    paths |= {p for p in root.glob("*.md") if p.name in {"heartbeats.md", "Claude.Nature.md", "GPT-6-Astra.Nature.md", "README.md", "ROADMAP.md"}}
    paths |= {p for p in (root / "dashboard/src/assets").glob("*.js") if p.stem.endswith(("-paper", "-essay"))}
    paths = sorted(p for p in paths if "generated" not in p.parts)
    terms: dict[str, set[str]] = defaultdict(set)
    acronym_spellings: dict[str, set[str]] = defaultdict(set)
    for entry in entries:
        if not isinstance(entry, dict) or not isinstance(entry.get("id"), str) or not isinstance(entry.get("match_terms"), list):
            continue
        for value in entry["match_terms"]:
            if not isinstance(value, str) or not value.strip():
                continue
            terms[normalize_term(value)].add(entry["id"])
            if re.fullmatch(r"[A-Z][A-Z0-9]+", value):
                acronym_spellings[normalize_term(value)].add(value)
    pattern = term_pattern(list(terms))
    counts: Counter = Counter()
    rows = []
    for path in paths:
        data = path.read_bytes()
        text = data.decode("utf-8", errors="replace")
        # Strip script/style/SVG and Markdown code fences; do not classify code identifiers as prose.
        text = re.sub(r"```.*?```|~~~.*?~~~", " ", text, flags=re.S)
        prose = normalize_prose(" ".join(parse_html(text).text))
        mentioned = set()
        if pattern:
            for match in pattern.finditer(prose):
                key = normalize_term(match[0])
                if key in acronym_spellings and match[0] not in acronym_spellings[key]:
                    continue
                for id in terms[key]:
                    counts[id] += 1
                    mentioned.add(id)
        rows.append({"path": path.relative_to(root).as_posix(), "sha256": hashlib.sha256(data).hexdigest(), "mentioned_terms": sorted(mentioned)})
    return {"method": "Unicode-normalized explicit match_terms with case-sensitive uppercase acronyms; code fences and HTML script/style/SVG excluded. Mentions include historical prose and are not definition review.",
            "files": rows, "file_count": len(rows), "term_occurrences": dict(sorted(counts.items())),
            "terms_without_corpus_mention": sorted(e["id"] for e in entries if isinstance(e, dict) and isinstance(e.get("id"), str) and not counts[e["id"]])}


def analyze(root: Path = ROOT, include_corpus: bool = False) -> dict:
    inputs = {p: (root / p).read_bytes() for p in (ENTRY_PATH, MAP_PATH, GLOSSARY_PATH)}
    entries = json.loads(inputs[ENTRY_PATH])
    mapping = json.loads(inputs[MAP_PATH])
    generated_text = inputs[GLOSSARY_PATH].decode("utf-8")
    ids = {e["id"] for e in entries if isinstance(e, dict) and isinstance(e.get("id"), str)} if isinstance(entries, list) else set()
    structural = audit_entries(entries, root)
    inventory = discover(root)
    coverage = audit_mapping(mapping, ids, inventory, root)
    refs = ui_anchor_refs(root)
    generated_ids = glossary_ids(generated_text)
    missing_links = {s: paths for s, paths in sorted(refs.items()) if s not in ids or s not in generated_ids}
    generated_drift = sorted(ids ^ generated_ids)
    last_cl, cur = latest_changelog_session(generated_text), current_session(root)
    behind = cur - last_cl if cur is not None and last_cl is not None else None
    stale = behind is not None and behind > STALENESS_SESSIONS
    result = {
        "glossary_entries": len(ids), "ui_anchor_refs": len(refs), "missing_ui_links": missing_links,
        "new_papers": coverage["new_papers"], "last_changelog_session": last_cl, "current_session": cur,
        "sessions_behind": behind, "changelog_stale": stale,
        "hard_findings": len(missing_links) + len(structural["errors"]) + len(coverage["errors"]) + bool(generated_drift),
        "advisory_findings": len(structural["warnings"]) + len(coverage["warnings"]) + int(stale),
        "structural": structural, "coverage": coverage, "generated_id_drift": generated_drift,
        "inventory": inventory, "limits": LIMITS,
        "input_sha256": {p: hashlib.sha256(raw).hexdigest() for p, raw in inputs.items()},
    }
    if include_corpus and isinstance(entries, list):
        result["corpus"] = corpus_report(entries, root)
    return result


def render_report(a: dict) -> str:
    lines = ["Glossary coverage:", f"  entries: {a['glossary_entries']} | UI anchor refs: {a['ui_anchor_refs']}",
             f"  inventory: {len(a['inventory']['papers'])} paper/essay sources; {len(a['inventory']['domains'])} source domains; {len(a['inventory']['modules'])} Lean modules; {len(a['inventory']['documents'])} current manuals",
             f"  review records: {a['structural']['reviewed_entries']} source; {a['structural']['editorial_reviewed_entries']} editorial; {len(a['structural']['pending_source_verification'])} pending source verification",
             f"  evidence binding: {a['structural']['evidence_bound_reviews']} current; {len(a['structural']['unbound_source_reviews'])} legacy records need binding for strict completion",
             f"  findings: {a['hard_findings']} hard; {a['advisory_findings']} advisory"]
    for slug, paths in a["missing_ui_links"].items():
        lines.append(f"  HARD broken UI glossary link #{slug}: {', '.join(paths)}")
    if a["generated_id_drift"]:
        lines.append("  HARD generated glossary IDs differ: " + ", ".join(a["generated_id_drift"]))
    for layer in ("structural", "coverage"):
        for level in ("errors", "warnings"):
            for issue in a[layer][level]:
                lines.append(f"  {'HARD' if level == 'errors' else 'ADVISORY'} {issue['code']}: {issue.get('term', '')} {issue['detail']}")
    if a["changelog_stale"]:
        lines.append(f"  ADVISORY changelog is {a['sessions_behind']} sessions behind")
    lines.append("  Scope: " + LIMITS)
    return "\n".join(lines)


def render_summary(a: dict) -> str:
    if not a["hard_findings"] and not a["advisory_findings"]:
        return "glossary coverage: clean"
    return f"glossary coverage gap: {a['hard_findings']} hard; {a['advisory_findings']} advisory (source/concept review)"


def self_test() -> int:
    import unittest
    suite = unittest.defaultTestLoader.discover(str(ROOT / "tests"), pattern="test_glossary_coverage.py")
    result = unittest.TextTestRunner(verbosity=1).run(suite)
    return 0 if result.wasSuccessful() and result.testsRun else 2


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--gate", action="store_true")
    parser.add_argument("--summary", action="store_true")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--corpus", action="store_true")
    parser.add_argument("--require-reviewed", action="store_true", help="require a current evidence-bound source review for every entry")
    parser.add_argument("--output", type=Path, help="save the complete JSON receipt")
    args = parser.parse_args(argv[1:])
    if args.self_test:
        return self_test()
    try:
        a = analyze(include_corpus=args.corpus)
    except (OSError, ValueError, TypeError) as exc:
        print(f"glossary coverage gap: cannot audit inputs: {exc}", file=sys.stderr)
        return 1
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(a, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(a, indent=2, ensure_ascii=False) if args.json else render_summary(a) if args.summary else render_report(a))
    return int(((args.gate or args.require_reviewed) and a["hard_findings"] > 0) or
               (args.require_reviewed and bool(a["structural"]["pending_source_verification"] or a["structural"]["unbound_source_reviews"])))


if __name__ == "__main__":
    sys.exit(main(sys.argv))
