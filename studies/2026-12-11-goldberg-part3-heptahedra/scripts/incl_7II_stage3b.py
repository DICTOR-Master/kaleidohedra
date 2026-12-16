"""Inclined 7-II off the glide axes, stage 3b: for one target T in 10-15 and labelling, the factors of E (stage 3 log s3_T_lab.log) are
the only member sets where SP can be of type T. For each factor phi: (1) does phi = 0 meet the open convex region (all ten corner-triple
determinants of raw2 > 0; stage 2f's finding: the five consecutive turns alone admit pentagrams)? Members are sought on random rational
lines through convex members (exact real roots; convexity tested at 50 digits). (2) At up to K members on phi = 0 in the convex region:
are there real (q, r), r > q^2, q != 0 with ALL type-T conditions? Exact when the member is rational (phi linear in a parameter with the
others rational: Groebner over Q); otherwise the conditions are solved at 60 digits from the real roots of the 2-condition eliminant and
every candidate is checked against the TRUE type-T conditions (incl_exact.true_check). Any admissible solution = a candidate new lean,
reported for an exact proof. With Claude (Anthropic). Usage: incl_7II_stage3b.py T LAB LOGDIR [N lines] [K members]"""
import sys, re, time, random, itertools, sympy as sp, mpmath as mp
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
q, r, s = X.q, X.r, X.s; R_ = sp.Rational; PAR = [a2, b1, b2, l]
T = int(sys.argv[1]); lab = tuple(int(x) for x in sys.argv[2].split(',')); LOG = sys.argv[3]
N = int(sys.argv[4]) if len(sys.argv) > 4 else 300; K = int(sys.argv[5]) if len(sys.argv) > 5 else 3
mp.mp.dps = 60; t0 = time.time()
def convex10(m):
    P = raw2(*m); xy = [(sp.re(z), sp.im(z)) for z in P]
    det = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
    return all(sp.N(det(xy[i], xy[j], xy[k]), 50) > 0 for i, j, k in itertools.combinations(range(5), 3))
def conds(Q):
    QQ = X.squeezeS(Q)
    if T != 15: return [sp.expand(f) for f in X.polys(T, QQ) if sp.expand(f) != 0]
    sd = [QQ[4]-QQ[0], QQ[0]-QQ[1], QQ[1]-QQ[2], QQ[2]-QQ[3], QQ[3]-QQ[4]]
    L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sd]
    return [L2[0]-L2[2], L2[0]-L2[4], L2[1]-4*L2[0], sp.expand(sp.re(sp.expand((QQ[3]-QQ[4]) * sp.conjugate(QQ[0]-QQ[4]))))]
txt = open(f'{LOG}/s3_{T}_{lab[0]},{lab[1]}.log').read()
if 'FINAL ok' not in txt: print(f'type {T} lab {lab}: stage 3 not finished'); sys.exit()
loc = {'a2': a2, 'b1': b1, 'b2': b2, 'l': l}
import os
ff = f'{LOG}/s3_{T}_{lab[0]},{lab[1]}.factors'
if os.path.exists(ff): phis = [sp.sympify(line.split(' ', 1)[1].replace('^', '**'), locals=loc) for line in open(ff) if line.strip()]
else: phis = [sp.sympify(m.replace('^', '**'), locals=loc) for m in re.findall(r'E factor\^\d+: \d+ terms, degrees [^=]*= (.*)', txt)]
nbig = len(re.findall(r'E factor\^\d+: \d+ terms, degrees \([^)]*\)\s*$', txt, re.M))
print(f'type {T} lab {lab}: {len(phis)} E factors' + ('' if os.path.exists(ff) else f' printed; {nbig} large factors not in the log (rerun stage 3: CHECK)'), flush=True)
rnd = random.Random(11); base = []
while len(base) < N:
    m = (R_(rnd.randint(1, 60), 20), R_(rnd.randint(-40, 40), 20), R_(rnd.randint(1, 100), 20), R_(rnd.randint(1, 19), 20))
    if convex10(m): base.append(m)
tt = sp.Symbol('tt'); found_any = False
for phi in phis:
    if phi.free_symbols <= {l} or not phi.free_symbols: 
        print(f'  phi {phi}: in l alone or constant: roots {sp.Poly(phi, l).real_roots() if phi.has(l) else "-"} (l = 0, 1 not convex)'); continue
    lin = [v for v in PAR if sp.degree(phi, v) == 1]
    mems = []
    for m in base:
        if len(mems) >= K: break
        if lin:                        # rational member: choose the other three, solve the linear one
            v = lin[0]; rest = dict(zip(PAR, m)); rest.pop(v); val = sp.solve(phi.subs(rest), v)
            if not val: continue
            mm = tuple(rest.get(p, val[0]) for p in PAR)
            if all(x.is_Rational for x in mm) and convex10(mm): mems.append(mm)
        else:
            d = [R_(rnd.randint(-9, 9), 7) for _ in range(4)]
            pl = sp.Poly(sp.expand(phi.subs({p: m[i] + tt*d[i] for i, p in enumerate(PAR)})), tt)
            if pl.degree() < 1: continue
            for x in pl.real_roots():
                mm = tuple(m[i] + x*d[i] for i in range(4))
                if convex10(mm): mems.append(mm); break
    if not mems: print(f'  phi {str(phi)[:70]}: no convex member found on {N} tries', flush=True); continue
    res = []
    for mm in mems:
        Q = labq(raw2(*mm), lab); F = conds(Q)
        if all(x.is_Rational for x in mm):
            G = sp.groebner(F + [s*(r - q**2) - 1], s, q, r, order='lex')
            if list(G.exprs) == [1]: res.append('none (exact)'); continue
            Pp = [g for g in G.exprs if not g.has(s)]; ur = [g for g in Pp if not g.has(q)]
            sols = []
            if ur:
                for x in sp.Poly(ur[0], r).real_roots():
                    for g in Pp:
                        if g.has(q):
                            gq = sp.Poly(sp.expand(g.subs(r, x)), q)
                            for y in (gq.real_roots() if gq.degree() > 0 else []):
                                if y != 0 and x - y**2 > 0 and all(sp.simplify(h.subs({r: x, q: y})) == 0 for h in Pp): sols.append((y, x))
                            break
                res.append(f'ADMISSIBLE {sols}' if sols else 'only non-admissible (exact)')
            else: res.append(f'CURVE (exact basis {[str(g)[:40] for g in Pp]})')
        else:
            Fn = [sp.N(f, 60) for f in F]
            R2 = sp.resultant(sp.expand(Fn[0]), sp.expand(Fn[1]), q)
            cand = []
            for x in sp.Poly(R2, r).nroots(n=50, maxsteps=200):
                if abs(sp.im(x)) > 1e-30 or sp.re(x) <= 0: continue
                xr = sp.re(x); g0 = sp.Poly(sp.expand(Fn[0].subs(r, xr)), q)
                for y in g0.nroots(n=50):
                    if abs(sp.im(y)) > 1e-30: continue
                    y = sp.re(y)
                    if abs(y) > 1e-30 and xr - y**2 > 0 and max(abs(f.subs({q: y, r: xr})) for f in Fn) < 1e-25:
                        QQ = [sp.re(z).subs({q: y, r: xr}) + sp.I*sp.im(z).subs({q: y, r: xr}) for z in X.squeezeS(Q)]
                        cand.append((sp.N(y, 12), sp.N(xr, 12), X.true_check(T, QQ)))
            res.append(f'numeric candidates {cand}' if cand else 'none (60 digits)')
    hit = any('ADMISSIBLE' in x or 'candidates [(' in x or 'CURVE' in x for x in res); found_any |= hit
    print(f'  phi {str(phi)[:70]}: {len(mems)} convex members: {res}', flush=True)
print(f'FINAL ok (type {T} lab {lab}; {"CANDIDATES - see above" if found_any else "no admissible lean at the members tested"}; {time.time()-t0:.0f} s)')
