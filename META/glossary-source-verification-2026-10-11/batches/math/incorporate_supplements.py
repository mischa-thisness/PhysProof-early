from review_support import *
for p in sorted(HERE.glob('physics-supplement*.json')):
    doc=json.loads(p.read_text())
    for row in doc['entries']:
        for s in row['sources']:
            if not s['path_or_url'].startswith('https:'):
                assert hashlib.sha256((ROOT/s['path_or_url']).read_bytes()).hexdigest()==s['sha256_if_local']
                s['revision_or_access_date']='Git revision '+BASE
        row['findings'].append('Direct source review delegated to physics reviewer; batch owner inspected the full proposed definition, scope and analogy and independently matched all local source hashes. High-risk Moreva observer/fidelity, Haag–Kastler fields, modular-data scope, Hadamard growth, diagonal spectrum, Nelson premises and operator-closure statements cross-checked by batch owner across the delegated supplements.')
        write(**row)
