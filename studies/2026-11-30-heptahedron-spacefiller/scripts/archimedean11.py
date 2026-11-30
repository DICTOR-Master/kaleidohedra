# The 11 non-snub Archimedean solids (30 Nov 2026; with Claude (Anthropic)): centre-to-face pyramids split through the face centre
# into tetrahedra (centre O, face centre C, edge v v'), each cut at its three outer corners by 1/3 (centre corner kept).
# Per solid: number of distinct heptahedron shapes; body convex or pitted; every pit (at face centres and at vertices) filled
# exactly by the pieces moved out by (2/3)X, no overlap with the body; hull faces.
import itertools, numpy as np
from scipy.spatial import ConvexHull
C7 = open('catalan7.py').read(); exec(C7[:C7.index('allok = True')])
ARCH11 = dict(ARCH)
ARCH11 = {k.split('(')[1].rstrip(')'): v for k, v in ARCH11.items()}
ARCH11['cuboctahedron'] = perms_signs((1, 1, 0)); ARCH11['icosidodecahedron'] = perms_signs((0, 0, P)) | perms_signs((0.5, P / 2, P * P / 2), even=True)
ARCH11['rhombicuboctahedron'] = perms_signs((1, 1, 1 + R2)); ARCH11['rhombicosidodecahedron'] = perms_signs((1, 1, P ** 3), even=True) | perms_signs((P * P, P, 2 * P), even=True) | perms_signs((2 + P, 0, P * P), even=True)
WANT11 = {'truncated tetrahedron': 12, 'truncated octahedron': 24, 'truncated cube': 24, 'truncated cuboctahedron': 48, 'truncated icosahedron': 60,
          'truncated dodecahedron': 60, 'truncated icosidodecahedron': 120, 'cuboctahedron': 12, 'icosidodecahedron': 30, 'rhombicuboctahedron': 24, 'rhombicosidodecahedron': 60}
allok = True; summary = []
import sys
ONLY = sys.argv[1:]
for name, Vs in ARCH11.items():
    if ONLY and name not in ONLY: continue
    V = np.array(sorted(Vs)); h = ConvexHull(V); fac = {}
    for s, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    O = np.zeros(3); tets = []
    for e, vs in fac.items():
        vs = list(vs); Cf = V[vs].mean(0)
        for a, b in itertools.combinations(vs, 2):
            # an edge of the face: both on the face and at the shortest distance pattern (edge length of the solid)
            pass
    L = min(np.linalg.norm(V[a] - V[b]) for a, b in itertools.combinations(range(len(V)), 2))
    for e, vs in fac.items():
        vs = list(vs); Cf = V[vs].mean(0)
        for a, b in itertools.combinations(vs, 2):
            if abs(np.linalg.norm(V[a] - V[b]) - L) < 1e-9: tets.append([O, Cf, V[a], V[b]])
    sig = lambda T: tuple(sorted(np.round([np.linalg.norm(T[i] - T[j]) for i, j in itertools.combinations(range(4), 2)], 6)))
    shapes = len({sig(T) for T in tets})
    body = [cut(T) for T in tets]; hb = ConvexHull(np.vstack(body)); vb = sum(ConvexHull(b).volume for b in body)
    corners = []
    for T in tets:
        for m in (1, 2, 3):
            if not any(np.linalg.norm(T[m] - c) < 1e-9 for c in corners): corners.append(T[m])
    fill_ok = True; kinds = set()
    for X in corners:
        tip = X + (O - X) / 3; dd = hb.equations[:, :3] @ tip + hb.equations[:, 3]
        kinds.add('pit' if (dd < -1e-9).all() else ('flat' if abs(dd).min() < 1e-9 else 'bump'))
        idx = [k for k, T in enumerate(tets) if any(np.linalg.norm(T[m] - X) < 1e-9 for m in (1, 2, 3))]
        small = [X + (np.array(tets[k]) - X) / 3 for k in idx]
        pit = sum(ConvexHull(s).volume for s in small); G = [body[k] + 2 / 3 * X for k in idx]
        filled = sum(common(g, s)[1] for g in G for s in small)
        ovb = max(common(g, b)[0] for g in G for b in body if near(g, b))
        fill_ok &= abs(filled - pit) < 1e-8 and ovb < 1e-7
    nf = len({tuple(np.round(e[:3], 7)) for e in hb.equations})
    good = len(V) == WANT11[name] and fill_ok; allok &= good
    print(f"{name}: vertices {len(V)} ({'ok' if len(V) == WANT11[name] else 'WRONG'}); faces {len(fac)}; heptahedra {len(tets)} of {shapes} shapes; body {'convex' if abs(hb.volume - vb) < 1e-9 else 'pitted'} {sorted(kinds)}; pits filled exactly: {fill_ok}; hull faces {nf}", flush=True)
print("FINAL ok" if allok else "FINAL FAIL")
