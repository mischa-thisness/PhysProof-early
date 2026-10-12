#!/usr/bin/env python3
"""Generate standalone/modal HTML, palette index and documentation from one entry source."""
import ast,hashlib,html,importlib.util,json,pathlib,re,sys
from html.parser import HTMLParser
ROOT=pathlib.Path(__file__).resolve().parent.parent
_coverage_spec=importlib.util.spec_from_file_location('glossary_coverage',ROOT/'scripts/check-glossary-coverage.py')
_coverage=importlib.util.module_from_spec(_coverage_spec)
_coverage_spec.loader.exec_module(_coverage)
class Text(HTMLParser):
    def __init__(self):super().__init__();self.parts=[];self.svg_depth=0
    def handle_data(self,data):
        if not self.svg_depth:self.parts.append(data)
    def handle_starttag(self,tag,attrs):
        if tag=='svg':self.svg_depth+=1
        if self.svg_depth:return
        if tag in ('p','div','li','ul','ol','br','details','summary'): self.parts.append(' ')
        elif tag=='sub': self.parts.append('_(')
        elif tag=='sup': self.parts.append('^(')
    def handle_endtag(self,tag):
        if self.svg_depth:
            if tag=='svg':self.svg_depth-=1
            return
        if tag in ('sub','sup'): self.parts.append(')')
        elif tag in ('p','div','li','ul','ol','details','summary'): self.parts.append(' ')
def plain(markup):
    p=Text();p.feed(markup);return ' '.join(''.join(p.parts).split())

class PopupText(Text):
    """Omit explicitly labelled intuition panels, retaining other disclosures.

    A stack keeps nested details intact. Buffering until the closing tag also
    supports authored emphasis inside the summary label.
    """
    def __init__(self):
        super().__init__();self.details=[]
    def handle_starttag(self,tag,attrs):
        if tag=='svg' or self.svg_depth:
            super().handle_starttag(tag,attrs);return
        if tag=='details':
            self.details.append({'parent':self.parts,'summary':[],'in_summary':False})
            self.parts=[]
        elif tag=='summary' and self.details:
            self.details[-1]['in_summary']=True
        super().handle_starttag(tag,attrs)
    def handle_data(self,data):
        if self.svg_depth:return
        if self.details and self.details[-1]['in_summary']:
            self.details[-1]['summary'].append(data)
        super().handle_data(data)
    def handle_endtag(self,tag):
        if self.svg_depth:
            super().handle_endtag(tag);return
        super().handle_endtag(tag)
        if tag=='summary' and self.details:
            self.details[-1]['in_summary']=False
        elif tag=='details' and self.details:
            content=self.parts;frame=self.details.pop();self.parts=frame['parent']
            label=' '.join(''.join(frame['summary']).split()).casefold()
            if label!='intuition and limits':self.parts.extend(content)

def definition_text(markup):
    """Keep the entire definition, including its scope limits, in the popup.

    The search excerpt may be shortened, but truncating a tooltip at 350
    characters previously discarded qualifiers and blended in SVG/analogy text.
    """
    if not re.search(r'<p\b[^>]*class="[^"]*\bentry-definition\b[^"]*"',markup):
        raise ValueError('Glossary entry needs an entry-definition paragraph')
    # Some entries finish their definition in a list or a scope paragraph
    # after the collapsible intuition. Retain those, especially admissions.
    main=re.sub(r'<!--P:[^>]*-->.*?<!--/P-->','',markup,flags=re.S)
    p=PopupText();p.feed(main);p.close()
    return ' '.join(''.join(p.parts).split())

def script_json(value):
    """JSON safe in HTML script elements as well as generated JS modules."""
    return json.dumps(value,ensure_ascii=False).replace('<','\\u003c').replace('>','\\u003e').replace('&','\\u0026').replace('\u2028','\\u2028').replace('\u2029','\\u2029')

def wrap_pictograph(markup):
    """Restore presentation/accessibility around a bare authored leading SVG.

    Normalize generated output only: source-review fingerprints bind the
    authored entry, including its original pictograph bytes.
    """
    leading=re.match(r'\s*(?=<svg(?:\s|/?>))',markup,re.I)
    if not leading:return markup
    class Boundary(HTMLParser):
        def __init__(self):
            super().__init__();self.depth=0;self.end=None
            self.lines=[0]+[m.end() for m in re.finditer('\n',markup)]
        def char_index(self):
            line,column=self.getpos();return self.lines[line-1]+column
        def handle_starttag(self,tag,attrs):
            if tag=='svg' and self.end is None:self.depth+=1
        def handle_endtag(self,tag):
            if tag=='svg' and self.end is None:
                self.depth-=1
                if self.depth==0:self.end=markup.index('>',self.char_index())+1
        def handle_startendtag(self,tag,attrs):
            if tag=='svg' and self.depth==0 and self.end is None:
                self.end=self.char_index()+len(self.get_starttag_text())
    boundary=Boundary();boundary.feed(markup);boundary.close()
    if boundary.end is None:raise ValueError('Leading glossary SVG must be closed')
    start,end=leading.end(),boundary.end
    return markup[:start]+'<div aria-hidden="true" class="plain-svg">'+markup[start:end]+'</div>'+markup[end:]

def write_output(path,content):
    if '--check' in sys.argv:
        if not path.exists() or path.read_text()!=content:
            raise SystemExit('Stale generated glossary file: '+str(path.relative_to(ROOT)))
    else:
        path.write_text(content)
tree=ast.parse((ROOT/'scripts/classify-proof-kind.py').read_text())
counts=next(n.value for n in ast.walk(tree) if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='counts' for t in n.targets) and isinstance(n.value,ast.Dict) and any(isinstance(k,ast.Constant) and k.value=='genuine' for k in n.value.keys))
labels=[k.value.replace('_','-') for k in counts.keys if isinstance(k,ast.Constant)]
labels=labels[:labels.index('stale')]
integrity_match=re.search(r'^INTEGRITY_CHECKS\s*:?=\s*((?:.*\\\n)*.*)$',(ROOT/'Makefile').read_text(),re.M)
assert integrity_match, 'Makefile integrity targets not found'
integrity_count=len(integrity_match.group(1).replace('\\\n',' ').split())
source=(ROOT/'dashboard/src/data/glossary-entries.json').read_text()
entries=json.loads(source)
# Presentation-only heading pictographs, kept outside the reviewed entries so
# their source-review fingerprints do not change (restored 2026-10-12).
side_pictograph_path=ROOT/'dashboard/src/data/glossary-pictographs.json'
side_pictographs=json.loads(side_pictograph_path.read_text())['pictographs'] if side_pictograph_path.exists() else {}
unknown=sorted(set(side_pictographs)-{e['id'] for e in entries})
assert not unknown, 'glossary-pictographs.json names unknown entries: '+', '.join(unknown)
version=hashlib.sha256(source.encode()).hexdigest()[:16]
assert len({e['id'] for e in entries})==len(entries)
categories={e['category']['id']:e['category']['title'] for e in entries}
index=[];articles=[];doc=['# Dashboard glossary','', 'Generated from `dashboard/src/data/glossary-entries.json`. Source reviews and broader editorial inspection have separate scopes; review notes identify the evidence available for each entry.','']
for e in entries:
    body=wrap_pictograph(e['html']).replace('{{integrity-checks}}',str(integrity_count)).replace('{{proof-kind-labels}}',', '.join(labels[:-1])+' and '+labels[-1])
    review=e['review']
    editorial=e.get('editorial_review')
    freshness=_coverage.review_freshness(e)
    if freshness['errors']:
        raise ValueError('Invalid source-review evidence for '+e['id']+': '+'; '.join(freshness['errors']))
    if freshness['stale']:
        meta='Source review needs renewal · '+ '; '.join(freshness['stale'])
    elif review:
        meta='Source reviewed '+review['date']+' at revision '+review['source_revision'][:12]
        if review.get('scope'): meta+=' · '+review['scope']
    elif editorial:
        meta='Editorially reviewed '+editorial['date']+' · independent source verification pending'
    else:
        meta='Legacy entry · wording and analogy fidelity need review'
    title=html.escape(e['title']);id=html.escape(e['id'],quote=True)
    # Keep the authored pictograph visible while intuition prose is collapsed.
    icon=re.search(r'<div\b[^>]*class="plain-svg"[^>]*>.*?(?:</svg\s*>|<svg\b[^>]*/>)</div>',body,re.S|re.I)
    pictograph=icon.group(0) if icon else ''
    display_body=body.replace(pictograph,'',1) if pictograph else body
    if e['id'] in side_pictographs:
        assert not pictograph, e['id']+' has an authored pictograph and a side-map pictograph'
        pictograph='<div aria-hidden="true" class="plain-svg">'+side_pictographs[e['id']]+'</div>'
    # Keep literal h3/PLAIN markers for existing coverage and Atlas generators.
    articles.append('<article class="glossary-entry" data-entry="'+id+'"><div class="glossary-entry-heading">'+pictograph+'<h3 id="'+id+'">'+title+' <a class="anchor" href="#'+id+'">¶</a></h3><button class="copy-link" data-copy="'+id+'">Copy link</button></div>'+display_body+'<p class="entry-meta">'+html.escape(meta)+'</p></article>')
    definition=definition_text(body)
    index.append({'id':e['id'],'title':e['title'],'category':e['category']['id'],'aliases':e['aliases'],'definition':definition[:350],
                  'popup_definition':definition,'match_terms':e.get('match_terms',[e['title']]),'code_terms':e.get('code_terms',[])})
    doc.extend(['## '+e['title']+' {#'+e['id']+'}', '',body, '',meta,''])
nav='<aside class="glossary-categories" aria-label="Glossary categories"><button data-category="">All terms</button>'+''.join('<button data-category="'+html.escape(k)+'">'+html.escape(v)+'</button>' for k,v in categories.items())+'</aside>'
select='<select id="glossary-category" aria-label="Category"><option value="">All categories</option>'+''.join('<option value="'+html.escape(k)+'">'+html.escape(v)+'</option>' for k,v in categories.items())+'</select>'
body='<div class="glossary-top"><a href="/">← Dashboard</a><h1>Dashboard glossary</h1><p>Definitions, examples and their limits.</p><a href="#changelog-heading">Changelog ↓</a></div><div class="search-box"><input id="glossary-search" aria-label="Search glossary terms" type="search" placeholder="Find a term or idea…" autocomplete="off"><span id="glossary-search-count" class="search-count" role="status"></span><button id="glossary-search-clear">Clear</button><button id="glossary-back-results" hidden>Back to results</button>'+select+'</div><p id="glossary-search-empty" hidden>No matching terms. Try another word or clear the filters.</p><div class="glossary-layout">'+nav+'<main id="glossary-entries">'+''.join(articles)+'</main></div>'
body+='<script type="application/json" id="glossary-index-data">'+script_json(index)+'</script>'
runtime=(ROOT/'dashboard/src/html/glossary-runtime.js').read_text().replace('{{GLOSSARY_VERSION}}',version)
template=(ROOT/'dashboard/src/html/glossary-template.html').read_text()
output=template.replace('</head>','<style>'+(ROOT/'dashboard/src/styles/glossary-refresh.css').read_text()+'</style></head>').replace('{{GLOSSARY_BODY}}',body).replace('{{GLOSSARY_RUNTIME}}',runtime)
escaped=output.replace('\\','\\\\').replace('`','\\`').replace('${','\\${').replace('</script>','<\\/script>')
write_output(ROOT/'dashboard/src/html/glossary.js','// GENERATED by scripts/build-glossary.py. Edit data/glossary-entries.json or glossary-template.html.\nexport const GLOSSARY_HTML = `'+escaped+'`;\n')
popups=[{k:e[k] for k in ('id','title','match_terms','code_terms','popup_definition')} for e in index]
write_output(ROOT/'dashboard/src/lib/glossary-index.js','// GENERATED by scripts/build-glossary.py\nexport const GLOSSARY_INDEX = '+script_json(index)+';\nexport const GLOSSARY_POPUPS = '+script_json(popups)+';\n')
write_output(ROOT/'docs/generated/dashboard-glossary.md','\n'.join(doc).rstrip()+'\n')
print('Glossary:',len(entries),'shared entries;',len(labels),'classifier categories; HTML, palette and documentation', 'verified' if '--check' in sys.argv else 'generated')
