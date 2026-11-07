import sys, importlib.util
spec = importlib.util.spec_from_file_location("ad", sys.argv[1]); m = importlib.util.module_from_spec(spec)
sys.path.insert(0, sys.argv[1].rsplit("/",1)[0]); spec.loader.exec_module(m)
files = m.find_lean_files(sys.argv[2]); print(m.collect_axioms(files))
