"""Fable area 6, part 2: the edge test. In a filling of space by congruent copies of a convex polyhedron (mirror images
allowed, faces need not meet whole), take an edge e of a tile and a point x inside e that is no corner of any tile and on no
edge of another tile that crosses e. Near x every tile is a half-space or a wedge whose edge runs along e, so the dihedral
angles of the tiles around e add up to 2 pi, or to pi when a face of another tile closes the other side. Hence:
   every dihedral angle of a space-filler is a term of a sum of its dihedral angles (repeats allowed) equal to pi or 2 pi.
The test lists, for each edge, all such sums. Angles from exact planes (cos = -n1.n2 / |n1||n2|) at 50 digits; a sum counts
when it is within 1e-9 of the target, and every such candidate is then tested exactly (product of the numbers
-n1.n2 + i |n1 x n2| must be real), so "no sum" is certified: every other sum misses the target by more than 1e-9, far above
the rounding. Controls that must PASS (known space-fillers): the pentagon prism, its grey 8-faced half. With Claude (Anthropic)."""
import sys, pickle, itertools
from fractions import Fraction as Fr
import mpmath as mp, sympy as sy
from fa_lib import *
from fa6_chipless import *
mp.mp.dps = 50
GH = [[Fr(4, 3), Fr(-2, 3), Fr(0)], [Fr(-2, 3), Fr(4, 3), Fr(0)], [Fr(0), Fr(0), Fr(1)]]     # inverse Gram matrix of the hexagonal frame
def angles(P, Gi=None):
    out = []
    ip = (lambda a, b: dot(a, b)) if Gi is None else (lambda a, b: sum(Gi[i][j] * a[i] * b[j] for i in range(3) for j in range(3)))
    for p, q in P.E:
        i, j = sorted(P.vf[p] & P.vf[q])[:2]; n1, n2 = P.planes[i][:3], P.planes[j][:3]
        a = -ip(n1, n2); b = ip(n1, n1) * ip(n2, n2) - a * a                # e^{i theta} ~ a + i sqrt(b)
        th = mp.atan2(mp.sqrt(mp.mpf(b.numerator) / b.denominator), mp.mpf(a.numerator) / a.denominator)
        out.append((th, a, b))
    return out
def exact_real(terms):
    """is prod (a + i sqrt b)^n real?  terms: list of (a, b, n)"""
    z = sy.Integer(1)
    for a, b, n in terms: z = sy.expand(z * (sy.Rational(a.numerator, a.denominator) + sy.I * sy.sqrt(sy.Rational(b.numerator, b.denominator))) ** n)
    return sy.simplify(sy.im(sy.expand(z))) == 0
def edge_test(P, label, verbose=True, Gi=None):
    A = angles(P, Gi); vals = {}
    for th, a, b in A:
        k = mp.nstr(th, 30); vals.setdefault(k, (th, a, b, 0)); t = vals[k]; vals[k] = (t[0], t[1], t[2], t[3] + 1)
    V = sorted(vals.values(), key=lambda t: -t[0]); f = [float(t[0]) for t in V]; m = len(V); PI = float(mp.pi)
    res = []
    for e in range(m):
        sols = []
        for T, tn in ((PI, 'pi'), (2 * PI, '2pi')):
            rem = T - f[e]; cnt = [0] * m
            def rec(i, r):
                if abs(r) < 1e-9: sols.append((tn, list(cnt))); return
                if r < 0 or i == m: return
                kmax = int((r + 1e-9) / f[i])
                for c in range(kmax, -1, -1):
                    cnt[i] = c; rec(i + 1, r - c * f[i])
                cnt[i] = 0
            rec(0, rem)
        good = []
        for tn, cn in sols:
            c2 = list(cn); c2[e] += 1; terms = [(V[i][1], V[i][2], c2[i]) for i in range(m) if c2[i]]
            if exact_real(terms): good.append((tn, c2))
        res.append((e, good, len(sols)))
    bad = [e for e, good, _ in res if not good]
    if verbose:
        print(f'{label}: {len(A)} edges, {m} distinct dihedral angles (degrees): ' + ', '.join(f'{float(t[0]) * 180 / PI:.4f}' + (f' x{t[3]}' if t[3] > 1 else '') for t in V))
        for e, good, ns in res:
            print(f'    angle {float(V[e][0]) * 180 / PI:9.4f}: sums to pi or 2 pi containing it: {len(good)} (candidates within 1e-9: {ns})' + (('  e.g. ' + good[0][0] + ' = ' + ' + '.join(f'{c}*{float(V[i][0]) * 180 / PI:.4f}' for i, c in enumerate(good[0][1]) if c)) if good else '   <== NONE'))
        print(f'  => {label}: ' + ('every dihedral angle can be completed (the test gives no obstruction)' if not bad else f'{len(bad)} dihedral angle(s) cannot be completed: DOES NOT FILL SPACE'))
    return bad
if __name__ == '__main__':
    ok = True
    for name, (pent, h), cutf, ks in CASES:
        Gi = GH if name == 'type 3' else None
        Hp = prism(pent, h); k = ks[len(ks) // 2]
        ok &= edge_test(Poly(Hp), f'control: {name} pentagon prism', Gi=Gi) == []
        ok &= edge_test(Poly(Hp + [cutf(k, h)]), f'control: {name} grey half, k = {k}', Gi=Gi) == []
    # control that must fail: the regular tetrahedron and the regular octahedron do not fill space
    tet = Poly([(1, 1, 1, 1), (1, -1, -1, 1), (-1, 1, -1, 1), (-1, -1, 1, 1)]); octa = Poly([(a, b, c, 1) for a in (1, -1) for b in (1, -1) for c in (1, -1)])
    ok &= edge_test(tet, 'control that must fail: regular tetrahedron') != [] and edge_test(octa, 'control that must fail: regular octahedron') != []
    found, chipless = pickle.load(open('fa6_found.pkl', 'rb')); nofill = 0; nS = 0
    print('\n#### the 10-faced unions')
    for key, (SH_, UH, rec, what) in sorted(found.items(), key=lambda kv: (kv[0][0], kv[0][1])):
        U = Poly(UH); nofill += bool(edge_test(U, f'union U ({key[0]}, k = {key[1]}, {what} left off)', Gi=GH if key[0] == 'type 3' else None))
    print('\n#### the chipless heptahedra (one small face of the grey half left off)')
    for key, SH_ in sorted(chipless.items()):
        nS += bool(edge_test(Poly(SH_), f'chipless heptahedron ({key[0]}, k = {key[1]}, chip {key[2]})', Gi=GH if key[0] == 'type 3' else None))
    print('FINAL', 'ok' if ok else 'FAIL', f'; unions with an angle that cannot be completed: {nofill} of {len(found)}; chipless heptahedra: {nS} of {len(chipless)}')
