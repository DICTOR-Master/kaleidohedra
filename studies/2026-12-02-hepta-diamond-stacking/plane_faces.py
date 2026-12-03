# What meets what in a turned plane: for faces lying in plane s = 8, which faces of the other side overlap each one, and by how much area
import sys, copy; sys.argv = ['x', '4', '11']
exec(open('every_word.py').read().split("if __name__")[0])
from collections import Counter
import numpy as np
e1 = np.array([1, 1, 0]) / 2 ** 0.5; e2 = np.cross(np.array([1, -1, -1]) / 3 ** 0.5, e1)
def poly2(fc):
    P = np.array([[float(x) for x in v] for v in fc]); c = P.mean(0)
    Q = np.array([[p @ e1, p @ e2] for p in P]); m = Q.mean(0)
    return Q[np.argsort(np.arctan2(Q[:, 1] - m[1], Q[:, 0] - m[0]))]
def area(Q): x, y = Q[:, 0], Q[:, 1]; return 0.5 * abs(x @ np.roll(y, -1) - y @ np.roll(x, -1))
def clip(S, C):
    out = S
    for i in range(len(C)):
        a, b = C[i], C[(i + 1) % len(C)]; inp = out; out = []
        side = lambda p: (b[0]-a[0])*(p[1]-a[1]) - (b[1]-a[1])*(p[0]-a[0])
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]
            if side(q) >= -1e-12:
                if side(p) < -1e-12: t = side(p) / (side(p) - side(q)); out.append(p + t * (q - p))
                out.append(q)
            elif side(p) >= -1e-12: t = side(p) / (side(p) - side(q)); out.append(p + t * (q - p))
        if not out: return None
    return np.array(out)
base = build(4, 11)
for name, P in (('c', base), ('h', apply_word(copy.deepcopy(base), 'chc'))):
    faces = [(len(fc), p['s0'] < 8, poly2(fc), p['r0']) for p in P for fc in p['Fc'] if all(s(v) == 8 for v in fc)]
    res = Counter()
    for n, low, Q, r in faces:
        if r > 5: continue
        parts = []
        for n2, low2, Q2, _ in faces:
            if low2 == low: continue
            X = clip(Q, Q2)
            if X is not None and len(X) >= 3 and area(X) > 1e-9: parts.append((n2, round(area(X) / area(Q), 4)))
        res[(n, 'below' if low else 'above', tuple(sorted(parts)))] += 1
    print(f"layer {name}: face, side, [(other-side face, share of this face's area)] : count")
    for k, v in sorted(res.items()): print('  ', k, v)
    print(f"  areas: triangle {area(next(f[2] for f in faces if f[0] == 3)):.4f}, pentagon {area(next(f[2] for f in faces if f[0] == 5)):.4f}")
