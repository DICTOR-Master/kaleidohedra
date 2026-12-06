# Shared pieces for the C60-proportioned heptahedra study (6 Dec 2026). With Claude (Anthropic).
# The pentakis dodecahedron whose 60 #126 heptahedra, one per face, carry the C60 bond ratio 6-5 / 6-6 = 1.45 / 1.39 when atoms sit at
# the centres of the heptahedra's hexagon faces (DICTO 6 Dec: "how would the heptahedra be if they copied the atomic dimensions";
# studies/2026-12-06-atomic-correlation, last section).
# EXACT: the field Q(sqrt 5) (class Q5, a + b sqrt 5 with rational a, b; sign decided exactly). The dodecahedron as in that study,
# corners (+-1, +-1, +-1) and the cyclic (0, +-1/phi, +-phi), scaled by phi/2 to edge 1 (the app's scale); a face's apex P = t c, c
# the face centre, so t = a / inradius; every corner of the solid and of its pieces lies in Q(sqrt 5)^3 for rational-in-Q(sqrt 5) t.
# DOUBLE: the same solid, tetrahedra, the #126 cut, flips, shell copies and LP overlap depth (as pdh_common.py of
# studies/2026-12-06-pentagonal-hexecontahedron-heptahedra), the regular dodecahedron (t = 1) as control.
import itertools
from fractions import Fraction as Fr
import numpy as np

class Q5:
    """a + b sqrt 5, a and b rational."""
    __slots__ = ('a', 'b')
    def __init__(s, a=0, b=0): s.a, s.b = Fr(a), Fr(b)
    @staticmethod
    def of(x): return x if isinstance(x, Q5) else Q5(x)
    def __add__(s, o): o = Q5.of(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): return s + (-Q5.of(o))
    def __rsub__(s, o): return Q5.of(o) - s
    def __mul__(s, o): o = Q5.of(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s): n = s.a * s.a - 5 * s.b * s.b; return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * Q5.of(o).inv()
    def __rtruediv__(s, o): return Q5.of(o) * s.inv()
    def sign(s):
        """Exact sign of a + b sqrt 5."""
        if s.b == 0: return (s.a > 0) - (s.a < 0)
        if s.a == 0: return (s.b > 0) - (s.b < 0)
        if (s.a > 0) == (s.b > 0): return 1 if s.a > 0 else -1
        # opposite signs: compare a^2 with 5 b^2
        big = s.a * s.a - 5 * s.b * s.b
        return (1 if s.a > 0 else -1) * ((big > 0) - (big < 0))
    def __eq__(s, o): o = Q5.of(o); return s.a == o.a and s.b == o.b
    def __lt__(s, o): return (s - o).sign() < 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __hash__(s): return hash((s.a, s.b))
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
    def __repr__(s): return f'{s.a} + {s.b} sqrt5' if s.b else f'{s.a}'

S5 = Q5(0, 1); PHI = (1 + S5) / 2; HALF_PHI = PHI / 2
def vsub(a, b): return tuple(x - y for x, y in zip(a, b))
def vadd(a, b): return tuple(x + y for x, y in zip(a, b))
def vdot(a, b): return sum((x * y for x, y in zip(a, b)), Q5())
def vcross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def vscale(t, a): return tuple(t * x for x in a)
def d2(a, b): d = vsub(a, b); return vdot(d, d)
def det3(a, b, c): return vdot(a, vcross(b, c))
def vf(a): return np.array([float(x) for x in a])

def dodecahedron_exact():
    """The 20 corners (edge 1, exact) and the 12 faces as index cycles wound counter-clockwise seen from outside (exact orientation)."""
    ip = PHI - 1                                                   # 1/phi
    raw = [tuple(Q5(x) for x in s) for s in itertools.product((1, -1), repeat=3)]
    for s1 in (1, -1):
        for s2 in (1, -1):
            raw += [(Q5(0), s1 * ip, s2 * PHI), (s1 * ip, s2 * PHI, Q5(0)), (s2 * PHI, Q5(0), s1 * ip)]
    V = [vscale(HALF_PHI, v) for v in raw]
    e2 = min((d2(V[i], V[j]) for i in range(20) for j in range(i)), key=float)
    assert e2 == 1, e2
    # faces: the 12 sets of five corners on a common plane (from the hull in double), then checked exactly: coplanar, edges of length 1,
    # wound counter-clockwise seen from outside (exact sign)
    Vf = np.array([vf(v) for v in V]); h = ConvexHull(Vf); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 6)), set()).update(s)
    faces = []
    for idx in pl.values():
        idx = list(idx); c = Vf[idx].mean(0); n = c / np.linalg.norm(c); e1 = Vf[idx[0]] - c; e2 = np.cross(n, e1)
        f = sorted(idx, key=lambda i: np.arctan2((Vf[i] - c) @ e2, (Vf[i] - c) @ e1))
        assert len(f) == 5 and all(d2(V[f[k]], V[f[(k + 1) % 5]]) == 1 for k in range(5))
        assert all(det3(vsub(V[f[1]], V[f[0]]), vsub(V[f[2]], V[f[0]]), vsub(V[f[k]], V[f[0]])) == 0 for k in (3, 4))
        cc = face_centre(V, f); nn = vcross(vsub(V[f[1]], V[f[0]]), vsub(V[f[2]], V[f[0]]))
        assert vdot(nn, cc).sign() > 0
        faces.append([int(i) for i in f])
    faces.sort(key=lambda f: tuple(-vf(face_centre(V, f))))
    assert len(faces) == 12, len(faces)
    return V, faces

def face_centre(V, f): return vscale(Q5(Fr(1, len(f))), tuple(sum((V[k][x] for k in f), Q5()) for x in range(3)))

def pentakis_exact(t):
    """The pentakis dodecahedron with apexes P_f = t c_f (exact): corners (20 dodecahedron corners, then the 12 apexes in face order),
    60 triangles (P_f, v_i, v_i+1) wound outward, and for each triangle its face index and edge position."""
    V, F = dodecahedron_exact()
    P = [vscale(t, face_centre(V, f)) for f in F]
    W = V + P; tris = []
    for fi, f in enumerate(F):
        for k in range(5): tris.append(dict(face=fi, k=k, idx=(20 + fi, f[k], f[(k + 1) % 5])))
    return W, F, tris

def tets_exact(t):
    """The 60 tetrahedra (O, A, a, b) of the pentakis dodecahedron: A the apex of a face, ab one of its dodecahedron edges."""
    W, F, tris = pentakis_exact(t); O = (Q5(), Q5(), Q5())
    return [dict(face=r['face'], k=r['k'], T=[O] + [W[i] for i in r['idx']]) for r in tris]

def cut_exact(T):
    """#126: corners O and (2/3) X_i + (1/3) X_j (X_i an outer corner, X_j any other corner): 10 corners."""
    return [T[0]] + [vadd(vscale(Q5(Fr(2, 3)), T[x]), vscale(Q5(Fr(1, 3)), T[y])) for x in (1, 2, 3) for y in range(4) if y != x]

# The apex of the build: real C60 bond ratio (6-5 / 6-6 = 1.45 / 1.39); closed form t = (3 - phi) * 139 / 145 (derived and checked in
# c60_hepta.py: the 6-5 bond does not depend on t, the 6-6 bond is t times its value at t = 1, and the ratio at t = 1 is 3 - phi).
RATIO = Fr(145, 139)
T_C60 = (3 - PHI) * Q5(Fr(139, 145))

# ---------------- double precision ----------------
from scipy.spatial import ConvexHull
from scipy.optimize import linprog

def tets_pk(t=None):
    """The 60 tetrahedra in double (edge 1), in tets_exact's order."""
    t = T_C60 if t is None else t
    return [np.array([vf(v) for v in r['T']]) for r in tets_exact(t)]

def tets_dodecahedron():
    """Control: the regular dodecahedron (t = 1), edge 1, cut from its centre into 60 tetrahedra (O, face centre, a, b)."""
    return tets_pk(Q5(1))

def cut(T, r=1 / 3):
    return np.array([T[0]] + [(1 - r) * T[x] + r * T[y] for x in (1, 2, 3) for y in range(4) if y != x])

def flip(T):
    """The piece's point reflection through the centre of its parallelepiped (edges (2/3)(X - O)): turned over onto its hexagon."""
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)

def shell_copies(core, seen=None):
    """DICTO's shell rule: each piece's copies moved by (2/3)(X - centre corner) for its three cut corners X; duplicates removed."""
    seen = seen if seen is not None else {tuple(np.round(T.ravel(), 7)) for T in core}; new = []
    for T in core:
        for x in (1, 2, 3):
            U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
            if k not in seen: seen.add(k); new.append(U)
    return new

def depth(A, B):
    """Largest ball radius inside both convex hulls (0 when they do not overlap): the LP overlap depth."""
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
