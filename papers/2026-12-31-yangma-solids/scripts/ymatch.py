# match enumerated solids to the kit's 19 by exact congruence (48 signed permutations + translation)
import json, sys
sys.path.insert(0, '.')
from yenum import shape_key, hull_exact
kit = json.load(open(sys.argv[1]))
K = {shape_key([tuple(p) for p in s['corners']]): s['id'] for s in kit}
for f in sys.argv[2:]:
    R = json.load(open(f)); print(f, R['counts'])
    seen = set()
    for s in R['solids']:
        k = shape_key([tuple(p) for p in s['corners']]); name = K.get(k, 'NEW'); seen.add(name)
        print(' ', s['n'], name, 'faces', s['nfaces'], 'corners', len(s['corners']), 'chiral', s['chiral'], 'decomps', s['decompositions'],
              s['corners'] if name == 'NEW' else '')
    print('  kit ids not found:', sorted(set(K.values()) - seen))
