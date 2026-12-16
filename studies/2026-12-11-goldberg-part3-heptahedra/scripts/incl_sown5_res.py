"""7-V own type 5, labellings (0,1), (0,3), (0,4): resultant chains (the plan's next method after modStd, slimgb and eliminate all
failed). Conditions F_i(q, r; b1, b2) as incl_sing_elim.py builds them. Step 1: R_ij = Res_q(F_i, F_j) (in r, b1, b2), the factors
r + 1 and the untilted point's factors removed. Step 2: h = Res_r(R_a / g, R_b / g) for pairs, g = gcd: polynomials in (b1, b2) alone;
the members of the family that can carry a tilted squeeze of type 5 lie on the common zero set of these. Prints sizes, times and the
gcd of the step-2 polynomials, factored (a curve, finitely many points, or nothing). With Claude (Anthropic).
Usage: incl_sown5_res.py FAM TYPE m,k [NPAIRS]"""
import sys, time, itertools, sympy as sp
FAM, T, lab = sys.argv[1], int(sys.argv[2]), tuple(map(int, sys.argv[3].split(',')))
NP = int(sys.argv[4]) if len(sys.argv) > 4 else 3
sys.argv = [sys.argv[0], FAM]
import incl_exact as X, incl_cad2 as C, incl_cad2_types as CT
q, r, b1, b2 = X.q, X.r, C.b1, C.b2
Q = dict(C.labs)[lab]
F = [C.strip(f) for f in CT.conds(T, Q) if sp.expand(f) != 0]
F = sorted([sp.expand(sp.numer(sp.together(f))) for f in F], key=lambda g: (sp.Poly(g, q, r).total_degree(), len(g.args)))
t0 = time.time()
pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
pr(f'FAM {FAM} type {T} {lab}: {len(F)} conditions, degrees (q, r):', [(sp.degree(f, q), sp.degree(f, r)) for f in F])
def clean(e):
    """drop constant factors, r + 1, and factors with no b-variables that vanish at the untilted (q, r) = (0, 1) or (0, sqrt3)"""
    out = sp.Integer(1)
    for ph, k in sp.factor_list(e)[1]:
        if not ph.free_symbols & {b1, b2} and ph.free_symbols <= {r}: continue    # r-only factor: a fixed r, tested separately below
        out *= ph
    return sp.expand(out)
R1, ronly = [], set()
for i, j in itertools.combinations(range(len(F)), 2):
    R = sp.resultant(F[i], F[j], q)
    if R == 0: pr(f'  Res_q(F{i}, F{j}) = 0 (common factor)'); continue
    for ph, k in sp.factor_list(R)[1]:
        if ph.free_symbols <= {r}: ronly.add(sp.expand(ph))
    R = clean(R)
    pr(f'  Res_q(F{i}, F{j}): degree r {sp.degree(R, r)}, terms {len(sp.Add.make_args(R))}')
    R1.append(R)
    if len(R1) >= NP: break
pr('  r-only factors set aside (tested by hand):', [str(x) for x in ronly][:6])
H = None
for a, b in itertools.combinations(range(len(R1)), 2):
    g = sp.gcd(R1[a], R1[b])
    if sp.degree(g, r) > 0: pr(f'  gcd(R{a}, R{b}) has degree {sp.degree(g, r)} in r: a shared factor (a possible curve of members)', str(sp.factor(g))[:200])
    A_, B_ = (sp.quo(R1[a], g, r), sp.quo(R1[b], g, r)) if sp.degree(g, r) > 0 else (R1[a], R1[b])
    h = sp.resultant(A_, B_, r)
    if h == 0: pr(f'  Res_r(R{a}, R{b}) = 0'); continue
    h = sp.expand(h)
    open(f'h_{lab[0]}{lab[1]}_{a}{b}.txt', 'w').write(str(h))
    pr(f'  Res_r(R{a}, R{b}): degrees (b1, b2) ({sp.degree(h, b1)}, {sp.degree(h, b2)}), terms {len(sp.Add.make_args(h))}')
    H = h if H is None else sp.gcd(H, h)
    pr(f'  gcd so far: degrees ({sp.degree(H, b1)}, {sp.degree(H, b2)})')
    if H.free_symbols == set(): break
if H is None: pr('RESULT no nonzero eliminant: OPEN')
else: pr('RESULT eliminant gcd factored:', str(sp.factor_list(H))[:2000])
print('run complete (read by hand)', flush=True)
