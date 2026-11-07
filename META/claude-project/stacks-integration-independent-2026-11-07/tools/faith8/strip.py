import sys, re, html
from html.parser import HTMLParser
class P(HTMLParser):
    def __init__(self):
        super().__init__(); self.out=[]; self.skip=0
    def handle_starttag(self, tag, attrs):
        if tag in ('script','style','nav','head'): self.skip+=1
        if tag in ('p','div','li','br','h1','h2','h3','h4'): self.out.append('\n')
    def handle_endtag(self, tag):
        if tag in ('script','style','nav','head'): self.skip-=1
    def handle_data(self, d):
        if self.skip<=0: self.out.append(d)
for f in sys.argv[1:]:
    p=P(); p.feed(open(f,encoding='utf-8').read())
    t=''.join(p.out)
    t=re.sub(r'\n\s*\n+','\n',t)
    print('=====',f); print(t[:6000])
