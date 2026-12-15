# Exact pilot (DICTO 15 Dec 2026, "yes start the exact pilot"): for ONE exact member of a Goldberg type, prove that no squeeze
# M = I - (1 - lam) n n^T (0 < lam < 1, n a unit direction) makes it a pentagon of any of the fifteen tiling types (Wikipedia's
# conditions, as in incl_all15.py wres; Rao 2017 states the list complete). Every condition is replaced by a polynomial consequence
# (side equalities as squared lengths; side sums squared twice; an angle condition sum c_i A_i = theta by Im(prod w_i^{c_i})^q = 0
# with q theta a multiple of pi, w_i = (P_{i-1} - P_i) conj(P_{i+1} - P_i), so e^{i A_i} = w_i/|w_i|). If the Groebner basis of these
# polynomials, with s (1 - lam) lam - 1 = 0 added (lam not 0 or 1), is {1}, there is no complex solution, so no squeeze works: an exact
# impossibility for this member, target type and labelling. One chart covers every direction: n = (1-u^2, 2u)/(1+u^2), u = tan(phi/2),
# gives every phi in (-pi, pi); phi = pi is n = (-1, 0), the same squeeze as n = (1, 0) (u = 0).
# Control: the member's own type WITHOUT the lam != 1 condition must NOT give {1} (lam = 1 solves it). Usage: incl_exact.py GTYPE  -> prints per target type the labellings not excluded; FINAL ok if controls pass.
import sys, time, itertools
import sympy as sp

u, lam, s = sp.symbols('u lam s', real=True)
q, r = sp.symbols('q r', real=True)
I = sp.I

def lean8(t):
    t = sp.Rational(t)
    pts = [(t**4-12*t**2+3, -6*t**3-6*t), (-t**4-8*t**2+9, 2*t**3+2*t), (t**4+4*t**2+3, 2*t**3+18*t),
           (-t**4-4*t**2-3, -2*t**3+14*t), (-t**4-20*t**2-3, -2*t**3-2*t)]
    P = [sp.Integer(x) * 0 + x + I * y for x, y in pts]
    area2 = sum(sp.im(sp.conjugate(P[i]) * P[(i + 1) % 5]) for i in range(5))
    return P if area2 > 0 else P[::-1]

DOM = {}
def ccw(pts):
    P = [sp.nsimplify(x) + I * sp.nsimplify(y) for x, y in pts]
    area2 = sum(sp.im(sp.conjugate(P[i]) * P[(i + 1) % 5]) for i in range(5))
    return P if area2 > 0 else P[::-1]
R_ = sp.Rational
def lean2(a2, b1, b2, l):   # t2A..t2E of the Part III entry
    return ccw([(0, a2), (b1, b2), (b1 - l*(2 + b1), b2 + l*(a2 - b2)), (-1, -a2), (b1 - l*(2 + b1) + 1, -(b2 + l*(a2 - b2)))])
def lean4(b1, b2):          # t4Pts at height 0
    return ccw([(0, 0), (b1, b2), (1, 0), (b2 + 1, 1 - b1), (-b2, b1)])
def lean6(t):
    return ccw([(2*t**5 - 28*t**3 + 2*t, t**6 - 15*t**4 - 49*t**2 - 1), (-2*t**5 + 28*t**3 - 2*t, -3*t**6 - 55*t**4 - 21*t**2 - 1),
                (-2*t**5 + 28*t**3 - 2*t, -t**6 - 17*t**4 + 17*t**2 + 1), (-6*t**5 - 44*t**3 - 6*t, t**6 + 17*t**4 - 17*t**2 - 1),
                (-18*t**5 - 52*t**3 - 2*t, -3*t**6 - 7*t**4 - 37*t**2 - 1)])
def lean7(t):
    return ccw([(t**6 - 29*t**4 + 3*t**2 + 1, -t**7 - 15*t**5 - 11*t**3 + 3*t), (7*t**6 - 19*t**4 + 5*t**2 - 1, t**7 - 9*t**5 - 5*t**3 + 5*t),
                (-3*t**6 - 25*t**4 + 7*t**2 - 3, -t**7 + t**5 + 5*t**3 + 3*t), (-t**6 - 35*t**4 - 3*t**2 - 1, t**7 + 15*t**5 + 11*t**3 - 3*t),
                (-t**6 - 19*t**4 + 13*t**2 - 1, t**7 - t**5 - 5*t**3 - 3*t)])
def lean9(w):               # t9P0A..E (James's pentagon)
    X = -w**10 + 2*w**9 - 3*w**8 + 8*w**7 - 2*w**6 + 12*w**5 + 2*w**4 + 8*w**3 + 3*w**2 + 2*w + 1
    return ccw([(X, 0), (6*w**9 - 8*w**8 - 8*w**7 - 8*w**6 - 28*w**5 + 8*w**4 - 8*w**3 + 8*w**2 + 6*w, -4*w**9 - 16*w**8 - 16*w**6 + 8*w**5 + 16*w**4 + 16*w**2 - 4*w),
                (8*w**9 + 8*w**8 + 8*w**6 - 16*w**5 - 8*w**4 - 8*w**2 + 8*w, w**10 + 4*w**9 - 13*w**8 - 14*w**6 - 8*w**5 + 14*w**4 + 13*w**2 + 4*w - 1),
                (0, X), (0, 0)])
S3 = sp.sqrt(3)
def lean3(e):               # t3Pts at height 0
    return ccw([(0, 0), (e/2 - 1, -S3*e/2), (-R_(1, 2), -S3/2), (R_(1, 2), -S3/2), (e/2 + R_(1, 2), S3*e/2 - S3/2)])
def lean5(c1, c2):          # t5Pts at height 0
    return ccw([(0, 0), (R_(1, 2), -S3/2), (c1, c2), (3*c1/2 - S3*c2/2 - 1, S3*c1/2 + 3*c2/2), (1, 0)])
# Goldberg type -> (exact member from the Part III Lean entry, its own Wikipedia type); members as in t2_member ... t9_member
MEMBERS = {2: (lambda: lean2(1, R_(-1, 2), 3, R_(1, 2)), 2), 4: (lambda: lean4(R_(2, 3), R_(-1, 4)), 4), 6: (lambda: lean6(R_(1, 2)), 6),
           3: (lambda: lean3(R_(1, 3)), 3), 5: (lambda: lean5(R_(9, 10), R_(-3, 4)), 5),
           7: (lambda: lean7(R_(1, 4)), 7), 8: (lambda: lean8(sp.Rational(1, 2)), 8), 9: (lambda: lean9(R_(1, 3)), 10)}

def squeezeS(P):
    """P' = S P, S = [[1, q], [q, r]], r > q^2: up to a similarity every affine image of P (the conditions are similarity-invariant);
    q = 0, r = 1 is P itself. Corners linear in q, r."""
    return [sp.expand(sp.re(z) + q*sp.im(z)) + I*sp.expand(q*sp.re(z) + r*sp.im(z)) for z in P]

def classifyS(F):
    """Exact: 'none' if no real S = [[1, q], [q, r]] with r > q^2, S != I, satisfies the polynomial consequences F (Groebner basis {1}
    after r - q^2 != 0 is added, or every real solution of a zero-dimensional basis has r <= q^2 or is S = I); 'identity only' if the
    identity is the only admissible solution; 'CANDIDATE' with the solutions if an admissible real S exists (then the true conditions
    must be checked); 'curve' if the solution set is not finite (handled separately)."""
    G = sp.groebner([sp.expand(f) for f in F if sp.expand(f) != 0] + [s*(r - q**2) - 1], s, q, r, order='lex', **DOM)
    if G.exprs == [1]: return 'none', G
    if not G.is_zero_dimensional:
        ur = [g for g in G.exprs if sp.Poly(g, s, q, r).free_symbols <= {r} and sp.Poly(g, s, q, r).degree(r) > 0]
        if not ur: return 'curve', G
        adm = []
        for r0 in sp.Poly(ur[0], r).real_roots():         # exact real roots of a polynomial in r alone
            if not (r0 > 0): continue                      # r > q^2 >= 0 needed
            H = sp.groebner([sp.expand(g.subs(r, r0)) for g in G.exprs if sp.expand(g.subs(r, r0)) != 0], s, q, order='lex', **({} if r0.is_Rational else DOM))
            if H.exprs == [1]: continue
            if not H.is_zero_dimensional: return 'curve', G
            for so in sp.solve_poly_system(H.exprs, s, q):
                qv = so[1]
                if sp.simplify(sp.im(qv)) == 0 and sp.simplify(r0 - qv**2).is_positive: adm.append((qv, r0))
        if not adm: return 'none', G
        if all(sp.simplify(qv) == 0 and sp.simplify(rv - 1) == 0 for qv, rv in adm): return 'identity only', G
        return 'CANDIDATE', adm
    sols = sp.solve_poly_system(G.exprs, s, q, r)
    adm = []
    for so in sols:
        sv, qv, rv = [sp.nsimplify(x) if x.is_Rational else x for x in so]
        if not all(sp.simplify(sp.im(x)) == 0 for x in (qv, rv)): continue
        if not sp.simplify(rv - qv**2).is_positive: continue
        adm.append((qv, rv))
    if not adm: return 'none', G
    if all(sp.simplify(qv) == 0 and sp.simplify(rv - 1) == 0 for qv, rv in adm): return 'identity only', G
    return 'CANDIDATE', [(qv, rv) for qv, rv in adm if not (sp.simplify(qv) == 0 and sp.simplify(rv - 1) == 0)]

def mp_fmt(x):
    import mpmath as mp
    return mp.nstr(x, 5)

def true_check(t, Q, digits=60):
    """the TRUE conditions of type t (incl_all15.wres) at a candidate, in 60-digit arithmetic: max |residual|"""
    import mpmath as mp
    mp.mp.dps = digits
    Z = [mp.mpc(sp.N(sp.re(z), digits), sp.N(sp.im(z), digits)) for z in Q]
    A_, B_, C_, D_, E_ = [mp.arg((Z[i-1] - Z[i]) / (Z[(i+1) % 5] - Z[i])) % (2*mp.pi) for i in range(5)]
    a, b, c, d, e = [abs(Z[4]-Z[0]), abs(Z[0]-Z[1]), abs(Z[1]-Z[2]), abs(Z[2]-Z[3]), abs(Z[3]-Z[4])]
    pi = mp.pi; dg = lambda x: x*pi/180
    A, B, C, D, E = A_, B_, C_, D_, E_
    R = {2: [c - e, B + D - pi], 3: [a - b, d - c - e, A - 2*pi/3, C - 2*pi/3, D - 2*pi/3], 4: [b - c, d - e, B - pi/2, D - pi/2],
         5: [a - b, d - e, A - pi/3, D - 2*pi/3], 6: [a - d, a - e, b - c, B + D - pi, 2*B - E],
         7: [b - c, b - d, b - e, B + 2*E - 2*pi, 2*C + D - 2*pi], 8: [b - c, b - d, b - e, 2*B + C - 2*pi, D + 2*E - 2*pi],
         9: [b - c, b - d, b - e, 2*A + C - 2*pi, D + 2*E - 2*pi], 10: [a - b, a - c - e, A - pi/2, B + E - pi, B + 2*C - 2*pi],
         11: [2*a + c - d, d - e, A - pi/2, C + E - pi, 2*B + C - 2*pi], 12: [2*a - d, d - c - e, A - pi/2, C + E - pi, 2*B + C - 2*pi],
         13: [d - 2*a, a - e, B - pi/2, E - pi/2, 2*A + D - 2*pi], 14: [2*a - 2*c, 2*a - d, d - e, A - pi/2, 2*B + C - 2*pi, C + E - pi],
         15: [a - c, a - e, b - 2*a, A - dg(150), B - dg(60), C - dg(135), D - dg(105), E - dg(90)]}[t]
    return max(abs(x) for x in R)

def parallel_sides(P):
    """exact: does the pentagon have two parallel sides (the type-1 condition; kept by every linear map)?"""
    E = [P[(i + 1) % 5] - P[i] for i in range(5)]
    return any(sp.simplify(sp.im(sp.conjugate(E[i]) * E[j])) == 0 for i in range(5) for j in range(i + 1, 5))

def squeeze(P):
    c, d = 1 - u**2, 2*u                                  # n = (c, d)/(1+u^2)
    D = 1 + u**2
    out = []
    for z in P:
        x, y = sp.re(z), sp.im(z)
        dot = (c*x + d*y)                                 # n.p * D
        # p - (1-lam) n (n.p): times D^2 to stay polynomial
        X = x*D**2 - (1 - lam)*c*dot
        Y = y*D**2 - (1 - lam)*d*dot
        out.append(sp.expand(X) + I*sp.expand(Y))
    return out

def labellings(P):
    out = []
    for m in (0, 1):
        Q = P if m == 0 else [sp.conjugate(z) for z in P[::-1]]
        for r in range(5): out.append(((m, r), Q[r:] + Q[:r]))
    return out

def polys(t, Q):
    """Polynomial consequences of Wikipedia type t for the pentagon with corners Q = A..E (counterclockwise).
    Sides as incl_all15.sides: a = EA, b = AB, c = BC, d = CD, e = DE."""
    A, B, C, D, E = range(5)
    sides = [Q[4]-Q[0], Q[0]-Q[1], Q[1]-Q[2], Q[2]-Q[3], Q[3]-Q[4]]
    L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sides]
    a, b, c, d, e = L2
    w = [sp.expand((Q[i-1]-Q[i]) * sp.conjugate(Q[(i+1) % 5]-Q[i])) for i in range(5)]
    def ang(coef, q):                                     # sum coef_i A_i = theta with q*theta in pi*Z
        z = 1
        for i, k in coef.items():
            z *= w[i]**k if k > 0 else sp.conjugate(w[i])**(-k)
        return sp.im(sp.expand(z**q))
    eq = lambda x, y: x - y
    sum2 = lambda x, y, z: (x - y - z)**2 - 4*y*z        # sqrt x = sqrt y + sqrt z
    return {1: lambda: [ang({B: 1, C: 1}, 1)],
            2: lambda: [eq(c, e), ang({B: 1, D: 1}, 1)],
            3: lambda: [eq(a, b), sum2(d, c, e), ang({A: 1}, 3), ang({C: 1}, 3), ang({D: 1}, 3)],
            4: lambda: [eq(b, c), eq(d, e), ang({B: 1}, 2), ang({D: 1}, 2)],
            5: lambda: [eq(a, b), eq(d, e), ang({A: 1}, 3), ang({D: 1}, 3)],
            6: lambda: [eq(a, d), eq(a, e), eq(b, c), ang({B: 1, D: 1}, 1), ang({B: 2, E: -1}, 1)],
            7: lambda: [eq(b, c), eq(b, d), eq(b, e), ang({B: 1, E: 2}, 1), ang({C: 2, D: 1}, 1)],
            8: lambda: [eq(b, c), eq(b, d), eq(b, e), ang({B: 2, C: 1}, 1), ang({D: 1, E: 2}, 1)],
            9: lambda: [eq(b, c), eq(b, d), eq(b, e), ang({A: 2, C: 1}, 1), ang({D: 1, E: 2}, 1)],
            10: lambda: [eq(a, b), sum2(a, c, e), ang({A: 1}, 2), ang({B: 1, E: 1}, 1), ang({B: 1, C: 2}, 1)],
            11: lambda: [sum2(d, 4*a, c), eq(d, e), ang({A: 1}, 2), ang({C: 1, E: 1}, 1), ang({B: 2, C: 1}, 1)],
            12: lambda: [sum2(4*a, c, e), eq(4*a, d), ang({A: 1}, 2), ang({C: 1, E: 1}, 1), ang({B: 2, C: 1}, 1)],
            13: lambda: [eq(d, 4*a), eq(a, e), ang({B: 1}, 2), ang({E: 1}, 2), ang({A: 2, D: 1}, 1)],
            14: lambda: [eq(a, c), eq(4*a, d), eq(d, e), ang({A: 1}, 2), ang({B: 2, C: 1}, 1), ang({C: 1, E: 1}, 1)],
            15: lambda: [eq(a, c), eq(a, e), eq(b, 4*a), ang({A: 1}, 6), ang({B: 1}, 3), ang({C: 1}, 4), ang({D: 1}, 12), ang({E: 1}, 2)]}[t]()

def excluded(F, keep_lam1=False):
    extra = [s*lam*(1 + u**2) - 1] if keep_lam1 else [s*(1 - lam)*lam*(1 + u**2) - 1]   # also u = +-i (no real direction) excluded
    G = sp.groebner([sp.expand(f) for f in F if sp.expand(f) != 0] + extra, s, u, lam, order='grevlex')
    return G.exprs == [1]

if __name__ == '__main__' and len(sys.argv) > 2 and sys.argv[2] == 'S':
    gt = int(sys.argv[1]); mk, own = MEMBERS[gt]; P = mk(); t0 = time.time()
    if any(z.has(S3) for z in P): DOM.update(extension=True)
    SQ = [(lb, squeezeS(Q)) for lb, Q in labellings(P)]
    res = {lb: classifyS(polys(own, Q))[0] for lb, Q in SQ}
    c1 = any(v == 'identity only' for v in res.values()) or (own == 2 and any(v in ('curve', 'CANDIDATE') for v in res.values()))   # type 2: its glide squeezes form a curve
    print(f'control: own type {own} found unsqueezed (identity only) for some labelling = {c1}  ({time.time()-t0:.0f} s)', flush=True)
    open_cases = []
    for wt in range(1, 16):
        out = {lb: classifyS(polys(wt, Q)) for lb, Q in SQ}
        if wt == 1:
            pp = parallel_sides(P)
            print(f'target type 1: the member has parallel sides = {pp}; a linear map keeps parallel sides, so no squeeze gives type 1' if not pp else 'target type 1: member HAS parallel sides', flush=True)
            if pp: open_cases.append((1, 'parallel'))
            continue
        Qd = dict(SQ)
        def real_hit(lb, cands):
            for qv, rv in cands:
                Qc = [sp.expand(z.subs({q: qv, r: rv})) for z in Qd[lb]]
                res_ = true_check(wt, Qc)
                print(f'    candidate {lb} q = {qv}, r = {rv}: true-condition residual {mp_fmt(res_)}', flush=True)
                if res_ < 1e-40: return True
            return False
        out = {lb: (('none', G) if k == 'CANDIDATE' and not real_hit(lb, G) else (k, G)) for lb, (k, G) in out.items()}
        left = [(lb, k, str(G if k == 'CANDIDATE' else G.exprs)[:160]) for lb, (k, G) in out.items() if k in ('CANDIDATE', 'curve')]
        ident = [lb for lb, (k, G) in out.items() if k == 'identity only']
        print(f'target type {wt}: open {len(left)}, identity only {ident}  ({time.time()-t0:.0f} s)', flush=True)
        for x in left: print('   ', x, flush=True)
        open_cases += [(wt, lb, k) for lb, k, _ in left]
    print('open cases:', open_cases)
    print('FINAL ok' if c1 and not open_cases else ('FINAL FAIL (control)' if not c1 else 'FINAL OPEN (cases above)'))
    sys.exit(0)
if __name__ == '__main__':
    gt = int(sys.argv[1]); mk, own = MEMBERS[gt]; P = mk(); t0 = time.time()
    labs = labellings(P)
    SQ = [(lb, squeeze(Q)) for lb, Q in labs]
    # control 1: own type, unsqueezed allowed (lam = 1 must solve it for some labelling)
    c1 = any(not excluded(polys(own, Q), keep_lam1=True) for lb, Q in SQ)
    print(f'control own type {own} with lam = 1 allowed: solvable for some labelling = {c1}  ({time.time()-t0:.0f} s)', flush=True)
    open_cases = []
    for wt in range(1, 16):
        left = []
        for lb, Q in SQ:
            if not excluded(polys(wt, Q)): left.append(lb)
        print(f'target type {wt}: labellings not excluded {left}  ({time.time()-t0:.0f} s)', flush=True)
        open_cases += [(wt, lb) for lb in left]
    print('open cases:', open_cases)
    print('FINAL ok' if c1 else 'FINAL FAIL (control)')
