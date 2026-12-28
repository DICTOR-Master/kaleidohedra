"""Checks for the Lean files in lean-pilot/ (29 Dec 2026). PURPOSE: the Lean files state the counts in whole-number frames
(the triangular pyramid in #126's "3X" cone frame; the square pyramid and the octahedron in the same frame with the first
coordinate reversed and moved by 2). This script checks, exactly, that the brief's solids, mapped by the stated affine maps,
have exactly the corner and long-edge-site lists written in the Lean files, that the position sets are the ones the Lean files
use, and that the regions used in the Lean proofs are right (n = 1..NMAX). Integers only. With Claude (Anthropic)."""
import sys
from itertools import product
sys.argv = sys.argv[:1] + ['0']                      # proof_checks runs its own loop only for NMAX given; import its geometry quietly
import importlib.util, io, contextlib, os
spec = importlib.util.spec_from_file_location('pc', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'proof_checks.py'))
pc = importlib.util.module_from_spec(spec)
with contextlib.redirect_stdout(io.StringIO()): spec.loader.exec_module(pc)
add, neg, Finv, solid, q_of, ONE = pc.add, pc.neg, pc.Finv, pc.solid, pc.q_of, pc.ONE
NMAX = 12
def tframe(P, sh=(0, 0, 0)):                         # t = (1,1,1) - Finv(q): the "3X" frame, q = (P - (1,1,1))/2
    return add(ONE, Finv(add(q_of(P), sh, -1)), -1)
# Lean literal lists ------------------------------------------------------------------------------------------------
def tri_cornersU(p): a, b, c = p; return {(2*a, 2*b, 2*c), (2*a+2, 2*b, 2*c), (2*a, 2*b+2, 2*c), (2*a, 2*b, 2*c+2), (2*a+2, 2*b+1, 2*c),
    (2*a+2, 2*b, 2*c+1), (2*a+1, 2*b+2, 2*c), (2*a, 2*b+2, 2*c+1), (2*a+1, 2*b, 2*c+2), (2*a, 2*b+1, 2*c+2)}
def tri_cornersD(p): a, b, c = p; return {(2*a+2, 2*b+2, 2*c+2), (2*a, 2*b+2, 2*c+2), (2*a+2, 2*b, 2*c+2), (2*a+2, 2*b+2, 2*c),
    (2*a, 2*b+1, 2*c+2), (2*a, 2*b+2, 2*c+1), (2*a+1, 2*b, 2*c+2), (2*a+2, 2*b, 2*c+1), (2*a+1, 2*b+2, 2*c), (2*a+2, 2*b+1, 2*c)}
def tri_longU(p): a, b, c = p; return {(2*a+1, 2*b, 2*c), (2*a, 2*b+1, 2*c), (2*a, 2*b, 2*c+1)}
def tri_longD(p): a, b, c = p; return {(2*a+1, 2*b+2, 2*c+2), (2*a+2, 2*b+1, 2*c+2), (2*a+2, 2*b+2, 2*c+1)}
def sq_cornersU(p): i, b, c = p; return {(2*i+2, 2*b, 2*c), (2*i, 2*b, 2*c), (2*i+2, 2*b+2, 2*c), (2*i+2, 2*b, 2*c+2), (2*i, 2*b+1, 2*c),
    (2*i, 2*b, 2*c+1), (2*i+1, 2*b+2, 2*c), (2*i+2, 2*b+2, 2*c+1), (2*i+1, 2*b, 2*c+2), (2*i+2, 2*b+1, 2*c+2)}
def sq_cornersD(p): i, b, c = p; return {(2*i, 2*b+2, 2*c+2), (2*i+2, 2*b+2, 2*c+2), (2*i, 2*b, 2*c+2), (2*i, 2*b+2, 2*c), (2*i+2, 2*b+1, 2*c+2),
    (2*i+2, 2*b+2, 2*c+1), (2*i+1, 2*b, 2*c+2), (2*i, 2*b, 2*c+1), (2*i+1, 2*b+2, 2*c), (2*i, 2*b+1, 2*c)}
def sq_longU(p): i, b, c = p; return {(2*i+1, 2*b, 2*c), (2*i+2, 2*b+1, 2*c), (2*i+2, 2*b, 2*c+1)}
def sq_longD(p): i, b, c = p; return {(2*i+1, 2*b+2, 2*c+2), (2*i, 2*b+1, 2*c+2), (2*i, 2*b+2, 2*c+1)}
bad = 0
def check(name, n, cond):
    global bad
    if not cond: bad += 1; print('FAIL', name, n, flush=True)
def classes(W, CU, CD, LU, LD):
    C = set(); S = set()
    for p in W: C |= CU(p) | CD(p); S |= LU(p) | LD(p)
    return C, C | S
def sh(W, ds): return {add(p, d) for p in W for d in ds}
def split(C):
    par = lambda t: tuple(x % 2 for x in t); half = lambda t: tuple(x // 2 for x in t)
    return {k: {half(t) for t in C if par(t) == k} for k in [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)]}, all(par(t) in [(0,0,0),(1,0,0),(0,1,0),(0,0,1)] for t in C)
CUBE = list(product((0, 1), repeat=3))
for n in range(1, NMAX + 1):
    m = n - 1
    # ---- triangular: frame and lists (TriPyramid.lean) ----
    WU, WD = pc.tri(n); ok = True
    for W_, s, CL, LL in ((WU, -1, tri_cornersU, tri_longU), (WD, 1, tri_cornersD, tri_longD)):
        for o in W_:
            tip, cuts, hexa, longp = solid(o, s); p = neg(Finv(tuple(x // 4 for x in o)))
            ok &= {tframe(P) for P in [tip] + cuts + hexa} == CL(p) and {tframe(P) for P in longp} == LL(p)
            ok &= sum(p) <= (m if s == -1 else m - 1) and min(p) >= 0
    check('tri frame', n, ok)
    # ---- square: frame (u, v, w) = (2 - t1, t2, t3), positions (I, b, c) = (-p1, p2, p3) (SquarePyramid.lean) ----
    g = lambda t: (2 - t[0], t[1], t[2])
    WU, WD = pc.sq(n); ok = True; Wsq = set()
    for W_, s, CL, LL in ((WU, -1, sq_cornersU, sq_longU), (WD, 1, sq_cornersD, sq_longD)):
        for o in W_:
            tip, cuts, hexa, longp = solid(o, s); p = neg(Finv(tuple(x // 4 for x in o))); p = (-p[0], p[1], p[2]); Wsq.add(p)
            ok &= {g(tframe(P)) for P in [tip] + cuts + hexa} == CL(p) and {g(tframe(P)) for P in longp} == LL(p)
    R = range(0, 2 * m + 4)
    check('sq frame', n, ok and Wsq == {(i, b, c) for i in R for b in R for c in R if i <= b + c <= m})
    C, S = classes(Wsq, sq_cornersU, sq_cornersD, sq_longU, sq_longD)
    cl, okp = split(C); sl, okq = split(S)
    E = {(I, Y, Z) for I in R for Y in R for Z in R if (Y + Z <= m and I <= Y + Z + 1) or (Y + Z == m + 1 and I <= m + 1) or (Y + Z == m + 2 and Y >= 1 and Z >= 1 and I <= m + 1)}
    H1 = {(I, Y, Z) for I in R for Y in R for Z in R if Y + Z <= m + 1 and I < Y + Z}
    H2 = {(I, Y, Z) for I in R for Y in R for Z in R if (Y + Z <= m and I <= Y + Z) or (Y + Z == m + 1 and Z >= 1 and 1 <= I <= m + 1)}
    S1 = {(I, Y, Z) for I in R for Y in R for Z in R if (Y + Z <= m and I <= Y + Z) or (Y + Z == m + 1 and I <= m) or (Y + Z == m + 2 and Y >= 1 and Z >= 1 and I <= m)}
    S2 = {(I, Y, Z) for I in R for Y in R for Z in R if (Y + Z <= m and I <= Y + Z + 1) or (Y + Z == m + 1 and Z >= 1 and I <= m + 1)}
    sw = lambda A: {(a, c, b) for a, b, c in A}
    check('sq regions', n, okp and okq and cl[(0,0,0)] == E == sl[(0,0,0)] and cl[(1,0,0)] == H1 and cl[(0,1,0)] == H2 and cl[(0,0,1)] == sw(H2)
          and sl[(1,0,0)] == S1 and sl[(0,1,0)] == S2 and sl[(0,0,1)] == sw(S2))
    check('sq counts', n, 3 * len(C) == 4*n**3 + 21*n**2 + 14*n + 3 and 6 * len(S) == 8*n**3 + 57*n**2 + 49*n + 6)
    # ---- octahedron: same frame and lists, positions moved onto {(I,b,c) in [0,m]^3 : I <= b + c <= I + m} ----
    WU, WD = pc.octa(n); shq = (2 * (m % 2), 0, 0)                           # the brief's shift, in q
    pos = {}
    for o in WU:
        w = tuple(x // 4 for x in o); w = add(w, (m % 2, 0, 0), -1)          # W'
        # W' may have odd sums: use half-integer-free trick: p of (w + (m,0,0)... ) translate W' by (m, m, 0)... chosen so sums are even
        w2 = add(w, (m, 0, 0)); p = neg(Finv(w2)); pos[o] = (-p[0], p[1], p[2])
    mn = tuple(min(p[k] for p in pos.values()) for k in range(3))
    pos = {o: add(p, mn, -1) for o, p in pos.items()}
    Woct = set(pos.values())
    R0 = range(0, m + 1)
    check('oct positions', n, Woct == {(i, b, c) for i in R0 for b in R0 for c in R0 if i <= b + c <= i + m})
    # frame: every piece's corners, mapped by one common affine map, equal the Lean lists at its position
    o0 = WU[0]; tip0 = solid(o0, -1)[0]
    base = add(g(tframe(tip0, shq)), next(iter({(2*pos[o0][0]+2, 2*pos[o0][1], 2*pos[o0][2])})), -1)   # translation fixed by one tip
    G = lambda P: add(g(tframe(P, shq)), base, -1)
    ok = True
    for W_, s, CL, LL in ((WU, -1, sq_cornersU, sq_longU), (WD, 1, sq_cornersD, sq_longD)):
        for o in W_:
            tip, cuts, hexa, longp = solid(o, s); p = pos[o]
            ok &= {G(P) for P in [tip] + cuts + hexa} == CL(p) and {G(P) for P in longp} == LL(p)
    check('oct frame', n, ok)
    C, S = classes(Woct, sq_cornersU, sq_cornersD, sq_longU, sq_longD)
    cl, okp = split(C); sl, okq = split(S)
    # the regions as sums of the position set with fixed sets of steps (holds for any position set with U and D everywhere)
    for nm, W in (('sq', Wsq), ('oct', Woct)):
        C_, S_ = classes(W, sq_cornersU, sq_cornersD, sq_longU, sq_longD); c_, _ = split(C_); s_, _ = split(S_)
        check(nm + ' step sets', n, c_[(0,0,0)] == sh(W, CUBE) and c_[(1,0,0)] == sh(W, [(0,1,0), (0,0,1)]) and c_[(0,1,0)] == sh(W, [(0,0,0), (1,0,1)])
              and c_[(0,0,1)] == sh(W, [(0,0,0), (1,1,0)]) and s_[(1,0,0)] == sh(W, [(0,1,0), (0,0,1), (0,0,0), (0,1,1)])
              and s_[(0,1,0)] == sh(W, [(0,0,0), (1,0,1), (1,0,0), (0,0,1)]) and s_[(0,0,1)] == sh(W, [(0,0,0), (1,1,0), (1,0,0), (0,1,0)]))
    Oct = lambda k: k * (2 * k * k + 1) // 3
    check('oct counts', n, 3 * len(C) == (n+1)*(2*n+1)*(4*n+3) and 3 * len(S) == (n+1)*(8*n*n+19*n+3) and len(cl[(0,0,0)]) == Oct(n+1) + n*(n+1)
          and all(len(cl[k]) == Oct(n) + n*n for k in [(1,0,0),(0,1,0),(0,0,1)]))
    # the regions of Octahedron.lean: a slab, a middle level, and the slab turned over (point reflection)
    R1 = range(0, m + 3)
    box = [(a, b, c) for a in R1 for b in R1 for c in R1]
    oE = {(a, b, c) for a, b, c in box if (b + c <= m and a < b + c + 2) or (a <= m + 1 and b <= m + 1 and b + c == m + 1)
          or (a <= m + 1 and b <= m + 1 and c <= m + 1 and m + 2 <= b + c and b + c < m + 3 + a)}
    oH1 = {(a, b, c) for a, b, c in box if (b + c <= m and a < b + c) or (a <= m and b <= m + 1 and b + c == m + 1)
           or (a <= m and b <= m + 1 and c <= m + 1 and m + 2 <= b + c and b + c < m + 2 + a)}
    oH2 = {(a, b, c) for a, b, c in box if (b + c <= m and a <= b + c) or (a <= m + 1 and b <= m and c <= m + 1 and m + 1 <= b + c and b + c <= m + a)}
    oS1 = {(a, b, c) for a, b, c in box if (b + c <= m and a <= b + c) or (a <= m and b <= m + 1 and b + c == m + 1)
           or (a <= m and b <= m + 1 and c <= m + 1 and m + 2 <= b + c and b + c <= m + 2 + a)}
    oS2 = {(a, b, c) for a, b, c in box if (b + c <= m and a <= b + c + 1) or (a <= m + 1 and b <= m and c <= m + 1 and m + 1 <= b + c and b + c <= m + 1 + a)}
    check('oct regions', n, okp and okq and cl[(0,0,0)] == oE == sl[(0,0,0)] and cl[(1,0,0)] == oH1 and cl[(0,1,0)] == oH2 and cl[(0,0,1)] == sw(oH2)
          and sl[(1,0,0)] == oS1 and sl[(0,1,0)] == oS2 and sl[(0,0,1)] == sw(oS2))
    Gs1 = lambda k: {(a, b, c) for a, b, c in box if b + c <= k and a < b + c + 1}
    check('oct W split', n, Woct == Gs1(m) | {(m - a, m - b, m - c) for a, b, c in Gs1(m - 1)} and len(Woct) == len(Gs1(m)) + len(Gs1(m - 1)))
    print(n, 'oct classes', [len(cl[k]) for k in cl], 'site classes', [len(sl[k]) for k in sl], flush=True)
print('FINAL ok' if bad == 0 else f'FINAL FAIL ({bad})')
