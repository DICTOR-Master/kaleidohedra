"""7-V own type 5, labellings (0,1), (0,3), (0,4): CERTIFICATE, stage A (exact integer arithmetic, python-flint; sympy only builds the
conditions). Purpose: recompute the whole elimination chain independently of incl_sown5_res.py / Singular and record every step the
proof uses:
  F_0..F_3    the four type-5 conditions (incl_cad2_types.conds(5, Q), factors r - q^2 stripped), integer polynomials in q, r, b1, b2
  R_ij        = Res_q(F_i, F_j) for the pairs (0,1), (0,2), (0,3), (1,2), (1,3)   (F sorted as in incl_sown5_res.py)
  A_ij        = R_ij made squarefree, and with a factor in r alone removed ONLY IF all its coefficients have one sign and none is
                missing (no root r >= 0; in fact only r + 1 is removed; r^2 - 3 in R_13 of (0,4) is kept). So a real solution,
                which has r > q^2 >= 0, has A_ij = 0 for all five pairs
  H1, H2      = Res_r(A_01, A_02), Res_r(A_01, A_03); CHECK against the saved h files of the survey (up to a rational constant, and the
                power of the quadratic G for (0,3), (0,4))
  G           the quadratic common factor ((0,3), (0,4)); CHECK: G = (b1 - x0)^2 + 3 (b2 + 1/2)^2 exactly, and at its one real zero
                (x0, -1/2) a convexity cross product is 0 (degenerate pentagon); l_i = H_i / G^k_i, G not dividing l_i
  f_i, g_j    the irreducible factors of l1, l2 over Z (flint; CHECK products); gcd(l1, l2) constant
  e_ij(b1)    = Res_b2(f_i, g_j), CHECK nonzero; factored over Z, CHECK product of factors^mult = e_ij
Writes cert_<m><k>.json for stage B (incl_sown5_certB.py). With Claude (Anthropic). Usage: incl_sown5_certA.py m,k"""
import sys, os, json, time, itertools, sympy as sp, flint
lab = tuple(map(int, sys.argv[1].split(',')))
sys.argv = [sys.argv[0], '5']
import incl_exact as X, incl_cad2 as C, incl_cad2_types as CT
t0 = time.time(); pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
q, r, b1, b2 = X.q, X.r, C.b1, C.b2
ctx = flint.fmpz_mpoly_ctx.get(('q', 'r', 'b1', 'b2'), 'lex'); gq, gr, g1, g2 = ctx.gens()
def tof(e):
    P = sp.Poly(sp.expand(e), q, r, b1, b2)
    assert all(c.is_Integer for c in P.coeffs()), 'non-integer coefficient'
    return ctx.from_dict({m: int(c) for m, c in P.terms()})
def dump(p): return [[[int(x) for x in m], str(c)] for m, c in p.to_dict().items()]
def prim(p):
    c = p.content(); p = p / c if hasattr(p, '__truediv__') else p
    return p
def same_up_to_const(a, b):                      # a = c * b with c rational nonzero: cross-multiplied leading coefficients
    if a.is_zero() or b.is_zero(): return False
    return a * b.leading_coefficient() == b * a.leading_coefficient()
Q = dict(C.labs)[lab]
F = [C.strip(f) for f in CT.conds(5, Q) if sp.expand(f) != 0]
F = sorted([sp.expand(sp.numer(sp.together(f))) for f in F], key=lambda g: (sp.Poly(g, q, r).total_degree(), len(g.args)))
Ff = [tof(f) for f in F]
pr(f'labelling {lab}: {len(Ff)} conditions, degrees (q, r, b1, b2):', [f.degrees() for f in Ff])
assert len(Ff) == 4
out = {'lab': list(lab), 'F': [dump(f) for f in Ff], 'R': {}}
# convexity cross products (orientation fixed in incl_cad2: all > 0 on the convex region)
cross = [sp.expand(2 * c) for c in C.cross]; out['cross2'] = [str(c) for c in cross]
pr('2 x cross products:', [str(sp.factor(c)) for c in cross])
R = {}
for i, j in [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3)]:
    R[(i, j)] = Ff[i].resultant(Ff[j], 'q'); assert not R[(i, j)].is_zero()
    out['R'][f'{i}{j}'] = dump(R[(i, j)]); pr(f'  Res_q(F{i}, F{j}): degrees', R[(i, j)].degrees(), 'terms', len(R[(i, j)]))
A, ok_rho = {}, True
for (i, k) in [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3)]:
    c, fl = R[(i, k)].factor(); a = ctx.from_dict({(0, 0, 0, 0): 1}); chk = ctx.from_dict({(0, 0, 0, 0): int(c)}); rho = []
    for ph, mu in fl:
        chk = chk * ph**mu; d = ph.degrees()
        if d[2] == 0 and d[3] == 0 and d[1] > 0:           # a factor in r alone
            cs = [int(x) for x in ph.to_dict().values()]; good = (len(cs) == d[1] + 1) and (all(x > 0 for x in cs) or all(x < 0 for x in cs))
            rho.append((str(ph), int(mu), 'removed' if good else 'KEPT in A (may have a root r >= 0)'))
            if not good: a = a * ph
        else: a = a * ph                                    # squarefree product of the other factors (as incl_sown5_res.clean)
    assert chk == R[(i, k)], 'factorisation does not multiply back'
    A[f'{i}{k}'] = a; pr(f'  R_{i}{k} = const * rho * (factors of A_{i}{k} with multiplicities): r-only factors {rho} (removed only if the coefficients are all of one sign, none missing: no root r >= 0); A_{i}{k} degrees {a.degrees()}')
out['A'] = {k: dump(a) for k, a in A.items()}
A = [A['01'], A['02'], A['03']]
H = [A[0].resultant(A[1], 'r'), A[0].resultant(A[2], 'r')]
for n, h in enumerate(H):
    assert not h.is_zero(); pr(f'  H{n+1} = Res_r(A_01, A_0{n+2}): degrees (b1, b2) {h.degrees()[2:]}, terms {len(h)}')
# the survey's saved polynomials
hf = (['h_01_01.txt', 'h_01_02.txt'] if lab == (0, 1) else [f'l{lab[0]}{lab[1]}/h1.txt', f'l{lab[0]}{lab[1]}/h2.txt'])
saved = [eval(open(f).read().strip(), {'b1': g1, 'b2': g2, '__builtins__': {}}) for f in hf]
x0 = {(0, 3): 3, (0, 4): 1}.get(lab)                        # G = b1^2 - x0 b1 + 3 b2^2 + 3 b2 + (x0^2 + 3)/4
L, ks = [], []
if x0 is None:
    G = None; L = H; ks = [0, 0]
else:
    G = g1**2 - x0 * g1 + 3 * g2**2 + 3 * g2 + (x0 * x0 + 3) // 4
    assert 4 * G == (2 * g1 - x0)**2 + 3 * (2 * g2 + 1)**2      # sum of squares: only real zero (x0/2, -1/2)
    cz = [c.subs({b1: sp.Rational(x0, 2), b2: sp.Rational(-1, 2)}) for c in cross]
    pr(f'  G = {G}: 4G = (2 b1 - {x0})^2 + 3 (2 b2 + 1)^2; 2 x cross products at its real zero ({x0}/2, -1/2): {cz}')
    assert any(c == 0 for c in cz), 'the real zero of G is not a degenerate pentagon'
    out['G'] = dump(G); out['G_cross_at_zero'] = [str(c) for c in cz]
    for h in H:
        k = 0
        while True:
            qq, rem = divmod(h, G)
            if not rem.is_zero(): break
            h = qq; k += 1
        L.append(h); ks.append(k)
    pr(f'  H_i = G^k_i * l_i with k = {ks}; l degrees {[l.degrees()[2:] for l in L]}')
out['G_powers'] = ks
match = []
for n in range(2):                                           # survey file = const * l_n * G^m (the survey divided by G^2 only)
    t, m = L[n], 0
    while not same_up_to_const(t, saved[n]) and m < 12: t = t * G; m += 1
    match.append(m if same_up_to_const(t, saved[n]) else None)
pr(f'  survey files {hf} = const * l_i * G^m with m = {match} (None = no match)'); assert None not in match
out['match_saved'] = match
out['L'] = [dump(l) for l in L]
gcdL = L[0].gcd(L[1]); pr('  gcd(l1, l2) =', gcdL); assert gcdL.is_constant()
# factor l1, l2 over Z; every common zero of l1, l2 is a common zero of one pair (f_i, g_j) of irreducible factors
fac = []
for n, l in enumerate(L):
    c, fl = l.factor(); chk = ctx.from_dict({(0, 0, 0, 0): int(c)})
    for ph, mu in fl: chk = chk * ph**mu
    assert chk == l, 'factorisation of l does not multiply back'
    fac.append([ph for ph, mu in fl]); pr(f'  l{n+1}: {len(fl)} irreducible factors, degrees (b1, b2) {[ph.degrees()[2:] for ph, mu in fl]}, multiplicities {[int(mu) for ph, mu in fl]}; product check passed')
out['fac'] = [[dump(ph) for ph in fl] for fl in fac]; out['pairs'] = []
tot = 0
for i, f in enumerate(fac[0]):
    for j, g in enumerate(fac[1]):
        e = f.resultant(g, 'b2'); assert not e.is_zero(), 'a pair of factors with zero resultant (common factor)'
        cs = [0] * (e.degrees()[2] + 1)
        for m, c in e.to_dict().items():
            assert m[0] == m[1] == m[3] == 0; cs[m[2]] = int(c)
        eu = flint.fmpz_poly(cs); c, fl = eu.factor(); chk = flint.fmpz_poly([int(c)])
        for ph, mu in fl: chk = chk * ph**mu
        assert chk == eu, 'factorisation of e does not multiply back'
        tot += eu.degree()
        out['pairs'].append({'i': i, 'j': j, 'deg': int(eu.degree()), 'factors': [[str(x) for x in ph.coeffs()] for ph, mu in fl]})
pr(f'  {len(out["pairs"])} eliminants e_ij(b1) = Res_b2(f_i, g_j), all nonzero, total degree {tot}; each factored over Z, product checks passed')
json.dump(out, open(f'cert_{lab[0]}{lab[1]}.json', 'w'))
print('STAGE A complete for', lab, flush=True)
