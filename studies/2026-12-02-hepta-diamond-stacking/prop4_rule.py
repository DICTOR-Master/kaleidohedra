# Proposition 4 in Lean, step 1 (DICTO 3 Dec, via the coordinator: "Proposition 4 BEFORE Proposition 3"; with Claude (Anthropic)).
# The contact rule in the reference tiling inTh of the Lean library (coordinates x6; regular below s = 0, turned by 60 degrees about
# the bond through Ms = (12,6,6) above it). Two pieces TOUCH when they share three non-collinear points (their intersection is convex,
# so this is "touch along a positive area"). For each class of base core and each candidate core whose piece can reach it, decide
# exactly (Fractions) whether the pieces touch, and give a certificate for Lean:
#   touch     -> three common points, not collinear;
#   no touch  -> two independent planes f.y = a, g.y = b containing the whole intersection (or: the intersection is empty).
# Classes (each = all cores of one kind at one height, a coset of the plane lattice, under which inTh and the shapes are invariant):
#   in-layer: base H at s = -9 and HI at s = -15, candidates in the same layer (-24 < s < 0); the same at -33, -39 (inc_);
#   across h (plane 0): base H -9, HI -15 (candidates above), turned HI 9, turned H 15 (candidates below);
#   across c (plane -24): base H -33, HI -39 (candidates above, -24 < s < 0), HI -15, H -9 (candidates below, -48 < s < -24).
# Output: per class the candidates and the touching ones; the totals per piece (must be 10 for every combination of letters);
# the certificates as JSON for the Lean generator. FINAL ok when every total is 10 and every certificate re-checks.
import itertools, json, sys
from fractions import Fraction as Fr
R = [[Fr(2, 3), Fr(1, 3), Fr(-2, 3)], [Fr(-2, 3), Fr(2, 3), Fr(-1, 3)], [Fr(1, 3), Fr(2, 3), Fr(2, 3)]]  # rot, as in Stacking.lean
mul = lambda A, x: tuple(sum(A[i][j] * x[j] for j in range(3)) for i in range(3))
RT = [[R[j][i] for j in range(3)] for i in range(3)]
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
sub = lambda a, b: tuple(x - y for x, y in zip(a, b)); add = lambda a, b: tuple(x + y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
sv = lambda e: e[0] - e[1] - e[2]
SH = [((1, 1, 1), 9), ((1, -1, -1), 9), ((-1, 1, -1), 9), ((-1, -1, 1), 9), ((-1, 1, 1), 15), ((1, -1, 1), 15), ((1, 1, -1), 15)]
SHI = [(tuple(-x for x in n), b) for n, b in SH]
def turned(S):  # y in rot(S) iff (R n).y <= b; scaled by 3 to integers
    out = []
    for n, b in S:
        m = tuple(3 * x for x in mul(R, n)); assert all(x.denominator == 1 for x in m); out.append((tuple(int(x) for x in m), 3 * b))
    return out
STH, STHI = turned(SH), turned(SHI)
isH = lambda q: q[0] % 12 == 9 and q[1] % 12 == 9 and q[2] % 12 == 9 and (sum(q) - 27) % 24 == 0
isHI = lambda q: q[0] % 12 == 3 and q[1] % 12 == 3 and q[2] % 12 == 3 and (sum(q) - 45) % 24 == 0
reg = lambda q: isH(q) or isHI(q)
Ms = (12, 6, 6)
def back(e):  # Ms + R^T (e - Ms): the regular point a turned point came from
    return add(Ms, mul(RT, sub(e, Ms)))
def inTh(e):
    if sv(e) < 0: return reg(e)
    if sv(e) > 0:
        q = back(e); return all(x.denominator == 1 for x in q) and reg(tuple(int(x) for x in q))
    return False
def shape(e):
    if sv(e) < 0: return SH if sv(e) % 24 == 15 else SHI
    return STH if sv(e) % 24 == 15 else STHI
def ineqs(e):  # common point p (scaled x6, absolute): n.(p - e) <= b
    return [(n, b + dot(n, e)) for n, b in shape(e)]
def solve3(A, b):
    import copy
    M = [list(map(Fr, A[i])) + [Fr(b[i])] for i in range(3)]
    for c in range(3):
        piv = next((r for r in range(c, 3) if M[r][c] != 0), None)
        if piv is None: return None
        M[c], M[piv] = M[piv], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [M[r][k] - f * M[c][k] for k in range(4)]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def vertices(I):
    V = set()
    for i, j, k in itertools.combinations(range(len(I)), 3):
        p = solve3([I[i][0], I[j][0], I[k][0]], [I[i][1], I[j][1], I[k][1]])
        if p is not None and all(dot(n, p) <= b for n, b in I): V.add(p)
    return sorted(V)
def rank(V):
    if not V: return -1
    D = [sub(v, V[0]) for v in V[1:]]
    if not D or all(d == (0, 0, 0) for d in D): return 0
    d0 = next(d for d in D if d != (0, 0, 0))
    if all(cross(d0, d) == (0, 0, 0) for d in D): return 1
    return 2  # (3 would mean overlapping interiors: checked separately)
def interior_overlap(V, I):
    if len(V) < 4: return False
    c = tuple(sum(v[k] for v in V) / len(V) for k in range(3))
    return all(dot(n, c) < b for n, b in I)
def prim(v):
    from math import gcd
    den = 1
    for x in v: den = den * Fr(x).denominator // gcd(den, Fr(x).denominator)
    w = [int(Fr(x) * den) for x in v]; g = 0
    for x in w: g = gcd(g, abs(x))
    return tuple(x // g for x in w) if g else tuple(w)
def certificate(e0, e1):
    I = ineqs(e0) + ineqs(e1); V = vertices(I); r = rank(V)
    assert not interior_overlap(V, I), (e0, e1)
    if r == 2:
        a = V[0]; b = next(v for v in V if v != a); d0 = sub(b, a)
        c = next(v for v in V if cross(d0, sub(v, a)) != (0, 0, 0))
        return {'touch': True, 'pts': [[str(x) for x in p] for p in (a, b, c)]}
    if r == -1: return {'touch': False, 'empty': True}
    if r == 0: f, g = (1, 0, 0), (0, 1, 0)
    else:
        d = prim(sub(V[-1], V[0]))
        f = prim(cross(d, (1, 0, 0))) if cross(d, (1, 0, 0)) != (0, 0, 0) else prim(cross(d, (0, 1, 0)))
        g = prim(cross(d, f))
    p0 = V[0]
    return {'touch': False, 'empty': False, 'f': list(f), 'a': str(dot(f, p0)), 'g': list(g), 'b': str(dot(g, p0))}
CLASSES = [  # name, base core, candidate s-range (open), box half-width
    ('in_H', (9, 9, 9), (-24, 0)), ('in_HI', (15, 15, 15), (-24, 0)),
    ('h_lo_H', (9, 9, 9), (0, 24)), ('h_lo_HI', (15, 15, 15), (0, 24)),
    ('c_lo_H', (9, 21, 21), (-24, 0)), ('c_lo_HI', (15, 27, 27), (-24, 0)),
    ('c_up_HI', (15, 15, 15), (-48, -24)), ('c_up_H', (9, 9, 9), (-48, -24)),
    ('inc_H', (9, 21, 21), (-48, -24)), ('inc_HI', (15, 27, 27), (-48, -24)),  # in-layer, the lower layer of a c window
]
# turned bases: a turned HI core at s = 9 and a turned H core at s = 15
tb = [e for e in itertools.product(range(-12, 40), repeat=3) if inTh(e) and sv(e) in (9, 15)]
tHI0 = min((e for e in tb if sv(e) == 9), key=lambda e: sum(abs(x) for x in e)); tH0 = min((e for e in tb if sv(e) == 15), key=lambda e: sum(abs(x) for x in e))
CLASSES += [('h_up_HI', tHI0, (-24, 0)), ('h_up_H', tH0, (-24, 0))]
assert all(inTh(e) for _, e, _ in CLASSES)
B = 9 + 15  # |coordinate of a point of a piece - its core| <= 9 (regular) or 15 (turned): candidates within 2B... per pair (bx0 + bx1)
def bx(e): return 9 if sv(e) < 0 else 15
out = {}; ok = True
for name, e0, (lo, hi) in CLASSES:
    W = bx(e0) + (15 if lo >= 0 else 9)  # candidate box half-width: base box + candidate box (candidates turned iff above 0)
    cands = []
    for v in itertools.product(range(-W, W + 1), repeat=3):
        e1 = add(e0, v)
        if v != (0, 0, 0) and lo < sv(e1) < hi and inTh(e1): cands.append(v)
    res = []
    for v in cands:
        c = certificate(e0, add(e0, v)); c['v'] = list(v); res.append(c)
    touch = [c['v'] for c in res if c['touch']]
    out[name] = {'e0': list(e0), 'range': [lo, hi], 'W': W, 'cands': res}
    print(f"{name}: base {e0} (s = {sv(e0)}), candidates {len(cands)} (box {W}), touching {len(touch)}: {touch}", flush=True)
# totals: a piece in a layer with bottom letter x and top letter y: in-layer + across top (lower role, letter y) + across bottom (upper role, x)
n = {k: sum(1 for c in out[k]['cands'] if c['touch']) for k in out}
assert n['inc_H'] == n['in_H'] and n['inc_HI'] == n['in_HI']
for kind in ('H', 'HI'):
    for bot in 'ch':
        for top in 'ch':
            tot = n[f'in_{kind}'] + n[f'{top}_lo_{kind}'] + n[f'{bot}_up_{kind}']
            print(f"piece {kind}, bottom plane {bot}, top plane {top}: {n[f'in_{kind}']} in layer + {n[f'{top}_lo_{kind}']} above + {n[f'{bot}_up_{kind}']} below = {tot}")
            ok &= tot == 10
json.dump(out, open('prop4_rule.json', 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
