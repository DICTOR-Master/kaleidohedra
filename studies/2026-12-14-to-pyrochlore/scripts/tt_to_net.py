"""TO and TT in the truncated octet (cantic cubic honeycomb: TO, TT, CO). DICTO 14 Dec 2026: "so the COs dont count as anything like
pyrochlore or kagome when connecting TO and ... TT network?". Exact. Octet nodes N = 6*(even-sum integer points); octahedra at N+(6,0,0),
tetrahedra at N+-(3,3,3); truncated at a third: TO corners o+perms(+-4,+-2,0), TT corners v_i+(v_j-v_i)/3, CO corners n+perms(+-2,+-2,0).
Checks: (0) the cells fill a repeat cube exactly; (1) every contact kind (face sides, edge, corner) between cell kinds; (2) TO-TT through
hexagons split by TT orientation (up/down) into two diamonds, each TO in both (4+4); the hexagon centres of each split form a pyrochlore
(4 round every TO and 4 round every TT, regular tetrahedra; each centre in exactly two); (3) the same for CO-TT through triangles.
Control: splitting by a wrong rule (the TT's first coordinate mod 12) does not give diamonds. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as F
from collections import Counter, defaultdict
src = open('tt_corners.py').read(); exec(src[:src.index("ok = rank(")])
rsrc = open('resin_pockets.py').read(); exec(rsrc[rsrc.index("def volume(H):"):rsrc.index("vH, VH, fH")])
def add(a, b): return tuple(a[i] + b[i] for i in range(3))
UP = [(-3, -3, -3), (3, 3, -3), (3, -3, 3), (-3, 3, 3)]
def cells_in(R):
    out = []
    for n in itertools.product(range(-R, R + 1, 6), repeat=3):
        if (sum(n) // 6) % 2: continue
        out.append(('CO', n, [add(n, p) for p in signed(perms((2, 2, 0)))]))
        o = add(n, (6, 0, 0)); out.append(('TO', o, [add(o, p) for p in signed(perms((4, 2, 0)))]))
        for sg, tag in ((1, 'TTu'), (-1, 'TTd')):
            t = add(n, (3*sg, 3*sg, 3*sg)); vs = [add(t, tuple(sg*x for x in v)) for v in UP]
            out.append((tag, t, sorted({tuple(a[i] + (b[i] - a[i]) // 3 for i in range(3)) for a in vs for b in vs if a != b})))
    return out
C = cells_in(18)
for c in C: assert len(set(c[2])) == {'CO': 12, 'TO': 24, 'TTu': 12, 'TTd': 12}[c[0]]
H = {}
def planes(c):
    k = (c[0], c[1])
    if k not in H: H[k] = hfaces(c[2])
    return H[k]
vol = {k: volume(planes(next(c for c in C if c[0] == k)))[0] for k in ('CO', 'TO', 'TTu', 'TTd')}
fill = 4*vol['CO'] + 4*vol['TO'] + 4*vol['TTu'] + 4*vol['TTd'] == 12**3
print('volumes', {k: str(v) for k, v in vol.items()}, '; one repeat (12^3) filled exactly:', fill, flush=True)
near = lambda c: max(abs(x) for x in c[1]) <= 6
cent = [c for c in C if near(c)]
contacts = Counter(); nb = defaultdict(list)
for a in cent:
    for b in C:
        if b is a: continue
        if sum((a[1][i] - b[1][i])**2 for i in range(3)) > 200: continue
        V = inter(planes(a) + planes(b)); r = rank(V)
        if r < 0: continue
        kind = {0: 'corner', 1: 'edge', 2: f'{len(V)}-gon', 3: 'OVERLAP'}[r]
        contacts[(a[0], b[0].replace('u', '').replace('d', '') if b[0].startswith('TT') else b[0], kind)] += 1; nb[a[1]].append((b, kind, V))
per = Counter()
for a in cent: per[a[0]] += 1
for k, m in sorted(contacts.items()): print(f'  {k[0]:3s} - {k[1]:3s} by {k[2]:7s}: {m / per[k[0]]:g} per {k[0]}')
nooverlap = not any(k[2] == 'OVERLAP' for k in contacts)
# (2) TO-TT hexagons, split by orientation; (3) CO-TT triangles
def split_check(kind_a, gon, rule):
    good = True; tets = []
    for a in cent:
        if a[0] != kind_a: continue
        hx = [(b, V) for b, k, V in nb[a[1]] if b[0].startswith('TT') and k == gon]
        for tag in ('TTu', 'TTd'):
            S = [(b, V) for b, V in hx if rule(b) == tag]
            if len(S) != 4: good = False; continue
            d = [tuple(b[1][i] - a[1][i] for i in range(3)) for b, V in S]
            dist = {sum((p[i] - q[i])**2 for i in range(3)) for p, q in itertools.combinations(d, 2)}
            good &= len(dist) == 1 and len({sum(x*x for x in v) for v in d}) == 1            # regular tetrahedron of neighbours
            ctr = [tuple(sum(v[i] for v in V) / len(V) for i in range(3)) for b, V in S]
            cd = {sum((p[i] - q[i])**2 for i in range(3)) for p, q in itertools.combinations(ctr, 2)}
            good &= len(cd) == 1                                                              # face centres: regular tetrahedron
    return good
true_rule = lambda b: b[0]
wrong_rule = lambda b: 'TTu' if (b[1][0] // 6) % 2 == 0 else 'TTd'
s2 = split_check('TO', '6-gon', true_rule); s3 = split_check('CO', '3-gon', true_rule); ctrl = split_check('TO', '6-gon', wrong_rule)
# each TT: its 4 hexagons go to 4 TOs (regular tetrahedron), its 4 triangles to 4 COs -> each face centre in exactly two tetrahedra
tt_ok = all(sum(1 for b, k, V in nb[a[1]] if b[0] == 'TO' and k == '6-gon') == 4 and sum(1 for b, k, V in nb[a[1]] if b[0] == 'CO' and k == '3-gon') == 4 for a in cent if a[0].startswith('TT'))
print('TO-TT hexagons: two diamonds by TT orientation, 4+4 per TO, hexagon centres in regular tetrahedra:', s2)
print('CO-TT triangles: the same, 4+4 per CO:', s3, '; every TT: 4 TOs by hexagons, 4 COs by triangles:', tt_ok)
print('control, split by a wrong rule gives diamonds:', ctrl)
print('FINAL ok' if fill and nooverlap and s2 and s3 and tt_ok and not ctrl else 'FINAL FAIL')
