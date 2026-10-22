"""Observe full Atlas bytes without changing compression, validation or gates."""
from pathlib import Path
import hashlib
import importlib.util
import json
import sys

META = Path(__file__).resolve().parent
ROOT = META.parent.parent
spec = importlib.util.spec_from_file_location('release_atlas_observer', ROOT / 'scripts/build-proof-atlas.py')
module = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = module
spec.loader.exec_module(module)
original = module.compress_atlas_gzip

def observe(blob):
    output = original(blob)
    (META / 'scratch/atlas03-observed.bin').write_bytes(blob)
    (META / 'scratch/atlas03-observed.bin.gz').write_bytes(output)
    (META / 'atlas03-observed-compression.json').write_text(json.dumps({
        'producer_sha256': hashlib.sha256((ROOT / 'scripts/build-proof-atlas.py').read_bytes()).hexdigest(),
        'raw_bytes': len(blob), 'raw_sha256': hashlib.sha256(blob).hexdigest(),
        'gzip_bytes': len(output), 'gzip_sha256': hashlib.sha256(output).hexdigest(),
        'unchanged_budget': module.GZ_BUDGET,
        'original_return_preserved': True, 'gate_unchanged': True,
    }, indent=2) + '\n')
    return output

module.compress_atlas_gzip = observe
raise SystemExit(module.main(['--out', str(META / 'scratch/atlas03-old'), '--force', '--summary']))
