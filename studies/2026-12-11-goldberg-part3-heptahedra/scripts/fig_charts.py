"""Part III figure (13 Dec 2026; with Claude (Anthropic)): the local charts of Section 3.2, computed from two tilings.
(a) Type 7 at t = 7/20 (frame data/t7_frame.txt, edge-to-edge): one pentagon P; at each corner a small disc split into the
cones of the copies meeting there (chart_cover, corner_cover), each cone in its copy's colour; along each side the copy
across it (edge_chart). (b) James's tiling at w = 1/3 (t9_exact.pkl, not edge-to-edge): one pentagon P; corners of
neighbours that lie inside a side of P are starred (there the neighbour across changes: side_split), and the cones round
a corner of P lying inside a neighbour's side fill a straight angle on that side (strip_chart). Checks: at every corner of P
the cones add up to 360 degrees; every side of P is covered by the sides of its neighbours across it; (a) has no starred
point and (b) has at least one. Writes FIG-p3-charts.png. FINAL ok."""
import sys, math, itertools, numpy as np, sympy as sp
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MP, Wedge
OUT = sys.argv[1]
def cr2(u, v): return u[0] * v[1] - u[1] * v[0]
# ---------- (a) type 7 tiles (as fig_tilings.py)
t = sp.symbols('t', positive=True); d = {}
for line in open('../data/t7_frame.txt'):
    if '=' in line: k, v = line.split('=', 1); d[k.strip()] = v.strip()
tv = sp.Rational(7, 20)
tile0 = [np.array([[float(sp.N(c.subs(t, tv))) for c in sp.sympify(d[X + L], locals={'t': t})] for L in 'ABCDE']) for X in 'PQ']
a = float(sp.N(sp.sympify(d['a'], locals={'t': t}).subs(t, tv))); q0 = float(sp.N(sp.sympify(d['q0'], locals={'t': t}).subs(t, tv)))
sc = 1 / math.sqrt(abs(0.5 * sum(cr2(tile0[0][i], tile0[0][(i + 1) % 5]) for i in range(5))))
tile0 = [T * sc for T in tile0]; gens = [(np.diag([1.0, -1.0]), np.array([a * sc, 0])), (-np.eye(2), np.array([0, 2 * q0 * sc]))]
def inv(m): Mi = np.linalg.inv(m[0]); return (Mi, -Mi @ m[1])
def comp(m, n): return (m[0] @ n[0], m[0] @ n[1] + m[1])
gens += [inv(g) for g in gens]; tilesA = []; front = [(i, (np.eye(2), np.zeros(2))) for i in range(2)]; c0 = tile0[0].mean(0)
while front:
    nf = []
    for i, m in front:
        V = tile0[i] @ m[0].T + m[1]
        if np.linalg.norm(V.mean(0) - c0) > 4.5 or any(np.allclose(np.sort(V, 0), np.sort(W, 0), atol=1e-7) for W in tilesA): continue
        tilesA.append(V); nf += [(i, comp(g, m)) for g in gens]
    front = nf
# ---------- (b) James tiles at w = 1/3 (as fig_james.py)
exec(open('t9_cell.py').read().split("# a basis")[0])
def indep(u, v): return abs((u.conjugate() * v).imag) > 1e-6
e1 = cand[0]; e2 = next(x for x in cand if indep(e1[0], x[0])); WV = sp.Rational(1, 3)
Bm = np.array([[e1[0].real, e2[0].real], [e1[0].imag, e2[0].imag]]); cell = []; seen = set()
for k, (aa, b, tt, c) in sorted(EX.items()):
    tn = complex(sp.N(tt.subs(w, w0))); co = np.linalg.solve(Bm, [tn.real, tn.imag]); fr = tuple(np.round(co - np.floor(co + 1e-9), 6) % 1)
    if (aa, b, c, fr) not in seen: seen.add((aa, b, c, fr)); cell.append(k)
zv = complex(sp.N(z.subs(w, WV))); PJ = {L: complex(sp.N(PEX[L].subs(w, WV))) for L in 'ABCDE'}
E1, E2 = complex(sp.N(e1[1].subs(w, WV))), complex(sp.N(e2[1].subs(w, WV))); tilesB = []
for m_, n_ in itertools.product(range(-2, 3), repeat=2):
    for k in cell:
        aa, b, tt, c = EX[k]; R = (1j) ** aa * zv ** b; tvv = complex(sp.N(tt.subs(w, WV)))
        tilesB.append(np.array([[q.real, q.imag] for q in [R * (PJ[L] if c > 0 else PJ[L].conjugate()) + tvv + m_ * E1 + n_ * E2 for L in 'ABCDE']]))
# ---------- local structure round a pentagon
def onseg(p, a_, b_, tol=1e-7):
    ab = b_ - a_; s = (p - a_) @ ab / (ab @ ab); return -tol < s < 1 + tol and np.linalg.norm(a_ + s * ab - p) < tol, s
def cones_at(p, tiles):
    out = []
    for ti, T in enumerate(tiles):
        for k in range(5):
            if np.linalg.norm(T[k] - p) < 1e-7:
                u, v = T[(k + 1) % 5] - p, T[(k - 1) % 5] - p; out.append((ti, u, v)); break
        else:
            for k in range(5):
                ok_, s = onseg(p, T[k], T[(k + 1) % 5])
                if ok_ and 1e-6 < s < 1 - 1e-6: e = T[(k + 1) % 5] - T[k]; out.append((ti, e, -e)); break
    return out
def angle_of(u, v):                                            # interior angle of the cone between u and v containing the tile
    return math.acos(np.clip(u @ v / np.linalg.norm(u) / np.linalg.norm(v), -1, 1))
def analyse(tiles, pick):
    P = tiles[pick]; info = {'corners': [], 'stars': [], 'sides': []}
    for p in P:
        cs = cones_at(p, tiles); tot = sum(angle_of(u, v) for _, u, v in cs); info['corners'].append((p, cs, tot))
    for k in range(5):
        a_, b_ = P[k], P[(k + 1) % 5]; nbrs = []; cuts = []
        for ti, T in enumerate(tiles):
            if ti == pick: continue
            for j in range(5):
                c_, d_ = T[j], T[(j + 1) % 5]; o1, s1 = onseg(c_, a_, b_); o2, s2 = onseg(d_, a_, b_)
                if o1 and o2:
                    lo, hi = sorted((s1, s2)); lo, hi = max(lo, 0), min(hi, 1)
                    if hi - lo > 1e-6: nbrs.append((ti, lo, hi)); cuts += [x for x in (s1, s2) if 1e-6 < x < 1 - 1e-6]
        cov = sorted((lo, hi) for _, lo, hi in nbrs); reach = 0
        for lo, hi in cov:
            if lo > reach + 1e-6: break
            reach = max(reach, hi)
        info['sides'].append((k, nbrs, reach > 1 - 1e-6)); info['stars'] += [a_ + s * (b_ - a_) for s in cuts]
    return info
ok = True
cA = tile0[0].mean(0); pickA = min(range(len(tilesA)), key=lambda i: np.linalg.norm(tilesA[i].mean(0) - cA))
cB = np.mean(np.vstack(tilesB), 0); pickB = min(range(len(tilesB)), key=lambda i: np.linalg.norm(tilesB[i].mean(0) - cB))
fig, axs = plt.subplots(1, 2, figsize=(15, 7.6))
COL = ['#c9b48a', '#7a8ca0', '#96aa80', '#c48c80', '#a896be', '#78a8aa', '#d6c470', '#a07860', '#b0b0b0', '#6e826e']
for ax, tiles, pick, title, edge2edge in ((axs[0], tilesA, pickA, '(a) type 7, t = 7/20: edge-to-edge', True), (axs[1], tilesB, pickB, "(b) James's tiling, w = 1/3: not edge-to-edge", False)):
    inf = analyse(tiles, pick); P = tiles[pick]
    good = all(abs(tot - 2 * math.pi) < 1e-7 for _, _, tot in inf['corners']) and all(c for *_, c in inf['sides'])
    good &= (len(inf['stars']) == 0) if edge2edge else (len(inf['stars']) > 0); ok &= good
    print(title, 'corner sums (deg)', [round(math.degrees(t_), 6) for *_, t_ in inf['corners']], 'sides covered', [c for *_, c in inf['sides']],
          'starred', len(inf['stars']), 'ok' if good else 'FAIL')
    near = {ti for _, cs, _ in inf['corners'] for ti, _, _ in cs} | {ti for _, nb, _ in inf['sides'] for ti, _, _ in nb}
    cid = {ti: j for j, ti in enumerate(sorted(near - {pick}))}
    for ti, T in enumerate(tiles):
        if np.linalg.norm(T.mean(0) - P.mean(0)) < 3.2:
            ax.add_patch(MP(T, closed=True, fc=COL[cid[ti] % len(COL)] + '55' if ti in cid else '#f2f2f2', ec='#555555', lw=0.7))
    ax.add_patch(MP(P, closed=True, fc='#efe6cf', ec='black', lw=2.4))
    r = 0.16 * math.sqrt(abs(0.5 * sum(cr2(P[i], P[(i + 1) % 5]) for i in range(5))))
    for p, cs, _ in inf['corners']:
        for ti, u, v in cs:
            a1, a2 = math.degrees(math.atan2(u[1], u[0])), math.degrees(math.atan2(v[1], v[0]))
            if (a2 - a1) % 360 > 180 + 1e-9: a1, a2 = a2, a1
            ax.add_patch(Wedge(p, r, a1, a1 + (a2 - a1) % 360, fc=('#efe6cf' if ti == pick else COL[cid[ti] % len(COL)]), ec='black', lw=0.6))
    for k, nb, _ in inf['sides']:
        a_, b_ = P[k], P[(k + 1) % 5]; nrm = np.array([-(b_ - a_)[1], (b_ - a_)[0]]); nrm /= np.linalg.norm(nrm)
        if nrm @ (P.mean(0) - a_) > 0: nrm = -nrm
        for ti, lo, hi in nb:
            x0, x1 = a_ + lo * (b_ - a_), a_ + hi * (b_ - a_); band = np.array([x0, x1, x1 + 0.05 * nrm, x0 + 0.05 * nrm])
            ax.add_patch(MP(band, closed=True, fc=COL[cid[ti] % len(COL)], ec='none'))
    for s_ in inf['stars']: ax.plot(*s_, marker='*', ms=17, color='#8b1a1a', mec='white', mew=0.8, zorder=5)
    cx, cy = P.mean(0); ax.set_xlim(cx - 1.9, cx + 1.9); ax.set_ylim(cy - 1.9, cy + 1.9); ax.set_aspect('equal'); ax.axis('off'); ax.set_title(title, fontsize=14)
fig.tight_layout(rect=[0, 0, 1, 0.95]); fig.savefig(OUT, dpi=170); print("FINAL ok" if ok else "FINAL FAIL")
