# Exact similarity test of the yangma solids against every Goldberg family rebuilt in Parts I-IV of Goldberg Revisited
# (study modules pentahedra.py, hexahedra.py, heptahedra.py, octahedra.py, loaded through match.py).
# Corrected candidate filter: the face-vertex formula is computed from the true corners (exact hull), not from the listed
# construction points (some constructions list points that are not corners).
# For each family with the same formula and number of corners as the target: for every graph isomorphism, require
# |a-b|^2_G(params) = lam |a'-b'|^2 for all corner pairs and solve by a Groebner basis (sympy); no parameters: exact check.
import sys, json, itertools
from fractions import Fraction as Fr
import sympy as sp
sys.path.insert(0, '.'); sys.path.insert(0, 'gold'); sys.path.insert(0, '../work')
from yenum import hull_exact
from ygold_util import graph, formula
import match
from ygold_util import isos, d2

S = json.load(open(sys.argv[1]))
targets = sys.argv[2].split(',') if len(sys.argv) > 2 else [s['id'] for s in S]
lam, w = sp.symbols('SCALE_LAMBDA INV_W')

def sym_corners(build, syms, rep, P, mode, data):
    """label -> symbolic corner, label -> numeric corner (at rep), only true corners"""
    V, F = hull_exact(P.pts)
    if not syms:
        return {i: tuple(sp.Rational(x.numerator, x.denominator) for x in v) for i, v in enumerate(V)}, {i: v for i, v in enumerate(V)}, V, F
    if mode == 'V':
        Ds = match.norm_build(build(*syms))[1]
        num, sym = {}, {}
        for kk, v in data.items():
            pv = tuple(Fr(str(sp.nsimplify(x))) for x in v)
            if pv in V and pv not in num.values():
                num[kk] = pv; sym[kk] = tuple(sp.nsimplify(sp.sympify(x), rational=True) for x in Ds[kk])   # a construction writes (0+1)/2 as a float 0.5
        return sym, num, V, F
    # H-mode: each corner from three independent incident planes at the representative
    if match.H7: match.H7.PROBE.clear(); match.H7.PROBE.update({x: sp.sympify(v) for x, v in zip(syms, rep)})
    Hs = match.norm_build(build(*syms))[1]
    Hr = [(tuple(Fr(str(sp.nsimplify(x))) for x in n), Fr(str(sp.nsimplify(c)))) for n, c in data]
    sym, num = {}, {}
    for vi, p in enumerate(V):
        inc = [kk for kk, (n, c) in enumerate(Hr) if sum(n[x] * p[x] for x in range(3)) == c]
        trip = None
        for a3 in itertools.combinations(inc, 3):
            if sp.Matrix([list(Hr[kk][0]) for kk in a3]).det() != 0: trip = a3; break
        if trip is None: return None
        Ms = sp.Matrix([list(Hs[kk][0]) for kk in trip]); bs = sp.Matrix([Hs[kk][1] for kk in trip])
        sym[vi] = tuple(sp.simplify(x) for x in Ms.LUsolve(bs)); num[vi] = p
    return sym, num, V, F

fams = []
ENT = list(match.entries())
import hexahedra as H6
_s, _d = sp.symbols("s d", positive=True)
for i_, e_ in enumerate(ENT):
    if e_[0] == "6-VII":   # Goldberg 6-VII needs r > s: write r = s + d, d > 0
        ENT[i_] = ("6-VII", (lambda s_, d_: H6.c_6VII(s_ + d_, s_)), (_s, _d), (1, 2), e_[4])
for key, build, syms, rep, G in ENT:
    try:
        P, mode, data = match.rep_piece(build, rep)
        r = sym_corners(build, syms, rep, P, mode, data)
        if r is None: print('family', key, 'skipped: corner without three planes'); continue
        sym, num, V, F = r
        E = graph(V, F)
        fams.append((key, syms, G, sym, num, V, E, formula(V, F, E)))
    except Exception as ex:
        print('family', key, 'not loaded:', str(ex)[:80])
print('families loaded', len(fams))

for s in S:
    if s['id'] not in targets: continue
    TV, TF = hull_exact([tuple(p) for p in s['corners']]); TE = graph(TV, TF); tf = formula(TV, TF, TE)
    cands = [f_ for f_ in fams if f_[7] == tf and len(f_[5]) == len(TV)]
    print('==', s['id'], tf, 'candidates', [c[0] for c in cands], flush=True)
    for key, syms, G, sym, num, V, E, ff in cands:
        inv = {num[kk]: kk for kk in num}
        if len(inv) != len(V): print('   ', key, 'corner labels incomplete'); continue
        sols = set(); niso = 0
        for m in isos(TV, TE, V, E):
            niso += 1
            eqs = []
            for a, b in itertools.combinations(TV, 2):
                t = sum((a[i] - b[i]) ** 2 for i in range(3))
                eqs.append(sp.expand(sp.numer(sp.together(d2(G, sym[inv[m[a]]], sym[inv[m[b]]]) - lam * t))))
            eqs = [q for q in eqs if q != 0]
            gens = [x for x in list(syms) + [lam] if any(q.has(x) for q in eqs)]
            gb = sp.groebner(eqs + [lam * w - 1], *(gens + [w]), order='lex')
            if list(gb.exprs) != [1]: sols.add(str(list(gb.exprs)))
        print('   ', key, 'params', syms, 'isomorphisms', niso, 'solutions', sorted(sols)[:4], flush=True)
