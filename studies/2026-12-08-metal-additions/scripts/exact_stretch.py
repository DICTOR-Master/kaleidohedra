# DICTO · dictospheres.com — Step 2, exact for EVERY stretch: the stacking stretched along its axis by s (t = s², the tiling's linear
# image; coordinates unchanged, metric G(t)). For every pair of faces of the two cells and every matching of their corners, the squared
# distances are a0 + a1·t, so the matching is an isometry for all t, for one t, or for none. Then, for the matchings valid for all t,
# the isometry L(t) is a rational function of t (sympy) and "tilted" (L(t) e_z ≠ ±e_z) is decided identically in t, with the finitely
# many t where the status could change listed. With Claude (Anthropic).
# Output: the exceptional t > 0 (other than 1) where extra matchings appear, with what appears; for all other t ≠ 1: 720 placements,
# 288 tilted, all between faces, the 2 per face pair related to the real ones by the face's half-turn.
# Controls: t = 1 is found as exceptional (the in-plane RD rhombi become congruent to the between rhombi, must PASS); the generic count
# equals the exact run at t = 6/5 (exact_key_t6_5.log: 720 / 288); a wrong claim "some t ≠ 1 has fewer than 288 tilted placements among
# the always-valid matchings" must FAIL.
import itertools, sympy as sp
from fractions import Fraction as Fr
from cpx import *
from exact_key import faces_of

ts = sp.Symbol('t', positive=True)
def d2(p, q):
    du, dv, dk = sub(p, q); return (du * du + du * dv + dv * dv, Fr(2, 3) * dk * dk)
FS = {k: faces_of(k, G())[1] for k in ('RD', 'TRD')}
always, special = [], {}
for ka, kb in itertools.product(FS, repeat=2):
    for fa in FS[ka]:
        for fb in FS[kb]:
            f, h = fa['f'], fb['f']
            for r in range(4):
                for rev in (True, False):
                    pi = [((r - i) % 4) if rev else ((r + i) % 4) for i in range(4)]
                    roots = set(); never = False; allt = True
                    for i, j in itertools.combinations(range(4), 2):
                        a, b = d2(h[i], h[j]), d2(f[pi[i]], f[pi[j]])
                        if a == b: continue
                        allt = False
                        if a[1] == b[1]: never = True; break
                        roots.add((b[0] - a[0]) / (a[1] - b[1]))
                    if never: continue
                    if allt: always.append((ka, kb, fa, fb, pi)); continue
                    if len(roots) == 1:
                        t0 = roots.pop()
                        if t0 > 0: special.setdefault(t0, []).append((fa['cls'], fb['cls']))
print('matchings that are isometries for every t: ', len(always), '(each gives at most one placement, far side)')
for t0, lst in sorted(special.items()):
    from collections import Counter
    print(f'   exceptional t = {t0} (s = sqrt({t0})): extra corner matchings {dict(Counter(lst))}')
# symbolic isometry for the always-valid matchings
Gs = sp.Matrix([[1, sp.Rational(1, 2), 0], [sp.Rational(1, 2), 1, 0], [0, 0, sp.Rational(2, 3) * ts]]); Gi = Gs.inv()
V = lambda p: sp.Matrix([sp.Rational(x.numerator, x.denominator) for x in p])
ntot = ntilt = 0; crit = set(); btw_only = True
for ka, kb, fa, fb, pi in always:
    f, h = fa['f'], fb['f']
    e1g, e2g = V(sub(h[1], h[0])), V(sub(h[2], h[0])); e1f, e2f = V(sub(f[pi[1]], f[pi[0]])), V(sub(f[pi[2]], f[pi[0]]))
    ng, nf = Gi * e1g.cross(e2g), Gi * e1f.cross(e2f)
    for eps in (1, -1):
        L = sp.Matrix.hstack(e1f, e2f, eps * nf) * sp.Matrix.hstack(e1g, e2g, ng).inv(); L = sp.simplify(L)
        T = V(f[pi[0]]) - L * V(h[0])
        sideA = (-V(f[0])).T * Gs * nf; sideB = (T - V(f[0])).T * Gs * nf
        prod = sp.simplify(sideA[0] * sideB[0])
        if not prod.is_negative: continue
        if sp.simplify(L.T * Gs * L - Gs) != sp.zeros(3, 3): continue
        ntot += 1; ez = L * sp.Matrix([0, 0, 1])
        up = [sp.simplify(ez[0]), sp.simplify(ez[1]), sp.simplify(ez[2])]
        is_t = not (up[0] == 0 and up[1] == 0 and up[2] in (1, -1))
        if is_t:
            ntilt += 1; btw_only &= fa['cls'] == fb['cls'] == 'btw'
            for e in up[:2]:
                if e != 0: crit |= {r for r in sp.solve(sp.numer(sp.together(e)), ts) if r.is_positive}
print(f'placements valid for every t: {ntot}; tilted identically in t: {ntilt}; all tilted ones between faces: {btw_only}; t where a tilted one could level: {sorted(crit)}')
ok = ntot == 720 and ntilt == 288 and btw_only and Fr(1) in special and not crit
print('control: t = 1 exceptional:', Fr(1) in special, '; generic count = exact t = 6/5 run (720 / 288):', ntot == 720 and ntilt == 288)
print('control (must FAIL): fewer than 288 tilted for some t != 1 among the always-valid matchings:', bool(crit))
print('FINAL ok' if ok else 'FINAL FAIL')
