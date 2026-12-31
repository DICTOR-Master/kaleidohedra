"""Exact decision of every grid survivor of gridscan.py (DICTO's huge.py survey, regenerated).
For each kept candidate (lattice corners U/2, rational metric M):
  * exact rhombohedral (8-V) test: edges v+w, v-w, 2u of equal length and equal |cos|  (Fractions);
  * the six dihedral angles exactly: cos^2 is rational; an angle is a rational multiple of pi iff
    cos^2 in {0, 1/4, 1/2, 3/4, 1} (Niven: 2cos(2t) = 4cos^2 - 2 is then a rational algebraic integer);
  * all angles rational: the tetrahedron T has rational dihedral angles, so it is in the KKPR list (Theorem 1.8):
    matched against Table 3 and family 2 (multiset of opposite-edge pairs);
  * some angle irrational: EXACT edge test.  Every k with sum k_f theta_f <= 2 pi - theta_e is enumerated (floats only
    to enumerate, margin 1e-7); each candidate identity theta_e + sum k_f theta_f + m pi = 2 pi is checked exactly by
    e^{i(theta_e + sum k theta)} = (-1)^m in a multiquadratic field (mq.py).
Usage: python3 gridexact.py grid.jsonl kkpr.txt"""
import sys, os, json, itertools, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction as F
from mq import MQ, cmul, cpow
from rational import parse_table

def Hm(c): return [[F(1), F(1, 2), F(0)], [F(1, 2), F(1), F(0)], [F(0), F(0), F(c)]]
def Dg(a, b, c): return [[F(a), 0, 0], [0, F(b), 0], [0, 0, F(c)]]
MET = {'cubic': Dg(1, 1, 1), 'hex 1': Hm(1), 'hex 8/3': Hm(F(8, 3)), 'hex 3/2': Hm(F(3, 2)), 'hex 3': Hm(3), 'hex 3/4': Hm(F(3, 4)),
       'tet 2': Dg(1, 1, 2), 'tet 1/2': Dg(1, 1, F(1, 2)), 'tet 3': Dg(1, 1, 3), 'ortho 1 2 3': Dg(1, 2, 3)}

def inv3(A):
    a, b, c = A[0]; d, e, f = A[1]; g, h, i = A[2]
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    adj = [[e * i - f * h, c * h - b * i, b * f - c * e], [f * g - d * i, a * i - c * g, c * d - a * f], [d * h - e * g, b * g - a * h, a * e - b * d]]
    return [[x / det for x in r] for r in adj]
def mv(A, x): return [sum(A[i][j] * x[j] for j in range(3)) for i in range(3)]
def ip(x, M, y): return sum(x[i] * M[i][j] * y[j] for i in range(3) for j in range(3))

def shape(nm, U):
    M = MET[nm]; Mi = inv3(M)
    u, v, w = [[F(x, 2) for x in r] for r in U]
    Qi = inv3([u, v, w])                       # columns = dual covectors a, b, c
    a = [Qi[i][0] for i in range(3)]; b = [Qi[i][1] for i in range(3)]; c = [Qi[i][2] for i in range(3)]
    add = lambda *xs: [sum(t) for t in zip(*xs)]; neg = lambda x: [-t for t in x]
    n0 = add(a, b, c); n1 = add(neg(a), b, c); n2 = add(a, neg(b), c); n3 = add(a, b, neg(c))
    m = [n1, n2, n3, neg(n0)]
    cosT = {}                                    # oct angle theta at T face pair (i,j): cos theta = m_i.m_j/(|m_i||m_j|)
    for i, j in itertools.combinations(range(4), 2):
        d = ip(m[i], Mi, m[j]); c2 = d * d / (ip(m[i], Mi, m[i]) * ip(m[j], Mi, m[j]))
        cosT[(i + 1, j + 1)] = (1 if d > 0 else (-1 if d < 0 else 0), c2)
    rh = None
    for i in range(3):
        U0 = [u, v, w][i]; V0, W0 = [x for k, x in enumerate([u, v, w]) if k != i]
        e = [add(V0, W0), add(V0, neg(W0)), [2 * t for t in U0]]
        g = [[ip(x, M, y) for y in e] for x in e]
        if g[0][0] == g[1][1] == g[2][2] and abs(g[0][1]) == abs(g[0][2]) == abs(g[1][2]): rh = (i, g[0][0], abs(g[0][1]))
    return cosT, rh

RATC2 = {F(0): 90, F(1, 4): 60, F(1, 2): 45, F(3, 4): 30, F(1): 0}
def deg_if_rational(sg, c2):
    if c2 not in RATC2: return None
    t = RATC2[c2]
    return 90 if c2 == 0 else (t if sg > 0 else 180 - t)

def exact_edge_fail(angles):
    """angles: list of (sign, cos^2) distinct; returns list of indices whose edge test fails exactly"""
    th = [math.acos(s * math.sqrt(float(c2))) for s, c2 in angles]
    ex = [(MQ.sqrt(c2) * s, MQ.sqrt(1 - c2)) for s, c2 in angles]
    gens = list(range(len(angles)))
    fails = []
    for e in range(len(angles)):
        top = 2 * math.pi - th[e]; found = False
        def rec(i, s, ks):
            nonlocal found
            if found: return
            if i == len(gens):
                rem = top - s; m = round(rem / math.pi)
                if m >= 0 and abs(rem - m * math.pi) < 1e-7:
                    z = ex[e]
                    for f, k in enumerate(ks): z = cmul(z, cpow(ex[f], k))
                    tgt = 1 if m % 2 == 0 else -1
                    if (z[0] - MQ.rat(tgt)).iszero() and z[1].iszero(): found = True
                return
            k = 0
            while s + k * th[gens[i]] <= top + 1e-7:
                rec(i + 1, s + k * th[gens[i]], ks + [k]); k += 1
        rec(0, 0.0, [])
        if not found: fails.append(e)
    return fails

if __name__ == '__main__':
    K = []
    for line in open(sys.argv[1]): K += json.loads(line)['keep']
    T3 = parse_table(sys.argv[2])
    pairkey = lambda al: tuple(sorted(tuple(sorted(p)) for p in al))
    KK = {}
    for N, a in T3:
        al = [F(180 * x, N) for x in a]
        KK.setdefault(pairkey([(al[0], al[1]), (al[2], al[3]), (al[4], al[5])]), []).append('sporadic N=%d %s' % (N, a))
    KK.setdefault(pairkey([(F(105), F(75)), (F(75), F(75)), (F(45), F(45))]), []).append('family 2 at x = pi/4 (shape Y)')
    print('candidates', len(K))
    rh_ok = rh_bad = 0; groups = {}
    for nm, U, an, r in K:
        cosT, rh = shape(nm, U)
        if r is not None:
            if rh: rh_ok += 1
            else: rh_bad += 1
            continue
        assert rh is None, ('exactly rhombohedral but float test said no', nm, U)
        pairs = [((1, 2), (3, 4)), ((1, 3), (2, 4)), ((1, 4), (2, 3))]
        degs = {k: deg_if_rational(*v) for k, v in cosT.items()}
        if all(d is not None for d in degs.values()):
            al = [(F(180 - degs[p]), F(180 - degs[q])) for p, q in pairs]      # T angles alpha = 180 - theta
            pk = pairkey(al)
            verdict = 'ALL RATIONAL: T angle pairs %s -> %s' % ([tuple(map(str, x)) for x in pk], KK.get(pk, ['NOT IN KKPR LIST (error)']))
        else:
            dist = sorted(set(cosT.values()))
            f = exact_edge_fail(dist)
            show = lambda sc: str(deg_if_rational(*sc)) if deg_if_rational(*sc) is not None else 'acos(%s%s)' % ('-' if sc[0] < 0 else '', 'sqrt(%s)' % sc[1])
            verdict = ('irrational angle; EXACT EDGE TEST FAILS at %s' % [show(dist[i]) for i in f]) if f else 'irrational angle; exact edge test PASSES (needs corner argument)'
            pk = tuple(dist)
        g = groups.setdefault((verdict, pk), [])
        g.append((nm, U))
    print('rhombohedral by the kit test:', rh_ok + rh_bad, '| confirmed exactly:', rh_ok, '| not confirmed:', rh_bad)
    print('non-rhombohedral survivors: %d, in %d angle classes' % (sum(len(g) for g in groups.values()), len(groups)))
    for (v, pk), g in sorted(groups.items(), key=lambda t: t[0][0]):
        print('-', v, '| copies', len(g), '| e.g.', g[0][0], g[0][1])
