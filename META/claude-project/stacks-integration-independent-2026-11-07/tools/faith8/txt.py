import re,sys,html
t=open(sys.argv[1]).read()
t=re.sub(r'<script.*?</script>','',t,flags=re.S)
t=re.sub(r'<[^>]+>',' ',t); t=html.unescape(t); t=re.sub(r'\s+',' ',t)
i=t.find(sys.argv[2]) if len(sys.argv)>2 else 0
j=t.find('Comments (')
print(t[max(i,0):j if j>0 else i+4000])
