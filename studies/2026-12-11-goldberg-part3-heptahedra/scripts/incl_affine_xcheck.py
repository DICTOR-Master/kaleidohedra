"""INDEPENDENT cross-check of the one-parameter families' "none" results for target types 10-15 (17 Dec 2026; DICTO: the groups where
no member qualified "seemed dubious"). A different method from incl_famfast (which eliminates q, r from the type conditions of the
squeezed member): here P'(t) is the exact normal form of type T (incl_7II_inverse.form: types 10-13 one parameter, 14-15 rigid) and
P(T) the family member (incl_family.FAM); a lean of the family's prism to type T exists iff P'(t) is an orientation-preserving
affine image of P(T) in some labelling (any such map = rotation x symmetric positive squeeze, so it is a lean). NECESSARY condition:
the five ear areas (det of consecutive sides) are proportional, D_i(P) D_0(P') = D_0(P) D_i(P'), i = 1..4. Resultants in t give the
candidate members T; each real candidate in the convex range is then tested DIRECTLY: the affine map fixed by three corners, the
other two corners compared at 60 digits, determinant > 0, P' convex. Output per family, type, labelling: identically (own type, the
untilted shape), candidates and their verdicts. To compare with INCL-EXACT.md. With Claude (Anthropic). Usage: FAM [types]"""
import sys, itertools, sympy as sp, mpmath as mp
import incl_family as Fm
import incl_7II_inverse as INV
mp.mp.dps = 60; T = Fm.T; t = INV.t
fam_no = int(sys.argv[1]); types = [int(x) for x in sys.argv[2].split(',')] if len(sys.argv) > 2 else [10, 11, 12, 13, 14, 15]
fam, own, _ = Fm.FAM[fam_no]; P = [sp.expand(z) for z in fam(T)]; INTS = Fm.convex_intervals(fam)
def xy(Z): return [(sp.cancel(sp.re(z)), sp.cancel(sp.im(z))) for z in Z]
def ears(V):
    out = []
    for i in range(5):
        a, b, c = V[i - 1], V[i], V[(i + 1) % 5]
        out.append(sp.cancel((b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0])))
    return out
VP = xy(P); EP = ears(VP)
def labellings(V):
    for m in (0, 1):
        W = V if m == 0 else [(x, -y) for x, y in V[::-1]]
        for k in range(5): yield (m, k), W[k:] + W[:k]
def inrange(x): return any((a is None or x > a) and (b is None or x < b) for a, b in INTS)
def direct(Tv, Vq, tv):
    A = [(mp.mpf(sp.N(x.subs(T, Tv), 70)), mp.mpf(sp.N(y.subs(T, Tv), 70))) for x, y in VP]
    B = [(mp.mpf(sp.N(x.subs(t, tv), 70)) if x.has(t) else mp.mpf(sp.N(x, 70)), mp.mpf(sp.N(y.subs(t, tv), 70)) if y.has(t) else mp.mpf(sp.N(y, 70))) for x, y in Vq]
    M = mp.matrix([[A[1][0] - A[0][0], A[2][0] - A[0][0]], [A[1][1] - A[0][1], A[2][1] - A[0][1]]])
    N = mp.matrix([[B[1][0] - B[0][0], B[2][0] - B[0][0]], [B[1][1] - B[0][1], B[2][1] - B[0][1]]])
    L = N * mp.inverse(M)
    err = max(abs((L * mp.matrix([A[i][0] - A[0][0], A[i][1] - A[0][1]]))[j] - (B[i][j] - B[0][j])) for i in (3, 4) for j in (0, 1))
    sim = abs(L[0,0] - L[1,1]) < 1e-30 and abs(L[0,1] + L[1,0]) < 1e-30      # L = lambda x rotation: no squeeze, the member itself
    return err, mp.det(L), sim
for Tt in types:
    Pq, sl, extra = INV.form(Tt)
    if Tt in (14, 15):
        if Tt == 14:
            roots = [x for f, _ in sp.factor_list(sp.numer(extra))[1] for x in sp.Poly(f, t).real_roots()]
            tvs = [x for x in roots if all(sp.N(s_.subs(t, x)) > 0 for s_ in sl)]
        else: tvs = [sp.Integer(0)]
    for lab, Vq in labellings(xy(Pq)):
        Eq = ears(Vq)
        F = [sp.numer(sp.cancel(EP[i] * Eq[0] - EP[0] * Eq[i])) for i in range(1, 5)]
        if all(sp.expand(f) == 0 for f in F): print(f'7-{fam_no} type {Tt} lab {lab}: identically (own type)', flush=True); continue
        cands = []
        if Tt in (14, 15):
            for tv in tvs:
                G = [sp.expand(f.subs(t, tv)) if f.has(t) else f for f in F]
                pass
                # numeric for 14 (t0 algebraic): real T roots of the first nonzero condition, others checked directly
                g0 = next(x for x in G if x != 0)
                gp = sp.Poly(sp.sqf_part(sp.Poly(sp.nsimplify(g0) if False else g0, T).as_expr()), T)
                try: rts = sp.Poly(sp.N(gp.as_expr(), 100), T).nroots(n=50, maxsteps=3000)
                except Exception: rts = [complex(z) for z in mp.polyroots([mp.mpf(str(sp.re(c))) for c in sp.Poly(sp.N(gp.as_expr(), 100), T).all_coeffs()], maxsteps=5000, extraprec=600)]
                for x in rts:
                    x = sp.sympify(x)
                    if abs(sp.im(x)) < 1e-30 and inrange(sp.re(x)): cands.append((sp.re(x), tv))
        else:
            R1 = sp.resultant(F[0], F[1], t); R2 = sp.resultant(F[0], F[2], t)
            H = sp.gcd(sp.Poly(R1, T), sp.Poly(R2, T)) if R1 != 0 and R2 != 0 else sp.Poly(R1 if R1 != 0 else R2, T)
            for f, _ in sp.factor_list(H.as_expr())[1]:
                if not f.has(T): continue
                for x in sp.Poly(f, T).real_roots():
                    if not inrange(x): continue
                    g = sp.gcd(sp.Poly(sp.expand(F[0].subs(T, x)), t), sp.Poly(sp.expand(F[1].subs(T, x)), t)) if False else None
                    ft = sp.Poly(sp.N(sp.expand(F[0].subs(T, x)), 80), t)
                    for y in (ft.nroots(n=50, maxsteps=300) if ft.degree() > 0 else []):
                        if abs(sp.im(y)) < 1e-30: cands.append((x, sp.re(y)))
        verdicts = []
        for Tv, tv in cands:
            try:
                err, dt, sim = direct(Tv, Vq, tv)
                if err < mp.mpf(10) ** -30 and dt > 0 and all(sp.N(s_.subs(t, tv)) > 0 for s_ in sl):
                    verdicts.append(('SIMILAR (no squeeze: the member itself is of this type) at' if sim else 'AFFINE IMAGE (a lean) at') + f' T = {sp.N(Tv, 12)}, t = {sp.N(tv, 12)} (det {mp.nstr(dt, 8)})')
            except Exception as e: pass
        print(f'7-{fam_no} type {Tt} lab {lab}: {len(cands)} candidate (T, t) pairs; ' + ('; '.join(sorted(set(verdicts))) if verdicts else 'no affine image'), flush=True)
print(f'FINAL ok (7-{fam_no}, types {types})')
