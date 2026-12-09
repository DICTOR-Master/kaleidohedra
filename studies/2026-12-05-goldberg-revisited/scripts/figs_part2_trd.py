# Part II figure for Corollary 5: the hexahedron made of two trapezoid pyramids of the trapezo-rhombic dodecahedron (TRD; DICTO,
# HexOct book) is Goldberg's 6-II-0 (1977 §3) with p, q, s = sqrt3/6, 1/2, sqrt2/2. (a) The TRD (Voronoi cell of the hexagonal
# close packing, neighbour distance 1) seen through, with the two pyramids. (b) The hexahedron alone, corners labelled with
# Goldberg's letters through the congruence. (c) Goldberg's 6-II-0 at those values in his frame, same letters. (d) Two copies of
# it make a parallelepiped (his construction). Exact checks (hexahedra.trd_check, integer frames with rational Gram matrices): the
# construction c_6II(p, q, s, 2sp) in units (p, q, sp) and a bijection of the seven corners keeping all 21 squared distances.
# Drawing checks (floating point, 1e-9): the TRD contains the hexahedron, the two trapezoids lie in TRD faces, the two pyramids
# fill the hexahedron by volume. With Claude (Anthropic).
# Usage: figs_part2_trd.py OUT.png
import sys
from figs_part2_common import *
OUT = sys.argv[1]
tc = H6.trd_check(); ok = tc['verdict'].startswith('CONGRUENT')
mp = eval(tc['check'].split('shape (c): ')[1])                        # Goldberg letter -> shape (c) letter
c = dict(A=(0,0,0), B=(0,-2,-1), C=(0,-2,1), D=(1,1,-1), E=(1,1,1), F=(1,-1,-2), G=(1,-1,2))
g = dict(A=(-1,0,-1), B=(0,1,0), C=(1,0,1), D=(0,-1,0), E=(-1,0,3), F=(0,1,2), H=(0,-1,2))
Tc = np.diag([1 / 2, 1 / (2 * 3 ** 0.5), 1 / (2 * 6 ** 0.5)]); Tg = np.diag([1 / 12 ** 0.5, 1 / 2, 1 / (2 * 6 ** 0.5)])
Xc = {k: Tc @ np.array(v, float) for k, v in c.items()}; Xg = {k: Tg @ np.array(v, float) for k, v in g.items()}
# hcp neighbours in the same integer frame (layer offset (1, 1, 4)); the TRD = Voronoi cell of the origin
nb = [(2,0,0), (-2,0,0), (1,3,0), (-1,3,0), (1,-3,0), (-1,-3,0), (1,1,4), (-1,1,4), (0,-2,4), (1,1,-4), (-1,1,-4), (0,-2,-4)]
N = [Tc @ np.array(v, float) for v in nb]; ok &= all(abs(np.linalg.norm(n) - 1) < 1e-12 for n in N)
H = [(n, 0.5) for n in N]
trd = []
for a, b, d in itertools.combinations(H, 3):
    M = np.array([a[0], b[0], d[0]])
    if abs(np.linalg.det(M)) < 1e-9: continue
    x = np.linalg.solve(M, [a[1], b[1], d[1]])
    if all(n @ x <= h + 1e-9 for n, h in H) and not any(np.allclose(x, y) for y in trd): trd.append(x)
trd = np.array(trd); ok &= len(trd) == 14
hexa = np.array(list(Xc.values()))
ok &= all(n @ x <= 0.5 + 1e-9 for n, _ in H for x in hexa)
# the two trapezoids: faces of the hexahedron that lie in TRD faces (4 corners on one bounding plane)
traps = [[k for k in Xc if abs(n @ Xc[k] - 0.5) < 1e-9] for n, _ in H]; traps = [t for t in traps if len(t) == 4]
ok &= len(traps) == 2
pyr = [np.array([Xc['A']] + [Xc[k] for k in t]) for t in traps]
from scipy.spatial import ConvexHull
ok &= abs(sum(ConvexHull(p).volume for p in pyr) - ConvexHull(hexa).volume) < 1e-12
print(tc['check']); print('TRD corners', len(trd), '; trapezoids', traps, '; ok', ok)
R = best_view(hexa); c0 = np.zeros(3); lim = np.abs(trd @ R.T)[:, :2].max() * 1.1
pa = render([(pyr[0], PAL[0]), (pyr[1], PAL[2])], R, lim, c0, glass=trd)
inv = {v: k for k, v in mp.items()}
def labelled(items, pts, R, lim, cen, S=700):
    im = render(items, R, lim, cen, size=S); dr = ImageDraw.Draw(im); cc = np.mean(list(pts.values()), 0)
    for k, p in pts.items():
        q = (p - cen) @ R.T; o = (p - cc) @ R.T; o = o[:2] / (np.linalg.norm(o[:2]) + 1e-9)
        x = (q[0] / lim + 1) * S / 2 + 28 * o[0]; y = (1 - q[1] / lim) * S / 2 - 28 * o[1]
        dr.text((x - 9, y - 14), k, fill=(20, 20, 20), font=font(30, True))
    return im
hc = hexa.mean(0); lh = np.abs((hexa - hc) @ R.T)[:, :2].max() * 1.4
pb = labelled([(pyr[0], PAL[0]), (pyr[1], PAL[2])], {inv[k]: v for k, v in Xc.items()}, R, lh, hc)
# Goldberg's frame: carry the view by the congruence (least-squares rotation from the 7 matched corners)
P1 = np.array([Xg[k] for k in mp]); P2 = np.array([Xc[mp[k]] for k in mp])
A1, A2 = P1 - P1.mean(0), P2 - P2.mean(0); U, _, Vt = np.linalg.svd(A1.T @ A2); Q = (U @ Vt).T
if np.linalg.det(Q) < 0: Q = (U @ np.diag([1, 1, -1]) @ Vt).T
mir = np.linalg.det(U @ Vt) < 0
ok &= np.allclose(A1 @ Q.T, A2, atol=1e-9) or mir
Rg = R @ Q if not mir else R @ (U @ Vt).T
G6 = np.array(list(Xg.values())); gc = G6.mean(0)
pc = labelled([(G6, PAL[1])], dict(Xg), Rg, lh, gc)
# two copies of 6-II-0 make a parallelepiped (half-turn about the line x = 0, z = h parallel to y; h = 2sp)
h2 = Tg @ np.array([0, 0, 2.0]); Ht = lambda X: np.c_[-X[:, 0], X[:, 1], 2 * h2[2] - X[:, 2]]
G6b = Ht(G6); allp = np.vstack([G6, G6b]); ac = allp.mean(0)
pd = render([(G6, PAL[1]), (G6b, PAL[4])], Rg, np.abs((allp - ac) @ Rg.T)[:, :2].max() * 1.2, ac)
cells = [(pa, '(a) the TRD and two of its', 'trapezoid pyramids, joined at their\ncommon triangular face'),
         (pb, '(b) the TRD hexahedron', "corners named by Goldberg's letters\n(the vanishing lateral edge at C = centre)"),
         (pc, "(c) Goldberg's 6-II-0", 'p, q, s = √3/6, 1/2, √2/2;\nrhombus angle 120° at C'),
         (pd, '(d) two copies of 6-II-0', 'make a parallelepiped\n(Goldberg 1977, §3)')]
sheet(cells, 4, "Corollary 5: the TRD hexahedron is Goldberg's 6-II-0", cell=330, out=OUT)
print('FINAL ok' if ok else 'FINAL FAIL')
