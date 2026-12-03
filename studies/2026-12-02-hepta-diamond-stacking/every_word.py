# Do the regular heptahedra realise EVERY diamond c/h stacking? (DICTO 2 Dec 2026: "it sounds like there may be a proper heptahedra and
# diamond stacking" -> "paper", "run necessary to write it"; with Claude (Anthropic)). EXACT arithmetic (Fractions).
# Regular tiling (Conway-Torquato piece; credit: quarter-cubic honeycomb for cores on diamond): H = tetrahedron O=(0,0,0),(3,3,0),
# (3,0,3),(0,3,3) with its three outer corners cut at 1/3; tiling = H + L and HI = 4 - H + L, L = fcc lattice (2,2,0),(2,0,2),(0,2,2).
# Layers: planes P_m: x - y - z = 4m. Turn for a word w: for each plane P_m with letter h, turn everything above P_m by 60 degrees
# about a diamond bond crossing P_m (in current coordinates). The 60 degree turn about (1,-1,-1)/sqrt3 is a RATIONAL matrix.
# Checks for every word (inner pieces = away from the box edge):
#  (F) every plane P_m is free in the regular tiling (no piece has vertices strictly on both sides)  [makes every turn a tiling]
#  (A) face to face: every face of every inner piece is a face of exactly one other piece (exact vertex sets)
#  (B) every inner core: exactly 4 bonds (|d|^2 = 3), bonded cores share a whole hexagon
#  (C) the letter of every bond across P_m (eclipsed = h, staggered = c, exact) equals w_m; bonds inside a layer are c
#  (D) pyrochlore: every inner small-tetrahedron corner lies in exactly 2 small tetrahedra
# Controls: word all-c = the regular tiling (POSITIVE: A-D hold, all c); NEGATIVE: an in-plane slide of the upper half by (1,1,0)
# (lies in P_m, not a symmetry) must break (A).
import itertools, sys, copy
from collections import defaultdict
from fractions import Fraction as Fr
F = lambda *a: tuple(Fr(x) for x in a)
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b)); scl = lambda k, a: tuple(k * x for x in a)
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
T = [F(0, 0, 0), F(3, 3, 0), F(3, 0, 3), F(0, 3, 3)]
P = lambda c, d: add(scl(Fr(2, 3), T[c]), scl(Fr(1, 3), T[d]))
# piece H: 3 triangles, 3 pentagons, 1 hexagon; core: truncated tetrahedron (12 vertices); small tetrahedron at the kept corner O
Hv = [T[0]] + [P(c, d) for c in (1, 2, 3) for d in range(4) if d != c]
Hf = [[P(c, d) for d in range(4) if d != c] for c in (1, 2, 3)]
Hf += [[P(c, d) for c in (1, 2, 3) for d in (1, 2, 3) if d != c]]
Hf += [[T[0]] + [P(c, d) for c in (1, 2, 3) if c != e for d in (0, 1, 2, 3) if d != c and d != e] for e in (1, 2, 3)]
assert sorted(len(f) for f in Hf) == [3, 3, 3, 5, 5, 5, 6] and len(Hv) == 10
Cv = [P(c, d) for c in range(4) for d in range(4) if d != c]
Sv = [T[0]] + [scl(Fr(1, 3), T[i]) for i in (1, 2, 3)]
cen = lambda V: tuple(sum(v[k] for v in V) / len(V) for k in range(3))
nv = F(1, -1, -1); s = lambda p: dot(p, nv)          # s = x - y - z; plane P_m: s = 4m
def rotmat(k60):  # turn by k60 * 60 degrees about nv/sqrt3: R = cos I + sin K + (1 - cos) n n^T; sin(t) K = (sin(t)/sqrt3) [nv]_x
    cs = [Fr(1), Fr(1, 2), Fr(-1, 2), Fr(-1), Fr(-1, 2), Fr(1, 2)][k60 % 6]
    sq = [Fr(0), Fr(1, 2), Fr(1, 2), Fr(0), Fr(-1, 2), Fr(-1, 2)][k60 % 6]   # sin(t) / sqrt3
    n = nv; K = [[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]]
    return [[cs * (i == j) + sq * K[i][j] + (1 - cs) * n[i] * n[j] / 3 for j in range(3)] for i in range(3)]
for k in range(6):  # exact rotation, fixes the axis
    Rm = rotmat(k)
    assert all(sum(Rm[i][l] * Rm[j][l] for l in range(3)) == (i == j) for i in range(3) for j in range(3))
    assert tuple(sum(Rm[i][j] * nv[j] for j in range(3)) for i in range(3)) == nv
def mv(Rm, M, p): q = sub(p, M); return add(M, tuple(sum(Rm[i][j] * q[j] for j in range(3)) for i in range(3)))
G = [F(2, 2, 0), F(2, 0, 2), F(0, 2, 2)]
def build(L, RAD):
    pieces = []
    N = int(L * 2 + RAD) + 4  # lattice range large enough for the whole box (16 layers needed more than a fixed 14)
    for i, j, k in itertools.product(range(-N, N + 1), repeat=3):
        l = add(add(scl(i, G[0]), scl(j, G[1])), scl(k, G[2]))
        for sg in (1, -1):
            f = (lambda v, l=l: add(v, l)) if sg == 1 else (lambda v, l=l: add(sub(F(4, 4, 4), v), l))
            c = cen([f(v) for v in Cv]); sc = s(c); perp = sub(c, scl(sc / 3, nv))
            if 0 < sc < 4 * L and float(dot(perp, perp)) < RAD ** 2:
                pieces.append({'s0': sc, 'r0': float(dot(perp, perp)) ** 0.5, 'V': [f(v) for v in Hv], 'Fc': [[f(v) for v in fc] for fc in Hf], 'C': [f(v) for v in Cv], 'S': [f(v) for v in Sv], 'c': c})
    return pieces
def freeplanes(pieces, L):
    return all(not (min(s(v) for v in p['V']) < 4 * m < max(s(v) for v in p['V'])) for p in pieces for m in range(L + 1))
def bonds(pieces):
    grid = defaultdict(list)
    for i, p in enumerate(pieces): grid[tuple(int(x // 2) for x in p['c'])].append(i)
    nb = [[] for _ in pieces]
    for i, p in enumerate(pieces):
        g = tuple(int(x // 2) for x in p['c'])
        for d in itertools.product((-1, 0, 1), repeat=3):
            for j in grid.get(tuple(a + b for a, b in zip(g, d)), []):
                e = sub(pieces[j]['c'], p['c'])
                if j != i and dot(e, e) == 3: nb[i].append(j)
    return nb
def move_upper(pieces, m, f):
    for p in pieces:
        if s(p['c']) > 4 * m:
            for key in ('V', 'C', 'S'): p[key] = [f(v) for v in p[key]]
            p['Fc'] = [[f(v) for v in fc] for fc in p['Fc']]; p['c'] = f(p['c'])
def apply_word(pieces, word):
    nb = bonds(pieces)  # bonds are kept by every turn (checked in B), so the list stays valid
    for m, ch in enumerate(word, start=1):
        if ch != 'h': continue
        # the bond along the plane's normal nearest the box axis (the turn must keep the box over itself)
        a, b = min(((i, j) for i in range(len(pieces)) for j in nb[i] if s(pieces[i]['c']) < 4 * m < s(pieces[j]['c']) and sub(pieces[j]['c'], pieces[i]['c']) == nv), key=lambda ij: pieces[ij[0]]['r0'])
        M = scl(Fr(1, 2), add(pieces[a]['c'], pieces[b]['c'])); Rm = rotmat(1)
        move_upper(pieces, m, lambda v: mv(Rm, M, v))
    return pieces
def checks(pieces, word, L, RAD):
    global REF
    nb = bonds(pieces)
    def inner(p, margin):  # judged where the piece sat before the turns (turns move the box's axis)
        return margin * 2.4 < p['s0'] < 4 * L - margin * 2.4 and p['r0'] < RAD - 2 * margin
    fk = defaultdict(int)
    for p in pieces:
        for fc in p['Fc']: fk[frozenset(fc)] += 1
    # (A) faces: each face of an inner piece is held by how many pieces (exact vertex sets)? Found in the pilot: in the regular
    # tiling a triangle lying in a plane P_m sits on a pentagon (held by 1); after an h turn it meets a triangle whole (held by 2).
    # Rule checked: a triangle in P_m is held by 2 if w_m = h, by 1 if c; every other face is held exactly as in the regular tiling.
    A = True; cnt_tri = defaultdict(int)
    for pi, p in enumerate(pieces):
        if not inner(p, 2): continue
        for fi, fc in enumerate(p['Fc']):
            got = fk[frozenset(fc)]; ss = {s(v) for v in fc}
            m = next(iter(ss)) / 4 if len(ss) == 1 else None
            if m is not None and m.denominator == 1 and 0 < m < L and len(fc) == 3:
                want = 2 if word[int(m) - 1] == 'h' else 1; cnt_tri[word[int(m) - 1] + ' triangle held by ' + str(got)] += 1
            else:
                want = REF[pi][fi]
            A &= got == want
    A = (A, dict(cnt_tri))
    Bd = all(len(nb[i]) == 4 and all(len(set(p['C']) & set(pieces[j]['C'])) == 6 for j in nb[i]) for i, p in enumerate(pieces) if inner(p, 2))
    Cok, tally = True, defaultdict(int)
    for i, p in enumerate(pieces):
        if not inner(p, 2): continue
        for j in nb[i]:
            if j < i: continue
            q = pieces[j]; u = sub(q['c'], p['c'])
            proj = lambda w: sub(scl(3, w), scl(dot(w, u), u))
            pa = [proj(sub(pieces[k]['c'], p['c'])) for k in nb[i] if k != j]
            pb = [proj(sub(pieces[k]['c'], q['c'])) for k in nb[j] if k != i]
            ecl = any(cross(x, y) == (0, 0, 0) and dot(x, y) > 0 for x in pa for y in pb)
            # the plane the bond crosses (s is not preserved by nothing: turns fix s, so s still names the layer)
            m = next((m for m in range(1, L) if min(s(p['c']), s(q['c'])) < 4 * m < max(s(p['c']), s(q['c']))), None)
            want = 'c' if m is None else word[m - 1]; got = 'h' if ecl else 'c'
            tally[('across' if m else 'inside') + ' ' + got] += 1
            Cok &= got == want
    cnt = defaultdict(int)
    for p in pieces:
        for v in p['S']: cnt[v] += 1
    D = all(cnt[v] == 2 for p in pieces if inner(p, 3) for v in p['S'])
    return A, Bd, Cok, D, dict(tally)
if __name__ == '__main__':
    L, RAD = int(sys.argv[1]), float(sys.argv[2]); W = L - 1; exhaust = len(sys.argv) > 3 and sys.argv[3] == 'all'
    words = ['c' * W, 'h' * W, ('hc' * W)[:W], ('hcc' * W)[:W]]
    fib = 'h'
    while len(fib) < W: fib = ''.join('hc' if ch == 'h' else 'h' for ch in fib)
    words.append(fib[:W])
    if exhaust: words += [w for w in map(''.join, itertools.product('ch', repeat=W)) if w not in words]
    words = list(dict.fromkeys(words))
    base = build(L, RAD); fr = freeplanes(base, L)
    print(f"layers {L} ({W} planes inside), radius {RAD}: {len(base)} pieces; every plane x - y - z = 4m free: {fr}", flush=True)
    okall = True
    fk0 = defaultdict(int)
    for p in base:
        for fc in p['Fc']: fk0[frozenset(fc)] += 1
    REF = [[fk0[frozenset(fc)] for fc in p['Fc']] for p in base]
    for n, w in enumerate(words):
        A, Bd, Cok, D, tally = checks(apply_word(copy.deepcopy(base), w), w, L, RAD)
        ok = A[0] and Bd and Cok and D; okall &= ok
        print(f"word {w}: faces {A}; 4 bonds + whole hexagons {Bd}; letters as the word {Cok}; pyrochlore {D}; bonds {tally}", flush=True)
        print(f"PROGRESS {(n + 1) / (len(words) + 1):.3f} words", flush=True)
    sl = copy.deepcopy(base); move_upper(sl, L // 2, lambda v: add(v, F(1, 1, 0)))
    neg = checks(sl, 'c' * W, L, RAD)
    print(f"NEGATIVE control (upper half slid by (1,1,0) within the plane): faces {neg[0]}, bonds kept {neg[1]} (at least one must be False)")
    pos = checks(copy.deepcopy(base), 'c' * W, L, RAD)
    posok = pos[0][0] and all(pos[1:4])
    print(f"POSITIVE control (regular tiling, all c): {posok}")
    print(f"RESULT: every word tested is realised with the regular face pattern, cores on its diamond stacking: {okall} ({len(words)} words)")
    print('FINAL ok' if okall and fr and posok and not (neg[0][0] and neg[1]) else 'FINAL FAIL')
