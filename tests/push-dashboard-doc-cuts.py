#!/usr/bin/env python3
"""Every tracked document scripts/push-dashboard.sh syncs fits the character
cut the script applies to it, so the dashboard never serves a silently
truncated copy (/api/doc, /api/readme, /api/claude-md).

The paths and cuts are read from the script's payload builder (the PYSCRIPT
heredoc), not repeated here: a `with open(PATH) as f:` whose body slices
`f.read()[:N]`. PATH is a string literal, or a name assigned inside a loop
over a literal list (the reference docs), evaluated for each item. A file git
does not track (the session briefing) is runtime output, not a document, and
is skipped. A cut whose path this test cannot resolve fails it rather than
going unchecked.
"""
import ast
import os
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / 'scripts' / 'push-dashboard.sh'


def payload_builder():
    source = SCRIPT.read_text()
    start = source.index("<<'PYSCRIPT'\n") + len("<<'PYSCRIPT'\n")
    first_line = source[:start].count('\n') + 1
    return ast.parse(source[start:source.index('\nPYSCRIPT', start)]), first_line


def cuts():
    """[(path, cut, script line)] for every `f.read()[:N]` under `with open(...) as f`."""
    tree, offset = payload_builder()
    parents = {child: node for node in ast.walk(tree) for child in ast.iter_child_nodes(node)}
    found = []
    for node in ast.walk(tree):
        if not isinstance(node, ast.With) or len(node.items) != 1:
            continue
        call, alias = node.items[0].context_expr, node.items[0].optional_vars
        if not (isinstance(call, ast.Call) and isinstance(call.func, ast.Name) and call.func.id == 'open'
                and isinstance(alias, ast.Name)):
            continue
        for sub in ast.walk(node):
            if (isinstance(sub, ast.Subscript) and isinstance(sub.slice, ast.Slice)
                    and sub.slice.lower is None and isinstance(sub.slice.upper, ast.Constant)
                    and isinstance(sub.value, ast.Call) and isinstance(sub.value.func, ast.Attribute)
                    and sub.value.func.attr == 'read' and isinstance(sub.value.func.value, ast.Name)
                    and sub.value.func.value.id == alias.id):
                line = offset + sub.lineno - 1
                for path in resolve(call.args[0], node, parents, line):
                    found.append((path, sub.slice.upper.value, line))
    return found


def resolve(arg, at, parents, line):
    if isinstance(arg, ast.Constant) and isinstance(arg.value, str):
        return [arg.value]
    if isinstance(arg, ast.Name):
        loop = at
        while loop in parents and not isinstance(loop, ast.For):
            loop = parents[loop]
        assign = [n for n in ast.walk(loop) if isinstance(n, ast.Assign) and len(n.targets) == 1
                  and isinstance(n.targets[0], ast.Name) and n.targets[0].id == arg.id] if isinstance(loop, ast.For) else []
        if (len(assign) == 1 and isinstance(loop.target, ast.Name) and isinstance(loop.iter, ast.List)
                and all(isinstance(e, ast.Constant) and isinstance(e.value, str) for e in loop.iter.elts)):
            expr = compile(ast.Expression(assign[0].value), str(SCRIPT), 'eval')
            return [eval(expr, {'os': os}, {loop.target.id: e.value}) for e in loop.iter.elts]
    raise AssertionError(f'push-dashboard.sh line {line}: cannot resolve the path of a cut read '
                         f'({ast.unparse(arg)}); teach this test the new form rather than skip it')


def tracked(paths):
    r = subprocess.run(['git', 'ls-files', '-z', '--', *paths], cwd=ROOT, capture_output=True, text=True, check=True)
    return set(filter(None, r.stdout.split('\0')))


class DocCuts(unittest.TestCase):
    def test_every_synced_document_fits_its_cut(self):
        found = cuts()
        # The instrument reaches both forms: a literal path and the reference-doc loop.
        self.assertTrue(any('/' not in p for p, _, _ in found), found)
        self.assertGreater(sum(p.startswith('docs' + os.sep) for p, _, _ in found), 1, found)
        docs = tracked([p for p, _, _ in found])
        over = []
        for path, cut, line in found:
            if path not in docs:
                print(f'  skip {path} (not tracked: runtime output)')
                continue
            size = len((ROOT / path).read_text(encoding='utf-8'))
            print(f'  {path}: {size:,} of {cut:,} characters')
            if size > cut:
                over.append(f'{path} is {size:,} characters, but push-dashboard.sh line {line} syncs only '
                            f'the first {cut:,}: the dashboard serves a truncated copy. Shorten it or raise the cut.')
        if over:
            self.fail('\n' + '\n'.join(over))


if __name__ == '__main__':
    unittest.main(verbosity=1)
