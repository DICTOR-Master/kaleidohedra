"""NUMERICAL ONLY (search, not proof): the corner search of gxcorner.py run with 50-digit floats (mpmath), for the
rational-angle survivors that have no corners in a multiquadratic field: the 28 sporadic KKPR tetrahedra left by the
counting tests of rational.py (X and T0 are settled exactly elsewhere) and shape Y (family 2 at x = pi/4).
The octahedron is built from the tetrahedron's dihedral angles: outer unit normals nu_k with nu_k . nu_l = -cos(alpha),
areas from the kernel of the Gram matrix, m_k = A_k nu_k, n1..n3 = m1..m3, n0 = -m4, dual basis a = (n0-n1)/2, ...,
corners u, v, w = the basis dual to (a, b, c).
Usage: python3 numcorners.py kkpr.txt I0 I1 [CORNERS] [CAP]  (survivor indices I0..I1-1; index 0 = Y; I0 = -1: controls)"""
import sys, os, math, time, itertools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mpmath as mp
mp.mp.dps = 50
import gxcorner as X
from rational import parse_table, tests

TOL = mp.mpf(10) ** -30
class Fl:
    __slots__ = ('x',)
    def __init__(s, x): s.x = mp.mpf(x)
    @staticmethod
    def rat(q): return Fl(mp.mpf(q.numerator) / q.denominator if hasattr(q, 'numerator') else q)
    @staticmethod
    def sqrt(q): return Fl(mp.sqrt(q if not hasattr(q, 'numerator') else mp.mpf(q.numerator) / q.denominator))
    def __add__(s, o): return Fl(s.x + (o.x if isinstance(o, Fl) else o))
    __radd__ = __add__
    def __neg__(s): return Fl(-s.x)
    def __sub__(s, o): return Fl(s.x - (o.x if isinstance(o, Fl) else o))
    def __mul__(s, o): return Fl(s.x * (o.x if isinstance(o, Fl) else o))
    __rmul__ = __mul__
    def iszero(s): return abs(s.x) < TOL
    def isrational(s): return True
    def f(s): return float(s.x)

def fsign(x): return 0 if abs(x.x) < TOL else (1 if x.x > 0 else -1)
def funit(u):
    n = mp.sqrt(sum(c.x ** 2 for c in u)); return tuple(Fl(c.x / n) for c in u)
def fkey(u): return tuple(int(mp.nint(c.x * 10 ** 20)) for c in u)
X.sign = fsign; X.unit = funit; X.vkey = fkey
X.Z = Fl(0); X.ONE = Fl(1); X.PI = X.Angle(Fl(-1), Fl(0), math.pi)
import mq; mq.MQ = Fl
X.MQ = Fl

def octa_from_T(al):
    """al = (a12, a34, a13, a24, a14, a23) in radians, used as the Gram entries G_ij = -cos a_ij (the convention under
    which all 59 rows of KKPR Table 3 have Gram determinant 0 exactly, rational.py)"""
    a12, a34, a13, a24, a14, a23 = al
    A = {(1, 2): a12, (3, 4): a34, (1, 3): a13, (2, 4): a24, (1, 4): a14, (2, 3): a23}
    G = mp.matrix(4, 4)
    for k in range(4):
        G[k, k] = 1
    for (k, l), a in A.items(): G[k - 1, l - 1] = G[l - 1, k - 1] = -mp.cos(a)
    E, Vc = mp.eigsy(G)
    i0 = min(range(4), key=lambda i: abs(E[i])); assert abs(E[i0]) < mp.mpf(10) ** -40
    ar = [Vc[k, i0] for k in range(4)]
    if ar[0] < 0: ar = [-x for x in ar]
    assert all(x > 0 for x in ar), 'not a tetrahedron'
    # unit normals: Cholesky of the leading 3x3 block
    L = mp.cholesky(mp.matrix([[G[i, j] for j in range(3)] for i in range(3)]))
    nu = [mp.matrix([L[i, 0], L[i, 1], L[i, 2]]) for i in range(3)]
    nu.append(-(ar[0] * nu[0] + ar[1] * nu[1] + ar[2] * nu[2]) / ar[3])
    m = [ar[k] * nu[k] for k in range(4)]
    n0, n1, n2, n3 = -m[3], m[0], m[1], m[2]
    a, b, c = (n0 - n1) / 2, (n0 - n2) / 2, (n0 - n3) / 2
    M = mp.matrix([[a[i] for i in range(3)], [b[i] for i in range(3)], [c[i] for i in range(3)]])
    Mi = M ** -1                         # columns: u, v, w with a.u = 1 etc.
    return [tuple(Fl(Mi[i, j]) for i in range(3)) for j in range(3)]

if __name__ == '__main__':
    T3 = parse_table(sys.argv[1]); I0, I1 = int(sys.argv[2]), int(sys.argv[3])
    surv = [('Y = family 2 at pi/4', 180, (105, 75, 75, 75, 45, 45))]
    if I0 < 0: surv = [('control 8-V at 60 deg (Hill x = pi/4)', 180, (90, 90, 90, 60, 45, 45)), ('control 8-V at 90 deg (Hill x = pi/3)', 180, (90, 90, 60, 60, 60, 60))]; I0 = 0
    for N, a in T3:
        th, Om, ef, cf = tests(N, a)
        if not ef and not cf and (N, a) not in ((12, (3, 4, 3, 4, 6, 8)), (12, (3, 6, 4, 6, 4, 6))):
            surv.append(('sporadic', N, a))
    for idx in range(I0, min(I1, len(surv))):
        nm, N, a = surv[idx]; t0 = time.time()
        u, v, w = octa_from_T([mp.pi * x / N for x in a])
        C, faces = X.octa(u, v, w); G, angles = X.germs_of(C, faces)
        degs = sorted(round(A.v * 180 / math.pi, 6) for A in angles)
        res = []
        for p in (sys.argv[4].split(',') if len(sys.argv) > 4 else ('u+', 'v+', 'w+')):
            out = X.search(G, angles, [X.start_piece(G[p])], cap=int(sys.argv[5]) if len(sys.argv) > 5 else 4000, keep=False)
            res.append('%s(%.1f deg): %s c%d f%d' % (p, X.solid_angle(G[p], angles) * 180 / math.pi, out['status'], len(out['complete']), len(out['flex'])))
        dead = any(': done c0 f0' in r for r in res)
        print('[%d] %s N=%d alpha=%s | oct angles %s | %s | %s | %.0fs' % (idx, nm, N, a, degs, ' ; '.join(res),
              'NUMERICALLY REFUTED (a corner with no surround)' if dead else 'not refuted numerically', time.time() - t0), flush=True)
