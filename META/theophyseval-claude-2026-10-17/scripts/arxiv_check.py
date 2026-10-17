import xml.etree.ElementTree as ET, json, sys, re, unicodedata
ns={'a':'http://www.w3.org/2005/Atom','arxiv':'http://arxiv.org/schemas/atom'}
root=ET.parse(sys.argv[1]).getroot()
refs=json.load(open(sys.argv[2]))
got={}
for e in root.findall('a:entry',ns):
    idurl=e.findtext('a:id',default='',namespaces=ns)
    m=re.search(r'abs/(\d{4}\.\d{4,5})(v\d+)?',idurl)
    if not m:
        print('ENTRY w/o id:', e.findtext('a:title',default='',namespaces=ns)[:80]); continue
    title=' '.join(e.findtext('a:title',default='',namespaces=ns).split())
    authors=[a.findtext('a:name',namespaces=ns) for a in e.findall('a:author',ns)]
    pub=e.findtext('a:published',default='',namespaces=ns)
    cat=e.find('arxiv:primary_category',ns)
    got[m.group(1)]={'title':title,'authors':authors,'published':pub,'primary':cat.get('term') if cat is not None else None}
def norm(s):
    s=unicodedata.normalize('NFKD',s).encode('ascii','ignore').decode().lower()
    return re.sub(r'[^a-z0-9 ]','',s)
out=[]
for r in refs:
    for a in r['arxiv']:
        g=got.get(a)
        if not g:
            out.append({'n':r['n'],'arxiv':a,'status':'NOT_RETURNED'}); continue
        t=norm(g['title']); words=[w for w in norm(r['text']).split() if len(w)>3]
        tw=[w for w in t.split() if len(w)>3]
        overlap=sum(1 for w in tw if w in norm(r['text']))/max(1,len(tw))
        first_author_last=norm(g['authors'][0]).split()[-1] if g['authors'] else ''
        fa_ok=first_author_last in norm(r['text'])
        cat_m=re.search(r'\[([a-z\-\.A-Z]+)\]', r['text'].split('arXiv:'+a)[-1][:30])
        out.append({'n':r['n'],'arxiv':a,'arxiv_title':g['title'],'arxiv_first_author':g['authors'][0] if g['authors'] else None,
                    'n_authors':len(g['authors']),'published':g['published'],'primary':g['primary'],
                    'cited_cat':cat_m.group(1) if cat_m else None,
                    'title_word_overlap':round(overlap,2),'first_author_in_citation':fa_ok})
json.dump({'returned':got,'checks':out},open(sys.argv[3],'w'),indent=1,ensure_ascii=False)
for o in out:
    flag='' if o.get('title_word_overlap',0)>=0.8 and o.get('first_author_in_citation') and (o.get('cited_cat') in (None,o.get('primary'))) else '  <-- CHECK'
    print(o['n'],o['arxiv'],o.get('status',''),o.get('title_word_overlap'),o.get('first_author_in_citation'),o.get('primary'),o.get('cited_cat'),(o.get('published') or '')[:10],flag)
extra=['2012.04671','2605.20339','1605.09677','1607.03908','2609.38318','2405.04949']
for a in extra:
    g=got.get(a); print('EXTRA',a, (g or {}).get('title','NOT_RETURNED')[:90], (g or {}).get('published','')[:10], (g or {}).get('authors',[''])[:3])
