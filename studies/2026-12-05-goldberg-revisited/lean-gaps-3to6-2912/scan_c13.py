"""Lean gaps Parts III-VI (29 Dec 2026): the Dirichlet region of the 13-I family on a grid of (a, h^2), exact arithmetic:
face neighbours beyond the translation box, number of corners, edges and the face-vertex formula. A computation, not a
proof; it shows where the neighbour list of Gaps36Cell13Id changes. Usage: python3 scan_c13.py. With Claude (Anthropic)."""
import sys
from fdlib import *
exec(open(__file__.replace('scan_c13.py', 'gen_cuts.py')).read().split("out = []")[0])
def cell(a, D):
    p = (a, R(1, 2) - a, R(0)); TX = [a, a - R(1, 2), -a, R(1, 2) - a]; TY = [R(1, 2) - a, a, a - R(1, 2), -a]; PAR = [0, 1, 0, 1]
    oq = lambda k, l, m, n: (l + TX[k], m + TY[k], R(PAR[k] + 2 * n)); qq = lambda v: v[0] ** 2 + v[1] ** 2 + v[2] ** 2 * D
    bn = lambda o: (2 * (o[0] - p[0]), 2 * (o[1] - p[1]), o[2] * 2 * D); bd = lambda o: qq(o) - qq(p)
    cur = [(x, y, z) for x in (a - R(1, 2), a + R(1, 2)) for y in (p[1] - R(1, 2), p[1] + R(1, 2)) for z in (R(-1), R(1))]
    cands = sorted(((k, l, m, n) for k in range(4) for l in range(-2, 3) for m in range(-2, 3) for n in range(-2, 3) if oq(k, l, m, n) != p), key=lambda i: qq(sub(oq(*i), p)))
    nb = []
    for i in cands:
        o = oq(*i)
        if all(dot(bn(o), v) <= bd(o) for v in cur): continue
        cur = clip(cur, bn(o), bd(o))[0]; nb.append(i)
    N, I, nv, nf, E, fsl, vsl, W = counts(cur)
    return tuple(sorted(nb)), nv, nf, E, fmt(fsl) + '-' + fmt(vsl)
rows = {}
for an in range(1, 12):
    for D in [R(1, 100), R(1, 40), R(1, 20), R(1, 10), R(1, 6), R(1, 4), R(1, 2), R(1), R(2)]:
        a = R(an, 24)
        try: r = cell(a, D)
        except Exception as e: r = ('ERR', str(e)[:20])
        rows.setdefault(r[1:], []).append((str(a), str(D)))
for k, v in sorted(rows.items(), key=lambda kv: -len(kv[1])): print(k, len(v), v[:14])
