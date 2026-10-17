"""Use the existing resolver API without Python 3.14's failing CLI help expansion."""
import importlib.util,json,pathlib,sys
root=pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/'scripts'))
spec=importlib.util.spec_from_file_location('scholarly_search',root/'scripts/scholarly-search.py')
module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
print(json.dumps(module.lookup('arXiv:0804.0087'),indent=2))
