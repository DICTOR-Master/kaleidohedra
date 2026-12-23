"""Sandhi certificates (mirror of YantraCert/V4/Sandhi.lean, PairOK): for each pair of sides s < t (side n = side n % 3 of
t(n // 3 + 1); 0 base, 1 right leg, 2 left leg), decide PairOK on the box of case K and case D by the same exact rational
interval arithmetic as IE.iv.  Prints the certified pairs and writes lean/Sandhi{K,D}.lean with the list."""
import os, json, sys
from fractions import Fraction as Fr
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def V(i): return ('v', i)
def C(n, d=1): return ('c', n, d)
def add(a, b): return ('add', a, b)
def sub(a, b): return ('sub', a, b)
def mul(a, b): return ('mul', a, b)
def iv(e, lo, hi):
    k = e[0]
    if k == 'v': return (lo(e[1]), hi(e[1]))
    if k == 'c': q = Fr(e[1], e[2]); return (q, q)
    A = iv(e[1], lo, hi); B = iv(e[2], lo, hi)
    if k == 'add': return (A[0] + B[0], A[1] + B[1])
    if k == 'sub': return (A[0] - B[1], A[1] - B[0])
    c = [A[0] * B[0], A[0] * B[1], A[1] * B[0], A[1] * B[1]]
    return (min(min(c[0], c[1]), min(c[2], c[3])), max(max(c[0], c[1]), max(c[2], c[3])))
aT = [V(5), V(8), C(1), V(7), V(6), V(1), C(0), V(0), V(2)]
def cornT(i, k):
    return [(sub(C(0), V(9 + i)), V(i)), (V(9 + i), V(i)), (C(0), aT[i])][k]
def sideOf(n): return (n // 3, n % 3)
def endA(n): i, k = sideOf(n); return cornT(i, [0, 1, 0][k])
def endB(n): i, k = sideOf(n); return cornT(i, [1, 2, 2][k])
def subT(a, b): return (sub(a[0], b[0]), sub(a[1], b[1]))
def crossT(a, b): return sub(mul(a[0], b[1]), mul(a[1], b[0]))
def DT(s, t): return crossT(subT(endB(s), endA(s)), subT(endB(t), endA(t)))
def LT(s, t): return crossT(subT(endA(t), endA(s)), subT(endB(t), endA(t)))
def MT(s, t): return crossT(subT(endA(t), endA(s)), subT(endB(s), endA(s)))
def NT(s, t, r): return add(mul(crossT(subT(endB(r), endA(r)), subT(endA(s), endA(r))), DT(s, t)),
                            mul(crossT(subT(endB(r), endA(r)), subT(endB(s), endA(s))), LT(s, t)))
def P1T(s, t): return add(mul(endA(s)[0], DT(s, t)), mul(LT(s, t), sub(endB(s)[0], endA(s)[0])))
def P2T(s, t): return add(mul(endA(s)[1], DT(s, t)), mul(LT(s, t), sub(endB(s)[1], endA(s)[1])))
def RT(zD, c, d): return mul(sub(zD, mul(c, d)), d)
def run(case):
    cen = [Fr(q) for q in json.load(open(os.path.join(ROOT, 'lean', f'centre{case}.json')))['c']]
    r = Fr(1, 10**30)
    lo = lambda i: cen[i] - r if i < 18 else Fr(0)
    hi = lambda i: cen[i] + r if i < 18 else Fr(0)
    Pos = lambda e: iv(e, lo, hi)[0] > 0
    Neg = lambda e: iv(e, lo, hi)[1] < 0
    def NotOn(s, t, r_):
        if Pos(NT(s, t, r_)) or Neg(NT(s, t, r_)): return True
        for PT_, c in ((P1T, 0), (P2T, 1)):
            A = RT(PT_(s, t), endA(r_)[c], DT(s, t)); B = RT(PT_(s, t), endB(r_)[c], DT(s, t))
            if (Neg(A) and Neg(B)) or (Pos(A) and Pos(B)): return True
        return False
    def PairOK(s, t):
        if sideOf(s)[0] == sideOf(t)[0]: return False
        L, D, M = LT(s, t), DT(s, t), MT(s, t)
        if not (Pos(mul(L, D)) and Pos(mul(sub(D, L), D)) and Pos(mul(M, D)) and Pos(mul(sub(D, M), D))): return False
        return all(NotOn(s, t, r_) for r_ in range(27) if r_ != s and r_ != t)
    pairs = [(s, t) for s in range(27) for t in range(s + 1, 27) if PairOK(s, t)]
    print(case, len(pairs), pairs, flush=True)
    return pairs
names = {0: 'base', 1: 'right leg', 2: 'left leg'}
out = {}
for case in ('K', 'D'):
    out[case] = run(case)
json.dump(out, open(os.path.join(ROOT, 'lean', 'sandhi-pairs.json'), 'w'))
print('FINAL ok' if len(out['K']) == 28 and len(out['D']) == 24 else f"FINAL FAIL K {len(out['K'])} D {len(out['D'])}")
