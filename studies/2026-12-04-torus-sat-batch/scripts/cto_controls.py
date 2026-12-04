# Positive controls for the C + T + O engine (Z[sqrt2]): the octet (T + O, axis frame, fcc period lattice) and the cube lattice must be found.
import os, sys; os.environ['GEOM_RING'] = 'sqrt2'; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import msat, kinds
spec = kinds.cto(); out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'cto_control_')
ok = True
for name, lat, mins, maxs in (('octet', [[0, 0, 0, 2, 2, 0], [0, 0, 0, 2, 0, 2], [0, 0, 0, 0, 2, 2]], {'T': 1, 'O': 1}, {'C': 0}),
                              ('octet_45', [[0, 4, 0, 0, 0, 0], [2, 2, 0, 0, 0, 2], [-2, 2, 0, 0, 0, 2]], {'T': 1, 'O': 1}, {'C': 0}),
                              ('cubes', [[4, 0, 0, 0, 0, 0], [0, 4, 0, 0, 0, 0], [0, 0, 4, 0, 0, 0]], {'C': 1}, None)):
    r = msat.solve(spec, lat, 4, 300, out + name, mins=mins, maxs=maxs, case='cto_control:' + name)
    print('CONTROL', name, r['verdict']); ok &= r['verdict'] == 'SAT'
print('FINAL ok' if ok else 'FINAL FAIL')
