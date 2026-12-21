# Node table (DICTO 21 Dec 2026, "each heptahedra set its own node"): for the centre bodies (#126) and the corner variants, with
# #126's face-centre split: strut lines (port pairs) = directions of the cone edges (every piece edge is parallel to one); piece edge
# lengths = 1/3 and 2/3 of the cone edges (in units of the solid's edge e). One bottle length iff all are whole multiples of one unit.
import numpy as np, itertools
from fractions import Fraction
exec(open('shared_shapes.py').read().split("SOL = [")[0])
SOL = ['tetrahedron', 'cube', 'octahedron', 'dodecahedron', 'icosahedron']; ok = True
for nm in SOL:
    V = verts(nm); F = faces(V); E = sorted({tuple(sorted((a, b))) for f in F for a, b in zip(f[0], f[0][1:] + f[0][:1])}); e = np.linalg.norm(V[E[0][0]] - V[E[0][1]])
    for an, A in (('centre', np.zeros(3)), ('corner', V[0])):
        lines, lens = [], []
        for f in F:
            if abs(np.dot(f[1], A - V[f[0][0]])) < 1e-5: continue
            for t in splits(V, f)[0][1]:
                for x, y in itertools.combinations([A] + list(t), 2):
                    d = (y - x) / np.linalg.norm(y - x); d = d if (d[np.argmax(np.abs(d) > 1e-9)] > 0) else -d
                    if not any(np.allclose(d, l) for l in lines): lines.append(d)
                    L = np.linalg.norm(y - x) / e
                    for s in (L / 3, 2 * L / 3):
                        if not any(abs(s - m) < 1e-9 for m in lens): lens.append(s)
        lens.sort(); r = [m / lens[0] for m in lens]
        one = all(abs(Fraction(x).limit_denominator(24) - x) < 1e-9 and Fraction(x).limit_denominator(24).denominator == 1 for x in r)
        print(f'{nm:13s} {an:7s} ports {2 * len(lines):3d} ({len(lines)} lines)  distinct piece edge lengths {len(lens):2d}  one bottle length: {"YES" if one else "no"}')
        if nm == 'tetrahedron' and an == 'corner': ok &= one and len(lines) == 6
print('FINAL ok' if ok else 'FINAL FAIL: tetrahedron corner set should need 12 ports (6 lines) and one length')
