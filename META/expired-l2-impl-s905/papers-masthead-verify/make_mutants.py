"""Scratch mutants of the EDITED satellite-chrome.js. Each reverts or breaks one
branch of the change; the worktree file is never touched."""
import os, sys
WT = '/home/mischa/projects/PhysProof/.claude/worktrees/wf_89134ad6-d22-1'
SRC = os.path.join(WT, 'dashboard/src/lib/satellite-chrome.js')
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mutants')
os.makedirs(OUT, exist_ok=True)
src = open(SRC).read()
src = src.replace("from '../styles/theme.js'", "from '%s'" % os.path.join(WT, 'dashboard/src/styles/theme.js'))
src = src.replace("from './site-registry.js'", "from '%s'" % os.path.join(WT, 'dashboard/src/lib/site-registry.js'))

INJECT = "    + (isShortPaper ? PAPER_SHORT_CSS : '')\n"
MEDIA = '@media screen and (max-width: 1023px) and (max-height: 500px) {'
DATE = "  html body .dateline { font-size: 12px; line-height: 1.4; }\n"
DISC = "  html body .disclaimer { font-size: 12px; line-height: 1.4; margin: 8px 0 0; padding: 6px 10px; }\n"

def must(s, old, new, count=1):
    assert s.count(old) == count, (old, s.count(old))
    return s.replace(old, new)

muts = {}
# M1: the block is defined but never injected (the fix deleted).
muts['M1_block_deleted'] = must(src, INJECT, '')
# M2: the plan as ORIGINALLY written -- same rules, NO 'html body' boost,
#     injected alongside PAPER_TOC_CSS (the isPaper branch, old line ~206).
unboosted = src[src.index('const PAPER_SHORT_CSS'):]
unboosted = unboosted[:unboosted.index('</style>`;') + len('</style>`;')]
ub = unboosted.replace('const PAPER_SHORT_CSS', 'const PAPER_SHORT_CSS_UNBOOSTED')
ub = ub.replace('html body {', 'body {').replace('html body ', '')
assert 'html body' not in ub, ub
m2 = must(src, INJECT, '')
m2 = must(m2, 'const PAPER_SHORT_SECTIONS', ub + '\nconst PAPER_SHORT_SECTIONS')
m2 = must(m2, "(isPaper ? PAPER_FONT_FACES + PAPER_DARK_CSS + PAPER_TOC_CSS : '')",
          "(isPaper ? PAPER_FONT_FACES + PAPER_DARK_CSS + PAPER_TOC_CSS + PAPER_SHORT_CSS_UNBOOSTED : '')")
muts['M2_unboosted_at_206'] = m2
# M3: option (A) only -- the option-(B) dateline + disclaimer rules removed.
muts['M3_option_A_only'] = must(must(src, DATE, ''), DISC, '')
# M4: media query removed -- applies at every screen size.
muts['M4_no_viewport_query'] = must(src, MEDIA, '@media screen {')
# M5: width-only query (the height clause dropped) -- portrait phones match.
muts['M5_width_only_query'] = must(src, MEDIA, '@media screen and (max-width: 1023px) {')
# M6: section gate widened to every PAPER_SECTIONS page (essays + stories).
muts['M6_essays_included'] = must(src, 'const isShortPaper = !!PAPER_SHORT_SECTIONS[page.section];',
                                  'const isShortPaper = !!PAPER_SECTIONS[page.section];')
# M7: the disclaimer hidden on short screens (the option nobody offered).
muts['M7_disclaimer_hidden'] = must(src, DISC, '  html body .disclaimer { display: none; }\n')
# M8: the dateline hidden (an option-C-like collapse, hides errata).
muts['M8_dateline_hidden'] = must(src, DATE, '  html body .dateline { display: none; }\n')

# M9: the plan-literal byline selector (.byline) -- reaches p.byline on the two
#     article.paper pages and pushes their inline code under the 11px floor.
muts['M9_plan_literal_byline'] = must(src, 'html body div.byline, html body div.affil { font-size: 13px; }',
                                      'html body .byline, html body .affil { font-size: 13px; }')

for name, body in muts.items():
    p = os.path.join(OUT, name + '.js')
    open(p, 'w').write(body)
    print(p)
