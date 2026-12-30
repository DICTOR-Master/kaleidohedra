# Flat face-cone pieces for all five Platonic solids, D I C T O (30 Dec 2026, DICTO: "so are there flat equivalent heptahedra
# for the Platonic solids too?"; with Claude (Anthropic)).
# Flat piece = the face cone (centre + one face) with each outer corner X cut by the plane SQUARE to the axis OX through the
# points at fraction x of the two outer edges from X (x = 1/3; for C and D also the Archimedean depth).
# Exact: coordinates in Q(sqrt d) (d = 2 for T, O, C; d = 5 for I, D), own exact field class, no floating point in any decision.
# Angles: rational multiple of pi iff e^{i theta} is a root of unity iff its minimal polynomial is cyclotomic (sympy).
# Controls: the five DICTO Heptahedra (tetrahedron O,X1,X2,X3 cut at barycentric lambda_i <= 2/3, i.e. half the
# parallelepiped on (2/3)X_i; for C and D the tetrahedron is O, face centre, v, v'), the C60 Heptahedron as recorded.
# Run: python3 flat_five.py   (needs sympy)
import sys, time, itertools, math, json
from fractions import Fraction as Fr
from collections import defaultdict
import sympy as sp
from sympy import sqrt, I, minimal_polynomial, cyclotomic_poly, totient, Poly
X_ = sp.Symbol('x'); T0 = time.time(); FAILS = []
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)

class Q:  # a + b sqrt(D), D set per solid
    D = 5
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q(-s.a, -s.b)
    def __sub__(s, o): return s + (-(o if isinstance(o, Q) else Q(o)))
    def __rsub__(s, o): return Q(o) - s
    def __mul__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a * o.a + Q.D * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s): n = s.a * s.a - Q.D * s.b * s.b; return Q(s.a / n, -s.b / n)
    def __truediv__(s, o): o = o if isinstance(o, Q) else Q(o); return s * o.inv()
    def __eq__(s, o): o = o if isinstance(o, Q) else Q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if (a > 0) == (b > 0): return 1 if a > 0 else -1
        c = a * a - Q.D * b * b
        return (1 if a > 0 else -1) if c > 0 else (1 if b > 0 else -1)
    def f(s): return float(s.a) + float(s.b) * math.sqrt(Q.D)
    def sy(s): return sp.Rational(s.a.numerator, s.a.denominator) + sp.Rational(s.b.numerator, s.b.denominator) * sqrt(Q.D)
    def sqrt_in_field(s):
        """p + q sqrt D with square s, or None"""
        A, B = s.a, s.b
        if B == 0:
            r = ratsqrt(A)
            if r is not None: return Q(r)
            r = ratsqrt(A / Q.D)
            return Q(0, r) if r is not None else None
        # p^2 + D q^2 = A, 2pq = B -> p^2 roots of t^2 - A t + D B^2/4
        disc = A * A - Q.D * B * B
        r = ratsqrt(disc)
        if r is None: return None
        for p2 in ((A + r) / 2, (A - r) / 2):
            p = ratsqrt(p2)
            if p is not None and p != 0:
                cand = Q(p, B / (2 * p))
                if cand * cand == s: return cand if cand.sign() > 0 else -cand
        return None
    def __repr__(s): return f"({s.a}{'+' if s.b >= 0 else ''}{s.b}*sqrt{Q.D})" if s.b else str(s.a)
def ratsqrt(r):
    r = Fr(r)
    if r < 0: return None
    n, d = math.isqrt(r.numerator), math.isqrt(r.denominator)
    return Fr(n, d) if n * n == r.numerator and d * d == r.denominator else None

def V(*c): return tuple(Q(t) if not isinstance(t, Q) else t for t in c)
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def mul(k, u): return tuple(k * a for a in u)
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))
ZERO = None

def solve3(planes):
    (n1, h1), (n2, h2), (n3, h3) = planes
    d = det3(n1, n2, n3)
    if d == Q(0): return None
    c23, c31, c12 = cross(n2, n3), cross(n3, n1), cross(n1, n2)
    return tuple((h1 * c23[i] + h2 * c31[i] + h3 * c12[i]) / d for i in range(3))

def polytope(H):
    """H: list of (n, h) meaning n.p <= h. Returns vertices, facets [(plane, set of vertex indices)], edges."""
    pts = []
    for tri in itertools.combinations(H, 3):
        p = solve3(tri)
        if p is None: continue
        if all((dot(n, p) - h).sign() <= 0 for n, h in H) and p not in pts: pts.append(p)
    F = []
    seen = []
    for n, h in H:
        S = frozenset(i for i, p in enumerate(pts) if dot(n, p) == h)
        if len(S) >= 3 and S not in seen:
            seen.append(S); F.append(((n, h), S))
    E = []
    for i, j in itertools.combinations(range(len(pts)), 2):
        if sum(1 for _, S in F if i in S and j in S) >= 2: E.append((i, j))
    assert len(pts) - len(E) + len(F) == 2, "Euler"
    return pts, F, E

def ordered_face(pts, plane, S):
    n, _ = plane; S = list(S); c = [sum(pts[i][k].f() for i in S) / len(S) for k in range(3)]
    nf = [t.f() for t in n]; p0 = [pts[S[0]][k].f() - c[k] for k in range(3)]
    e2 = [nf[1] * p0[2] - nf[2] * p0[1], nf[2] * p0[0] - nf[0] * p0[2], nf[0] * p0[1] - nf[1] * p0[0]]
    def ang(i):
        d = [pts[i][k].f() - c[k] for k in range(3)]
        return math.atan2(sum(a * b for a, b in zip(d, e2)), sum(a * b for a, b in zip(d, p0)))
    return sorted(S, key=ang)   # float used only to order a face's corners for drawing / the volume fan

def volume(pts, F):
    g = mul(Q(Fr(1, len(pts))), tuple(sum((p[k] for p in pts), Q(0)) for k in range(3)))
    vol = Q(0)
    for pl, S in F:
        o = ordered_face(pts, pl, S)
        for t in range(1, len(o) - 1):
            a, b, c = (sub(pts[o[0]], g), sub(pts[o[t]], g), sub(pts[o[t + 1]], g))
            d = det3(a, b, c); vol = vol + (d if d.sign() > 0 else -d)
    return vol / 6

# ---------- root-of-unity machinery ----------
def root_of_unity(z):
    m = Poly(minimal_polynomial(z, X_), X_); d = m.degree()
    for n in range(1, 500):
        if totient(n) == d and Poly(cyclotomic_poly(n, X_), X_) == m: return True, n
    return False, None
def eiz(terms):
    """terms: list of (cos, sin, rational coefficient); returns e^{i N sum coef*theta} and N (common denominator)"""
    N = 1
    for _, _, q in terms: N = N * Fr(q).denominator // math.gcd(N, Fr(q).denominator)
    z = sp.Integer(1)
    for c, s, q in terms:
        m = int(Fr(q) * N); w = c + I * s if m >= 0 else c - I * s
        z = z * w ** abs(m)
    return sp.expand(z), N
def in_Qpi(terms):
    if not terms: return True
    z, N = eiz(terms); return root_of_unity(z)[0]

# ---------- Dehn invariant, exact ----------
def dehn(name, pts, F, E, aref2, verbose=True):
    """D = sum over edges length (x) interior dihedral angle. Lengths written as a * (p + q sqrt D), a = sqrt(aref2).
    Returns {component '1' or 'sqrtD': [(cos, sin, coef)]} keeping only edges whose angle is NOT in Q pi."""
    groups = defaultdict(int); kinds = {}
    for i, j in E:
        fs = [(pl, S) for pl, S in F if i in S and j in S]; assert len(fs) == 2
        (n1, _), S1 = fs[0]; (n2, _), S2 = fs[1]
        dd = dot(n1, n2); c2 = dd * dd / (dot(n1, n1) * dot(n2, n2))
        sg = -dd.sign()                                    # interior angle = pi - angle between outward normals
        L2 = dot(sub(pts[i], pts[j]), sub(pts[j], pts[i])) * -1
        key = (L2, c2, sg, tuple(sorted((len(S1), len(S2)))))
        groups[key] += 1
    comp = defaultdict(list); rows = []
    for (L2, c2, sg, fz), cnt in sorted(groups.items(), key=lambda kv: (kv[0][0].f(), kv[0][2] * kv[0][1].f())):
        c = sg * sqrt(c2.sy()); s = sqrt(1 - c2.sy()); c, s = sp.radsimp(c), sp.radsimp(s)
        rp, nn = root_of_unity(sp.expand(c + I * s))
        r = (L2 / aref2).sqrt_in_field()   # only needed for edges whose angle is not in Q pi
        assert rp or r is not None, "length of a non-rational edge not in the field times a"
        deg = math.degrees(math.acos(sg * math.sqrt(c2.f())))
        rows.append((cnt, L2, r, fz, deg, rp, nn))
        if verbose:
            tag = f"in Q pi (primitive {nn}-th root of unity)" if rp else "NOT in Q pi (minimal polynomial of e^(i theta) not cyclotomic)"
            ls = f"a*{r}" if r is not None else f"sqrt({L2 / aref2}) a"
            print(f"  {cnt:3d} edges  length = {ls} ({math.sqrt((L2 / aref2).f()):.6f} a)  faces {fz}  angle {deg:.4f} deg: {tag}")
        if not rp:
            if r.a: comp['1'].append((c, s, Fr(cnt) * r.a))
            if r.b: comp['sqrtD'].append((c, s, Fr(cnt) * r.b))
    return dict(comp), rows

def dehn_zero(comp): return all(in_Qpi(t) for t in comp.values())
def dehn_equal(c1, k1, c2, k2):
    """k1*D1 == k2*D2 ?"""
    for key in set(c1) | set(c2):
        t = [(c, s, k1 * q) for c, s, q in c1.get(key, [])] + [(c, s, -k2 * q) for c, s, q in c2.get(key, [])]
        if not in_Qpi(t): return False
    return True

# ---------- the five solids ----------
def setD(d): Q.D = d
def solids():
    out = {}
    setD(2)
    T = [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1)]
    out['T'] = dict(d=2, verts=T, face_normal=V(-1, -1, -1), q=3, n=4)
    O = [V(*[s if k == i else 0 for k in range(3)]) for i in range(3) for s in (1, -1)]
    out['O'] = dict(d=2, verts=O, face_normal=V(1, 1, 1), q=4, n=8)
    C = [V(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
    out['C'] = dict(d=2, verts=C, face_normal=V(0, 0, 1), q=3, n=6)
    setD(5)
    phi = Q(Fr(1, 2), Fr(1, 2)); iphi = phi - 1
    def cyc(v): return [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]
    Ic = []
    for s1 in (1, -1):
        for s2 in (1, -1):
            Ic += cyc((Q(0), Q(s1), s2 * phi))
    out['I'] = dict(d=5, verts=Ic, face_normal=(phi + 1, Q(0), Q(1)) , q=5, n=20)   # placeholder normal, replaced below
    Dd = [V(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
    for s1 in (1, -1):
        for s2 in (1, -1):
            Dd += cyc((Q(0), s1 * phi, s2 * iphi))
    out['D'] = dict(d=5, verts=Dd, face_normal=(Q(0), Q(1), phi), q=3, n=12)
    # icosahedron face (0,1,phi),(0,-1,phi),(phi,0,1): normal = sum
    out['I']['face_normal'] = add(add((Q(0), Q(1), phi), (Q(0), Q(-1), phi)), (phi, Q(0), Q(1)))
    return out

def face_of(S):
    vs, u = S['verts'], S['face_normal']
    m = max((dot(u, v) for v in vs), key=lambda t: t.f())
    F = [v for v in vs if dot(u, v) == m]
    # order cyclically (float only for the order; adjacency then checked exactly by edge length)
    c = [sum(v[k].f() for v in F) / len(F) for k in range(3)]
    uf = [t.f() for t in u]; p0 = [F[0][k].f() - c[k] for k in range(3)]
    e2 = [uf[1] * p0[2] - uf[2] * p0[1], uf[2] * p0[0] - uf[0] * p0[2], uf[0] * p0[1] - uf[1] * p0[0]]
    F.sort(key=lambda v: math.atan2(sum((v[k].f() - c[k]) * e2[k] for k in range(3)), sum((v[k].f() - c[k]) * p0[k] for k in range(3))))
    return F, m

def edge_len2(S):
    vs = S['verts']; return min((dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(vs, 2)), key=lambda t: t.f())

def all_faces(S):
    """all faces of P as (outward normal, offset): normals = directions of maximal vertex subsets (found from the vertex set)"""
    vs = S['verts']; a2 = edge_len2(S); out = []
    for a, b, c in itertools.combinations(vs, 3):
        n = cross(sub(b, a), sub(c, a))
        if all(t == Q(0) for t in n): continue
        h = dot(n, a)
        sg = [(dot(n, v) - h).sign() for v in vs]
        if all(s <= 0 for s in sg) or all(s >= 0 for s in sg):
            if all(s >= 0 for s in sg): n, h = mul(Q(-1), n), -h
            Sf = frozenset(i for i, v in enumerate(vs) if dot(n, v) == h)
            if Sf not in [x[2] for x in out]: out.append((n, h, Sf))
    return [(n, h) for n, h, _ in out]

def cut_plane(X, Xn, x):
    """plane square to OX through X + x (Xn - X): X.p <= X.(X + x(Xn - X))"""
    return (X, dot(X, add(X, mul(x, sub(Xn, X)))))

def flat_piece(S, x):
    F, m = face_of(S); k = len(F); u = S['face_normal']
    g = mul(Q(Fr(1, k + 1)), tuple(sum((v[i] for v in F), Q(0)) for i in range(3)))   # interior point of the cone
    H = []
    for i in range(k):
        n = cross(F[i], F[(i + 1) % k]); n = n if dot(n, g).sign() < 0 else mul(Q(-1), n); H.append((n, Q(0)))
    H.append((u, m))
    for i in range(k): H.append(cut_plane(F[i], F[(i + 1) % k], x))
    return H, F

def truncated(S, x):
    """P cut at every vertex square to its axis through the points at fraction x of its edges"""
    vs = S['verts']; a2 = edge_len2(S); H = list(all_faces(S))
    for v in vs:
        w = next(w for w in vs if w != v and dot(sub(v, w), sub(v, w)) == a2)
        H.append(cut_plane(v, w, x))
    return H

def dicto_heptahedron(S):
    """the DICTO Heptahedron: tetrahedron O, X1, X2, X3 with lambda_i <= 2/3 (half the parallelepiped on (2/3) X_i)"""
    F, m = face_of(S); k = len(F)
    if k == 3: X = F
    else:
        fc = mul(Q(Fr(1, k)), tuple(sum((v[i] for v in F), Q(0)) for i in range(3))); X = [fc, F[0], F[1]]
    # barycentric lambda = M^{-1} p, M columns X1 X2 X3; rows of M^{-1} = cross products / det
    d = det3(X[0], X[1], X[2])
    rows = [mul(Q(1) / d, cross(X[1], X[2])), mul(Q(1) / d, cross(X[2], X[0])), mul(Q(1) / d, cross(X[0], X[1]))]
    H = [(mul(Q(-1), r), Q(0)) for r in rows]                 # lambda_i >= 0
    H.append((add(add(rows[0], rows[1]), rows[2]), Q(1)))       # sum lambda <= 1
    H += [(r, Q(Fr(2, 3))) for r in rows]                           # lambda_i <= 2/3
    return H, X

def parallel_pairs(F):
    pr = []
    for (a, ((n1, _), S1)), (b, ((n2, _), S2)) in itertools.combinations(enumerate(F), 2):
        if all(t == Q(0) for t in cross(n1, n2)) and dot(n1, n2).sign() < 0: pr.append((len(S1), len(S2)))
    return pr

# basis angles: (cos, sin)
ACOS13 = (sp.Rational(1, 3), 2 * sqrt(2) / 3)            # arccos(1/3), tetrahedron dihedral
ALPHA = (1 / sqrt(5), 2 / sqrt(5))                        # arccos(1/sqrt5)
DELTA_I = (-sqrt(5) / 3, sp.Rational(2, 3))               # arccos(-sqrt5/3), icosahedron dihedral
def check_closed_form(comp, claim):
    """claim: {component: [(basis, coef)]}; D - claim has every component in Q pi"""
    for key in set(comp) | set(claim):
        t = list(comp.get(key, [])) + [(b[0], b[1], -Fr(q)) for b, q in claim.get(key, [])]
        if not in_Qpi(t): return False
    return True

RESULTS = {}
SOL = solids()
NAMES = {'T': 'tetrahedron', 'O': 'octahedron', 'C': 'cube', 'I': 'icosahedron', 'D': 'dodecahedron'}
TRUNC = {'T': 'truncated tetrahedron', 'O': 'truncated octahedron', 'C': 'cube truncated at 1/3', 'I': 'truncated icosahedron', 'D': 'dodecahedron truncated at 1/3'}
CASES = [('D', Fr(1, 3)), ('I', Fr(1, 3)), ('C', Fr(1, 3)), ('T', Fr(1, 3)), ('O', Fr(1, 3)), ('C', 'arch'), ('D', 'arch')]
GEOM = {}
for key, xx in CASES:
    S = SOL[key]; setD(S['d'])
    x = xx
    if xx == 'arch': x = Q(1, Fr(-1, 2)) if key == 'C' else Q(Fr(1, 2), Fr(-1, 10))   # C: 1/(2+sqrt2) = 1 - sqrt2/2; D: 1/(2+phi) = (5-sqrt5)/10
    x = x if isinstance(x, Q) else Q(x)
    tag = f"{key} x = {x}" + (" (Archimedean depth)" if xx == 'arch' else "")
    print(f"\n=================== {NAMES[key]} ({tag}) ===================")
    a2 = edge_len2(S)
    if xx == 'arch':
        chk(f"{key}: Archimedean depth x solves the regular-2k-gon condition", (key == 'C' and Q(1) - 2 * x == x * Q(0, 1)) or (key == 'D' and Q(1) - 2 * x == x * Q(Fr(1, 2), Fr(1, 2))), x)
    H, Fv = flat_piece(S, x); k = len(Fv)
    chk(f"{key}: face is a regular {k}-gon (consecutive corners at the edge length)", all(dot(sub(Fv[i], Fv[(i + 1) % k]), sub(Fv[i], Fv[(i + 1) % k])) == a2 for i in range(k)))
    pts, F, E = polytope(H)
    fs = sorted(len(Sf) for _, Sf in F)
    print(f"  flat piece: {len(pts)} vertices, {len(E)} edges, {len(F)} faces, face sizes {fs}")
    chk(f"{key}: flat piece has 2k+1 = {2*k+1} faces ({k} triangles, {k} pentagons, one {2*k}-gon), 3k+1 = {3*k+1} vertices, 5k = {5*k} edges",
        len(F) == 2 * k + 1 and len(pts) == 3 * k + 1 and len(E) == 5 * k and fs == [3] * k + [5] * k + [2 * k])
    # axis depth t of the cut on OX
    X0 = Fv[0]; tcut = H[k + 1][1] / dot(X0, X0); cosg = dot(Fv[0], Fv[1]) / dot(X0, X0)
    chk(f"{key}: cut meets OX at t = 1 - x(1 - cos gamma) = {tcut} ({tcut.f():.6f}); cos gamma = {cosg}", tcut == Q(1) - x * (Q(1) - cosg))
    # body: n copies fill P truncated at x
    HT = truncated(S, x); pT, FT, ET = polytope(HT)
    # piece == cone cap truncated P (so the n cones' pieces tile the truncated solid exactly, flush)
    Hc = H[:k] + HT; pc, Fc_, Ec = polytope(Hc)
    chk(f"{key}: flat piece = face cone cap truncated solid (same vertex set)", set(pc) == set(pts))
    vP, vT = volume(pts, F), volume(pT, FT)
    chk(f"{key}: {S['n']} x vol(piece) = vol(truncated solid) = {vT}", vP * S['n'] == vT, f"vol(piece) = {vP}")
    Ls = sorted(set(dot(sub(pT[i], pT[j]), sub(pT[i], pT[j])) for i, j in ET), key=lambda t: t.f())
    arch = len(Ls) == 1
    print(f"  truncated solid: {len(pT)} vertices, {len(ET)} edges, {len(FT)} faces, face sizes {sorted(set(len(Sf) for _, Sf in FT))}, edge length^2 classes {Ls}")
    chk(f"{key}: truncated solid {'IS' if arch else 'is NOT'} Archimedean (edge lengths {'all equal' if arch else 'unequal, so its ' + str(2*k) + '-gons are irregular'})", True)
    # Dehn
    print(f"  --- Dehn invariant of the flat piece (a = edge of the {NAMES[key]}) ---")
    comp, rows = dehn('flat', pts, F, E, a2)
    zero = dehn_zero(comp)
    print(f"  --- Dehn invariant of the truncated solid ---")
    compT, _ = dehn('trunc', pT, FT, ET, a2)
    chk(f"{key}: cross-check n x D(piece) = D(truncated solid), n = {S['n']}", dehn_equal(comp, S['n'], compT, 1))
    pp = parallel_pairs(F)
    chk(f"{key}: parallel face pairs of the flat piece: {len(pp)} {pp}", True)
    GEOM[f"{key}_{'third' if xx != 'arch' else 'arch'}"] = dict(pts=[[c.f() for c in p] for p in pts], faces=[ordered_face(pts, pl, Sf) for pl, Sf in F], body_pts=[[c.f() for c in p] for p in pT], body_faces=[ordered_face(pT, pl, Sf) for pl, Sf in FT])
    RESULTS[tag] = dict(faces=len(F), verts=len(pts), edges=len(E), face_sizes=fs, body=TRUNC[key] if xx != 'arch' else ('truncated cube' if key == 'C' else 'truncated dodecahedron'),
                        archimedean=arch, dehn_zero=zero, parallel_pairs=len(pp), comp=comp, a2=a2)
    print(f"  Dehn of the flat piece: {'ZERO' if zero else 'NON-ZERO'}")

# ---------- closed forms of the Dehn invariants ----------
print("\n=================== closed forms (a = edge of the Platonic solid; components on lengths a and a*sqrt d) ===================")
def cf(tag, d, claim, text):
    setD(d); chk(f"{tag}: D(flat piece) = {text}", check_closed_form(RESULTS[tag]['comp'], claim))
r2 = 2  # claims for d = 2 use component 'sqrtD' = sqrt2
cf('T x = 1/3', 2, {'1': [(ACOS13, Fr(-1, 2))]}, "-(1/2) a (x) arccos(1/3)")
cf('O x = 1/3', 2, {}, "0")
cf('C x = 1/3', 2, {'sqrtD': [(ACOS13, Fr(2, 3))]}, "(2 sqrt2 / 3) a (x) arccos(1/3)")
cf('C x = (1-1/2*sqrt2) (Archimedean depth)', 2, {'1': [(ACOS13, -2)], 'sqrtD': [(ACOS13, 2)]}, "(2 sqrt2 - 2) a (x) arccos(1/3)")
cf('I x = 1/3', 5, {'1': [(ALPHA, Fr(1, 2))]}, "(1/2) a (x) arccos(1/sqrt5) = (3/2) a_TI (x) arccos(1/sqrt5), as recorded")
cf('D x = 1/3', 5, {'1': [(ALPHA, Fr(-5, 12)), (DELTA_I, Fr(-5, 12))], 'sqrtD': [(ALPHA, Fr(5, 12)), (DELTA_I, Fr(-5, 12))]},
   "(5/12) a (x) ( -(alpha + delta_I) ) + (5 sqrt5 / 12) a (x) (alpha - delta_I),  alpha = arccos(1/sqrt5), delta_I = arccos(-sqrt5/3)")
cf('D x = (1/2-1/10*sqrt5) (Archimedean depth)', 5, {'sqrtD': [(DELTA_I, Fr(-1, 2))]}, "-(sqrt5/2) a (x) arccos(-sqrt5/3)")
# basis angles not in Q pi (Niven: 2cos not an algebraic integer) and root-of-unity test
for nm, (c, s) in [('arccos(1/3)', ACOS13), ('arccos(1/sqrt5)', ALPHA), ('arccos(-sqrt5/3)', DELTA_I)]:
    mp = minimal_polynomial(2 * c, X_); ru = root_of_unity(sp.expand(c + I * s))[0]
    chk(f"{nm} not in Q pi: 2cos has minimal polynomial {mp} (not monic in Z[x]); root-of-unity test agrees", (not Poly(mp, X_).is_monic or any(not cc.is_integer for cc in Poly(mp, X_).all_coeffs())) and not ru)
setD(5)
chk("D x = 1/3: alpha + delta_I and alpha - delta_I cannot both be in Q pi (else 2 alpha would be): D != 0",
    not in_Qpi([(ALPHA[0], ALPHA[1], 2)]))

# ---------- verdicts ----------
print("\n=================== verdicts ===================")
for tag, r in RESULTS.items():
    print(f"  {tag}: {r['faces']} faces {r['face_sizes']}, body {r['body']} ({'Archimedean' if r['archimedean'] else 'not Archimedean'}), "
          f"Dehn {'0' if r['dehn_zero'] else 'NON-ZERO -> EXCLUDED as a space-filler'}, parallel face pairs {r['parallel_pairs']}")
chk("only the O flat piece has Dehn 0", [t for t, r in RESULTS.items() if r['dehn_zero']] == ['O x = 1/3'])
chk("only the O flat piece has three parallel face pairs (shell rule)", [t for t, r in RESULTS.items() if r['parallel_pairs'] >= 3] == ['O x = 1/3'])

# ---------- O: flat piece = DICTO Octahedron Heptahedron = half cube ----------
print("\n=================== O: flat piece vs DICTO Octahedron Heptahedron ===================")
setD(2); S = SOL['O']
pf, _, _ = polytope(flat_piece(S, Q(Fr(1, 3)))[0]); pd, _, _ = polytope(dicto_heptahedron(S)[0])
chk("O: flat piece and DICTO Octahedron Heptahedron have the same 10 vertices", set(pf) == set(pd) and len(pf) == 10)
cube = [V(*c) for c in itertools.product((0, Fr(2, 3)), repeat=3)]
refl = set(tuple(Q(Fr(2, 3)) - t for t in p) for p in pf)
chk("O: piece + its point reflection in (1/3,1/3,1/3) = cube [0,2/3]^3 (hull vertices are the cube's 8 corners)",
    set(p for p in set(pf) | refl if all(t == Q(0) or t == Q(Fr(2, 3)) for t in p)) == set(cube))
for key in 'TCDI':
    S = SOL[key]; setD(S['d']); F, _ = face_of(S); X = F[0]
    cosg = dot(F[0], F[1]) / dot(X, X)
    # opposite face of the face-cone tetrahedron (O, X_j, X_k), normal X_j x X_k, against the corner axis OX_i (T, I only)
    if len(F) == 3:
        n = cross(F[1], F[2]); par = all(t == Q(0) for t in cross(n, X))
        chk(f"{key}: corner axis OX_i NOT parallel to the opposite-face normal (cos gamma = {cosg} != 0); cuts meet OX at {(Q(2) + cosg) / 3} vs 2/3", not par)
    else:
        chk(f"{key}: face cone is a {len(F)}-sided pyramid, not a tetrahedron; the DICTO Heptahedron uses O, face centre, v, v' instead", True)
S = SOL['O']; setD(2); F, _ = face_of(S)
chk("O: cos gamma = 0, the corner axis OX_i IS the opposite-face normal (X_j x X_k parallel to X_i), so both cut rules pass through t = 2/3",
    all(t == Q(0) for t in cross(cross(F[1], F[2]), F[0])))

# ---------- controls: the five DICTO Heptahedra ----------
print("\n=================== controls: DICTO Heptahedra (Dehn 0 expected) ===================")
for key in 'DICTO':
    S = SOL[key]; setD(S['d']); H, X = dicto_heptahedron(S); pts, F, E = polytope(H)
    comp, _ = dehn('dicto', pts, F, E, edge_len2(S), verbose=False)
    pp = parallel_pairs(F)
    chk(f"CONTROL DICTO {NAMES[key].capitalize()} Heptahedron: {len(F)} faces, {len(pts)} vertices, Dehn 0, {len(pp)} parallel face pairs",
        len(F) == 7 and len(pts) == 10 and dehn_zero(comp) and len(pp) == 3)
# the 1/k sub-cone version for C and D (O, face centre, v, v') cap the truncated solid: k-th of the flat piece
for key in 'CD':
    S = SOL[key]; setD(S['d']); F, m = face_of(S); k = len(F)
    fc = mul(Q(Fr(1, k)), tuple(sum((v[i] for v in F), Q(0)) for i in range(3)))
    X = [fc, F[0], F[1]]; g = mul(Q(Fr(1, 4)), add(add(X[0], X[1]), X[2]))
    Hs = []
    for a_, b_ in [(0, 1), (1, 2), (2, 0)]:
        n = cross(X[a_], X[b_]); n = n if dot(n, g).sign() < 0 else mul(Q(-1), n); Hs.append((n, Q(0)))
    Hs += truncated(S, Q(Fr(1, 3)))
    pts, Fs, E = polytope(Hs)
    chk(f"{key}: the sub-cone (O, face centre, v, v') cap the 1/3-truncated solid has {len(Fs)} faces (1/{k} of the flat piece)", len(Fs) == 6, sorted(len(s) for _, s in Fs))

json.dump(GEOM, open('flat_five_geom.json', 'w'))
print(f"\n{len(FAILS)} FAIL; " + ("FINAL ok" if not FAILS else "FINAL FAIL " + str(FAILS)) + f"  ({time.time() - T0:.1f} s)")
