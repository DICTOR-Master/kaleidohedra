# Faces 1 and 19 through the sweep: sides and area per frame (30 Nov 2026; with Claude (Anthropic)).
import os, numpy as np
os.environ['GRIDN'] = '241'
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hs_page_data.py')).read()
g = {'__file__': os.path.abspath('hs_page_data.py'), '__name__': 'hs'}
exec(compile(src[:src.index('F = [solid(l) for l in grid]')], 'hs', 'exec'), g)
def area(Q):
    if len(Q) < 3: return 0.0
    return 0.5 * np.linalg.norm(sum(np.cross(Q[i], Q[(i + 1) % len(Q)]) for i in range(len(Q))))
prev = None
for lam in g['grid']:
    P, fc, _, _ = g['solid'](lam)
    row = tuple((len(fc[k]), round(area(P[fc[k]]), 4)) for k in (1, 19))
    sig = tuple(r[0] for r in row)
    if sig != prev or abs(lam - 0.1514) < 0.004 or lam in (0.0, 1.0):
        print(f"lam {lam:.4f}: face 1 {row[0][0]} sides area {row[0][1]}, face 19 {row[1][0]} sides area {row[1][1]}")
    prev = sig
print("FINAL ok" if prev else "FINAL FAIL")
