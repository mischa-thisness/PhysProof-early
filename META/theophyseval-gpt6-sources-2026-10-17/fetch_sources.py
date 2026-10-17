#!/usr/bin/env python3
"""Fetch public bibliography sources with immutable hashes; never fetch dataset payloads."""
import concurrent.futures,hashlib,json,pathlib,re,subprocess,datetime,time
import requests
from bs4 import BeautifulSoup
ROOT=pathlib.Path(__file__).resolve().parent
CACHE=pathlib.Path(subprocess.check_output(['git','rev-parse','--git-dir'],text=True).strip())/'theophyseval-sources-cache'
CACHE.mkdir(exist_ok=True)
HEADERS={'User-Agent':'PhysProof-source-audit/1.0 (research verification)'}
def fetch(url, label):
    stamp=datetime.datetime.now(datetime.timezone.utc).isoformat()
    try:
        r=requests.get(url,timeout=35,headers=HEADERS)
        raw=CACHE/(label+'.body');raw.write_bytes(r.content)
        item={'requested_url':url,'resolved_url':r.url,'http_status':r.status_code,'retrieved_utc':stamp,'sha256':hashlib.sha256(r.content).hexdigest(),'bytes':len(r.content),'content_type':r.headers.get('content-type'),'private_cache':str(raw),'ok':r.ok}
        if r.content.startswith(b'%PDF-'):
            dest=CACHE/(label+'.txt');q=subprocess.run(['pdftotext','-layout',str(raw),str(dest)],capture_output=True,text=True);text=dest.read_text(errors='replace') if q.returncode==0 else ''
            item.update(format='pdf',extraction_ok=q.returncode==0,text_sha256=hashlib.sha256(text.encode()).hexdigest(),text_hash_representation='UTF-8 text after Python universal-newline normalization',text_path=str(dest),word_count=len(text.split()))
        elif r.content.startswith(b'\x1f\x8b'):
            item.update(format='gzip', extraction_ok=False,
                        extraction_note='Archive retained; never interpret binary as HTML.')
        elif 'json' in r.headers.get('content-type',''):
            item.update(format='json', extraction_ok=True)
            try:
                json.loads(r.content)
            except (ValueError, UnicodeError):
                item['extraction_ok']=False
        else:
            s=BeautifulSoup(r.text,'html.parser');meta={}
            for m in s.select('meta[name],meta[property]'):
                k=m.get('name') or m.get('property')
                if k.startswith('citation_') or k in ['dc.Title','DC.Title','og:title','og:description']:
                    meta.setdefault(k,[]).append(m.get('content',''))
            item['metadata']=meta
            item['page_title']=s.title.get_text(' ',strip=True) if s.title else ''
            main=s.select_one('article.ltx_document') or s.select_one('main') or s
            for el in main.select('script,style,nav,footer'):el.decompose()
            text=main.get_text('\n',strip=True).replace('\r\n','\n').replace('\r','\n')
            dest=CACHE/(label+'.txt');dest.write_text(text)
            item.update(format='html',text_sha256=hashlib.sha256(text.encode()).hexdigest(),text_hash_representation='UTF-8 text after Python universal-newline normalization',text_path=str(dest),word_count=len(text.split()))
        return item
    except Exception as e:return {'requested_url':url,'retrieved_utc':stamp,'ok':False,'error':type(e).__name__+': '+str(e)}
def run(pair):
    n,ref=pair;out={'number':n,**ref,'retrievals':[]}
    urls=list(dict.fromkeys(ref['urls']))
    if n==37:urls=['https://numerical.recipes/']
    if n==38:
        # Public landing page only; no API, files, solutions or graders.
        urls=['https://huggingface.co/datasets/RameshChandra1/TheoPhysEval']
    arxiv=next((re.search(r'arxiv.org/abs/([^?#]+)',u).group(1) for u in urls if 'arxiv.org/abs/' in u),None)
    primary='https://arxiv.org/abs/'+arxiv if arxiv else urls[0]
    out['retrievals'].append(fetch(primary,f'ref-{n:02d}-metadata'))
    if arxiv:
        version=out['retrievals'][0].get('metadata',{}).get('citation_arxiv_id',[arxiv])[0]
        if 'v' not in version:
            t=pathlib.Path(out['retrievals'][0]['text_path']).read_text() if 'text_path' in out['retrievals'][0] else ''
            vs=re.findall(re.escape(arxiv)+r'v\d+',t);version=vs[-1] if vs else arxiv
        out['arxiv_version_retrieved']=version
        out['retrievals'].append(fetch('https://arxiv.org/html/'+version,f'ref-{n:02d}-fulltext'))
        if not out['retrievals'][-1]['ok']:
            out['retrievals'].append(fetch('https://arxiv.org/pdf/'+version,f'ref-{n:02d}-pdf'))
    elif n==6:
        out['retrievals'].append(fetch(primary.replace('github.com/','raw.githubusercontent.com/').replace('/blob/','/'),f'ref-{n:02d}-pdf'))
    elif primary.startswith('https://doi.org/'):
        doi=primary.removeprefix('https://doi.org/')
        out['retrievals'].append(fetch('https://api.crossref.org/works/'+doi,f'ref-{n:02d}-crossref'))
    (ROOT/'evidence'/f'ref-{n:02d}.json').write_text(json.dumps(out,indent=2))
    print(n,[(x.get('http_status'),x.get('word_count'),x.get('page_title','')[:70]) for x in out['retrievals']],flush=True)
    return out
if __name__=='__main__':
    refs=json.loads((ROOT/'references.json').read_text())
    with concurrent.futures.ThreadPoolExecutor(max_workers=5) as ex:out=list(ex.map(run,enumerate(refs,1)))
    (ROOT/'source-retrieval-ledger.json').write_text(json.dumps(out,indent=2))
