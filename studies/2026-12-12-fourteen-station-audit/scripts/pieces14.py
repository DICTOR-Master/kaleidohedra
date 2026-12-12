# The step pieces of the four new steps of the fourteen-station cycle (#54 Version 4 Table 4): G3′ (D′ → KS), G3″ (KS → ID),
# G5′ (OG → DS), G5″ (DS → rTI). Method and code of study 2026-10-25-gnomon-shapes (gnomon_shapes.py, [S3]): one piece per
# face of the inner station, the outer station cut by the cone from the centre over that face; corners exact; kinds by exact
# similarity; volumes exact; parts by shared walls. KS in Q(sqrt5) (qs.Q); DS in Q(sqrt2, sqrt3, sqrt5) (q235.Q235, python-flint).
# Controls: the pieces of each step add up exactly to the step's volume (= the Frustrua of this study). With Claude (Anthropic).
import os, sys, json
from fractions import Fraction
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
GS = '~/k-research/studies/2026-10-25-gnomon-shapes/gnomon_shapes.py'
src = open(GS).read(); src = src[:src.index('# ---------------------------------------------------------------- stations')]
def load(qmode):
    g = {'__file__': GS}
    s = src
    if qmode == 'q235':
        s = s.replace('from qs import Q, F, PHI, qsqrt, phi_form, pretty',
                      'from qs import F, qsqrt, phi_form, pretty\nfrom q235 import Q235, from_sympy\nimport sympy as _sp\n'
                      'Q235.f = lambda s: float(s)\n_R5 = from_sympy(_sp.sqrt(5))\n'
                      'def Q(a=0, b=0): return Q235(Fraction(a)) + Q235(Fraction(b)) * _R5\n')
        s = 'from fractions import Fraction\n' + s
    s += '''
def group(pcs):
    kinds = []
    for V in pcs:
        for K in kinds:
            r = similar(K[0], V)
            if r and r[0] == 1: K.append(V); break
        else: kinds.append([V])
    return kinds
'''
    exec(s, g); return g
g5 = load('q5')
KS = [tuple(g5['Q'](g5['F'](a), g5['F'](b)) for a, b in v) for v in json.load(open('~/k-research/studies/2026-12-10-loose-step-dprime-id/data_keystone_exact.json'))['KS']]
OK = []
def run(g, A, B, a, b, VI):
    FA, pcs = g['cone_pieces'](A, B)
    got = [V for V in pcs if V]
    vs = sum((g['volume'](V) for V in got), g['Q'](0)); dv = g['volume'](B) - g['volume'](A)
    ok = vs == dv; OK.append(ok)
    kinds = g['group'](got)
    print(f'{a} → {b}: {len(got)} pieces add up to vol {b} − vol {a} exactly: {ok}; added / I = {dv / VI!r}')
    for K in kinds:
        d = g['describe'](K[0])
        fsz = sorted({len(FA[i][0]) for i in range(len(FA)) if pcs[i] and g['similar'](K[0], pcs[i]) and g['similar'](K[0], pcs[i])[0] == 1})
        print(f'   {len(K)} pieces over the {"/".join(f"{s}-gon" for s in fsz)} faces of {a}: {d["corners"]} corners, faces {d["faces"]},'
              f' {len(d["edges2"])} edge lengths, shape: {d["shape"] or "polyhedron"}')
    return FA, pcs
I5 = g5['ST']['I']; VI5 = g5['volume'](g5['corners'](I5))
Dp = g5['corners'](g5['ST']['D′']); ID = g5['corners'](g5['ST']['ID'])
run(g5, Dp, KS, 'D′', 'KS', VI5); run(g5, KS, ID, 'KS', 'ID', VI5)
gq = load('q235')
from ds_exact2 import exact_DS
DS, _ = exact_DS()
OG = gq['corners'](gq['ST']['OG']); rTI = gq['corners'](gq['ST']['rTI']); VIq = gq['volume'](gq['corners'](gq['ST']['I']))
run(gq, OG, DS, 'OG', 'DS', VIq); run(gq, DS, rTI, 'DS', 'rTI', VIq)
print('FINAL ok' if all(OK) else 'FINAL FAIL')
