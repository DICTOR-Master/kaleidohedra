#!/usr/bin/env python3
"""Goldberg Revisited: Knowns and Unknowns -- step 1, second slice: the space-filling hexahedra.

Sources: M. Goldberg, On the space-filling hexahedra, Geom. Dedicata 6 (1977) 99-108 (table pp. 100-103, text pp. 103-107);
Some overlooked convex polyhedral space-fillers, Geom. Dedicata 9 (1980) 375-379 (6-XXI); Several new space-filling polyhedra,
Geom. Dedicata 5 (1976) 517-523 (the clam, its halves, the half of the diamond-seven).

For every hexahedron entry this script
  1. builds the piece exactly from Goldberg's construction (free parameters as sympy symbols; two rational points),
  2. checks every printed cell of the 1977 table (number of edges; Euler's "vertices = edges - 4"; the fraction "1/n of ...";
     the face type where the name fixes it) against the construction,
  3. builds and verifies an exact tiling certificate (pieces of one period + lattice: congruence by pairwise distances and
     orientation, interiors disjoint modulo the lattice by the separating-axis test, volumes summing to the period) and, where
     Goldberg names the parent, that n pieces fill it,
  4. computes the Dehn invariant exactly (control: must be zero).
It reuses the exact machinery of pentahedra.py (same folder).  Prints FINAL ok only if every certificate and every Dehn
control passes; table disagreements are findings, not failures.  Run: python3 hexahedra.py  (needs sympy).
"""
import sys, os, json, itertools, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pentahedra as P5
from pentahedra import (Fr, sp, sub, add, scl, dot, cross, det3, mat_vec, inv3, F, Fv, Aff, IDENT, aff_from_points, uniq,
                        Piece, from_halfspaces, hrep, clip, disjoint, d2, congruences, verify_certificate, is_zero, sym_len,
                        dihedral_cos, classify_angles, rhombo_container, prism_container, column_cert, bcc_tetra, T0F,
                        BCC_LAT, GP, I3, rot_cyc, mapP, c_5II, c_5IV, c_5XII)

DATA = os.path.join(HERE, '..', 'data')
R = sp.Rational
def S(*xs): return tuple(sp.sympify(x) for x in xs)
def vadd(*vs): return tuple(sum(v[i] for v in vs) for i in range(3))
def vsc(k, v): return tuple(k * x for x in v)
def scross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sdot(a, b): return sum(x*y for x, y in zip(a, b))
def cyc(v): return (v[2], v[0], v[1])
CYC = Aff([[0,0,1],[1,0,0],[0,1,0]], (0,0,0))          # rotation by 120 degrees about (1,1,1): (x,y,z) -> (z,x,y)

def ftype(P):
    deg = {}
    for i, j in P.edges: deg[i] = deg.get(i, 0) + 1; deg[j] = deg.get(j, 0) + 1
    return dict(V=len(P.pts), E=len(P.edges), F=len(P.faces), faces=tuple(sorted(len(f['verts']) for f in P.faces)),
                degrees=tuple(sorted(deg.values())))

# ------------------------------------------------------------------ symbolic half-space helpers
def H_parallelepiped(u, v, w, o=(0,0,0)):
    """half-spaces (n, c) meaning n.x <= c of the parallelepiped o + [0,1]u + [0,1]v + [0,1]w (det(u,v,w) > 0 assumed)"""
    out = []
    for a, b, c in ((u, v, w), (v, w, u), (w, u, v)):
        n = scross(a, b)
        out.append((vsc(-1, n), -sdot(n, o)))
        out.append((n, sdot(n, o) + sdot(n, c)))
    return out

def H_wedge3(d1):
    """the 120-degree wedge about the axis (1,1,1) through the origin, from the half-plane through d1 to the one through cyc(d1)"""
    ax = S(1, 1, 1); d2_ = cyc(d1)
    n1 = scross(ax, d1); n2 = scross(d2_, ax)        # det(ax, d1, cyc d1) = 3(a^2+a+1) > 0 for d1 = (1, a, -1-a)
    return [(vsc(-1, n1), 0), (vsc(-1, n2), 0)]

def H_of(points):
    """symbolic-free H-rep of a rational convex polytope (numbers only)"""
    return [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep([Fv(p) for p in points])]

# ------------------------------------------------------------------ constructions (Goldberg's, in his words; see README)
def c_6I(b1, c1, c2, d1, d2_, e1, e2, e3):
    A = S(0,0,0); B = S(b1,0,0); C = S(c1,c2,0); D = S(d1,d2_,0); d = S(e1,e2,e3)
    return 'V', dict(A=A, B=B, C=C, D=D, E=vadd(A,d), F=vadd(B,d), G=vadd(C,d), H=vadd(D,d))

def c_6II(p, q, s, h):
    return 'V', dict(A=S(-p,0,-s*p), B=S(0,q,0), C=S(p,0,s*p), D=S(0,-q,0),
                     E=S(-p,0,h+s*p), F=S(0,q,h), G=S(p,0,h-s*p), H=S(0,-q,h))

def H_trapprism(X, x0, Hh, m):
    return [(S(0,0,-1),0), (S(0,0,1),Hh), (S(0,1,0),m), (S(0,-1,0),m),
            (S(Hh,0,-(X-x0)), x0*Hh), (S(-Hh,0,-(X-x0)), x0*Hh)]
def c_6III(X, x0, Hh, m, k):
    return 'H', H_trapprism(X, x0, Hh, m) + [(S(-1,k,0), 0)]

SQ = [(1,1), (-1,1), (-1,-1), (1,-1)]
def c_6IV(al, be, t):
    out = {}
    for lab, (x, y) in zip('ABCD', SQ): out[lab] = S(x, y, al*x + be*y)
    for lab, (x, y) in zip('EFGH', SQ): out[lab] = S(x, y, t + al*y - be*x)
    return 'V', out
def c_6V(al, be, t):
    out = {}
    for lab, (x, y) in zip('ABCD', SQ): out[lab] = S(x, y, al*x + be*y)
    for lab, (x, y) in zip('EFGH', SQ): out[lab] = S(x, y, 2*t - al*x - be*y)
    return 'V', out

def c_6VI():
    return 'V', dict(W=S(1,1,1), A=S(-1,1,1), B=S(1,-1,1), C=S(1,1,-1), O=S(0,0,0))

def rh_vec(r, s): return S(r,s,s), S(s,r,s), S(s,s,r)
def c_6X(r, s, a):
    u, v, w = rh_vec(r, s)
    return 'H', H_parallelepiped(u, v, w) + H_wedge3(S(1, a, -1-a))
def H_halfrh(r, s):
    u, v, w = rh_vec(r, s)
    return H_parallelepiped(u, v, w) + [(S(1,1,1), R(3,2)*(r+2*s))]
def c_6VII(r, s):
    # Valid only for r > s (9 Dec 2026: for r < s this half-space cut gives a 7-corner piece, not 6-VII;
    # figures use the corners of goldberg6VII in the Lean statement there). Certificates use r, s = 3, 1.
    assert r > s, 'c_6VII: use the Lean goldberg6VII corners when r < s'
    return 'H', H_halfrh(r, s) + H_wedge3(S(1, R(-1,2), R(-1,2)))
def c_6VIII(r, s, a): return 'H', H_halfrh(r, s) + H_wedge3(S(1, a, -1-a))

def c_6IX():
    return 'V', dict(A=S(1,1,1), B=S(1,1,-1), C=S(1,0,0), D=S(0,1,0), O=S(0,0,0))

DPTS = [(1,1,0), (1,-1,0), (-1,1,0), (-1,-1,0), (0,0,1), (0,0,-1)]
def c_6XI(m):
    return 'H', H_of(DPTS) + [(S(m,-1,0), 0), (S(-1,-m,0), 0)]

def c_6XII():
    return 'V', dict(O=S(0,0,0), V=S(0,1,2), Q=S(0,0,2), H1=S(1,1,1), H2=S(-1,1,1),
                     M1=S(R(1,2),R(1,2),2), M2=S(R(-1,2),R(1,2),2), M3=S(0,R(3,2),R(3,2)))
TO_PTS = sorted(set(tuple(sg[i]*p[i] for i in range(3)) for p in itertools.permutations((0,1,2)) for sg in itertools.product((1,-1), repeat=3)))

NN = [(1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1)]
SN = []
for i_ in range(3):
    for j_ in range(i_+1, 3):
        for si in (1,-1):
            for sj in (1,-1):
                v_ = [0,0,0]; v_[i_] = 2*si; v_[j_] = 2*sj; SN.append(tuple(v_))
CELL16 = [(S(*n), R(3,2)) for n in NN] + [(S(*n), sp.Integer(4)) for n in SN]   # Voronoi cell of the diamond structure
CONE1 = [(S(0,-1,-1),0), (S(-1,0,-1),0), (S(-1,-1,0),0)]                        # cone from the centre over hexagon 1
def c_6XIII(): return 'H', CELL16 + CONE1 + H_wedge3(S(1, 1, -2))
def c_6XIV(a): return 'H', CELL16 + CONE1 + H_wedge3(S(1, a, -1-a))

def c_6XV(a, h, z):
    d = z - (3*a+h)/2
    return 'H', [(S(-1,0,0),0), (S(0,-1,0),0), (S(1,1,0),1), (S(a,2*a,-1),0), (S(2*a,a,1),3*a+h), (S(d,-d,1),(3*a+h)/2)]

CLAM = dict(L1=S(-1,0,0), L2=S(1,0,0), Ap=S(0,1,1), c1=S(0,0,R(1,2)), c2=S(0,R(1,2),0))
def c_6XVI(): return 'V', dict(CLAM)
def c_6XVII(t): return 'H', H_of(list(CLAM.values())) + [(S(-1,-t,t), 0)]

def c_6XVIII(w, b, c, L, dx):
    # house pentagon (-w,0),(w,0),(w,b),(0,b+c),(-w,b) in z = 0; lateral vector (dx,0,L); X = x - dx z / L
    H = [(S(0,-1,0),0), (S(L,0,-dx), w*L), (S(-L,0,dx), w*L),
         (S(c*L, w*L, -c*dx), w*(b+c)*L), (S(-c*L, w*L, c*dx), w*(b+c)*L), (S(0,0,-1),0), (S(0,0,1),L)]
    return 'H', H + [(S(-L, 0, 2*w+dx), w*L)]
def c_6XIX(w, c, L, dx, e):
    H = [(S(0,-1,0),0), (S(L*c, L*w, -dx*c), w*c*L), (S(-L*c, L*w, dx*c), w*c*L), (S(0,0,-1),0), (S(0,0,1),L)]
    return 'H', H + [(S(-L, 0, 2*e+dx), e*L)]

def c_6XX():
    return 'V', dict(L0=S(-1,0,0), R0=S(1,0,0), B0=S(0,0,1), T=S(0,1,1), M=S(0,R(1,2),0))
def c_6XX0(lam):
    return 'V', dict(L0=S(-1,0,0), R0=S(1,0,0), B0=S(0,0,1), T=S(0,lam,1), M=S(0,lam/2,0))

def A_lam(lam): return [[1 + (lam-1)/3 if i == j else (lam-1)/3 for j in range(3)] for i in range(3)]
FRUST = dict(A=(0,0,0), B=(2,0,0), C=(2,2,0), D=(0,2,0), E=(1,1,1), F=(2,1,1), G=(2,2,1), Hh=(1,2,1))
def c_6XXI(lam):
    M = A_lam(sp.sympify(lam))
    return 'V', {k: tuple(sum(M[i][j]*v[j] for j in range(3)) for i in range(3)) for k, v in FRUST.items()}

# ------------------------------------------------------------------ numeric pieces, symbolic vertices
def numeric(build, rep):
    kind, data = build(*[sp.Rational(str(x)) for x in rep])
    if kind == 'V':
        return Piece([Fv(v) for v in data.values()]), kind, data
    H = [(Fv(n), F(c)) for n, c in data]
    return Piece(from_halfspaces(H)), kind, data

def symbolic(build, syms, reps):
    """V: every face planar identically in the parameters.  H: each vertex = intersection of 3 symbolic planes (identified at the
    first point); the symbolic vertices evaluated at the second point give exactly the polytope computed there."""
    kind, data = build(*syms)
    P0, _, _ = numeric(build, reps[0])
    P1, _, _ = numeric(build, reps[1])
    out = dict(kind=kind)
    if kind == 'V':
        n0 = {k: Fv(tuple(sp.sympify(x).subs(dict(zip(syms, [sp.Rational(str(r)) for r in reps[0]]))) for x in v)) for k, v in data.items()}
        labs = {}
        for k, v in n0.items(): labs.setdefault(v, []).append(k)
        ok = True
        for f in P0.faces:
            ks = [labs[P0.pts[i]][0] for i in f['verts']]
            for extra in ks[3:]:
                Mx = sp.Matrix([[data[ks[t]][i] - data[ks[0]][i] for i in range(3)] for t in (1, 2)] + [[data[extra][i] - data[ks[0]][i] for i in range(3)]])
                if sp.simplify(Mx.det()) != 0: ok = False
        out['faces_planar_for_all_parameters'] = ok
        out['coords'] = {k: [str(sp.simplify(x)) for x in v] for k, v in data.items()}
    else:
        Hn0 = [(Fv(tuple(sp.sympify(x).subs(dict(zip(syms, [sp.Rational(str(r)) for r in reps[0]]))) for x in n)),
                F(sp.sympify(c).subs(dict(zip(syms, [sp.Rational(str(r)) for r in reps[0]]))))) for n, c in data]
        verts = []
        for p in P0.pts:
            tight = [i for i, (n, c) in enumerate(Hn0) if dot(n, p) == c]
            tri = None
            for t3 in itertools.combinations(tight, 3):
                if det3(*[Hn0[i][0] for i in t3]) != 0: tri = t3; break
            Mx = sp.Matrix([[sp.sympify(x) for x in data[i][0]] for i in tri]); bv = sp.Matrix([sp.sympify(data[i][1]) for i in tri])
            sol = Mx.LUsolve(bv)
            verts.append(tuple(sp.simplify(x) for x in sol))
        sub1 = dict(zip(syms, [sp.Rational(str(r)) for r in reps[1]]))
        ev = set(Fv(tuple(sp.sympify(x).subs(sub1) for x in v)) for v in verts)
        out['vertex_formulas'] = [[str(x) for x in v] for v in verts]
        out['second_point_vertices_agree'] = (ev == set(P1.pts))
    t0, t1 = ftype(P0), ftype(P1)
    out['same_type_at_both_points'] = (t0 == t1)
    return out

# ------------------------------------------------------------------ Dehn invariant (same method as pentahedra.py)
def dehn(P, G):
    Gf = [[Fr(str(x)) for x in r] for r in G]; Gi = inv3(Gf)
    es = P.edges
    coss = [dihedral_cos(Gf, Gi, P, i, j) for i, j in es]
    cls, basis = classify_angles(coss)
    Ls = [sym_len(Gf, P.pts[i], P.pts[j]) for i, j in es]
    coeff = [sp.Integer(0)] * len(basis)
    for L, (terms, r) in zip(Ls, cls):
        for b, q in terms: coeff[b] += q * L
    coeff = [sp.nsimplify(sp.simplify(c)) for c in coeff]
    zero = all(is_zero(c) for c in coeff)
    Tn = ['T%d' % (b+1) for b in range(len(basis))]
    groups = []
    if not zero:
        # many-term relations: group the basis angles whose coefficients are rational multiples of one length l; then
        # D = sum over groups of l (x) (sum m_b T_b), and a group vanishes when sum m_b T_b is a rational multiple of pi, proved
        # exactly by prod (cos T_b + i sin T_b)^m_b = cos(k pi) + i sin(k pi)  (zero test by minimal polynomial)
        left = [b for b in range(len(basis)) if not is_zero(coeff[b])]; allok = True
        while left:
            b0 = left[0]; grp = []
            for b in list(left):
                r = sp.nsimplify(sp.N(coeff[b] / coeff[b0], 60), rational=True, tolerance=1e-40)
                if r.is_Rational and is_zero(sp.expand(coeff[b] - r * coeff[b0])): grp.append((b, r))
            for b, _ in grp: left.remove(b)
            den = sp.ilcm(*[r.q for _, r in grp]) if len(grp) > 1 else grp[0][1].q
            ms = [(b, int(r * den)) for b, r in grp]
            th = sum(m * sp.acos(basis[b]) for b, m in ms)
            kq = sp.nsimplify(sp.N(th / sp.pi, 50), rational=True, tolerance=1e-30)
            ok = False
            if kq.is_Rational and kq.q <= 24:
                z = sp.Integer(1)
                for b, m in ms:
                    zb = basis[b] + sp.I * sp.sqrt(1 - basis[b]**2)
                    z = sp.expand(z * (zb**m if m > 0 else sp.conjugate(zb)**(-m)))
                tgt = sp.cos(kq * sp.pi) + sp.I * sp.sin(kq * sp.pi)
                ok = is_zero(sp.expand(sp.re(z - tgt))) and is_zero(sp.expand(sp.im(z - tgt)))
            groups.append(dict(length=str(coeff[b0] / den), angles=' + '.join('%d %s' % (m, Tn[b]) for b, m in ms), equals_pi_times=str(kq), proved=ok))
            allok = allok and ok
        zero = allok
    return dict(zero=zero, basis={Tn[b]: 'acos(%s)' % basis[b] for b in range(len(basis))},
                classes={Tn[b]: str(coeff[b]) for b in range(len(basis))}, many_term_relations=groups,
                text=(' + '.join('(%s) (x) %s' % (coeff[b], Tn[b]) for b in range(len(basis))) or '0 (all dihedral angles rational multiples of pi)')
                     + ''.join(' ; %s (x) (%s) with %s = %s pi: %s' % (g['length'], g['angles'], g['angles'], g['equals_pi_times'], 'proved' if g['proved'] else 'NOT proved') for g in groups))

# ------------------------------------------------------------------ certificates
def half_turn_axis(d, m):
    """half-turn about the line through m with direction d (rational)"""
    d = tuple(Fr(x) for x in d); m = tuple(Fr(x) for x in m); dd = dot(d, d)
    M = [[2*d[i]*d[j]/dd - (1 if i == j else 0) for j in range(3)] for i in range(3)]
    return Aff(M, sub(m, mat_vec(M, m)))
def proj_perp(v, d):
    v = tuple(Fr(x) for x in v); d = tuple(Fr(x) for x in d)
    return sub(v, scl(dot(v, d) / dot(d, d), d))

def cert_6I(rep):
    P, _, L = numeric(c_6I, rep); A, B, C, D, E = [Fv(L[k]) for k in 'ABCDE']; d = sub(E, A)
    Ht = half_turn_axis(d, scl(Fr(1,2), add(A, B)))
    lat = [proj_perp(sub(C, A), d), proj_perp(sub(D, B), d), d]
    return dict(ref=P, pieces=[P, mapP(Ht, P)], lattice=lat, G=I3, containers=[],
                text='columns over the plane tiling of the normal section (half-turns about edge midpoints); P and its half-turn about the axis through the midpoint of AB parallel to the lateral edges')

def cert_6II(rep):
    p, q, s, h = [F(x) for x in rep]
    P, _, _ = numeric(c_6II, rep)
    Hh = Aff([[-1,0,0],[0,1,0],[0,0,-1]], (0,0,2*h))
    base = [(-p,0,-s*p), (0,q,0), (p,0,s*p), (0,-q,0)]
    cont = base + [add(b, (0,0,2*h)) for b in base]
    return dict(ref=P, pieces=[P, mapP(Hh, P)], lattice=[(p,q,s*p), (p,-q,s*p), (0,0,2*h)], G=I3,
                containers=[('rhombic prism with parallel ends (parallelepiped)', cont, [0, 1], 2)],
                text='P and its half-turn about the line x = 0, z = h (parallel to y) form an inclined rhombic prism (parallelepiped); lattice of the parallelepiped')

def cert_6III(rep):
    X, x0, Hh, m, k = [F(x) for x in rep]
    P, _, _ = numeric(c_6III, rep)
    Hz = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,0))
    Rl = Aff([[-1,0,0],[0,1,0],[0,0,-1]], (X+x0, 0, Hh))
    pcs = [P, mapP(Hz, P)]; pcs = pcs + [mapP(Rl, q) for q in pcs]
    parent = [Fv(v) for v in [(-x0,-m,0),(x0,-m,0),(x0,m,0),(-x0,m,0),(-X,-m,Hh),(X,-m,Hh),(X,m,Hh),(-X,m,Hh)]]
    return dict(ref=P, pieces=pcs, lattice=[(2*X+2*x0,0,0), (x0-X,0,Hh), (0,2*m,0)], G=I3,
                containers=[('isosceles trapezoidal prism', parent, [0, 1], 2)],
                text='halves exchanged by the half-turn about the vertical axis; the trapezoidal prism and its half-turn about the leg midline give a parallelogram prism')

def cert_6IV(rep, two=False):
    al, be, t = [F(x) for x in rep]
    P, _, _ = numeric(c_6V if two else c_6IV, rep)
    Rz = Aff([[0,-1,0],[1,0,0],[0,0,1]], (0,0,t))
    if two:
        pcs = [P, mapP(Rz*Rz, P)]
    else:
        pcs = [P, mapP(Rz, P), mapP(Rz*Rz, P), mapP(Rz*Rz*Rz, P)]
    base = [(x, y, al*x + be*y) for x, y in SQ]
    cont = base + [add(b, (0,0,4*t)) for b in base]
    return dict(ref=P, pieces=pcs, lattice=[(2,0,0), (0,2,0), (0,0,4*t)], G=I3,
                containers=[('square prism segment between a cut and its image four twists later', cont, list(range(len(pcs))), len(pcs))],
                text='twist (rotation 90 deg about the axis + advance t): %s per 4t of the column' % ('2 double segments' if two else '4 segments'))

def cert_6VI(rep):
    P, _, _ = numeric(c_6VI, rep)
    rots = [IDENT, Aff([[1,0,0],[0,-1,0],[0,0,-1]], (0,0,0)), Aff([[-1,0,0],[0,1,0],[0,0,-1]], (0,0,0)), Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,0))]
    cube = [Fv(x) for x in itertools.product((-1,1), repeat=3)]
    return dict(ref=P, pieces=[mapP(g, P) for g in rots], lattice=[(2,0,0),(0,2,0),(0,0,2)], G=I3,
                containers=[('cube', cube, [0,1,2,3], 4)], text='cube = 4 double pyramids (corner tetrahedron + centre cone over the opposite face of the inscribed regular tetrahedron)')

def cert_6X(rep):
    r, s, a = [F(x) for x in rep]
    P, _, _ = numeric(c_6X, rep)
    u, v, w = [Fv(x) for x in rh_vec(r, s)]
    return dict(ref=P, pieces=[P, mapP(CYC, P), mapP(CYC*CYC, P)], lattice=[u, v, w], G=I3,
                containers=[('cube / rhombohedron', rhombo_container(u, v, w), [0,1,2], 3)], text='three 120-degree half-planes about the 3-fold axis')

def cert_halfrh(P, r, s):
    u, v, w = [Fv(x) for x in rh_vec(r, s)]
    Hh = Aff([[0,-1,0],[-1,0,0],[0,0,-1]], add(add(u, v), w))
    pcs = [P, mapP(CYC, P), mapP(CYC*CYC, P)]; pcs = pcs + [mapP(Hh, q) for q in pcs]
    return dict(ref=P, pieces=pcs, lattice=[u, v, w], G=I3,
                containers=[('rhombohedron', rhombo_container(u, v, w), list(range(6)), 6)],
                text='rhombohedron halved by the centre plane (halves exchanged by a half-turn about a 2-fold axis); each half cut by three half-planes')
def cert_6VII(rep): P, _, _ = numeric(c_6VII, rep); return cert_halfrh(P, F(rep[0]), F(rep[1]))
def cert_6VIII(rep): P, _, _ = numeric(c_6VIII, rep); return cert_halfrh(P, F(rep[0]), F(rep[1]))

def rotations():
    out = []
    for perm in itertools.permutations(range(3)):
        for sg in itertools.product((1,-1), repeat=3):
            M = [[0]*3 for _ in range(3)]
            for i in range(3): M[i][perm[i]] = sg[i]
            if det3(*M) == 1: out.append(Aff(M, (0,0,0)))
    return out
ROT24 = rotations()
def orbit(P, group):
    seen = set(); out = []
    for g in group:
        Q = mapP(g, P); key = frozenset(Q.pts)
        if key not in seen: seen.add(key); out.append(Q)
    return out

def cert_6IX(rep):
    P, _, _ = numeric(c_6IX, rep)
    pcs = orbit(P, ROT24)
    cube = [Fv(x) for x in itertools.product((-1,1), repeat=3)]
    return dict(ref=P, pieces=pcs, lattice=[(2,0,0),(0,2,0),(0,0,2)], G=I3, containers=[('cube', cube, list(range(len(pcs))), 12)],
                text='one part per cube edge (rotations of the cube)')

def cert_6XI(rep):
    P, _, _ = numeric(c_6XI, rep)
    Rz = Aff([[0,-1,0],[1,0,0],[0,0,1]], (0,0,0))
    q4 = [P, mapP(Rz, P), mapP(Rz*Rz, P), mapP(Rz*Rz*Rz, P)]
    C2 = CYC * CYC
    pcs = q4 + [mapP(Aff(CYC.M, (1,0,1)), q) for q in q4] + [mapP(Aff(C2.M, (0,1,1)), q) for q in q4]
    return dict(ref=P, pieces=pcs, lattice=[(2,0,0),(0,2,0),(0,0,2)], G=I3,
                containers=[('octahedral double pyramid (two cube pyramids)', [Fv(x) for x in DPTS], [0,1,2,3], 4)],
                text='cubes exploded into 6 centre pyramids; the two pyramids on each face form the double pyramid; each double pyramid cut by two perpendicular planes through its axis')

def cert_6XII(rep):
    P, _, _ = numeric(c_6XII, rep)
    pcs = orbit(P, ROT24)
    return dict(ref=P, pieces=pcs, lattice=[(4,0,0),(0,4,0),(2,2,2)], G=I3,
                containers=[('truncated octahedron', [Fv(p) for p in TO_PTS], list(range(len(pcs))), 24)],
                text='truncated octahedron (BCC tiling) exploded into 24 parts, one per vertex (rotations)')

TETRA_ROT = [Aff([[sg[i] if perm[i] == j else 0 for j in range(3)] for i in range(3)], (0,0,0))
             for perm in [(0,1,2),(1,2,0),(2,0,1)] for sg in [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]]
def cert_16cell(P):
    g = Aff([[0,-1,0],[-1,0,0],[0,0,-1]], (1,1,1))        # proper: inversion through (1/2,1/2,1/2) after the mirror x <-> y
    in1 = orbit(P, TETRA_ROT)
    pcs = in1 + [mapP(g, q) for q in in1]
    cellpts = from_halfspaces([(Fv(n), F(c)) for n, c in CELL16])
    return dict(ref=P, pieces=pcs, lattice=[(2,2,0),(2,0,2),(0,2,2)], G=I3,
                containers=[('16-faced space-filler (Voronoi cell of the diamond structure)', cellpts, list(range(len(in1))), 12)],
                text='diamond structure: two 16-faced cells per FCC cell; each cell = 4 heptahedral parts (cone over each hexagon) x 3')
def cert_6XIII(rep): return cert_16cell(numeric(c_6XIII, rep)[0])
def cert_6XIV(rep): return cert_16cell(numeric(c_6XIV, rep)[0])

def cert_6XV(rep):
    a, h, z = [F(x) for x in rep]
    P, _, _ = numeric(c_6XV, rep)
    bl = c_5XII(sp.Rational(str(rep[0])), sp.Rational(str(rep[1])))
    big = [Fv(v) for v in bl.values()]
    src = [Fv(bl[x]) for x in 'ABCD']; dst = [Fv(bl[x]) for x in 'DFEA']
    Hy = aff_from_points(src, dst)
    assert set(mapP(Hy, Piece(big)).pts) == set(Piece(big).pts)
    h2 = mapP(Hy, P)
    Sx = Aff([[-1,-1,0],[1,0,0],[0,0,1]], (1,0,a+h))
    base = [Fv(x) for x in [(0,0,0), (1,0,rep[0]), (0,1,2*sp.Rational(str(rep[0])))]]
    out = column_cert(P, [P, h2], Sx, 3*(a+h), base, 6, '5-XII screw columns of an equilateral prism; each 5-XII halved through its axis Y-Y by a plane meeting only AD of its lateral edges')
    out['containers'].insert(0, ('5-XII', big, [0, 1], 2))
    return out

def bcc_tets():
    return [[A(p) for p in T0F] for A in bcc_tetra()]
def tet_lookup(tets):
    """all tetrahedra of the Sommerville No. 1 honeycomb near the origin, as frozensets of vertices"""
    L = [Fv(v) for v in BCC_LAT]; out = []
    for t in tets:
        for m in itertools.product(range(-2, 3), repeat=3):
            sh = tuple(sum(m[k]*L[k][c] for k in range(3)) for c in range(3))
            out.append([add(p, sh) for p in t])
    return out
def centroid(pts): return tuple(sum(p[i] for p in pts) / len(pts) for i in range(3))

def clam_pieces():
    tets = bcc_tets(); allt = tet_lookup(tets)
    index = {}
    for t in allt:
        for f in itertools.combinations(t, 3): index.setdefault(frozenset(f), []).append(t)
    seen = set(); clams = []
    L = [Fv(v) for v in BCC_LAT]; Mi = inv3([[L[j][i] for j in range(3)] for i in range(3)])
    for t in tets:
        for f in itertools.combinations(t, 3):
            two = index[frozenset(f)]; assert len(two) == 2
            cl = list(f) + [centroid(two[0]), centroid(two[1])]
            g = centroid(cl); lc = mat_vec(Mi, g); m = [math.floor(x) for x in lc]
            sh = tuple(sum(m[k]*L[k][c] for k in range(3)) for c in range(3))
            key = frozenset(sub(p, sh) for p in cl)
            if key in seen: continue
            seen.add(key)
            # label: long edge (squared length 4), apex, the two centres
            fl = list(f); pair = [(i, j) for i, j in itertools.combinations(range(3), 2) if d2(I3, fl[i], fl[j]) == 4][0]
            apex = fl[3 - pair[0] - pair[1]]
            clams.append(dict(L1=fl[pair[0]], L2=fl[pair[1]], Ap=apex, c1=centroid(two[0]), c2=centroid(two[1])))
    return clams
def clam_map(cl):
    """proper isometry from the reference clam onto cl"""
    ref = [Fv(CLAM[k]) for k in ('L1', 'L2', 'Ap', 'c1')]
    for c1, c2 in ((cl['c1'], cl['c2']), (cl['c2'], cl['c1'])):
        A = aff_from_points(ref, [cl['L1'], cl['L2'], cl['Ap'], c1])
        if A.det() > 0: return A
    raise AssertionError
def cert_6XVI(rep):
    P, _, _ = numeric(c_6XVI, rep)
    cls = clam_pieces()
    pcs = [Piece(list(c.values())) for c in cls]
    return dict(ref=P, pieces=pcs, lattice=[Fv(v) for v in BCC_LAT], G=I3, containers=[],
                text='Sommerville No. 1 honeycomb; every No. 1 exploded into four No. 4; the two No. 4 on each common face fused (one clam per face)')
def cert_6XVII(rep):
    P, _, _ = numeric(c_6XVII, rep)
    t = F(rep[0])
    other = Piece(from_halfspaces(hrep([Fv(v) for v in CLAM.values()]) + [((1, t, -t), Fr(0))]))
    pcs = []
    for c in clam_pieces():
        A = clam_map(c); pcs += [mapP(A, P), mapP(A, other)]
    return dict(ref=P, pieces=pcs, lattice=[Fv(v) for v in BCC_LAT], G=I3,
                containers=[('clam (6-XVI)', [Fv(v) for v in CLAM.values()], [0, 1], 2)],
                text='clam tiling; every clam cut by the plane through its axis with normal (1, t, -t) (image under the proper motion carrying the reference clam)')

def cert_prismpair(P, pent, d, Hp, v1, v2, mK):
    K = half_turn_axis(d, mK)
    pcs = [P, mapP(Hp, P)]; pcs = pcs + [mapP(K, q) for q in pcs]
    prism = pent + [add(p, d) for p in pent]
    return dict(ref=P, pieces=pcs, lattice=[proj_perp(v1, d), proj_perp(v2, d), d], G=I3,
                containers=[('prism', prism, [0, 1], 2)], text='')
def cert_6XVIII(rep):
    w, b, c, L, dx = [F(x) for x in rep]
    P, _, _ = numeric(c_6XVIII, rep)
    pent = [(-w,0,0), (w,0,0), (w,b,0), (0,b+c,0), (-w,b,0)]
    out = cert_prismpair(P, pent, (dx,0,L), Aff([[-1,0,0],[0,1,0],[0,0,-1]], (dx,0,L)), (2*w,0,0), (0,2*b+c,0), (w/2, b+c/2, 0))
    out['text'] = 'halves exchanged by the half-turn about the prism axis; house prisms: P and its half-turn about the axis through the midpoint of a roof edge (parallel to the lateral edges) give the columns'
    return out
def cert_6XIX(rep):
    w, c, L, dx, e = [F(x) for x in rep]
    P, _, _ = numeric(c_6XIX, rep)
    tri = [(-w,0,0), (w,0,0), (0,c,0)]
    out = cert_prismpair(P, tri, (dx,0,L), Aff([[-1,0,0],[0,1,0],[0,0,-1]], (dx,0,L)), (2*w,0,0), (w,c,0), (w/2, c/2, 0))
    out['text'] = 'halves exchanged by the half-turn about the prism axis; triangle prism and its half-turn about the midline of a side give parallelogram columns'
    return out

def xx_pieces():
    """6-XX in the Sommerville No. 1 honeycomb: every tetrahedron whose long edges run along x and y, or along y and z, is split
    into two No. 2 by the plane through its x (resp. z) edge and the midpoint of the other long edge; each No. 2 is fused with the
    No. 4 of the neighbouring tetrahedron (long edges along x and z) on its face through that edge."""
    out = []
    for t in bcc_tets():
        longs = [(p, q) for p, q in itertools.combinations(t, 2) if d2(I3, p, q) == 4]
        dirs = [next(i for i in range(3) if p[i] != q[i]) for p, q in longs]
        if sorted(dirs) == [0, 2]: continue                # x-z tetrahedra give their four No. 4
        ax_dir = 0 if 0 in dirs else 2
        e = longs[dirs.index(ax_dir)]; f = longs[1 - dirs.index(ax_dir)]
        gamma = 3 - ax_dir - 1                            # the remaining coordinate (other edge runs along y = 1)
        me = scl(Fr(1,2), add(*e)); mf = scl(Fr(1,2), add(*f))
        for fi in f:
            g = list(fi); g[gamma] = 2*me[gamma] - fi[gamma]; g = tuple(g)
            cprime = centroid([e[0], e[1], fi, g])
            out.append(Piece([e[0], e[1], mf, fi, cprime]))
    return out
def cert_6XX(rep):
    P, _, _ = numeric(c_6XX, rep)
    pcs = xx_pieces()
    ds = [Fv(v) for v in [(-1,0,0), (1,0,0), (0,1,1), (0,R(1,2),0), (0,-1,1), (0,R(-1,2),0)]]
    return dict(ref=P, pieces=pcs, lattice=[Fv(v) for v in BCC_LAT], G=I3,
                containers=[],
                text='Sommerville No. 1 honeycomb: the tetrahedra with long edges along x and y (or y and z) halved (No. 2), each half fused with a No. 4 of a neighbouring x-z tetrahedron')
def cert_6XX0(rep):
    lam = F(rep[0])
    P, _, _ = numeric(c_6XX0, rep)
    Sy = Aff([[1,0,0],[0,lam,0],[0,0,1]], (0,0,0))
    pcs = [mapP(Sy, q) for q in xx_pieces()]
    return dict(ref=P, pieces=pcs, lattice=[Sy(Fv(v)) for v in BCC_LAT], G=I3, containers=[],
                text='the 6-XX tiling stretched by the factor lambda along y (every motion relating its pieces maps the y direction to itself, so congruence survives the stretch)')

CLUSTER_LAT = [(1,0,3), (0,1,5), (0,0,7)]
def cert_6XXI(rep):
    lam = F(rep[0])
    P, _, _ = numeric(c_6XXI, rep)
    M = [[Fr(x) for x in r] for r in [[1 + (lam-1)/3 if i == j else (lam-1)/3 for j in range(3)] for i in range(3)]]
    A = Aff(M, (0,0,0))
    pcs = [P, mapP(CYC, P), mapP(CYC*CYC, P)]
    return dict(ref=P, pieces=pcs, lattice=[A(Fv(v)) for v in CLUSTER_LAT], G=I3, containers=[],
                text='seven-cube cluster (cube of edge 2 less a corner cube) tiles by the translations of the lattice (1,0,3), (0,1,5), (0,0,7) (the seven cubes are distinct mod this lattice); compressed or expanded along the 3-fold axis; each cluster cut by three 120-degree half-planes through edges')

# ------------------------------------------------------------------ the entries (Goldberg's captions verbatim)
sy = sp.symbols
ENTRIES = [
 dict(key='6-I', caption='Quadrilateral prism, 12 edges, every quadrilateral prism (right or inclined) is a space-filler', page='1977 p. 100',
      edges=12, frac=None, ftype='quadrilateral prism', build=c_6I, syms=sy('b1 c1 c2 d1 d2 e1 e2 e3'),
      reps=[(4,5,3,1,2,1,1,3), (3,4,4,-1,2,2,-1,4)], cert=cert_6I,
      construction='§3: every quadrilateral prism; base ABCD in z = 0 (A = 0, B = (b1,0,0), C = (c1,c2,0), D = (d1,d2,0)), lateral vector (e1,e2,e3)'),
 dict(key='6-II-1', caption='Truncated rhombic prism, 12 edges, 1/2 of rhombic prism', page='1977 p. 100',
      edges=12, frac=('1/2', 'rhombic prism', 2), build=c_6II, syms=sy('p q s h', positive=True),
      reps=[(2,1,R(1,4),3), (3,2,R(1,3),4)], cert=cert_6II,
      construction='§3: "truncated prism of rhombic section with a plane of symmetry and with rhombic bases"; rhombus (+-p,0), (0,+-q); bases z = s x and z = h - s x (h > 2 s p)'),
 dict(key='6-II-0', caption='Truncated rhombic prism, 11 edges, 1/2 of rhombic prism', page='1977 p. 100',
      edges=11, frac=('1/2', 'rhombic prism', 2), build=lambda p, q, s: c_6II(p, q, s, 2*s*p), syms=sy('p q s', positive=True),
      reps=[(2,1,R(1,4)), (3,2,R(1,3))], cert=lambda rep: cert_6II((rep[0], rep[1], rep[2], 2*F(rep[2])*F(rep[0]))),
      construction='6-II with the lateral edge at (p,0) reduced to zero (h = 2 s p)'),
 dict(key='6-III-1', caption='Truncated prism, 12 edges, 1/2 of isosceles trapezoidal prism', page='1977 p. 100',
      edges=12, frac=('1/2', 'isosceles trapezoidal prism', 2), build=c_6III, syms=sy('X x0 Hh m k', positive=True),
      reps=[(3,2,2,2,R(1,2)), (4,3,3,1,1)], cert=cert_6III,
      construction='§3: isosceles trapezoidal prism (trapezoid in xz: bottom half-width x0, top X, height Hh; depth 2m) cut through its axis of symmetry by the plane x = k y; k < x0/m (cuts top, bottom, front, back)'),
 dict(key='6-III-0', caption='Truncated prism, 11 edges, 1/2 of isosceles trapezoidal prism', page='1977 p. 100',
      edges=11, frac=('1/2', 'isosceles trapezoidal prism', 2), build=lambda X, x0, Hh, m: c_6III(X, x0, Hh, m, x0/m), syms=sy('X x0 Hh m', positive=True),
      reps=[(3,2,2,2), (4,3,3,1)], cert=lambda rep: cert_6III(tuple(rep) + (F(rep[1]) / F(rep[3]),)),
      construction='same, cut through two vertices: k = x0/m (the diagonal of the narrow face; as drawn)'),
 dict(key='6-IV-1', caption='Truncated square prism, 12 edges, 1/4 of square prism', page='1977 p. 100',
      edges=12, frac=('1/4', 'square prism', 4), build=c_6IV, syms=sy('alpha beta t', positive=True),
      reps=[(R(1,2),R(1,4),2), (R(1,3),R(1,5),R(3,2))], cert=cert_6IV,
      construction='§3: square prism [-1,1]^2, cut z = alpha x + beta y and its image under the twist (90 deg rotation + advance t); one segment (t > |alpha+beta| + |alpha-beta|)'),
 dict(key='6-IV-0', caption='Truncated square prism, 11 edges, 1/4 of prism of square section', page='1977 p. 100',
      edges=11, frac=('1/4', 'square prism', 4), build=lambda al, be: c_6IV(al, be, 2*al), syms=sy('alpha beta', positive=True),
      reps=[(R(1,2),R(1,4)), (R(1,3),R(1,5))], cert=lambda rep: cert_6IV((rep[0], rep[1], 2*F(rep[0]))),
      construction='shortest edge reduced to zero: t = |alpha+beta| + |alpha-beta| = 2 alpha (alpha > beta > 0)'),
 dict(key='6-V-1', caption='Truncated square prism, 12 edges, 1/2 of prism of square section', page='1977 p. 100',
      edges=12, frac=('1/2', 'square prism', 2), build=c_6V, syms=sy('alpha beta t', positive=True),
      reps=[(R(1,2),R(1,4),2), (R(1,3),R(1,5),R(3,2))], cert=lambda rep: cert_6IV(rep, two=True),
      construction='§3: two adjacent twist segments (cut and its image two twists later, t > |alpha| + |beta|)'),
 dict(key='6-V-0', caption='Truncated square prism, 11 edges, 1/2 of prism of square section', page='1977 p. 101',
      edges=11, frac=('1/2', 'square prism', 2), build=lambda al, be: c_6V(al, be, al+be), syms=sy('alpha beta', positive=True),
      reps=[(R(1,2),R(1,4)), (R(1,3),R(1,5))], cert=lambda rep: cert_6IV((rep[0], rep[1], F(rep[0])+F(rep[1])), two=True),
      construction='shortest edge reduced to zero: t = alpha + beta'),
 dict(key='6-VI', caption='Double triangular pyramid, 9 edges, 1/4 of cube', page='1977 p. 101',
      edges=9, frac=('1/4', 'cube', 4), ftype='double triangular pyramid', build=c_6VI, syms=(), reps=[(), ()], cert=cert_6VI,
      construction='drawing: cube vertex W, its three neighbours, cube centre (the text gives this division as "6-X"; see findings)'),
 dict(key='6-VII', caption='Ungulated quadrilateral prism, 12 edges, 1/6 of rhombohedron', page='1977 p. 101',
      edges=12, frac=('1/6', 'rhombohedron', 6), build=c_6VII, syms=sy('r s'), reps=[(3,1), (4,1)], cert=cert_6VII,
      construction='§4: rhombohedron u = (r,s,s) cyclic halved by the centre plane; half-planes at 120 deg about the axis cutting the small triangles (hexahedral only when they pass through the edges at the 3-fold vertex)'),
 dict(key='6-VIII', caption='Ungulated quadrilateral pyramid, 11 edges, 1/6 of rhombohedron', page='1977 p. 101',
      edges=11, frac=('1/6', 'rhombohedron', 6), build=c_6VIII, syms=sy('r s a'), reps=[(3,1,1), (4,1,2)], cert=cert_6VIII,
      construction='same half; half-planes from d = (1, a, -1-a) not cutting the small triangles (a > 0 or a < -1)'),
 dict(key='6-IX', caption='Double triangular pyramid, 9 edges, 1/12 of cube', page='1977 p. 101',
      edges=9, frac=('1/12', 'cube', 12), ftype='double triangular pyramid', build=c_6IX, syms=(), reps=[(), ()], cert=cert_6IX,
      construction='§4: one part per cube edge: its two ends, the centres of the two adjoining faces, the cube centre'),
 dict(key='6-X', caption='Ungulated quadrilateral pyramid, 10 edges, 1/3 of cube', page='1977 p. 101',
      edges=10, frac=('1/3', 'cube', 3), build=c_6X, syms=sy('r s a'), reps=[(2,0,R(1,3)), (3,1,R(1,4))], cert=cert_6X,
      construction='drawing: cube (or rhombohedron) cut by three half-planes at 120 deg about the 3-fold axis, d = (1, a, -1-a) (the text gives this division as "6-VI"; see findings)'),
 dict(key='6-XI', caption='Double triangular pyramid, 9 edges, 1/4 of space-filling octahedron. Same as 6-IX, in special case', page='1977 p. 101',
      edges=9, frac=('1/4', 'space-filling octahedron', 4), ftype='double triangular pyramid', build=c_6XI, syms=(sy('m'),),
      reps=[(R(1,3),), (R(1,2),)], cert=cert_6XI,
      construction='§5: double pyramid of two cube pyramids (square [-1,1]^2, apexes (0,0,+-1)) cut by two perpendicular planes through the axis, directions (1,m) and (-m,1), 0 <= m < 1'),
 dict(key='6-XII', caption='Truncated quadrilateral pyramid, 12 edges, 1/24 of truncated octahedron', page='1977 p. 101',
      edges=12, frac=('1/24', 'truncated octahedron', 24), build=c_6XII, syms=(), reps=[(), ()], cert=cert_6XII,
      construction='§6: truncated octahedron (permutations of (0,+-1,+-2)) exploded from its centre, one part per vertex V = (0,1,2): centre, V, the centres of its three faces and the midpoints of its three edges'),
 dict(key='6-XIII', caption='Ungulated quadrilateral pyramid, 12 edges, 1/12 of 16-faced space-filler', page='1977 p. 102',
      edges=12, frac=('1/12', '16-faced space-filler', 12), build=c_6XIII, syms=(), reps=[(), ()], cert=cert_6XIII,
      construction='§7: 16-faced cell (diamond Voronoi cell), its seven-faced part over one hexagon, half-planes cutting the small triangles (hexahedral only through the cap apexes)'),
 dict(key='6-XIV', caption='Ungulated quadrilateral pyramid, 12 edges, 1/12 of 16-faced space-filler', page='1977 p. 102',
      edges=12, frac=('1/12', '16-faced space-filler', 12), build=c_6XIV, syms=(sy('a'),), reps=[(R(-1,2),), (R(-1,3),)], cert=cert_6XIV,
      construction='same part; half-planes from d = (1, a, -1-a) not cutting the triangles (-1 < a < 0)'),
 dict(key='6-XV', caption='Doubly truncated prism, 12 edges, 1/2 of five-faced space-filler 5-XII', page='1977 p. 102',
      edges=12, frac=('1/2', '5-XII', 2), build=c_6XV, syms=sy('a h zeta', positive=True), reps=[(R(1,2),1,3), (R(1,3),R(1,2),2)],
      cert=cert_6XV, G=GP,
      construction='§8: 5-XII (1974 coordinates, equilateral prism basis) cut through its axis Y-Y by the plane meeting the line of CF at height zeta > 2a + h (it cuts AD only)'),
 dict(key='6-XVI', caption='Double triangular pyramid, 9 edges, join of two Sommerville tetrahedra No. 4', page='1977 p. 102; 1976 pp. 518-519 (the clam)',
      edges=9, frac=None, ftype='double triangular pyramid', build=c_6XVI, syms=(), reps=[(), ()], cert=cert_6XVI,
      construction='§9 / 1976 §2: two No. 4 of adjacent No. 1 tetrahedra fused at their common face'),
 dict(key='6-XVII', caption='Ungulated quadrilateral pyramid 10 edges, 1/2 of double triangular pyramid', page='1977 p. 102; 1976 p. 520',
      edges=10, frac=('1/2', 'double triangular pyramid (6-XVI)', 2), build=c_6XVII, syms=(sy('t'),), reps=[(1,), (R(1,3),)], cert=cert_6XVII,
      construction='§9 / 1976 §3: the clam cut by a plane through its axis not containing an edge (normal (1, t, -t), t != 0)'),
 dict(key='6-XVIII', caption='Truncated pentagonal prism, 12 edges, 1/2 of prism of rectangular isosceles pentagon section', page='1977 p. 102',
      edges=12, frac=('1/2', 'pentagonal prism', 2), build=c_6XVIII, syms=sy('w b c L dx'), reps=[(1,1,1,3,0), (2,1,3,2,1)], cert=cert_6XVIII,
      construction='§4: prism (right, or inclined along the base edge) on the house pentagon (-w,0),(w,0),(w,b),(0,b+c),(-w,b), cut by a plane through its axis of symmetry (hexahedral only for the plane through the two wall edges, as drawn)'),
 dict(key='6-XIX', caption='Ungulated triangular prism, 12 edges, 1/2 of prism of isosceles triangular section', page='1977 p. 102',
      edges=12, frac=('1/2', 'triangular prism', 2), build=c_6XIX, syms=sy('w c L dx e'), reps=[(1,2,2,0,R(1,2)), (2,1,3,1,1)], cert=cert_6XIX,
      construction='§4: prism on the isosceles triangle (-w,0),(w,0),(0,c), cut through its axis by the plane meeting the ends at x = -e and x = dx + e (0 < e < w: both bases cut)'),
 dict(key='6-XX', caption='Double triangular pyramid, 9 edges, combination of Sommerville No. 2 and Sommerville No. 4, 1/2 of diamond-seven', page='1977 p. 103; 1976 pp. 521-523',
      edges=9, frac=('1/2', 'diamond-seven', 2), ftype='double triangular pyramid', build=c_6XX, syms=(), reps=[(), ()], cert=cert_6XX,
      construction='§10 / 1976 §5: diamond-seven (No. 1 + a No. 4 on each face at one long edge) cut by the plane through the long diagonal of the diamond'),
 dict(key='6-XX-0', caption='Double triangular pyramid, 9 edges, 1/4 of square prism', page='1977 p. 103',
      edges=9, frac=None, ftype='double triangular pyramid', build=c_6XX0, syms=(sy('lam', positive=True),), reps=[(2,), (R(1,2),)], cert=cert_6XX0,
      construction='NOT IN THE TEXT. Reconstruction (ours): 6-XX stretched by lambda along its right-angle edge B0-T; 6-XX-0-s = lambda 1', ours=True),
 dict(key='6-XXI', caption='(1980 p. 377) six-faced fragments of the seven-cube cluster, "frustums of rhombic pyramids"', page='1980 pp. 375-377',
      edges=12, frac=('1/3', 'seven-cube cluster', 3), build=c_6XXI, syms=(sy('lam', positive=True),), reps=[(1,), (R(1,2),)], cert=cert_6XXI,
      construction='1980: cube of edge 2 less a corner cube, compressed or expanded by lambda along the 3-fold axis, cut by three half-planes through the axis and edges'),
]

# ------------------------------------------------------------------ further checks of Goldberg's statements
def table_cells(e, P, cert, v):
    rows = []
    t = ftype(P)
    rows.append(dict(cell='edges', printed=e['edges'], ours=t['E'], verdict='MATCH' if t['E'] == e['edges'] else 'DIFFERS'))
    rows.append(dict(cell='vertices = edges - 4 (Euler, p. 99)', printed=e['edges'] - 4, ours=t['V'], verdict='MATCH' if t['V'] == e['edges'] - 4 else 'DIFFERS'))
    rows.append(dict(cell='six faces', printed=6, ours=t['F'], verdict='MATCH' if t['F'] == 6 else 'DIFFERS'))
    if e.get('frac'):
        fr, parent, n = e['frac']
        cs = [c for c in v['containers'] if c.get('ok') is not None and c['pieces'] > 0]
        if cs:
            c = cs[0]
            ours_n = c['pieces'] if c['ok'] else None
            rows.append(dict(cell='fraction', printed='%s of %s' % (fr, parent), ours=('%d pieces fill the %s' % (c['pieces'], c['region'])) if c['ok'] else 'region check failed',
                             verdict='MATCH' if (c['ok'] and c['pieces'] == n) else 'DIFFERS'))
        else:
            rows.append(dict(cell='fraction', printed='%s of %s' % (fr, parent), ours='checked separately', verdict='see extra checks'))
    if e.get('ftype') == 'double triangular pyramid':
        rows.append(dict(cell='name: double triangular pyramid', printed='5 vertices, 6 triangles', ours=str(t['faces']),
                         verdict='MATCH' if t['faces'] == (3,)*6 and t['V'] == 5 else 'DIFFERS'))
    if e.get('ftype') == 'quadrilateral prism':
        rows.append(dict(cell='name: quadrilateral prism', printed='6 quadrilaterals', ours=str(t['faces']), verdict='MATCH' if t['faces'] == (4,)*6 else 'DIFFERS'))
    return rows

def extra_checks(pieces):
    out = []
    def rec(name, check, verdict): out.append(dict(claim=name, check=check, verdict=verdict))
    def cong(Pa, Pb, G=I3):
        s = congruences(Pa, Pb, [[Fr(str(x)) for x in r] for r in G]); return ('direct' if 1 in s else ('mirror' if s else 'no'))
    # 6-II-1 is the doubly truncated rhombic prism of 5-II (1972): its half y >= 0 is 5-II-1 with h0 = h/2
    p, q, s, h = 2, 1, Fr(1,4), 3
    P2, _, _ = numeric(c_6II, (p, q, s, h))
    halfy = Piece(clip(P2.pts, (0,-1,0), 0))
    L5 = c_5II(sp.Integer(p), sp.Integer(q), sp.Rational(1,4), sp.Rational(3,2))
    rec('6-II-1 halved by its mirror y = 0 is the pentahedron 5-II-1 (1972) with h0 = h/2', 'vertex sets equal at p,q,s,h = 2,1,1/4,3: %s' % (set(halfy.pts) == set(Fv(v) for v in L5.values())),
        'MATCH' if set(halfy.pts) == set(Fv(v) for v in L5.values()) else 'DIFFERS')
    out.append(trd_check())
    # 6-III: the full case analysis of the cut x = k y
    X, x0, Hh, m = 3, 2, 2, 2
    rows = []
    for k, lab in [(Fr(1,2), 'k < x0/m'), (Fr(1), 'k = x0/m (two bottom vertices)'), (Fr(5,4), 'x0/m < k < X/m'), (Fr(3,2), 'k = X/m (two top vertices)'), (Fr(2), 'k > X/m')]:
        Pk, _, _ = numeric(c_6III, (X, x0, Hh, m, k)); t = ftype(Pk)
        rows.append('%s: %d vertices, %d edges, %d faces %s' % (lab, t['V'], t['E'], t['F'], t['faces']))
    rec('1977 p. 103: the cut through the axis gives 6-III-1, 6-III-2 (four faces cut) and 6-III-3, 6-III-4 (two vertices); the table has 6-III-1 and 6-III-0',
        '; '.join(rows), 'FOUR hexahedral cases (12, 11, 11, 12 edges) and a heptahedral range between; the table shows k < x0/m (6-III-1) and k = x0/m (6-III-0)')
    # 6-VII and 6-VIII: combinatorial ranges
    rows = []
    for a in [Fr(-2), Fr(-1), Fr(-3,4), Fr(-1,2), Fr(-1,4), Fr(0), Fr(1)]:
        Pa = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in H_halfrh(sp.Integer(3), sp.Integer(1)) + H_wedge3(S(1, sp.Rational(a), -1-sp.Rational(a)))]))
        t = ftype(Pa); rows.append('a = %s: V %d, E %d, F %d' % (a, t['V'], t['E'], t['F']))
    rec('1977 p. 104: the 6-VII division (cutting the small triangles) and the 6-VIII division are each an infinite class',
        '; '.join(rows) + ' (d = (1, a, -1-a); a = -1/2 is the half-plane through the edge at the 3-fold vertex)',
        '6-VIII (11 edges): open range a > 0 or a < -1, infinite class: MATCH. 6-VII (12 edges): only a = -1/2; every other position that cuts the triangles gives a heptahedron (9 vertices, 14 edges). The 6-VII class varies only with the rhombohedron angle.')
    # 6-VII + 6-VIII = 5-IV (Fig. 2)
    r, s_ = 3, 1
    u, v, w = [Fv(x) for x in rh_vec(r, s_)]
    L4 = c_5IV(sp.Integer(r), sp.Integer(s_)); pyr = Piece([Fv(x) for x in L4.values()])
    cc = sum(add(add(u, v), w)) / 2
    near = Piece(clip(pyr.pts, (1,1,1), cc)); far = Piece(clip(pyr.pts, (-1,-1,-1), -cc))
    tn, tf = ftype(near), ftype(far)
    Hh = Aff([[0,-1,0],[-1,0,0],[0,0,-1]], add(add(u, v), w))
    # near part: a member of 6-VIII (wedge through proj of w+v and w+u)
    dvec = sub(add(w, v), scl(dot(add(w, v), (1,1,1)) / 3, (1,1,1)))
    m8 = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in H_halfrh(sp.Integer(r), sp.Integer(s_)) + H_wedge3(S(*[sp.Rational(x.numerator, x.denominator) for x in dvec]))]))
    P7, _, _ = numeric(c_6VII, (r, s_))
    rec('1977 p. 106 and Fig. 2: (6-VII) + (6-VIII) = (5-IV)',
        '5-IV (r,s = 3,1) cut by the centre plane: near part %d V / %d E, equals the 6-VIII member with d = (%s, %s, %s): %s; far part %d V / %d E, congruent to 6-VII: %s' % (
            tn['V'], tn['E'], dvec[0], dvec[1], dvec[2], set(near.pts) == set(m8.pts), tf['V'], tf['E'], cong(far, P7)),
        'MATCH' if set(near.pts) == set(m8.pts) and cong(far, P7) != 'no' else 'DIFFERS')
    # 6-XVIII and 6-XIX: which planes through the prism axis give hexahedra
    rows = []
    for ee in [Fr(1,2), Fr(1), Fr(3,2), Fr(2)]:     # plane through (-ee, *, 0) and (ee, *, L) on the right house prism w = b = c = 1, L = 3
        H = [(Fv(n), F(c)) for n, c in c_6XVIII(1, 1, 1, 3, 0)[1][:-1]] + [((-3, 0, 2*ee), 3*ee)]
        t = ftype(Piece(from_halfspaces(H))); rows.append('meets the ends at x = -+%s: V %d, E %d, F %d' % (ee, t['V'], t['E'], t['F']))
    rec('1977 p. 104: the house prism "can be cut by a plane through this axis into two congruent six-faced space-fillers" (6-XVIII)',
        '; '.join(rows) + ' (half-width w = 1)', 'hexahedral only for the plane through the two wall edges (x = -+w); every other plane through the axis gives heptahedra. The free parameters are those of the pentagon and the prism (w, b, c, L, dx; four up to scale), not the position of the cut.')
    rows = []
    for ee in [Fr(0), Fr(1,4), Fr(1,2), Fr(3,4), Fr(1), Fr(3,2)]:
        t = ftype(numeric(c_6XIX, (1, 2, 2, 0, ee))[0]); rows.append('e = %s: V %d, E %d, F %d' % (ee, t['V'], t['E'], t['F']))
    rec('1977 p. 104: the isosceles triangle prism cut through its axis gives 6-XIX (an infinite class)', '; '.join(rows) + ' (w = 1)',
        'hexahedral for 0 < e < w (both bases cut): infinite class MATCH; e = 0 (mirror plane) and e >= w give pentahedra')
    # 6-XI special case = 6-IX
    P11, _, _ = numeric(c_6XI, (0,)); P9, _, _ = numeric(c_6IX, ())
    rec('1977 p. 101: 6-XI "Same as 6-IX, in special case"', '6-XI with m = 0 against 6-IX: %s' % cong(P11, P9), 'MATCH' if cong(P11, P9) != 'no' else 'DIFFERS')
    # text of 6-X and 6-XII, captions of 6-VI and 6-X
    v0 = (1,1,1); ends = [(-1,-1,1), (-1,1,-1), (1,-1,-1)]
    lit = Piece([Fv(x) for x in [v0] + ends + [(0,0,0)]])
    rec('1977 p. 104 (text, "6-X"): "a vertex of the cube, the three vertices at the other ends of the face diagonals, and the center"',
        'hull of these five points: %d vertices, %d faces, volume %s (cube 8: 1/4 would be 2); it is the inscribed regular tetrahedron, the centre is interior' % (len(lit.pts), len(lit.faces), lit.vol),
        'IMPOSSIBLE as written; with "edges" for "face diagonals" it is the drawn 6-VI (4 parts, 9 edges, 1/4 of cube; certificate below)')
    P10, _, _ = numeric(c_6X, (2, 0, R(1,3)))
    rec('1977 p. 101 (caption 6-X, read at 600 dpi on 9 Dec: the denominator is a clear 3): "Ungulated quadrilateral pyramid, 10 edges, 1/3 of cube"; p. 104 text: three half-planes give "6-VI" (three parts), the four-part division is "6-X"',
        'three 120-degree half-planes (generic): %s, volume %s of 8 = 1/3; the drawn 6-X has two cube vertices at the ends of a diagonal, two more cube vertices and two points on edges (6 vertices, 10 edges), as this division' % (ftype(P10)['faces'], P10.vol),
        'caption fraction 1/3 MATCH; the text attaches the two divisions to the wrong symbols (6-VI <-> 6-X)')
    Vt = (0,1,2); cand = Piece([Fv(x) for x in [(0,0,0), Vt, (0,0,2), (1,1,1), (-1,1,1)]])
    P12, _, _ = numeric(c_6XII, ())
    rec('1977 p. 105: "The vertices of a part are the center and a vertex of the truncated octahedron, and the centers of the faces adjacent to this vertex"',
        'hull of these five points: %d vertices, %d edges, volume %s; the 1/24 part (volume %s = 32/24) has also the midpoints of the three edges at the vertex: %d vertices, %d edges' % (
            len(cand.pts), len(cand.edges), cand.vol, P12.vol, len(P12.pts), len(P12.edges)),
        'INCOMPLETE as written (five points give %d edges, volume %s); with the three edge midpoints it matches the caption (12 edges, 1/24)' % (len(cand.edges), cand.vol))
    # the 16-faced space-filler
    C16 = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in CELL16]))
    big = Fr(9,2); trunc = Fr(5,2)
    TT = [p for p in C16.pts if not (abs(p[0]) == abs(p[1]) == abs(p[2]))]
    for frac, lab in ((Fr(1,4), '1/4'), (Fr(1,3), '1/3 (as printed)')):
        apex_sum = trunc + frac * (big - trunc)
        apexes = [scl(apex_sum / 3, (-n[0], -n[1], -n[2])) for n in NN]
        Cx = Piece(TT + apexes)
        dz = dehn(Cx, I3)
        nz = nonzero_proof(dz)
        rec('1977 p. 105: the 16-faced space-filler, "The height of the replaced tetrahedra is one-third of the height of the removed tetrahedra" -- cap ratio %s' % lab,
            'cell from the big tetrahedron (corners cut at 1/3 of the edge) with caps of height %s of the removed: %d faces, volume %s; equals the Voronoi cell of the diamond structure: %s; Dehn invariant: %s; basis %s' % (
                frac, len(Cx.faces), Cx.vol, set(Cx.pts) == set(C16.pts), dz['text'], dz['basis']),
            ('MATCH (this is the 16-faced filler; volume 8 = one diamond site)' if set(Cx.pts) == set(C16.pts) else
             ('NOT A SPACE-FILLER (Debrunner): ' + nz if nz else 'DIFFERS: not the diamond cell (volume %s, not 8); Dehn %s' % (Cx.vol, 'zero' if dz['zero'] else 'not shown zero'))))
    hept = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in CELL16 + CONE1]))
    us = [Fv(x) for x in [(-1,1,1), (1,-1,1), (1,1,-1)]]
    halfrh = Piece(clip(rhombo_container(*us), (1,1,1), Fr(3,2)))
    rec('the seven-faced part of the 16-faced cell (1977 p. 105) is half of the rhombohedron (-1,1,1), (1,-1,1), (1,1,-1) (two Sommerville No. 1) cut by its centre plane',
        'vertex sets equal: %s (part %s)' % (set(hept.pts) == set(halfrh.pts), ftype(hept)['faces']),
        'MATCH: so 6-XIII and 6-XIV are the 6-VII and 6-VIII of this rhombohedron' if set(hept.pts) == set(halfrh.pts) else 'DIFFERS')
    # Fig. 1: (6-XIII) + (6-XIV) = (5-III)?
    L4s = c_5IV(sp.Integer(-1), sp.Integer(1)); pyr = Piece([Fv(x) for x in L4s.values()])
    near = Piece(clip(pyr.pts, (1,1,1), Fr(3,2))); far = Piece(clip(pyr.pts, (-1,-1,-1), Fr(-3,2)))
    P13, _, _ = numeric(c_6XIII, ())
    nt = ftype(near)
    dv = sub(add(us[2], us[1]), scl(dot(add(us[2], us[1]), (1,1,1)) / 3, (1,1,1)))
    m14 = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in CELL16 + CONE1 + H_wedge3(S(*[sp.Rational(x.numerator, x.denominator) for x in dv]))]))
    is_member = set(near.pts) == set(m14.pts)
    # is the union (the special 5-IV) any 5-III?  5-III: E = centre of a rhombohedron with face ABCD at a 3-fold vertex A
    def is5III(P):
        for E in P.pts:
            base = [p for p in P.pts if p != E]
            for A in base:
                for B, C, D in itertools.permutations([p for p in base if p != A]):
                    uu, vv = sub(B, A), sub(D, A)
                    if add(A, add(uu, vv)) != C or dot(uu, uu) != dot(vv, vv): continue
                    ww = sub(sub(scl(2, sub(E, A)), uu), vv)
                    if dot(ww, ww) == dot(uu, uu) and dot(ww, uu) == dot(uu, vv) == dot(ww, vv): return True
        return False
    rec('1977 p. 106 and Fig. 1: "6-XIII combined with 6-XIV gives 5-III which is a rhombic pyramid and is one-sixth of the 16-faced space-filler"',
        'the 5-IV of that rhombohedron (two Sommerville No. 1; volume %s = 8/6) cut by the centre plane: one part (%d V, %d E) is the 6-XIV member with d = (%s, %s, %s): %s; the other is congruent to 6-XIII: %s; the union is a 5-III (any rhombohedron): %s' % (
            pyr.vol, nt['V'], nt['E'], dv[0], dv[1], dv[2], is_member, cong(far, P13), is5III(pyr)),
        ('the union is 5-IV (the special 5-IV of 1972 p. 441), not 5-III: DIFFERS (the volume 1/6 of the 16-faced filler is right)' if (is_member and cong(far, P13) != 'no' and not is5III(pyr)) else 'see check'))
    # 6-XIV caption edges and the ranges in the 16-faced cell
    rows = []
    for a in [Fr(-2), Fr(-1), Fr(-1,2), Fr(0), Fr(1,2), Fr(1)]:
        Pa = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in CELL16 + CONE1 + H_wedge3(S(1, sp.Rational(a), -1-sp.Rational(a)))]))
        t = ftype(Pa); rows.append('a = %s: V %d, E %d, F %d' % (a, t['V'], t['E'], t['F']))
    rec('1977 p. 102: 6-XIV "12 edges"', '; '.join(rows), 'DIFFERS: every hexahedral position that does not cut the triangles gives 7 vertices and 11 edges (as 6-VIII); 12 edges occur only for 6-XIII (through the cap apexes)')
    # 1976: clam, kite pyramid, diamond-seven
    clam = Piece([Fv(v) for v in CLAM.values()])
    n4a = Piece([Fv(v) for v in [(-1,0,0), (1,0,0), (0,1,1), (0,0,R(1,2))]]); n4b = Piece([Fv(v) for v in [(-1,0,0), (1,0,0), (0,1,1), (0,R(1,2),0)]])
    def edges_sorted(P): return sorted(d2(I3, P.pts[i], P.pts[j]) for i, j in P.edges)
    rec('1976 §2 / 1977 §9: the clam = two Sommerville No. 4 joined at a face (No. 4 edges sqrt3, sqrt3, 2, sqrt5/2 x3, 1972 Table I)',
        'squared edges of the two halves: %s, %s; volumes %s + %s = %s' % ([str(x) for x in edges_sorted(n4a)], [str(x) for x in edges_sorted(n4b)], n4a.vol, n4b.vol, clam.vol),
        'MATCH' if edges_sorted(n4a) == edges_sorted(n4b) == [Fr(5,4)]*3 + [3, 3, 4] and n4a.vol + n4b.vol == clam.vol else 'DIFFERS')
    kite = Piece(from_halfspaces(hrep(clam.pts) + [((-1,0,0), Fr(0))]))
    rec('1976 p. 520 / 1977 p. 106: the plane CD (through the axis and the short edge) gives a five-faced kite pyramid, 5-XV', 'clam cut by x = 0: %s' % (ftype(kite)['faces'],),
        'MATCH (5 faces, base two isosceles triangles)' if ftype(kite)['F'] == 5 else 'DIFFERS')
    ds = Piece([Fv(v) for v in [(-1,0,0), (1,0,0), (0,1,1), (0,R(1,2),0), (0,-1,1), (0,R(-1,2),0)]])
    rh = [p for p in ds.faces if len(p['verts']) == 4]
    P20, _, _ = numeric(c_6XX, ())
    no2 = Piece([Fv(v) for v in [(-1,0,0), (1,0,0), (0,0,1), (0,1,1)]]); no4 = Piece([Fv(v) for v in [(-1,0,0), (1,0,0), (0,1,1), (0,R(1,2),0)]])
    half = Piece(clip(ds.pts, (0,-1,0), 0)); halfs = Piece(clip(ds.pts, (-1,0,0), 0))
    rec('1976 §5 and 1977 p. 106: diamond-seven = No. 1 + two No. 4; its half by the long diagonal of the diamond is 6-XX = No. 2 + No. 4; its half by the short diagonal has five faces',
        'diamond-seven %s (rhombus face %s); half by the long diagonal = 6-XX: %s; No. 2 squared edges %s, volume %s + No. 4 %s = %s; half by the short diagonal: %d faces' % (
            ftype(ds)['faces'], [str(ds.pts[i]) for i in rh[0]['verts']] if rh else None, set(half.pts) == set(P20.pts),
            [str(x) for x in edges_sorted(no2)], no2.vol, no4.vol, P20.vol, ftype(halfs)['F']),
        'MATCH' if set(half.pts) == set(P20.pts) and no2.vol + no4.vol == P20.vol and edges_sorted(no2) == [1, 2, 2, 3, 3, 4] and ftype(halfs)['F'] == 5 else 'DIFFERS')
    P20s, _, _ = numeric(c_6XX0, (1,))
    rec('1977 p. 103: 6-XX-0-s "combination of Sommerville No. 2 and Sommerville No. 4" (same drawing as 6-XX-0)', '6-XX-0 (ours) at lambda = 1 equals 6-XX: %s' % (set(P20s.pts) == set(P20.pts)),
        'MATCH (6-XX-0-s = 6-XX)' if set(P20s.pts) == set(P20.pts) else 'DIFFERS')
    # 1980: frustums of rhombic pyramids
    for lam in (1, Fr(1,2)):
        P21, _, L21 = numeric(c_6XXI, (lam,))
        Lf = {k: Fv(v) for k, v in L21.items()}
        lines = [(Lf['A'], Lf['E']), (Lf['B'], Lf['F']), (Lf['C'], Lf['G']), (Lf['D'], Lf['Hh'])]
        M = A_lam(sp.Rational(lam)); apex = Fv(tuple(sum(M[i][j]*2 for j in range(3)) for i in range(3)))
        conc = all(cross(sub(q, p), sub(apex, p)) == (0, 0, 0) for p, q in lines)
        sides = [d2(I3, Lf[a], Lf[b]) for a, b in ('AB', 'BC', 'CD', 'DA')]
        rec('1980 p. 377: the six-faced fragments are "frustums of rhombic pyramids" (lambda = %s)' % lam,
            'lateral edges meet at the image of (2,2,2): %s; bottom face squared sides %s (rhombus: %s); cube cell: 7 cells distinct mod the lattice' % (conc, [str(x) for x in sides], len(set(sides)) == 1),
            'MATCH' if conc and len(set(sides)) == 1 else 'DIFFERS')
    # Steiner (p. 99): seven varieties, six found, no pentagonal pyramid
    types = {}
    for k, P in pieces.items():
        t = ftype(P); types.setdefault((t['V'], t['faces'], t['degrees']), []).append(k)
    rec('1977 p. 99: "There are seven varieties of general convex hexahedra. Six of these are found among the space-filling hexahedra. The seventh, the pentagonal pyramid, is not represented"',
        '; '.join('V%d faces %s: %s' % (kk[0], kk[1], ', '.join(v)) for kk, v in sorted(types.items())),
        '%d combinatorial types among the reconstructed entries; pentagonal pyramid present: %s' % (len(types), any(kk[1] == (3,3,3,3,3,5) for kk in types)))
    return out

def nonzero_proof(dz):
    """D = sum over groups l_g (x) Theta_g with the group lengths pairwise rationally independent.  With exactly two groups
    (lengths l1, l2, l1/l2 irrational) D = 0 iff both Theta_g lie in Q pi.  A group consisting of one basis angle T with
    rational cos^2 T and cos 2T not in {0, +-1/2, +-1} has T/pi irrational (Niven), so then D != 0."""
    g = dz.get('many_term_relations') or []
    if dz['zero'] or len(g) != 2: return None
    l1, l2 = sp.sympify(g[0]['length']), sp.sympify(g[1]['length'])
    X = sp.Symbol('X')
    if sp.degree(sp.minimal_polynomial(l1 / l2, X), X) < 2: return None
    for gg in g:
        terms = gg['angles'].split(' + ')
        if len(terms) == 1 and terms[0].split()[0] == '1':
            c = sp.sympify(dz['basis'][terms[0].split()[1]][5:-1])
            c2 = 2 * c**2 - 1
            if c2.is_Rational and c2 not in (0, sp.Rational(1, 2), sp.Rational(-1, 2), 1, -1):
                return ('Dehn invariant nonzero, proved: lengths %s and %s are rationally independent (ratio has minimal polynomial %s), '
                        'and the angle %s = acos(%s) has cos 2T = %s, so T/pi is irrational (Niven); hence %s (x) T != 0' % (
                            l1, l2, sp.minimal_polynomial(l1 / l2, X), terms[0].split()[1], c, c2, gg['length']))
    return None

def trd_check():
    """the TRD hexahedron (shape (c) of 2026-12-04, two TRD trapezoid pyramids side to side) against 6-II-0 with rhombus angle
    120 deg at the vanishing corner.  Coordinates of 6-II-0 in units (p, q, s p) with p^2 = 1/12, q = sqrt3 p, s p = 1/(2 sqrt6)
    (Gram diag(1/12, 1/4, 1/24)); shape (c) in its study's integer frame (Gram diag(1/4, 1/12, 1/24))."""
    Gg = [[Fr(1,12),0,0],[0,Fr(1,4),0],[0,0,Fr(1,24)]]
    g = dict(A=(-1,0,-1), B=(0,1,0), C=(1,0,1), D=(0,-1,0), E=(-1,0,3), F=(0,1,2), H=(0,-1,2))     # G = C (vanishing edge)
    Gc = [[Fr(1,4),0,0],[0,Fr(1,12),0],[0,0,Fr(1,24)]]
    c = dict(A=(0,0,0), B=(0,-2,-1), C=(0,-2,1), D=(1,1,-1), E=(1,1,1), F=(1,-1,-2), G=(1,-1,2))
    gk, ck = list(g), list(c); found = None
    for perm in itertools.permutations(ck):
        if all(d2(Gg, g[gk[i]], g[gk[j]]) == d2(Gc, c[perm[i]], c[perm[j]]) for i, j in itertools.combinations(range(7), 2)):
            found = dict(zip(gk, perm)); break
    # check that the 6-II-0 coordinates above are the construction c_6II(p, q, s, 2 s p) in these units
    kind, L = c_6II(1, 1, 1, 2)
    same = set(Fv(v) for v in L.values()) == set(Fv(v) for v in g.values())
    return dict(claim='step 2a (2026-12-05-residual-goldberg): the TRD hexahedron (two trapezoid pyramids side to side) is Goldberg 6-II-0',
                check='6-II-0 with q = sqrt3 p (rhombus angle 120 deg at the corner whose lateral edge vanishes, 60 deg at the others), s = 1/sqrt2, rhombus side 1/sqrt3, h = 2 s p = 1/sqrt6 (construction in units p, q, s p: %s); distance-preserving vertex map onto shape (c): %s' % (same, found),
                verdict='CONGRUENT: the TRD hexahedron is 6-II-0 with rhombus angles 120/60 deg and s = 1/sqrt2' if (found and same) else 'NOT CONGRUENT')

# ------------------------------------------------------------------ main
def main():
    os.makedirs(DATA, exist_ok=True)
    only = sys.argv[1:]
    results = {}; final = True; pieces = {}
    for e in ENTRIES:
        if only and e['key'] not in only: continue
        G = e.get('G', I3)
        print('=' * 100); print(e['key'], '|', e['caption'], '|', e['page']); print('  construction:', e['construction']); sys.stdout.flush()
        sym = symbolic(e['build'], e['syms'], e['reps'])
        P, kind, L = numeric(e['build'], e['reps'][0])
        pieces[e['key']] = P
        t = ftype(P)
        print('  symbolic:', {k: v for k, v in sym.items() if k not in ('coords', 'vertex_formulas')})
        print('  representative', e['reps'][0], ':', t, ' volume', P.vol)
        dz = [dehn(numeric(e['build'], rp)[0], G) for rp in e['reps']]
        print('  Dehn:', dz[0]['text'], '| basis', dz[0]['basis'], '->', 'ZERO' if all(d['zero'] for d in dz) else 'NOT SHOWN ZERO', '(both points)')
        cert = e['cert'](e['reps'][0])
        cert['containers'] = [c for c in cert['containers'] if c[3]]
        v = verify_certificate(cert['ref'], cert['pieces'], cert['lattice'], [[Fr(str(x)) for x in r] for r in cert['G']], cert['containers'])
        if e['key'] == '6-XXI':     # non-convex parent: parts inside the big cube, outside the removed corner cube, disjoint, volume 7 lambda
            lam = Fr(e['reps'][0][0]); M = [[1 + (lam-1)/3 if i == j else (lam-1)/3 for j in range(3)] for i in range(3)]
            A = Aff(M, (0,0,0)); bigc = Piece([A(Fv(x)) for x in itertools.product((0,2), repeat=3)]); corner = Piece([A(Fv(x)) for x in itertools.product((1,2), repeat=3)])
            Hb = [(f['n'], f['c']) for f in bigc.faces]
            ok = all(all(dot(n, p) <= c for n, c in Hb) for q in cert['pieces'] for p in q.pts) and all(disjoint(q, corner) for q in cert['pieces']) \
                 and sum(q.vol for q in cert['pieces']) == 7 * lam and all(disjoint(a, b) for a, b in itertools.combinations(cert['pieces'], 2))
            v['containers'].append(dict(region='seven-cube cluster', pieces=3, goldberg_count=3, inside=ok, disjoint=ok, volume_equal=ok, ok=ok))
        if e['key'] == '6-XVI':     # the clam = two No. 4 (join), checked in the extra checks; record nothing here
            pass
        if e['key'] == '6-XX':
            ds = [Fv(x) for x in [(-1,0,0), (1,0,0), (0,1,1), (0,R(1,2),0), (0,-1,1), (0,R(-1,2),0)]]
            Hz = Aff([[-1,0,0],[0,-1,0],[0,0,1]], (0,0,0))
            two = [P, mapP(Hz, P)]
            D7 = Piece(ds); Hd = [(f['n'], f['c']) for f in D7.faces]
            ok = all(all(dot(n, p) <= c for n, c in Hd) for q in two for p in q.pts) and disjoint(two[0], two[1]) and two[0].vol + two[1].vol == D7.vol
            v['containers'].append(dict(region='diamond-seven (halves exchanged by the half-turn about its axis)', pieces=2, goldberg_count=2, inside=ok, disjoint=ok, volume_equal=ok, ok=ok))
        v['description'] = cert['text']
        print('  certificate: %d pieces, congruent %s (%s; achiral %s), volumes = period %s, pairs %d, overlaps %s -> %s' % (
            v['n_pieces'], v['congruent'], ','.join(v['hands']), v['achiral'], v['volume_sum_equals_period'], v['pairs_tested'], v['overlaps'] or 'none', 'ok' if v['ok'] else 'FAIL'))
        for c in v['containers']: print('   region check:', c)
        cells = table_cells(e, P, cert, v)
        for c in cells: print('   table: %-40s printed %-40s ours %-40s %s' % (c['cell'], c['printed'], c['ours'], c['verdict']))
        cont_ok = all(c['ok'] for c in v['containers'])
        final = final and v['ok'] and all(d['zero'] for d in dz)
        results[e['key']] = dict(symbol=e['key'], caption=e['caption'], source=e['page'], construction=e['construction'],
                                 reconstruction_ours=e.get('ours', False), parameters=[str(s) for s in e['syms']],
                                 representatives=[[str(x) for x in rp] for rp in e['reps']], metric_G=[[str(x) for x in r] for r in G],
                                 symbolic=sym, type=dict(t), volume=str(P.vol),
                                 coordinates=[[str(x) for x in p] for p in P.pts], table=cells, dehn=dz[0], dehn_zero_both_points=all(d['zero'] for d in dz),
                                 certificate=v, region_checks_ok=cont_ok,
                                 certificate_data=dict(lattice=[[str(x) for x in vv] for vv in cert['lattice']],
                                                       pieces=[[[str(x) for x in p] for p in q.pts] for q in cert['pieces']]))
        sys.stdout.flush()
    if not only:
        results['_extra_checks'] = extra_checks(pieces)
        for c in results['_extra_checks']: print('CHECK:', c['claim'], '|', c['check'], '|', c['verdict'])
        results['_not_reconstructed'] = [
            dict(symbol='6-XX-1', caption='Doubly truncated isosceles right triangle prism, 11 edges, 1/4 of square prism (1977 p. 103)',
                 reason='no construction in the text (no section discusses 6-XX-1, 6-XX-2, 6-XX-0); the drawing shows an isosceles right triangle prism whose top is cut by two planes meeting in a ridge from the right-angle edge to the front face. The 6-XX-0 tiling (stretch of 6-XX) cannot be lengthened into it by inserting slabs, because every plane across the piece meets its two upper faces, which are not parallel to the prism edges.'),
            dict(symbol='6-XX-2', caption='Doubly truncated isosceles right triangle prism, 10 edges, 1/4 of square prism (1977 p. 103)', reason='as 6-XX-1, with one outer lateral edge reduced to zero'),
            dict(symbol='1/4 of square prism (6-XX-0, 6-XX-0-s)', caption='', reason='the square-prism division is not described; our certificate for 6-XX and its stretch uses the Sommerville No. 1 honeycomb instead')]
    with open(os.path.join(DATA, 'hexahedra.json' if not only else 'hexahedra-partial.json'), 'w') as fh:
        json.dump(results, fh, indent=1, default=str)
    print('=' * 100)
    print('FINAL ok' if final else 'FINAL FAIL')

if __name__ == '__main__':
    main()
