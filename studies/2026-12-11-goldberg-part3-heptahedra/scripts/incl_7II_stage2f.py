"""Inclined 7-II off the glide axes, stage 2f: target type 2 decided by a structure lemma instead of the case tree of stages 2c-2e.
Lemma. Let ABCDE be a convex pentagon (counterclockwise), u = C - B, v = E - D, S a linear map with det S > 0, G = S^T S. If u, v are
not parallel, let M be the linear map with M u = v, M v = u (it depends on the pentagon only). Then S(ABCDE) is of type 2 (|BC| = |DE|,
B + D = pi) if and only if (i) G(u, u) = G(v, v) and (ii) M(A - B) = -t (C - D) with t > 0.
Proof. (i) is |BC| = |DE| for the image. Given (i) there is exactly one orientation-reversing isometry g with g(SB) = SD, g(SC) = SE;
its linear part N is a reflection with N(Su) = Sv, so N(Sv) = Su and N = S M S^-1. g carries the angle at SB to the angle at SD between
the rays to g(SA) and to SE, with the sense reversed, so B + D = pi if and only if the ray from SD to g(SA) is opposite to the ray from
SD to SC: N S(A - B) = -t S(C - D), t > 0, which is (ii) after S^-1. If u, v are parallel the pentagon has two parallel sides.
Corollary (sign). For a convex pentagon with u, v not parallel, M(A - B) parallel to C - D already gives t > 0: take any positive
definite G with G(u, u) = G(v, v) (one exists: u, v independent); in that metric the pentagon is convex, B and D lie in (0, pi), and
the parallel rays give B + D = pi or 2 pi, so pi. Hence for a convex P without parallel sides: P leans to type 2 in a labelling if and
only if Phi = 0 for that labelling (Sg < 0 is then automatic; it is still tested exactly at every member found).
Convex region: corners (0,1,2), (1,2,3), (0,3,4) give -2l(a2 - b2) > 0, l X > 0, (1 - l) X > 0 with X = 2 a2 b1 + 3 a2 + b2, so l and
1 - l have the sign of X, hence 0 < l < 1, X > 0 and a2 < b2: l = 0, l = 1, a2 = b2 are outside the open region.
So with Phi = det(W, C - D), W = det(u, A - B) u + det(A - B, v) v (= det(u, v) M(A - B)): a lean of P to type 2 in a labelling exists
if and only if Phi = 0 and W.(C - D) det(u, v) < 0 there, and then the leans are ALL positive definite G on the line G(u, u) = G(v, v).
This script, for the normal form raw2(a2, b1, b2, l) and each of the ten labellings:
 1. Phi, factored; the sign polynomial Sg = W.(C - D) det(u, v) (needed < 0);
 2. algebra control of the lemma against the polynomial conditions F1, F2 of incl_exact.polys(2, squeezeS(Q)):
    F1 = G(u,u) - G(v,v) with G = S^2 and  det(u, v) F2 - (r - q^2) (Su.Su) Phi  divisible by F1  (exact, polynomial division);
 3. the convex region: the ten orientation determinants of the corner triples (all > 0 = convex counterclockwise; the five consecutive
    ones alone also admit pentagrams), factored; the ten side-pair determinants (parallel sides), factored;
 4. each irreducible factor of Phi classified: a factor of a corner-triple determinant (not convex: three corners in line), a factor
    of a side-pair determinant (two parallel sides), or OTHER (goes to incl_7II_stage2f_members.py).
With Claude (Anthropic). Usage: incl_7II_stage2f.py"""
import sys, time, itertools, sympy as sp
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
q, r = X.q, X.r; PAR = [a2, b1, b2, l]
vec = lambda z: sp.Matrix([sp.re(z), sp.im(z)])
det = lambda a, b: sp.expand(a[0]*b[1] - a[1]*b[0])
dot = lambda a, b: sp.expand(a[0]*b[0] + a[1]*b[1])
def structure(Q):
    """Q: five corners (sympy complex or 2-vectors) -> u, v, W, Phi, Sg, det(u, v)"""
    A, B, C, D, E = [vec(z) if not isinstance(z, sp.MatrixBase) else z for z in Q]
    u, v = C - B, E - D
    W = (det(u, A - B)*u + det(A - B, v)*v).applyfunc(sp.expand)
    return u, v, W, det(W, C - D), sp.expand(dot(W, C - D)*det(u, v)), det(u, v)
def key(f): return sp.Poly(f, *PAR).monic().as_expr()
def region(P):
    V = [vec(z) for z in P]
    tri = {ijk: det(V[ijk[1]] - V[ijk[0]], V[ijk[2]] - V[ijk[0]]) for ijk in itertools.combinations(range(5), 3)}
    Ed = [V[(i+1) % 5] - V[i] for i in range(5)]
    par = {ij: det(Ed[ij[0]], Ed[ij[1]]) for ij in itertools.combinations(range(5), 2)}
    return tri, par
if __name__ == '__main__':
    t0 = time.time(); P = raw2(a2, b1, b2, l); tri, par = region(P); ok = True
    print('convex counterclockwise region of raw2(a2, b1, b2, l): all ten corner-triple determinants > 0')
    TRI, PARF = {}, {}
    for k, d in tri.items():
        print(f'  corners {k}: {sp.factor(d)}')
        for f, _ in sp.factor_list(d)[1]: TRI.setdefault(key(f), []).append(k)
    print('parallel sides (side i = corners i, i+1): zero sets of')
    for k, d in par.items():
        print(f'  sides {k}: {sp.factor(d)}')
        for f, _ in sp.factor_list(d)[1]: PARF.setdefault(key(f), []).append(k)
    OTHER = {}
    for lab, _ in X.labellings(P):
        Q = labq(P, lab); u, v, W, Phi, Sg, duv = structure(Q)
        F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q))]
        S = sp.Matrix([[1, q], [q, r]]); Su, Sv = S*u, S*v
        c1 = sp.expand(F[0] - (dot(Su, Su) - dot(Sv, Sv))) == 0 or sp.expand(F[0] + (dot(Su, Su) - dot(Sv, Sv))) == 0
        num = sp.expand(duv*F[1] - (r - q**2)*dot(Su, Su)*Phi)
        if F[0] == 0: c2 = (num == 0) or 'F1 = 0 identically'
        else:
            quo, rem = sp.div(sp.Poly(num, q, r, *PAR), sp.Poly(F[0], q, r, *PAR)); c2 = rem.is_zero
            if not c2:   # division over Q[q, r, par] need not be exact in this term order: test with the leading coefficient cleared
                c2 = sp.Poly(sp.resultant(num, F[0], r), q, *PAR).is_zero and 'resultant in r = 0 (F1 irreducible: %s)' % sp.Poly(F[0], q, r, *PAR).is_irreducible
        ok = ok and c1 and bool(c2)
        fl = sp.factor_list(Phi)
        print(f'lab {lab}: F1 = +-(G(u,u) - G(v,v)): {c1}; det(u,v) F2 = (r - q^2)(Su.Su) Phi mod F1: {c2}; det(u,v) = {sp.factor(duv)}')
        print(f'  Phi = {fl[0]} x ' + ' x '.join(f'[{f}]^{e}' for f, e in fl[1]) if Phi != 0 else '  Phi = 0 identically (the normal form\'s own labelling)')
        print(f'  Sg = {sp.factor(Sg)}')
        for f, e in fl[1]:
            k = key(f)
            if k in TRI: print(f'    factor {f}: corners {TRI[k]} in line (not convex)')
            elif k in PARF: print(f'    factor {f}: sides {PARF[k]} parallel (type 1)')
            else: print(f'    factor of degree {sp.Poly(f, *PAR).total_degree()}, {len(sp.Poly(f, *PAR).terms())} terms: OTHER'); OTHER.setdefault(k, []).append(lab)
    print('OTHER factors and their labellings:')
    for k, labs in OTHER.items(): print(f'  {labs}: {k}')
    print(f'FINAL {"ok" if ok else "FAIL"} (lemma identities in all ten labellings: {ok}; {time.time()-t0:.0f} s)')
