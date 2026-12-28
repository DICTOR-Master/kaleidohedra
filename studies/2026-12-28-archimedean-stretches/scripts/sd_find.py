"""Find an exact corner of the snub dodecahedron in Q(xi), xi^3 - 2 xi = phi (Purpose: exact snub dodecahedron for the stretch study).

Step 1 (numeric, proposes only): the snub dodecahedron is the orbit of one point p under the 60 rotations of I.  With
p_x = 1, solve |p - R5 p| = |p - R3 p| = |p - R2 p| (R5, R3, R2: rotations about adjacent 5-, 3-, 2-fold axes) by mpmath
findroot at 90 digits from a grid of starts; keep the solution whose orbit hull has 92 faces.
Step 2: PSLQ writes p_y, p_z in the basis 1, xi, ..., xi^5.
Step 3 (exact, in geom.py): the orbit is rebuilt in Q(xi) and checked exactly (one squared edge length, 80 regular
triangles + 12 regular pentagons, 60 corners).  Only step 3 makes the claim.
usage: python sd_find.py   (writes ../results/sd_point.json)
"""
import os, json, sys
from fractions import Fraction
import numpy as np
import mpmath as mp
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import make_fields, det3
import geom

mp.mp.dps = 90
F = geom.FIELDS['Q(phi)']
rots = [g for g in geom.ico_group(F) if det3(g) == F.one]
Rm = [mp.matrix([[x.val() for x in row] for row in g]) for g in rots]
Rf = np.array([[[float(x) for x in row] for row in g] for g in rots])


def axis_rots(axis, order):
    a = np.array(axis, float); a /= np.linalg.norm(a)
    out = []
    for k, g in enumerate(Rf):
        if np.allclose(g @ a, a, atol=1e-9) and not np.allclose(g, np.eye(3)):
            tr = np.trace(g)
            ang = np.degrees(np.arccos(max(-1, min(1, (tr - 1) / 2))))
            if abs(ang - 360 / order) < 1e-6:
                out.append(k)
    return out


ph = (1 + 5 ** 0.5) / 2
R5s = axis_rots((0, 1, ph), 5)
R3s = axis_rots((1, 1, 1), 3)
R2s = axis_rots((1, ph * ph, ph), 2)
print('rotations found', R5s, R3s, R2s)
found = None
for k5 in R5s:
    for k3 in R3s:
        k2 = R2s[0]

        def eqs(y, z, k5=k5, k3=k3, k2=k2):
            P = mp.matrix([1, y, z])
            d = []
            for k in (k5, k3, k2):
                w = Rm[k] * P - P
                d.append(sum(w[i] ** 2 for i in range(3)))
            return [d[1] - d[0], d[2] - d[0]]
        for y0 in np.linspace(-4, 4, 9):
            for z0 in np.linspace(-4, 4, 9):
                try:
                    sol = mp.findroot(eqs, (mp.mpf(y0), mp.mpf(z0)))
                except Exception:
                    continue
                y, z = sol[0], sol[1]
                X = np.einsum('kij,j->ki', Rf, np.array([1.0, float(y), float(z)]))
                if len(np.unique(np.round(X, 8), axis=0)) != 60:
                    continue
                h = ConvexHull(X)
                # count faces by merging coplanar facets
                keys = set(tuple(np.round(e / np.linalg.norm(e[:3]), 6)) for e in h.equations)
                if len(keys) == 92:
                    found = (y, z)
                    break
            if found: break
        if found: break
    if found: break
assert found, 'no snub solution'
y, z = found
print('solution', mp.nstr(y, 20), mp.nstr(z, 20))
phi = (1 + mp.sqrt(5)) / 2
xi = mp.findroot(lambda x: x ** 3 - 2 * x - phi, 1.7155)
coords = []
for c in (mp.mpf(1), y, z):
    rel = mp.pslq([c] + [xi ** k for k in range(6)], maxcoeff=10 ** 12, maxsteps=10 ** 7)
    assert rel and rel[0] != 0, 'no PSLQ relation'
    coords.append([str(Fraction(-int(r), int(rel[0]))) for r in rel[1:]])
print('PSLQ coords', coords)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'sd_point.json')
json.dump(dict(note='corner of the snub dodecahedron in Q(xi), basis 1..xi^5, xi^3 - 2 xi = phi; verified exactly in geom.check_solid',
               point=coords), open(out, 'w'), indent=1)
print('wrote', out)
