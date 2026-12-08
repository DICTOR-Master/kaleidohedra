# DICTO · dictospheres.com — replay of the Lean census algorithm for the two close-packed cells (keyed stackings entry,
# DICTO 9 Dec 2026). With Claude (Anthropic). Candidate isometries from corner triples (pi0, pi1, pi2) and a sign eps:
# L = [a | b | eps Gi(a x b)] [u1 | u2 | Gi(u1 x u2)]^-1, T = c_pi0 - L h0; valid when L^T G L = G and every corner of g goes to a
# corner of f. Far side: n_f.T > d_f. Must reproduce exact_key.py: 1368 placements, 936 tilted, 432 untilted = real; key P+D
# admits exactly the 432. Also: near-side candidates and a witness point per face; keyed symmetry groups; closure.
import sys, os, itertools
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): from metal_data import DATA, G, gdot, sub, add, cross, dot, mv
Gi = (Fr(1), Fr(1, 3), Fr(3, 2))
def gi(v): return tuple(Gi[i] * v[i] for i in range(3))
def cols(a, b, c): return tuple(tuple((a, b, c)[j][i] for j in range(3)) for i in range(3))
def mm(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def tp(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))
def det(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
                    + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def inv(M):
    d = det(M)
    return tuple(tuple((M[(j + 1) % 3][(i + 1) % 3] * M[(j + 2) % 3][(i + 2) % 3] - M[(j + 1) % 3][(i + 2) % 3] * M[(j + 2) % 3][(i + 1) % 3]) / d
                       for j in range(3)) for i in range(3))
GM = ((G[0], 0, 0), (0, G[1], 0), (0, 0, G[2]))
I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
def isG(L): return mm(tp(L), mm(GM, L)) == GM
def cands(A, fi, B, gi_, near=False):
    CA, FA = DATA[A]; CB, FB = DATA[B]
    f = [CA[i] for i in FA[fi]['idx']]; h = [CB[i] for i in FB[gi_]['idx']]; n = len(f)
    if len(h) != n: return []
    u1, u2 = sub(h[1], h[0]), sub(h[2], h[0]); Cinv = inv(cols(u1, u2, gi(cross(u1, u2))))
    nu = FA[fi]['nu']; nf = tuple(G[i] * nu[i] for i in range(3)); df = gdot(nu, nu) / 2
    out = []
    for p0, p1, p2 in itertools.product(range(n), repeat=3):
        a, b = sub(f[p1], f[p0]), sub(f[p2], f[p0])
        if gdot(a, a) != gdot(u1, u1) or gdot(b, b) != gdot(u2, u2) or gdot(a, b) != gdot(u1, u2): continue
        for eps in (1, -1):
            L = mm(cols(a, b, tuple(eps * x for x in gi(cross(a, b)))), Cinv)
            if not isG(L): continue
            T = sub(f[p0], mv(L, h[0]))
            img = [add(mv(L, x), T) for x in h]
            if not all(x in f for x in img): continue
            far = dot(nf, T) > df
            if far != (not near): continue
            corr = [f.index(x) for x in img]
            out.append({'A': A, 'f': fi, 'B': B, 'g': gi_, 'L': L, 'T': T, 'corr': corr})
    return out
EZ = (0, 0, 1)
def tilted(p): return mv(p['L'], EZ) not in ((0, 0, 1), (0, 0, -1))
def fits(p):
    fa = DATA[p['A']][1][p['f']]; fb = DATA[p['B']][1][p['g']]; corr = p['corr']
    if (fa['cls'] == 'rdIn') != (fb['cls'] == 'rdIn'): return False
    if fa['cls'] == 'rdIn':
        img = {frozenset((corr[e], corr[(e + 1) % 4])) for e in fb['edges']}
        if img != {frozenset((e, (e + 1) % 4)) for e in fa['edges']}: return False
    da, db = 'dot' in fa, 'dot' in fb
    if da != db: return False
    if da and corr[fb['dot']] != (fa['dot'] + 2) % 4: return False
    return True
if __name__ == '__main__':
    ALL = []; NEAR = []
    for A, B in itertools.product(('RD', 'TRD'), repeat=2):
        for fi in range(12):
            for g in range(12): ALL += cands(A, fi, B, g); NEAR += cands(A, fi, B, g, near=True)
    adm = [p for p in ALL if fits(p)]
    print('placements', len(ALL), 'tilted', sum(map(tilted, ALL)), 'untilted', sum(not tilted(p) for p in ALL), 'near-side', len(NEAR))
    print('admitted by edge pair + dot', len(adm), 'tilted admitted', sum(map(tilted, adm)))
    # witness for near side: centroid of f moved toward the atom
    def strict(kind, x):
        C, F = DATA[kind]
        return all(2 * gdot(d['nu'], x) < gdot(d['nu'], d['nu']) for d in F)
    bad = 0
    for p in NEAR:
        CA, FA = DATA[p['A']]; f = [CA[i] for i in FA[p['f']]['idx']]
        c = tuple(sum(x[i] for x in f) / len(f) for i in range(3)); w = tuple(c[i] - Fr(1, 100) * FA[p['f']]['nu'][i] for i in range(3))
        Linv = mm(((Gi[0], 0, 0), (0, Gi[1], 0), (0, 0, Gi[2])), mm(tp(p['L']), GM))
        y = mv(Linv, sub(w, p['T']))
        if not (strict(p['A'], w) and strict(p['B'], y)): bad += 1
    print('near-side candidates without witness (t = 1/100):', bad)
    print('FINAL ok' if (len(ALL), sum(map(tilted, ALL)), len(adm), sum(map(tilted, adm)), bad) == (1368, 936, 432, 0, 0) else 'FINAL FAIL')
