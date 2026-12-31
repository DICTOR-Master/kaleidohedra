# Exact check of periodic tilings in the kit (integer corners, integer lattice); no floats.
# A family of compact convex pieces P_i + L tiles R^3 if the pieces are pairwise interior-disjoint modulo L
# (separating plane found exactly) and sum of volumes = covolume of L.
import os, sys, json, itertools
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from geom import hull, edges, vol, dot, sub, cross

def lattice(h):
    a, b, c, d, e, f = h
    return [(a, d, e), (0, b, f), (0, 0, c)]
def det(M):
    (a, b, c), (d, e, f), (g, h, i) = M
    return a*(e*i-f*h) - b*(d*i-f*g) + c*(d*h-e*g)
def congruent(P, Q):
    P = [tuple(p) for p in P]; Q = [tuple(q) for q in Q]
    if len(P) != len(Q): return None
    d2 = lambda a, b: dot(sub(a, b), sub(a, b))
    n = len(P)
    def ext(m):
        k = len(m)
        if k == n: return m
        for j in range(n):
            if j in m: continue
            if all(d2(P[k], P[i]) == d2(Q[j], Q[m[i]]) for i in range(k)):
                r = ext(m + [j])
                if r: return r
        return None
    m = ext([])
    if not m: return None
    # orientation: sign of det on a non-degenerate triple
    for i, j, k in itertools.combinations(range(1, n), 3):
        a = det([sub(P[i], P[0]), sub(P[j], P[0]), sub(P[k], P[0])])
        if a:
            b = det([sub(Q[m[i]], Q[m[0]]), sub(Q[m[j]], Q[m[0]]), sub(Q[m[k]], Q[m[0]])])
            return 'direct' if a * b > 0 else 'mirror'
def separated(P, Q):
    VP, FP = hull(P); VQ, FQ = hull(Q)
    EP = edges(VP, FP); EQ = edges(VQ, FQ)
    cands = [n for n, d, vs in FP] + [n for n, d, vs in FQ]
    for e1 in EP:
        for e2 in EQ:
            c = cross(sub(*e1), sub(*e2))
            if c != (0, 0, 0): cands.append(c)
    for n in cands:
        a = [dot(n, p) for p in VP]; b = [dot(n, q) for q in VQ]
        if max(a) <= min(b) or max(b) <= min(a): return True
    return False
def tvecs(h, ext=30):
    a, b, c, d, e, f = h
    for t0 in range(-ext//a-1, ext//a+2):
        y0 = t0*d
        for t1 in range((-ext-y0)//b-1, (ext-y0)//b+2):
            z0 = t0*e + t1*f
            for t2 in range((-ext-z0)//c-1, (ext-z0)//c+2):
                yield (t0, t1, t2)
def check(pieces, refs, h):
    L = lattice(h); cov = abs(det(L))
    tot = Fr(0); kinds = []
    for name, P in pieces:
        V, F = hull(P); tot += vol(V, F)
        kinds.append((name, congruent(P, refs[name])))
    bad = []
    R = 4
    for i, (ni, Pi) in enumerate(pieces):
        for j, (nj, Pj) in enumerate(pieces):
            for t in tvecs(h):
                if i > j or (i == j and t == (0, 0, 0)): continue
                s = tuple(sum(t[k]*L[k][x] for k in range(3)) for x in range(3))
                Q = [tuple(p[x] + s[x] for x in range(3)) for p in Pj]
                # bounding-box prefilter (exact)
                if any(max(p[x] for p in Pi) <= min(q[x] for q in Q) or max(q[x] for q in Q) <= min(p[x] for p in Pi) for x in range(3)):
                    continue
                if not separated(Pi, Q): bad.append((i, j, t))
    return dict(volume=tot, covolume=cov, kinds=kinds, overlaps=bad[:5], n_overlaps=len(bad), ok=(tot == cov and not bad and all(k[1] for k in kinds)))

if __name__ == '__main__':
    S = json.load(open(sys.argv[1])); refs = {s['id']: s['corners'] for s in S}
    for s in S:
        for key in ('filling', 'face_to_face_filling'):
            T = s.get(key)
            if not T: continue
            r = check([(s['id'], c) for c in T['copies']], refs, T['sublattice_hnf'])
            print(s['id'], key, 'copies', len(T['copies']), 'vol', r['volume'], 'covol', r['covolume'], 'overlaps', r['n_overlaps'],
                  'kinds', sorted(set(k for _, k in r['kinds'])), 'OK' if r['ok'] else 'FAIL', flush=True)
    for p in json.load(open(sys.argv[2])):
        r = check([(n, c) for n, c in p['copies']], refs, p['sublattice_hnf'])
        print('pair', p['pair'], 'vol', r['volume'], 'covol', r['covolume'], 'overlaps', r['n_overlaps'], 'kinds', r['kinds'],
              'OK' if r['ok'] else 'FAIL', flush=True)
