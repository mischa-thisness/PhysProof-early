#!/usr/bin/env python3
"""Exercise the reviewed export-replay frontend against deliberately bad fixtures.
Compile comparator/controls as Replay modules in an isolated fixture project first.
"""
import argparse
import subprocess
import tempfile
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--project', required=True, type=Path)
parser.add_argument('--exporter', required=True, type=Path)
parser.add_argument('--replay', required=True, type=Path)
args = parser.parse_args()
primitives = 'Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList'.split()
target = 'FrozenWitnessProbe.witness_ok'
names = [target, 'propext', 'Quot.sound', 'Classical.choice', *primitives]
controls = {
    'Good': None,
    'ChangedWitness': "Const does not match between challenge and target 'FrozenWitnessProbe.witness'",
    'ChangedStatement': 'Challenge and solution theorem statement do not match',
    'Native': 'Illegal axiom detected:',
    'Admitted': "Illegal axiom detected: 'sorryAx'",
}
with tempfile.TemporaryDirectory(prefix='physproof-replay-controls-') as tmp:
    root = Path(tmp)
    for name in controls:
        with (root / name).open('w') as output:
            subprocess.run(['lake', 'env', str(args.exporter.resolve()), 'Replay.' + name,
                            '--', *names], cwd=args.project, stdout=output, check=True)
    for name, message in controls.items():
        result = subprocess.run([str(args.replay.resolve()), str(root / 'Good'),
                                 str(root / name), target], text=True, capture_output=True)
        output = result.stdout + result.stderr
        if message is None:
            assert result.returncode == 0 and 'Lean kernel accepted' in output, output
            print('PASS: valid fixture accepted after kernel replay', flush=True)
        else:
            assert result.returncode != 0 and message in output, output
            print('PASS: ' + name + ' rejected: ' + output.strip().splitlines()[-1], flush=True)
