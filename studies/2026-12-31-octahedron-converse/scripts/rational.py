"""Step 2-3 (exact): affine octahedra whose tetrahedron T has all six dihedral angles rational (in units of pi).
Source of the list: Kedlaya, Kolpakov, Poonen, Rubinstein, Space vectors forming rational angles, arXiv:2011.14232,
Theorem 1.8 (two 1-parameter families and the 59 sporadic tetrahedra of Table 3, angle order
(a12, a34, a13, a24, a14, a23), units pi/N).  Table 3 is parsed from the paper's text (argument 1) and checked against
their data file sporadics_genuine_tetrahedra.txt (argument 2) and by the exact Gram determinant (cyclotomic arithmetic).

Octahedron angles: theta = pi - alpha on the corresponding edge.  Opposite T-edge pairs (12,34), (13,24), (14,23) are
the three edge classes of the octahedron; the octahedron corner pair P misses the pair P: its four edges carry the other
four angles, so its solid angle is  Omega_P = sum of those four theta - 2 pi.

Tests (all exact, integer arithmetic in units of pi/N):
  EDGE:   for each value theta_e:  2N - theta_e = sum k_f theta_f + m N  with integers k_f, m >= 0.
  CORNER: for each corner pair P:  4N - Omega_P = sum n_Q Omega_Q + sum k_f (2 theta_f) + h (2N), all >= 0
          (solid angles in units of pi/N with the full sphere = 4N).
Run: python3 rational.py kkpr.txt sporadics_genuine_tetrahedra.txt"""
import re, sys, itertools
from fractions import Fraction as F
from sympy import symbols, Poly, cyclotomic_poly, Rational, expand, Matrix, rem

def parse_table(path):
    L = open(path).read().splitlines()
    i0 = next(i for i, l in enumerate(L) if 'as multiples of' in l and 'N' in l)
    i1 = next(i for i in range(i0, len(L)) if 'Table 3. The 59 sporadic' in L[i])
    out = []; N = None
    for l in L[i0 + 1:i1]:
        m = re.match(r'\s*(\d+)\s*\(', l)
        if m: N = int(m.group(1))
        for t in re.findall(r'\((\d+(?:\s*,\s*\d+){5})\)', l):
            out.append((N, tuple(int(x) for x in t.split(','))))
    return out

def parse_data(path):
    s = open(path).read()
    return [tuple(int(x) for x in t.split(',')) for t in re.findall(r'\[(\d+(?:,\d+){6})\]', s)]

z = symbols('z')
def gram_zero(N, a):
    """exact: det [[1, -cos alpha_ij]] = 0, with cos(pi k/N) = (z^k + z^-k)/2, z a primitive 2N-th root of unity"""
    a12, a34, a13, a24, a14, a23 = a
    c = lambda k: (z**k + z**(2 * N - k)) / 2          # z^-k = z^(2N-k)
    G = Matrix([[1, -c(a12), -c(a13), -c(a14)], [-c(a12), 1, -c(a23), -c(a24)],
                [-c(a13), -c(a23), 1, -c(a34)], [-c(a14), -c(a24), -c(a34), 1]])
    d = Poly(expand(G.det()), z)
    r = d.rem(Poly(cyclotomic_poly(2 * N, z), z))
    return r.is_zero

def reach(vals, top):
    """set of sums <= top of nonneg integer combinations of vals"""
    ok = [False] * (top + 1); ok[0] = True
    for s in range(top + 1):
        if ok[s]:
            for v in vals:
                if s + v <= top: ok[s + v] = True
    return ok

def tests(N, alpha):
    th = [N - x for x in alpha]                       # octahedron angles, units pi/N
    pairs = [(0, 1), (2, 3), (4, 5)]
    edge_fail = []
    R = reach(set(th) | {N}, 2 * N)
    for t in sorted(set(th)):
        if not R[2 * N - t]: edge_fail.append(t)
    Om = []
    for P in pairs:
        others = [th[i] for i in range(6) if i not in P]
        Om.append(sum(others) - 2 * N)
    Rc = reach(set(Om) | {2 * t for t in th} | {2 * N}, 4 * N)
    corner_fail = [k for k, o in enumerate(Om) if not Rc[4 * N - o]]
    return th, Om, edge_fail, corner_fail

if __name__ == '__main__':
    T = parse_table(sys.argv[1]); D = parse_data(sys.argv[2])
    print('Table 3 entries parsed:', len(T), '| data-file entries:', len(D))
    assert len(T) == 59
    key = lambda N, a: (N, tuple(sorted(a)))
    tk = sorted(key(N, a) for N, a in T); dk = sorted(key(r[0], r[1:]) for r in D)
    print('multisets of angles agree with the data file:', tk == dk)
    allzero = all(gram_zero(N, a) for N, a in T)
    print('exact Gram determinant zero for all 59:', allzero)
    assert allzero
    passed = []
    for N, a in T:
        th, Om, ef, cf = tests(N, a)
        deg = lambda u: F(180 * u, N)
        st = 'EDGE FAILS at ' + ','.join(str(deg(t)) for t in ef) if ef else ('CORNER FAILS' if cf else 'passes edge+corner counts')
        print('N=%2d alpha=%s | oct angles (deg) %s | corner solid angles (deg excess) %s | %s' % (
            N, a, [str(deg(t)) for t in th], [str(deg(o)) for o in Om], st))
        if not ef and not cf: passed.append((N, a))
    print('sporadic survivors of the edge and corner counts:', len(passed))
    for p in passed: print('   ', p)
