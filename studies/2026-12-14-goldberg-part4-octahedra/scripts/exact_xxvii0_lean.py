"""Part IV (18 Dec 2026). Purpose: check exactly that the piece as the Lean entry defines it (P4Slice27.lean) is Goldberg's:
goldberg8XXVII0 f H h = pin3H f 0 H ∩ hexT h, with Lean's nine corners of pin3H (H = 1, g = 0; Statement.lean pin3HPts) and
Lean's hexagon hexT (mem_hexT: |x| <= 1/2, |x + sqrt3 y| <= 1, |x - sqrt3 y| <= 1, |z| <= h). Must be: h = 1 gives 8-XXVII
(F8 E17 341-1(10)); h = 1 - p gives 8-XXVII-0 (F8 E15 224-36), p the bottom-prism height found by exact_xxvii0.py (2/7, 1/5,
1/11 for f = 1/5, 1/4, 3/10); the Lean piece equals exact_xxvii0.py's A0 (same vertex set). Control: h = 1 - p/2 must not be
224-36. EXACT in Q(sqrt3). With Claude (Anthropic)."""
src = open(__file__.replace('exact_xxvii0_lean.py', 'exact_slice25_26.py')).read(); exec(src[:src.index('res = []')])
S3 = Q3(0, 1)
def lean_pts(f):
    h3 = S3 * f / 2
    return [(1 - 3 * f / 2, h3, Q3(-1)), (3 * f / 2 - Fr(1, 2), h3 - S3 / 2, Q3(-1)), (Z, Z, Z), (Q3(1), Z, Z),
            (1 - 3 * f / 2, -h3, Q3(1)), (Q3(1), Z, Q3(-1)), (1 - 3 * f / 2, h3, Q3(-1)),
            (3 * f / 2 - Fr(1, 2), h3 - S3 / 2, Q3(-1)), (Z, Z, Q3(-1))]
def hexT(h):
    half, one = Q3(Fr(1, 2)), Q3(1)
    return [((one, Z, Z), half), ((-one, Z, Z), half), ((one, S3, Z), one), ((-one, -S3, Z), one),
            ((one, -S3, Z), one), ((-one, S3, Z), one), ((Z, Z, one), h), ((Z, Z, -one), h)]
key = lambda V: {tuple((x.a, x.b) for x in v) for v in V}
allok = True
for f, p in ((Fr(1, 5), Fr(2, 7)), (Fr(1, 4), Fr(1, 5)), (Fr(3, 10), Fr(1, 11))):
    fq = Q3(f); P = [tuple(Q3._c(c) for c in v) for v in lean_pts(fq)]
    same7 = {tuple((x.a, x.b) for x in v) for v in P} == {tuple((x.a, x.b) for x in v) for v in corners(fq, 3)}
    def piece(h):
        Hs = hull_H(P) + hexT(Q3(h)); V = polytope(Hs); F = faces(V, Hs); return V, signature(V, F)
    V27, s27 = piece(1); V0, s0 = piece(1 - p); Vc, sc = piece(1 - p / 2)
    H27 = hull_H(corners(fq, 3)) + [((Q3(1), Z, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), R, Z), Q3(Fr(1, 2))),
                                     ((Q3(Fr(-1, 2)), -R, Z), Q3(Fr(1, 2)))]
    HA0 = H27 + [((Z, Z, Q3(-1)), Q3(1 - p))]; VA0 = polytope(HA0)
    eqA0 = key(V0) == key(VA0)
    ok = same7 and s27 == 'F8 E17 341-1(10)' and s0 == 'F8 E15 224-36' and eqA0 and sc != 'F8 E15 224-36'
    print(f'f = {f}: Lean corners = 7-XXIX corners {same7}; h = 1: {s27}; h = 1 - p = {1 - p}: {s0}, equals A0 {eqA0}; '
          f'control h = 1 - p/2: {sc}{"  ok" if ok else "  FAIL"}')
    allok = allok and ok
print('FINAL ok' if allok else 'FINAL FAIL')
