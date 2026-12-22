"""Part IV (23 Dec 2026): generate GoldbergRevisited/P4ColJoins.lean: Goldberg's 8-I-1, 8-I-2 (segments of the column over the
regular hexagon between planes carried onto each other by the 60-degree screw, his Fig. 1) and the joins 8-XXII, 8-XXIII, 8-XXII-1,
8-XXIII-1 (two Part III pinwheel pieces 7-XXVIII / 7-XXIX of different heights fused across their quads, as 8-XXI; the -1 forms with
a prism over the quad inserted) fill space. Everything in the triangular frame (u, v, z) -> (u + v/2, sqrt3/2 v, z), so all data are
rational. The tiling proof is the one of gen_hexprisms_lean.py (emit, reused as emit3 with given corners, motions and lattice): far
translates by dual planes, near pairs by face planes, volume by a fan of tetrahedra; every check exact and asserted first.
Column: motions S^(jm) (S = turn by 60 degrees about the axis and rise d), lattice of the hexagon tiling and the rise 6d.
Joins: motions found by search as in gen_join21.py (the n turns about the axis and g after them, g from the hexagonal point group with
z kept or reversed, lifted), lattice found by search among the plane lattices of the needed area. With Claude (Anthropic)."""
import os, sys, itertools, math
from fractions import Fraction as R
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
src = open(os.path.join(here, 'gen_hexprisms_lean.py')).read()
head = src[:src.index('S3 = Q3(0, 1)')]
e0 = head.index('def emit('); e1 = head.index('    info = dict(V=V')
emit_src = head[e0:e1]
k = emit_src.index('    detB = det3(B); NM = len(mots)')
new_head = ('def emit3(pre, title, doc, V, mots, B, frame, GOLD, tdoc):\n'
            "    E = 'hexF' if frame else '(LinearEquiv.refl ℝ Space)'\n"
            '    Hs = hullH3(V)\n    F0 = faces(V, Hs); VOL = volume(V, F0); sig = signature(V, F0)\n'
            '    assert sig == GOLD, (pre, sig)\n')
body = emit_src[k:]
for a, b in (("[Z, Z, Q3(1)]]", "[Z, Z, Q3(Mq[2][2])]]"),
             ("RT = [Q3(tq[0]) + Q3(tq[1]) / 2, Q3(0, R(tq[1]) / 2), Z]", "RT = [Q3(tq[0]) + Q3(tq[1]) / 2, Q3(0, R(tq[1]) / 2), Q3(tq[2])]"),
             ('/-- **the tiling of the prism{" (in the frame)" if frame else ""}**: {NM} motions of the hexagon tiling, columns of period {fr(2 * hh)} -/', '/-- **{tdoc}** -/'),
             ('/-- the lattice: two plane translations of the hexagon tiling and the column period -/', '/-- the lattice of the tiling -/')):
    assert body.count(a) == 1, a; body = body.replace(a, b)
emit3_src = new_head + body + "    W(f'end {pre}\\n')\n    return out, dict(V=V, sig=sig, VOL=VOL, NM=NM, nnear=nnear, ntet=len(pieces), fed=federico(F0))\n"
G = {'__name__': 'gx', '__file__': os.path.join(here, 'gen_hexprisms_lean.py')}
exec(head.replace(emit_src, ''), G)
def hullH3(P0):
    H = []
    for a_, b_, c_ in itertools.combinations(P0, 3):
        n = G['cr']([b_[i] - a_[i] for i in range(3)], [c_[i] - a_[i] for i in range(3)])
        if not any(n): continue
        d = G['dot'](n, a_); sd = [G['dot'](n, p_) - d for p_ in P0]
        if all(x <= 0 for x in sd): pass
        elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
        else: continue
        gm = max(abs(x) for x in n); key = (tuple(R(x) / gm for x in n), R(d) / gm)
        if key not in H: H.append(key)
    return H
G['hullH3'] = hullH3
exec(emit3_src, G)
emit3, polytope, faces, volume, signature, det3, dot, cr, fr, vec = (G[x] for x in ('emit3', 'polytope', 'faces', 'volume', 'signature', 'det3', 'dot', 'cr', 'fr', 'vec'))
def verts(P0): return sorted(polytope(hullH3(P0)))
R60 = [[0, -1], [1, 1]]; R60i = [[1, 1], [-1, 0]]; MREF = [[1, 1], [0, -1]]
m2 = lambda A, B: [[sum(A[i][l] * B[l][j] for l in range(2)) for j in range(2)] for i in range(2)]
ap2 = lambda A, p: (A[0][0] * p[0] + A[0][1] * p[1], A[1][0] * p[0] + A[1][1] * p[1])
def pw(A, n):
    M = [[1, 0], [0, 1]]
    for _ in range(n): M = m2(M, A)
    return M
lift = lambda A, zs=1: [[R(A[0][0]), R(A[0][1]), R(0)], [R(A[1][0]), R(A[1][1]), R(0)], [R(0), R(0), R(zs)]]
def mul3(A, B): return [[sum(A[i][l] * B[l][j] for l in range(3)) for j in range(3)] for i in range(3)]
def comp(f, h): (A, a), (B, b) = f, h; return (mul3(A, B), [sum(A[i][l] * b[l] for l in range(3)) + a[i] for i in range(3)])
def act(f, v): M, t = f; return tuple(sum(M[i][l] * v[l] for l in range(3)) + t[i] for i in range(3))
out_all, infos, wrappers = [], {}, []
# ---- 8-I-1, 8-I-2: Goldberg's Fig. 1 ----
HEX = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)]
phi0 = lambda p: R(p[0]) + R(p[1]) / 2                  # u_0 . (x, y) in the frame
TT_, DD = R(1), R(2)                                    # tilt t and rise d (above the critical spacing)
def phik(p, kk): return phi0(ap2(pw(R60i, kk), p))
for j, pre, gold, nm in ((1, 'p8I1', '8-I-1', 'goldberg8I1'), (2, 'p8I2', '8-I-2', 'goldberg8I2')):
    P0 = [(R(c[0]), R(c[1]), TT_ * phik(c, 0)) for c in HEX] + [(R(c[0]), R(c[1]), j * DD + TT_ * phik(c, j)) for c in HEX]
    assert all(P0[i + 6][2] > P0[i][2] for i in range(6))
    V = verts(P0); assert len(V) == 12
    mots = [(lift(pw(R60, j * m)), [R(0), R(0), j * m * DD]) for m in range(6 // j)]
    B = [(R(2), R(-1), R(0)), (R(1), R(1), R(0)), (R(0), R(0), 6 * DD)]
    doc = (f"Goldberg's {gold} (his Fig. 1): the column over the regular hexagon (corners at distance 1 from the axis), cut by the planes "
           f"P_k : z = k d + t u_k . (x, y), u_k turning by 60 degrees from one plane to the next (t = {TT_}, d = {DD}); the screw S (turn by "
           f"60 degrees, rise d) carries P_k onto P_(k+1), so the segments between P_(jm) and P_(j(m+1)) are the copies S^(jm) of the piece "
           f"between P_0 and P_{j} and fill the column.")
    o, inf = emit3(pre, f"{gold}: the column segment between P_0 and P_{j}", doc, V, mots, B, True, 'F8 E18 2060-(12)',
                   f'the tiling: the copies S^({j}m) of the segment in each column, the columns of the hexagon tiling')
    out_all += o; infos[pre] = inf; wrappers.append((nm, pre, gold, doc))
    print(gold, inf['sig'], 'volume', inf['VOL'], 'motions', inf['NM'], 'near pairs', inf['nnear'], 'tetrahedra', inf['ntet'], 'Federico', inf['fed'], flush=True)
# ---- joins 8-XXII, 8-XXIII (-1) ----
f, H1, H2 = R(1, 4), R(1, 2), R(1)
def pin(n):
    c = (R(1), R(0)); c1 = (R(0), R(1)) if n == 6 else (R(-1), R(1)); cm = ap2(MREF, c1)
    lin = lambda p, q: tuple(x + f * (y - x) for x, y in zip(p, q))
    q1 = lin(c, c1); X = lin(cm, c); q2 = lin(c, cm)
    return [(*q1, R(-1)), (*X, R(-1)), (R(0), R(0), R(0)), (R(1), R(0), R(0)), (*q2, R(1)), (R(1), R(0), R(-1)), (R(0), R(0), R(-1))]
def mir(p): u, v = ap2(MREF, (p[0], p[1])); return (u, v)
def sep_ok(A, Bx):
    for P_, Q_ in ((A, Bx), (Bx, A)):
        for a_, b_, c_ in itertools.combinations(P_, 3):
            n = cr([b_[i] - a_[i] for i in range(3)], [c_[i] - a_[i] for i in range(3)])
            if not any(n): continue
            d = dot(n, a_)
            if all(dot(n, v) <= d for v in P_) and all(dot(n, v) >= d for v in Q_): return True
            if all(dot(n, v) >= d for v in P_) and all(dot(n, v) <= d for v in Q_): return True
    return False
def tiles(V, ms, B):
    latv = lambda x: tuple(sum(x[r] * B[r][i] for r in range(3)) for i in range(3))
    cl = [[act(g_, v) for v in V] for g_ in ms]
    for i_, j_ in itertools.product(range(len(ms)), repeat=2):
        for x in itertools.product(range(-3, 4), range(-3, 4), range(-1, 2)):
            if i_ == j_ and x == (0, 0, 0): continue
            Bx = [tuple(v[q_] + latv(x)[q_] for q_ in range(3)) for v in cl[j_]]; A = cl[i_]
            if any(max(v[q_] for v in A) <= min(v[q_] for v in Bx) or max(v[q_] for v in Bx) <= min(v[q_] for v in A) for q_ in range(3)): continue
            if not sep_ok(A, Bx): return False
    return True
def lattices(area):   # plane lattices (Hermite normal form a, b; 0, c with a c = area) inside the frame grid
    out = []
    for a in range(1, area + 1):
        if area % a: continue
        c = area // a
        for b in range(a): out.append(((R(a), R(0), R(0)), (R(b), R(c), R(0))))
    return out
D6 = [pw(R60, kk) for kk in range(6)] + [m2(pw(R60, kk), MREF) for kk in range(6)]
for n, pre0, gold0, nm0 in ((6, 'p8XXII', '8-XXII', 'goldberg8XXII'), (3, 'p8XXIII', '8-XXIII', 'goldberg8XXIII')):
    for TT in (R(0), R(1, 3)):
        pre = pre0 + ('i' if TT else ''); gold = gold0 + ('-1' if TT else ''); nm = nm0 + ('1' if TT else '')
        P = pin(n)
        L = [(*mir(p), -p[2] * H1 - H1) for p in P]; U = [(*mir(p), p[2] * H2 + H2 + TT) for p in P]
        V = verts(L + U); VOL = volume(V, faces(V, hullH3(V)))
        PER = 2 * H1 + 2 * H2 + 2 * TT
        ROT = [lift(pw(R60, (6 // n) * kk)) for kk in range(n)]
        found = None
        for NM in (2 * n, n):
            ar = NM * VOL / PER
            if ar.denominator != 1: continue
            for Bh in lattices(int(ar)):
                B = [Bh[0], Bh[1], (R(0), R(0), PER)]
                if det3(B) < 0: B = [Bh[1], Bh[0], B[2]]
                if NM == n:
                    ms = [(Rm, [R(0)] * 3) for Rm in ROT]
                    if tiles(V, ms, B): found = (ms, B); break
                    continue
                for th in [(R(0), R(0))] + [(R(a), R(b)) for a in range(-1, 2) for b in range(-1, 2) if (a, b) != (0, 0)]:
                    for M2 in D6:
                        for zs in (-1, 1):
                            for tz in sorted({2 * H2 + TT, TT, 2 * H2 + 2 * TT, H2 + TT, R(0), H1 + H2 + TT, 2 * H1 + TT, H1, H2, H1 + TT, PER / 2} if zs == -1 else {2 * H2 + 2 * TT, H1 + H2 + TT, R(0), PER / 2}):
                                g_ = (lift(M2, zs), [th[0], th[1], tz])
                                ms = [(Rm, [R(0)] * 3) for Rm in ROT] + [comp(g_, (Rm, [R(0)] * 3)) for Rm in ROT]
                                if tiles(V, ms, B): found = (ms, B); break
                            if found: break
                        if found: break
                    if found: break
                if found: break
            if found: break
        if not found and n == 3:   # two kinds besides the turns: g1 (as for 8-XXII) and the half-turn g2 about a vertical axis (opposite triangles)
            ar = 4 * n * VOL / PER
            R180 = pw(R60, 3)
            TZ = lambda zs: sorted({2 * H2 + TT, TT, 2 * H2 + 2 * TT, H2 + TT, R(0), H1 + H2 + TT, 2 * H1 + TT, H1, H2, H1 + TT, PER / 2} if zs == -1 else {2 * H2 + 2 * TT, H1 + H2 + TT, R(0), PER / 2})
            for th2 in [(R(a), R(b)) for a in range(-1, 2) for b in range(-1, 2) if (a, b) != (0, 0)]:
                g2 = (lift(R180), [th2[0], th2[1], R(0)])
                for Bh in lattices(int(ar)) if ar.denominator == 1 else []:
                    B = [Bh[0], Bh[1], (R(0), R(0), PER)]
                    if det3(B) < 0: B = [Bh[1], Bh[0], B[2]]
                    for M2 in D6:
                        for zs in (-1, 1):
                            for tz in TZ(zs):
                                g1 = (lift(M2, zs), [R(0), R(0), tz])
                                base = [(Rm, [R(0)] * 3) for Rm in ROT]
                                ms = base + [comp(g1, x) for x in base] + [comp(g2, x) for x in base] + [comp(g2, comp(g1, x)) for x in base]
                                if tiles(V, ms, B): found = (ms, B); break
                            if found: break
                        if found: break
                    if found: break
                if found: break
        assert found, ('no motion set found', gold)
        ms, B = found
        GOLD = 'F8 E16 1052-28' if TT else 'F8 E14 125-44'
        doc = (f"Goldberg's {gold}: two pieces of Part III's {'7-XXVIII' if n == 6 else '7-XXIX'} (f = {f}) of heights {2 * H1} and {2 * H2}, "
               f"the second mirrored, joined across their quadrilaterals{', with a prism of height ' + fr(TT) + ' over the quadrilateral inserted' if TT else ''}; "
               f"{len(ms)} motions (the {n} turns about the axis{' and a second kind' if len(ms) > n else ''}) and the lattice found by an exact search.")
        o, inf = emit3(pre, f'{gold}: a join of two pinwheel pieces', doc, V, ms, B, True, GOLD,
                       f'the tiling: {len(ms)} motions and the lattice of the search')
        out_all += o; infos[pre] = inf; wrappers.append((nm, pre, gold, doc))
        print(gold, inf['sig'], 'volume', inf['VOL'], 'motions', inf['NM'], 'lattice', B, 'near pairs', inf['nnear'], 'tetrahedra', inf['ntet'], 'Federico', inf['fed'], flush=True)
hdr = '''module

public import GoldbergRevisited.P4HexPrisms

@[expose] public section

/-!
# Goldberg's 8-I-1, 8-I-2 and the joins 8-XXII, 8-XXIII, 8-XXII-1, 8-XXIII-1 fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981): Fig. 1 (the column over the regular hexagon cut by planes
turning by 60 degrees: 8-I-1, 8-I-2) and Section 6 (joins of two pinwheel pieces of different heights: 8-XXII, 8-XXIII, and with a
prism inserted 8-XXII-1, 8-XXIII-1). One member each, in the triangular frame. Generated by `scripts/gen_coljoins_lean.py` of the
Part IV study.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

'''
tail = ''
for nm, pre, gold, doc in wrappers:
    tail += f'''/-- **Goldberg's {gold} fills space** (one member; the corners in the triangular frame) -/
def {nm} : Set Space := hexF '' {pre}Prism

theorem {nm}_fillsSpace : FillsSpace {nm} := {pre}_fillsSpace'

'''
txt = hdr + '\n'.join(out_all) + '\n' + tail + 'end GoldbergRevisited\n'
open('P4ColJoins.lean', 'w').write(txt)
print('written P4ColJoins.lean,', txt.count('\n'), 'lines')
ok = 'sorry' not in txt and all(f'theorem {nm}_fillsSpace' in txt for nm, _, _, _ in wrappers) and len(wrappers) == 6
print('FINAL ok (module written; tiling, covolume and fan asserts passed)' if ok else 'FINAL FAIL')
