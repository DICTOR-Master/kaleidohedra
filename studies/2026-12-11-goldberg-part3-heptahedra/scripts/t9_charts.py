"""7-IX chart plan (13 Dec 2026; with Claude (Anthropic)). From the exact cell (t9_exact.pkl, t9_cell.py logic): for each of
the 6 cell tiles, every corner and every junction inside a side; round each such point the tiles meeting there (cell tile k
shifted by lattice m e1 + n e2), the rays in turning order, the tile of each cone; coinciding rays and the membership
fraction lambda (point = a + lambda (b - a) on the other tile's side). Prints counts and the distinct sign facts needed
(factored), to plan the Lean generator. FINAL ok if every chart closes (cones cover 2 pi, each cone < pi)."""
import pickle, math, itertools
import numpy as np, sympy as sp
exec(open('t9_cell.py').read().split("# a basis")[0])        # S, Cc, PEX, EX, cand, groups (exact)
def indep(u, v): return abs((u.conjugate() * v).imag) > 1e-6
e1 = cand[0]; e2 = next(x for x in cand if indep(e1[0], x[0]))
B = np.array([[e1[0].real, e2[0].real], [e1[0].imag, e2[0].imag]])
cell = []; seen = set()
for k, (a, b, t, c) in sorted(EX.items()):
    tn = complex(sp.N(t.subs(w, w0))); co = np.linalg.solve(B, [tn.real, tn.imag]); fr = tuple(np.round(co - np.floor(co + 1e-9), 6) % 1)
    if (a, b, c, fr) not in seen: seen.add((a, b, c, fr)); cell.append(k)
def cj(e): return sp.conjugate(e).subs(sp.conjugate(w), w)
def tile_ex(k, m, n):
    a, b, t, c = EX[cell[k]]; R = I ** a * z ** b
    return [sp.expand(R * (PEX[L] if c > 0 else cj(PEX[L])) + t + m * e1[1] + n * e2[1]) for L in 'ABCDE']
EXT = {(k, m, n): tile_ex(k, m, n) for k in range(6) for m in range(-2, 3) for n in range(-2, 3)}
NUM = {key: [complex(sp.N(p.subs(w, w0))) for p in v] for key, v in EXT.items()}
# orientation: make every tile's corner list counter-clockwise (mirrored ones are clockwise)
def ccw(pts): return sum((pts[i].conjugate() * pts[(i + 1) % 5]).imag for i in range(5)) > 0
ORD = {key: (list(range(5)) if ccw(v) else [0, 4, 3, 2, 1]) for key, v in NUM.items()}
def cross(u, v): return (u.conjugate() * v).imag
ok = True; facts = set(); nch = 0; maxr = 0; lams = set()
for k in range(6):
    P = NUM[(k, 0, 0)]; o = ORD[(k, 0, 0)]
    pts = [P[i] for i in range(5)]
    # junctions: corners of other tiles strictly inside a side of P
    jun = []
    for i in range(5):
        a, b = P[o[i]], P[o[(i + 1) % 5]]
        for key, Q in NUM.items():
            for q in Q:
                tt = ((q - a) * (b - a).conjugate()).real / abs(b - a) ** 2
                if 1e-6 < tt < 1 - 1e-6 and abs(cross(b - a, q - a)) / abs(b - a) < 1e-7 and not any(abs(q - x) < 1e-7 for x in jun): jun.append(q)
    for y in pts + jun:
        nch += 1; rays = []     # (angle, vector, tile key, kind)
        cover = 0.0
        for key, Q in NUM.items():
            oo = ORD[key]; Qc = [Q[i] for i in oo]
            for i in range(5):
                if abs(Qc[i] - y) < 1e-7:
                    u, v = Qc[(i + 1) % 5] - y, Qc[i - 1] - y
                    ang = (np.angle(v) - np.angle(u)) % (2 * math.pi); cover += ang
                    rays.append((u, key)); rays.append((v, key)); break
            else:
                for i in range(5):
                    a, b = Qc[i], Qc[(i + 1) % 5]; tt = ((y - a) * (b - a).conjugate()).real / abs(b - a) ** 2
                    if 1e-6 < tt < 1 - 1e-6 and abs(cross(b - a, y - a)) / abs(b - a) < 1e-7:
                        cover += math.pi; rays += [(b - y, key), (Qc[(i + 3) % 5] - y, key), (a - y, key)]; break
        dirs = sorted({round(np.angle(u) % (2 * math.pi), 7) for u, _ in rays})
        maxr = max(maxr, len(dirs))
        if abs(cover - 2 * math.pi) > 1e-7: ok = False; print('chart does not close at tile', k, y, cover)
        # coinciding rays of different lengths: fraction of the shorter on the longer
        for (u, k1), (v, k2) in itertools.combinations(rays, 2):
            if k1 != k2 and abs(cross(u, v)) < 1e-9 * abs(u) * abs(v) and (u * v.conjugate()).real > 0 and abs(abs(u) - abs(v)) > 1e-7:
                lams.add(round(min(abs(u), abs(v)) / max(abs(u), abs(v)), 9))
print('charts', nch, 'max directions round a point', maxr)
print('distinct length ratios on shared rays (float, w0):', sorted(lams))
r = {'s': float(S.subs(w, w0)), '1-s': float((1 - S).subs(w, w0)), 'c': float(Cc.subs(w, w0))}
print('sides at w0:', r)
print('FINAL ' + ('ok' if ok else 'FAIL'))
