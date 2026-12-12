"""7-VI step 1 (13 Dec 2026; with Claude (Anthropic)): the type-6 family rational in t and its block-2 tiling, float.
Type 6 (Goldberg): A + B + D = 2 pi, A = 2C (so C + E = pi); EA = AB = DE = 1, BC = CD = c. With w = e^{i C}
(w = (1 - t^2 + 2 i t)/(1 + t^2)): steps EA = 1, AB = -conj(w)^2, BC = c v, CD = -c v conj(w), DE = conj(w); closure gives
c v = (conj(w)^2 - conj(w) - 1)/(1 - conj(w)), so every corner is rational in t: E = -1, A = 0, B = -conj(w)^2,
C = B + c v, D = C - c v conj(w).
The tiling common to all five members of the block search (data/t_block_keys_6_2.pkl; key with block (0, 3, 0): a direct
copy Q with its side AB on P's side DE; in member 4 recorded as (0, 0, 3), the same block with P and Q swapped).
Reports: convex t-range, the six motions (kind, axis), translations, covolume / area. Float."""
import numpy as np, pickle, sys
def member(t):
    w = complex(1 - t * t, 2 * t) / (1 + t * t); wb = w.conjugate()
    cv = (wb * wb - wb - 1) / (1 - wb)
    E = -1 + 0j; A = 0j; B = -wb * wb; C = B + cv; D = C - cv * wb
    return [A, B, C, D, E], abs(D + wb - E)
def convex(P):
    s = [((P[(k + 1) % 5] - P[k]).conjugate() * (P[m] - P[k])).imag for k in range(5) for m in range(5) if m not in (k, (k + 1) % 5)]
    return 1 if all(x > 0 for x in s) else (-1 if all(x < 0 for x in s) else 0)
runs = {}
for i in range(-20000, 20001):
    t = i / 1000
    if abs(t) < 1e-12: continue
    P, cl = member(t)
    assert cl < 1e-9, (t, cl)
    c = convex(P)
    if c: runs.setdefault(c, []).append(t)
for k, v in runs.items(): print('orientation', k, ': t from', v[0], 'to', v[-1], 'count', len(v))
def iso(p0, p1, q0, q1, opp):
    f = (lambda z: z.conjugate()) if opp else (lambda z: z)
    a = (q1 - q0) / (f(p1) - f(p0)); return (a, q0 - a * f(p0), opp)
def ap(m, z): return m[0] * (z.conjugate() if m[2] else z) + m[1]
def comp(m, n):
    a, b, o = m; c, d, p = n
    if o: return (a * c.conjugate(), a * d.conjugate() + b, not p)
    return (a * c, a * d + b, p)
d = pickle.load(open(sys.argv[1], 'rb'))
key = next(K for K in d['per'][0] if K[0] == ((0, 3, 0, False),) and min(x[0] for x in K[1]) == -1)
print('key', key)
ori = runs.get(1) or runs.get(-1)
t0 = ori[len(ori) // 2]
P, _ = member(t0)
if convex(P) < 0: P = [z.conjugate() for z in P]       # anticlockwise
g0 = iso(P[0], P[1], P[4], P[3], False)             # Q's AB onto P's DE, reversed (Q A -> P E, Q B -> P D)
Q = [ap(g0, z) for z in P]
pieces = [P, Q]
gens = []
for dd, prs in sorted(key[1]):
    src = [pieces[a][p] for a, p, b, q in prs]; dst = [pieces[b][q] for a, p, b, q in prs]
    i1 = next(i for i in range(1, len(src)) if abs(src[i] - src[0]) > 1e-9)
    m = iso(src[0], src[i1], dst[0], dst[i1], dd == -1)
    err = max(abs(ap(m, s) - u) for s, u in zip(src, dst))
    kind = ('glide/mirror' if m[2] else 'half-turn' if abs(m[0] + 1) < 1e-9 else 'translation' if abs(m[0] - 1) < 1e-9 else 'rotation')
    print(f'gen {len(gens)}: det {dd}, {kind}, fit {err:.1e}, ' + (f'axis {np.degrees(np.angle(m[0]) / 2) % 180:.4f}' if m[2] else ''))
    gens.append(m)
tr = []; G = [(1 + 0j, 0j, False)]
for L in range(4):
    G = [comp(g, w_) for w_ in G for g in gens]
    tr += [x[1] for x in G if not x[2] and abs(x[0] - 1) < 1e-9 and abs(x[1]) > 1e-9]
area = 0.5 * sum((P[k].conjugate() * P[(k + 1) % 5]).imag for k in range(5))
best = None
for u in tr[:400]:
    for v in tr[:400]:
        c = abs((u.conjugate() * v).imag)
        if c > 1e-6 and (best is None or c < best[0] - 1e-9): best = (c, u, v)
print('t0', t0, 'area', round(area, 6), ' cell', round(best[0], 6), ' ratio', round(best[0] / area, 6), best[1:])
print('linear parts:', sorted({(round(np.degrees(np.angle(g[0])) % 360, 4), g[2]) for g in G[:20000]}))
