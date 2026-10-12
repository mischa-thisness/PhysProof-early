from pathlib import Path
import json,subprocess,hashlib,re,gzip
root=Path(__file__).resolve().parents[2];meta=Path(__file__).resolve().parent
base='78bee2df6ca54f629b527875bab91db348977615'
manifest=meta/'baseline-tracked-sha256.json'
before=json.loads(manifest.read_text() if manifest.exists() else gzip.decompress((meta/'baseline-tracked-sha256.json.gz').read_bytes()))
owned={'dashboard/src/data/glossary-entries.json','dashboard/src/data/glossary-coverage.json','dashboard/src/html/glossary-template.html','dashboard/src/html/glossary.js','dashboard/src/lib/glossary-index.js','docs/generated/dashboard-glossary.md'}
changed=[]
for p,h in before.items():
 q=root/p
 if not q.is_file() or hashlib.sha256(q.read_bytes()).hexdigest()!=h:changed.append(p)
assert set(changed)<=owned,changed
old=json.loads(subprocess.check_output(['git','show',base+':dashboard/src/data/glossary-entries.json'],cwd=root));new=json.loads((root/'dashboard/src/data/glossary-entries.json').read_text());a={e['id']:e for e in old};b={e['id']:e for e in new}
assert set(b)-set(a)=={'conditional-expectation','heat-bath'} and set(a)<=set(b)
content_changed=[id for id in a if a[id]['html']!=b[id]['html']];assert content_changed==['unitary-operator']
for id in a:assert re.findall(r'<svg\b.*?</svg>',a[id]['html'],re.S)==re.findall(r'<svg\b.*?</svg>',b[id]['html'],re.S),id
review_changed=[id for id in a if a[id]['review']!=b[id]['review']];assert len(review_changed)==17
oldmap=json.loads(subprocess.check_output(['git','show',base+':dashboard/src/data/glossary-coverage.json'],cwd=root));newmap=json.loads((root/'dashboard/src/data/glossary-coverage.json').read_text())
added=set(newmap['module_inventory'])-set(oldmap['module_inventory']);modules=json.loads((meta/'module-review.json').read_text())['modules'];assert added=={m['path'] for m in modules} and len(added)==21
for m in modules:assert hashlib.sha256((root/m['path']).read_bytes()).hexdigest()==m['sha256']
for e in old:assert (root/e['review']['receipt']['path']).is_file() and hashlib.sha256((root/e['review']['receipt']['path']).read_bytes()).hexdigest()==e['review']['receipt']['sha256']
oldtemplate=subprocess.check_output(['git','show',base+':dashboard/src/html/glossary-template.html'],cwd=root).decode();template=(root/'dashboard/src/html/glossary-template.html').read_text();start='<div class="changelog-cards" id="changelog">';suffix=oldtemplate.split(start,1)[1];assert template.endswith(suffix),'historical changelog bytes changed'
result={'result':'PASS','base':base,'tracked_files_examined':len(before),'changed_tracked_paths':changed,'unclaimed_tracked_changes':[],'existing_entry_html_changed_only':content_changed,'existing_review_bindings_changed':review_changed,'added_entries':sorted(set(b)-set(a)),'added_modules':sorted(added),'all_old_receipt_bytes_preserved':True,'all_old_inline_svg_bytes_preserved':True,'side_pictographs_unchanged':True,'historical_changelog_bytes_preserved':True,'atlas_fallback_unchanged':True,'Lean_sources_unchanged':True,'production_generators_checkers_and_build_config_unchanged':True}
(meta/'preservation.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
