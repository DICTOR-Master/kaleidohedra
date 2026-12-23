"""Part VI (23 Dec 2026): Goldberg's clusters of four pinwheel heptahedra and their halves. Purpose: build 74-74 (four 7-XXVII),
66-92 = 12-VI-0 (four 7-XXIX) and (12)0-68 = 12-VI (four 7-XXIX-1) exactly as convex unions found by fusion.py, compute their
symmetries, and scan the halves swapped by their involutions for 10-XXIII, 10-XIV, 10-XII, 10-XV, 10-XVI, 10-XVII.
With Claude (Anthropic)."""
import sys
from fractions import Fraction as R
from fusion import HP, glue_all, key_of, mirror, poly
from exact_halves import scan
def clusters(key, rep, want):
    e = next(x for x in HP.ENTRIES if x['key'] == key); G = e['G']
    P, _, _ = HP.numeric(e['build'], rep); pts = [tuple(R(x) for x in p) for p in P.pts]
    out = {}
    for VU, FU, pr, img in glue_all(pts, mirror(pts, G), G):
        U = sorted(VU)
        for Q in (mirror(U, G), U):
            for VW, FW, pr2, img2 in glue_all(U, Q, G):
                F_, E_, code = key_of(VW, FW); k = f'{E_} {code}'
                if k in want and k not in out: out[k] = sorted(VW)
    return out, G
res = {}
c, G = clusters('7-XXVII', (R(1, 4), 1), ['20 74-74'])
V = c['20 74-74']; print('74-74 corners (square prism frame):', [tuple(str(x) for x in p) for p in V])
for gold, nm in (('20 10144-48', '10-XXIII'), ('16 143-36', '8-XXXIX'), ('17 1044-208', 'nine faces')):
    h, _ = scan(f'74-74 halves for {nm}', V, G, gold); res[nm] = h
    for n, kind, Vh, Fh in h[:3]: print(f'      {nm} normal', tuple(str(x) for x in n), kind)
c, G = clusters('7-XXIX-1', (R(1, 4), 1, R(1, 2)), ['24 (12)0-68'])
V = c['24 (12)0-68']; print('(12)0-68 from four 7-XXIX-1, corners (triangular frame):', [tuple(str(x) for x in p) for p in V])
for gold, nm in (('20 1072-48', '10-XV'), ('21 1090-3(10)', '10-XVI'), ('20 1153-48', '10-XVII')):
    h, _ = scan(f'(12)0-68 halves for {nm}', V, G, gold); res[nm] = h
    for n, kind, Vh, Fh in h[:3]: print(f'      {nm} normal', tuple(str(x) for x in n), kind)
c, G = clusters('7-XXIX', (R(1, 4), 1), ['21 66-92'])
V = c['21 66-92']; print('66-92 from four 7-XXIX, corners (triangular frame):', [tuple(str(x) for x in p) for p in V])
for gold, nm in (('19 1054-56', '10-XIV'), ('18 1036-64', '10-XII')):
    h, _ = scan(f'66-92 halves for {nm}', V, G, gold); res[nm] = h
print('FINAL ok' if all(res[k] for k in ('10-XXIII', '10-XV', '10-XVI', '10-XVII', '10-XIV', '10-XII')) else 'FINAL some not found')
