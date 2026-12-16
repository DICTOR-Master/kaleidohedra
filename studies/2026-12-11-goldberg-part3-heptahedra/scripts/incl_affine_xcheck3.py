"""INDEPENDENT cross-check for the TWO-parameter families 7-IV (fam4(b1, b2)) and 7-V (fam5(c1, c), rational image), target types with a
one-parameter or rigid normal form: 3, 6, 7, 8 (Lean families), 10-13 (incl_7II_inverse.form), 14, 15 (17 Dec 2026; DICTO's doubt
about groups where no member qualified). Same test as incl_affine_xcheck2: ear areas proportional (4 equations in b1, b2, t), common
factors reported as curves and divided out, eliminated by resultants to a polynomial in b1, every real candidate solved back (b2, t)
and tested DIRECTLY at 60 digits (affine map from three corners, the other two compared, det > 0, both strictly convex, similarity =
the member itself, excluded). To compare with INCL-EXACT.md (7-IV, 7-V exhaustive runs). With Claude (Anthropic). Usage: FAM TYPE"""
import sys, itertools, sympy as sp, mpmath as mp
import incl_family as Fm
import incl_7II_inverse as INV
from incl_grid import fam4, fam5
mp.mp.dps = 60
fam_no, Tt = int(sys.argv[1]), int(sys.argv[2])
b1, b2 = sp.symbols('b1 b2', real=True); t = INV.t
def fam_control(x, y):      # POSITIVE CONTROL (fam_no 0): 7-VI member fam6(x) with its first corner moved by (y, 0): at (1/sqrt3, 0) the
    Z = Fm.fam6(x); return [Z[0] + y] + Z[1:]          # recorded type-10 lean must be found, as an isolated point
P = [sp.expand(z) for z in {4: fam4, 5: fam5, 0: fam_control}[fam_no](b1, b2)]
if Tt in (3, 6, 7, 8): Pt = {3: Fm.fam3, 6: Fm.fam6, 7: Fm.fam7, 8: Fm.fam8}[Tt](t); rigid = None
else:
    Pt, sl, extra = INV.form(Tt); rigid = None
    if Tt == 14: rigid = [x for f, _ in sp.factor_list(sp.numer(extra))[1] for x in sp.Poly(f, t).real_roots() if all(sp.N(s_.subs(t, x)) > 0 for s_ in sl)]
    if Tt == 15: rigid = [sp.Integer(0)]
def xy(Z): return [(sp.cancel(sp.re(sp.expand(z))), sp.cancel(sp.im(sp.expand(z)))) for z in Z]
def ears(V): return [sp.cancel((V[i][0]-V[i-1][0])*(V[(i+1) % 5][1]-V[i][1]) - (V[i][1]-V[i-1][1])*(V[(i+1) % 5][0]-V[i][0])) for i in range(5)]
VP = xy(P); EP = ears(VP)
def labellings(V):
    for m in (0, 1):
        W = V if m == 0 else [(x, -y) for x, y in V[::-1]]
        for k in range(5): yield (m, k), W[k:] + W[:k]
def num(V, sub): return [(mp.mpf(sp.N(sp.sympify(x).subs(sub), 70)), mp.mpf(sp.N(sp.sympify(y).subs(sub), 70))) for x, y in V]
def convex(Z):
    d = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
    s = [d(Z[i], Z[j], Z[k]) for i, j, k in itertools.combinations(range(5), 3)]
    return all(x > 1e-40 for x in s) or all(x < -1e-40 for x in s)
def direct(A, B):
    M = mp.matrix([[A[1][0]-A[0][0], A[2][0]-A[0][0]], [A[1][1]-A[0][1], A[2][1]-A[0][1]]])
    N = mp.matrix([[B[1][0]-B[0][0], B[2][0]-B[0][0]], [B[1][1]-B[0][1], B[2][1]-B[0][1]]])
    if abs(mp.det(M)) < 1e-40: return mp.inf, 0, False
    L = N * mp.inverse(M)
    err = max(abs((L * mp.matrix([A[i][0]-A[0][0], A[i][1]-A[0][1]]))[j] - (B[i][j]-B[0][j])) for i in (3, 4) for j in (0, 1))
    if fam_no == 5: L = L * mp.matrix([[1, 0], [0, 1/mp.sqrt(3)]])   # 7-V: from the TRUE member (image y = true y / sqrt3)
    return err, mp.det(L), abs(L[0, 0]-L[1, 1]) < 1e-30 and abs(L[0, 1]+L[1, 0]) < 1e-30
def realroots(expr, x):
    p = sp.Poly(sp.N(sp.expand(expr), 100), x)
    if p.degree() <= 0: return []
    try: rts = p.nroots(n=50, maxsteps=3000)
    except Exception: rts = [sp.sympify(complex(z)) for z in mp.polyroots([mp.mpf(str(sp.re(c))) for c in p.all_coeffs()], maxsteps=5000, extraprec=800)]
    return [sp.re(z) for z in rts if abs(sp.im(z)) < 1e-25]
def strip(polys, keep):
    """factor each, drop factors without any of `keep` (they are constant in the unknowns that matter), return cleaned list"""
    out = []
    for x in polys:
        if sp.expand(x) == 0: continue
        core = sp.Integer(1)
        for h, _ in sp.factor_list(x)[1]:
            if any(h.has(k) for k in keep): core *= h
        if core != 1: out.append(sp.expand(core))
    return out
for lab, Vq in labellings(xy(Pt)):
    Eq = ears(Vq)
    F = [sp.expand(sp.numer(sp.cancel(EP[i]*Eq[0] - EP[0]*Eq[i]))) for i in range(1, 5)]
    tvals = rigid if rigid is not None else None
    if tvals is not None: F = [sp.expand(f.subs(t, tvals[0])) for f in F]
    gens = [b1, b2] + ([] if tvals is not None else [t])
    nz = [sp.Poly(f, *gens) for f in F if f != 0]; g = nz[0]
    for h_ in nz[1:]: g = g.gcd(h_)
    curves = [str(h) for h, _ in sp.factor_list(g.as_expr())[1] if h.has(b1) or h.has(b2)] if g.total_degree() > 0 else []
    if g.total_degree() > 0: F = [sp.quo(sp.Poly(f, *gens), g).as_expr() for f in F]
    if tvals is None:
        R = strip([sp.resultant(F[0], F[j], t) for j in (1, 2, 3)], [b1, b2])
    else: R = strip(F, [b1, b2])
    cands = set(); pairdone = set(); curvecands = []
    if len(R) >= 2:
        for j in range(1, len(R)):
            g2 = sp.gcd(R[0], R[j])
            if g2.has(b1) and g2.has(b2):
                for h, _ in sp.factor_list(g2)[1]:
                    if not (h.has(b1) and h.has(b2)) or h in pairdone: continue
                    pairdone.add(h)
                    if sp.degree(h, b2) > 1:
                        hp = sp.Poly(h, b2)
                        if all(sp.rem(sp.numer(sp.cancel(e)), h, b2) == 0 for e in EP[:1]) or not any(realroots(h.subs(b1, sp.Rational(i, 40)), b2) for i in range(-80, 81)):
                            curves.append(f'pair curve {str(h)[:40]}: no real point for b1 in [-2, 2] or member degenerate on it'); continue
                        Fc = strip([sp.resultant(sp.numer(sp.cancel(f)), h, b2) for f in F], [b1])
                        Hc = sp.Integer(0)
                        if tvals is None and len(Fc) >= 2:
                            Rc = strip([sp.resultant(Fc[0], Fc[j], t) for j in range(1, len(Fc))], [b1])
                            if Rc:
                                Hc = Rc[0]
                                for z in Rc[1:]: Hc = sp.gcd(Hc, z)
                        elif Fc: Hc = Fc[0]
                        if Hc != 0 and sp.expand(Hc).has(b1):
                            for z in realroots(Hc, b1):
                                for y in realroots(h.subs(b1, z), b2): curvecands.append((z, y))
                            curves.append(f'pair curve followed (resultant): {str(h)[:40]}')
                        else:   # sample the curve directly
                            samp = []
                            for i in range(-80, 81, 2):
                                z = sp.Rational(i, 40)
                                for y in realroots(h.subs(b1, z), b2):
                                    A = num(VP, {b1: z, b2: y})
                                    if convex(A): samp.append(float(z))
                            curves.append(f'pair curve {str(h)[:40]}: everything vanishes on it; convex members on it: ' + (str(samp[:5]) + ' (CHECK)' if samp else 'none'))
                        continue
                    if sp.degree(h, b2) == 1:     # follow the curve: b2 = b2(b1), then the system in (b1, t) as for one parameter
                        b2c = sp.solve(h, b2)[0]
                        if any(sp.cancel(e.subs(b2, b2c)) == 0 for e in EP):
                            curves.append(f'pair curve {str(h)[:40]}: an ear of the member vanishes on it (three corners in line: not a convex pentagon)'); continue
                        Fc = strip([sp.numer(sp.cancel(f.subs(b2, b2c))) for f in F], [b1])
                        Hc = sp.Integer(0)
                        if tvals is None and len(Fc) >= 2:
                            gF = Fc[0]
                            for z in Fc[1:]: gF = sp.gcd(gF, z)
                            for k_, _ in sp.factor_list(gF)[1]:      # a common factor in (b1, t) on the curve: a CURVE of solutions? sample it
                                if k_.has(b1) and k_.has(t):
                                    samp = []
                                    for z in [sp.Rational(i, 20) for i in range(-60, 61, 3)]:
                                        for tv in realroots(k_.subs(b1, z), t):
                                            try:
                                                A = num(VP, {b1: z, b2: b2c.subs(b1, z)}); B = num(Vq, {t: tv})
                                                if convex(A) and convex(B):
                                                    err, dt, sim = direct(A, B)
                                                    if err < mp.mpf(10)**-25 and dt > 0: samp.append(('SIM' if sim else 'LEAN', float(z), float(tv)))
                                            except (TypeError, ZeroDivisionError): pass
                                    curves.append(f'COMMON FACTOR on the curve {str(h)[:40]}: {str(k_)[:50]}; convex samples {samp[:4]}' + (' <- CURVE OF LEANS (CHECK)' if any(x[0] == 'LEAN' for x in samp) else ''))
                                    Fc = [sp.quo(z, k_) for z in Fc]
                            Rc = [x for x in strip([sp.resultant(Fc[0], Fc[j], t) for j in range(1, len(Fc))], [b1])]
                            if Rc:
                                Hc = Rc[0]
                                for z in Rc[1:]: Hc = sp.gcd(Hc, z)
                        elif Fc: Hc = Fc[0]
                        if Hc != 0 and sp.expand(Hc).has(b1):
                            for z in realroots(Hc, b1): curvecands.append((z, sp.N(b2c.subs(b1, z), 60)))
                            curves.append(f'pair curve followed: {str(h)[:50]}')
                        elif Hc != 0 and not sp.expand(Hc).has(b1):
                            curves.append(f'pair curve {str(h)[:50]}: no solution on it (the conditions on the curve are inconsistent)')
                        else:
                            samp = [float(z) for z in [sp.Rational(i, 40) for i in range(-80, 81, 2)] if (lambda d: d != 0)(sp.denom(sp.cancel(b2c)).subs(b1, z)) and convex(num(VP, {b1: z, b2: b2c.subs(b1, z)}))]
                            curves.append(f'pair curve {str(h)[:50]}: everything vanishes on it; convex members on it: ' + (str(samp[:5]) + ' (CHECK)' if samp else 'none'))
            A_, B_ = sp.expand(sp.radsimp(sp.quo(R[0], g2))), sp.expand(sp.radsimp(sp.quo(R[j], g2)))
            if A_.has(b2) and B_.has(b2):
                E = sp.expand(sp.radsimp(sp.resultant(A_, B_, b2)))
                for h, _ in sp.factor_list(E)[1]:
                    if h.has(b1): cands |= set(realroots(h, b1))
    verdicts = []
    pts = [(x, y) for x in sorted(cands, key=float) for y in realroots(R[0].subs(b1, x), b2)] + curvecands
    for x, y in pts:
        if True:
            ts = [tvals[0]] if tvals is not None else realroots(F[0].subs({b1: x, b2: y}), t)
            for tv in ts:
                try: A = num(VP, {b1: x, b2: y}); B = num(Vq, {t: tv})
                except TypeError: continue          # a pole of the normal form (not a pentagon)
                if not (convex(A) and convex(B)): continue
                err, dt, sim = direct(A, B)
                if err < mp.mpf(10)**-25 and dt > 0:
                    verdicts.append(('SIMILAR (member itself)' if sim else 'AFFINE IMAGE (a lean)') + f' at (b1, b2) = ({sp.N(x, 10)}, {sp.N(y, 10)}), t = {sp.N(tv, 10)}')
    print(f'7-{ {4: "IV", 5: "V", 0: "CONTROL"}[fam_no] } type {Tt} lab {lab}: ' + (f'CURVES {curves}; ' if curves else '') + f'{len(cands)} candidate b1; ' + ('; '.join(sorted(set(verdicts))) if verdicts else 'no affine image'), flush=True)
print(f'FINAL ok (7-{fam_no} type {Tt})')
