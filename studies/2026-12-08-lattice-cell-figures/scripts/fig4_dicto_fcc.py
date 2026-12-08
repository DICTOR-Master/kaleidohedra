# DICTO · dictospheres.com — Figure: DICTO FCC cut into DICTO heptahedra beside fcc's rhombic dodecahedron, and translation patches of
# DICTO's skewed elongated dodecahedra #16 and #18. With Claude (Anthropic).
# DICTO FCC and the RD: exact_dicto_fcc.py's zonotopes (four icosahedral two-fold axes at 60,60,60,72,72,72 degrees; the four cube
# diagonals), faces split at their centres, cut as in #126; kinds EXACT in Q(sqrt5) (Gram key, sympy): RD 48 pieces 1 kind; DICTO FCC
# 48 pieces 12 kinds. #16 and #18: place.py's zonotopes (DICTO FCC's four directions + the fifth from the app, float), a 2 x 2 x 2 block
# of a smallest-volume triple of face translations; checked (float): every face translation is an integer combination of
# the basis; no two translates in the block overlap (t outside the interior of 2P, the exact criterion for translates of a centrally
# symmetric convex body, tested on all face normals); the lattice's covolume equals the cell's volume (so the lattice packing is a tiling).
# Writes renders/html/fig4.html: 0 RD cut, 1 DICTO FCC cut, 2 #16 block, 3 #18 block.
import os, itertools
import numpy as np
import sympy as sp
from scipy.spatial import ConvexHull
from common import *

OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
SC = os.path.join(STUDIES, '2026-12-07-parallelohedra-map', 'scripts'); here = os.getcwd(); os.chdir(SC)
gx = {}; exec(open('exact_dicto_fcc.py').read().split('Fd = faces(G)')[0], gx)
gp = {}; exec(open('place.py').read().split('TYPE = {')[0], gp); os.chdir(here)
faces, gram_kind, Gd = gx['faces'], gx['gram_kind'], gx['G']
Crd = [sp.Matrix(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]
fl = lambda v: np.array([float(x) for x in v])
def cut(Gs):
    Fx = faces(Gs); T = []; K = []
    for nrm, c, V in Fx:
        for k in range(4):
            K.append(gram_kind(c, V[k], V[(k + 1) % 4])); T.append((np.zeros(3), fl(c), fl(V[k]), fl(V[(k + 1) % 4])))
    order = sorted(set(K), key=lambda q: tuple(float(x) for x in q)); return T, [order.index(q) for q in K], len(order)
Trd, Lrd, krd = cut(Crd); Tdf, Ldf, kdf = cut(Gd)
print(f'fcc RD: {len(Trd)} pieces, {krd} kind (exact) | DICTO FCC: {len(Tdf)} pieces, {kdf} kinds (exact)')
ok = (len(Trd), krd, len(Tdf), kdf) == (48, 1, 48, 12)
vol = lambda T: sum(abs(np.linalg.det(np.array(t[1:4]))) / 6 for t in T)
scenes = []
for T, L, dv in ((Trd, Lrd, [0.42, 0.30, 0.86]), (Tdf, Ldf, [0.40, 0.34, 0.85])):
    s = vol(T) ** (-1 / 3); T = [tuple(p * s for p in t) for t in T]
    parts = [hepta_part(t, KIND[l], shift=0.04 * t[1] / np.linalg.norm(t[1]), shrink=0.95, rad=0.0030) for t, l in zip(T, L)]
    PP = np.vstack([np.array(p['v']) for p in parts]); E, d = frame(PP, dv if len(set(L)) == 1 else pca_dir(PP), 1.06); scenes.append({'E': E, 'dir': d, 'parts': parts})
def zfaces(Z, tol=1e-6):
    """Faces of the zonotope sum [-z, z], built zone by zone (robust to the app's float directions): for each plane spanned by two
    generators, the face is the zonogon of the generators in that plane (|n.z| < tol), centred at sum_{others} sign(n.z) z."""
    out, seen = [], []
    for i, j in itertools.combinations(range(len(Z)), 2):
        n = np.cross(Z[i], Z[j]); n /= np.linalg.norm(n)
        if any(abs(abs(n @ m) - 1) < 1e-9 for m in seen): continue
        seen.append(n); S = [z for z in Z if abs(n @ z) < tol]
        for sg in (1, -1):
            nn = sg * n; c = sum(np.sign(nn @ z) * z for z in Z if abs(n @ z) >= tol)
            P = np.array([c + sum(e * z for e, z in zip(es, S)) for es in itertools.product((1, -1), repeat=len(S))])
            u = S[0] / np.linalg.norm(S[0]); w = np.cross(nn, u); H2 = ConvexHull(np.c_[(P - c) @ u, (P - c) @ w])
            out.append((nn, float(nn @ c), c, P[H2.vertices]))
    V = np.array([sum(sg * z for sg, z in zip(sgs, Z)) for sgs in itertools.product((1, -1), repeat=len(Z))])
    return out, ConvexHull(V).volume
for nm in ('E16', 'E18'):
    Fz, vz = zfaces(gp['D4'] + [gp[nm]]); Tr = [2 * c for _, _, c, _ in Fz]; tri = [np.array(q).T for q in itertools.combinations(Tr, 3) if abs(np.linalg.det(np.array(q))) > 1e-7]
    Bz = min(tri, key=lambda M: (round(abs(np.linalg.det(M)), 7), np.linalg.norm(M)))          # a smallest-volume triple of face translations
    co = [np.linalg.solve(Bz, t) for t in Tr]; integral = all(np.allclose(x, np.round(x), atol=1e-7) for x in co)
    covol = abs(np.linalg.det(Bz)); dens = abs(covol - vz) < 1e-7 * vz
    pts = [Bz @ np.array(p) for p in itertools.product((0, 1), repeat=3)]
    sep = all(any(abs(n @ (p - q)) >= 2 * h - 1e-6 for n, h, _, _ in Fz) for p, q in itertools.combinations(pts, 2))
    belts = len(Fz)
    print(f'#{nm[1:]}: {belts} faces; face translations integral in the basis: {integral}; covolume = volume: {dens}; 8 translates pairwise non-overlapping: {sep}')
    ok &= integral and dens and sep and belts == 12
    parts = []
    for p, x in zip(itertools.product((0, 1), repeat=3), pts):
        col = KIND[0] if sum(p) % 2 == 0 else KIND[1]
        P = np.unique(np.round(np.vstack([f for *_, f in Fz]), 9), axis=0); idx = lambda q: int(np.argmin(np.linalg.norm(P - q, axis=1)))
        parts.append(poly_part(P + x, [[idx(q) for q in f] for *_, f in Fz], col, 1.0, 0.0028))
    cen = np.mean(pts, axis=0); parts = [{**q, 'v': (np.array(q['v']) - cen).round(6).tolist()} for q in parts]
    PP = np.vstack([np.array(q['v']) for q in parts]); E, d = frame(PP, pca_dir(PP, (0.55, 0.65, 0.5)), 1.05); scenes.append({'E': E, 'dir': d, 'parts': parts})
write(os.path.join(OUT, 'fig4.html'), scenes)
print('FINAL ok' if ok else 'FINAL FAIL')
