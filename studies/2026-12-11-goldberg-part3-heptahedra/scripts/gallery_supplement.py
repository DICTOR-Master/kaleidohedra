# Corners for the 56-piece gallery (Part III Figure): the ten table symbols the 5 Dec study did not build: prisms on types
# 6, 7, 8, 9 (one member each, from t69_explore.member), the halves 7-II-s / 7-II-s-0 (t2s_edges.py pentagon) and
# 7-IX-s / 7-IX-s-0 (t9s_edges.py pentagon), 7-XVIII / 7-XVIII-0 (quarters of the t18_pilot.py cell). Float corners, for
# drawing only; 7-X and 7-X-0 as Goldberg drew them (26 Dec 2026): halves of the right prism on the symmetric type-3 pentagon through its 2-fold axis (Lean goldberg7Xdrawn, goldberg7X0drawn; they replace the 5 Dec house half for 7-X and the earlier type-1 7-X-0); counts checked against the exact scripts (corners/faces/edges). Writes data/gallery_supplement.json.
# With Claude (Anthropic).
import json, itertools, numpy as np, os, sys
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); os.chdir(HERE)
src = open('t69_explore.py').read(); exec(src[:src.index('\ntyp = int(sys.argv[1])')])   # its library part only
def counts(P):
    P = true_corners(P); F = len(planes(P)); return len(P), F, len(P) + F - 2
def clip(P, n, c):            # convex hull of P (corners) cut to n.x <= c
    P = true_corners(P); ns = planes(P); pts = [p for p in P if n @ p <= c + 1e-12]
    on = [{k for k, m in enumerate(ns) if abs(m[:3] @ p + m[3]) < 1e-7} for p in P]
    E = [(i, j) for i, j in itertools.combinations(range(len(P)), 2) if len(on[i] & on[j]) >= 2]   # true edges only
    for i, j in E:
        a, b = n @ P[i] - c, n @ P[j] - c
        if a * b < 0: pts.append(P[i] + (P[j] - P[i]) * a / (a - b))
    Q = np.unique(np.round(np.array(pts), 10), axis=0); Q = Q[ConvexHull(Q).vertices]
    return true_corners(Q)
def planes(P):
    ns = []
    for eq in ConvexHull(P).equations:
        if not any(np.allclose(eq, m, atol=1e-7) for m in ns): ns.append(eq)
    return ns
def true_corners(P):            # drop points inside faces or edges: a corner lies on >= 3 distinct face planes
    ns = planes(P); return np.array([p for p in P if sum(abs(n[:3] @ p + n[3]) < 1e-7 for n in ns) >= 3])
prism = lambda pent, h: np.array([[x, y, 0] for x, y in pent] + [[x, y, h] for x, y in pent], float)
out = {}; ok = True
for typ, sym in ((6, '7-VI'), (7, '7-VII'), (8, '7-VIII'), (9, '7-IX')):
    m = None
    for t in {6: np.linspace(0.55, 1.5, 60), 7: np.linspace(1.7, 3.0, 60), 8: np.linspace(1.6, 3.0, 60), 9: np.linspace(0.3, 2.8, 60)}[typ]:
        try: r = member(typ, t)
        except Exception: r = None
        if r is not None:
            Pn = np.array(r[0]); 
            if len(Pn) == 5 and ConvexHull(Pn).vertices.size == 5: m = Pn; break
    if m is None: ok = False; print('no member', sym); continue
    P = prism(m, 0.8 * np.ptp(m, 0).max()); out[sym] = P
pent2 = [(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)]                       # t2s_edges.py, mirror x = 0
P2 = prism(pent2, 8.0); n2 = lambda k: np.array([-k, 0, 1.0])
out['7-II-s'] = clip(P2, n2(0.25), 4.0)
for k in np.linspace(-2, 2, 161):                                            # a slope through two corners: 9/7/14
    Q = clip(P2, n2(k), 4.0)
    if counts(Q) == (9, 7, 14): out['7-II-s-0'] = Q; break
pent9 = [(-0.5, 0), (0.5, 0), (1, 0.5), (0, 1.5), (-1, 0.5)]                # t9s_edges.py, mirror x = 0
P9 = prism(pent9, 1.0)
out['7-IX-s'] = clip(P9, np.array([-0.25, 0, 1.0]), 0.5)
out['7-IX-s-0'] = clip(P9, np.array([-0.5, 0, 1.0]), 0.5)
def cell(H, a=1.0, u=0.3, v=0.7, p=1.0, q=1.0):                              # t18_pilot.py
    h2 = H / 2; P = [(0, 0, h2 + a), (0, 0, -h2 - a)]
    for c in [(p, 0), (-p, 0), (0, q), (0, -q)]: P += [(c[0], c[1], h2), (c[0], c[1], -h2)]
    for x, y in [(p / 2, q / 2), (-p / 2, -q / 2)]: P += [(x, y, h2 + u), (x, y, -h2 - v)]
    for x, y in [(p / 2, -q / 2), (-p / 2, q / 2)]: P += [(x, y, h2 + v), (x, y, -h2 - u)]
    return np.array(P, float)
for H, sym in ((1.0, '7-XVIII'), (0.0, '7-XVIII-0')):
    C = cell(H); C = C[ConvexHull(C).vertices]
    out[sym] = clip(clip(C, np.array([-1.0, 0, 0]), 0), np.array([0, -1.0, 0]), 0)
def t3half(h, m):                    # Lean goldberg7Xdrawn: prism of height h on t3Pts at e = 1/2 (apex at 0, mirror x = 0), below m x + z = h/2
    s3 = 3 ** 0.5
    return clip(prism([(0, 0), (-0.75, -s3 / 4), (-0.5, -s3 / 2), (0.5, -s3 / 2), (0.75, -s3 / 4)], h), np.array([m, 0, 1.0]), h / 2)
out['7-X'] = t3half(0.6, 1.2); out['7-X-0'] = t3half(0.6, 0.6)                # 7-X: m > h (as drawn, m about 2h); 7-X-0: m = h
want = {'7-X': (10, 7, 15), '7-X-0': (9, 7, 14), '7-VI': (10, 7, 15), '7-VII': (10, 7, 15), '7-VIII': (10, 7, 15), '7-IX': (10, 7, 15), '7-II-s': (10, 7, 15), '7-II-s-0': (9, 7, 14),
        '7-IX-s': (10, 7, 15), '7-IX-s-0': (9, 7, 14), '7-XVIII': (8, 7, 13), '7-XVIII-0': (6, 7, 11)}
for s, w in want.items():
    got = counts(out[s]) if s in out else None; print(s, got, 'expected', w); ok &= got == w
json.dump({s: {'metric_G': [['1', '0', '0'], ['0', '1', '0'], ['0', '0', '1']], 'certificate_data': {'pieces': [[[repr(float(x)) for x in p] for p in P]]}} for s, P in out.items()},
          open(os.path.join(HERE, '..', 'data', 'gallery_supplement.json'), 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
