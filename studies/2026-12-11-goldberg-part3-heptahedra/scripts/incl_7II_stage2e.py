"""Inclined 7-II off the glide axes, stage 2e: the exceptional members of stage 2d, one level down. For each exceptional polynomial phi
of a labelling that meets the convex region: if phi is linear in a parameter v with a constant coefficient, substitute v (rationally) and
redo the stage-2b/2c analysis on the three-parameter system: shared factor of F1, F2 (a curve of leans: CHECK for real points with
q != 0, r > q^2), factors of Res_q linear in r (r0, the common q0, and r0 - q0^2), factors quadratic in r (discriminant: constant sign
times squares, or not), factors in the parameters only (next level, listed). phi not of that form: listed as NONLINEAR (stage 2f).
With Claude (Anthropic). Usage: incl_7II_stage2e.py LAB"""
import sys, time, sympy as sp, flint
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
import incl_7II_stage2d as D   # builds PHI for sys.argv[1] (N from argv[2]): reuse its list and its convex test
q, r = X.q, X.r
lab = D.lab; PAR = [a2, b1, b2, l]
V = ('q', 'r', 'a2', 'b1', 'b2', 'l'); ctx = flint.fmpz_mpoly_ctx.get(V, 'lex'); SY = [q, r] + PAR; loc = dict(zip(V, SY))
conv, back = D.conv, D.back
def analyse(F):
    out = []; g = sp.gcd(F[0], F[1])
    if g.has(q) or g.has(r):
        out.append(f'SHARED {sp.factor(g)}'); F = [sp.cancel(f / g) for f in F]
    Rf = conv(F[0]).resultant(conv(F[1]), 'q')
    if Rf == 0: return out + ['Res_q = 0 after the shared factor (CHECK)']
    for h, e in Rf.factor()[1]:
        hs = back(h)
        if not hs.has(r): out.append(f'param factor {str(sp.factor(hs))[:90]}'); continue
        d = sp.degree(hs, r)
        if d == 1:
            r0 = sp.factor(sp.solve(hs, r)[0])
            G = sp.gcd(sp.together(F[0].subs(r, r0)).as_numer_denom()[0], sp.together(F[1].subs(r, r0)).as_numer_denom()[0])
            if sp.degree(G, q) == 1:
                q0 = sp.solve(G, q)[0]; dd = sp.factor(sp.together(r0 - q0**2))
                out.append('r linear: r = q^2' if dd == 0 else f'r linear: CHECK r - q^2 = {str(dd)[:120]}; q = {str(sp.factor(q0))[:80]}')
            elif r0.is_number and r0 <= 0: out.append(f'r = {r0} (not admissible)')
            else: out.append(f'r linear: r = {str(r0)[:60]}, common in q of degree {sp.degree(G, q)} (CHECK)')
        elif d == 2:
            Dd = h.discriminant('r'); c, fl = Dd.factor()
            odd = [f for f, k in fl if k % 2]
            out.append('r quadratic: discriminant = ' + (f'{c} x squares' if not odd else f'{c} x squares x {[str(back(f))[:60] for f in odd]} (CHECK sign)'))
        else: out.append(f'degree {d} in r (CHECK)')
    return out
t0 = time.time(); F0 = D.F
for k, (phi, why) in D.PHI.items():
    sub = None
    cands = [(v, sp.Poly(phi, v)) for v in PAR if sp.Poly(phi, v).degree() == 1]
    cands.sort(key=lambda c: (not c[1].LC().is_number, len(str(c[1].LC()))))
    if cands:
        v, P = cands[0]; sub = (v, sp.solve(phi, v)[0])
        if not P.LC().is_number: print(f'phi {str(phi)[:80]}: also the sub-case {v}-coefficient {sp.factor(P.LC())} = 0 with phi = 0 (stage 2f)', flush=True)
    if sub is None: print(f'phi {str(phi)[:80]}: NONLINEAR', flush=True); continue
    F = [sp.expand(sp.together(f.subs(*sub)).as_numer_denom()[0]) for f in F0]
    F = [f for f in F if f != 0]
    if len(F) < 2: print(f'phi {str(phi)[:80]}: {sub[0]} = {sub[1]}: fewer than two conditions left (CHECK)', flush=True); continue
    print(f'phi {str(phi)[:80]}: {sub[0]} = {str(sub[1])[:60]}\n    ' + '\n    '.join(analyse(F)), flush=True)
print(f'FINAL ok (lab {lab}, {time.time()-t0:.0f} s)')
