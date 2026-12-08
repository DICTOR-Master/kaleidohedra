# DICTO · dictospheres.com — keyed stackings entry, ice part: the four keyed oxygen cells of #131 in the entry's integer
# units (1/24), the 16 windows with their canonical motions, the keyed symmetry groups, the closure across bond faces,
# and the witnesses excluding the 24 eclipsed placements. With Claude (Anthropic). Exact (Fractions).
# Window (up, r1, r2, r3): up = upper atom of its layer j; positions (ZMod 3, relative to layer j) of the layers
# (j-1, j+1, j+2) for an upper atom, (j-2, j-1, j+1) for a lower atom.
import sys, os, itertools, io, contextlib, math
from fractions import Fraction as Fr
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../2026-12-08-ice-rigidity/scripts'))
with contextlib.redirect_stdout(io.StringIO()):
    import ice_place as P
from exact_ice import exact_cell
S = 24
G = (Fr(1), Fr(3), Fr(2, 3)); GI = (Fr(1), Fr(1, 3), Fr(3, 2))
def mv(M, p): return tuple(sum(M[i][j] * p[j] for j in range(3)) for i in range(3))
def mm(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def tp(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))
def add(p, q): return tuple(a + b for a, b in zip(p, q))
def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def gd(p, q): return sum(G[i] * p[i] * q[i] for i in range(3))
def det(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def inv(M):
    d = det(M)
    return tuple(tuple((M[(j + 1) % 3][(i + 1) % 3] * M[(j + 2) % 3][(i + 2) % 3] - M[(j + 1) % 3][(i + 2) % 3] * M[(j + 2) % 3][(i + 1) % 3]) / d for j in range(3)) for i in range(3))
def cols(a, b, c): return tuple(tuple((a, b, c)[j][i] for j in range(3)) for i in range(3))
I3 = ((Fr(1), 0, 0), (0, Fr(1), 0), (0, 0, Fr(1)))
GM = ((G[0], 0, 0), (0, G[1], 0), (0, 0, G[2]))
def isG(L): return mm(tp(L), mm(GM, L)) == GM
TYPES = ['cc', 'hh', 'hc', 'ch']
PROTO = {t: P.PR[t]['faces'] for t in TYPES}
def wtype(w):
    up, r1, r2, r3 = w
    if up: return ('h' if r1 == r2 else 'c') + ('h' if r3 == 0 else 'c')
    return ('h' if r2 == r3 else 'c') + ('h' if r1 == 0 else 'c')
WINS = []
for up in (True, False):
    for r1, r2, r3 in itertools.product(range(3), repeat=3):
        if up: ok = r1 != 0 and r2 != 0 and r3 != r2
        else: ok = r2 != 0 and r3 != 0 and r1 != r2
        if ok: WINS.append((up, r1, r2, r3))
assert len(WINS) == 16
def word_of(w):
    up, r1, r2, r3 = w
    rel = {0: 0, -1: r1, 1: r2, 2: r3} if up else {0: 0, -2: r1, -1: r2, 1: r3}
    lo, hi = min(rel), max(rel)
    # extend to indices -3..3 with consecutive differences
    for L in range(lo - 1, -4, -1): rel[L] = next(x for x in range(3) if x != rel[L + 1])
    for L in range(hi + 1, 4): rel[L] = next(x for x in range(3) if x != rel[L - 1])
    return ''.join('ABC'[rel[L] % 3] for L in range(-3, 4))
def keyed_of(w):
    C = exact_cell(word_of(w), 3, 1 if w[0] else 0); assert C['cert'] and C['inside'] and C['euler']
    assert P.ctype(word_of(w), 3, 1 if w[0] else 0) == wtype(w)
    return C, P.keyed(C, 1 if w[0] else 0, wtype(w))
def sig(faces, L=I3): return P.signature(faces, (Fr(0),) * 3, L)
def iso_search(src, dst):
    """all linear G-isometries L with signature(src, L) == signature(dst)"""
    cs = sorted({p for d in src for p in d['f']}); cd = sorted({p for d in dst for p in d['f']})
    target = sig(dst); out = []
    a, b = cs[0], cs[1]
    c = next(x for x in cs if det(cols(a, b, x)) != 0)
    Bi = inv(cols(a, b, c))
    for x, y, z in itertools.product(cd, repeat=3):
        if gd(x, x) != gd(a, a) or gd(y, y) != gd(b, b) or gd(z, z) != gd(c, c): continue
        L = mm(cols(x, y, z), Bi)
        if isG(L) and sig(src, L) == target: out.append(L)
    return out
K = {}; KF = {}; NB = {}
for w in WINS:
    C, F = keyed_of(w); KF[w] = F
    Ls = iso_search(PROTO[wtype(w)], F); assert Ls, w
    K[w] = I3 if I3 in Ls else Ls[0]
    NB[w] = [d['v'] for d in F]
SYM = {t: iso_search(PROTO[t], PROTO[t]) for t in TYPES}
print('windows', len(WINS), 'keyed symmetry groups', {t: len(v) for t, v in SYM.items()})
# neighbour window across a bond (delta = neighbour atom - own atom), letter type tb of the neighbour
def wnext(w, d, tb):
    up, r1, r2, r3 = w
    dz = d[2]
    if up and dz == Fr(-3, 4): cand = [(False, x, r1, r2) for x in range(3)]                       # vertical down to lower j
    elif up: cand = [(False, (r1 - r2) % 3, (-r2) % 3, (r3 - r2) % 3)]                              # sideways to lower j+1
    elif dz == Fr(3, 4): cand = [(True, r2, r3, x) for x in range(3)]                                # vertical up to upper j
    else: cand = [(True, (r1 - r2) % 3, (-r2) % 3, (r3 - r2) % 3)]                                   # sideways to upper j-1
    cand = [c for c in cand if c in WINS and wtype(c) == tb]
    return cand
BOND = ('H9', 'Hc', 'S')
bad = 0; n = 0
for w in WINS:
    ta = wtype(w)
    for s in SYM[ta]:
        KS = mm(K[w], s)
        for p in P.ALL:
            if p['ta'] != ta or not p['k0'] or p['fa']['cls'] not in BOND or not p['real']: continue
            n += 1
            Lc = mm(KS, p['L']); d = mv(KS, p['T'])
            if d != mv(KS, p['fa']['v']): bad += 1; continue
            cs = wnext(w, d, p['tb'])
            if len(cs) != 1: bad += 1; continue
            w2 = cs[0]
            s2 = mm(inv(K[w2]), Lc)
            if s2 not in SYM[p['tb']]: bad += 1
print('closure checks on bond faces', n, 'failures', bad)
# the 24 eclipsed placements: for each, a triangle face t of A such that every placement on t (any cell, any face)
# has a different atom and the midpoint of the two atoms lies strictly inside both placed cells
def strict_in(faces, x): return all(2 * gd(d['v'], x) < gd(d['v'], d['v']) for d in faces)
def pinv(L, T, y): return mv(L if False else tuple(tuple(v for v in r) for r in mm(((GI[0],0,0),(0,GI[1],0),(0,0,GI[2])), mm(tp(L), GM))), sub(y, T))
CANDS = [Fr(1, 2), Fr(1, 3), Fr(2, 3), Fr(1, 4), Fr(3, 4), Fr(1, 6), Fr(5, 6), Fr(1, 8), Fr(7, 8)]; USED = set()
BAD = [p for p in P.ALL if p['k0'] and not p['real'] and p['fa']['cls'] == 'Hc']
okall = True
for p in BAD:
    FA = PROTO[p['ta']]; found = False
    for it, t in enumerate(FA):
        if t['cls'] != 'T': continue
        qs = [q for q in P.ALL if q['ta'] == p['ta'] and q['ia'] == it]
        good = True
        for q in qs:
            if q['T'] == p['T']: good = False; break
            ok1 = False
            for sfr in CANDS:
                mid = tuple((1 - sfr) * a + sfr * b for a, b in zip(p['T'], q['T']))
                if strict_in(PROTO[p['tb']], pinv(p['L'], p['T'], mid)) and strict_in(PROTO[q['tb']], pinv(q['L'], q['T'], mid)):
                    ok1 = True; USED.add(sfr); break
            if not ok1: good = False; break
        if good: found = True; break
    okall &= found
print('fractions used', sorted(USED)); print('eclipsed placements', len(BAD), 'excluded by a triangle face and atom midpoints:', okall)
print('FINAL ok' if bad == 0 and okall and len(BAD) == 24 else 'FINAL FAIL')
# --- Lean literals (integer units of 1/24) ---
def zi(r):
    r = Fr(r) * S; assert r.denominator == 1; return int(r)
def lv(p): return f'⟨{zi(p[0])}, {zi(p[1])}, {zi(p[2])}⟩'
CLS = {'H9': 1, 'Hc': 2, 'S': 3, 'T': 4}
def mk(m):
    r, l = m
    if r == 'bare': return 0
    return {('bump', 'h'): 1, ('sock', 'h'): 2, ('bump', 'c'): 3, ('sock', 'c'): 4}[(r, l)]
def lmot(L):
    q = 1
    for r in L:
        for v in r: q = q * Fr(v).denominator // math.gcd(q, Fr(v).denominator)
    N = [[int(Fr(v) * q) for v in r] for r in L]
    return f"⟨⟨⟨{N[0][0]}, {N[0][1]}, {N[0][2]}⟩, ⟨{N[1][0]}, {N[1][1]}, {N[1][2]}⟩, ⟨{N[2][0]}, {N[2][1]}, {N[2][2]}⟩⟩, ⟨0, 0, 0⟩, {q}⟩"
out = []
for t in TYPES:
    fs = []
    for d in PROTO[t]:
        cm = [mk(m) for m in d['marks']] if d['cls'] == 'S' else [0] * len(d['f'])
        fs.append(f"  {{ nu := {lv(d['v'])}\n    corners := [{', '.join(lv(p) for p in d['f'])}]\n    cls := {CLS[d['cls']]}, cmarks := [{', '.join(map(str, cm))}], emarks := [{', '.join(['false'] * len(d['f']))}] }}")
    out.append(f"/-- the keyed oxygen cell of type {t} (upper atom; own letter, then the next layer's letter) -/\ndef ice{t.upper()} : Cell where\n  faces := [\n" + ',\n'.join(fs) + ']\n')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../data/IceCells.lean.txt'), 'w').write('\n'.join(out))
def zm(x): return x % 3
lw = []
for w in WINS:
    lw.append(f"  (⟨{'true' if w[0] else 'false'}, {w[1]}, {w[2]}, {w[3]}⟩, {lmot(K[w])})")
sy = []
for t in TYPES:
    L = sorted(SYM[t], key=lambda s: s != I3)
    sy.append(f"/-- the keyed symmetries of the cell {t} -/\ndef iceSym{t.upper()} : List RMotion := [\n" + ',\n'.join('  ' + lmot(s) for s in L) + ']\n')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../data/IceWin.lean.txt'), 'w').write(
    "/-- the sixteen windows with their canonical motions -/\ndef iceKw : List (IWin × RMotion) := [\n" + ',\n'.join(lw) + ']\n\n' + '\n'.join(sy))
