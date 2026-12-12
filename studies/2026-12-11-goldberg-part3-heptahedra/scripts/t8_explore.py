"""7-VIII step 1 (12 Dec 2026; with Claude (Anthropic)): the type-8 family rational in t and its block-2 tiling, float.
Type 8 (Goldberg): 2A + B = 2D + C = 2 pi; EA = AB = BC = CD = 1. Turns: at A by alpha (z = e^{i alpha}), at B by
pi - 2 alpha, at C by gamma, at D by (pi - gamma)/2 (mu^2 = e^{i gamma}). Steps EA = 1, AB = z, BC = -conj z,
CD = -conj(z) mu^2, DE = -i conj(z) mu e; closure z + z^2 - 1 = mu (mu + i e), so mu is parallel to (r, 1 - p) with
W = z + z^2 - 1 = p + i r, and e d5 is quadratic in mu: the pentagon is rational in t (z = (1 - t^2 + 2 i t)/(1 + t^2)).
Block (data/t_block_type8.txt): Q = the mirror copy with its side CD on P's side BC (C -> B, D -> C), listed reversed.
Pairing motions from the recorded corner pairs. Reports: the t-range of convex members (either sign of mu), the group
(each generator: half-turn / glide / translation, axis directions), translations, covolume / area. Float."""
import numpy as np, itertools
def member(t, sg):
    z = complex(1 - t * t, 2 * t) / (1 + t * t)
    W = z + z * z - 1
    m = complex(W.imag, 1 - W.real)
    if abs(m) < 1e-12: return None, 0, 0
    mu = sg * m / abs(m)
    e = (1j * (mu - W * mu.conjugate())).real
    E = -1 + 0j; A = 0j; B = z; C = B - z.conjugate(); D = C - z.conjugate() * mu * mu
    E2 = D + e * (-1j * z.conjugate() * mu)
    return [A, B, C, D, E], e, abs(E2 - E)
def convex(P):
    s = [((P[(k + 1) % 5] - P[k]).conjugate() * (P[m] - P[k])).imag for k in range(5) for m in range(5) if m not in (k, (k + 1) % 5)]
    return 1 if all(x > 0 for x in s) else (-1 if all(x < 0 for x in s) else 0)
runs = {}
for sg in (1, -1):
    for i in range(-3000, 3001):
        t = i / 300
        P, e, cl = member(t, sg)
        if P is None: continue
        if cl > 1e-9: print('closure fails', t, sg, cl); break
        c = convex(P)
        if c != 0 and e > 0: runs.setdefault((sg, c), []).append(t)
for k, v in runs.items(): print('sign mu', k[0], 'orientation', k[1], ': t from', v[0], 'to', v[-1], 'count', len(v))
# ---- block and motions at t = 1/2
def iso(p0, p1, q0, q1, opp):
    f = (lambda z: z.conjugate()) if opp else (lambda z: z)
    a = (q1 - q0) / (f(p1) - f(p0)); return (a, q0 - a * f(p0), opp)
def ap(m, z): return m[0] * (z.conjugate() if m[2] else z) + m[1]
def comp(m, n):
    a, b, o = m; c, d, p = n
    if o: return (a * c.conjugate(), a * d.conjugate() + b, not p)
    return (a * c, a * d + b, p)
t0 = 0.5
P, e, _ = member(t0, 1)
g0 = iso(P[2], P[3], P[1], P[2], True)          # C -> B, D -> C, mirror
Q = [ap(g0, z) for z in P][::-1]
pieces = [P, Q]
recs = [(-1, ((0, 0, 1, 3), (0, 4, 0, 1), (0, 4, 1, 2))), (1, ((0, 2, 0, 3), (0, 3, 0, 2), (0, 3, 1, 1), (0, 4, 1, 0), (1, 0, 0, 4), (1, 1, 0, 3))),
        (-1, ((0, 1, 0, 4), (1, 2, 0, 4), (1, 3, 0, 0))), (1, ((1, 3, 1, 4), (1, 4, 1, 3))), (-1, ((1, 0, 0, 1), (1, 0, 1, 2), (1, 4, 0, 0))),
        (-1, ((0, 0, 1, 4), (0, 1, 1, 0), (1, 2, 1, 0)))]
gens = []
for d, prs in recs:
    src = [pieces[a][p] for a, p, b, q in prs]; dst = [pieces[b][q] for a, p, b, q in prs]
    i1 = next(i for i in range(1, len(src)) if abs(src[i] - src[0]) > 1e-9)
    m = iso(src[0], src[i1], dst[0], dst[i1], d == -1)
    err = max(abs(ap(m, s) - t) for s, t in zip(src, dst))
    kind = ('half-turn' if abs(m[0] + 1) < 1e-9 else 'rotation' if abs(m[0] - 1) > 1e-9 else 'translation') if not m[2] else 'glide/mirror'
    ax = np.angle(m[0]) / 2 if m[2] else None
    print(f'gen {len(gens)}: det {d}, {kind}, fit error {err:.1e}, axis angle {None if ax is None else round(np.degrees(ax) % 180, 4)}')
    gens.append(m)
# words of length <= 4: translations
tr = []
G = [(1 + 0j, 0j, False)]
seen = []
for L in range(4):
    newG = []
    for w in G:
        for g in gens:
            x = comp(g, w); newG.append(x)
            if not x[2] and abs(x[0] - 1) < 1e-9 and abs(x[1]) > 1e-9: tr.append(x[1])
    G = newG
    if len(G) > 20000: break
area = 0.5 * sum((P[k].conjugate() * P[(k + 1) % 5]).imag for k in range(5))
best = None
for u in tr[:300]:
    for v in tr[:300]:
        c = abs((u.conjugate() * v).imag)
        if c > 1e-6 and (best is None or c < best[0] - 1e-9): best = (c, u, v)
print('area', round(area, 6), ' smallest translation cell', round(best[0], 6), ' ratio', round(best[0] / area, 6), best[1:])
lin = sorted({(round(np.angle(g[0]) % (2 * np.pi), 6), g[2]) for g in G[:5000]})
print('linear parts in the group (angle, mirror):', lin[:12])
