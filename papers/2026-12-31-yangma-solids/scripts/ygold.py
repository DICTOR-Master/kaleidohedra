# Exact similarity test: yangma solid 6-1 against Goldberg's octahedra with the same face-vertex formula 1052-28
# (8-XIV, 8-XXI-1, 8-XXII-1, 8-XXIII-1), over all members of each family as rebuilt in Part IV of Goldberg Revisited.
# Method: for every graph isomorphism between 6-1 and the family's generic member, require all 45 squared corner
# distances to be proportional (|a-b|^2_family = lam |a'-b'|^2_6-1) and solve by a Groebner basis (sympy).
# Squared distances in the triangular frame use the frame's Gram matrix, so all equations have rational coefficients.
import sys, json, itertools
from fractions import Fraction as Fr
import sympy as sp
sys.path.insert(0, '.')
from yenum import hull_exact
sys.path.insert(0, 'gold')
import octahedra as O8

def graph(V, F):
    E = set()
    for (n1, d1, a), (n2, d2, b) in itertools.combinations(F, 2):
        c = [p for p in a & b if p in V]
        if len(c) == 2: E.add(tuple(sorted(c)))
    return E
def formula(V, F, E):
    fs = [len([p for p in on if p in V]) for n, d, on in F]
    deg = {v: sum(1 for e in E if v in e) for v in V}
    form = lambda L: ''.join(str(L.count(k)) for k in range(max(L), 2, -1))
    return form(fs) + '-' + form(list(deg.values()))
def isos(VA, EA, VB, EB):
    A = {v: set() for v in VA}; B = {v: set() for v in VB}
    for a, b in EA: A[a].add(b); A[b].add(a)
    for a, b in EB: B[a].add(b); B[b].add(a)
    order = list(VA)
    def ext(m):
        k = len(m)
        if k == len(order): yield dict(zip(order, m)); return
        v = order[k]
        for w in VB:
            if w in m or len(A[v]) != len(B[w]): continue
            if all((order[i] in A[v]) == (m[i] in B[w]) for i in range(k)): yield from ext(m + [w])
    yield from ext([])
def d2(G, a, b):
    d = [a[i] - b[i] for i in range(3)]
    return sp.expand(sum(d[i] * G[i][j] * d[j] for i in range(3) for j in range(3)))

T = [s for s in json.load(open(sys.argv[1])) if s['id'] == '6-1'][0]
TV, TF = hull_exact([tuple(p) for p in T['corners']]); TE = graph(TV, TF)
print('6-1', len(TV), 'corners', len(TE), 'edges', formula(TV, TF, TE))
lam, w = sp.symbols('lam w')

def test(name, symV, syms, rep, G, ranges):
    """symV: label -> symbolic point; rep: rational sample for the generic combinatorics"""
    sub = dict(zip(syms, rep))
    num = {k: tuple(Fr(str(sp.nsimplify(sp.sympify(x).subs(sub)))) for x in v) for k, v in symV.items()}
    V, F = hull_exact(list(num.values())); E = graph(V, F)
    lab = {num[k]: k for k in num}
    print('==', name, 'members at', rep, ':', len(V), 'corners', len(E), 'edges', formula(V, F, E))
    if len(V) != len(TV) or formula(V, F, E) != formula(TV, TF, TE):
        print('   formula differs from 6-1; no similarity possible'); return
    sols = set(); n_iso = 0
    for m in isos(TV, TE, V, E):
        n_iso += 1
        eqs = []
        for a, b in itertools.combinations(TV, 2):
            t = sum((a[i] - b[i])**2 for i in range(3))
            eqs.append(sp.numer(sp.together(d2(G, symV[lab[m[a]]], symV[lab[m[b]]]) - lam * t)))
        eqs = [sp.expand(e) for e in eqs if sp.expand(e) != 0]
        gb = sp.groebner(eqs + [lam * w - 1], *(list(syms) + [lam, w]), order='lex')
        if list(gb.exprs) != [1]: sols.add(str(list(gb.exprs)))
    print('   graph isomorphisms', n_iso, '; isomorphisms with a solution:', len(sols))
    for s in sols: print('   SOLUTION', s, ' (admissible range:', ranges, ')')

f, h1, h2, e, h, k = sp.symbols('f h1 h2 e h k')
for name, n in (('8-XXI-1', 4), ('8-XXII-1', 6), ('8-XXIII-1', 3)):
    V = O8.c_join(n, True)(f, h1, h2, e)['V']
    test(name, {kk: tuple(sp.sympify(x) for x in v) for kk, v in V.items()}, (f, h1, h2, e),
         (sp.Rational(1, 4), 1, sp.Rational(1, 2), sp.Rational(1, 3)), O8.PGRAM[n], '0 < f < 1/2, h1, h2, e > 0')

# 8-XIV: a third of Part IV's 13-III (layer height h, corrugation k; Part IV fixes k = 1 and needs h >= 1),
# cut by the vertical half-planes 0 <= (-2,-1,0).z and 0 <= (-1,1,0).z (Lean: goldberg8XIV = hexMap '' (cell13 cap t13cone))
R = sp.Rational
cell = [((-1, 1), R(1, 2), 0), ((-1, 1), R(-1, 2), 1), ((R(-2, 3), R(1, 3)), 0, 0), ((R(-2, 3), R(1, 3)), 0, 1),
        ((R(-1, 3), R(-1, 3)), 0, 0), ((R(-1, 3), R(-1, 3)), 0, 1), ((R(-1, 3), R(2, 3)), 0, 0), ((R(-1, 3), R(2, 3)), 0, 1),
        ((0, -1), R(1, 2), 0), ((0, -1), R(-1, 2), 1), ((0, 0), R(1, 2), 1), ((R(1, 3), R(-2, 3)), 0, 0), ((R(1, 3), R(-2, 3)), 0, 1),
        ((R(1, 3), R(1, 3)), 0, 0), ((R(1, 3), R(1, 3)), 0, 1), ((R(2, 3), R(-1, 3)), 0, 0), ((R(2, 3), R(-1, 3)), 0, 1),
        ((1, 0), R(1, 2), 0), ((1, 0), R(-1, 2), 1)]
# each point: (x, y), a, b with z = a k + b h; at k = 1 this is Lean's cell13Fam h (cell13 = h = 2)
P13 = {i: (sp.sympify(xy[0]), sp.sympify(xy[1]), a * k + b * h) for i, (xy, a, b) in enumerate(cell)}
N1, N2 = (-2, -1, 0), (-1, 1, 0)
def third(hv, kv):
    num = {i: tuple(Fr(str(sp.sympify(c).subs({h: hv, k: kv}))) for c in p) for i, p in P13.items()}
    V, F = hull_exact(list(num.values())); E = graph(V, F)
    inv = {num[i]: i for i in num}
    cand = {}
    dotn = lambda n, p: n[0] * p[0] + n[1] * p[1]
    for v in V:
        if dotn(N1, v) >= 0 and dotn(N2, v) >= 0: cand[v] = ('v', inv[v])
    for a, b in E:
        for N, O in ((N1, N2), (N2, N1)):
            da, db = dotn(N, a), dotn(N, b)
            if da * db < 0:
                t = Fr(da, 1) / (da - db)
                x = tuple(a[i] + t * (b[i] - a[i]) for i in range(3))
                if dotn(O, x) >= 0: cand[x] = ('e', inv[a], inv[b], N)
    for n, d, on in F:          # the axis x = y = 0 meets facet planes
        if n[2] != 0:
            z = Fr(d, 1) / n[2]; x = (Fr(0), Fr(0), z)
            if all(nn[0] * x[0] + nn[1] * x[1] + nn[2] * x[2] <= dd for nn, dd, _ in F): cand[x] = ('a', tuple(sorted(inv[p] for p in on))[:3])
    W, FW = hull_exact(list(cand.keys()))
    return {x: cand[x] for x in W}
lab = third(2, 1)
sym = {}
for j, (x, how) in enumerate(sorted(lab.items())):
    if how[0] == 'v': sym['p%d' % j] = P13[how[1]]
    elif how[0] == 'e':
        A, B, N = P13[how[1]], P13[how[2]], how[3]
        da = N[0] * A[0] + N[1] * A[1]; db = N[0] * B[0] + N[1] * B[1]; t = da / (da - db)
        sym['p%d' % j] = tuple(sp.simplify(A[i] + t * (B[i] - A[i])) for i in range(3))
    else:
        A, B, C = (P13[i] for i in how[1])
        nrm = sp.Matrix(B) - sp.Matrix(A); nrm2 = sp.Matrix(C) - sp.Matrix(A); nn = nrm.cross(nrm2)
        z = sp.simplify((nn.dot(sp.Matrix(A))) / nn[2])
        sym['p%d' % j] = (sp.Integer(0), sp.Integer(0), z)
for hv in (2, 3):
    chk = third(hv, 1)
    assert sorted(chk) == sorted(tuple(Fr(str(sp.sympify(c).subs({h: hv, k: 1}))) for c in p) for p in sym.values()), 'symbolic third differs at h=%d' % hv
test('8-XIV', sym, (h, k), (2, 1), O8.PGRAM[3], 'h > k > 0 (Part IV: h > 1 at k = 1)')

# Is the combinatorial type constant over the admissible range?  For every facet of the generic member, the
# orientation determinant of (three spanning corners of the facet, any other corner) as a polynomial in the parameters:
# corners on the facet must give 0 identically, the others a nonzero polynomial; we print the irreducible factors.
def type_factors(name, symV, syms, rep):
    sub = dict(zip(syms, rep))
    num = {kk: tuple(Fr(str(sp.nsimplify(sp.sympify(x).subs(sub)))) for x in v) for kk, v in symV.items()}
    V, F = hull_exact(list(num.values())); lab = {num[kk]: kk for kk in num}
    facs = set(); bad = []
    for n, d, on in F:
        L = [lab[p] for p in on if p in V]
        for a, b, c in itertools.combinations(L, 3):
            M = sp.Matrix([[num[x][i] - num[a][i] for i in range(3)] for x in (b, c)])
            if M[0, :].cross(M[1, :]) != sp.zeros(1, 3): break
        A = sp.Matrix(symV[a])
        for q in symV:
            D = sp.factor(sp.Matrix([list(sp.Matrix(symV[x]) - A) for x in (b, c, q)]).det())
            if q in L:
                if sp.simplify(D) != 0: bad.append((L, q))
            else:
                for fac, mult in sp.factor_list(D)[1]: facs.add(str(fac))
    print('   type check', name, ': coplanarity failures', bad, '; factors of the side determinants:', sorted(facs))
for name, n in (('8-XXI-1', 4), ('8-XXII-1', 6), ('8-XXIII-1', 3)):
    V = O8.c_join(n, True)(f, h1, h2, e)['V']
    type_factors(name, {kk: tuple(sp.sympify(x) for x in v) for kk, v in V.items()}, (f, h1, h2, e), (sp.Rational(1, 4), 1, sp.Rational(1, 2), sp.Rational(1, 3)))
type_factors('8-XIV', sym, (h, k), (2, 1))

# the ends of the pinwheel range, f = 0 and f = 1/2 (Part III: 0 <= f <= 1/2)
for fv in (0, sp.Rational(1, 2)):
    for name, n in (('8-XXI-1', 4), ('8-XXII-1', 6), ('8-XXIII-1', 3)):
        V = O8.c_join(n, True)(fv, h1, h2, e)['V']
        test('%s at f = %s' % (name, fv), {kk: tuple(sp.sympify(x) for x in v) for kk, v in V.items()}, (h1, h2, e),
             (1, sp.Rational(1, 2), sp.Rational(1, 3)), O8.PGRAM[n], 'h1, h2, e > 0')
