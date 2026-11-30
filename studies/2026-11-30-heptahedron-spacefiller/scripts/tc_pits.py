# Tetrahedron and cube versions (30 Nov 2026, DICTO "so the tetrahedron and the cube are worth trying too"; with Claude (Anthropic)).
# Tetrahedron: its 4 centre-to-face pyramids (tetrahedra). Cube: its 24 tetrahedra (centre, face centre, face edge). Each piece cut
# at its three outer corners by 1/3 (centre corner kept): space-filling heptahedra (any tetrahedron; mirror-symmetric pieces).
# Test as octa_pits.py: at each outer corner X the pieces containing X, moved out by (2/3)X, fill the pit exactly; no overlaps.
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('tc_pits.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
O = np.zeros(3)
def cut(T): return np.array([O] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def common(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return 0.0, 0.0
    return r.x[3], ConvexHull(HalfspaceIntersection(Eq, r.x[:3]).intersections).volume
def study(name, tets):
    body = [cut(T) for T in tets]
    corners = []
    for T in tets:
        for m in (1, 2, 3):
            if not any(np.linalg.norm(T[m] - c) < 1e-9 for c in corners): corners.append(T[m])
    ok = True; groups = []; rep = {}
    for X in corners:
        idx = [k for k, T in enumerate(tets) if any(np.linalg.norm(T[m] - X) < 1e-9 for m in (1, 2, 3))]
        small = [X + (np.array(tets[k]) - X) / 3 for k in idx]
        pit = sum(ConvexHull(s).volume for s in small) - sum(common(s, b)[1] for s in small for b in body)
        G = [body[k] + 2 / 3 * X for k in idx]; groups.append(G)
        filled = sum(common(g, s)[1] for g in G for s in small)
        ovb = max(common(g, b)[0] for g in G for b in body); ovg = max(common(p, q)[0] for p, q in itertools.combinations(G, 2))
        ok &= abs(filled - pit) < 1e-9 and ovb < 1e-7 and ovg < 1e-7
        rep[len(idx)] = (pit, filled)
    cross = max(common(p, q)[0] for i, A in enumerate(groups) for j, B in enumerate(groups) if j > i for p in A for q in B)
    for k, (p, f) in sorted(rep.items()): print(f"{name}: pit of {k} pieces, volume {p:.9f}, filled {f:.9f}")
    print(f"{name}: {len(corners)} pits, largest overlap between different groups {cross:.3f}")
    return body, [g for G in groups for g in G], ok and cross < 1e-7
s = 3 / 2 ** 0.5 / 2 * 2 ** 0.5     # tetrahedron edge 3: vertices (+-1,+-1,+-1) even, scaled
Tv = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float) * (3 / (2 * 2 ** 0.5))
tetT = [[O] + [Tv[k] for k in t] for t in itertools.combinations(range(4), 3)]
Cv = np.array(list(itertools.product((1.5, -1.5), repeat=3)))
tetC = []
for ax in range(3):
    for sg in (1.5, -1.5):
        f = [v for v in Cv if abs(v[ax] - sg) < 1e-9]; C = np.mean(f, 0)
        for p, q in itertools.combinations(f, 2):
            if abs(np.linalg.norm(p - q) - 3) < 1e-9: tetC.append([O, C, p, q])
assert len(tetC) == 24
bT, gT, okT = study('tetrahedron', tetT)
bC, gC, okC = study('cube', tetC)
Rv = view(np.array([0.45, -1.0, 0.6]))
rT = np.linalg.norm(Tv[0]); rC = np.linalg.norm(Cv[0])
ims = [render([(b, RED) for b in bT], Rv, rT * 1.2, O), render([(b, RED) for b in bT] + [(g, SLATE) for g in gT], Rv, rT * 2.2, O),
       render([(b, RED) for b in bC], Rv, rC * 1.15, O), render([(b, RED) for b in bC] + [(g, SLATE) for g in gC], Rv, rC * 2.1, O)]
W, Hh2 = 2 * W1, 2 * (H1 + 150) + 60
canvas = Image.new('RGB', (W, Hh2), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
caps = [('(a) tetrahedron: 4 heptahedra round the centre', 'the truncated tetrahedron itself (flat triangles)'), ('(b) three more on each triangle', f'4 + 12 heptahedra, {"no overlaps" if okT else "OVERLAPS"}'),
        ('(c) cube: 24 heptahedra round the centre', 'pits at face centres and vertices'), ('(d) its pits filled', f'24 + 24 + 48 heptahedra, {"no overlaps" if okC else "OVERLAPS"}')]
for k, (im, (t1, t2)) in enumerate(zip(ims, caps)):
    x, y = (k % 2) * W1, 60 + (k // 2) * (H1 + 150)
    canvas.paste(im, (x, y)); d.text((x + 40, y + H1 + 10), t1, fill=(30, 30, 30), font=fb); d.text((x + 40, y + H1 + 55), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The tetrahedron and cube versions', fill=(30, 30, 30), font=fb)
try:
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); canvas.paste(lg, (W - lg.width - 30, Hh2 - lg.height - 20), lg)
except Exception: pass
canvas.save(OUT)
print("FINAL ok (all pits filled exactly, no overlaps)" if okT and okC else "FINAL FAIL")
