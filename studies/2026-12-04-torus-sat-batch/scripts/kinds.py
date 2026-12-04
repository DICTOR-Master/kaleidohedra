# Piece kinds and case hooks for the torus-SAT batch of 4 Dec 2026 (with Claude (Anthropic)). Every template lists its vertices in
# module coordinates with row 0 = the reference vertex (the apex for centre pyramids), placed at the class point.
#   R12  (#93): the 12 centre pyramids of the rhombic dodecahedron with corners (+-2,0,0)... and (+-1,+-1,+-1) (the cube group's
#        12 orientations; volume 4/3 here, 1/6 in #93's units where the cube edge is 1), translations in Z^3 (unit steps added to the
#        vertex module: half of #93's unit), so pieces can slide against each other.
#   TRDP: the 12 centre pyramids of the trapezo-rhombic dodecahedron (Voronoi cell of an hcp atom; 6 rhombus pyramids 'R' = R12,
#        6 trapezoid pyramids 'Z'), in the 24 orientations of the hexagonal close-packed frame (60 deg turn, mirror in the layer,
#        vertical mirror); affine integer coordinates (3u, 3v, 4z) on the hcp lattice (u, v along the layer, z in layer spacings).
#        Overlap and volume ratios are affine invariants, so the search is exact in these coordinates.
#   CTO  (#47): cube C, regular tetrahedron T, regular octahedron O, all of edge 4 (edge 1 scaled by 4), in the frame F1 = the 48
#        signed permutations, each also composed with the 45 deg turn about a coordinate axis; coordinates in Z[sqrt2],
#        module coordinates n in Z^6: point = (n1 + n4 sqrt2, n2 + n5 sqrt2, n3 + n6 sqrt2).
import itertools, math
from fractions import Fraction as Fr
import numpy as np
import geom

def signed_perms():
    out = []
    for perm in itertools.permutations(range(3)):
        for sg in itertools.product((1, -1), repeat=3):
            M = np.zeros((3, 3), np.int64)
            for r in range(3): M[r, perm[r]] = sg[r]
            out.append(M)
    return out

def canon(V, key=lambda v: tuple(v)):
    """translate so that the smallest vertex (by key) is row 0 at the origin; return (tuple-set key, array)"""
    V = np.array(V, dtype=np.int64); i = min(range(len(V)), key=lambda j: key(V[j]))
    W = V - V[i]; order = [i] + [j for j in range(len(V)) if j != i]
    return tuple(sorted(map(tuple, W))), W[order]

# ---------------- R12 ----------------
def r12():
    E, T = geom.kind_data('RD'); S = int(__import__('os').environ.get('R12_SCALE', '1'))   # S = 2: translation grid of 1/4 of #93's unit
    return {'name': 'R12', 'E': E, 'templates': [S*np.array(t, np.int64) for t in T], 'labels': ['R']*len(T),
            'extra_steps': [(1, 0, 0), (0, 1, 0), (0, 0, 1)], 'module_basis': np.eye(3, dtype=np.int64)}

# ---------------- TRD pyramids ----------------
G_HEX = np.array([[1, 0, 0], [0, 1, 0], [0, 0, 1]])
def hex_group():
    R6 = np.array([[0, -1, 0], [1, 1, 0], [0, 0, 1]]); MZ = np.diag([1, 1, -1]); MV = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 1]])
    mats = {G_HEX.tobytes(): G_HEX}; fr = [G_HEX]
    while fr:
        nf = []
        for A in fr:
            for g in (R6, MZ, MV):
                B = g @ A
                if B.tobytes() not in mats: mats[B.tobytes()] = B; nf.append(B)
        fr = nf
    assert len(mats) == 24
    return list(mats.values())
GRAM = [[Fr(1), Fr(1, 2), Fr(0)], [Fr(1, 2), Fr(1), Fr(0)], [Fr(0), Fr(0), Fr(2, 3)]]   # metric in (u, v, z)
def gdot(p, q): return sum(p[i]*GRAM[i][j]*q[j] for i in range(3) for j in range(3))
def voronoi(neigh):
    V = {}
    for a, b, c in itertools.combinations(neigh, 3):
        A = [[gdot(n, e) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))] + [gdot(n, n)/2] for n in (a, b, c)]
        try:
            for i in range(3):
                piv = next(j for j in range(i, 3) if A[j][i] != 0); A[i], A[piv] = A[piv], A[i]
                for j in range(3):
                    if j != i and A[j][i] != 0:
                        f = A[j][i]/A[i][i]; A[j] = [x - f*y for x, y in zip(A[j], A[i])]
        except StopIteration: continue
        p = tuple(A[i][3]/A[i][i] for i in range(3))
        if all(gdot(n, p) <= gdot(n, n)/2 for n in neigh): V[p] = 1
    V = list(V)
    faces = []
    for n in neigh:
        f = [p for p in V if gdot(n, p) == gdot(n, n)/2]
        if len(f) >= 3: faces.append(f)
    return V, faces
def hcp_neighbours(word='h'):
    inl = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (1, -1, 0), (-1, 1, 0)]
    up = [(Fr(1, 3), Fr(1, 3), 1), (Fr(-2, 3), Fr(1, 3), 1), (Fr(1, 3), Fr(-2, 3), 1)]
    dn = [(x, y, -1) for x, y, _ in up] if word == 'h' else [(-x, -y, -1) for x, y, _ in up]
    return [tuple(Fr(c) for c in p) for p in inl + up + dn]
def order_face(f):
    """cyclic order of a planar convex polygon (affine coords: order by angle in a basis of the plane)"""
    c = [sum(p[i] for p in f)/len(f) for i in range(3)]
    a = [float(f[0][i] - c[i]) for i in range(3)]
    nrm = np.cross(np.array([float(f[1][i] - c[i]) for i in range(3)]), a)
    if np.linalg.norm(nrm) < 1e-12: nrm = np.cross(np.array([float(f[2][i] - c[i]) for i in range(3)]), a)
    b = np.cross(nrm, a)
    return sorted(f, key=lambda p: math.atan2(np.dot([float(p[i] - c[i]) for i in range(3)], b), np.dot([float(p[i] - c[i]) for i in range(3)], a)))
SC = (3, 3, 4)
def trdp():
    V, faces = voronoi(hcp_neighbours('h'))
    assert len(V) == 14 and len(faces) == 12, (len(V), len(faces))
    pyr, lab = [], []
    for f in faces:
        f = order_face(f); assert len(f) == 4
        par = all(f[0][i] + f[2][i] == f[1][i] + f[3][i] for i in range(3))
        pts = [(0, 0, 0)] + [tuple(int(p[i]*SC[i]) for i in range(3)) for p in f]
        for p, q in zip(pts[1:], f): assert all(Fr(p[i], SC[i]) == q[i] for i in range(3))
        pyr.append(np.array(pts, np.int64)); lab.append('R' if par else 'Z')
    assert lab.count('R') == 6 and lab.count('Z') == 6
    G = hex_group(); seen = {}; T, L = [], []
    trd_orients = []
    for g in G:
        idxs = []
        for P, l in zip(pyr, lab):
            W = P @ g.T; key = tuple(sorted(map(tuple, W)))
            if key not in seen: seen[key] = len(T); T.append(W); L.append(l)
            idxs.append(seen[key])
        s = tuple(sorted(idxs))
        if s not in trd_orients: trd_orients.append(s)
    allv = np.array([v for W in T for v in W])
    from sympy import Matrix
    from sympy.matrices.normalforms import hermite_normal_form
    diffs = [list(map(int, v - W[0])) for W in T for v in W[1:]]
    H = hermite_normal_form(Matrix(diffs).T).T
    MB = np.array([list(map(int, H.row(i))) for i in range(H.rows) if any(H.row(i))], np.int64); assert len(MB) == 3
    return {'name': 'TRDP', 'E': geom.int_basis(), 'templates': T, 'labels': L, 'extra_steps': [], 'module_basis': MB,
            'trd_orients': trd_orients, 'group': G}

# ---------------- C, T, O in Z[sqrt2] ----------------
def cto():
    # module coordinates (x_int, y_int, z_int, x_sqrt2, y_sqrt2, z_sqrt2)
    def P(*pts): return [tuple(p) for p in pts]
    cube = [(4*a, 4*b, 4*c, 0, 0, 0) for a, b, c in itertools.product((0, 1), repeat=3)]
    def r45(axis, p):           # turn by 45 deg about a coordinate axis, on module coordinates (exact in Z[sqrt2])
        i, j = [(1, 2), (2, 0), (0, 1)][axis]
        a = [Fr(p[k]) + 0 for k in range(3)]; b = [Fr(p[3 + k]) for k in range(3)]   # value_k = a_k + b_k sqrt2
        # x' = (x - y)/sqrt2, y' = (x + y)/sqrt2; (a + b s)/s = b + (a/2) s
        xa, xb, ya, yb = a[i], b[i], a[j], b[j]
        na, nb = list(a), list(b)
        na[i], nb[i] = xb - yb, (xa - ya)/2
        na[j], nb[j] = xb + yb, (xa + ya)/2
        out = tuple(na) + tuple(nb)
        assert all(x.denominator == 1 for x in out), ('not in Z[sqrt2]', p, out)
        return tuple(int(x) for x in out)
    tet = [(0, 0, 0, a, b, c) for a, b, c in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1))]           # sqrt2 (1,1,1): edge sqrt2*sqrt8 = 4
    octa = [(0, 0, 0, 2*e[0], 2*e[1], 2*e[2]) for e in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]
    bases = {'C': cube, 'T': tet, 'O': octa}
    SP = signed_perms(); T, L, seen = [], [], set()
    for lab, base in bases.items():
        variants = [base] + [[r45(ax, p) for p in base] for ax in range(3)]
        for var in variants:
            for M in SP:
                W = []
                for p in var:
                    a = M @ np.array(p[:3]); b = M @ np.array(p[3:]); W.append(tuple(a) + tuple(b))
                fl = lambda v: tuple(np.round(np.array(v[:3]) + np.array(v[3:])*2**.5, 9))
                key, Wc = canon(W, key=fl)
                if key in seen: continue
                seen.add(key); T.append(Wc); L.append(lab)
    E = np.zeros((6, 3, 2), np.int64)
    for k in range(3): E[k, k, 0] = 1; E[3 + k, k, 1] = 1
    from sympy import Matrix
    from sympy.matrices.normalforms import hermite_normal_form
    diffs = [list(map(int, v - W[0])) for W in T for v in W[1:]]
    H = hermite_normal_form(Matrix(diffs).T).T
    MB = np.array([list(map(int, H.row(i))) for i in range(H.rows) if any(H.row(i))], np.int64); assert len(MB) == 6
    return {'name': 'CTO', 'E': E, 'templates': T, 'labels': L, 'extra_steps': [], 'module_basis': MB}

# ---------------- hooks ----------------
def _ints(x): return x[..., 0]
def edge_dihedrals(P):
    """interior dihedral angle (degrees, rounded) of every edge of a rational piece (true metric of Z^3)"""
    N = _ints(P.N).astype(float); out = []
    for i, j in P.edges:
        f = [k for k in range(len(N)) if (_ints(P.N[k]) @ _ints(P.V[i]) == _ints(P.off[k])) and (_ints(P.N[k]) @ _ints(P.V[j]) == _ints(P.off[k]))]
        assert len(f) == 2
        n1, n2 = N[f[0]], N[f[1]]; c = -(n1 @ n2)/np.linalg.norm(n1)/np.linalg.norm(n2)
        out.append(int(round(math.degrees(math.acos(max(-1, min(1, c)))))))
    return out
def point_types(tor, X, plc, lamS, pw, w, cand):
    """for the point p = pw / w (integer vector pw), the placements of `cand` (list of (placement idx, lift idx)) containing it in the
    closed piece, with the type: 'I' interior, 'F' face interior, an angle in degrees (edge interior), 'V' a vertex. Exact integers."""
    out = []
    for r, li in cand:
        o, c = plc[r]; P = tor.P[o]; ap = _ints(X[c]) + _ints(lamS[li])
        g = w*_ints(P.off) - _ints(P.N) @ (pw - w*ap)
        if (g < 0).any(): continue
        z = np.where(g == 0)[0]
        if len(z) == 0: t = 'I'
        elif len(z) == 1: t = 'F'
        elif len(z) == 2:
            N = _ints(P.N).astype(float); n1, n2 = N[z[0]], N[z[1]]; cc = -(n1 @ n2)/np.linalg.norm(n1)/np.linalg.norm(n2)
            t = int(round(math.degrees(math.acos(max(-1, min(1, cc))))))
        else: t = 'V'
        out.append((r, li, t))
    return out
def segment_samples(tor, X, plc, lamS, a, b, near):
    """exact generic points of the open segment (a, b): midpoints between consecutive parameters where some facet plane of a nearby
    placement crosses the segment. Returns list of (pw, w) with p = pw / w."""
    ts = {Fr(0), Fr(1)}; d = b - a
    for r, li in near:
        o, c = plc[r]; P = tor.P[o]; ap = _ints(X[c]) + _ints(lamS[li])
        for n, off in zip(_ints(P.N), _ints(P.off)):
            den = int(n @ d)
            if den == 0: continue
            t = Fr(int(off - n @ (a - ap)), den)
            if 0 < t < 1: ts.add(t)
    ts = sorted(ts); out = []
    for t0, t1 in zip(ts, ts[1:]):
        t = (t0 + t1)/2; out.append((a*t.denominator + t.numerator*d, t.denominator))
    return out
def near_placements(tor, X, plc, lamS, centre, radius):
    Xf = _ints(X).astype(float); Lf = _ints(lamS).astype(float)
    rad = [np.linalg.norm(_ints(p.V).astype(float), axis=1).max() for p in tor.P]
    out = []
    for r, (o, c) in enumerate(plc):
        dd = np.linalg.norm(Xf[c][None] + Lf - centre[None], axis=1)
        for li in np.where(dd <= radius + rad[o] + 1e-9)[0]: out.append((r, int(li)))
    return out

class ComboHook:
    """require: some chosen piece at the origin class has, at a generic point of one of its edges, exactly the wedge combination
    `combo` round that point (dict: angle in degrees or 'F' -> count; the piece's own wedge included)."""
    def __init__(self, combo): self.combo = combo
    def __call__(self, tor, cl, X, plc, shifts, lamS, sol, pool):
        from pysat.card import CardEnc, EncType
        ys = []; self.ymap = {}; npts = 0
        for r0, (o0, c0) in enumerate(plc):
            if c0 != 0: continue
            P = tor.P[o0]; ap = _ints(X[c0])
            for (i, j) in P.edges:
                a = ap + _ints(P.V[i]); b = ap + _ints(P.V[j])
                cen = (a + b)/2.0; near = near_placements(tor, X, plc, lamS, cen, np.linalg.norm(b - a)/2)
                for pw, w in segment_samples(tor, X, plc, lamS, a, b, near):
                    npts += 1
                    types = point_types(tor, X, plc, lamS, pw, w, near)
                    groups = {}; dup = {}
                    for r, li, t in types:
                        lit = r + 1
                        if (r, 'any') in dup:                         # a second lift of the same placement: a copy variable
                            z = pool.id(('dup', r, li, npts)); sol.add_clause([-z, lit]); sol.add_clause([z, -lit]); lit = z
                        dup[(r, 'any')] = 1
                        groups.setdefault(t, []).append(lit)
                    want = dict(self.combo); bad = [l for t, ls in groups.items() if t not in want for l in ls]
                    if any(len(groups.get(t, [])) < k for t, k in want.items()): continue
                    y = pool.id(('y', r0, i, j, npts)); ys.append(y); self.ymap[y] = (r0, (i, j), [int(x) for x in pw], int(w))
                    sol.add_clause([-y, r0 + 1])
                    for l in bad: sol.add_clause([-y, -l])
                    for t, k in want.items():
                        ls = groups.get(t, [])
                        if not ls: continue
                        for cls in CardEnc.equals(lits=ls, bound=k, vpool=pool, encoding=EncType.seqcounter).clauses:
                            sol.add_clause(cls + [-y])
        if not ys: return {'points': npts, 'candidates': 0, 'impossible': 'no edge point of an origin piece admits the combination'}
        sol.add_clause(ys)
        return {'points': npts, 'candidates': len(ys)}
    def witness(self, model):
        s = set(l for l in model if l > 0)
        return [self.ymap[y] for y in self.ymap if y in s][:3]

class NotWholeHook:
    """require: a chosen piece of label `lab` at the origin class that is not, with the 11 others at its apex, a whole TRD (in either
    TRD orientation of the frame)."""
    def __init__(self, spec, lab='Z'): self.spec, self.lab = spec, lab
    def __call__(self, tor, cl, X, plc, shifts, lamS, sol, pool):
        idx = {(o, c): r for r, (o, c) in enumerate(plc)}; ys = []
        for o0 in range(len(tor.P)):
            if tor.labels[o0] != self.lab or (o0, 0) not in idx: continue
            y = pool.id(('nw', o0)); ys.append(y); sol.add_clause([-y, idx[(o0, 0)] + 1])
            for trd in self.spec['trd_orients']:
                if o0 not in trd: continue
                others = [idx[(o, 0)] + 1 for o in trd if o != o0 and (o, 0) in idx]
                if len(others) < 11: continue           # that TRD cannot be whole here anyway
                sol.add_clause([-y] + [-l for l in others])
        if not ys: return {'impossible': 'no piece of that label at the origin'}
        sol.add_clause(ys); return {'candidates': len(ys)}
