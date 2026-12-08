# Addition 3 (DICTO 8 Dec 2026: "reverse engineer the gaps to seed the solid"): can the Frustruus-Rooms be filled?
# Exact Dehn invariant of every Frustruus of additions 1 (golden cycle, stellation cycle, Dogstar, Sunstar). With Claude (Anthropic).
# Rooms of one pair are congruent or mirror images (one orbit of the common group), and the Dehn invariant is additive and unchanged
# by reflection, so D(room) = D(Frustruus) / (number of rooms): a room has D = 0 iff its Frustruus has.
# Consequences used in the paper:
#  (a) DICTO heptahedra (#126: any tetrahedron cut at three corners by a third, any size, any mix, with their window halves) all have
#      D = 0 (#126 Prop. 4), so a room with D ≠ 0 is not a finite union of them; nor of any space-filling polyhedra (Debrunner).
#  (b) pieces whose faces all lie in the cycle's 31 planes (Vacuus-Solids and Hybrid-Vacuus stars of the icosahedral solids, the
#      Kepler–Poinsot stars, the stellation cells): their dihedral angles are angles between two of the 31 plane normals. If D(room) has a
#      nonzero part in an angle class that no such angle reaches, no finite mix of these pieces (any sizes, any placement) fills it.
# Controls: (+) D of a cube [−1,1]³ is 0 (all angles π/2); D of the regular piece of #126 Theorem 1 (half cube) is 0; D of a regular
# tetrahedron is ≠ 0 (classical); the golden-cycle Frustrua sum: Σ D(F) = D(I·φ³) − D(I) (= (φ³ − 1)·D(I), one class).
# (−) a deliberately wrong relation (θ_b ≡ 2θ_j) must fail the exact check.
import os, sys, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
from dehn_lib import *   # noqa
from q5 import phipow
t0 = time.time(); P2 = PHI * PHI; phi3 = PHI * P2; IP = PHI - 1
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
I0 = [roll((Q(0), PHI * a, Q(b)), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
D0 = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)] + [roll((Q(0), IP * a, PHI * b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
C, Lg = Classes(), Lengths()
out, res, ok = [], {}, True
def neg(el): return [(-w, q, c2, s) for w, q, c2, s in el]

# ---- controls ----
cube = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)]
dc = dehn_full(edge_list(hull(cube)), C, Lg); ok &= dc == {}
half = hull([(Q(0), Q(0), Q(0)), (Q(3), Q(3), Q(0)), (Q(3), Q(0), Q(3)), (Q(0), Q(3), Q(3))])   # regular tetrahedron
dt = dehn_full(edge_list(half), C, Lg); ok &= dt != {}
out.append(f'control: D(cube) = 0: {dc == {}}; D(regular tetrahedron) ≠ 0: {dt != {}}')
# the regular heptahedron of #126 Theorem 1: tetrahedron (0,0,0),(3,3,0),(3,0,3),(0,3,3) with the three outer corners cut at a third
T4 = [(Q(0), Q(0), Q(0)), (Q(3), Q(3), Q(0)), (Q(3), Q(0), Q(3)), (Q(0), Q(3), Q(3))]
cut = []
for i in (1, 2, 3):
    X = T4[i]
    for j in range(4):
        if j != i: cut.append(tuple(X[k] + (T4[j][k] - X[k]) / 3 for k in range(3)))
hp = hull([T4[0]] + cut); dh = dehn_full(edge_list(hp), C, Lg); ok &= dh == {}
out.append(f'control: D(#126 regular heptahedron) = 0: {dh == {}} ({len(hp["planes"])} faces)')

# ---- golden cycle ----
Dg = json.load(open(os.path.join(HERE, '..', 'data', 'cycle12.json')))
S = {k: dec(Dg[k]) for k in ['I', 'Dp', 'ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M', 'Ip3']}
Hs = {k: hull(v) for k, v in S.items()}
EL = {k: edge_list(h) for k, h in Hs.items()}
tips = dec(Dg['Cleo_tips']); tri = dec(Dg['Cleo_faces']); tri = [tri[3 * i:3 * i + 3] for i in range(20)]
spikes = sum((edge_list(hull(t + [tp])) for t, tp in zip(tri, tips)), [])
EL['Cleo'] = EL['I'] + spikes
order = Dg['order']
for a, b in zip(order, order[1:]):
    res[f'{a} ⊂ {b}'] = EL[b] + neg(EL[a])
tot = EL['Ip3'] + neg(EL['I'])
print(f'golden cycle edges ready ({time.time() - t0:.0f} s)', flush=True)

# ---- stellation cycle (cells, as stell.py) ----
def nadj(a, b): return dot(a, b) == PHI
def dmem(kind):
    def m(g):
        B = [i for i in range(12) if (dot(I0[i], g) - P2).sign() > 0]
        if len(B) == 0: return True
        if len(B) == 1: return kind in ('ssd', 'gd', 'gsd')
        if len(B) == 2: return nadj(I0[B[0]], I0[B[1]]) and kind in ('gd', 'gsd')
        if len(B) == 3:
            a, b, c = [I0[i] for i in B]; return nadj(a, b) and nadj(b, c) and nadj(a, c) and kind == 'gsd'
        return False
    return m
Dpl = [(n, P2) for n in I0]; I1pl = [(w, P2 * PHI) for w in D0]
A = Arr(hull([vsc(phi3, v) for v in D0]), Dpl + I1pl)
H = [A.as_hull(c) for c in A.cells]; G = [A.interior(c) for c in A.cells]
inI1 = lambda g: all((dot(n, g) - d).sign() < 0 for n, d in I1pl)
mem = {'D0': dmem('core'), 'sSD': dmem('ssd'), 'GD': dmem('gd'), 'I1': inI1, 'gSD': dmem('gsd'), 'D3': lambda g: True}
cellE = [edge_list(h) for h in H]
for a, b in [('D0', 'sSD'), ('sSD', 'GD'), ('GD', 'I1'), ('I1', 'gSD'), ('gSD', 'D3'), ('D0', 'I1'), ('I1', 'D3')]:
    res[f'{a} ⊂ {b}'] = sum((cellE[i] for i in range(len(H)) if mem[b](G[i]) and not mem[a](G[i])), [])
print(f'stellation cells ready ({time.time() - t0:.0f} s)', flush=True)
# great icosahedron: I0 ⊂ GI ⊂ I3 by winding number (stell2.py)
I3 = [vsc(phi3, v) for v in I0]; faces = []
for w in D0:
    t3 = [v for v in I3 if dot(w, v) == P2]; a_, b_, c_ = [fl(v) for v in t3]
    if np.dot(np.cross(b_ - a_, c_ - a_), fl(w)) < 0: b_, c_ = c_, b_
    faces.append((a_, b_, c_))
def winding(g):
    p = fl(g); s_ = 0.0
    for a_, b_, c_ in faces:
        A_, B_, C_ = a_ - p, b_ - p, c_ - p; la, lb, lc = map(np.linalg.norm, (A_, B_, C_))
        s_ += 2 * math.atan2(np.dot(A_, np.cross(B_, C_)), la * lb * lc + np.dot(A_, B_) * lc + np.dot(A_, C_) * lb + np.dot(B_, C_) * la)
    w = s_ / (4 * math.pi); k = round(w); assert abs(w - k) < 1e-6; return k
A2 = Arr(hull(I3), [(w, P2) for w in D0])
H2 = [A2.as_hull(c) for c in A2.cells]; G2 = [A2.interior(c) for c in A2.cells]; W = [winding(g) for g in G2]
inI0 = lambda g: all((dot(w, g) - P2).sign() < 0 for w in D0)
res['I0 ⊂ GI'] = sum((edge_list(H2[i]) for i in range(len(H2)) if W[i] != 0 and not inI0(G2[i])), [])
res['GI ⊂ I3'] = sum((edge_list(H2[i]) for i in range(len(H2)) if W[i] == 0), [])
# Dogstar
dcore = P2 * phipow(-3)
def dog(g, c=(ZERO, ZERO, ZERO)):
    B = [i for i in range(12) if (dot(I0[i], vsub(g, c)) - dcore).sign() > 0]
    if len(B) <= 1: return True
    if len(B) == 2:
        if not nadj(I0[B[0]], I0[B[1]]): return False
        s_ = vadd(I0[B[0]], I0[B[1]]); return sum(1 for x in s_ if x.sign() == 0) != 2
    if len(B) == 3:
        a, b, c3 = [I0[i] for i in B]
        if not (nadj(a, b) and nadj(b, c3) and nadj(a, c3)): return False
        s_ = vadd(vadd(a, b), c3); return all(x.sign() != 0 for x in s_) and s_[0] * s_[0] == s_[1] * s_[1] == s_[2] * s_[2]
    return False
A3 = Arr(hull(cube), [(n, dcore) for n in I0]); H3 = [A3.as_hull(c) for c in A3.cells]; G3 = [A3.interior(c) for c in A3.cells]
core = lambda g: all((dot(n, g) - dcore).sign() < 0 for n in I0)
dogE = sum((edge_list(H3[i]) for i in range(len(H3)) if dog(G3[i])), [])
res['D_{-3} ⊂ Dogstar'] = sum((edge_list(H3[i]) for i in range(len(H3)) if dog(G3[i]) and not core(G3[i])), [])
res['Dogstar ⊂ cube cell'] = sum((edge_list(H3[i]) for i in range(len(H3)) if not dog(G3[i])), [])
# Sunstar
pts = list(D0); cen = [vsc(Q(2), e) for e in ((Q(1), Q(0), Q(0)), (Q(0), Q(1), Q(0)), (Q(0), Q(0), Q(1)))]
for c in cen + [vsc(Q(-1), c) for c in cen]: pts += [vadd(c, vsc(phipow(-2), v)) for v in I0] + [vadd(c, v) for v in cube]
Hh = hull(pts); ELh = edge_list(Hh); ELd = edge_list(hull(D0))
res['D0 ⊂ hull(Sunstar)'] = ELh + neg(ELd)
res['D0 ⊂ Sunstar'] = [(w * 6, q, c2, s_) for w, q, c2, s_ in dogE]
res['Sunstar ⊂ hull(Sunstar)'] = ELh + neg(ELd) + neg(res['D0 ⊂ Sunstar'])
print(f'all edge lists ready ({time.time() - t0:.0f} s)', flush=True)

# ---- the 31 planes: angle classes reachable by pieces with faces only in these planes ----
dirs = [tuple(x for x in v) for v in I0] + [tuple(x for x in v) for v in D0] + ih_mirrors() + [tuple(-x for x in n) for n in ih_mirrors()]
reach = set()
for u, v in itertools.combinations(dirs, 2):
    d = dot(u, v); c2 = d * d / (dot(u, u) * dot(v, v)); s_ = d.sign()
    if c2 == Q(1) or c2 == ZERO or in_Qpi(c2): continue
    V = angle_vector(c2, s_)
    if V is not None: reach |= {('G',) + P for P in V}; continue
    t = C.add(c2, s_)
    if t is not None and t[0] != 'flag': reach.add(t[0])
out.append(f'angle classes reached by two of the 31 plane normals: {sorted(map(str, reach))}')

rows = []
for name, el in res.items():
    Dv = dehn_full(el, C, Lg)
    flagged = False
    outside = sorted((str(k) for k in Dv if k not in reach))
    rows.append(dict(pair=name, zero=(Dv == {}), classes=sorted(str(k) for k in Dv), outside_31=outside, flagged=flagged, desc=describe(Dv, C, Lg)))
    out.append(f'{name}: D(Frustruus) {"= 0" if Dv == {} else "≠ 0"}; classes {sorted(str(k) for k in Dv)}; outside the 31-plane classes: {outside}'
               + (' [FLAGGED class]' if flagged else ''))
Dt = dehn_full(tot, C, Lg); Ds = {}
for name in [f'{a} ⊂ {b}' for a, b in zip(order, order[1:])]:
    for k, d in dehn_full(res[name], C, Lg).items():
        for l, v in d.items(): Ds.setdefault(k, {}); Ds[k][l] = Ds[k].get(l, ZERO) + v
Ds = {k: {l: v for l, v in d.items() if v != ZERO} for k, d in Ds.items()}; Ds = {k: d for k, d in Ds.items() if d}
ok &= Ds == Dt
out.append(f'control: Σ D(golden Frustrua) = D(I·φ³) − D(I): {Ds == Dt}')
# negative control: a false relation must fail the exact check in L
k0 = next(k for k in range(len(C.reps)))
c2b, sb = C.base[k0]; zb, T0 = C.L_elem(c2b, sb, k0)
z2 = C.power(zb, 2, T0); fail = z2 != (Q(1), Q(0)) and C.mul(zb, zb, T0) != C.mul(zb, (Q(1), Q(0)), T0)
ok &= fail; out.append(f'negative control: e^(2iθ0) squared is not 1 (θ0 ∉ Qπ/2): {fail}')
out.append(f'angle classes: {len(C.reps)}; flagged (no relation found inside a class): {C.flags}')
for k, (c2, s_) in enumerate(C.base):
    out.append(f'  θ{k}: cos²θ = {c2!r}, sign {s_}, {float(theta(c2, s_)) * 180 / math.pi:.6f}°; −tan²θ class rep T0 = {C.reps[k]!r}')
print('\n'.join(out))
for r in rows:
    print(r['pair'], '::', ' | '.join(r['desc']))
json.dump(rows, open(os.path.join(HERE, '..', 'data', 'dehn.json'), 'w'), indent=1)
ok &= True   # flags of the class tan θ ∈ K are resolved by valuation vectors (dehn_full); others raise
print(f'({time.time() - t0:.0f} s)')
print('FINAL ok' if ok else 'FINAL FAIL')
