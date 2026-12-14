"""Scenes for the TI-in-TO figures (DICTO's idea, 14 Dec 2026; with Claude (Anthropic)): the truncated icosahedron (edge 2) in the
truncated octahedron TO(phi^2), and the body-centred packing in which every ball meets eight others hexagon to hexagon.
Neutral colours (neither solid is Platonic): TI sand, its eight contact hexagons gold, TO glass slate."""
import itertools, json, math, sys
f = (1 + 5 ** .5) / 2; k = f * f
def ep(p): return [p, (p[1], p[2], p[0]), (p[2], p[0], p[1])]
def sg(p): return {tuple(s * x for s, x in zip(t, p)) for t in itertools.product((1, -1), repeat=3)}
V = set()
for b in [(0, 1, 3 * f), (1, 2 + f, 2 * f), (f, 2, 2 * f + 1)]:
    for q in ep(b): V |= sg(q)
V = sorted({tuple(round(x, 9) for x in v) for v in V}); assert len(V) == 60
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def faces(V, normals, m=None):
    F = []
    for n in normals:
        h = max(dot(n, v) for v in V); fc = [v for v in V if abs(dot(n, v) - h) < 1e-7]
        if len(fc) < 3 or (m and len(fc) not in m): continue
        c = [sum(p[i] for p in fc) / len(fc) for i in range(3)]; u = [fc[0][i] - c[i] for i in range(3)]; w = cross(n, u)
        F.append((n, sorted(fc, key=lambda p: math.atan2(dot([p[i]-c[i] for i in range(3)], w), dot([p[i]-c[i] for i in range(3)], u)))))
    return F
cand = set(sg((1, 1, 1)))
for q in ep((0, 1, f)) + ep((0, f, 1)) + ep((0, 1 / f, f)) + ep((0, f, 1 / f)): cand |= sg(q)
TIF = faces(V, sorted(cand), {5, 6}); assert len(TIF) == 32
TOV = set()
for p in itertools.permutations((0, k, 2 * k)): TOV |= sg(p)
TOV = sorted(TOV); TOF = faces(TOV, sorted(sg((1, 1, 1)) | sg((1, 0, 0)) | sg((0, 1, 0)) | sg((0, 0, 1))))
assert len(TOF) == 14
SAND, GOLD, SLATE = (0.80, 0.70, 0.52), (0.93, 0.74, 0.25), (0.50, 0.58, 0.66)
def sh(F, c): return [[tuple(p[i] + c[i] for i in range(3)) for p in fc] for _, fc in F]
diag = lambda n: all(abs(abs(x) - 1) < 1e-9 for x in n)
def ti(c, a=1.0):
    return [{'t': 'poly', 'faces': sh([F for F in TIF if not diag(F[0])], c), 'col': SAND, 'a': a, 'edge': True},
            {'t': 'poly', 'faces': sh([F for F in TIF if diag(F[0])], c), 'col': GOLD, 'a': a, 'edge': True}]
def to(c, a):   # drawn 0.2% larger for display only: the gold hexagons lie exactly in its faces (no flicker)
    return [{'t': 'poly', 'faces': [[tuple(1.002 * x for x in p) for p in fc] for fc in sh(TOF, c)], 'col': SLATE, 'a': a, 'edge': True}]
O = (0, 0, 0); N8 = [tuple(2 * k * s for s in t) for t in itertools.product((1, -1), repeat=3)]
S = {'cell': {'objs': ti(O) + to(O, 0.16), 'cam': (9, -14, 7), 'ctr': O, 'scale': 14},
     'nine': {'objs': ti(O) + sum((ti(c, 0.28) for c in N8), []), 'cam': (16, -26, 12), 'ctr': O, 'scale': 30}}
e = 1.6   # pair pulled apart along (1,1,1) by e for the view only; in the packing the two gold hexagons coincide
P2 = tuple(2 * k + e / 3 ** .5 for _ in range(3))
S['pair'] = {'objs': ti(O) + ti(P2), 'cam': (P2[0] / 2 + 20, P2[1] / 2 - 14, P2[2] / 2 - 2), 'ctr': tuple(x / 2 for x in P2), 'scale': 24}
json.dump(S, open(sys.argv[1], 'w')); print('scenes', list(S))
