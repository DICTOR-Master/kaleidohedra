# Is the TRD's heptahedra build the RD's build with one half turned 60 deg about the 3-fold axis, the new pieces being exactly
# those at the turning plane? (DICTO 3 Dec: "maybe they create analog of trd or trd can be created from other parts"; #127 v2 step 0.)
# With Claude (Anthropic). Exact: a point (a, b, c) stands for (a, b*sqrt3, c*sqrt(2/3)); all arithmetic in Fractions.
# Construction as studies/2026-12-02-heptahedra-trd-and-stacking/trd_heptahedra.py: centre O, each face split through the
# foot n/2 (bond midpoint), one tetrahedron (O, foot, edge) per face edge; the heptahedron = its three outer corners cut at 1/3.
from fractions import Fraction as Fr
from itertools import combinations
H = Fr(1, 2)
def dot(p, q): return p[0]*q[0] + 3*p[1]*q[1] + Fr(2, 3)*p[2]*q[2]
def sub(p, q): return tuple(x - y for x, y in zip(p, q))
def rot(p, k):  # turn by k*60 deg about the z axis
    for _ in range(k % 6): p = (p[0]/2 - 3*p[1]/2, p[0]/2 + p[1]/2, p[2])
    return p
inplane = [rot((Fr(1), Fr(0), Fr(0)), k) for k in range(6)]
up = [(H, Fr(1, 6), Fr(1)), (-H, Fr(1, 6), Fr(1)), (Fr(0), Fr(-1, 3), Fr(1))]
NB = {'TRD': inplane + up + [(a, b, -c) for a, b, c in up], 'RD': inplane + up + [(-a, -b, -c) for a, b, c in up]}
def solve3(rows, rhs):
    M = [list(r) + [v] for r, v in zip(rows, rhs)]
    for i in range(3):
        piv = next((j for j in range(i, 3) if M[j][i] != 0), None)
        if piv is None: return None
        M[i], M[piv] = M[piv], M[i]
        for j in range(3):
            if j != i and M[j][i] != 0:
                f = M[j][i] / M[i][i]; M[j] = [x - f*y for x, y in zip(M[j], M[i])]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def build(nbrs):
    rows = [(n[0], 3*n[1], Fr(2, 3)*n[2]) for n in nbrs]; rhs = [dot(n, n)/2 for n in nbrs]
    V = set()
    for i, j, k in combinations(range(len(nbrs)), 3):
        p = solve3([rows[i], rows[j], rows[k]], [rhs[i], rhs[j], rhs[k]])
        if p is not None and all(dot(n, p) <= dot(n, n)/2 for n in nbrs): V.add(p)
    on = {v: {i for i, n in enumerate(nbrs) if dot(n, v) == dot(n, n)/2} for v in V}
    tets = []
    for i, n in enumerate(nbrs):
        F = tuple(x/2 for x in n); fv = [v for v in V if i in on[v]]
        for a, b in combinations(fv, 2):
            if len(on[a] & on[b]) >= 2: tets.append(frozenset([(Fr(0),)*3, F, a, b]))
    return V, tets
def shape(T):  # sorted squared edge lengths: congruence class up to mirror (a tetrahedron is fixed by its six edges up to labelling)
    P = list(T); return tuple(sorted(dot(sub(p, q), sub(p, q)) for p, q in combinations(P, 2)))
def side(T):
    cs = [p[2] for p in T]
    return 'up' if min(cs) >= 0 else 'down' if max(cs) <= 0 else 'across'
VT, TT = build(NB['TRD']); VR, TR = build(NB['RD'])
print(f"TRD: {len(VT)} vertices, {len(TT)} pieces; RD: {len(VR)} vertices, {len(TR)} pieces")
ok = len(VT) == len(VR) == 14 and len(TT) == len(TR) == 48
# the solid: TRD vertices = RD's upper vertices and the RD's lower vertices turned
for k in range(6):
    VV = {v for v in VR if v[2] >= 0} | {rot(v, k) for v in VR if v[2] < 0}
    print(f"turn {60*k:3d}: RD upper half + lower half turned = TRD vertex set: {VV == VT}")
from collections import Counter
for nm, Ts in (('RD', TR), ('TRD', TT)): print(nm, 'pieces by side of the plane z=0:', dict(Counter(side(T) for T in Ts)))
best = None
for k in range(6):
    RDt = {T for T in TR if side(T) == 'up'} | {frozenset(rot(p, k) for p in T) for T in TR if side(T) == 'down'}
    same = set(TT) & RDt
    print(f"turn {60*k:3d}: TRD pieces that are RD pieces (upper unmoved, lower turned): {len(same)}")
    if best is None or len(same) > best[1]: best = (k, len(same), same, RDt)
k, n, same, RDt = best
new = [T for T in TT if T not in same]; lost = [T for T in RDt if T not in set(TT)]
rdshape = {shape(T) for T in TR}
print(f"best turn {60*k} deg: {n} TRD pieces kept; {len(new)} new TRD pieces; {len(lost)} RD pieces not kept")
print('  new pieces by side:', dict(Counter(side(T) for T in new)), ' shape counts:', sorted(Counter(shape(T) for T in new).values()))
print('  new pieces congruent to the RD piece:', sum(shape(T) in rdshape for T in new))
print('  RD pieces not kept by side:', dict(Counter(side(T) for T in lost)))
print('  kept pieces by side:', dict(Counter(side(T) for T in same)))
# which faces: the new pieces lie on faces whose normal is in-plane (the six faces met by z=0)?
def facenormal(T, nbrs):
    for n in nbrs:
        if tuple(x/2 for x in n) in T: return n
fn = Counter((facenormal(T, NB['TRD'])[2] == 0) for T in new); print('  new pieces on the six faces crossing z=0:', fn.get(True, 0), 'elsewhere:', fn.get(False, 0))
# shapes of all TRD pieces (check against 2 Dec: 36 + 6 + 6)
print('TRD shape counts:', sorted(Counter(shape(T) for T in TT).values()), ' RD shape counts:', sorted(Counter(shape(T) for T in TR).values()))
# controls: positive = RD's own 120 deg symmetry keeps all 48; negative = a 30 deg-like mismatch: turning the RD's lower half by 60 does
# NOT give back the RD (it gives the TRD), so RD vs its turned self must keep fewer than 48
pos = {frozenset(rot(p, 2) for p in T) for T in TR} == set(TR)
negkeep = len(set(TR) & ({T for T in TR if side(T) == 'up'} | {frozenset(rot(p, 1) for p in T) for T in TR if side(T) == 'down'}))
print(f"CONTROL positive: RD build is unchanged by a 120 deg turn: {pos}; NEGATIVE: RD with lower half turned 60 keeps {negkeep} of its 48 pieces")
claim = n == 36 and len(new) == 12 and sorted(Counter(shape(T) for T in TT).values()) == [6, 6, 36]
print('FINAL ok' if ok and pos and negkeep < 48 else 'FINAL FAIL', '| twist claim (36 kept, 12 new, all new at the turning plane):', claim and fn.get(False, 0) == 0)
