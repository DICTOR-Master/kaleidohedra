#!/usr/bin/env python3
"""Goldberg Revisited: Knowns and Unknowns -- step 1, slice: the space-filling octahedra.

Sources: M. Goldberg, On the space-filling octahedra, Geom. Dedicata 10 (1981) 323-335 (types 8-I ... 8-XXXVI, table pp. 329-335);
M. Goldberg, On the space-filling decahedra, Structural Topology 7 (1982) 39-44 (8-XXXIX, p. 41); P. J. Federico, Polyhedra with
4 to 8 faces, Geom. Dedicata 3 (1975) 469-481 (Table I: face formula, vertex formula, symmetry, complexity of the 257 octahedra).

Goldberg's table prints, for every octahedron: symbol, name, Federico number F, number of edges, face formula, vertex formula and
(for fragments) the fraction of the parent.  For every entry this script
  1. builds the piece exactly from Goldberg's construction (free parameters as sympy symbols; a rational representative and a
     second rational point; faces planar identically in the parameters),
  2. checks every printed item: edge count, face formula, vertex formula, F (by the combinatorial invariants of Federico's
     Table I: face and vertex formula, automorphism-group order, number of spanning trees), V = E - 6, fraction of the parent,
  3. builds and verifies an exact tiling certificate (pieces of one period, period lattice; all pieces directly congruent to
     the representative, interiors pairwise disjoint modulo the lattice, volumes summing to the period; and, where Goldberg
     names a parent, the pieces of one parent fill it),
  4. computes the Dehn invariant exactly (control: zero).
Prints FINAL ok only if every certificate and every Dehn control passes; printed-table disagreements are findings.
Run: python3 octahedra.py [symbols...]   (needs sympy; imports pentahedra.py from this folder for the exact polytope tools)
"""
import itertools, functools, json, sys, os, re, math
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sympy as sp
import pentahedra as P5
from pentahedra import (Piece, verify_certificate, congruences, Aff, aff_from_points, d2, sub, add, dot, cross, det3, inv3,
                        mat_vec, scl, uniq, solve3, from_halfspaces, hull, volume, disjoint, IDENT)

DATA = os.path.join(HERE, '..', 'data')
R = sp.Rational
I3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
GP = [[R(1), R(1, 2), 0], [R(1, 2), R(1), 0], [0, 0, R(1)]]   # basis b1 = (1,0,0), b2 = (1/2, sqrt3/2, 0), b3 = (0,0,1)

def Fq(x):
    x = sp.nsimplify(x) if not isinstance(x, (int, Fr)) else x
    if isinstance(x, Fr): return x
    x = sp.Rational(x)
    return Fr(int(x.p), int(x.q))
def Fvec(v): return tuple(Fq(x) for x in v)
def mapP(A, P): return Piece([A(p) for p in P.pts])
def Gf(G): return [[Fr(str(x)) for x in r] for r in G]

# ------------------------------------------------------------------ Federico (1975) Table I, octahedra 45-301
# columns: number, face formula, vertex formula, automorphism-group order (blank in print = 1), complexity (A/B tie marks kept).
# Rows 45-103 and 240-301 from the text layer of the library PDF, rows 104-239 read from the page images (pp. 472-474).
FED_TXT = """45 20042 (12) 4 6240|46 11213 (12) 1 6235|47 11132 (12) 1 6435|48 10322 (12) 2 6555|49 4004 (12) 24 6000|50 3113 (12) 2 6320
51 2222 (12) 4 7140|52 2222 (12) 2 6580|53 2141 (12) 2 7344|54 2060 (12) 24 8100|55 1412 (12) 4 7280|56 1331 (12) 2 7797
57 602 (12) 12 7350|58 440 (12) 8 8640|59 11033 1(10) 1 4046|60 11033 1(10) 1 4014|61 10304 1(10) 2 3965|62 10223 1(10) 1 4094
63 10223 1(10) 1 4121|64 10223 1(10) 2 4144|65 10142 1(10) 1 4241|66 2204 1(10) 1 4016|67 2204 1(10) 4 4200|68 2123 1(10) 1 4331
69 2123 1(10) 1 4310|70 2123 1(10) 1 4176|71 2123 1(10) 2 4131|72 2123 1(10) 1 4109|73 2123 1(10) 2 4320|74 2042 1(10) 4 4680
75 2042 1(10) 1 4446|76 1313 1(10) 1 A4526|77 1313 1(10) 1 4181|78 1313 1(10) 1 4416|79 1313 1(10) 2 4424|80 1232 1(10) 1 4670
81 1232 1(10) 2 4560|82 1232 1(10) 1 B4526|83 1232 1(10) 2 4662|84 1232 1(10) 1 4779|85 1232 1(10) 2 4784|86 1232 1(10) 2 4321
87 1232 1(10) 1 4496|88 1151 1(10) 2 5085|89 1151 1(10) 1 4934|90 422 1(10) 4 5040|91 422 1(10) 1 4871|92 422 1(10) 2 4830
93 422 1(10) 2 4585|94 341 1(10) 2 5184|95 341 1(10) 1 5256|96 260 1(10) 4 5544|97 10124 109 2 2501|98 10124 109 1 2478
99 10124 28 2 2553|100 10124 28 1 2559|101 10043 109 2 2576|102 10043 28 2 2639|103 2024 28 2 2622|104 2024 28 1 2592
105 2024 28 2 2562|106 2024 28 1 2601|107 1214 109 2 2533|108 1214 109 1 2688|109 1214 28 2 2730|110 1214 28 1 2754
111 1214 28 1 2610|112 1214 28 1 2637|113 1214 28 1 2631|114 1214 28 1 2656|115 1214 28 1 2669|116 1214 28 1 2736
117 1214 28 2 A2805|118 1133 109 1 2781|119 1133 28 1 2913|120 1133 28 1 2937|121 1133 28 1 2864|122 1133 28 1 2817
123 1133 28 1 A2847|124 1133 28 1 2862|125 1133 28 1 2848|126 1133 28 1 2752|127 1133 28 1 2687|128 1133 28 1 2703
129 1133 28 1 2718|130 1133 28 1 2799|131 1133 28 1 2896|132 1133 28 1 2886|133 1052 109 2 2982|134 1052 109 2 2831
135 1052 28 1 2927|136 1052 28 4 3120|137 1052 28 2 3102|138 404 28 1 B2805|139 404 28 4 2640|140 404 28 8 2940
141 323 109 2 2907|142 323 109 1 2797|143 323 28 1 B3036|144 323 28 1 3051|145 323 28 1 2863|146 323 28 1 2917
147 323 28 1 2743|148 323 28 1 B2847|149 323 28 2 3024|150 323 28 1 2949|151 323 28 2 2941|152 323 28 2 2958
153 323 28 2 2987|154 242 109 2 A3036|155 242 109 2 3108|156 242 28 1 A3132|157 242 28 1 3037|158 242 28 1 3195
159 242 28 2 A3192|160 242 28 1 B3132|161 242 28 2 B3192|162 242 28 2 3162|163 242 28 4 3150|164 242 28 2 3072
165 242 28 2 3074|166 242 28 1 3007|167 242 28 2 2832|168 242 28 2 3168|169 233 28 1 3219|170 161 28 1 3324
171 161 28 2 3363|172 80 28 16 3528|173 10025 1008 2 1479|174 10025 117 2 1537|175 1115 117 1 1570|176 1115 117 1 1602
177 1115 117 1 1600|178 1115 36 1 1648|179 1115 36 1 1657|180 1115 36 1 A1633|181 1034 1008 2 1639|182 1034 117 2 1722
183 1034 117 1 A1705|184 1034 117 1 1647|185 1034 117 1 1632|186 1034 117 1 1744|187 1034 36 2 1776|188 1034 36 1 1777
189 1034 36 1 1712|190 1034 36 1 1681|191 1034 36 6 A1815|192 305 117 2 1653|193 305 36 1 1676|194 305 36 6 1734
195 224 1008 4 1680|196 224 117 1 1762|197 224 117 1 1765|198 224 117 1 1746|199 224 117 1 1687|200 224 117 1 1655
201 224 117 1 1789|202 224 36 2 1855|203 224 36 1 A1828|204 224 36 2 1843|205 224 36 1 1810|206 224 36 1 B1828
207 224 36 2 1785|208 224 36 1 A1792|209 224 36 1 1818|210 224 36 1 B1705|211 224 36 1 1735|212 224 36 1 1778
213 224 36 1 1753|214 224 36 1 1770|215 224 36 2 B1633|216 224 36 1 1834|217 224 36 2 1869|218 224 36 2 1802
219 215 36 1 1696|220 143 117 1 1822|221 143 117 1 A1852|222 143 117 1 B1852|223 143 117 1 B1815|224 143 117 1 B1792
225 143 117 1 1727|226 143 117 2 1885|227 143 36 2 A1920|228 143 36 1 1890|229 143 36 1 1918|230 143 36 1 1840
231 143 36 1 1760|232 143 36 1 1823|233 143 36 2 1903|234 143 36 1 1939|235 143 36 1 B1920|236 143 36 2 1947
237 143 36 1 1872|238 143 36 1 1930|239 143 36 1 1942|240 143 36 2 1938|241 62 117 2 1932|242 62 36 2 2014
243 62 36 2 2037|244 62 36 2 2002|245 62 36 12 1728|246 62 36 2 1968|247 10007 10007 14 841|248 1016 1016 1 937
249 1016 125 1 992|250 206 206 2 962|251 206 125 2 B1015|252 206 44 2 1040|253 125 1016 1 992|254 125 206 2 B1015
255 125 125 1 985|256 125 125 2 1024|257 125 125 1 1025|258 125 125 1 1033|259 125 125 1 1049|260 125 125 1 1058
261 125 125 1 1058|262 125 125 1 1060|263 125 125 1 1066|264 125 125 1 1082|265 125 44 2 1008|266 125 44 2 1065
267 125 44 1 1073|268 125 44 1 A1088|269 125 44 1 1103|270 125 44 1 1115|271 125 44 2 1122|272 44 206 2 1040
273 44 125 2 1008|274 44 125 2 1065|275 44 125 1 1073|276 44 125 1 A1088|277 44 125 1 1103|278 44 125 1 1115
279 44 125 2 1122|280 44 44 2 B1088|281 44 44 1 1145|282 44 44 8 1152|283 44 44 1 1156|284 44 44 2 1166
285 44 44 2 1166|286 44 44 2 1170|287 44 44 8 1176|288 44 44 8 1176|289 107 1024 2 560|290 107 133 2 615
291 26 1024 4 576|292 26 214 2 585|293 26 214 1 593|294 26 133 1 608|295 26 133 1 633|296 26 133 2 638
297 26 133 2 644|298 26 52 2 663|299 26 52 4 672|300 8 60 48 384|301 8 42 4 336"""
FED = {}
for chunk in FED_TXT.replace('\n', '|').split('|'):
    a = chunk.split()
    FED[int(a[0])] = dict(faces=a[1], verts=a[2], sym=int(a[3]), cx=int(a[4].lstrip('AB')), cx_print=a[4])
assert sorted(FED) == list(range(45, 302))

# ------------------------------------------------------------------ combinatorics
def fmt_formula(counts, lo=3):
    """counts: dict size -> number; Goldberg / Federico string, largest first, rightmost = size lo; numbers >= 10 in parentheses"""
    hi = max(counts)
    return ''.join((str(counts.get(k, 0)) if counts.get(k, 0) < 10 else '(%d)' % counts[k]) for k in range(hi, lo - 1, -1))

def graph_of(P):
    n = len(P.pts); adj = [set() for _ in range(n)]
    for i, j in P.edges: adj[i].add(j); adj[j].add(i)
    return adj

def spanning_trees(adj):
    n = len(adj)
    M = [[Fr(0)] * (n - 1) for _ in range(n - 1)]
    for i in range(1, n):
        M[i-1][i-1] = Fr(len(adj[i]))
        for j in adj[i]:
            if j > 0: M[i-1][j-1] -= 1
    # exact Gaussian elimination
    det = Fr(1); m = n - 1
    for c in range(m):
        p = next((r for r in range(c, m) if M[r][c] != 0), None)
        if p is None: return 0
        if p != c: M[c], M[p] = M[p], M[c]; det = -det
        det *= M[c][c]
        for r in range(c + 1, m):
            f = M[r][c] / M[c][c]
            if f: M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return int(det)

def automorphisms(adj):
    n = len(adj); cnt = 0
    deg = [len(a) for a in adj]
    def bt(f):
        nonlocal cnt
        i = len(f)
        if i == n: cnt += 1; return
        for j in range(n):
            if j in f or deg[j] != deg[i]: continue
            if all(((k in adj[i]) == (f[k] in adj[j])) for k in range(i)): bt(f + [j])
    bt([])
    return cnt

def combinatorics(P):
    adj = graph_of(P)
    fc = {}
    for f in P.faces: fc[len(f['verts'])] = fc.get(len(f['verts']), 0) + 1
    vc = {}
    for a in adj: vc[len(a)] = vc.get(len(a), 0) + 1
    out = dict(n_faces=len(P.faces), n_edges=len(P.edges), n_vertices=len(P.pts),
               face_formula=fmt_formula(fc), vertex_formula=fmt_formula(vc))
    if len(P.faces) == 8:
        out['complexity'] = spanning_trees(adj); out['automorphisms'] = automorphisms(adj)
        out['federico'] = [k for k, r in FED.items() if r['faces'] == out['face_formula'] and r['verts'] == out['vertex_formula']
                           and r['sym'] == out['automorphisms'] and r['cx'] == out['complexity']]
    return out

def comb_isomorphic(P, Q):
    """combinatorial equivalence of two polyhedra (face lattices), by graph isomorphism of the vertex-edge graphs"""
    a, b = graph_of(P), graph_of(Q)
    if len(a) != len(b) or sorted(map(len, a)) != sorted(map(len, b)): return False
    n = len(a)
    def bt(f):
        i = len(f)
        if i == n: return True
        for j in range(n):
            if j in f or len(b[j]) != len(a[i]): continue
            if all(((k in a[i]) == (f[k] in b[j])) for k in range(i)):
                if bt(f + [j]): return True
        return False
    return bt([])

# ------------------------------------------------------------------ Dehn invariant (exact)
def sqfree(q):
    """q > 0 rational -> (r, d): sqrt(q) = r sqrt(d), r rational, d squarefree integer"""
    m = q.numerator * q.denominator
    fac = sp.factorint(m); s = 1; d = 1
    for p, e in fac.items():
        s *= p ** (e // 2); d *= p ** (e % 2)
    return Fr(s, q.denominator), d

def dihedral_cos_q(G, Gi, n1, n2):
    """cos of the interior dihedral angle between outward normals n1, n2 (covectors): (sign, cos^2)"""
    def q(a, b): return sum(Gi[r][c] * a[r] * b[c] for r in range(3) for c in range(3))
    num = q(n1, n2); den = q(n1, n1) * q(n2, n2)
    return -num, (num * num) / den    # cos = -num / sqrt(den); returns (-num sign carrier, cos^2)

def dehn(P, G):
    """D = sum_e l_e (x) theta_e.  Edge lengths l_e = r_e sqrt(d_e) (d squarefree).  For each d: Phi_d = sum r_e theta_e.
    D = 0 is proved when every Phi_d is a rational multiple of pi, shown exactly by prod (cos + i sin)^(M r_e) = exp(i M Phi_d)."""
    Gq = Gf(G); Gi = inv3(Gq)
    fn = {}
    for f in P.faces:
        for t in range(len(f['verts'])):
            e = frozenset((f['verts'][t], f['verts'][(t + 1) % len(f['verts'])]))
            fn.setdefault(e, []).append(f['n'])
    classes = {}
    for (i, j) in P.edges:
        n1, n2 = fn[frozenset((i, j))]
        sgn, c2 = dihedral_cos_q(Gq, Gi, n1, n2)
        r, d = sqfree(d2(Gq, P.pts[i], P.pts[j]))
        key = (1 if sgn > 0 else (-1 if sgn < 0 else 0), c2)
        cl = classes.setdefault(d, {})
        cl[key] = cl.get(key, Fr(0)) + r
    import mpmath
    mpmath.mp.dps = 60
    report = {}; ok = True
    NIV = {Fr(0): (Fr(1,2), Fr(1,2)), Fr(1,4): (Fr(1,3), Fr(2,3)), Fr(1,2): (Fr(1,4), Fr(3,4)), Fr(3,4): (Fr(1,6), Fr(5,6))}
    for d, cl in sorted(classes.items()):
        ratpart = Fr(0); acute = {}
        for (s, c2), r in cl.items():
            if c2 in NIV: ratpart += r * (NIV[c2][0] if s > 0 else NIV[c2][1])     # Niven: a rational multiple of pi, exactly
            elif s > 0: acute[c2] = acute.get(c2, Fr(0)) + r
            else: acute[c2] = acute.get(c2, Fr(0)) - r; ratpart += r               # obtuse angle = pi - (acute angle with the same cos^2)
        terms = [(1, c2, r) for c2, r in acute.items() if r != 0]
        phi = mpmath.mpf(0)
        for s, c2, r in terms:
            c = s * mpmath.sqrt(mpmath.mpf(c2.numerator) / c2.denominator)
            phi += mpmath.mpf(r.numerator) / r.denominator * mpmath.acos(c)
        x = phi / mpmath.pi
        hit = None
        for N in range(1, 361):
            k = int(mpmath.nint(x * N))
            if abs(x * N - k) < mpmath.mpf(10) ** -45: hit = Fr(k, N); break
        if hit is None:
            report[str(d)] = dict(phi_over_pi=str(mpmath.nstr(x + mpmath.mpf(ratpart.numerator) / ratpart.denominator, 20)), rational_multiple_of_pi=False); ok = False; continue
        M = 1
        for _, _, r in terms: M = M * r.denominator // math.gcd(M, r.denominator)
        z = sp.Integer(1)
        for s, c2, r in terms:
            n = int(r * M)
            if n == 0: continue
            c = s * sp.sqrt(sp.Rational(c2.numerator, c2.denominator)); sn = sp.sqrt(1 - sp.Rational(c2.numerator, c2.denominator))
            w = sp.expand((c + sp.I * sn) ** abs(n))
            if n < 0: w = sp.expand((c - sp.I * sn) ** abs(n))
            z = sp.expand(z * w)
        tgt = sp.pi * hit * M
        re_, im_ = sp.expand(sp.re(z) - sp.cos(tgt)), sp.expand(sp.im(z) - sp.sin(tgt))
        exact = P5.is_zero(re_) and P5.is_zero(im_)
        report[str(d)] = dict(phi_over_pi=str(hit + ratpart), rational_multiple_of_pi=exact, irrational_angle_classes=len(terms))
        ok = ok and exact
    return dict(zero=ok, classes=report,
                text='for every squarefree d, sum over edges of length r sqrt(d) of r * angle is a rational multiple of pi' if ok else 'NOT SHOWN ZERO')

# ------------------------------------------------------------------ construction modes
def eval_construction(data):
    """data: {'V': {name: point}} or {'H': [(normal, offset), ...]} with rational sympy entries -> (Piece, labels or None)"""
    if 'V' in data:
        L = {k: Fvec(v) for k, v in data['V'].items()}
        return PieceV(list(L.values())), L
    H = [(Fvec(n), Fq(c)) for n, c in data['H']]
    return Piece(from_halfspaces(H)), None

def symbolic_planarity(cfun, syms, rep):
    """every face of the representative stays planar identically in the parameters (V mode: 4-point determinants vanish;
       H mode: at each vertex the incident planes stay concurrent)"""
    if not syms: return dict(checked='no free parameters', faces_planar_for_all_parameters=True)
    Ds = cfun(*syms); Dn = cfun(*[sp.sympify(x) for x in rep])
    P, L = eval_construction(Dn)
    if 'V' in Ds:
        lab = {}
        for k, v in L.items(): lab.setdefault(v, []).append(k)
        ok = True
        for f in P.faces:
            ks = [lab[P.pts[i]][0] for i in f['verts']]
            p0 = Ds['V'][ks[0]]
            for extra in ks[3:]:
                M = sp.Matrix([[Ds['V'][ks[t]][i] - p0[i] for i in range(3)] for t in (1, 2)] + [[Ds['V'][extra][i] - p0[i] for i in range(3)]])
                if sp.simplify(M.det()) != 0: ok = False
        # coincident labels stay coincident
        for v, ks in lab.items():
            for k in ks[1:]:
                if any(sp.simplify(Ds['V'][k][i] - Ds['V'][ks[0]][i]) != 0 for i in range(3)): ok = False
        return dict(mode='named points', faces_planar_for_all_parameters=ok)
    Hn = [(Fvec(n), Fq(c)) for n, c in Dn['H']]
    ok = True
    for v in P.pts:
        inc = [t for t, (n, c) in enumerate(Hn) if dot(n, v) == c]
        base = None
        for tri in itertools.combinations(inc, 3):
            if det3(*[Hn[t][0] for t in tri]) != 0: base = tri; break
        A = sp.Matrix([[sp.expand(y) for y in Ds['H'][t][0]] for t in base]); b = sp.Matrix([sp.expand(Ds['H'][t][1]) for t in base])
        x = (A.adjugate() * b) / sp.factor(A.det())        # Cramer's rule (no pivoting on expressions that vanish identically)
        for t in inc:
            if sp.simplify(sum(Ds['H'][t][0][i] * x[i] for i in range(3)) - Ds['H'][t][1]) != 0: ok = False
    return dict(mode='half-spaces', faces_planar_for_all_parameters=ok)

# ------------------------------------------------------------------ geometry helpers
def V3(*a): return tuple(sp.sympify(x) for x in a)
def plane(p, q, r, keep):
    """half-space (n, c), n.x <= c, bounded by the plane pqr and containing keep (sympy-safe)"""
    u = [q[i] - p[i] for i in range(3)]; w = [r[i] - p[i] for i in range(3)]
    n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
    c = sum(n[i]*p[i] for i in range(3))
    val = sum(n[i]*keep[i] for i in range(3)) - c
    if sp.sympify(val).subs({s: 1 for s in sp.sympify(val).free_symbols}) > 0: n = tuple(-x for x in n); c = -c
    return (n, c)

def hrep_of(pts):
    P = Piece([Fvec(p) for p in pts])
    return [(f['n'], f['c']) for f in P.faces]

def half(n, c): return (tuple(sp.sympify(x) for x in n), sp.sympify(c))

def lin(M, t=(0, 0, 0)): return Aff(M, t)
def rotz90(): return Aff([[0, -1, 0], [1, 0, 0], [0, 0, 1]], (0, 0, 0))
CYC = Aff([[0, 0, 1], [1, 0, 0], [0, 1, 0]], (0, 0, 0))      # (x,y,z) -> (z,x,y)

def group_closure(gens):
    """finite group generated by affine maps (rational)"""
    key = lambda A: (tuple(tuple(r) for r in A.M), A.t)
    G = {key(IDENT): IDENT}; frontier = [IDENT]
    while frontier:
        nf = []
        for A in frontier:
            for g in gens:
                B = g * A
                k = key(B)
                if k not in G: G[k] = B; nf.append(B)
        frontier = nf
        assert len(G) < 400
    return list(G.values())

def stabilizer_maps(P, G, cands):
    """maps from cands that send the point set of P onto itself"""
    S = set(P.pts)
    return [A for A in cands if set(A(p) for p in P.pts) == S]

# ------------------------------------------------------------------ generic certificate assembly
def fill_check(parent_pts, frags):
    """the fragments lie in the parent, are pairwise disjoint and fill its volume"""
    C = Piece(parent_pts); H = [(f['n'], f['c']) for f in C.faces]
    inside = all(all(dot(n, p) <= c for n, c in H) for P in frags for p in P.pts)
    disj = all(disjoint(a, b) for a, b in itertools.combinations(frags, 2))
    return dict(inside=inside, disjoint=disj, volume_equal=(sum(P.vol for P in frags) == C.vol), n=len(frags))

def cert_from_parent(frag, sub_maps, parent_pts, parent_maps, lattice, G, text, region='parent', expect=None):
    """frag: Piece in the reference parent; sub_maps: symmetries of the parent whose images of frag partition it;
       parent_maps: affine maps placing the parent copies of one period."""
    frags = [mapP(g, frag) for g in sub_maps]
    pieces = [mapP(M, q) for M in parent_maps for q in frags]
    cont = [('%s (Goldberg: %d congruent parts)' % (region, expect or len(frags)), [parent_maps[0](p) for p in parent_pts], list(range(len(frags))), expect or len(frags))]
    return dict(pieces=pieces, lattice=lattice, G=G, containers=cont, text=text)

def run_cert(ref, c):
    v = verify_certificate(ref, c['pieces'], c['lattice'], Gf(c['G']), c['containers'])
    v['description'] = c['text']
    return v

# ------------------------------------------------------------------ parents
def H_of(Hlist): return [half(n, c) for n, c in Hlist]
def pts_of_H(H): return from_halfspaces([(Fvec(n), Fq(c)) for n, c in H])

def H_pencil():   # pencil cube: cube [-1/2,1/2]^3 capped on z = +-1/2 by cube-centre pyramids (apexes (0,0,+-1))
    H = [((1,0,0), R(1,2)), ((-1,0,0), R(1,2)), ((0,1,0), R(1,2)), ((0,-1,0), R(1,2))]
    for s in (1, -1):
        for t in (1, -1): H += [((s,0,t), 1), ((0,s,t), 1)]
    return H_of(H)
def H_rd():       # rhombic dodecahedron |x|+|y|, |y|+|z|, |x|+|z| <= 2 (cube [-1,1]^3 with its six neighbours' pyramids)
    H = []
    for a, b in ((0,1), (1,2), (0,2)):
        for s in (1, -1):
            for t in (1, -1):
                n = [0,0,0]; n[a] = s; n[b] = t; H.append((tuple(n), 2))
    return H_of(H)
def H_to():       # truncated octahedron 14-I: permutations of (0, +-1, +-2)
    H = []
    for i in range(3):
        for s in (1, -1):
            n = [0,0,0]; n[i] = s; H.append((tuple(n), 2))
    for s in itertools.product((1, -1), repeat=3): H.append((s, 3))
    return H_of(H)
def H_16I():      # 16-I as the Voronoi cell of the diamond point set (scale: FCC = even vectors with sum = 0 mod 4, plus (1,1,1))
    H = []
    for s in ((1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1)):
        H.append((s, R(3,2)))                                         # the four hexagons (bisectors of the 4 nearest sites)
    for v in itertools.product((2, -2, 0), repeat=3):                 # the twelve triangles (bisectors of the 12 FCC neighbours)
        if sorted(map(abs, v)) == [0, 2, 2] and sum(v) % 4 == 0: H.append((v, 4))
    return H_of(H)

PENCIL_MAPS = [IDENT, Aff([[0,0,1],[1,0,0],[0,1,0]], (1,0,0)), Aff([[0,1,0],[0,0,1],[1,0,0]], (0,1,0))]
PENCIL_LAT = [(2,0,0), (0,2,0), (1,1,1)]      # pencil cubes on unit cubes centred at integer points not all of one parity
FCC = [(2,2,0), (2,0,2), (0,2,2)]
BCC4 = [(4,0,0), (0,4,0), (2,2,2)]

def sector_H(axis, u, w, centre=(0,0,0)):
    """wedge {x: det(axis, u, x-c) >= 0, det(axis, x-c, w) >= 0} between half-planes through an axis"""
    n1 = (axis[1]*u[2]-axis[2]*u[1], axis[2]*u[0]-axis[0]*u[2], axis[0]*u[1]-axis[1]*u[0])
    n2 = (w[1]*axis[2]-w[2]*axis[1], w[2]*axis[0]-w[0]*axis[2], w[0]*axis[1]-w[1]*axis[0])
    out = []
    for n in (n1, n2):
        nn = tuple(-sp.sympify(x) for x in n); out.append((nn, sum(nn[i]*centre[i] for i in range(3))))
    return out

def rot_axis_maps(axis_dir, k, centre=(0,0,0)):
    """the rotations by multiples of 2 pi / k about a lattice-symmetric axis, as found among the signed permutation matrices"""
    out = []
    for perm in itertools.permutations(range(3)):
        for sg in itertools.product((1, -1), repeat=3):
            M = [[0]*3 for _ in range(3)]
            for i in range(3): M[i][perm[i]] = sg[i]
            if det3(*[tuple(r) for r in M]) != 1: continue
            if mat_vec(M, axis_dir) != tuple(axis_dir): continue
            # order divides k
            A = Aff(M, (0,0,0)); B = A; o = 1
            while tuple(tuple(r) for r in B.M) != ((1,0,0),(0,1,0),(0,0,1)): B = A * B; o += 1
            if k % o == 0:
                t = sub(centre, mat_vec(M, centre)); out.append(Aff(M, t))
    return out

def signed_perms(det_one=True):
    out = []
    for perm in itertools.permutations(range(3)):
        for sg in itertools.product((1, -1), repeat=3):
            M = [[0]*3 for _ in range(3)]
            for i in range(3): M[i][perm[i]] = sg[i]
            if det_one and det3(*[tuple(r) for r in M]) != 1: continue
            out.append(Aff(M, (0,0,0)))
    return out

def subgroup_partition(frag, parent, cands, need):
    """choose maps from cands (symmetries of the parent) whose images of frag are pairwise disjoint; returns `need` of them"""
    chosen = [IDENT]; imgs = [frag]
    for A in cands:
        Q = mapP(A, frag)
        if set(Q.pts) == set(frag.pts): continue
        if all(disjoint(Q, X) for X in imgs): chosen.append(A); imgs.append(Q)
        if len(chosen) == need: break
    assert len(chosen) == need, (len(chosen), need)
    return chosen

# ================================================================== ENTRIES
ENTRIES = []
def entry(key, name, page, printed, cons, syms, reps, cert, G, desc, parent=None, notes=None):
    ENTRIES.append(dict(key=key, name=name, page=page, printed=printed, cons=cons, syms=syms, reps=reps, cert=cert, G=G,
                        desc=desc, parent=parent, notes=notes or []))
def pr(F, E, ff, vf, frac=None): return dict(F=F, E=E, ff=ff, vf=vf, frac=frac)
sy = sp.symbols
def ev(cons, rep): return eval_construction(cons(*[sp.sympify(x) for x in rep]))[0]

# ---------------- 8-V: deformed equilateral octahedron (pp. 324-325)
OCTX = [(0,0,0), (2,0,0), (1,1,1), (1,1,-1), (1,-1,1), (1,-1,-1)]
def Mt(t): return [[1+t, t, t], [t, 1+t, t], [t, t, 1+t]]
def c_8V(t):
    M = Mt(t)
    return dict(V={k: tuple(sum(M[i][j]*v[j] for j in range(3)) for i in range(3)) for k, v in zip('ABCDEF', OCTX)})
def cert_8V(rep):
    t = Fq(rep[0]); M = Mt(t); P = ev(c_8V, rep)
    A = Aff(M, (0,0,0)); C = Aff([[0,0,1],[1,0,0],[0,1,0]], (0,0,0))
    base = Piece([tuple(Fr(x) for x in v) for v in OCTX])
    pieces = [mapP(A, mapP(g, base)) for g in (IDENT, C, C*C)]
    lat = [mat_vec(M, (2,0,0)), mat_vec(M, (0,2,0)), mat_vec(M, (0,0,2))]
    return dict(pieces=pieces, lattice=lat, G=I3, containers=[], text='cubes of edge 2 at 2Z^3 exploded into face pyramids; pyramid pairs across the x-, y-, z-faces; all deformed by M = I + t J (J = all-ones matrix)')
entry('8-V', 'Deformed equilateral octahedron', '1981 pp. 324-325, 329', pr(300, 12, '8', '60'), c_8V, (sy('t'),), [(R(1,2),), (R(-1,5),)],
      cert_8V, I3, 'square bipyramid O(0,0,0), X(2,0,0), (1,+-1,+-1) (two cube-centre pyramids of edge-2 cubes joined at their square), image under M = I + t J (stretch along x = y = z)')

# ---------------- 8-XXIX: half of 8-V by a central plane cutting six edges (p. 334)
def c_8XXIX(t, a, b):
    M = Mt(t); O = c_8V(t)['V']
    pts = [sp.Matrix(O[k]) for k in 'ABCDEF']
    H = []
    # faces of the octahedron (as planes through 3 vertices), oriented by the centre
    cen = sum(pts, sp.zeros(3, 1)) / 6
    faces = [('A','C','D'),('A','D','F'),('A','F','E'),('A','E','C'),('B','C','D'),('B','D','F'),('B','F','E'),('B','E','C')]
    for f in faces:
        p, q, r = [sp.Matrix(O[k]) for k in f]
        n = (q - p).cross(r - p); c = n.dot(p)
        if sp.simplify(n.dot(cen) - c).subs({x: 0 for x in sp.sympify(n.dot(cen)-c).free_symbols}) > 0: n, c = -n, -c
        H.append((tuple(n), c))
    nrm = (1, a, b)                      # cut normal; plane through the centre
    H.append((nrm, sum(nrm[i]*cen[i] for i in range(3))))
    return dict(H=H)
def cert_8XXIX(rep):
    P = ev(c_8XXIX, rep); t = Fq(rep[0])
    full = ev(c_8V, (rep[0],)); cen = tuple(sum(p[i] for p in full.pts) / 6 for i in range(3))
    inv = Aff([[-1,0,0],[0,-1,0],[0,0,-1]], scl(2, cen))
    other = mapP(inv, P)
    c = cert_8V((rep[0],))
    pieces = []
    M = Mt(t); A = Aff(M, (0,0,0)); Ci = Aff(M, (0,0,0))
    # place the halves in each of the three octahedra of the period by the same maps that place the octahedra
    Ainv = Aff(inv3([[Fr(x) for x in r] for r in M]), (0,0,0))
    C3 = Aff([[0,0,1],[1,0,0],[0,1,0]], (0,0,0))
    for g in (IDENT, C3, C3*C3):
        G_ = A * g * Ainv
        pieces += [mapP(G_, P), mapP(G_, other)]
    return dict(pieces=pieces, lattice=c['lattice'], G=I3, containers=[('octahedron 8-V (2 halves)', full.pts, [0, 1], 2)],
                text='each 8-V of the period cut by the same central plane; the second half is the point reflection of the first')
entry('8-XXIX', 'Hexagonal prismoid (1/2 of deformed equilateral octahedron 8-V)', '1981 pp. 327, 334', pr(191, 15, '1034', '36', R(1,2)),
      c_8XXIX, sy('t a b'), [(0, 1, 0), (R(1,2), -1, 0)], cert_8XXIX, I3,
      '8-V cut by a plane through its centre with normal (1, a, b) meeting six edges (representatives: planes parallel to a face)',
      parent=lambda rep: ev(c_8V, (rep[0],)))

def vertices_only(pts):
    """drop points that are not vertices of their convex hull (points inside an edge or a face)"""
    pts = uniq([tuple(Fr(x) for x in p) for p in pts])
    faces = hull(pts)
    keep = set()
    for f in faces:
        S = f['verts']
        for p in S:
            others = [q for q in S if q != p]
            inside = False
            for a, b in itertools.combinations(others, 2):
                u = sub(pts[b], pts[a]); w = sub(pts[p], pts[a])
                if cross(u, w) == (0, 0, 0) and 0 < dot(w, u) < dot(u, u): inside = True; break
            if not inside:
                for a, b, c in itertools.combinations(others, 3):
                    n = cross(sub(pts[b], pts[a]), sub(pts[c], pts[a]))
                    if n == (0, 0, 0): continue
                    s1 = dot(n, cross(sub(pts[b], pts[a]), sub(pts[p], pts[a])))
                    s2 = dot(n, cross(sub(pts[c], pts[b]), sub(pts[p], pts[b])))
                    s3 = dot(n, cross(sub(pts[a], pts[c]), sub(pts[p], pts[c])))
                    if (s1 > 0 and s2 > 0 and s3 > 0) or (s1 < 0 and s2 < 0 and s3 < 0): inside = True; break
            if not inside: keep.add(p)
    return [pts[i] for i in sorted(keep)]
def PieceV(pts): return Piece(vertices_only(pts))

# ------------------------------------------------------------------ symbolic H-representation from labelled points
def sym_hrep(Vs, Vn, extra=()):
    """faces of the polytope spanned by the labelled points Vn (rational), as planes through three labelled points of Vs (symbolic);
       orientation from the rational point.  extra: additional symbolic half-spaces (n, c)."""
    L = {k: Fvec(v) for k, v in Vn.items()}
    P = PieceV(list(L.values()))
    lab = {}
    for k, v in L.items(): lab.setdefault(v, k)
    H = []
    for f in P.faces:
        ks = [lab[P.pts[i]] for i in f['verts']]
        p, q, r = [sp.Matrix(Vs[k]) for k in ks[:3]]
        n = (q - p).cross(r - p); c = n.dot(p)
        pn, qn, rn = [sp.Matrix(Vn[k]) for k in ks[:3]]
        nn = (qn - pn).cross(rn - pn)
        # outward: compare with the rational face normal
        if sum(nn[i] * f['n'][i] for i in range(3)) < 0: n, c = -n, -c
        H.append((tuple(sp.expand(x) for x in n), sp.expand(c)))
    return H + list(extra)

# ---------------- pencil cube, rhombic dodecahedron (8-XII, 8-XXXV, 8-XIII)
def c_8XII(m): return dict(H=H_pencil() + sector_H((0,0,1), (1, m, 0), (-m, 1, 0)))
PENCIL_MAPS = [Aff(I3, (0,0,1)), Aff([[0,0,1],[1,0,0],[0,1,0]], (1,0,0)), Aff([[0,1,0],[0,0,1],[1,0,0]], (0,1,0))]
def rotz(k):
    M = [[1,0,0],[0,1,0],[0,0,1]]
    for _ in range(k): M = [[-M[1][0], -M[1][1], -M[1][2]], [M[0][0], M[0][1], M[0][2]], M[2]]
    return Aff(M, (0,0,0))
def cert_8XII(rep):
    P = ev(c_8XII, rep)
    return cert_from_parent(P, [rotz(k) for k in range(4)], pts_of_H(H_pencil()), PENCIL_MAPS, PENCIL_LAT, I3,
        'pencil cubes (cube + two cube-centre pyramids) on the unit cubes centred at integer points not all of one parity (Goldberg 1981d); each cut into four by half-planes through its axis at 90 degrees', 'pencil cube', 4)
entry('8-XII', 'Gabled quadrilateral prism (1/4 of 12-faced pencil cube)', '1981 pp. 327, 330', pr(282, 14, '44', '44', R(1,4)),
      c_8XII, (sy('m'),), [(R(1,3),), (R(1,5),)], cert_8XII, I3,
      'pencil cube [-1/2,1/2]^3 + pyramids with apexes (0,0,+-1); quarter between the half-planes through the z-axis in directions (1,m,0) and (-m,1,0), 0 <= m < 1',
      parent=lambda rep: Piece(pts_of_H(H_pencil())))

def c_8XXXV(): return dict(H=H_pencil() + [half((1,0,1), 0)])
def cert_8XXXV(rep):
    P = ev(c_8XXXV, ())
    return cert_from_parent(P, [IDENT, Aff([[-1,0,0],[0,1,0],[0,0,-1]], (0,0,0))], pts_of_H(H_pencil()), PENCIL_MAPS, PENCIL_LAT, I3,
        'pencil cubes as for 8-XII; each cut in two by the plane x + z = 0 through two opposite parallel cube edges (halves exchanged by the half-turn about the y-axis)', 'pencil cube', 2)
entry('8-XXXV', '(1/2 of pencil cube)', '1981 pp. 327, 335', pr(299, 13, '26', '52', R(1,2)), c_8XXXV, (), [(), ()], cert_8XXXV, I3,
      'pencil cube cut by the plane x + z = 0, which contains the cube edges {x = -1/2, z = 1/2} and {x = 1/2, z = -1/2}',
      parent=lambda rep: Piece(pts_of_H(H_pencil())))

def c_8XIII(m): return dict(H=H_rd() + sector_H((0,0,1), (1, m, 0), (-m, 1, 0)))
def cert_8XIII(rep):
    P = ev(c_8XIII, rep)
    return cert_from_parent(P, [rotz(k) for k in range(4)], pts_of_H(H_rd()), [IDENT], FCC, I3,
        'rhombic dodecahedra on the fcc lattice; each cut into four by half-planes through a 4-fold axis at 90 degrees', 'rhombic dodecahedron', 4)
entry('8-XIII', 'Gabled quadrilateral prism (1/4 of rhombic dodecahedron)', '1981 pp. 327, 331', pr(233, 15, '143', '36', R(1,4)),
      c_8XIII, (sy('m'),), [(R(1,3),), (R(1,2),)], cert_8XIII, I3,
      'rhombic dodecahedron |x|+|y|, |y|+|z|, |z|+|x| <= 2; quarter between the half-planes through the z-axis in directions (1,m,0), (-m,1,0), 0 < m < 1',
      parent=lambda rep: Piece(pts_of_H(H_rd())))

# ---------------- truncated octahedron 14-I sixths (8-XVI, 8-XVIII, 8-XIX, 8-XXXI)
def rot120(v): return (v[2], v[0], v[1])
def rot60s(u): r = rot120(rot120(u)); return tuple(-x for x in r)
TO_ROT = [A for A in signed_perms() if set(A(p) for p in pts_of_H(H_to())) == set(pts_of_H(H_to()))]
def c_14sector(u): return lambda: dict(H=H_to() + sector_H((1,1,1), u, rot60s(u)))
def c_14d3(u): return lambda: dict(H=H_to() + [half((-1,-1,-1), 0)] + sector_H((1,1,1), u, rot120(u)))
def cert_14(cfun, text):
    def f(rep):
        P = ev(cfun, ())
        subs = [A for A in TO_ROT if mat_vec(A.M, (1,1,1)) in ((1,1,1), (-1,-1,-1))]     # the group D3 about (1,1,1)
        assert len(subs) == 6
        return cert_from_parent(P, subs, pts_of_H(H_to()), [IDENT], BCC4, I3, text, '14-I', 6)
    return f
for key, nm, pg, prt, cf, d in [
    ('8-XVIII', '(1/6 of 14-faced truncated octahedron)', '1981 pp. 327, 331', pr(117, 16, '1214', '28', R(1,6)), c_14sector((1,-1,0)),
     'truncated octahedron (permutations of (0,+-1,+-2)); 60-degree wedge about the 3-fold axis (1,1,1) between the 2-fold axes (1,-1,0) and (1,0,-1)'),
    ('8-XVI', '(1/4 of square honeycomb cut through edges; 1/6 of truncated octahedron 14-I) -- 14-I reading', '1981 pp. 327, 331', pr(117, 16, '1214', '28', R(1,6)), c_14sector((1,-1,0)),
     '14-I reading of the caption ("1/6 of truncated octahedron 14-I"): the only 1/6 of 14-I of type F117 found, the same wedge as 8-XVIII'),
    ('8-XIX', '(1/6 of 14-faced truncated octahedron)', '1981 pp. 327, 331', pr(58, 18, '440', '(12)', R(1,6)), c_14d3((-2,1,1)),
     '14-I cut by the central plane x+y+z = 0 and three half-planes through the axis (1,1,1) at 120 degrees in the mirror-plane directions (-2,1,1), (1,-2,1), (1,1,-2)'),
    ('8-XXXI', '(1/6 of truncated octahedron)', '1981 pp. 327, 334', pr(171, 16, '161', '28', R(1,6)), c_14d3((1,-1,0)),
     '14-I cut by the central plane x+y+z = 0 and three half-planes through the axis (1,1,1) at 120 degrees in the 2-fold-axis directions (1,-1,0), (0,1,-1), (-1,0,1)')]:
    entry(key, nm, pg, prt, cf, (), [(), ()], cert_14(cf, '14-I on the bcc lattice (one orientation); each cut into six congruent parts by its D3 rotations about (1,1,1)'), I3, d,
          parent=lambda rep: Piece(pts_of_H(H_to())))

# ---------------- 16-I fragments (8-XXXII, 8-XXXIII, 8-XXXIV)
I16_PTS = pts_of_H(H_16I())
I16_ROT = [A for A in signed_perms() if set(A(p) for p in I16_PTS) == set(I16_PTS)]
I16_MAPS = [IDENT, Aff([[0,-1,0],[-1,0,0],[0,0,-1]], (1,1,1))]
def H_9VI():   # 9-faced quarter of 16-I: the cone around the apex direction (-1,-1,-1) cut by the planes normal to the tetrahedron edges
    ns = [(1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1)]
    return H_16I() + [half(tuple(a - b for a, b in zip(ns[0], nj)), 0) for nj in ns[1:]]
def c_8XXXII(s): return dict(H=H_9VI() + sector_H((-1,-1,-1), (1, s, -1 - s), rot120((1, s, -1 - s))))
def cert_16(cfun, n, text):
    def f(rep):
        P = ev(cfun, rep)
        subs = I16_ROT if n == 12 else [A for A in I16_ROT if all(A.M[i][j] == 0 for i in range(3) for j in range(3) if i != j)]
        assert len(subs) == n, len(subs)
        return cert_from_parent(P, subs, I16_PTS, I16_MAPS, FCC, I3, text, '16-I', n)
    return f
entry('8-XXXII', '(1/3 of nine-faced space-filler, 1/12 of 16-faced space-filler)', '1981 pp. 326, 327, 334', pr(235, 15, '143', '36', R(1,12)),
      c_8XXXII, (sy('s'),), [(-1,), (R(-1,3),)], cert_16(c_8XXXII, 12, '16-I = Voronoi cells of the diamond points (two orientations per fcc cell); each cut into 12 by its tetrahedral rotations'), I3,
      '16-I: the nine-faced quarter around the apex (-1,-1,-1) (cut off by the planes through the centre normal to the tetrahedron edges), divided by three half-planes through the axis (-1,-1,-1) at 120 degrees, first in direction (1, s, -1-s), not containing edges',
      parent=lambda rep: Piece(I16_PTS))
def c_8XXXIII(q): return dict(H=H_16I() + [half((0,0,-1), 0), half((-1, q, 0), 0)])
entry('8-XXXIII', 'Modified triangular prism (1/4 of 16-faced space-filler)', '1981 pp. 326, 327, 334', pr(215, 15, '224', '36', R(1,4)),
      c_8XXXIII, (sy('q'),), [(1,), (R(1,3),)], cert_16(c_8XXXIII, 4, '16-I as for 8-XXXII; each cut into four by its rotations about the coordinate axes'), I3,
      '16-I cut by z = 0 (perpendicular bisector of the common perpendicular of two opposite tetrahedron edges: two 11-faced halves), each half cut by the plane -x + q y = 0 through its 2-fold axis (q > 0)',
      parent=lambda rep: Piece(I16_PTS))
def c_8XXXIV(): return dict(H=H_16I() + [half((0,0,-1), 0), half((1,0,0), 0)])
entry('8-XXXIV', '(1/4 of 16-faced space-filler)', '1981 pp. 326, 327, 334', pr(265, 14, '125', '44', R(1,4)),
      c_8XXXIV, (), [(), ()], cert_16(c_8XXXIV, 4, '16-I as for 8-XXXII; each cut into four by its rotations about the coordinate axes'), I3,
      '16-I cut by z = 0 and by the plane x = 0 through the 2-fold axis of the half',
      parent=lambda rep: Piece(I16_PTS))

# ---------------- 8-IX: half of the rectangular honeycomb cell 12-II
def H_12II(a, b, al, be, T):
    H = [((1,0,0), a/2), ((-1,0,0), a/2), ((0,1,0), b/2), ((0,-1,0), b/2)]
    for sx in (1, -1):
        for sy_ in (1, -1):
            H.append(((sx*al, sy_*be, -1), 0)); H.append(((sx*al, sy_*be, 1), T))
    return H_of(H)
def c_8IX(a, b, al, be, T): return dict(H=H_12II(a, b, al, be, T) + [half((0,-1,0), 0)])
def cert_8IX(rep):
    a, b, al, be, T = [Fq(x) for x in rep]
    P = ev(c_8IX, rep)
    Rt = Aff([[1,0,0],[0,-1,0],[0,0,-1]], (0,0,T))
    lat = [(a,0,0), (0,b,0), (a/2, b/2, T - al*a/2 - be*b/2)]
    return cert_from_parent(P, [IDENT, Rt], pts_of_H(H_12II(*[sp.Rational(str(x)) for x in rep])), [IDENT], lat, I3,
        'two-layer rectangular honeycomb (Goldberg 1978, 1981d): cells {|x| <= a/2, |y| <= b/2, al|x| + be|y| <= z <= T - al|x| - be|y|}, next layer shifted by (a/2, b/2); each cell halved by y = 0', '12-II cell', 2)
entry('8-IX', 'Hexagonal prismoid (1/2 of 12-faced rectangular honeycomb cell)', '1981 pp. 326, 330', pr(54, 18, '2060', '(12)', R(1,2)),
      c_8IX, sy('a b al be T'), [(2, 3, R(1,2), R(1,3), 3), (1, 2, 1, R(1,4), 2)], cert_8IX, I3,
      'rectangular honeycomb cell (rectangular prism a x b, both ends corrugated: four rhombic faces each, slopes al, be), halved by the plane y = 0 through its four ridge edges (two on each cap)',
      parent=lambda rep: Piece(pts_of_H(H_12II(*[sp.Rational(str(x)) for x in rep]))))

# ---------------- 8-VII-1/2/3: halves of capped prisms (cube, double cube, half-cube with a cube-centre pyramid)
def H_cap(L): return H_of([((1,0,0), R(1,2)), ((-1,0,0), R(1,2)), ((0,1,0), R(1,2)), ((0,-1,0), R(1,2)),
                           ((1,0,-1), 0), ((-1,0,-1), 0), ((0,1,-1), 0), ((0,-1,-1), 0), ((0,0,1), R(1,2) + L)])
def c_cap(L): return lambda m: dict(H=H_cap(L) + [half((-m, 1, 0), 0)])
AXIS_MAPS = [IDENT, Aff([[1,0,0],[0,-1,0],[0,0,-1]], (0,0,0)), Aff([[0,0,1],[0,1,0],[-1,0,0]], (0,0,0)), Aff([[0,0,-1],[0,1,0],[1,0,0]], (0,0,0)),
             Aff([[1,0,0],[0,0,1],[0,-1,0]], (0,0,0)), Aff([[1,0,0],[0,0,-1],[0,1,0]], (0,0,0))]   # +z to +-z, +-x, +-y
CROSS_LAT = {1: [(7,0,0), (-2,1,0), (-3,0,1)], 2: [(13,0,0), (-3,1,0), (-4,0,1)], R(1,2): [(2,0,0), (0,2,0), (1,1,1)]}
def cert_cap(L, name):
    def f(rep):
        P = ev(c_cap(L), rep)
        cap = pts_of_H(H_cap(L))
        frags = [P, mapP(Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,0)), P)]
        pieces = [mapP(A, q) for A in AXIS_MAPS for q in frags]
        return dict(pieces=pieces, lattice=CROSS_LAT[L], G=I3, containers=[('capped prism (2 halves)', cap, [0, 1], 2)],
                    text='%s: central cube [-1/2,1/2]^3 exploded into six pyramids, each joined to its arm; crosses on the lattice %s; each capped prism halved by a plane through its axis' % (name, CROSS_LAT[L]))
    return f
for key, L, nm, name in [('8-VII-1', 1, 'Gabled quadrilateral prism (1/2 of nine-faced capped cube)', 'Stein cross of 7 cubes'),
                         ('8-VII-2', 2, '(1/2 of nine-faced capped double cube)', 'cross of 13 cubes (arms of two cubes)'),
                         ('8-VII-3', R(1,2), '(1/2 of nine-faced capped half-cube)', 'cube with a half-cube on each face')]:
    entry(key, nm, '1981 pp. 326, 330', pr(236, 15, '143', '36', R(1,2)), c_cap(L), (sy('m'),), [(R(1,3),), (0,)], cert_cap(L, name), I3,
          'square prism [-1/2,1/2]^2 x [1/2, 1/2 + %s] capped by the cube-centre pyramid (apex 0); halved by the plane -m x + y = 0 through its axis (not through an edge: |m| != 1)' % L,
          parent=(lambda L: (lambda rep: Piece(pts_of_H(H_cap(L)))))(L))

# ---------------- 8-VI gabled "rhombohedron" (rectangular base, oblique lateral vector) and 8-VI-0
def c_8VI(a, b, w1, w2, c, k1, k2):
    V = dict(A=(0,0,0), B=(a,0,0), C=(a,b,0), D=(0,b,0), A1=(w1,w2,c), B1=(w1+a,w2,c), C1=(w1+a,w2+b,c), D1=(w1,w2+b,c),
             T1=((c+k1)*w1/c, w2+b/2, c+k1), T2=((c+k1)*w1/c + a, w2+b/2, c+k1),          # ridge ends on the faces through A, D, A1 and B, C, B1
             U1=(a/2, -k2*w2/c, -k2), U2=(a/2, b - k2*w2/c, -k2))                          # ridge ends on the faces through A, B, A1 and D, C, D1
    return dict(V=V)
def cert_8VI(rep):
    a, b, w1, w2, c, k1, k2 = [Fq(x) for x in rep]
    P = ev(c_8VI, rep)
    Rh = Aff([[1,0,0],[0,-1,0],[0,0,-1]], (0, 2*w2 + b/2, 2*c + k1))
    return dict(pieces=[P, mapP(Rh, P)], lattice=[(a,0,0), (0,b,0), (a/2, 0, 2*c + k1 + k2)], G=I3, containers=[],
                text='layers of gabled cells (ridges of the top caps along x, of the bottom caps along y); each next layer overturned (half-turn about the x-axis) so that the corrugated faces match')
entry('8-VI', 'Gabled rhombohedron', '1981 pp. 325, 329', pr(58, 18, '440', '(12)'), c_8VI, sy('a b w1 w2 c k1 k2'),
      [(2, 2, R(1,2), R(1,3), 1, R(1,2), R(1,3)), (3, 2, 0, R(1,2), 2, 1, R(1,2))], cert_8VI, I3,
      'parallelepiped on the rectangle a x b with lateral vector (w1, w2, c); top face grooved into two faces meeting in a ridge along x through its midline (height k1), bottom face into two faces meeting in a ridge along y (depth k2)')
def c_8VI0(a, b, k1, k2):
    return dict(V=dict(A=(0,0,0), B=(a,0,0), C=(a,b,0), D=(0,b,0), T1=(0, b/2, k1), T2=(a, b/2, k1), U1=(a/2, 0, -k2), U2=(a/2, b, -k2)))
def cert_8VI0(rep):
    a, b, k1, k2 = [Fq(x) for x in rep]
    P = ev(c_8VI0, rep)
    Rh = Aff([[1,0,0],[0,-1,0],[0,0,-1]], (0, b/2, k1))
    c = dict(pieces=[P, mapP(Rh, P)], lattice=[(a,0,0), (0,b,0), (a/2, 0, k1 + k2)], G=I3, containers=[])
    c['text'] = 'the 8-VI tiling with c = 0 and w = 0 (lateral edges reduced to zero); equivalently two slabs of triangular prisms fused at their rectangles (Goldberg 1981 p. 327)'
    return c
entry('8-VI-0', 'Reduced gabled rhombohedron', '1981 pp. 325, 327, 330', pr(287, 14, '44', '44'), c_8VI0, sy('a b k1 k2'),
      [(2, 2, R(1,2), R(1,3)), (3, 2, 1, R(1,2))], cert_8VI0, I3,
      '8-VI with the four lateral edges reduced to zero: the rectangle a x b with a ridge of height k1 along x above and of depth k2 along y below')

# ---------------- 8-VIII: half of the double bee-cell (trapezo-rhombic dodecahedron = Voronoi cell of hcp)
GHCP = [[1, R(1,2), 0], [R(1,2), 1, 0], [0, 0, R(2,3)]]     # basis b1, b2 (60 deg) and the layer step b3 = (0,0,sqrt(2/3))
def trd_pts():
    G = Gf(GHCP); H = []
    for i in range(-1, 2):
        for j in range(-1, 2):
            for q in ((Fr(i), Fr(j), Fr(0)), (Fr(i) + Fr(1,3), Fr(j) + Fr(1,3), Fr(1)), (Fr(i) + Fr(1,3), Fr(j) + Fr(1,3), Fr(-1))):
                if q == (0, 0, 0): continue
                Gq = mat_vec(G, q); H.append((Gq, dot(Gq, q) / 2))
    return from_halfspaces(H)
TRD = trd_pts()
TRD_H = [(f['n'], f['c']) for f in Piece(TRD).faces]
def c_8VIII():
    e1 = (Fr(-1,3), Fr(-1,3), Fr(-1,2)); e2 = (Fr(-1,3), Fr(-1,3), Fr(1,2))
    n = cross(e1, e2)
    return dict(H=[half(nn, cc) for nn, cc in TRD_H] + [half(n, 0)])
def cert_8VIII(rep):
    P = ev(c_8VIII, ())
    G = Gf(GHCP)
    # the half-turn about the line through the centre in the cut plane, perpendicular to the two vertical edges: (x,y,z) -> (y,x,-z)
    Rh = Aff([[0,1,0],[1,0,0],[0,0,-1]], (0,0,0))
    assert set(Rh(p) for p in TRD) == set(TRD)
    # hcp: the cell of the second site s2 = (1/3,1/3,1) is the point reflection of the first; as TRD has the horizontal mirror,
    # this equals the half-turn about the vertical axis: cell(s2) = C2z(TRD) + s2 (a direct isometry)
    S2 = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (Fr(1,3), Fr(1,3), Fr(1)))
    return cert_from_parent(P, [IDENT, Rh], TRD, [IDENT, S2], [(1,0,0), (0,1,0), (0,0,2)], GHCP,
        'hcp Voronoi cells (trapezo-rhombic dodecahedra; basis b1, b2 at 60 degrees, layer step sqrt(2/3)); each halved by the plane through two opposite vertical edges', 'double bee-cell', 2)
entry('8-VIII', 'Gabled quadrilateral prism (1/2 of double bee-cell)', '1981 pp. 326, 330', pr(137, 16, '1052', '28', R(1,2)),
      c_8VIII, (), [(), ()], cert_8VIII, GHCP,
      'trapezo-rhombic dodecahedron (Voronoi cell of hcp; Goldberg 1981d 12-VI, the double bee-cell of regular hexagonal section) cut by the plane through its centre and the opposite vertical edges (-1/3,-1/3,+-1/2), (1/3,1/3,+-1/4)',
      parent=lambda rep: Piece(TRD))

# ---------------- 8-X, 8-XI: quarters of the ten-of-diamonds (Goldberg 1976)
def bcc_tets(W=3):
    E = [(1,0,0), (0,1,0), (0,0,1)]
    def ad(*v): return tuple(sum(x) for x in zip(*v))
    tets = set()
    for p in itertools.product(range(-W, W + 1), repeat=3):
        if not (all(x % 2 == 0 for x in p) or all(x % 2 == 1 for x in p)): continue
        for i in range(3):
            for j in range(3):
                if j == i: continue
                k = 3 - i - j
                for s in (1, -1):
                    e2 = tuple(2 * x for x in E[i]); ej = tuple(s * x for x in E[j]); mk = tuple(-x for x in E[k])
                    tets.add(frozenset([p, ad(p, e2), ad(p, E[i], ej, E[k]), ad(p, E[i], ej, mk)]))
    return list(tets)
def ten_of_diamonds_tiling():
    """Sommerville No. 1 tetrahedra of the bcc tiling (doubled coordinates), 2-coloured; ten-of-diamonds = a kept tetrahedron plus
       the four cones from the centroids of its exploded neighbours (Goldberg 1976: No. 1 with a No. 4 on each face)"""
    tets = bcc_tets()
    faces = {}
    for n, t in enumerate(tets):
        for f in itertools.combinations(sorted(t), 3): faces.setdefault(frozenset(f), []).append(n)
    adj = {n: [] for n in range(len(tets))}
    for f, l in faces.items():
        if len(l) == 2: adj[l[0]].append(l[1]); adj[l[1]].append(l[0])
    start = tets.index(frozenset([(0,0,0), (2,0,0), (1,1,1), (1,1,-1)]))
    col = {start: 0}; st = [start]
    while st:
        n = st.pop()
        for m in adj[n]:
            if m not in col: col[m] = 1 - col[n]; st.append(m)
            else: assert col[m] != col[n]
    cen = lambda t: tuple(Fr(sum(v[i] for v in t), 4) for i in range(3))
    # one period (lattice 2Z^3): kept tetrahedra whose centroid lies in [0,2)^3
    tods = []
    for n, t in enumerate(tets):
        c = cen(t)
        if col.get(n) == 0 and all(0 <= x < 2 for x in c) and len(adj[n]) == 4:
            tods.append([tuple(Fr(x) for x in v) for v in t] + [cen(tets[m]) for m in adj[n]])
    ref = [tuple(Fr(x) for x in v) for v in tets[start]] + [cen(tets[m]) for m in adj[start]]
    return ref, tods
TOD_REF, TODS = ten_of_diamonds_tiling()
TOD_P = PieceV(TOD_REF)
TOD_H = [(f['n'], f['c']) for f in TOD_P.faces]
TOD_C = (Fr(1), Fr(1,2), Fr(0))                 # centroid; the 4-bar axis is the line through it along y
def c_tod_quarter(a, b): return dict(H=[half(n, c) for n, c in TOD_H] + [half((0,1,0), R(1,2)), half((a, 0, b), a)])
def direct_symmetries(P, G=I3):
    out = []
    Gq = Gf(G)
    pts = P.pts; n = len(pts)
    base = None
    for quad in itertools.combinations(range(n), 4):
        if det3(*[sub(pts[quad[k]], pts[quad[0]]) for k in (1, 2, 3)]) != 0: base = quad; break
    D = [[d2(Gq, pts[i], pts[j]) for j in range(n)] for i in range(n)]
    res = []
    def bt(f):
        i = len(f)
        if i == n: res.append(list(f)); return
        for j in range(n):
            if j not in f and all(D[i][k] == D[j][f[k]] for k in range(i)): bt(f + [j])
    bt([])
    for f in res:
        A = aff_from_points([pts[k] for k in base], [pts[f[k]] for k in base])
        if A.det() > 0: out.append(A)
    return out
def cert_tod(rep):
    P = ev(c_tod_quarter, rep)
    subs = direct_symmetries(TOD_P)
    assert len(subs) == 4, len(subs)
    maps = []
    for T in TODS:
        Q = PieceV(T)
        A = None
        for perm_src in [TOD_P.pts]:
            pass
        # a direct isometry carrying the reference ten-of-diamonds onto this one
        for f in itertools.permutations(range(len(Q.pts)), 4):
            pass
        cand = None
        src = TOD_P.pts
        n = len(src)
        D1 = [[d2(Gf(I3), src[i], src[j]) for j in range(n)] for i in range(n)]
        D2 = [[d2(Gf(I3), Q.pts[i], Q.pts[j]) for j in range(n)] for i in range(n)]
        res = []
        def bt(f):
            i = len(f)
            if i == n: res.append(list(f)); return True
            for j in range(n):
                if j not in f and all(D1[i][k] == D2[j][f[k]] for k in range(i)):
                    if bt(f + [j]): return True
            return False
        base = None
        for quad in itertools.combinations(range(n), 4):
            if det3(*[sub(src[quad[k]], src[quad[0]]) for k in (1, 2, 3)]) != 0: base = quad; break
        def bt2(f):
            i = len(f)
            if i == n:
                A = aff_from_points([src[k] for k in base], [Q.pts[f[k]] for k in base])
                return A if A.det() > 0 else None
            for j in range(n):
                if j not in f and all(D1[i][k] == D2[j][f[k]] for k in range(i)):
                    r = bt2(f + [j])
                    if r is not None: return r
            return None
        A = bt2([])
        assert A is not None, 'ten-of-diamonds not directly congruent'
        maps.append(A)
    return cert_from_parent(P, subs, TOD_P.pts, maps, [(2,0,0), (0,2,0), (0,0,2)], I3,
        'ten-of-diamonds in six orientations: a 2-colouring of the bcc tiling by Sommerville No. 1 tetrahedra (doubled coordinates, period 2Z^3); each ten-of-diamonds cut into four by the plane midway between its diamonds and a plane through its axis', 'ten-of-diamonds', 4)
entry('8-X', 'Pentagonal prismoid (1/4 of ten-of-diamonds)', '1976 p. 520; 1981 pp. 327, 330', pr(133, 16, '1052', '109', R(1,4)),
      c_tod_quarter, sy('a b'), [(2, 1), (3, 1)], cert_tod, I3,
      'ten-of-diamonds (No. 1 tetrahedron (0,0,0),(2,0,0),(1,1,+-1) with the cones from the centroids of its four neighbours); octagon-ten = part y <= 1/2; quarter = octagon-ten cut by the plane a(x-1) + b z = 0 through the axis, through no vertex',
      parent=lambda rep: TOD_P)
entry('8-XI', 'Pentagonal prismoid (1/4 of ten-of-diamonds)', '1976 p. 520; 1981 pp. 327, 330', pr(222, 15, '143', '117', R(1,4)),
      lambda: c_tod_quarter(1, 1), (), [(), ()], lambda rep: cert_tod((1, 1)), I3,
      'as 8-X, the cutting plane x - 1 + z = 0 through the axis and through vertices other than the diamond diagonals (no free parameter; the plane x - 1 - z = 0 gives the mirror image)',
      parent=lambda rep: TOD_P)

# ---------------- the 7-XXVII / 7-XXVIII / 7-XXIX division (Goldberg 1978 p. 182) and its derivatives
POLY = {3: [(0,0), (1,0), (0,1)], 4: [(1,1), (-1,1), (-1,-1), (1,-1)], 6: [(1,0), (0,1), (-1,1), (-1,0), (0,-1), (1,-1)]}
PGRAM = {3: GP, 4: I3, 6: GP}
def piece7(n, f, h):
    """heptahedron at the bottom corner c of the regular n-gon prism (height 2h): corners c, q1 (fraction f of c->c1), X (fraction 1-f
       of c->c2), bottom centre B, prism centre O, midpoint m of the lateral edge at c, q2 (fraction f of the top edge above c->c2)"""
    V = [tuple(sp.Rational(x) for x in v) for v in POLY[n]]
    B = tuple(sum(v[i] for v in V) / len(V) for i in range(2))
    c, c1, c2 = V[0], V[1], V[-1]
    L = lambda p, z: (p[0], p[1], z)
    return dict(c=L(c, 0), q1=L(tuple(c[i] + f*(c1[i]-c[i]) for i in range(2)), 0), X=L(tuple(c[i] + (1-f)*(c2[i]-c[i]) for i in range(2)), 0),
                B=L(B, 0), O=L(B, h), m=L(c, h), q2=L(tuple(c[i] + f*(c2[i]-c[i]) for i in range(2)), 2*h))
def prism_rot(n):
    if n == 4: return Aff([[0,-1,0],[1,0,0],[0,0,1]], (0,0,0))
    if n == 6: return Aff([[0,-1,0],[1,1,0],[0,0,1]], (0,0,0))
    return Aff([[-1,-1,0],[1,0,0],[0,0,1]], (Fr(1), 0, 0))           # 120 deg about the centroid (1/3,1/3) of (0,0),(1,0),(0,1)
def prism_flip(n, h):
    """half-turn about the horizontal axis through O and the vertex direction B -> c0 (exchanges top and bottom)"""
    if n == 4: return Aff([[0,1,0],[1,0,0],[0,0,-1]], (0,0,2*h))
    if n == 6: return Aff([[1,1,0],[0,-1,0],[0,0,-1]], (0,0,2*h))
    return Aff([[0,1,0],[1,0,0],[0,0,-1]], (0,0,2*h))
def prism_plane(n):
    """maps placing the polygons of one period of the plane tiling, and the plane lattice"""
    if n == 4: return [IDENT], [(2,0,0), (0,2,0)]
    if n == 6: return [IDENT], [(1,1,0), (-1,2,0)]
    return [IDENT, Aff([[-1,0,0],[0,-1,0],[0,0,1]], (1,1,0))], [(1,0,0), (0,1,0)]
def column_pieces(n, unit, hflip, period):
    """unit: pieces at the bottom interface of one prism; hflip: the half-turn exchanging the two interfaces"""
    rot = prism_rot(n); rots = [IDENT]
    for _ in range(n - 1): rots.append(rot * rots[-1])
    col = [mapP(r, q) for r in rots for q in unit] + [mapP(hflip * r, q) for r in rots for q in unit]
    maps, lat = prism_plane(n)
    return [mapP(M, q) for M in maps for q in col], lat + [(0, 0, period)]

def c_sliced(n): return lambda f, h, s: dict(H=sym_hrep(piece7(n, f, h), piece7(n, f, h) if False else None, ()) if False else
                                             sym_hrep(piece7(n, f, h), {k: tuple(v) for k, v in piece7(n, f, h).items()}, [half((0,0,-1), -s), half((0,0,1), 2*h - s)]))
def c_sliced_fix(n):
    def f_(f, h, s):
        Vs = piece7(n, f, h)
        # rational evaluation point for the face structure: the representative itself if rational, else a fixed point
        if all(sp.sympify(x).is_Rational for x in (f, h, s)): Vn = Vs
        else: Vn = piece7(n, R(1,3), 1)
        return dict(H=sym_hrep(Vs, Vn, [half((0,0,-1), -s), half((0,0,1), 2*h - s)]))
    return f_
def cert_sliced(n):
    def g(rep):
        f, h, s = [Fq(x) for x in rep]
        P = ev(c_sliced_fix(n), rep)
        pieces, lat = column_pieces(n, [P], prism_flip(n, h), 2*h - 2*s)
        poly = [(Fr(x), Fr(y), z) for x, y in POLY[n] for z in (s, 2*h - s)]
        return dict(pieces=pieces, lattice=lat, G=PGRAM[n], containers=[('%d-gonal prism of height 2h - 2s (Goldberg: %d parts)' % (n, 2*n), poly, list(range(2*n)), 2*n)],
                    text='regular %d-gonal prisms divided as 7-%s (2n heptahedra through the centre), shortened by slices of thickness s at top and bottom; prisms stacked in columns' % (n, {4: 'XXVII', 6: 'XXVIII', 3: 'XXIX'}[n]))
    return g
for key, n, nm in [('8-XXIV', 4, '(1/8 of square prism, slices removed from top and bottom of 7-XXVII)'),
                   ('8-XXV', 6, '(1/12 of hexagonal prism, slices removed from top and bottom of 7-XXVIII)'),
                   ('8-XXVI', 3, '(1/6 of triangular prism, slices removed from top and bottom of 7-XXIX)')]:
    entry(key, nm, '1981 pp. 327-328, 332-333', pr(66, 17, '2204', '1(10)', R(1, 2*n)), c_sliced_fix(n), sy('f h s'),
          [(R(1,4), 1, R(1,4)), (R(1,3), 1, R(1,2))], cert_sliced(n), PGRAM[n],
          'regular %d-gon prism of height 2h divided into %d heptahedra (corner c, q1 at fraction f of c->c1, X at 1-f of c->c2, bottom centre, centre, lateral midpoint, q2 at fraction f on the top edge above c->c2; Goldberg 1978 p. 182); heptahedron cut to s <= z <= 2h - s' % (n, 2*n),
          parent=(lambda n: (lambda rep: Piece([(Fr(x), Fr(y), z) for x, y in POLY[n] for z in (Fq(rep[2]), 2*Fq(rep[1]) - Fq(rep[2]))])))(n))

def c_join(n, ins):
    def f_(f, h1, h2, *e):
        e = e[0] if ins else 0
        A = piece7(n, f, h1); Bp = piece7(n, f, h2)
        V = {k + '1': v for k, v in A.items()}
        V.update({k + '2': (v[0], v[1], -v[2] - e) for k, v in Bp.items()})
        if ins: V.update({k + '0': (A[k][0], A[k][1], -e) for k in ('c', 'q1', 'B', 'X')})
        return dict(V=V)
    return f_
def cert_join(n, ins):
    def g(rep):
        f, h1, h2 = [Fq(x) for x in rep[:3]]; e = Fq(rep[3]) if ins else Fr(0)
        P = ev(c_join(n, ins), rep)
        pieces, lat = column_pieces(n, [P], prism_flip(n, h1), 2*h1 + 2*h2 + 2*e)
        return dict(pieces=pieces, lattice=lat, G=PGRAM[n], containers=[],
                    text='columns of regular %d-gon prisms of heights 2h1 (divided as 7-%s) and 2h2 (divided as its mirror image)%s, alternating; each heptahedron of one prism joined to the mirror heptahedron across the common base' % (
                        n, {4: 'XXVII', 6: 'XXVIII', 3: 'XXIX'}[n], ', with slabs of thickness e between them, divided by the pinwheel of the bases' if ins else ''))
    return g
for key, n, ins, F_, E_, ff, vf, nm in [
        ('8-XXI', 4, False, 271, 14, '125', '44', 'Gabled quadrilateral prism (join of two 7-XXVII of different heights)'),
        ('8-XXI-1', 4, True, 137, 16, '1052', '28', '(insert prism into 8-XXI)'),
        ('8-XXII', 6, False, 271, 14, '125', '44', '(join of two 7-XXVIII of different heights)'),
        ('8-XXII-1', 6, True, 137, 16, '1052', '28', '(insert prism into 8-XXII)'),
        ('8-XXIII', 3, False, 271, 14, '125', '44', '(join of two 7-XXIX of different heights)'),
        ('8-XXIII-1', 3, True, 137, 16, '1052', '28', '(insert prism into 8-XXIII)')]:
    syms = sy('f h1 h2 e') if ins else sy('f h1 h2')
    reps = [(R(1,4), 1, R(1,2), R(1,3)), (R(1,3), 1, R(2,3), R(1,2))] if ins else [(R(1,4), 1, R(1,2)), (R(1,3), 1, R(2,3))]
    entry(key, nm, '1981 pp. 327, 332', pr(F_, E_, ff, vf), c_join(n, ins), syms, reps, cert_join(n, ins), PGRAM[n],
          'heptahedron of the %d-gon prism division (height 2h1) joined at its base quadrilateral c, q1, B, X with the mirror image of the heptahedron of height 2h2%s' % (n, ', a prism of height e over the base quadrilateral inserted between them' if ins else ''))

# ---------------- 8-XXXIX (1982 decahedra p. 41): half of the union of four 7-XXVII (two of each hand)
def c_8XXXIX(f, h, beta):
    A = piece7(4, f, h)
    rx = lambda p: (2 - p[0], p[1], p[2]); rz = lambda p: (p[0], p[1], -p[2])
    V = {}
    for k, v in A.items():
        V[k] = v; V[k + 'x'] = rx(v); V[k + 'z'] = rz(v); V[k + 'xz'] = rx(rz(v))
    Vn = V if all(sp.sympify(x).is_Rational for x in (f, h)) else c_8XXXIX(R(1,3), 1, 1)['_V']
    return dict(H=sym_hrep(V, Vn, [half((1, 0, beta), 1)]), _V=V)
def union4(f, h):
    A = piece7(4, f, h)
    pts = []
    for v in A.values():
        for p in (v, (2 - v[0], v[1], v[2]), (v[0], v[1], -v[2]), (2 - v[0], v[1], -v[2])): pts.append(Fvec(p))
    return PieceV(pts)
def cert_8XXXIX(rep):
    f, h, beta = [Fq(x) for x in rep]
    P = ev(lambda a, b, c: {'H': c_8XXXIX(a, b, c)['H']}, rep)
    U = union4(f, h)
    Rax = Aff([[-1,0,0],[0,1,0],[0,0,-1]], (2,0,0))          # half-turn about the axis {x = 1, z = 0}
    unit = [P, mapP(Rax, P)]
    r = prism_rot(4); rots = [IDENT, r, r*r, r*r*r]; fl = prism_flip(4, h)
    pieces = [mapP(g, q) for g in rots + [fl * x for x in rots] for q in unit]
    return dict(pieces=pieces, lattice=[(2,2,0), (2,-2,0), (0,0,4*h)], G=I3, containers=[('eleven-faced union of four 7-XXVII (2 halves)', U.pts, [0, 1], 2)],
                text='square prisms divided as 7-XXVII in a checkerboard of the two hands (mirror images across every wall and every base); four heptahedra meeting at a wall and a base form an eleven-faced convex polyhedron (74-74), halved by a plane through its 2-fold axis')
entry('8-XXXIX', '(1/2 of the eleven-faced union of four 7-XXVII)', '1982 decahedra p. 41', pr(235, 15, '143', '36', R(1,2)),
      lambda f, h: {'H': c_8XXXIX(f, h, 1/h)['H']}, sy('f h'), [(R(1,3), 1), (R(2,5), R(1,2))], lambda rep: cert_8XXXIX((rep[0], rep[1], 1/Fq(rep[1]))), I3,
      'square prism [-1,1]^2 x [0,2h] divided as 7-XXVII; the heptahedron at the corner (1,1,0), its mirror images across the wall x = 1, across the base z = 0 and both, form an eleven-faced polyhedron with the 2-fold axis {x = 1, z = 0}; halved by the plane (x - 1) + z/h = 0 through that axis and the prism centre O = (0,0,h) (the planes (x - 1) + beta z = 0 give 9 faces for |beta| < 1/h and 10 faces for |beta| > 1/h)',
      parent=lambda rep: union4(Fq(rep[0]), Fq(rep[1])))

# ---------------- hexagonal prisms 8-I, 8-II, 8-III and the derived truncated prisms
def lift2(A2, t2):
    """plane isometry x -> A2 x + t2 lifted to a direct isometry of space (orientation-reversing plane maps also reverse z)"""
    d = A2[0][0]*A2[1][1] - A2[0][1]*A2[1][0]
    s = 1 if d > 0 else -1
    return Aff([[A2[0][0], A2[0][1], 0], [A2[1][0], A2[1][1], 0], [0, 0, s]], (t2[0], t2[1], 0))
def column_cert(col, period, plane_maps, plane_lat, G, text, cont=None):
    pieces = [mapP(lift2(A, t), q) for (A, t) in plane_maps for q in col]
    lat = [(a, b, 0) for a, b in plane_lat] + [(0, 0, period)]
    return dict(pieces=pieces, lattice=lat, G=G, containers=cont or [], text=text)
def prism_V(poly, h, sx=0, sy_=0):
    """prism over the polygon with ends z = sx x + sy y and z = sx x + sy y + h (right prism for sx = sy = 0)"""
    V = {}
    for i, (x, y) in enumerate(poly):
        V['P%d' % i] = (x, y, sx*x + sy_*y); V['Q%d' % i] = (x, y, sx*x + sy_*y + h)
    return V
# type 1: P0 P1 and P3 P4 parallel and equal (P4 = P3 + P0 - P1)
def hex1(u1, x2, y2, x3, y3, x5, y5): return [(0, 0), (u1, 0), (x2, y2), (x3, y3), (x3 - u1, y3), (x5, y5)]
def tiling1(H):
    """p2 tiling of a type-1 hexagon: the translation T = P3 - P1 glues side P3P4 to side P0P1, half-turns about the midpoints of the
       other four sides; the period lattice is spanned by T and one of the products of two half-turns, chosen with cell area 2 area(H)"""
    P = [tuple(Fq(c) for c in p) for p in H]
    mid = lambda i: ((P[i][0] + P[(i+1) % 6][0]) / 2, (P[i][1] + P[(i+1) % 6][1]) / 2)
    T = (P[3][0]-P[1][0], P[3][1]-P[1][1])
    area = abs(sum(P[i][0]*P[(i+1) % 6][1] - P[(i+1) % 6][0]*P[i][1] for i in range(6))) / 2
    mb = mid(1)
    for i in (2, 4, 5):
        m = mid(i); L2 = (2*(mb[0]-m[0]), 2*(mb[1]-m[1]))
        if abs(T[0]*L2[1] - T[1]*L2[0]) == 2*area: break
    else: raise AssertionError('no p2 lattice')
    return [([[1,0],[0,1]], (0,0)), ([[-1,0],[0,-1]], (2*mb[0], 2*mb[1]))], [T, L2]
def c_8I(u1, x2, y2, x3, y3, x5, y5, h, s1, s2): return dict(V=prism_V(hex1(u1, x2, y2, x3, y3, x5, y5), h, s1, s2))
def cert_8I(rep):
    H = hex1(*rep[:7]); h = Fq(rep[7])
    P = ev(c_8I, rep)
    pm, pl = tiling1(H)
    return column_cert([P], h, pm, pl, I3, 'type-1 hexagons tile the plane by translations and half-turns about side midpoints; the prisms fill columns')
# type 3 (basis GP): rotation centres A, C, E at (0,0), (k,0), (0,k); D = R_C^-1(B), F = R_A(B)
def R120(p, c=(0,0), k=1):
    x, y = p[0] - c[0], p[1] - c[1]
    for _ in range(k % 3): x, y = -x - y, x
    return (c[0] + x, c[1] + y)
def hex3(k, bx, by):
    A, C, E = (0, 0), (k, 0), (0, k); B = (bx, by)
    D = R120(B, C, 2); F = R120(B, A, 1)
    return [A, B, C, D, E, F]
def c_8III(k, bx, by, h, s1, s2): return dict(V=prism_V(hex3(k, bx, by), h, s1, s2))
def cert_8III(rep):
    k = Fq(rep[0]); h = Fq(rep[3])
    P = ev(c_8III, rep)
    rot = lambda c, n: ([[1,0],[0,1]] if n == 0 else ([[-1,-1],[1,0]] if n == 1 else [[0,1],[-1,-1]]),
                        tuple(Fr(x) for x in sub((c[0], c[1], 0), mat_vec([[1,0,0],[0,1,0],[0,0,1]] if n == 0 else ([[-1,-1,0],[1,0,0],[0,0,1]] if n == 1 else [[0,1,0],[-1,-1,0],[0,0,1]]), (c[0], c[1], 0)))[:2]))
    pm = [rot((0, 0), n) for n in range(3)]
    # translations: R_C R_A^-1 and R_E R_A^-1 (pure translations)
    def comp_t(c):
        p = R120(R120((0, 0), (0, 0), 2), c, 1); return (Fr(p[0]), Fr(p[1]))
    t1 = tuple(Fq(x) for x in R120(R120((Fr(0), Fr(0)), (0, 0), 2), (k, 0), 1)); t2 = tuple(Fq(x) for x in R120(R120((Fr(0), Fr(0)), (0, 0), 2), (0, k), 1))
    # the translation parts of R_C o R_A^-1 and R_E o R_A^-1 (apply to the origin, which R_A fixes)
    return column_cert([P], h, pm, [t1, t2], GP, 'type-3 hexagons tile the plane by the 120-degree rotations about A, C, E; the prisms fill columns')
# type 2: Voronoi cell of a pgg orbit (glide reflections with perpendicular axes)
PGG = [([[1,0],[0,1]], (0,0)), ([[-1,0],[0,-1]], (0,0)), ([[1,0],[0,-1]], (R(1,2), R(1,2))), ([[-1,0],[0,1]], (R(1,2), R(1,2)))]
def hex2(p1, p2):
    p = (Fq(p1), Fq(p2)); orbit = []
    for A, t in PGG:
        q = (A[0][0]*p[0] + A[0][1]*p[1] + Fq(t[0]), A[1][0]*p[0] + A[1][1]*p[1] + Fq(t[1]))
        for i in range(-2, 3):
            for j in range(-2, 3): orbit.append((q[0] + i, q[1] + j))
    H = []
    for q in orbit:
        if q == p: continue
        d = (q[0]-p[0], q[1]-p[1]); H.append(((d[0], d[1], 0), d[0]*p[0] + d[1]*p[1] + (d[0]**2 + d[1]**2)/2))
    pts = from_halfspaces(H + [((0,0,1), 1), ((0,0,-1), 0)])
    poly = sorted({(x, y) for x, y, z in pts}, key=lambda v: math.atan2(float(v[1]-p[1]), float(v[0]-p[0])))
    return poly
def c_8II(p1, p2, h, s1, s2): return dict(V=prism_V([tuple(sp.Rational(str(c)) for c in v) for v in hex2(p1, p2)], h, s1, s2))
def cert_8II(rep):
    h = Fq(rep[2]); P = ev(c_8II, rep)
    return column_cert([P], h, PGG, [(1, 0), (0, 1)], I3, 'type-2 hexagons (Voronoi cells of a pgg orbit) tile the plane by translations, half-turns and glide reflections; the prisms fill columns (glides lifted to half-turns about horizontal lines)')
entry('8-I', 'Hexagonal prism (right or inclined), type 1 hexagon', '1981 pp. 323, 329', pr(54, 18, '2060', '(12)'), c_8I, sy('u1 x2 y2 x3 y3 x5 y5 h s1 s2'),
      [(2, 3, 1, 2, 3, -1, 2, 2, 0, 0), (3, 4, 2, 3, 4, -1, 1, 3, R(1,3), R(1,4))], cert_8I, I3,
      'prism over a hexagon with one pair of opposite sides parallel and equal (Kershner type 1); ends z = s1 x + s2 y and z = s1 x + s2 y + h')
entry('8-II', 'Hexagonal prism (right or inclined), type 2 hexagon', '1981 pp. 323, 329', pr(54, 18, '2060', '(12)'), c_8II, (),
      [(R(1,5), R(1,8), 1, 0, 0), (R(1,7), R(1,5), 2, R(1,3), R(1,2))], cert_8II, I3,
      'prism over the Voronoi cell of the pgg orbit of (p1, p2) (a Kershner type-2 hexagon); ends z = s1 x + s2 y (+ h)')
entry('8-III', 'Hexagonal prism (right or inclined), type 3 hexagon', '1981 pp. 323, 329', pr(54, 18, '2060', '(12)'), c_8III, sy('k bx by h s1 s2'),
      [(3, 2, -1, 2, 0, 0), (3, R(3,2), R(-1,2), 3, R(1,3), R(1,5))], cert_8III, GP,
      'prism over the type-3 hexagon A B C D E F with 120-degree rotation centres A, C, E = (0,0), (k,0), (0,k) (basis GP) and free vertex B = (bx, by); ends z = s1 x + s2 y (+ h)')

# symmetric type-1 hexagon A(-1,0) B(1,0) C(c,y0) D(1,hh) E(-1,hh) F(-c,y0) (mirror x = 0; AB and DE parallel and equal)
def hex1s(c, y0, hh): return [(-1, 0), (1, 0), (c, y0), (1, hh), (-1, hh), (-c, y0)]
def c_8Is(c, y0, hh, H, sig, kap):
    """right prism (height H) over the symmetric hexagon, sheared by z += kap x; cut by the plane z = H/2 + (sig + kap) x through the
       sheared mirror line; lower half"""
    V = prism_V(hex1s(c, y0, hh), H, kap, 0)
    pts = list(V.values())
    Hs = sym_hrep(V, V if all(sp.sympify(x).is_Rational for x in (c, y0, hh, H, sig, kap)) else prism_V(hex1s(3, 1, 4), 2, 0, 0),
                  [half((-(sig + kap), 0, 1), H/2)])
    return dict(H=Hs)
def cert_8Is(rep):
    c, y0, hh, H, sig, kap = [Fq(x) for x in rep]
    P = ev(c_8Is, rep)
    Rh = Aff([[-1,0,0],[0,1,0],[0,0,-1]], (0, 0, H))          # half-turn about the (sheared) mirror line {x = 0, z = H/2}
    pm, pl = tiling1(hex1s(c, y0, hh))
    full = Piece([Fvec(v) for v in prism_V(hex1s(c, y0, hh), H, kap, 0).values()])
    return column_cert([P, mapP(Rh, P)], H, pm, pl, I3, 'the 8-I prism tiling over the symmetric type-1 hexagon; each prism halved by a plane through its mirror line at mid-height',
                       cont=[('hexagonal prism (2 halves)', full.pts, [0, 1], 2)])
entry('8-I-s', 'Truncated hexagonal prism (right or inclined), symmetric type 1 hexagon, 1/2 of hexagonal prism', '1981 pp. 323, 329', pr(54, 18, '2060', '(12)', R(1,2)),
      c_8Is, sy('c y0 hh H sig kap'), [(3, 1, 4, 2, R(1,4), 0), (3, 1, 4, 2, R(1,5), R(1,2))], cert_8Is, I3,
      'symmetric type-1 hexagon A(-1,0) B(1,0) C(c,y0) D(1,hh) E(-1,hh) F(-c,y0); prism of height H, sheared by z += kap x; cut by the plane through the mirror line {x = 0, z = H/2} with slope sig (0 < sig < H/(2c): six lateral faces cut)',
      parent=lambda rep: Piece([Fvec(v) for v in prism_V(hex1s(*[sp.Rational(str(x)) for x in rep[:3]]), Fq(rep[3]), Fq(rep[5]), 0).values()]))
entry('8-I-s-0', 'Truncated hexagonal prism, symmetric type 1 hexagon, cut through vertex', '1981 pp. 323, 329', pr(74, 17, '2042', '1(10)', R(1,2)),
      lambda c, y0, hh, H, kap: c_8Is(c, y0, hh, H, H/(2*c), kap), sy('c y0 hh H kap'), [(3, 1, 4, 2, 0), (3, 1, 4, 2, R(1,2))],
      lambda rep: cert_8Is((rep[0], rep[1], rep[2], rep[3], Fq(rep[3]) / (2*Fq(rep[0])), rep[4])), I3,
      '8-I-s with sig = H/(2c): the cutting plane passes through the bottom vertex F and the top vertex C (the shortest lateral edge reduced to zero)',
      parent=lambda rep: Piece([Fvec(v) for v in prism_V(hex1s(*[sp.Rational(str(x)) for x in rep[:3]]), Fq(rep[3]), Fq(rep[4]), 0).values()]))
def hex4(p, q1, q2, a, b): return [(p, -q1), (p, q2), (0, b), (-p, q2), (-p, -q1), (0, -a)]   # type 1 (vertical sides equal), mirror x = 0 through two vertices
def c_8IV(p, q1, q2, a, b, H, sig):
    V = prism_V(hex4(p, q1, q2, a, b), H)
    Vn = V if all(sp.sympify(x).is_Rational for x in (p, q1, q2, a, b, H, sig)) else prism_V(hex4(2, 1, 1, 2, 3), 2)
    return dict(H=sym_hrep(V, Vn, [half((-sig, 0, 1), H/2)]))
def cert_8IV(rep):
    H = Fq(rep[5]); P = ev(c_8IV, rep)
    Rh = Aff([[-1,0,0],[0,1,0],[0,0,-1]], (0, 0, H))
    hx = hex4(*rep[:5]); pm, pl = tiling1(hx)
    full = Piece([Fvec(v) for v in prism_V(hx, H).values()])
    return column_cert([P, mapP(Rh, P)], H, pm, pl, I3, 'prisms over a type-1 hexagon with a mirror line through two vertices, in columns; each prism halved by a plane through its centre and the mirror line {x = 0, z = H/2}, meeting both bases',
                       cont=[('symmetric hexagonal prism (2 halves)', full.pts, [0, 1], 2)])
entry('8-IV', 'Ungulated hexagonal prism (1/2 of symmetric hexagonal prism)', '1981 pp. 324, 329', pr(52, 18, '2222', '(12)', R(1,2)),
      c_8IV, sy('p q1 q2 a b H sig'), [(2, 1, 1, 2, 3, 2, 1), (3, 1, 2, 3, 4, 2, R(3,4))], cert_8IV, I3,
      'symmetric hexagon (p,-q1), (p,q2), (0,b), (-p,q2), (-p,-q1), (0,-a) (type 1, mirror line x = 0 through two vertices); prism of height H cut by the plane z = H/2 + sig x through the centre and the mirror line, meeting both bases (sig > H/(2p))',
      parent=lambda rep: Piece([Fvec(v) for v in prism_V(hex4(*[sp.Rational(str(x)) for x in rep[:5]]), Fq(rep[5])).values()]))

# ---------------- 8-I-1, 8-I-2 (and -0): uniformly sliced inclined prism of regular hexagonal section (screw of 60 degrees)
HEX6 = [(1,0), (0,1), (-1,1), (-1,0), (0,-1), (1,-1)]
HEX_LAT = [(1,1), (-1,2)]
HEX_SIDES = [(f['n'], f['c']) for f in Piece([(Fr(x), Fr(y), Fr(z)) for x, y in HEX6 for z in (0, 1)]).faces if f['n'][2] == 0]
def R60inv_pow(k):
    M = [[1, 0], [0, 1]]
    for _ in range(k % 6): M = [[M[0][0] + M[1][0], M[0][1] + M[1][1]], [-M[0][0], -M[0][1]]]   # (x,y) -> (x + y, -x) applied k times
    return M
def lam(k, s1, s2=0):
    """covector of lambda_k(p) = lambda_0(R60^-k p), lambda_0 = s1 x + s2 y"""
    M = R60inv_pow(k); return (s1 * M[0][0] + s2 * M[1][0], s1 * M[0][1] + s2 * M[1][1])
def c_screw(j):
    def f_(s1, s2, dl):
        l0 = lam(0, s1, s2); lj = lam(j, s1, s2)
        H = [half(n, c) for n, c in HEX_SIDES] + [half((l0[0], l0[1], -1), 0), half((-lj[0], -lj[1], 1), j*dl)]
        return dict(H=H)
    return f_
def screw_map():
    return Aff([[0,-1,0],[1,1,0],[0,0,1]], (0,0,0))
def cert_screw(j, zero=False):
    def g(rep):
        s1, s2 = Fq(rep[0]), Fq(rep[1]); dl = Fq(rep[2]) if not zero else dl0(j, s1, s2)
        P = ev(c_screw(j), (s1, s2, dl))
        S = Aff([[0,-1,0],[1,1,0],[0,0,1]], (0, 0, dl))
        col = []; A = IDENT
        for m in range(6 // j):
            col.append(mapP(A, P))
            for _ in range(j): A = S * A
        base = [(Fr(x), Fr(y)) for x, y in HEX6]
        l0 = lam(0, s1, s2)
        prism = [(x, y, l0[0]*x + l0[1]*y + z) for x, y in base for z in (0, 6*dl)]
        return column_cert(col, 6*dl, [([[1,0],[0,1]], (0,0))], HEX_LAT, GP,
                           'inclined prism of regular hexagonal section cut by the planes z = lambda_k(p) + k delta (lambda_k = lambda_0 turned by 60k degrees); the %d-segment pieces fill the column (screw: 60 degrees and delta)' % j,
                           cont=[('uniformly sliced prism (6 segments)', prism, list(range(6 // j)), 6 // j)])
    return g
def dl0(j, s1, s2):
    l0 = lam(0, s1, s2); lj = lam(j, s1, s2)
    return max((l0[0] - lj[0])*x + (l0[1] - lj[1])*y for x, y in HEX6) / j
for key, j, zero, F_, E_, ff, vf in [('8-I-1', 1, False, 54, 18, '2060', '(12)'), ('8-I-2', 2, False, 54, 18, '2060', '(12)'),
                                     ('8-I-1-0', 1, True, None, None, None, None), ('8-I-2-0', 2, True, None, None, None, None)]:
    if zero:
        cf = (lambda j: (lambda s1, s2: c_screw(j)(s1, s2, dl0(j, Fq(s1), Fq(s2)))))(j)
        entry(key, 'Truncated hexagonal prism (text only: shortest lateral edge reduced to zero)', '1981 p. 324', dict(F=None, E=None, ff=None, vf=None, frac=R(j, 6)),
              cf, (), [(R(1,2), R(1,5)), (1, R(1,3))], cert_screw(j, True), GP,
              '%d consecutive segment(s) of the uniformly sliced prism with delta at its least value (one lateral edge of length zero); text only, no table row' % j,
              parent=(lambda j: (lambda rep: Piece([(Fr(x), Fr(y), Fq(rep[0])*x + Fq(rep[1])*y + z) for x, y in HEX6 for z in (0, 6*dl0(j, Fq(rep[0]), Fq(rep[1])))])))(j))
    else:
        entry(key, 'Truncated hexagonal prism (%s of uniformly sliced hexagonal prism of regular section)' % ('1/6' if j == 1 else '1/3'), '1981 pp. 324, 329',
              pr(F_, E_, ff, vf, R(j, 6)), c_screw(j), sy('s1 s2 dl'), [(R(1,2), R(1,5), 1), (1, R(1,3), 2)], cert_screw(j), GP,
              'regular hexagon (basis GP, circumradius 1); %d consecutive segment(s) between z = lambda_0(p) = s1 x + s2 y and z = lambda_%d(p) + %d dl' % (j, j, j),
              parent=(lambda j: (lambda rep: Piece([(Fr(x), Fr(y), Fq(rep[0])*x + Fq(rep[1])*y + z) for x, y in HEX6 for z in (0, 6*Fq(rep[2]))])))(j))

# ---------------- 8-XXVIII: ungulated pentagonal prism (half of a symmetric pentagonal prism; pentagon = half of a regular hexagon)
PENT = [(0,1), (-1,1), (-1,0), (R(-1,2), R(-1,2)), (R(1,2), R(1,2))]
def c_8XXVIII(H, sig):
    V = prism_V([tuple(sp.Rational(str(c)) for c in v) for v in PENT], H)
    Vn = V if all(sp.sympify(x).is_Rational for x in (H, sig)) else prism_V([tuple(sp.Rational(str(c)) for c in v) for v in PENT], 2)
    return dict(H=sym_hrep(V, Vn, [half((-sig, -sig, 1), H/2)]))
def cert_8XXVIII(rep):
    H, sig = [Fq(x) for x in rep]
    P = ev(c_8XXVIII, rep)
    Rh = Aff([[0,-1,0],[-1,0,0],[0,0,-1]], (0, 0, H))       # half-turn about the mirror line (direction (-1,1)) at mid-height
    full = Piece([Fvec(v) for v in prism_V(PENT, H).values()])
    return column_cert([P, mapP(Rh, P)], H, [([[1,0],[0,1]], (0,0)), ([[-1,0],[0,-1]], (0,0))], HEX_LAT, GP,
                       'regular hexagons (basis GP) halved into symmetric pentagons; pentagonal prisms in columns, each halved by a plane through its mirror line at mid-height meeting both bases',
                       cont=[('symmetric pentagonal prism (2 halves)', full.pts, [0, 1], 2)])
# (8-XXVIII: see NOT_REBUILT)

# ================================================================== entries not reconstructed (recorded with the reason)
NOT_REBUILT = {
 '8-II-s': (pr(54, 18, '2060', '(12)', R(1,2)), 'needs a mirror-symmetric Kershner type-2 hexagon; none was constructed in this pass'),
 '8-II-s-0': (pr(74, 17, '2042', '1(10)', R(1,2)), 'as 8-II-s'),
 '8-III-s': (pr(54, 18, '2060', '(12)', R(1,2)), 'not built in this pass (same method as 8-I-s with a symmetric type-3 hexagon)'),
 '8-III-s-0': (pr(74, 17, '2042', '1(10)', R(1,2)), 'as 8-III-s'),
 '8-XIV': (pr(136, 16, '1052', '28', R(1,3)), 'parent 13-III (1979) is described only in words (two layers of triangular prisms, corrugated); the corrugation is not fixed by the text'),
 '8-XV': (pr(80, 17, '1232', '1(10)', R(1,4)), 'no quarter of the 12-faced square honeycomb cell (C4 or D2 cuts, slopes 1/4 to 1) nor of 14-I reproduces F80; 14-I quarters by z = 0 and a vertical plane give F84 (same face and vertex formulas, other graph)'),
 '8-XVII': (pr(55, 18, '1412', '(12)', R(1,4)), 'no quarter of the square honeycomb cell tried reproduces F55'),
 '8-XX': (pr(54, 18, '2060', '(12)', R(1,2)), 'parent 12-V (trapezoidal honeycomb cell, 1981d Figs. 3-4) not built in this pass'),
 '8-XXVII': (pr(95, 17, '341', '1(10)', R(1,6)), 'the triangular prism of six 7-XXIX trimmed to a regular hexagonal prism gives 7-faced pieces (f <= 1/3) or F203/F206 (f = 2/5), not F95; the reading of "cut from" is open'),
 '8-XXVII-0': (pr(206, 15, '224', '36'), 'depends on 8-XXVII; note that the trimmed piece with f = 2/5 already has the formulas 224-36 of F203/F206'),
 '8-XXVIII': (pr(46, 18, '11213', '(12)', R(1,2)), 'the symmetric pentagon tried (half of a regular hexagon) has two sides parallel to its mirror line, and every ungulated half through the mirror line then has 7 faces (331-(10)); a symmetric plane-filling pentagon without such sides (Cairo type) was not built. Note: central planes cut prisms over a symmetric hexagon into halves of type F46 11213-(12), but those halves are not congruent'),
 '8-XXX': (pr(50, 18, '3113', '(12)', R(1,4)), 'no quarter of the regular hexagonal prism by D2 cuts through the centre with small integer normals reproduces F50'),
 '8-XXXVI': (pr(105, 16, '2024', '28', R(1,4)), 'no halving of the 11-faced half of 16-I by planes through its 2-fold axis gives F105 (they give F265, F215 or 9, 11 faces)'),
}

# ================================================================== checks
def table_check(e, P, Pparent):
    c = combinatorics(P); p = e['printed']
    out = dict(ours=c, printed={k: (str(v) if v is not None else None) for k, v in p.items()}, cells=[])
    def cell(name, printed, ours, ok):
        out['cells'].append(dict(item=name, printed=printed, ours=ours, verdict=('MATCH' if ok else 'DIFFERS') if printed is not None else 'not printed'))
    cell('faces', 8, c['n_faces'], c['n_faces'] == 8)
    cell('edges', p['E'], c['n_edges'], p['E'] == c['n_edges'])
    cell('face formula', p['ff'], c['face_formula'], p['ff'] == c['face_formula'])
    cell('vertex formula', p['vf'], c['vertex_formula'], p['vf'] == c['vertex_formula'])
    fed = c.get('federico', [])
    if p['F'] is not None:
        okF = p['F'] in fed
        out['cells'].append(dict(item='Federico number', printed='F%d' % p['F'], ours=['F%d' % x for x in fed],
                                 verdict=('MATCH' if okF and len(fed) == 1 else ('MATCH within a Federico tie %s (same formulas, symmetry and complexity)' % ['F%d' % x for x in fed] if okF else 'DIFFERS'))))
        row = FED[p['F']]
        out['federico_row_of_printed_F'] = dict(row, consistent_with_printed_formulas=(row['faces'] == p['ff'] and row['verts'] == p['vf']))
    else:
        out['cells'].append(dict(item='Federico number', printed=None, ours=['F%d' % x for x in fed], verdict='not printed'))
    cell('vertices = edges - 6 (p. 328)', (p['E'] - 6) if p['E'] else None, c['n_vertices'], p['E'] is not None and c['n_vertices'] == p['E'] - 6)
    if p['frac'] is not None and Pparent is not None:
        fr = P.vol / Pparent.vol
        out['cells'].append(dict(item='fraction of the parent', printed=str(p['frac']), ours=str(fr), verdict='MATCH' if fr == Fq(p['frac']) else 'DIFFERS'))
    return out

def similar(P, GP_, Q, GQ_):
    """is there a vertex bijection P -> Q with all squared distances in a constant ratio (similarity)?  returns (ratio, map) or None"""
    a, b = P.pts, Q.pts
    if len(a) != len(b): return None
    GPq, GQq = Gf(GP_), Gf(GQ_)
    DA = [[d2(GPq, a[i], a[j]) for j in range(len(a))] for i in range(len(a))]
    DB = [[d2(GQq, b[i], b[j]) for j in range(len(b))] for i in range(len(b))]
    n = len(a)
    for j0 in range(n):
        for j1 in range(n):
            if j1 == j0 or DB[j0][j1] == 0: continue
            lam_ = DA[0][1] / DB[j0][j1]
            def bt(f):
                i = len(f)
                if i == n: return f
                for j in range(n):
                    if j not in f and all(DA[i][k] == lam_ * DB[j][f[k]] for k in range(i)):
                        r = bt(f + [j])
                        if r: return r
                return None
            r = bt([j0, j1]) if DA[0][1] == lam_ * DB[j0][j1] else None
            if r: return lam_, r
    return None

# ================================================================== special questions and text claims
GT = [[R(1,9), R(1,18), 0], [R(1,18), R(1,9), 0], [0, 0, R(1,24)]]   # TRD frame of study 2026-12-04 (TRDP coordinates)
OURS = {
 'trapezoid bipyramid (a)': [(0,0,0), (1,1,-1), (1,1,1), (2,-1,-2), (2,-1,2), (3,0,0)],
 'rhombus bipyramid': [(-1,2,2), (0,0,0), (0,0,3), (1,1,1), (1,1,4), (2,-1,2)],
 'solid (d)': [(0,0,0), (1,-2,-1), (1,-2,1), (1,1,-1), (1,1,1), (2,-1,-2), (2,-1,2), (3,0,0)],
}
def opposite_pairs(P):
    adj = graph_of(P); n = len(P.pts)
    return [(i, j) for i in range(n) for j in range(i + 1, n) if j not in adj[i]]

def special_questions(entries_by_key):
    out = {}
    t = sp.Symbol('t')
    # 8-V: central symmetry for every t (symbolic)
    V = c_8V(t)['V']
    sums = [tuple(sp.expand(V[p][i] + V[q][i]) for i in range(3)) for p, q in (('A','B'), ('C','F'), ('D','E'))]
    out['8-V central symmetry'] = dict(check='sums of the three pairs of opposite vertices of M_t(octahedron), identically in t: %s' % [str(s) for s in sums],
                                       verdict='every member of 8-V is centrally symmetric' if len(set(sums)) == 1 else 'NOT centrally symmetric')
    # 8-XXIX for t != 0: the two halves of a deformed 8-V
    rows = []
    for tv, nb in ((R(1,2), (1, -1, 0)), (R(1,2), (1, 2, 5)), (R(-1,5), (1, 3, -2)), (0, (1, 1, 0))):
        P = ev(c_8XXIX, (tv, nb[1], nb[2]))
        full = ev(c_8V, (tv,)); cen = tuple(sum(p[i] for p in full.pts) / 6 for i in range(3))
        Q = mapP(Aff([[-1,0,0],[0,-1,0],[0,0,-1]], scl(2, cen)), P)
        sg = congruences(P, Q, Gf(I3))
        S = direct_symmetries(full)
        rows.append(dict(t=str(tv), plane_normal=list(map(str, nb)), formulas=combinatorics(P)['face_formula'] + '-' + combinatorics(P)['vertex_formula'],
                         halves='directly congruent' if 1 in sg else ('mirror images only' if sg else 'not congruent'), direct_symmetries_of_8V=len(S)))
    out['8-XXIX halves for t != 0'] = dict(rows=rows,
        verdict='for t != 0 the deformed octahedron has only two direct symmetries (identity and a half-turn whose axis passes through two vertices), so a central plane meeting six edges cuts it into two mirror-image halves; Goldberg\'s fragmentation then needs both hands (the certificate above uses t = 0, where the halves are achiral)')
    # our trapezoid bipyramid
    A = PieceV([tuple(Fr(x) for x in v) for v in OURS['trapezoid bipyramid (a)']]); ca = combinatorics(A)
    mids = [add(A.pts[i], A.pts[j]) for i, j in opposite_pairs(A)]
    inF300 = [k for k, e in entries_by_key.items() if e['printed']['F'] == 300]
    # similarity to 8-V members: necessary condition central symmetry (similarities are affine)
    out['trapezoid bipyramid (a)'] = dict(
        combinatorics=dict((k, ca[k]) for k in ('face_formula', 'vertex_formula', 'n_edges', 'federico', 'complexity', 'automorphisms')),
        opposite_vertex_sums=[str(m) for m in mids], centrally_symmetric=(len(set(mids)) == 1),
        goldberg_entries_of_its_type=inF300,
        verdict=('NOT congruent and NOT similar to any member of 8-V (every 8-V member is centrally symmetric, (a) is not: the three opposite-vertex midpoints differ) '
                 'and of no other Goldberg octahedron (none has type F300 besides 8-V)') if len(set(mids)) > 1 else 'centrally symmetric: compare further')
    # rhombus bipyramid vs 8-V
    B = PieceV([tuple(Fr(x) for x in v) for v in OURS['rhombus bipyramid']]); cb = combinatorics(B)
    midsB = [add(B.pts[i], B.pts[j]) for i, j in opposite_pairs(B)]
    hits = {}
    for tv in (Fr(0), Fr(1,2), Fr(-1,5)):
        Q = ev(c_8V, (tv,)); s = similar(B, GT, Q, I3)
        hits[str(tv)] = None if s is None else dict(squared_ratio=str(s[0]))
    # semi-axis Gram matrix of the rhombus bipyramid and of M_t(octahedron)
    cen = tuple(m / 2 for m in midsB[0])
    axes = [sub(B.pts[j], cen) for i, j in opposite_pairs(B)]
    gram = [[str(sum(Gf(GT)[r][c] * u[r] * w[c] for r in range(3) for c in range(3))) for w in axes] for u in axes]
    out['rhombus bipyramid'] = dict(combinatorics=dict((k, cb[k]) for k in ('face_formula', 'vertex_formula', 'federico')),
        centrally_symmetric=(len(set(midsB)) == 1), semi_axis_gram=gram, similar_to_8V_member=hits,
        note='the semi-axis vectors of M_t(octahedron) are M a, M b, M b\' with a = (1,0,0), b = (0,1,1), b\' = (0,1,-1); their Gram matrix has the single off-diagonal entry Ma.Mb = 2t(2+3t), so an 8-V member with three mutually orthogonal semi-axes has t = 0 (or t = -2/3, the mirror image of t = 0)',
        verdict=('SIMILAR to 8-V at t = 0 (the undeformed square bipyramid of two cube-centre pyramids), squared ratio %s' % hits['0']['squared_ratio']) if hits['0'] else 'not similar to the tested members')
    # (d) vs 8-XXIII
    D = PieceV([tuple(Fr(x) for x in v) for v in OURS['solid (d)']]); cd = combinatorics(D)
    res = {}
    for fv in (Fr(1,3), Fr(1,4)):
        h1s, h2s = sp.symbols('h1 h2', positive=True)
        J = ev(c_join(3, False), (fv, 1, 2))     # combinatorial structure (generic heights)
        Vs = c_join(3, False)(sp.Rational(fv.numerator, fv.denominator), h1s, h2s)['V']
        Vn = {k: Fvec([sp.sympify(x).subs({h1s: 1, h2s: 2}) for x in v]) for k, v in Vs.items()}
        labs = {}
        for k, v in Vn.items(): labs.setdefault(v, k)
        names = [labs[p] for p in J.pts]
        G = sp.Matrix(GP)
        def dist(a, b):
            d = sp.Matrix([sp.sympify(Vs[a][i]) - sp.sympify(Vs[b][i]) for i in range(3)]); return sp.expand((d.T * G * d)[0])
        DJ = [[dist(a, b) for b in names] for a in names]
        DD = [[sp.Rational(str(d2(Gf(GT), p, q))) for q in D.pts] for p in D.pts]
        a_, b_ = graph_of(D), graph_of(J); n = len(D.pts)
        isos = []
        def bt(f):
            i = len(f)
            if i == n: isos.append(list(f)); return
            for j in range(n):
                if j not in f and len(b_[j]) == len(a_[i]) and all(((k in a_[i]) == (f[k] in b_[j])) for k in range(i)): bt(f + [j])
        bt([])
        sols = []
        m0, m1, m2, m3 = sp.symbols('m0 m1 m2 m3')     # lam2, lam2 h1^2, lam2 h2^2, lam2 h1 h2
        for f in isos:
            eqs = []
            for i in range(n):
                for j in range(i + 1, n):
                    ex = sp.Poly(DJ[f[i]][f[j]], h1s, h2s)
                    cf = {mon: ex.coeff_monomial(mon) for mon in (1, h1s**2, h2s**2, h1s*h2s)}
                    eqs.append(sp.Eq(DD[i][j], m0*cf[1] + m1*cf[h1s**2] + m2*cf[h2s**2] + m3*cf[h1s*h2s]))
            for x in sp.solve(eqs, [m0, m1, m2, m3], dict=True):
                if all(k in x for k in (m0, m1, m2, m3)) and x[m0] > 0 and x[m1] > 0 and x[m2] > 0 and sp.simplify(x[m3]**2 - x[m1]*x[m2]) == 0:
                    sols.append(dict(h1_squared=str(x[m1] / x[m0]), h2_squared=str(x[m2] / x[m0]), scale_squared=str(x[m0])))
        res[str(fv)] = dict(combinatorial_isomorphisms=len(isos), similarity_solutions=sols,
                            method='squared distances of the join (triangle side 1, heights h1, h2 free) are linear in lam2, lam2 h1^2, lam2 h2^2, lam2 h1 h2; solved exactly for every combinatorial isomorphism')
    out['solid (d) vs 8-XXIII construction'] = dict(combinatorics=dict((k, cd[k]) for k in ('face_formula', 'vertex_formula', 'federico')), by_cut_fraction=res,
        verdict='(d) is similar to the 8-XXIII member with f = 1/3 and h1 = h2 (values listed, triangle side 1), and to no member with f = 1/4 (any h1, h2)' if res['1/3']['similarity_solutions'] and not res['1/4']['similarity_solutions'] else 'see data')
    return out

def text_claims():
    out = []
    # 16-I: height of the replaced tetrahedra (1977 p. 105 says one-third, 1981 p. 326 says one-fourth)
    corner = (Fr(-3,2),)*3; base = [(Fr(-3,2), Fr(-1,2), Fr(-1,2)), (Fr(-1,2), Fr(-3,2), Fr(-1,2)), (Fr(-1,2), Fr(-1,2), Fr(-3,2))]
    apex = (Fr(-1),)*3
    assert apex in I16_PTS and all(b in I16_PTS for b in base)
    h_removed = abs(sum(corner) - sum(base[0])); h_new = abs(sum(apex) - sum(base[0]))
    out.append(dict(claim='16-I: corner tetrahedra (edge 1/3) replaced by shallow tetrahedra of "one-third of the height" (1977 p. 105) / "one-fourth of their height" (1981 p. 326)',
                    check='16-I = Voronoi cell of the diamond points ("the fundamental domain of the diamond crystal", 1981 p. 326): removed corner height %s, replaced height %s (in units of 1/sqrt3), ratio %s' % (h_removed, h_new, h_new / h_removed),
                    verdict='one-fourth (1981) is right; one-third (1977) is wrong' if h_new / h_removed == Fr(1,4) else 'other'))
    # 7-XXXVI printed "F36, 13 edges, 52-36" (1981 p. 326)
    P = Piece(pts_of_H(H_9VI() + sector_H((-1,-1,-1), (2,-1,-1), rot120((2,-1,-1)))))
    Q = Piece(pts_of_H(H_9VI() + sector_H((-1,-1,-1), rot120((2,-1,-1)), (2,-1,-1))))
    cs = [combinatorics(x) for x in (P, Q)]
    seven = [c for c in cs if c['n_faces'] == 7]
    out.append(dict(claim='1981 p. 326: the thirds of the nine-faced quarter of 16-I through its edges are "7-XXXVI, F36, 13 edges, 52-36"',
                    check='third through edges: %s faces, %s edges, %s-%s; Federico F36 = faces 52, vertices 26; 13 edges force 8 vertices' % (
                        seven[0]['n_faces'], seven[0]['n_edges'], seven[0]['face_formula'], seven[0]['vertex_formula']) if seven else 'no 7-faced third found',
                    verdict='printed vertex formula 36 is a misprint for 26 (52-36 would mean 9 vertices, 15 edges)' if seven and seven[0]['vertex_formula'] == '26' else 'see data'))
    # 9-faced quarter vs 1977 "seven-faced parts"
    q9 = combinatorics(Piece(pts_of_H(H_9VI())))
    ns = [(1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1)]
    q7 = combinatorics(Piece(pts_of_H(H_16I() + [half(tuple(b - a for a, b in zip(ns[0], nj)), 0) for nj in ns[1:]])))
    out.append(dict(claim='16-I into four congruent parts by the planes normal to the tetrahedron edges: "nine-faced" (1981 p. 326) and "seven-faced ... of three-fold symmetry" (1977 p. 105)',
                    check='the same six planes bound two different quartets: cones around the four apex directions give %d faces (%s-%s), cones around the four hexagon normals give %d faces (%s-%s)' % (
                        q9['n_faces'], q9['face_formula'], q9['vertex_formula'], q7['n_faces'], q7['face_formula'], q7['vertex_formula']),
                    verdict='both statements are right for their own quartet; the texts do not say which cones are meant'))
    # 8-XI: "one-half of the ten-of-diamonds" (text p. 327) vs "1/4 of ten-of-diamonds" (caption p. 330)
    halves = []
    for nv in [(1,0), (0,1), (1,1), (2,1), (1,2), (3,1), (1,3), (-2,1), (-1,2), (5,2)]:
        Hh = [half(n, c) for n, c in TOD_H] + [half((nv[0], 0, nv[1]), nv[0])]
        halves.append(combinatorics(Piece(pts_of_H(Hh)))['n_faces'])
    out.append(dict(claim='1981 p. 327: "8-XI ... one-half of the ten-of-diamonds"; caption p. 330: "8-XI ... 1/4 of ten-of-diamonds"',
                    check='halves of the ten-of-diamonds by planes through its axis have %s faces (no 8-faced half; Goldberg 1976 p. 520: 7 or 9); 8-XI as rebuilt is a quarter' % sorted(set(halves)),
                    verdict='the caption (1/4) is right; "one-half" in the text is wrong' if 8 not in halves else 'an 8-faced half exists'))
    # counts: "at least 49" types, "only 26 types" of Federico
    symbols = [e['key'] for e in ENTRIES if e['printed']['F'] is not None and e['key'] != '8-XXXIX'] + list(NOT_REBUILT)
    Fs = sorted({e['printed']['F'] for e in ENTRIES if e['printed']['F'] is not None and e['key'] != '8-XXXIX'} | {v[0]['F'] for v in NOT_REBUILT.values()})
    out.append(dict(claim='1981 abstract "The number of types is found to be at least 49"; p. 328 "Of the 257 possible types of octahedra, only 26 types have been found"',
                    check='table symbols (8-I ... 8-XXXVI, without the text-only 8-I-1-0, 8-I-2-0): %d; distinct printed F numbers: %d (%s)' % (len(symbols), len(Fs), ', '.join('F%d' % x for x in Fs)),
                    verdict='%d symbols (consistent with "at least 49"); %d distinct F numbers printed, not 26' % (len(symbols), len(Fs))))
    # 3 segments of the uniformly sliced prism = a member of 8-I-s (1981 p. 324)
    sig, dl = Fr(1,2), Fr(1)
    P3 = Piece(pts_of_H(c_screw(3)(sp.Rational(1,2), 0, 1)['H']))
    h = Aff([[-1,0,0],[1,1,0],[0,0,-1]], (0, 0, 6*dl))       # half-turn about {x = 0 (mirror line of the hexagon), z = 3 dl}
    hP = mapP(h, P3)
    prism = Piece([(Fr(x), Fr(y), sig*x + z) for x, y in HEX6 for z in (0, 6*dl)])
    fc = fill_check(prism.pts, [P3, hP])
    out.append(dict(claim='1981 p. 324: three segments of the uniformly sliced prism are "the same as 8-I-s"',
                    check='the 3-segment piece and its image under the half-turn about the mirror line {x = 0, z = 3 delta} fill the inclined prism between z = lambda_0 and z = lambda_0 + 6 delta: %s' % fc,
                    verdict='MATCH (it is the half of an inclined prism over a symmetric hexagon cut through its mirror line, i.e. an 8-I-s member)' if all(fc[k] for k in ('inside', 'disjoint', 'volume_equal')) else 'DIFFERS'))
    # 8-IV: types of the halves of hexagonal prisms by central planes (F51 vs the printed F52)
    seen = {}
    for name, hx in (('symmetric hexagon, mirror through two vertices', hex4(2, 1, 1, 2, 3)), ('symmetric hexagon, mirror through two side midpoints', hex1s(3, 1, 4)),
                     ('centrally symmetric hexagon', [(0,0), (3,0), (4,2), (3,4), (0,4), (-1,2)])):
        base = [(Fr(x), Fr(y)) for x, y in hx]
        PH = [(f['n'], f['c']) for f in Piece([(x, y, Fr(z)) for x, y in base for z in (0, 2)]).faces]
        cen = (sum(x for x, y in base) / 6, sum(y for x, y in base) / 6, Fr(1))
        for a_ in [Fr(k, 2) for k in range(-6, 7)]:
            for b_ in [Fr(k, 2) for k in range(-6, 7)]:
                n = (a_, b_, Fr(1))
                try: Q = Piece(from_halfspaces(PH + [(n, dot(n, cen))]))
                except Exception: continue
                c = combinatorics(Q)
                if c['n_faces'] == 8 and c['face_formula'] == '2222':
                    k = tuple(c['federico']); seen[k] = seen.get(k, 0) + 1
    out.append(dict(claim='1981 p. 329: "8-IV: Ungulated hexagonal prism, F52, 18 edges, 2222-(12)"',
                    check='halves of type 2222-(12) of prisms over three hexagons cut by central planes z - 1 = -(a (x - x0) + b (y - y0)), a, b in {-3, -5/2, ..., 3}: Federico rows %s' % {('F%s' % '/'.join(map(str, k))): v for k, v in seen.items()},
                    verdict='every such half is F51 (automorphism order 4, complexity 7140); F52 (order 2, complexity 6580) does not occur' if list(seen) == [(51,)] else 'see data'))
    # 8-XXXIX: faces of the halves of the eleven-faced union by planes through its axis
    fh = {}
    for beta in [R(-3), R(-2), R(-1), R(-1,2), R(-1,10), R(1,10), R(1,2), R(1), R(2), R(3)]:
        Q = Piece(pts_of_H(c_8XXXIX(R(1,3), R(1,2), beta)['H'])); c = combinatorics(Q)
        fh[str(beta)] = '%d faces %s-%s %s' % (c['n_faces'], c['face_formula'], c['vertex_formula'], c.get('federico', ''))
    out.append(dict(claim='1982 p. 41: "Another family of cutting planes produces eight-faced space-fillers, 143-36, ... 8-XXXIX, F 235"',
                    check='f = 1/3, h = 1/2 (so 1/h = 2): planes (x - 1) + beta z = 0 through the axis give %s' % fh,
                    verdict='8 faces only at beta = +-1/h (planes through the prism centres), type F236; 9 faces for |beta| < 1/h, 10 for |beta| > 1/h'))
    # 1982 decahedra p. 41: "A regular triangular prism can be cut into eight seven-faced space-fillers, shown as 7-XXIX"
    out.append(dict(claim='1982 decahedra p. 41: "A regular triangular prism can be cut into eight seven-faced space-fillers, shown as 7-XXIX and 7-XXIX-1 (Goldberg 1978)"',
                    check='the 7-XXIX division (1978 p. 182: "six congruent heptahedra") rebuilt here has 2n = 6 pieces for the triangular prism (8-XXIII, 8-XXVI certificates)',
                    verdict='"eight" contradicts the 1978 count of six (outside the octahedra; recorded only)'))
    return out

def hexagon_type_checks():
    out = {}
    def ang_cos(p, q, r, G):
        Gq = Gf(G); u = sub((q[0], q[1], 0), (p[0], p[1], 0)); w = sub((r[0], r[1], 0), (p[0], p[1], 0))
        return d2(Gq, (0,0,0), u), d2(Gq, (0,0,0), w), sum(Gq[i][j]*u[i]*w[j] for i in range(3) for j in range(3))
    H1 = [tuple(Fq(c) for c in v) for v in hex1(2, 3, 1, 2, 3, -1, 2)]
    out['8-I (type 1)'] = dict(hexagon=[[str(c) for c in v] for v in H1], P0P1_equals_P4P3=(sub(H1[1] + (0,), H1[0] + (0,)) == sub(H1[3] + (0,), H1[4] + (0,))))
    H3 = [tuple(Fq(c) for c in v) for v in hex3(3, 1, -1)]
    cs = []
    for i in (0, 2, 4):
        l1, l2, d = ang_cos(H3[i], H3[i - 1], H3[i + 1], GP); cs.append((str(l1), str(l2), str(d / sp.sqrt(sp.Rational(str(l1 * l2))))))
    out['8-III (type 3)'] = dict(hexagon=[[str(c) for c in v] for v in H3], at_A_C_E_sides_squared_and_cos=cs,
                                 ok=all(a == b and sp.nsimplify(c) == sp.Rational(-1, 2) for a, b, c in cs))
    H2 = hex2(R(1,5), R(1,8))
    out['8-II (type 2)'] = dict(hexagon=[[str(c) for c in v] for v in H2], n_vertices=len(H2))
    # Kershner type 2: a = d, c = e, A + B + D = 2 pi for some labelling; sides squared
    n = len(H2)
    sides = [ (H2[(i+1) % n][0]-H2[i][0])**2 + (H2[(i+1) % n][1]-H2[i][1])**2 for i in range(n)]
    found = []
    import mpmath
    for s0 in range(n):
        for dirn in (1, -1):
            V = [H2[(s0 + dirn*i) % n] for i in range(n)]
            sd = [(V[(i+1) % n][0]-V[i][0])**2 + (V[(i+1) % n][1]-V[i][1])**2 for i in range(n)]
            # Kershner labels: vertices A..F = V0..V5, side x ends at vertex X: a = V5V0, b = V0V1, c = V1V2, d = V2V3, e = V3V4, f = V4V5
            a, b, c, d, e_, f_ = sd[5], sd[0], sd[1], sd[2], sd[3], sd[4]
            def angle(i):
                p, q, r = V[i], V[i - 1], V[(i + 1) % n]
                u = (q[0]-p[0], q[1]-p[1]); w = (r[0]-p[0], r[1]-p[1])
                num = u[0]*w[0]+u[1]*w[1]; den = (u[0]**2+u[1]**2)*(w[0]**2+w[1]**2)
                return mpmath.acos(mpmath.mpf(num.numerator) / num.denominator / mpmath.sqrt(mpmath.mpf(den.numerator) / den.denominator))
            if a == d and c == e_:
                s = angle(0) + angle(1) + angle(3)
                if abs(s - 2*mpmath.pi) < 1e-40: found.append((s0, dirn))
    out['8-II (type 2)']['kershner_type2_labellings'] = found
    out['8-II (type 2)']['also_type1'] = any(sub(H2[(i+1) % n] + (0,), H2[i] + (0,)) == sub(H2[(i+3) % n] + (0,), H2[(i+4) % n] + (0,)) for i in range(n))
    return out

# ================================================================== main
def main():
    os.makedirs(DATA, exist_ok=True)
    only = sys.argv[1:]
    results = {}; final = True
    for e in ENTRIES:
        key = e['key']
        if only and key not in only: continue
        print('=' * 100); print(key, '|', e['name'], '|', e['desc']); sys.stdout.flush()
        rec = dict(symbol=key, goldberg_name=e['name'], source=e['page'], construction=e['desc'], parameters=[str(s) for s in e['syms']],
                   metric_G=[[str(x) for x in r] for r in e['G']], status='rebuilt')
        try:
            rec['symbolic'] = symbolic_planarity(e['cons'], e['syms'], e['reps'][0]) if e['syms'] else dict(checked='no free parameters (or construction not symbolic in its parameters)')
        except Exception as ex:
            rec['symbolic'] = dict(error=repr(ex))
        tcs = []
        for rep in e['reps']:
            P = ev(e['cons'], rep)
            Pp = e['parent'](rep) if e['parent'] else None
            tc = table_check(e, P, Pp)
            tc['parameters'] = [str(x) for x in rep]
            tc['vertices'] = [[str(x) for x in p] for p in P.pts]
            tc['volume'] = str(P.vol)
            tcs.append(tc)
        rec['table_check'] = tcs
        t0 = tcs[0]
        for cl in t0['cells']: print('   %-34s printed %-14s ours %-24s %s' % (cl['item'], cl['printed'], cl['ours'], cl['verdict']))
        same = [c['verdict'] for c in tcs[0]['cells']] == [c['verdict'] for c in tcs[1]['cells']]
        rec['second_point_same_verdicts'] = same
        print('   second parameter point gives the same verdicts:', same, '| second point:', tcs[1]['ours']['face_formula'], tcs[1]['ours']['vertex_formula'], tcs[1]['ours'].get('federico'))
        # Dehn invariant at both points
        dz = []
        for rep in e['reps']:
            P = ev(e['cons'], rep); dz.append(dehn(P, e['G']))
        rec['dehn'] = dz[0]; rec['dehn_second_point'] = dz[1]
        rec['dehn_ok'] = dz[0]['zero'] and dz[1]['zero']
        print('   Dehn invariant:', 'ZERO' if rec['dehn_ok'] else 'NOT SHOWN ZERO', dz[0]['classes'])
        # certificate
        P = ev(e['cons'], e['reps'][0])
        c = e['cert'](e['reps'][0])
        v = run_cert(P, c)
        rec['certificate'] = v
        rec['certificate_data'] = dict(lattice=[[str(x) for x in vv] for vv in c['lattice']], pieces=[[[str(x) for x in p] for p in q.pts] for q in c['pieces']])
        print('   certificate: %d pieces, congruent %s (%s; piece achiral: %s), volumes sum to period %s, pairs tested %d, overlaps %s -> %s' % (
            v['n_pieces'], v['congruent'], ','.join(v['hands']), v['achiral'], v['volume_sum_equals_period'], v['pairs_tested'], v['overlaps'] or 'none', 'ok' if v['ok'] else 'FAIL'))
        for cc in v['containers']: print('   region check:', cc)
        ok = v['ok'] and v['hands'] == ['direct'] and rec['dehn_ok'] and all(cc['ok'] for cc in v['containers'])
        rec['certificate_ok_direct'] = ok
        final = final and ok
        results[key] = rec
        sys.stdout.flush()
    if not only:
        for k, (p, why) in NOT_REBUILT.items():
            results[k] = dict(symbol=k, status='not rebuilt', printed={a: (str(b) if b is not None else None) for a, b in p.items()}, reason=why,
                              federico_row_of_printed_F=dict(FED[p['F']], consistent_with_printed_formulas=(FED[p['F']]['faces'] == p['ff'] and FED[p['F']]['verts'] == p['vf'])))
        results['_hexagon_type_checks'] = hexagon_type_checks()
        print('HEXAGONS:', json.dumps(results['_hexagon_type_checks'], default=str)[:1500])
        results['_text_claims'] = text_claims()
        for c in results['_text_claims']: print('TEXT CLAIM:', c['claim'], '|', c['check'], '|', c['verdict'])
        results['_special'] = special_questions({e['key']: e for e in ENTRIES})
        for k, v in results['_special'].items(): print('SPECIAL:', k, '|', json.dumps(v, default=str)[:1500])
    with open(os.path.join(DATA, 'octahedra.json' if not only else 'octahedra-partial.json'), 'w') as fh:
        json.dump(results, fh, indent=1, default=str)
    print('=' * 100)
    print('FINAL ok' if final else 'FINAL FAIL')

if __name__ == '__main__':
    main()
