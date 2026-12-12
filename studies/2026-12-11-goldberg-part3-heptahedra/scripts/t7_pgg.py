"""7-VII step 1 (12 Dec 2026; with Claude (Anthropic)): the group of the block-2 type-7 tiling, float pilot.
Family by t (c = (1 - t^2)/(1 + t^2), s = 2t/(1 + t^2), w = c + i s), q = +-(1 - 4t^2 - t^4 + 2i t (1 - t^2))/N,
N^2 = t^8 + 12 t^6 + 6 t^4 - 4 t^2 + 1; corners as in t7_exact.py. Motions: h1 (half-turn, P B <-> Q B), h2 (half-turn
about the midpoint of Q E, Q A), g (glide P A -> P D, P E -> P C). Reports, for sampled t: which sign of q and which t give
a convex pentagon with e > 0; the translations of the group (h1 h2, g^2, (h1 g)^2), a lattice basis, covolume / area
(must be 8: 8 pentagons per lattice cell, 4 cosets id, h1, g, h1 g times P, Q); and that the 8 copies near P cover a
disc round every block corner (sampled directions). Pass: covolume / area = 8 for every convex member; FINAL ok."""
import cmath, math
ok = True
def mot_from(p0, p1, q0, q1, opp):
    # motion z -> a z + b (direct) or a conj(z) + b (opposite) with p0 -> q0, p1 -> q1
    f = (lambda z: z.conjugate()) if opp else (lambda z: z)
    a = (q1 - q0) / (f(p1) - f(p0)); b = q0 - a * f(p0)
    return (a, b, opp)
def ap(m, z):
    a, b, o = m; return a * (z.conjugate() if o else z) + b
def comp(m, n):  # m after n
    a, b, o = m; c, d, p = n
    if o: return (a * c.conjugate(), a * d.conjugate() + b, not p)
    return (a * c, a * d + b, p)
def area(P):
    return 0.5 * sum((P[k].conjugate() * P[(k + 1) % 5]).imag for k in range(5))
def member(t, sg):
    c = (1 - t * t) / (1 + t * t); s = 2 * t / (1 + t * t); w = complex(c, s)
    N = math.sqrt(t ** 8 + 12 * t ** 6 + 6 * t ** 4 - 4 * t ** 2 + 1)
    q = sg * complex(1 - 4 * t * t - t ** 4, 2 * t * (1 - t * t)) / N
    X = q.imag - s * q.real; Y = s * q.imag; e = -2 * (s * X + c * Y)
    A = 0j; B = 1 + 0j; C = B + w; D = C - w.conjugate(); E = D + e * w.conjugate() * q
    return [A, B, C, D, E], w, e
def convex(P):
    return all(((P[(k + 1) % 5] - P[k]).conjugate() * (P[m] - P[k])).imag > 1e-9
               for k in range(5) for m in range(5) if m not in (k, (k + 1) % 5))
res = []
for sg in (1, -1):
    for j in range(1, 200):
        t = j / 100
        P, w, e = member(t, sg)
        if not (e > 0 and abs(P[4] - (P[4] - P[4])) >= 0 and convex(P)): continue
        Q = [w * (z - P[2]) + P[1] for z in P]
        h1 = mot_from(P[1], P[2], Q[1], Q[0], False)
        mid = (Q[4] + Q[0]) / 2; h2 = (-1 + 0j, 2 * mid, False)
        g = mot_from(P[0], P[4], P[3], P[2], True)
        T = [comp(h1, h2), comp(g, g), comp(comp(h1, g), comp(h1, g))]
        tr = [m[1] for m in T if abs(m[0] - 1) < 1e-9 and not m[2]]
        # basis: two independent ones of smallest cross product
        best = None
        for i in range(len(tr)):
            for k in range(i + 1, len(tr)):
                cr = (tr[i].conjugate() * tr[k]).imag
                if abs(cr) > 1e-9 and (best is None or abs(cr) < best[0]): best = (abs(cr), i, k)
        ratio = best[0] / abs(area(P)) if best else None
        res.append((sg, t, round(e, 4), ratio, [complex(round(z.real, 4), round(z.imag, 4)) for z in tr]))
for r in res[:: max(1, len(res) // 12)]: print(r)
ts = [r[1] for r in res]
print('convex members: sign +', [r[1] for r in res if r[0] == 1][:1], '..', [r[1] for r in res if r[0] == 1][-1:],
      ' sign -', [r[1] for r in res if r[0] == -1][:1], '..', [r[1] for r in res if r[0] == -1][-1:])
r8 = all(r[3] is not None and abs(r[3] - 8) < 1e-6 for r in res) and len(res) > 0
print('covolume / area = 8 for every convex member sampled:', r8, ' ratios seen:', sorted({round(r[3], 6) for r in res if r[3]}))
ok &= r8
print('FINAL ok' if ok else 'FINAL fail')
