#!/usr/bin/env python3
"""
pantograph-search.py — Tree Search Harness for Proving Sorrys via Pantograph.

Takes a sorry name (from .sorry-db) and attempts to prove it by exploring a
tactic search tree through the Pantograph REPL.  On success, extracts the proof
term; on failure, reports the best partial progress.

Search strategy (in order):
  1. Load the sorry's module, start a goal via `goal.start {"copyFrom": FQN}`
  2. Check .tactic-index.json for similar goal patterns -> try recommended tactics
  3. Run lemma-search.py for Loogle/LeanSearch candidates -> try each as `exact`/`apply`
  4. Try a tactic battery: exact?, apply?, simp, norm_num, ring, omega, aesop, decide
  5. For multi-goal states, try each tactic on each open goal
  6. Track the full search tree: each node = {stateId, parentId, tactic, source, ...}

Usage:
  python3 scripts/pantograph-search.py --name sorry_name
  python3 scripts/pantograph-search.py --name sorry_name --module Module --timeout 120
  python3 scripts/pantograph-search.py --name sorry_name --max-depth 10 --json
  python3 scripts/pantograph-search.py --name sorry_name --dry-run
"""

import argparse
import json
import os
import subprocess
import sys
import time
from collections import deque
from datetime import datetime
from pathlib import Path

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
INVOKE_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "pantograph-invoke.sh")
TACTIC_INDEX_FILE = os.path.join(PROJECT_DIR, ".tactic-index.json")
PROOF_PATTERNS_FILE = os.path.join(PROJECT_DIR, ".proof-patterns.json")
LEMMA_SEARCH_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "lemma-search.py")

# Defaults
DEFAULT_TIMEOUT = 120      # seconds per Pantograph session
DEFAULT_MAX_DEPTH = 8       # max tactic sequence length
DEFAULT_MAX_NODES = 200     # max search tree nodes before giving up
TACTIC_TIMEOUT = 30         # seconds per individual tactic attempt

EMIT_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "emit.sh")
PANTOGRAPH_EMIT_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "pantograph-emit.sh")


# ---------------------------------------------------------------------------
# Live feed emission — show proof search on dashboard
# ---------------------------------------------------------------------------

def emit(event_type: str, target: str, message: str) -> None:
    """Emit an event to the live dashboard feed. Non-blocking, best-effort."""
    script = PANTOGRAPH_EMIT_SCRIPT if os.path.isfile(PANTOGRAPH_EMIT_SCRIPT) else EMIT_SCRIPT
    if not os.path.isfile(script):
        return
    try:
        subprocess.Popen(
            ["bash", script, event_type, target, message[:500]],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            cwd=PROJECT_DIR,
        )
    except Exception:
        pass  # never block the search on emission failures


# ---------------------------------------------------------------------------
# Tactic battery — common finishing tactics, ordered by speed/likelihood
# ---------------------------------------------------------------------------

TACTIC_BATTERY = [
    ("exact?",     "battery"),
    ("apply?",     "battery"),
    ("simp",       "battery"),
    ("norm_num",   "battery"),
    ("ring",       "battery"),
    ("omega",      "battery"),
    ("aesop",      "battery"),
    ("decide",     "battery"),
    ("trivial",    "battery"),
    ("rfl",        "battery"),
    ("contradiction",  "battery"),
    ("linarith",   "battery"),
    ("positivity", "battery"),
    ("field_simp", "battery"),
    ("push_neg",   "battery"),
    ("ext",        "battery"),
    ("funext",     "battery"),
    ("intro _",    "battery"),
    ("constructor", "battery"),
    ("simp only []", "battery"),
]

# Two-step combos: run tactic A then B
TWO_STEP_COMBOS = [
    (["simp", "ring"],           "battery_combo"),
    (["push_neg", "simp"],       "battery_combo"),
    (["ext", "simp"],            "battery_combo"),
    (["constructor", "exact?"],  "battery_combo"),
    (["intro _", "exact?"],      "battery_combo"),
    (["field_simp", "ring"],     "battery_combo"),
]


# ---------------------------------------------------------------------------
# Pantograph communication
# ---------------------------------------------------------------------------

class PantographSession:
    """Manages a persistent Pantograph subprocess for interactive tactic application."""

    def __init__(self, module_name: str, timeout: int = DEFAULT_TIMEOUT):
        self.module_name = module_name
        self.timeout = timeout
        self.proc = None
        self._started = False

    def start(self) -> bool:
        """Start the Pantograph REPL subprocess."""
        try:
            self.proc = subprocess.Popen(
                ["bash", INVOKE_SCRIPT, self.module_name],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                cwd=PROJECT_DIR,
            )
            # Read the "ready." line
            ready_line = self._read_line(timeout=self.timeout)
            if ready_line and "ready." in ready_line:
                self._started = True
                return True
            return False
        except Exception as e:
            print(f"  [pantograph] Failed to start: {e}", file=sys.stderr)
            return False

    def send(self, command: str) -> dict:
        """Send a single JSON command and return the parsed response."""
        if not self._started or self.proc is None:
            return {"error": "not_started", "desc": "Pantograph not started"}

        try:
            self.proc.stdin.write(command + "\n")
            self.proc.stdin.flush()
            line = self._read_line(timeout=TACTIC_TIMEOUT)
            if line is None:
                return {"error": "timeout", "desc": f"No response within {TACTIC_TIMEOUT}s"}
            try:
                return json.loads(line)
            except json.JSONDecodeError:
                return {"error": "parse", "desc": f"Bad JSON: {line[:200]}"}
        except BrokenPipeError:
            self._started = False
            return {"error": "broken_pipe", "desc": "Pantograph process died"}
        except Exception as e:
            return {"error": "exception", "desc": str(e)}

    def _read_line(self, timeout: int = 30) -> str | None:
        """Read a single line from stdout with timeout."""
        import select
        if self.proc is None:
            return None
        try:
            ready, _, _ = select.select([self.proc.stdout], [], [], timeout)
            if ready:
                line = self.proc.stdout.readline()
                return line.strip() if line else None
            return None
        except Exception:
            return None

    def close(self):
        """Terminate the Pantograph process."""
        if self.proc is not None:
            try:
                self.proc.stdin.close()
                self.proc.terminate()
                self.proc.wait(timeout=5)
            except Exception:
                try:
                    self.proc.kill()
                except Exception:
                    pass
            self.proc = None
            self._started = False


def run_pantograph_batch(module_name: str, commands: list[str],
                         timeout: int = DEFAULT_TIMEOUT) -> list[dict]:
    """Run a batch of commands in a single Pantograph session (non-interactive).

    Used for simple sequences like goal.start + goal.print.
    """
    input_text = "\n".join(commands) + "\n"
    try:
        result = subprocess.run(
            ["bash", INVOKE_SCRIPT, module_name],
            input=input_text,
            capture_output=True,
            text=True,
            timeout=timeout,
            cwd=PROJECT_DIR,
        )
    except subprocess.TimeoutExpired:
        return [{"error": "timeout", "desc": f"Timed out after {timeout}s"}]
    except Exception as e:
        return [{"error": "exception", "desc": str(e)}]

    responses = []
    for line in result.stdout.strip().split("\n"):
        line = line.strip()
        if not line or line == "ready.":
            continue
        try:
            responses.append(json.loads(line))
        except json.JSONDecodeError:
            responses.append({"error": "parse", "desc": f"Bad JSON: {line[:200]}"})
    return responses


# ---------------------------------------------------------------------------
# Sorry-DB & tactic index helpers
# ---------------------------------------------------------------------------

def load_sorry_db() -> dict:
    with open(SORRY_DB) as f:
        return json.load(f)


def save_sorry_db(db: dict) -> None:
    with open(SORRY_DB, "w") as f:
        json.dump(db, f, indent=2, ensure_ascii=False)
        f.write("\n")


def file_to_module(file_path: str) -> str:
    return file_path.replace("/", ".").removesuffix(".lean")


def find_sorry(db: dict, name: str) -> dict | None:
    """Find an open sorry by decl_name."""
    for s in db.get("sorrys", []):
        if s["decl_name"] == name and s["status"] == "open":
            return s
    # Also try matching by full name field
    for s in db.get("sorrys", []):
        if s.get("name", "").endswith(name) and s["status"] == "open":
            return s
    return None


def _parse_namespace_at_line(file_path: str, target_line: int) -> str:
    """Parse the enclosing namespace stack at a given line number."""
    if not os.path.isfile(file_path):
        return ""
    ns_stack = []
    with open(file_path) as f:
        for i, line in enumerate(f, 1):
            stripped = line.strip()
            if stripped.startswith("namespace "):
                ns_stack.append(stripped.split()[1])
            elif stripped.startswith("end ") and ns_stack:
                end_ns = stripped.split()[1] if len(stripped.split()) > 1 else ""
                if ns_stack and (not end_ns or ns_stack[-1] == end_ns):
                    ns_stack.pop()
            if i >= target_line:
                break
    return ".".join(ns_stack)


def build_fqn_candidates(sorry: dict) -> list[str]:
    """Build FQN candidates for a sorry, preferring pantograph_fqn if available."""
    candidates = []

    # Prefer the known FQN from pantograph-scan
    fqn = sorry.get("pantograph_fqn", "")
    if fqn:
        candidates.append(fqn)

    decl_name = sorry["decl_name"]

    # Try namespace-aware FQN from source file parsing
    file_path = sorry.get("file", "")
    line = sorry.get("line", 0)
    if file_path and line:
        ns = _parse_namespace_at_line(file_path, line)
        if ns:
            candidate = f"{ns}.{decl_name}"
            if candidate not in candidates:
                candidates.insert(0, candidate)  # highest priority

    module = file_to_module(file_path) if file_path else ""

    # Try module-derived namespaces
    if module:
        # PhysProof.Foo.Bar -> try PhysProof.Foo.Bar.declName, PhysProof.Foo.declName, etc.
        parts = module.split(".")
        for i in range(len(parts), 0, -1):
            ns = ".".join(parts[:i])
            candidate = f"{ns}.{decl_name}"
            if candidate not in candidates:
                candidates.append(candidate)

    # Direct name
    if decl_name not in candidates:
        candidates.append(decl_name)

    return candidates


def load_tactic_index() -> list[dict]:
    """Load .tactic-index.json entries if available."""
    if not os.path.isfile(TACTIC_INDEX_FILE):
        return []
    try:
        with open(TACTIC_INDEX_FILE) as f:
            data = json.load(f)
        return data.get("entries", [])
    except (json.JSONDecodeError, IOError):
        return []


def load_proof_patterns() -> list[dict]:
    """Load .proof-patterns.json if available."""
    if not os.path.isfile(PROOF_PATTERNS_FILE):
        return []
    try:
        with open(PROOF_PATTERNS_FILE) as f:
            data = json.load(f)
        return data.get("patterns", [])
    except (json.JSONDecodeError, IOError):
        return []


def match_tactic_index(goal_state: str, index: list[dict]) -> list[tuple[str, str]]:
    """Match a goal state against the tactic index.

    Returns a list of (tactic_name, source) pairs to try, ordered by relevance.
    """
    if not goal_state or not index:
        return []

    # Extract head type and key constants from goal
    from pantograph_index_helpers import extract_type_head, extract_key_constants
    head = extract_type_head(goal_state)
    constants = set(extract_key_constants(goal_state))

    recommended = []
    for entry in index:
        # Score by: exact head match + constant overlap
        score = 0
        if entry.get("head") == head:
            score += 10
        entry_constants = set(c["name"] for c in entry.get("key_constants", []))
        overlap = constants & entry_constants
        score += len(overlap) * 5

        if score > 0:
            for tactic_info in entry.get("tactics", []):
                tactic = tactic_info["name"]
                if tactic not in ("sorry",):  # skip sorry
                    recommended.append((score, tactic))

    # Deduplicate, sort by score descending
    seen = set()
    result = []
    for score, tactic in sorted(recommended, reverse=True):
        if tactic not in seen:
            seen.add(tactic)
            result.append((tactic, "tactic_index"))

    return result[:10]  # cap at 10


def run_lemma_search(goal_state: str) -> list[tuple[str, str]]:
    """Call lemma-search.py to find candidate lemmas for a goal.

    Returns list of (lemma_name, source) pairs.
    """
    if not os.path.isfile(LEMMA_SEARCH_SCRIPT):
        return []

    try:
        result = subprocess.run(
            [sys.executable, LEMMA_SEARCH_SCRIPT, "--goal", goal_state, "--json"],
            capture_output=True,
            text=True,
            timeout=30,
            cwd=PROJECT_DIR,
        )
        if result.returncode != 0:
            return []
        candidates = json.loads(result.stdout)
        lemmas = []
        for c in candidates:
            name = c.get("name", "")
            source = c.get("source", "external")
            if name:
                lemmas.append((name, source))
        return lemmas
    except (subprocess.TimeoutExpired, json.JSONDecodeError, Exception):
        return []


# ---------------------------------------------------------------------------
# Tactic index helpers (inlined from pantograph-index.py to avoid import issues)
# ---------------------------------------------------------------------------

class pantograph_index_helpers:
    """Minimal reimplementation of key functions from pantograph-index.py."""

    @staticmethod
    def extract_type_head(type_pp: str) -> str:
        s = type_pp.strip()
        if s.startswith("\u2200"):
            return "forall"
        if s.startswith("\u2203"):
            return "exists"
        if " = " in s and not s.startswith("\u2200") and not s.startswith("\u2203"):
            return "eq"
        if " \u2227 " in s:
            return "and"
        if " \u2228 " in s:
            return "or"
        if " \u2194 " in s:
            return "iff"
        if " \u2192 " in s:
            return "arrow"
        if s.startswith("\u00ac"):
            return "not"
        if any(c in s for c in ["\u2264", "\u2265", "<", ">"]):
            return "order"
        if "\u2208" in s:
            return "mem"
        return "other"

    @staticmethod
    def extract_key_constants(type_pp: str) -> list[str]:
        import re
        candidates = re.findall(
            r'\b([A-Z][A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)*)\b', type_pp
        )
        noise = {
            "Type", "Prop", "Sort", "True", "False", "Set", "Fin", "Nat", "Int",
            "Real", "Complex", "Bool", "List", "Option", "Sum", "Prod",
        }
        return [c for c in candidates if c not in noise]

# Monkeypatch for the match function
import types
sys.modules['pantograph_index_helpers'] = pantograph_index_helpers


# ---------------------------------------------------------------------------
# Search tree
# ---------------------------------------------------------------------------

class SearchNode:
    """A node in the tactic search tree."""

    def __init__(self, state_id: int, parent_id: int | None, tactic: str,
                 source: str, goals_before: int, goals_after: int,
                 goal_texts: list[str], success: bool, error: str = ""):
        self.state_id = state_id
        self.parent_id = parent_id
        self.tactic = tactic
        self.source = source
        self.goals_before = goals_before
        self.goals_after = goals_after
        self.goal_texts = goal_texts
        self.success = success
        self.error = error
        self.depth = 0
        self.children: list[int] = []

    def to_dict(self) -> dict:
        d = {
            "stateId": self.state_id,
            "parentId": self.parent_id,
            "tactic": self.tactic,
            "source": self.source,
            "goalsBefore": self.goals_before,
            "goalsAfter": self.goals_after,
            "success": self.success,
            "depth": self.depth,
        }
        if self.goal_texts:
            d["goalTexts"] = self.goal_texts
        if self.error:
            d["error"] = self.error
        if self.children:
            d["children"] = self.children
        return d


class SearchTree:
    """The full tactic search tree."""

    def __init__(self):
        self.nodes: dict[int, SearchNode] = {}
        self.root_state_id: int | None = None
        self.proof_node_id: int | None = None
        self.next_node_id = 0

    def add_node(self, state_id: int, parent_id: int | None, tactic: str,
                 source: str, goals_before: int, goals_after: int,
                 goal_texts: list[str], success: bool, error: str = "") -> SearchNode:
        node = SearchNode(
            state_id=state_id,
            parent_id=parent_id,
            tactic=tactic,
            source=source,
            goals_before=goals_before,
            goals_after=goals_after,
            goal_texts=goal_texts,
            success=success,
            error=error,
        )
        node_id = self.next_node_id
        self.next_node_id += 1
        self.nodes[node_id] = node

        # Compute depth
        if parent_id is not None and parent_id in self.nodes:
            node.depth = self.nodes[parent_id].depth + 1
            self.nodes[parent_id].children.append(node_id)
        else:
            node.depth = 0

        # Check if proof is complete (0 goals remaining)
        if success and goals_after == 0:
            self.proof_node_id = node_id

        return node

    @property
    def is_proved(self) -> bool:
        return self.proof_node_id is not None

    def get_proof_path(self) -> list[SearchNode]:
        """Reconstruct the tactic sequence from root to proof."""
        if self.proof_node_id is None:
            return []
        path = []
        node_id = self.proof_node_id
        while node_id is not None and node_id in self.nodes:
            node = self.nodes[node_id]
            path.append(node)
            node_id = node.parent_id
        path.reverse()
        return path

    def get_best_progress(self) -> SearchNode | None:
        """Find the node with the fewest remaining goals (best partial progress)."""
        best = None
        for node in self.nodes.values():
            if node.success:
                if best is None or node.goals_after < best.goals_after:
                    best = node
        return best

    def to_dict(self) -> dict:
        return {
            "nodeCount": len(self.nodes),
            "rootStateId": self.root_state_id,
            "proofNodeId": self.proof_node_id,
            "isProved": self.is_proved,
            "nodes": {str(k): v.to_dict() for k, v in self.nodes.items()},
        }

    def summary(self) -> dict:
        """Compact summary for reporting."""
        successful = sum(1 for n in self.nodes.values() if n.success)
        failed = len(self.nodes) - successful
        max_depth = max((n.depth for n in self.nodes.values()), default=0)
        sources = {}
        for n in self.nodes.values():
            sources[n.source] = sources.get(n.source, 0) + 1
        return {
            "totalNodes": len(self.nodes),
            "successful": successful,
            "failed": failed,
            "maxDepth": max_depth,
            "sourceBreakdown": sources,
            "isProved": self.is_proved,
        }


# ---------------------------------------------------------------------------
# Core search algorithm
# ---------------------------------------------------------------------------

def gather_tactics(sorry: dict, goal_state: str,
                   use_index: bool = True, use_lemma_search: bool = True,
                   verbose: bool = False, do_emit: bool = False) -> list[tuple[str, str]]:
    """Gather an ordered list of (tactic, source) pairs to try.

    Priority order:
      1. Tactic index matches (from .tactic-index.json)
      2. Lemma search candidates (Loogle + LeanSearch) as exact/apply
      3. Standard tactic battery
    """
    target = sorry.get("decl_name", "?")
    tactics = []
    seen = set()

    def add(tactic: str, source: str):
        if tactic not in seen:
            seen.add(tactic)
            tactics.append((tactic, source))

    # 1. Tactic index recommendations
    if use_index:
        index = load_tactic_index()
        if index:
            matched = match_tactic_index(goal_state, index)
            for tactic, source in matched:
                add(tactic, source)
            if verbose and matched:
                print(f"  [index] {len(matched)} tactic recommendations")
            if do_emit and matched:
                tactic_names = [t for t, _ in matched[:3]]
                emit("tactic_progress", target,
                     f"[tactic_index] {len(matched)} recommendations: {', '.join(tactic_names)}")

    # 2. Lemma search candidates
    if use_lemma_search and goal_state:
        lemmas = run_lemma_search(goal_state)
        if verbose:
            print(f"  [lemma-search] {len(lemmas)} candidates")
        for lemma_name, source in lemmas:
            add(f"exact {lemma_name}", source)
            add(f"apply {lemma_name}", source)
        # Emit per-source discoveries
        if do_emit:
            loogle_hits = [n for n, s in lemmas if s == "loogle"]
            leansearch_hits = [n for n, s in lemmas if s == "leansearch"]
            if loogle_hits:
                emit("loogle_hit", target,
                     f"{len(loogle_hits)} hits: {', '.join(loogle_hits[:3])}")
            if leansearch_hits:
                emit("leansearch_hit", target,
                     f"{len(leansearch_hits)} hits: {', '.join(leansearch_hits[:3])}")

    # 3. Standard tactic battery
    for tactic, source in TACTIC_BATTERY:
        add(tactic, source)

    return tactics


def search(sorry: dict, module_name: str,
           max_depth: int = DEFAULT_MAX_DEPTH,
           max_nodes: int = DEFAULT_MAX_NODES,
           timeout: int = DEFAULT_TIMEOUT,
           use_index: bool = True,
           use_lemma_search: bool = True,
           verbose: bool = False,
           do_emit: bool = False) -> tuple[SearchTree, dict]:
    """Run breadth-first tactic search for a sorry.

    Returns (search_tree, result_dict).
    """
    tree = SearchTree()
    start_time = time.time()

    # Resolve FQN
    fqn_candidates = build_fqn_candidates(sorry)

    # Find working FQN
    fqn = None
    for candidate in fqn_candidates:
        cmds = [f'goal.start {{"copyFrom": "{candidate}"}}']
        responses = run_pantograph_batch(module_name, cmds, timeout=timeout)
        if responses and "stateId" in responses[0]:
            fqn = candidate
            break

    if fqn is None:
        return tree, {
            "status": "error",
            "error": f"Could not resolve FQN (tried: {fqn_candidates[:3]})",
            "elapsed": time.time() - start_time,
        }

    if verbose:
        print(f"  Resolved FQN: {fqn}")

    # Get initial goal state
    init_cmds = [
        f'goal.start {{"copyFrom": "{fqn}"}}',
        f'goal.print {{"stateId": 0, "goals": true}}',
    ]
    init_responses = run_pantograph_batch(module_name, init_cmds, timeout=timeout)

    initial_goals = []
    initial_goal_texts = []
    for r in init_responses:
        if "goals" in r and r["goals"]:
            initial_goals = r["goals"]
            initial_goal_texts = [
                g.get("target", {}).get("pp", "") for g in initial_goals
            ]
            break

    num_initial_goals = len(initial_goals)
    if num_initial_goals == 0:
        return tree, {
            "status": "already_proved",
            "message": "Goal state is empty -- already proved or not a sorry",
            "elapsed": time.time() - start_time,
        }

    goal_state = initial_goal_texts[0] if initial_goal_texts else ""
    target = sorry.get("decl_name", "?")

    # Emit initial goal state to live feed
    if do_emit and goal_state:
        preview = goal_state[:300].replace("\n", " ")
        emit("goal_state", target, f"{num_initial_goals} goal(s): {preview}")

    if verbose:
        print(f"  Initial goals: {num_initial_goals}")
        for i, gt in enumerate(initial_goal_texts):
            preview = gt[:80].replace("\n", " ")
            print(f"    [{i}] {preview}")

    # Create root node
    tree.root_state_id = 0
    root_node = tree.add_node(
        state_id=0,
        parent_id=None,
        tactic="(root)",
        source="init",
        goals_before=0,
        goals_after=num_initial_goals,
        goal_texts=initial_goal_texts,
        success=True,
    )

    # Gather tactics to try
    all_tactics = gather_tactics(
        sorry, goal_state,
        use_index=use_index,
        use_lemma_search=use_lemma_search,
        verbose=verbose,
        do_emit=do_emit,
    )

    if verbose:
        print(f"  Tactics to try: {len(all_tactics)}")

    # BFS frontier: (parent_node_id, pantograph_state_id, goal_id, depth)
    # We need fresh Pantograph sessions for each attempt since state is session-local
    # Strategy: for each frontier state, try all tactics in a batch session

    frontier = deque()
    frontier.append((0, fqn, 0, 0))  # (node_id, fqn_for_replay, goal_id, depth)

    # Track tactic sequences for replay
    node_tactic_paths: dict[int, list[str]] = {0: []}  # node_id -> list of tactics from root

    while frontier and len(tree.nodes) < max_nodes:
        elapsed = time.time() - start_time
        if elapsed > timeout:
            break

        node_id, _, goal_id, depth = frontier.popleft()

        if depth >= max_depth:
            continue

        parent_node = tree.nodes[node_id]
        tactic_path = node_tactic_paths.get(node_id, [])

        # For each candidate tactic, replay from scratch + apply
        for tactic, source in all_tactics:
            if len(tree.nodes) >= max_nodes:
                break
            if time.time() - start_time > timeout:
                break

            # Build the command sequence: start goal, replay previous tactics, apply new tactic
            cmds = [f'goal.start {{"copyFrom": "{fqn}"}}']
            for prev_tactic in tactic_path:
                cmds.append(
                    f'goal.tactic {{"stateId": {len(cmds) - 1}, "goalId": 0, "tactic": {json.dumps(prev_tactic)}}}'
                )
            # Apply the new tactic
            new_state_id = len(cmds) - 1
            cmds.append(
                f'goal.tactic {{"stateId": {new_state_id}, "goalId": {goal_id}, "tactic": {json.dumps(tactic)}}}'
            )

            responses = run_pantograph_batch(module_name, cmds, timeout=TACTIC_TIMEOUT + 5)

            # The last response should be from our tactic application
            if not responses:
                continue

            last_resp = responses[-1]

            # Check for tactic success
            if "goals" in last_resp:
                new_goals = last_resp["goals"]
                new_state_pantograph = last_resp.get("nextStateId", new_state_id + 1)
                goal_texts = [
                    g.get("target", {}).get("pp", "")
                    for g in new_goals
                ]

                child = tree.add_node(
                    state_id=new_state_pantograph,
                    parent_id=node_id,
                    tactic=tactic,
                    source=source,
                    goals_before=parent_node.goals_after,
                    goals_after=len(new_goals),
                    goal_texts=goal_texts,
                    success=True,
                )

                new_path = tactic_path + [tactic]
                child_id = tree.next_node_id - 1
                node_tactic_paths[child_id] = new_path

                if verbose:
                    status = "PROVED!" if len(new_goals) == 0 else f"{len(new_goals)} goals"
                    print(f"    [{source}] {tactic} -> {status}")

                # Emit tactic progress and eureka moments
                if do_emit:
                    goals_before = parent_node.goals_after
                    goals_after = len(new_goals)
                    if goals_after == 0:
                        # PROVED — will be emitted below with full context
                        pass
                    elif goals_after < goals_before:
                        # Progress — goal count reduced
                        goal_preview = goal_texts[0][:80].replace("\n", " ") if goal_texts else ""
                        emit("tactic_progress", target,
                             f"`{tactic}` [{source}] → {goals_after} goal(s): {goal_preview}")
                        # Eureka detection: goal text shrank dramatically
                        if parent_node.goal_texts:
                            before_len = len(parent_node.goal_texts[0])
                            after_len = len(goal_texts[0]) if goal_texts else before_len
                            if before_len > 20 and after_len < before_len * 0.5:
                                emit("eureka", target,
                                     f"Goal collapsed {before_len}→{after_len} chars via `{tactic}` [{source}]")

                if tree.is_proved:
                    # Found a proof!
                    break

                # If progress was made (fewer goals), add to frontier
                if len(new_goals) < parent_node.goals_after:
                    for gid in range(len(new_goals)):
                        frontier.append((child_id, fqn, gid, depth + 1))

                # Even if goal count increased (e.g., constructor), still explore
                # but only if depth allows
                elif len(new_goals) > 0 and depth + 1 < max_depth:
                    frontier.append((child_id, fqn, 0, depth + 1))

            elif "tacticErrors" in last_resp or "error" in last_resp:
                error_msg = ""
                if "tacticErrors" in last_resp:
                    error_msg = "; ".join(last_resp["tacticErrors"][:2])
                elif "error" in last_resp:
                    error_msg = str(last_resp.get("desc", last_resp.get("error", "")))

                tree.add_node(
                    state_id=-1,
                    parent_id=node_id,
                    tactic=tactic,
                    source=source,
                    goals_before=parent_node.goals_after,
                    goals_after=-1,
                    goal_texts=[],
                    success=False,
                    error=error_msg[:200],
                )

        if tree.is_proved:
            break

    elapsed = time.time() - start_time

    # Extract proof term if proved
    proof_term = None
    if tree.is_proved:
        proof_path = tree.get_proof_path()
        proof_tactics = [n.tactic for n in proof_path if n.tactic != "(root)"]

        # Replay and extract proof term
        cmds = [f'goal.start {{"copyFrom": "{fqn}"}}']
        for i, t in enumerate(proof_tactics):
            cmds.append(
                f'goal.tactic {{"stateId": {i}, "goalId": 0, "tactic": {json.dumps(t)}}}'
            )
        cmds.append(
            f'goal.print {{"stateId": {len(proof_tactics)}, "rootExpr": true}}'
        )
        term_responses = run_pantograph_batch(module_name, cmds, timeout=timeout)
        for r in term_responses:
            if "root" in r:
                root = r["root"]
                if isinstance(root, dict):
                    proof_term = root.get("pp", "")
                elif isinstance(root, str):
                    proof_term = root
                break

    # Check for circular proof (exact? finding the sorry'd declaration itself)
    is_circular = False
    if tree.is_proved:
        # Check replay responses for self-referential messages
        if term_responses:
            for r in term_responses:
                msgs = r.get("messages", [])
                for msg in msgs:
                    msg_data = msg.get("data", "") if isinstance(msg, dict) else str(msg)
                    if fqn in msg_data:
                        is_circular = True
                        break
                # Also check the proof term pp for self-reference
                root = r.get("root", "")
                root_pp = root.get("pp", "") if isinstance(root, dict) else str(root)
                if fqn in root_pp:
                    is_circular = True
        # Fallback: check proof term string
        if proof_term and fqn in str(proof_term):
            is_circular = True

    if is_circular:
        proof_term = None

    result = {
        "status": "circular" if is_circular else ("proved" if tree.is_proved else "failed"),
        "fqn": fqn,
        "circular": is_circular,
        "elapsed": round(elapsed, 2),
        "nodesExplored": len(tree.nodes),
        "treeSummary": tree.summary(),
    }

    if tree.is_proved:
        proof_path = tree.get_proof_path()
        result["proofTactics"] = [n.tactic for n in proof_path if n.tactic != "(root)"]
        result["proofSources"] = [n.source for n in proof_path if n.tactic != "(root)"]
        result["proofDepth"] = len(result["proofTactics"])
        if proof_term:
            result["proofTerm"] = proof_term
        # Emit proved with full attribution
        if do_emit:
            tactics_str = " → ".join(result["proofTactics"][:5])
            sources_used = set(result["proofSources"])
            source_str = "+".join(sorted(sources_used))
            dead_ends = tree.summary().get("failed", 0)
            emit("proved", target,
                 f"[pantograph] {elapsed:.0f}s, {len(tree.nodes)} nodes, "
                 f"{dead_ends} dead ends. Via [{source_str}]: {tactics_str}")
    else:
        best = tree.get_best_progress()
        if best and best.goals_after < num_initial_goals:
            result["bestProgress"] = {
                "goalsRemaining": best.goals_after,
                "goalsReduced": num_initial_goals - best.goals_after,
                "tactic": best.tactic,
                "source": best.source,
            }
        # Emit stuck with context
        if do_emit:
            dead_ends = tree.summary().get("failed", 0)
            if best and best.goals_after < num_initial_goals:
                emit("stuck", target,
                     f"[pantograph] {elapsed:.0f}s, {len(tree.nodes)} nodes, "
                     f"{dead_ends} dead ends. Best: {num_initial_goals}→{best.goals_after} goals "
                     f"via `{best.tactic}` [{best.source}]")
            else:
                emit("stuck", target,
                     f"[pantograph] {elapsed:.0f}s, {len(tree.nodes)} nodes, "
                     f"{dead_ends} dead ends. No progress on {num_initial_goals} goal(s)")

    return tree, result


# ---------------------------------------------------------------------------
# Dry run
# ---------------------------------------------------------------------------

def dry_run(sorry: dict, module_name: str, verbose: bool = False):
    """Show what would be tried without actually running Pantograph."""
    fqn_candidates = build_fqn_candidates(sorry)
    goal_state = sorry.get("goal_state", "")

    print(f"\n[DRY RUN] Sorry: {sorry['decl_name']}")
    print(f"  File: {sorry['file']}")
    print(f"  Module: {module_name}")
    print(f"  FQN candidates: {fqn_candidates[:3]}")
    if goal_state:
        print(f"  Goal state: {goal_state[:120]}")
    else:
        print(f"  Goal state: (not yet extracted -- run pantograph-scan.py first)")

    all_tactics = gather_tactics(
        sorry, goal_state,
        use_index=True,
        use_lemma_search=False,  # skip network calls in dry run
        verbose=verbose,
    )

    print(f"\n  Tactics to try ({len(all_tactics)}):")
    for i, (tactic, source) in enumerate(all_tactics):
        print(f"    [{source:15s}] {tactic}")
        if i >= 30:
            print(f"    ... and {len(all_tactics) - 30} more")
            break


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description="Tree search harness for proving sorrys via Pantograph",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python3 scripts/pantograph-search.py --name inst_CompactSimpleLieGroup
  python3 scripts/pantograph-search.py --name hermiteFunction_deriv_L2_sq --timeout 180
  python3 scripts/pantograph-search.py --name myTheorem --max-depth 5 --json
  python3 scripts/pantograph-search.py --name myTheorem --dry-run
""",
    )
    parser.add_argument(
        "--name", required=True,
        help="Sorry decl_name from .sorry-db",
    )
    parser.add_argument(
        "--module", type=str, default=None,
        help="Override Lean module name (default: derived from file path)",
    )
    parser.add_argument(
        "--timeout", type=int, default=DEFAULT_TIMEOUT,
        help=f"Total search timeout in seconds (default: {DEFAULT_TIMEOUT})",
    )
    parser.add_argument(
        "--max-depth", type=int, default=DEFAULT_MAX_DEPTH,
        help=f"Maximum tactic sequence depth (default: {DEFAULT_MAX_DEPTH})",
    )
    parser.add_argument(
        "--max-nodes", type=int, default=DEFAULT_MAX_NODES,
        help=f"Maximum search tree nodes (default: {DEFAULT_MAX_NODES})",
    )
    parser.add_argument(
        "--json", action="store_true",
        help="Output full JSON (search tree + result)",
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Show what would be tried without running Pantograph",
    )
    parser.add_argument(
        "--no-index", action="store_true",
        help="Skip tactic index lookup",
    )
    parser.add_argument(
        "--no-lemma-search", action="store_true",
        help="Skip Loogle/LeanSearch queries",
    )
    parser.add_argument(
        "--verbose", "-v", action="store_true",
        help="Verbose output",
    )
    parser.add_argument(
        "--save-trace", action="store_true",
        help="Save proof trace to .sorry-db entry",
    )
    parser.add_argument(
        "--emit", action="store_true",
        help="Emit events to the live dashboard feed during search",
    )
    args = parser.parse_args()

    # Load sorry-db
    db = load_sorry_db()
    sorry = find_sorry(db, args.name)

    if sorry is None:
        print(f"ERROR: No open sorry named '{args.name}' in .sorry-db", file=sys.stderr)
        # Suggest similar names
        open_names = [s["decl_name"] for s in db.get("sorrys", []) if s["status"] == "open"]
        close_matches = [n for n in open_names if args.name.lower() in n.lower()]
        if close_matches:
            print(f"  Did you mean: {', '.join(close_matches[:5])}?", file=sys.stderr)
        sys.exit(1)

    # Determine module
    module_name = args.module or file_to_module(sorry["file"])

    if args.dry_run:
        dry_run(sorry, module_name, verbose=args.verbose)
        return

    # Verify invoke script (only needed for actual search, not dry-run)
    if not os.path.isfile(INVOKE_SCRIPT):
        print(f"ERROR: {INVOKE_SCRIPT} not found", file=sys.stderr)
        print("The pantograph-invoke.sh wrapper is required.", file=sys.stderr)
        sys.exit(1)

    # Run search
    print(f"Searching for proof: {sorry['decl_name']}")
    print(f"  Module: {module_name}")
    print(f"  Timeout: {args.timeout}s, Max depth: {args.max_depth}, Max nodes: {args.max_nodes}")

    # Emit search start
    if args.emit:
        emit("strategy", sorry["decl_name"],
             f"[pantograph] tree search: depth {args.max_depth}, "
             f"max {args.max_nodes} nodes, {args.timeout}s timeout")

    tree, result = search(
        sorry=sorry,
        module_name=module_name,
        max_depth=args.max_depth,
        max_nodes=args.max_nodes,
        timeout=args.timeout,
        use_index=not args.no_index,
        use_lemma_search=not args.no_lemma_search,
        verbose=args.verbose,
        do_emit=args.emit,
    )

    # Save trace to sorry-db if requested
    if args.save_trace:
        for s in db.get("sorrys", []):
            if s["decl_name"] == sorry["decl_name"] and s["file"] == sorry["file"]:
                s["proof_trace"] = {
                    "timestamp": datetime.now().isoformat(),
                    "result": result["status"],
                    "elapsed": result["elapsed"],
                    "nodes_explored": result["nodesExplored"],
                    "tree_summary": result["treeSummary"],
                }
                if result["status"] == "proved":
                    s["proof_trace"]["proof_tactics"] = result.get("proofTactics", [])
                    s["proof_trace"]["proof_sources"] = result.get("proofSources", [])
                    s["proof_trace"]["proof_term"] = result.get("proofTerm", "")
                elif result.get("bestProgress"):
                    s["proof_trace"]["best_progress"] = result["bestProgress"]

                # Also update top-level fields for calibration
                s["tactics_tried"] = result["nodesExplored"]
                s["dead_ends"] = result["treeSummary"].get("failed", 0)
                s["elapsed"] = int(result["elapsed"])
                break
        save_sorry_db(db)
        print(f"\nSaved proof trace to .sorry-db")

    # Output
    if args.json:
        output = {
            "sorry": {
                "name": sorry["decl_name"],
                "file": sorry["file"],
                "module": module_name,
            },
            "result": result,
            "searchTree": tree.to_dict(),
        }
        print(json.dumps(output, indent=2))
    else:
        # Human-readable output
        print(f"\n{'=' * 60}")
        status = result.get("status", "unknown").upper()
        elapsed = result.get("elapsed", 0)
        nodes = result.get("nodesExplored", 0)
        if "error" in result:
            print(f"  ERROR: {result['error']}")
        print(f"  Result: {status}")
        print(f"  Time: {elapsed:.1f}s")
        print(f"  Nodes explored: {nodes}")

        summary = result.get("treeSummary", {})
        print(f"  Successful tactics: {summary.get('successful', 0)}")
        print(f"  Failed tactics: {summary.get('failed', 0)}")

        if result["status"] == "proved":
            print(f"\n  PROOF FOUND!")
            tactics = result.get("proofTactics", [])
            sources = result.get("proofSources", [])
            print(f"  Depth: {len(tactics)}")
            print(f"  Tactic sequence:")
            for i, (t, s) in enumerate(zip(tactics, sources)):
                print(f"    {i + 1}. {t}  [{s}]")
            if result.get("proofTerm"):
                term = result["proofTerm"]
                if len(term) > 200:
                    term = term[:200] + "..."
                print(f"\n  Proof term: {term}")
        else:
            best = result.get("bestProgress")
            if best:
                print(f"\n  Best progress: {best['goalsReduced']} goals reduced "
                      f"({best['goalsRemaining']} remaining)")
                print(f"  Via: {best['tactic']} [{best['source']}]")
            else:
                print(f"\n  No progress made (all tactics failed)")

        # Source breakdown
        sources = summary.get("sourceBreakdown", {})
        if sources:
            print(f"\n  Source breakdown:")
            for src, count in sorted(sources.items(), key=lambda x: -x[1]):
                print(f"    {src}: {count}")

        print(f"{'=' * 60}")


if __name__ == "__main__":
    main()
