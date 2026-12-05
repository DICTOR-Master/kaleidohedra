# The analogue of the dodecahedron's 120 orthoschemes in mirror pairs (DICTO 5 Dec 2026: "an analogue to the 120 tetrahedra where the
# dodecahedron has a pair"; "A first"): find each chain piece's own symmetry and split it into two congruent halves.
# With Claude (Anthropic). Double precision.
# Pieces: (1) single golden helix, rise 0.6, outer cap R 1.3 (the heptahedral scutoid wedge); (2) golden double chain, rise 1.2, strand B
# turned 180 deg and lifted half a step, caps r_in 0.5 and R 1.3 (the heptahedral Scutoid-Frustum with both caps).
# Symmetry group of a piece: all isometries (rotations and reflections) mapping its corner set onto itself (found by matching
# non-coplanar corner triples). A half-turn or a mirror splits the piece into two congruent halves (by a plane through the half-turn
# axis, or the mirror plane itself); the halves are reported with their face counts and whether they are direct or mirror copies.
# Usage: piece_pairs.py OUT_PREFIX LOGO.png RENDER_CLEO.py
import sys, os, json, itertools, numpy as np
PRE, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], PRE + '.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import HalfspaceIntersection, ConvexHull
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI); M = 25
def build(h, strands, rin, R):
    ks = np.arange(-M, M + 1); p = np.array([1.0, 0, 0]); hs = []
    for st in strands:
        d, s = st[0], st[1]; sense = st[2] if len(st) > 2 else 1     # sense -1: the strand turns the other way (mirror strand)
        Q = np.c_[np.cos(sense * ks * GA + d), np.sin(sense * ks * GA + d), ks * h + s * h]
        for q in Q:
            if np.linalg.norm(q - p) < 1e-12 or any(np.allclose(q - p, e[:3]) for e in hs): continue
            hs.append(np.r_[q - p, -(q @ q - p @ p) / 2])
    u = np.array([1.0, 0, 0]); hs.append(np.r_[u, -R])
    if rin is not None: hs.append(np.r_[-u, rin])
    hs = np.array(hs); ip = np.array([((rin or 0.0) + min(R, 1.0)) / 2, 0, 0])
    V = HalfspaceIntersection(hs, ip).intersections
    V = V[ConvexHull(V).vertices]; return V
def symmetries(V, tol=1e-7):
    c = V.mean(0); X = V - c; out = []
    i0 = 0; tri = next(t for t in itertools.combinations(range(1, len(X)), 3) if abs(np.linalg.det(X[list(t)] - X[i0])) > 1e-6)
    MX = X[list(tri)] - X[i0]
    for j0 in range(len(X)):
        for jt in itertools.permutations([j for j in range(len(X)) if j != j0], 3):
            if any(abs(np.linalg.norm(X[jt[k]] - X[j0]) - np.linalg.norm(X[tri[k]] - X[i0])) > tol for k in range(3)): continue
            T = np.linalg.solve(MX, X[list(jt)] - X[j0]).T
            if not np.allclose(T.T @ T, np.eye(3), atol=1e-6): continue
            img = (X - X[i0]) @ T.T + X[j0]
            if all(min(np.linalg.norm(X - q, axis=1)) < 1e-6 for q in img):
                if not any(np.allclose(T, S, atol=1e-6) for S in out): out.append(T)
    return c, out
def describe(T):
    d = np.linalg.det(T); w, v = np.linalg.eig(T)
    if np.allclose(T, np.eye(3), atol=1e-6): return 'identity', None
    if d > 0:
        ax = np.real(v[:, np.argmin(abs(w - 1))]); ang = np.degrees(np.arccos(np.clip((np.trace(T) - 1) / 2, -1, 1)))
        return f'rotation {ang:.1f} deg', ax / np.linalg.norm(ax)
    n = np.real(v[:, np.argmin(abs(w + 1))]); n /= np.linalg.norm(n)
    return ('mirror' if np.allclose(T @ T, np.eye(3), atol=1e-6) and abs(np.trace(T) - 1) < 1e-6 else 'rotation-reflection'), n
def cut(V, n, c):
    """the two halves of the convex hull of V by the plane through c with normal n"""
    halves = []
    for sgn in (1, -1):
        hs = [np.r_[eq[:3], eq[3]] for eq in ConvexHull(V).equations] + [np.r_[sgn * n, -sgn * (n @ c)]]
        hs = np.array(hs); A = hs[:, :3]; b = hs[:, 3]
        # an interior point of the half: centroid pushed off the plane
        ip = c - sgn * n * 1e-3 * np.linalg.norm(V - c, axis=1).max()
        ip = c + 0.3 * (V.mean(0) - c) - sgn * n * 0.05 * np.linalg.norm(V - c, axis=1).max()
        try: W = HalfspaceIntersection(hs, ip).intersections
        except Exception: return None
        halves.append(W[ConvexHull(W).vertices])
    return halves
cases = [('single golden helix, rise 0.6, outer cap', 0.6, [(0.0, 0.0)], None, 1.3),
         ('golden double chain, rise 1.2, both caps', 1.2, [(0.0, 0.0), (np.pi, 0.5)], 0.5, 1.3),
         ('mirror double chain (opposite senses), rise 0.6, both caps', 0.6, [(0.0, 0.0, 1), (0.0, 0.0, -1)], 0.5, 1.3),
         ('mirror double chain (opposite senses), rise 1.0, both caps', 1.0, [(0.0, 0.0, 1), (0.0, 0.0, -1)], 0.5, 1.3)]
res = []; panels = []
TONES = [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150))]
for name, h, strands, rin, R in cases:
    V = build(h, strands, rin, R); nf = len(faces(V)); c, G = symmetries(V)
    kinds = [describe(T) for T in G]
    entry = {'piece': name, 'faces': nf, 'symmetry_order': len(G), 'symmetries': [k for k, _ in kinds]}
    split = None
    for (k, ax) in kinds:
        if k.startswith('rotation 180'):
            # plane through the half-turn axis: choose the one containing the axis and the direction to the helix axis... try a few
            for t in np.linspace(0, np.pi, 13)[:-1]:
                e = np.cross(ax, [0, 0, 1.0]) if abs(ax[2]) < 0.9 else np.cross(ax, [1.0, 0, 0]); e /= np.linalg.norm(e); f = np.cross(ax, e)
                n = np.cos(t) * e + np.sin(t) * f; H2 = cut(V, n, c)
                if H2 and len(H2) == 2:
                    fc = [len(faces(W)) for W in H2]
                    if split is None or sum(fc) < sum(split['halves_faces']): split = {'by': 'plane through the half-turn axis', 'halves_faces': fc, 'halves': [W.tolist() for W in H2], 'relation': 'direct copies (the half-turn swaps them)'}
        if k == 'mirror':
            H2 = cut(V, ax, c)
            if H2 and len(H2) == 2:
                fc = [len(faces(W)) for W in H2]
                if split is None or sum(fc) < sum(split['halves_faces']): split = {'by': 'mirror plane', 'halves_faces': fc, 'halves': [W.tolist() for W in H2], 'relation': 'mirror copies (as the orthoscheme pairs)'}
    entry['pair'] = None if split is None else {k: v for k, v in split.items() if k != 'halves'}
    res.append(entry)
    lim = np.linalg.norm(V - c, axis=1).max() * 1.3; vd = view(np.array([0.8, 0.45, 0.4]))
    whole = render([(V, TONES[0])], vd, lim, c)
    if split:
        H2 = [np.array(W) for W in split['halves']]; apart = [(W + 0.25 * lim * (W.mean(0) - c) / max(1e-9, np.linalg.norm(W.mean(0) - c)), TONES[i]) for i, W in enumerate(H2)]
        pr = render(apart, vd, lim * 1.3, c)
    else: pr = whole
    panels.append((whole, pr, entry))
s = W1 // 2
cv = Image.new('RGB', (4 * s + 40, 2 * (s + 70) + 70), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
d.text((20, 10), 'Each chain piece split by its own symmetry into a pair (as the 120 orthoschemes pair up in the dodecahedron)', fill=(30, 30, 30), font=fb)
for i, (whole, pr, e) in enumerate(panels):
    x = 20 + 2 * (i % 2) * s; y0 = (i // 2) * (s + 70); cv.paste(whole.resize((s, s), Image.LANCZOS), (x, 45 + y0)); cv.paste(pr.resize((s, s), Image.LANCZOS), (x + s, 45 + y0))
    pair = e['pair']; txt = f"{e['piece']}: {e['faces']} faces, symmetry order {e['symmetry_order']}"
    d.text((x + 6, 50 + s + y0), txt, fill=(30, 30, 30), font=fr)
    d.text((x + 6, 72 + s + y0), ('halves: ' + str(pair['halves_faces']) + ' faces, ' + pair['relation']) if pair else 'no symmetry: no pair', fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
cv.save(PRE + '.png'); json.dump(res, open(PRE + '.json', 'w'), indent=1); print(json.dumps(res, indent=1))
print('FINAL ok' if os.path.getsize(PRE + '.png') > 10000 else 'FINAL FAIL')
