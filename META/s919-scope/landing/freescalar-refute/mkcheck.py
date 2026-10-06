import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding='utf-8').read().split('\n')
last = max(i for i, l in enumerate(lines) if l.startswith('import '))
opts = ['set_option autoImplicit false', 'set_option relaxedAutoImplicit false',
        'set_option linter.mathlibStandardSet true', 'set_option maxSynthPendingDepth 3']

out = lines[:last + 1] + opts + lines[last + 1:]
open(dst, 'w', encoding='utf-8').write('\n'.join(out))
print('inserted after line', last + 1)
