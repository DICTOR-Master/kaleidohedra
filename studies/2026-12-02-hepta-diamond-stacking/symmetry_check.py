# Two facts the paper's proof uses (exact, Fractions; with Claude (Anthropic), 2 Dec 2026):
# (S1) FACT, reported (first run: False, as it must be): the 120 degree turn about the bond is NOT a symmetry of the tiling: the
#      pieces' axes point along (1,1,1), the layer normal is (1,-1,-1). The proof does not use it.
# (S2) turning the upper half by 60 degrees about two different crossing bonds of the same plane gives the same tiling;
# (S3) the free planes: every piece lies in a slab 4m - 4 <= x - y - z <= 4m (checked on the box; the paper proves it in two lines).
# Control (negative): the turn by 60 degrees about the bond is NOT a symmetry of the regular tiling (else c = h).
import sys, copy
sys.argv = ['x', '3', '6']
exec(open('every_word.py').read().split("if __name__")[0])
L, RAD = 5, 12
P = build(L, RAD)
inner = lambda p: 6 < p['s0'] < 4 * L - 6 and p['r0'] < RAD - 6
keyset = lambda Q, sel: {frozenset(p['V']) for p in Q if sel(p)}
allkeys = {frozenset(p['V']) for p in P}
nb = bonds(P)
crossing = sorted(((i, j) for i in range(len(P)) for j in nb[i] if s(P[i]['c']) < 8 < s(P[j]['c']) and sub(P[j]['c'], P[i]['c']) == nv), key=lambda ij: P[ij[0]]['r0'])
a, b = crossing[0]; M = scl(Fr(1, 2), add(P[a]['c'], P[b]['c']))
def turned_whole(k):  # turn the WHOLE tiling by k*60 about the bond axis through M; inner pieces must land on pieces
    Rm = rotmat(k); return all(frozenset(mv(Rm, M, v) for v in p['V']) in allkeys for p in P if inner(p) and p['r0'] < RAD - 8)
S1 = turned_whole(2) and turned_whole(4)
NEG = not turned_whole(1)
# S2: upper half (s > 8) turned by 60 about bond 0 and about another crossing bond further out
a2, b2 = next((i, j) for i, j in crossing[1:] if P[i]['r0'] > 2)
M2 = scl(Fr(1, 2), add(P[a2]['c'], P[b2]['c']))
def upper(Mx):
    Rm = rotmat(1); return {frozenset(mv(Rm, Mx, v) for v in p['V']) for p in P if s(p['c']) > 8}
U1, U2 = upper(M), upper(M2)
# compare where both cover: pieces of U1 near the axis must be in U2 (the boxes differ at the rim)
near = lambda key: sum(float(dot(sub(v, scl(s(v) / 3, nv)), sub(v, scl(s(v) / 3, nv)))) for v in key) / len(key) < (RAD - 7) ** 2
S2 = all(k in U2 for k in U1 if near(k))
S3 = all(any(4 * m - 4 <= min(s(v) for v in p['V']) and max(s(v) for v in p['V']) <= 4 * m for m in range(-2, L + 3)) for p in P)
print(f"pieces {len(P)}; axis through {M}, second axis through {M2}")
print(f"(S1, a fact, not required) 120 and 240 degree turns about the bond are symmetries: {S1}")
print(f"(S2) the 60 degree turn of the upper half about two different crossing bonds gives the same pieces: {S2} ({sum(1 for k in U1 if near(k))} compared)")
print(f"(S3) every piece in one slab 4m-4 <= s <= 4m: {S3}")
print(f"NEGATIVE: the 60 degree turn is not a symmetry of the regular tiling: {NEG}")
# (S4) a lattice vector carries plane m to plane m - 1: (0,2,2) has s = -4 and is in L
S4 = s(F(0, 2, 2)) == -4
print(f"(S4) the lattice vector (0,2,2) moves every plane x - y - z = 4m to the next one down: {S4}")
print('FINAL ok' if S2 and S3 and S4 and NEG else 'FINAL FAIL')
