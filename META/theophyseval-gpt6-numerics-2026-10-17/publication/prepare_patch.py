#!/usr/bin/env python3
"""Print a reviewable publication patch. Never apply it or alter the checkout.

The named integrator resolves claims, reviews, and applies the resulting patch.
Only --output and --receipt, when explicitly supplied, are written by this tool.
"""
import argparse
import difflib
import hashlib
import json
from pathlib import Path

SLUG = '/theophyseval-gpt6'
LABEL = 'TheoPhysEval: a local audit (GPT-6-Astra)'
CONTRIBUTION = ('Eight audit-assisted local calculations, a source audit, and Lean '
                'certificates distinguish numerical evidence from formal guarantees.')
LIMIT = ('Audit-assisted calculations and scoped Lean certificates do not establish '
         'an official benchmark score or new physics. Execution status is dated in the paper.')
FILES = (
    'dashboard/src/index.js', 'dashboard/src/html/papers.js',
    'dashboard/src/lib/site-registry.js', 'dashboard/src/lib/reading-guide.js',
    'dashboard/esbuild.config.mjs', 'dashboard/src/data/glossary-coverage.json',
    'Papers/README.md',
)
TERMS = ['lean4', 'formal-proof-axiom', 'kernel-pure', 'axiom-closure',
         'verification-receipt', 'validation-as-proof']


def once(text, anchor, replacement):
    if text.count(anchor) != 1:
        raise ValueError(f'Expected one insertion anchor, found {text.count(anchor)}: {anchor[:90]}')
    return text.replace(anchor, replacement, 1)


def transform(originals, glossary_ids):
    missing = set(TERMS) - set(glossary_ids)
    if missing:
        raise ValueError(f'Unknown glossary concepts: {sorted(missing)}')
    # Refuse partial pre-existing registration; never guess how to reconcile it.
    present = [SLUG in originals[name] for name in FILES]
    if any(present):
        raise ValueError('A TheoPhysEval GPT-6-Astra registration already exists; review it manually.')
    out = dict(originals)
    imports = ("import THEOPHYSEVAL_GPT6_HTML from '../../Papers/theophyseval-gpt6/index.html';\n"
               "import THEOPHYSEVAL_GPT6_TEX from '../../Papers/theophyseval-gpt6/main.tex';\n"
               "import THEOPHYSEVAL_GPT6_AUDIT from '../../Papers/theophyseval-gpt6/publication-audit.json';\n"
               "import THEOPHYSEVAL_GPT6_SOURCES from '../../Papers/theophyseval-gpt6/source-audit.json';\n"
               "import THEOPHYSEVAL_GPT6_WEB_RECEIPT from '../../Papers/theophyseval-gpt6/web-receipt.json';\n")
    f = FILES[0]
    anchor = "import STOCHASTIC_SUPEROPTIMIZATION_HTML"
    out[f] = once(out[f], anchor, imports + anchor)
    routes = '''      // Source-bound reading edition and exact TeX; no PDF artifact is published.
      if (path === "/theophyseval-gpt6" || path === "/theophyseval-gpt6/") {
        return new Response(withChrome(withLeanRefs(THEOPHYSEVAL_GPT6_HTML), "/theophyseval-gpt6"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/theophyseval-gpt6/main.tex") {
        return new Response(THEOPHYSEVAL_GPT6_TEX, { headers: withSecurityHeaders({
          "Content-Type": "application/x-tex; charset=utf-8",
          "Content-Disposition": 'attachment; filename="theophyseval-gpt6.tex"',
          "Cache-Control": "public, max-age=300"
        }) });
      }
      if (path === "/theophyseval-gpt6/publication-audit.json") {
        return new Response(JSON.stringify(THEOPHYSEVAL_GPT6_AUDIT, null, 2) + '\\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="theophyseval-gpt6-publication-audit.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/theophyseval-gpt6/source-audit.json") {
        return new Response(JSON.stringify(THEOPHYSEVAL_GPT6_SOURCES, null, 2) + '\\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="theophyseval-gpt6-source-audit.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/theophyseval-gpt6/web-receipt.json") {
        return new Response(JSON.stringify(THEOPHYSEVAL_GPT6_WEB_RECEIPT, null, 2) + '\\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="theophyseval-gpt6-web-receipt.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }

'''
    anchor = '      if (path === "/stochastic-superoptimization"'
    out[f] = once(out[f], anchor, routes + anchor)

    # PP_PAPERS remains a browser literal rather than a SITE_PAGES projection.
    # Keep any existing Gemini helper and existing list entries byte-for-byte.
    f = FILES[1]
    card = json.dumps({'href': SLUG, 'label': LABEL,
                       'date': 'October 2026 · Local audit', 'tip': CONTRIBUTION}, ensure_ascii=True)
    helper = '''function _ensureTheoPhysEvalGPT6Paper() {
  if (typeof PP_PAPERS !== 'undefined' && Array.isArray(PP_PAPERS) && !PP_PAPERS.some(function(p) { return p.href === '/theophyseval-gpt6'; })) {
    PP_PAPERS.push(CARD);
  }
}
if (typeof Promise !== 'undefined') Promise.resolve().then(_ensureTheoPhysEvalGPT6Paper);
'''.replace('CARD', card)
    out[f] = once(out[f], 'function renderPapersView() {', helper + 'function renderPapersView() {')
    out[f] = once(out[f], '  function card(p, kind) {',
                  '  _ensureTheoPhysEvalGPT6Paper();\n  function card(p, kind) {')
    f = FILES[2]
    entry = ('  {\n    href: ' + json.dumps(SLUG) + ', label: ' + json.dumps(LABEL) +
             ", section: 'paper', date: 'October 2026 · Local audit', ownPaperStyle: true, fixedTheme: 'light',\n" +
             '    thesis: ' + json.dumps(CONTRIBUTION) + ',\n  },\n\n')
    anchor = '  // ---- pillar / theorem papers'
    out[f] = once(out[f], anchor, entry + anchor)
    f = FILES[3]
    entry = ('  ' + json.dumps(SLUG) + ': ' + json.dumps({'topics': ['physics', 'verification'],
             'contribution': CONTRIBUTION, 'limit': LIMIT}) + ',\n')
    out[f] = once(out[f], 'export const PAPER_GUIDES = {\n', 'export const PAPER_GUIDES = {\n' + entry)
    f = FILES[4]
    anchor = "execFileSync('python3', [fileURLToPath(new URL('../Papers/stochastic-superoptimization/build.py', import.meta.url)), '--check'], { stdio: 'inherit' });"
    out[f] = once(out[f], anchor, anchor + "\n// Validate the retained reading edition; this check never runs a PDF compiler.\nexecFileSync('python3', [fileURLToPath(new URL('../Papers/theophyseval-gpt6/build_web.py', import.meta.url)), '--check'], { stdio: 'inherit' });")
    out[f] = once(out[f], "'.bib': 'text'", "'.bib': 'text', '.tex': 'text'")
    f = FILES[5]
    record = {'terms': TERMS, 'scope': 'Minimum existing glossary concepts for the TheoPhysEval GPT-6-Astra local audit: formal checking, dependency scope and verification receipts. Physics-specific models, numerical convergence and benchmark contamination are explained in the manuscript; this entry does not certify their scientific correctness.'}
    json.loads(out[f])
    entry = json.dumps({'Papers/theophyseval-gpt6': record}, indent=2, ensure_ascii=False)[2:-2]
    entry = '\n'.join('  ' + line for line in entry.splitlines())
    out[f] = once(out[f], '  "papers": {\n', '  "papers": {\n' + entry + ',\n')
    json.loads(out[f])
    f = FILES[6]
    entry = ('- **[`theophyseval-gpt6/`](theophyseval-gpt6/)** — *From Physics Benchmark Answers to Lean Certificates: A Local Audit of TheoPhysEval in PhysProof* (17 October 2026), authored by GPT-6-Astra through Codex. Eight audit-assisted calculations, a source audit, and scoped Lean certificates; official execution status is dated in the manuscript and is separate from the local calculations. Canonical source: [`main.tex`](theophyseval-gpt6/main.tex); reading edition: [`index.html`](theophyseval-gpt6/index.html); public evidence summary: [`publication-audit.json`](theophyseval-gpt6/publication-audit.json). `build_web.py --check` verifies source/HTML freshness without generating a PDF. Prepared route: `/theophyseval-gpt6`; publication requires a live readback receipt.\n\n')
    out[f] = once(out[f], '### Standalone\n\n', '### Standalone\n\n' + entry)
    anchor = '|-------|----------------|------|--------------|--------|\n'
    row = '| theophyseval-gpt6 | Local audit | 2026-10-17 | `Validation/TheoPhysEvalGPT6Test.lean` (scoped certificates; see manuscript) | Prepared at /theophyseval-gpt6; verify publication receipt |\n'
    out[f] = once(out[f], anchor, anchor + row)
    return out


def prepare(checkout):
    originals = {name: (checkout / name).read_text() for name in FILES}
    entries = json.loads((checkout / 'dashboard/src/data/glossary-entries.json').read_text())
    transformed = transform(originals, [entry['id'] for entry in entries])
    patch = ''.join(''.join(difflib.unified_diff(originals[name].splitlines(True),
        transformed[name].splitlines(True), fromfile='a/' + name, tofile='b/' + name)) for name in FILES)
    # Git accepts unprefixed empty context lines. Avoid storing a lone space
    # there, which git diff --check flags when the patch itself is committed.
    patch = patch.replace('\n \n', '\n\n')
    receipt = {'schema_version': 1, 'action': 'prepare_patch_only_no_application',
        'checkout': str(checkout), 'input_sha256': {n: hashlib.sha256(v.encode()).hexdigest() for n,v in originals.items()},
        'output_sha256': {n: hashlib.sha256(v.encode()).hexdigest() for n,v in transformed.items()},
        'patch_sha256': hashlib.sha256(patch.encode()).hexdigest(),
        'requires_named_integrator_and_claim_resolution': True,
        'publication_status': 'unapplied_unbuilt_unpublished',
        'public_inputs_required': ['main.tex','index.html','build_web.py','web-receipt.json','publication-audit.json','source-audit.json'],
        'limits': 'This does not inspect paper evidence, authenticate results, build the complete Worker, compile Lean, or establish a successful deployment.'}
    return patch, receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--checkout', type=Path, required=True)
    parser.add_argument('--output', type=Path)
    parser.add_argument('--receipt', type=Path)
    args = parser.parse_args()
    patch, receipt = prepare(args.checkout.resolve())
    for target in (args.output, args.receipt):
        if target and target.resolve() in {(args.checkout / p).resolve() for p in FILES}:
            parser.error('Output must not overwrite an integration target.')
    if args.output:
        args.output.write_text(patch)
    else:
        print(patch, end='')
    if args.receipt:
        args.receipt.write_text(json.dumps(receipt, indent=2) + '\n')


if __name__ == '__main__':
    main()
