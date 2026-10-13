#!/usr/bin/env python3
"""Bounded STOKE-inspired experiment; instruction count is a proxy, not runtime.

Programs have four slots over a tiny total 4-bit ISA. Search sees a growing test
set; the acceptance gate checks all 16 inputs. Nothing executes native code or
changes PhysProof's proof loop. See docs/STOCHASTIC-SUPEROPTIMIZATION.md.
"""

from __future__ import annotations

import argparse
import hashlib
import itertools
import json
import math
from pathlib import Path
import platform
import random

BITS = 4
DOMAIN = tuple(range(1 << BITS))
MASK = (1 << BITS) - 1
OPS = ("nop", "add1", "add2", "xor1", "xor2", "xor3", "shl1", "shr1", "not")
SLOTS = 4
Program = tuple[str, ...]
TARGETS: dict[str, Program] = {
    "increment_twice": ("add1", "add1", "nop", "nop"),
    "cancel_xors": ("xor3", "xor1", "xor3", "nop"),
    "shift_after_increment": ("add1", "shl1", "nop", "nop"),
}


def evaluate(program: Program, value: int) -> int:
    """Total modeled semantics: unsigned four-bit wraparound after each op."""
    if value not in DOMAIN:
        raise ValueError("input outside the declared four-bit domain")
    for op in program:
        if op == "nop":
            pass
        elif op == "add1":
            value += 1
        elif op == "add2":
            value += 2
        elif op == "xor1":
            value ^= 1
        elif op == "xor2":
            value ^= 2
        elif op == "xor3":
            value ^= 3
        elif op == "shl1":
            value <<= 1
        elif op == "shr1":
            value >>= 1
        elif op == "not":
            value = ~value
        else:
            raise ValueError(f"unknown instruction: {op}")
        value &= MASK
    return value


def instruction_count(program: Program) -> int:
    return sum(op != "nop" for op in program)


def counterexample(target: Program, candidate: Program) -> int | None:
    """Return the first disagreement; None certifies this finite model only."""
    return next((x for x in DOMAIN if evaluate(target, x) != evaluate(candidate, x)), None)


def sample_error(target: Program, candidate: Program, samples: list[int]) -> int:
    return sum((evaluate(target, x) ^ evaluate(candidate, x)).bit_count() for x in samples)


def acceptance_probability(current: float, proposed: float, beta: float = 1.0) -> float:
    """Symmetric-proposal Metropolis rule, corrected by the authors' errata.

    Adaptation of the test set changes the energy, so this experiment does not
    claim a stationary distribution or a convergence rate for the whole run.
    """
    if not all(math.isfinite(x) for x in (current, proposed, beta)) or beta < 0:
        raise ValueError("costs must be finite; beta must be finite and nonnegative")
    if beta == 0 or proposed <= current:
        return 1.0
    return math.exp(-beta * (proposed - current))


def propose(program: Program, rng: random.Random) -> Program:
    """Uniform slot replacement is symmetric, including self proposals."""
    result = list(program)
    result[rng.randrange(len(result))] = rng.choice(OPS)
    return tuple(result)


def certified_update(target: Program, incumbent: Program, candidate: Program) -> Program:
    """Hard correctness gate. Sample score is deliberately absent here."""
    if counterexample(target, candidate) is None and instruction_count(candidate) < instruction_count(incumbent):
        return candidate
    return incumbent


def search(target: Program, seed: int, steps: int, mode: str = "stochastic") -> dict:
    """Run two phases or a deliberately trapped correctness-only comparison."""
    if steps < 0 or mode not in ("stochastic", "correct_only"):
        raise ValueError("invalid steps or mode")
    rng = random.Random(seed)
    samples = [0, 1]
    incumbent = target
    current = tuple(rng.choice(OPS) for _ in range(SLOTS)) if mode == "stochastic" else target
    stats = {"proposals": 0, "accepted_moves": 0, "accepted_incorrect_moves": 0,
             "validator_calls": 0, "validator_passes": 0, "sample_false_positives": 0}
    refinements: list[dict] = []
    trajectory = [{"proposal": 0, "cost": instruction_count(incumbent), "program": list(incumbent)}]
    synthesis_found: Program | None = None
    for phase in ("synthesis", "optimization"):
        if phase == "optimization":
            current = synthesis_found if synthesis_found is not None else incumbent
        for _ in range(steps):
            candidate = propose(current, rng)
            stats["proposals"] += 1
            error = sample_error(target, candidate, samples)
            exact = False
            if mode == "correct_only" or error == 0:
                stats["validator_calls"] += 1
                witness = counterexample(target, candidate)
                exact = witness is None
                if exact:
                    stats["validator_passes"] += 1
                    if phase == "synthesis":
                        synthesis_found = candidate
                    # Exact validation above is the hard gate. Reuse its
                    # result instead of performing an uncounted second check.
                    if instruction_count(candidate) < instruction_count(incumbent):
                        incumbent = candidate
                        trajectory.append({"proposal": stats["proposals"],
                                           "cost": instruction_count(incumbent), "program": list(incumbent)})
                elif error == 0:
                    stats["sample_false_positives"] += 1
                    # A zero-error mismatch must be new; retain the witness.
                    assert witness not in samples
                    samples.append(witness)
                    refinements.append({"proposal": stats["proposals"], "input": witness,
                                        "candidate": list(candidate)})
            if mode == "correct_only":
                accept = exact
            else:
                weight = 0.0 if phase == "synthesis" else 0.25
                # Recompute BOTH costs after refinement; never compare scores
                # computed under different testcase sets.
                before = sample_error(target, current, samples) + weight * instruction_count(current)
                after = sample_error(target, candidate, samples) + weight * instruction_count(candidate)
                accept = rng.random() < acceptance_probability(before, after)
            if accept:
                current = candidate
                stats["accepted_moves"] += 1
                # This extra exhaustive check is diagnostics only: it neither
                # influences search nor counts as an algorithmic validator call.
                stats["accepted_incorrect_moves"] += counterexample(target, current) is not None
    assert counterexample(target, incumbent) is None
    assert instruction_count(incumbent) <= instruction_count(target)
    return {"seed": seed, "mode": mode, "steps_per_phase": steps,
            "target": list(target), "target_cost": instruction_count(target),
            "best": list(incumbent), "best_cost": instruction_count(incumbent),
            "exhaustively_valid": True, "synthesis_found": synthesis_found is not None,
            "samples": samples, "refinements": refinements, "trajectory": trajectory, **stats}


def exhaustive_optimum(target: Program) -> dict:
    """Finite optimum and the target's exact correct-only local component."""
    best = target
    correct = set()
    for candidate in itertools.product(OPS, repeat=SLOTS):
        if counterexample(target, candidate) is None:
            correct.add(candidate)
            if instruction_count(candidate) < instruction_count(best):
                best = candidate
    reachable = {target}
    pending = [target]
    while pending:
        current = pending.pop()
        for slot in range(SLOTS):
            for op in OPS:
                neighbor = current[:slot] + (op,) + current[slot + 1:]
                if neighbor in correct and neighbor not in reachable:
                    reachable.add(neighbor)
                    pending.append(neighbor)
    return {"program": list(best), "cost": instruction_count(best),
            "equivalent_program_count": len(correct), "correct_component_size": len(reachable),
            "correct_component_min_cost": min(map(instruction_count, reachable)),
            "space_size": len(OPS) ** SLOTS, "scope": "exactly four slots over the listed nine opcodes"}


def barrier_control() -> dict:
    """Enumerate a complete counterexample to equality-preserving local search.

    For two slots over nop/add1/add2, [add1,add1] has no different equivalent
    one-slot neighbor. [nop,add2] is shorter and equivalent, reached by two
    mutations through the incorrect [nop,add1].
    """
    start = ("add1", "add1")
    goal = ("nop", "add2")
    space = tuple(itertools.product(("nop", "add1", "add2"), repeat=2))
    correct = [p for p in space if counterexample(start, p) is None]
    neighbors = [p for p in correct if sum(a != b for a, b in zip(start, p)) == 1]
    intermediate = ("nop", "add1")
    return {"start": list(start), "goal": list(goal), "intermediate": list(intermediate),
            "equivalent_programs": [list(p) for p in correct],
            "correct_one_slot_neighbors": [list(p) for p in neighbors],
            "goal_equivalent": counterexample(start, goal) is None,
            "intermediate_counterexample": counterexample(start, intermediate),
            "start_cost": instruction_count(start), "goal_cost": instruction_count(goal),
            "enumerated_programs": len(space)}


def report(seeds: list[int], steps: int) -> dict:
    runs = []
    optimum = {}
    for name, target in TARGETS.items():
        optimum[name] = exhaustive_optimum(target)
        for seed in seeds:
            for mode in ("stochastic", "correct_only"):
                runs.append({"benchmark": name, **search(target, seed, steps, mode)})
    return {"schema_version": 1, "kind": "finite_model_experiment",
            "source": "https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf",
            "errata": "https://theory.stanford.edu/~aiken/publications/papers/asplos_13_errata.txt",
            "script_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
            "python_version": platform.python_version(), "bits": BITS, "domain": list(DOMAIN),
            "opcodes": list(OPS), "slots": SLOTS, "seeds": seeds, "steps_per_phase": steps,
            "cost": "non-nop instruction count; no measured latency or energy",
            "diagnostic_note": "accepted_incorrect_moves uses additional exhaustive checks outside the search gate; runtime is not benchmarked",
            "limits": ["toy total ISA, not x86 or Brainfuck", "finite oracle implemented in Python, not a Lean certificate",
                       "no MCMC convergence claim under adaptive tests", "no physics validation or proof-count update",
                       "correct-only comparison starts at the target; stochastic synthesis starts randomly, so initialization and acceptance both differ",
                       "targets deliberately expose disconnected correct regions; this is not a representative optimizer benchmark",
                       "shift_after_increment is already optimal; retaining it is not a discovered improvement"],
            "barrier_control": barrier_control(), "finite_optima": optimum, "runs": runs}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seeds", default="0,1,2,3,4,5,6,7")
    parser.add_argument("--steps", type=int, default=500, help="proposal budget per phase")
    parser.add_argument("--output", type=Path, help="write JSON receipt here; default stdout")
    args = parser.parse_args()
    try:
        seeds = [int(s) for s in args.seeds.split(",")]
        if args.steps < 0:
            raise ValueError
    except ValueError:
        parser.error("seeds must be comma-separated integers and steps must be nonnegative")
    result = json.dumps(report(seeds, args.steps), indent=2) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(result)
    else:
        print(result, end="")


if __name__ == "__main__":
    main()
