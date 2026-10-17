import sys,json,pathlib,concurrent.futures
sys.path.insert(0,str(pathlib.Path(__file__).parent));from fetch_sources import ROOT,fetch
extra=json.loads((ROOT/'embedded-source-urls.json').read_text())
urls={
 '04-web':'https://openai.com/index/sharing-ai-progress-in-mathematics/',
 '12-aip':'https://pubs.aip.org/ajp/article/72/9/1147/1043880/Resource-Letter-RPS-1-Research-in-problem-solving',
 '13-pdf':'https://link.aps.org/pdf/10.1103/PhysRevSTPER.10.020119',
 '14-pdf':'https://www.actaphys.uj.edu.pl/S/17/7-A5/pdf',
 '15-pmc':'https://pmc.ncbi.nlm.nih.gov/articles/PMC6339048/',
 '17-declaration':'https://leidendeclaration.ai/',
 '21-pdf':'https://aclanthology.org/2024.acl-long.211.pdf',
 '23-pdf':'https://proceedings.mlr.press/v267/xu25ai/xu25ai.pdf',
 '25-arxiv':'https://arxiv.org/html/2407.13168v2',
 '30-github':'https://github.com/harbor-framework/terminal-bench-science',
 '37-books':'https://numerical.recipes/oldverswitcher.html',
 '39-docs':'https://harborframework.com/docs',
 '42-web':'https://openai.com/index/codex-now-generally-available/',
 '56-v1':'https://arxiv.org/abs/2502.18864v1',
 '57-nature':'https://www.nature.com/articles/s41586-026-10265-5',
 '60-aip':'https://pubs.aip.org/physicstoday/article/42/4/9/405507/What-s-wrong-with-this-pillow'
}
for i,u in enumerate(extra,1):
 urls[f'E{i:02d}']=u
 if 'doi.org/' in u:urls[f'E{i:02d}-crossref']='https://api.crossref.org/works/'+u.split('doi.org/')[1]
def run(pair):
 key,u=pair;r=fetch(u,'supp-'+key);(ROOT/'evidence'/('supp-'+key+'.json')).write_text(json.dumps(r,indent=2));print(key,r.get('http_status'),r.get('word_count'),r.get('page_title','')[:100],flush=True)
with concurrent.futures.ThreadPoolExecutor(max_workers=5) as ex:list(ex.map(run,urls.items()))
