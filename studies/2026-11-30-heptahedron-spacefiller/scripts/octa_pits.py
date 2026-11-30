# The octahedron version (30 Nov 2026, DICTO "if you truncated the pyramids of an octahedron whether something similar could be
# achieved"; with Claude (Anthropic)). Octahedron edge 3, centre O; its 8 centre-to-face pyramids are tetrahedra; each cut at its
# three face corners by 1/3 (centre corner kept) -> 8 space-filling heptahedra (any tetrahedron, three corners at 1/3; mirror-
# symmetric so congruent copies). They close round O into a pitted solid with a pit at each of the 6 vertices (4 pieces meet there).
# Test (LP + hull volumes): the 4 pieces at each vertex X, moved out by (2/3)X, fill its pit exactly; no overlaps. Then render.
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('octa_pits.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
a = 3 / 2 ** 0.5
V = np.array([(a, 0, 0), (-a, 0, 0), (0, a, 0), (0, -a, 0), (0, 0, a), (0, 0, -a)])
tris = [t for t in itertools.combinations(range(6), 3) if all(abs(np.linalg.norm(V[i] - V[j]) - 3) < 1e-9 for i, j in itertools.combinations(t, 2))]
assert len(tris) == 8
O = np.zeros(3); tets = [[O] + [V[k] for k in t] for t in tris]
body = [np.array([O] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x]) for T in tets]
def common(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return 0.0, 0.0
    return r.x[3], ConvexHull(HalfspaceIntersection(Eq, r.x[:3]).intersections).volume
ok = True; groups = []
for X in V:
    idx = [k for k, T in enumerate(tets) if any(np.linalg.norm(T[m] - X) < 1e-9 for m in (1, 2, 3))]
    small = [X + (np.array(tets[k]) - X) / 3 for k in idx]
    pit = sum(ConvexHull(s).volume for s in small) - sum(common(s, b)[1] for s in small for b in body)
    G = [body[k] + 2 / 3 * X for k in idx]; groups += [(g, SLATE) for g in G]
    filled = sum(common(g, s)[1] for g in G for s in small)
    ovb = max(common(g, b)[0] for g in G for b in body); ovg = max(common(p, q)[0] for p, q in itertools.combinations(G, 2))
    ok &= abs(filled - pit) < 1e-9 and ovb < 1e-7 and ovg < 1e-7
print(f"{len(idx)} pieces per vertex; pit volume {pit:.9f}, filled {filled:.9f}")
allg = [g for g, _ in groups]
cross = max(common(p, q)[0] for i, p in enumerate(allg) for j, q in enumerate(allg) if i // 4 != j // 4 and j > i)
print(f"largest overlap between different groups: {cross:.3f}")
ok &= cross < 1e-7
Rv = view(np.array([0.45, -1.0, 0.6]))
pa = render([(b, RED) for b in body], Rv, a * 1.15, O)
pb = render([(b, RED) for b in body] + groups, Rv, a * 2.1, O)
W, Hh2 = 2 * W1, H1 + 210
canvas = Image.new('RGB', (W, Hh2), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
for k, (im, t1, t2) in enumerate(((pa, '(a) eight heptahedra round the centre', 'the truncated octahedron itself (flat squares)'),
                                   (pb, '(b) four more on each square', f'8 + 24 heptahedra, {"no overlaps" if ok else "OVERLAPS"}'))):
    canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The octahedron version', fill=(30, 30, 30), font=fb)
try:
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); canvas.paste(lg, (W - lg.width - 30, Hh2 - lg.height - 20), lg)
except Exception: pass
canvas.save(OUT)
print("FINAL ok (pits filled exactly, no overlaps)" if ok else "FINAL FAIL")
