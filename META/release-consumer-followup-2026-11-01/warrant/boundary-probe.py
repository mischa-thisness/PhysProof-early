import importlib.util,json,tempfile
from pathlib import Path
from unittest.mock import patch
spec=importlib.util.spec_from_file_location("warrant", "scripts/detect-warrant-empty.py")
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
rows=[]
c={"lean_max_mtime":100,"impure":{}}
with tempfile.TemporaryDirectory() as t:
 p=Path(t)/".axiom-closure-pure.json"
 for value in [[],None,"scalar",{"lean_max_mtime":100,"pure_names":["Fixture.good"]}]:
  p.write_text(json.dumps(value))
  with patch.object(m,"PURE_PATH",p),patch.object(m,"_census_module",return_value=None):
   try:
    names,note,status=m._load_pure_names(c)
    report=m.analyze({"axioms":[]},c,None,tree_mtime=100,strict_status=status)
    rows.append({"input":value,"error":None,"names":names,"status":status,"census_fresh":report["census_fresh"],"census_status":report["census_status"]})
   except Exception as e: rows.append({"input":value,"error":type(e).__name__+": "+str(e)})
print(json.dumps(rows,indent=2))
