# T and O DICTO Heptahedra "connecting and being able to turn" (DICTO 3 Dec, #127 v2 step 1); with Claude (Anthropic).
# Construction (studies/2026-11-30-heptahedron-spacefiller, MIXED T + O): the tetrahedral-octahedral cells of a close-packed
# stacking, each cut into its centre pyramids (T: 4 per tetrahedron, O: 8 per octahedron), each pyramid's three outer corners cut
# at 1/3 -> T and O heptahedra; the cut corners at each atom X form a one-third "star" at X.
# Exact: a point is (u, v, z): u/3 e1 + v/3 e2 + z*sqrt(2/3) e3, |e1| = |e2| = 1, e1.e2 = 1/2; Fractions throughout.
# Checks per stacking word (letters c/h of the inner layers): honeycomb (every interior edge in 2 T + 2 O cells, every interior
# face in 2 cells, every interior atom in 8 T + 6 O); heptahedra never cross a layer plane; star kinds per letter; contacts across
# each plane (T-O at c, T-T and O-O at h; T-T = triangular bipyramid); the TURN: upper half turned 60 deg about an atom's vertical
# axis = the word with that letter flipped, every heptahedron kept whole (only stars on that plane change).
# Controls: POSITIVE 120 deg turn changes nothing; NEGATIVE upper half shifted by e1/3 is not a honeycomb.
import sys
from fractions import Fraction as Fr
from itertools import combinations
from collections import Counter
R2 = Fr(int(sys.argv[1]) if len(sys.argv) > 1 else 9)   # check region: horizontal distance^2 <= R2 (edge units)
M = 3 * (int(sys.argv[2]) if len(sys.argv) > 2 else 7)   # atom box half-width in thirds
OFF = {'A': (0, 0), 'B': (1, 1), 'C': (2, 2)}
def q2(u, v): return Fr(u*u + u*v + v*v, 9)
def d2(p, q): return q2(p[0]-q[0], p[1]-q[1]) + Fr(2, 3) * (p[2]-q[2])**2
def rot(p, k=1):
    u, v, z = p
    for _ in range(k % 6): u, v = -v, u + v
    return (u, v, z)
def positions(word):  # letters of inner layers -> layer positions, layer 0 = A, layer 1 = B
    P = ['A', 'B']
    for L in word: P.append(P[-2] if L == 'h' else ({'A', 'B', 'C'} - {P[-1], P[-2]}).pop())
    return P
def atoms_of(P):
    S = set()
    for z, X in enumerate(P):
        ou, ov = OFF[X]
        for i in range(-M, M + 1, 3):
            for j in range(-M, M + 1, 3): S.add((i + ou, j + ov, z))
    return S
def cells(S):
    byz = {}
    for a in S: byz.setdefault(a[2], set()).add(a)
    out = set()
    for z in sorted(byz):
        if z + 1 not in byz: continue
        for lo, hi in ((z, z + 1), (z + 1, z)):
            A_ = byz[lo]; B_ = byz[hi]
            for a in A_:
                for du, dv in ((3, 0), (0, 3)):
                    for t in ((a, (a[0]+du, a[1]+dv, lo), (a[0]+3, a[1], lo) if du == 0 else (a[0], a[1]+3, lo)),
                              (a, (a[0]+du, a[1]+dv, lo), (a[0]-3, a[1]+3, lo) if du == 0 else (a[0]+3, a[1]-3, lo))):
                        if not all(x in A_ for x in t): continue
                        if any(d2(x, y) != 1 for x, y in combinations(t, 2)): continue
                        cu = sum(x[0] for x in t); cv = sum(x[1] for x in t)
                        if cu % 3 or cv % 3: continue
                        top = (cu // 3, cv // 3, hi)
                        if top in B_: out.add(('T', frozenset(t + (top,))))
                        else:
                            opp = [x for x in B_ if d2(x, top) == Fr(1, 3) and q2(x[0]-cu//3, x[1]-cv//3) == Fr(1, 3)]
                            if len(opp) == 3: out.add(('O', frozenset(t + tuple(opp))))
    return out
def centre(V): n = len(V); return tuple(sum(p[i] for p in V) / Fr(n) for i in range(3))
def faces(kind, V):
    V = list(V)
    return [frozenset(f) for f in combinations(V, 3) if all(d2(x, y) == 1 for x, y in combinations(f, 2))]
def hepta(Z, f):
    pts = {Z}
    for x in f:
        for y in [Z] + [w for w in f if w != x]: pts.add(tuple(Fr(2, 3)*x[i] + Fr(1, 3)*y[i] for i in range(3)))
    return frozenset(pts)
def inside(p, zlo, zhi): return q2(p[0], p[1]) <= R2 and zlo <= p[2] <= zhi
def analyse(S, nlayers, label):
    C = cells(S); zlo, zhi = 1, nlayers - 2
    ok = True
    edgec = {}; facec = Counter(); atomc = {}
    for k, V in C:
        for x, y in combinations(sorted(V), 2):
            if d2(x, y) == 1: edgec.setdefault(frozenset((x, y)), Counter())[k] += 1
        for f in faces(k, V): facec[f] += 1
        for x in V: atomc.setdefault(x, Counter())[k] += 1
    core = lambda p: q2(p[0], p[1]) <= R2 and zlo <= p[2] <= zhi
    bad_e = sum(1 for e, c in edgec.items() if all(core(p) for p in e) and c != Counter({'T': 2, 'O': 2}))
    bad_f = sum(1 for f, c in facec.items() if all(core(p) for p in f) and c != 2)
    bad_a = sum(1 for x, c in atomc.items() if core(x) and c != Counter({'T': 8, 'O': 6}))
    n_e = sum(1 for e in edgec if all(core(p) for p in e)); n_a = sum(1 for x in atomc if core(x))
    hon = bad_e == 0 and bad_f == 0 and bad_a == 0 and n_e > 0
    print(f"[{label}] cells {len(C)}; core atoms {n_a}, core edges {n_e}; bad edges {bad_e}, bad faces {bad_f}, bad atoms {bad_a}: honeycomb {hon}")
    H = {}; stars = {}
    for k, V in C:
        Z = centre(V)
        zs = {p[2] for p in V}
        for f in faces(k, V):
            h = hepta(Z, f)
            if len({p[2] for p in h} | zs) and not (min(p[2] for p in h) >= min(zs) and max(p[2] for p in h) <= max(zs)): ok = False
            H[h] = (k, V)
            for x in f:
                corner = frozenset(tuple(Fr(y[i] - x[i]) / 3 for i in range(3)) for y in [x, Z] + [w for w in f if w != x])
                stars.setdefault(x, set()).add(corner)
    return C, H, stars, hon, core, ok
def letters(P): return {z: ('c' if P[z-1] != P[z+1] else 'h') for z in range(1, len(P) - 1)}
WORDS = {'c': 'ccccc', 'h': 'hhhhh', 'ch': 'chchc', 'fib': 'chcchchcc'}
OK = True; starkinds = {}
for name, w in WORDS.items():
    P = positions(w); S = atoms_of(P); L = letters(P)
    C, H, stars, hon, core, ok = analyse(S, len(P), name)
    OK &= hon and ok
    # star kinds by letter
    for x, st in stars.items():
        if core(x) and 2 <= x[2] <= len(P) - 3:
            key = frozenset(st)
            # stars at different offsets are translates; compare up to the 6 turns (the A/B/C labelling)
            canon = min((frozenset(frozenset(rot(p, t) for p in c_) for c_ in key) for t in range(6)), key=lambda s: sorted(sorted(c_) for c_ in s))
            starkinds.setdefault(L[x[2]], Counter())[canon] += 1
    # contacts across each layer plane
    cross = Counter()
    for k, V in C:
        for f in faces(k, V):
            zs = {p[2] for p in f}
            if len(zs) == 1 and all(core(p) for p in f):
                z = zs.pop(); others = [kk for kk, VV in C if f <= VV]
                if len(others) == 2 and 1 <= z <= len(P) - 2: cross[(L[z], ''.join(sorted(others)))] += 1
    print(f"   word {w}: contacts across planes (letter, cell kinds): {dict(cross)}")
    OK &= all((l == 'c' and kk == 'OT') or (l == 'h' and kk in ('OO', 'TT')) for l, kk in cross)
    # bipyramids at h planes: two T cells sharing a face in the plane
    # THE TURN at the middle layer k (an A layer is moved to the origin by relabelling: atoms at offset of P[k])
    k = len(P) // 2
    ou, ov = OFF[P[k]]
    sh = lambda p: (p[0] - ou, p[1] - ov, p[2])
    S0 = {sh(a) for a in S}
    for turn, lab in ((1, 'turn 60'), (2, 'turn 120 (positive control)')):
        S1 = {a if a[2] <= k else rot(a, turn) for a in S0}
        C1, H1, st1, hon1, core1, ok1 = analyse(S1, len(P), f"{name} {lab}")
        C0, H0, st0, _, _, _ = analyse(S0, len(P), f"{name} unturned")
        want = {h if max(p[2] for p in h) <= k else frozenset(rot(p, turn) for p in h) for h in H0}
        ins = lambda h: all(q2(p[0], p[1]) <= R2 - 2 for p in h)
        A1 = {h for h in H1 if ins(h)}; A0 = {h for h in want if ins(h)}
        kept = A1 == A0
        L1 = letters([{(0, 0): 'A', (1, 1): 'B', (2, 2): 'C'}[((a[0]) % 3, (a[1]) % 3)] for a in sorted({min(x for x in S1 if x[2] == z) for z in range(len(P))}, key=lambda a: a[2])])
        flipped = [z for z in L if L1.get(z) != L[z]]
        print(f"   {lab} at layer {k}: honeycomb {hon1}; every heptahedron kept whole (below unmoved, above turned) {kept} ({len(A1)} in region); letters flipped at {flipped}")
        if turn == 1: OK &= hon1 and kept and flipped == [k]
        else: OK &= hon1 and kept and flipped == []
    # NEGATIVE: upper half shifted by e1/3
    S2 = {a if a[2] <= k else (a[0] + 1, a[1], a[2]) for a in S0}
    *_, hon2, _, _ = analyse(S2, len(P), f"{name} shifted (negative control)")
    OK &= not hon2
print('STAR KINDS by letter of the atom\'s layer:')
for l, c in starkinds.items(): print(f"   {l}: {len(c)} kind(s), sizes {[len(s) for s in c]}, atoms {sum(c.values())}")
OK &= len(starkinds.get('c', {})) == 1 and len(starkinds.get('h', {})) == 1
sc = next(iter(starkinds['c'])); sh_ = next(iter(starkinds['h']))
twc = lambda s, t: frozenset(c_ if max(p[2] for p in c_) <= 0 else frozenset(rot(p, t) for p in c_) for c_ in s)
tw = any(twc(sc, t) == sh_ for t in (1, 3, 5)) or any(twc(sh_, t) == sc for t in (1, 3, 5))
print(f"h star = c star with its upper half turned 60 deg: {tw}")
OK &= tw
print('FINAL ok' if OK else 'FINAL FAIL')
