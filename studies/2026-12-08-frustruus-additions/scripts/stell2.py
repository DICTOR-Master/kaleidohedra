# Addition 1c (DICTO 8 Dec 2026): the rest of the stellation cycle, exact in Q(sqrt5) from arrangement cells. With Claude (Anthropic).
# (a) icosahedral turn I0 ⊂ GI ⊂ I3 (great icosahedron of I0, corners I3). GI membership of a cell: winding number of the 20 star
#     faces (an integer; solid angles summed in floats, accepted only within 1e-6 of an integer) is nonzero.
# (b) the Dogstar (Hart's stellation 8; cycle.py's rule, copied unchanged): core D_{-3} ⊂ Dogstar ⊂ its cube cell [-1, 1]^3.
# (c) the Sunstar: D0 ⊂ Sunstar ⊂ hull(Sunstar): SECTOR PILOT in the octant x, y, z >= 0 (a Frustruus-Room of (D0, hull)), cells of
#     D0's planes and the three Dogstars at +2e; parts glued across the three coordinate mirrors afterwards.
# Controls: (+) vol(Dogstar) = 6 − 2√5 (cube 8 minus six roofs, roof = (vol D0 − 8)/6); vol(GI) classical relative to I3 (computed and
#     printed; the winding numbers must all be integers); the octant Frustruus of (D0, hull) = (314/3 − 2√5)/8 (frustruus_exact.py).
#     (−) a Dogstar rule that keeps all 30 wedges (cube-axis wedges included) must change vol(Dogstar).
import os, sys, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
t0 = time.time(); P2 = PHI * PHI; phi3 = PHI * P2; IP = PHI - 1
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
I0 = [roll((Q(0), PHI * a, Q(b)), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
D0 = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)] + [roll((Q(0), IP * a, PHI * b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
out, rows, ok = [], [], True

def pair_report(name, A, H, G, vols, Adj, mem, a, b, bound_is_b=False, extra=''):
    F = [i for i in range(len(H)) if mem[b][i] and not mem[a][i]]
    assert all(mem[b][i] for i in range(len(H)) if mem[a][i]), f'{a} not inside {b}'
    comps = components(F, Adj)
    vset = lambda ids: {vkey(v) for i in ids for v, t in A.cells[i]}
    bnd = set(range(A.nb))
    Pv = vset([i for i in range(len(H)) if mem[a][i]])
    outside = vset([i for i in range(len(H)) if not mem[b][i]])
    if bound_is_b: outside |= {vkey(v) for c in A.cells for v, t in c if t & bnd}
    touch = Pv & outside
    va = sum((vols[i] for i in range(len(H)) if mem[a][i]), ZERO); vb = sum((vols[i] for i in range(len(H)) if mem[b][i]), ZERO)
    vf = vb - va; cvol = sorted({repr(sum((vols[i] for i in c), ZERO)) for c in comps})
    r = dict(pair=name, vol=repr(vf), volf=vf.f(), ratio=repr(vb / va) if va != ZERO else None, cells=len(F), parts=len(comps),
             part_volumes=cvol, contact_points=len(touch), va=repr(va), vb=repr(vb))
    out.append(f'{name}: Frustruus {vf!r} = {vf.f():.9f}; vol {a} {va!r}, {b} {vb!r}; {len(F)} cells; {len(comps)} parts, volume(s) {cvol}; '
               f'boundaries meet in {len(touch)} arrangement vertices {extra}')
    return r, comps, F

# ---------- (b) Dogstar ----------
def nadj(a, b): return dot(a, b) == PHI
def dog_member(normals, all_wedges=False):
    def member(sg):
        B = [i for i in range(len(normals)) if sg(i) > 0]
        if len(B) == 0: return True
        if len(B) == 1: return True
        if len(B) == 2:
            if not nadj(normals[B[0]], normals[B[1]]): return False
            s = vadd(normals[B[0]], normals[B[1]])
            return all_wedges or sum(1 for x in s if x.sign() == 0) != 2
        if len(B) == 3:
            a, b, c = [normals[i] for i in B]
            if not (nadj(a, b) and nadj(b, c) and nadj(a, c)): return False
            s = vadd(vadd(a, b), c)
            return all(x.sign() != 0 for x in s) and s[0] * s[0] == s[1] * s[1] == s[2] * s[2]
        return False
    return member
from q5 import phipow
dcore = P2 * phipow(-3)
cube = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)]
Hc = hull(cube)
Cpl = [(n, dcore) for n in I0]
A = Arr(Hc, Cpl); A.nb = len(Hc['planes'])
H = [A.as_hull(c) for c in A.cells]; G = [A.interior(c) for c in A.cells]; vols = [volume(h) for h in H]; Adj = adjacency(H)
sg = lambda g: (lambda i: (dot(Cpl[i][0], g) - dcore).sign())
mem = {'core': [all(sg(g)(i) < 0 for i in range(12)) for g in G], 'Dogstar': [dog_member(I0)(sg(g)) for g in G], 'cube': [True] * len(G)}
bad = sum((vols[i] for i, g in enumerate(G) if dog_member(I0, True)(sg(g))), ZERO)
r1, c1, F1 = pair_report('D_{-3} ⊂ Dogstar', A, H, G, vols, Adj, mem, 'core', 'Dogstar')
r2, c2, F2 = pair_report('Dogstar ⊂ cube cell', A, H, G, vols, Adj, mem, 'Dogstar', 'cube', bound_is_b=True)
vdog = sum((vols[i] for i in range(len(H)) if mem['Dogstar'][i]), ZERO)
ok &= vdog == Q(6, -2); ok &= bad != vdog
out.append(f'control: vol(Dogstar) = 6 − 2√5: {vdog == Q(6, -2)}; negative control (all 30 wedges kept): {bad!r} differs: {bad != vdog}')
rows += [r1, r2]

# ---------- (a) great icosahedron ----------
Ipl = [(w, P2) for w in D0]                                  # I0 = {w.x <= φ²}
I3 = [vsc(phi3, v) for v in I0]; HI3 = hull(I3)
faces = []
for w in D0:
    tri = [v for v in I3 if dot(w, v) == P2]; assert len(tri) == 3
    a, b, c = [fl(v) for v in tri]
    if np.dot(np.cross(b - a, c - a), fl(w)) < 0: b, c = c, b
    faces.append((a, b, c))
def winding(p):
    s = 0.0
    for a, b, c in faces:
        A_, B_, C_ = a - p, b - p, c - p; la, lb, lc = map(np.linalg.norm, (A_, B_, C_))
        num = np.dot(A_, np.cross(B_, C_)); den = la * lb * lc + np.dot(A_, B_) * lc + np.dot(A_, C_) * lb + np.dot(B_, C_) * la
        s += 2 * math.atan2(num, den)
    w = s / (4 * math.pi); k = round(w); assert abs(w - k) < 1e-6, w
    return k
A2 = Arr(HI3, Ipl); A2.nb = len(HI3['planes'])
H2 = [A2.as_hull(c) for c in A2.cells]; G2 = [A2.interior(c) for c in A2.cells]; vols2 = [volume(h) for h in H2]
print(f'GI arrangement: {len(H2)} cells ({time.time() - t0:.0f} s)', flush=True)
Adj2 = adjacency(H2)
W = [winding(fl(g)) for g in G2]
mem2 = {'I0': [all((dot(w, g) - P2).sign() < 0 for w in D0) for g in G2], 'GI': [k != 0 for k in W], 'I3': [True] * len(G2)}
out.append(f'GI winding numbers met: {sorted(set(W))} (density 7 at the core is classical)')
ok &= W[[i for i in range(len(G2)) if mem2['I0'][i]][0]] in (7, -7)
r3, c3, F3 = pair_report('I0 ⊂ GI', A2, H2, G2, vols2, Adj2, mem2, 'I0', 'GI')
r4, c4, F4 = pair_report('GI ⊂ I3', A2, H2, G2, vols2, Adj2, mem2, 'GI', 'I3', bound_is_b=True)
rows += [r3, r4]

# ---------- (c) Sunstar, octant pilot ----------
centres = [vsc(Q(2), e) for e in ((Q(1), Q(0), Q(0)), (Q(0), Q(1), Q(0)), (Q(0), Q(0), Q(1)))]
pts = list(D0)
for c in centres + [vsc(Q(-1), c) for c in centres]:
    pts += [vadd(c, vsc(phipow(-2), v)) for v in I0] + [vadd(c, v) for v in cube]
Hh = hull(pts)
oct_planes = [((Q(-1), Q(0), Q(0)), Q(0)), ((Q(0), Q(-1), Q(0)), Q(0)), ((Q(0), Q(0), Q(-1)), Q(0))]
# the octant of the hull as a bounding body: clip the hull by the three coordinate planes
A3 = Arr(Hh, oct_planes)
oct_cell = [c for c in A3.cells if all(x.sign() >= 0 for x in A3.interior(c))]; assert len(oct_cell) == 1
Ho = A3.as_hull(oct_cell[0]); Ho = hull(Ho['corners'])
Dpl = [(n, P2) for n in I0]
dpl = [(n, dcore + dot(n, c)) for c in centres for n in I0]
A4 = Arr(Ho, Dpl + dpl); A4.nb = len(Ho['planes'])
H4 = [A4.as_hull(c) for c in A4.cells]; G4 = [A4.interior(c) for c in A4.cells]; vols4 = [volume(h) for h in H4]
print(f'Sunstar octant: {len(H4)} cells ({time.time() - t0:.0f} s)', flush=True)
Adj4 = adjacency(H4)
inD0 = lambda g: all((dot(n, g) - P2).sign() < 0 for n in I0)
def inDog(g, k):
    return dog_member(I0)(lambda i: (dot(I0[i], g) - dcore - dot(I0[i], centres[k])).sign())
mem4 = {'D0': [inD0(g) for g in G4], 'Sunstar': [inD0(g) or any(inDog(g, k) for k in range(3)) for g in G4], 'hull': [True] * len(G4)}
r5, c5, F5 = pair_report('D0 ⊂ Sunstar (octant)', A4, H4, G4, vols4, Adj4, mem4, 'D0', 'Sunstar')
r6, c6, F6 = pair_report('Sunstar ⊂ hull (octant)', A4, H4, G4, vols4, Adj4, mem4, 'Sunstar', 'hull', bound_is_b=True)
r7, c7, F7 = pair_report('D0 ⊂ hull (octant = one Frustruus-Room of Theorem 1)', A4, H4, G4, vols4, Adj4, mem4, 'D0', 'hull', bound_is_b=True)
room = sum((vols4[i] for i in F7), ZERO); ok &= room == Q(Fr(157, 12), Fr(-1, 4))
out.append(f'control: octant Frustruus (D0, hull) = 157/12 − √5/4: {room == Q(Fr(157, 12), Fr(-1, 4))}')
# glue the octant parts across the coordinate mirrors: a part continues into the mirror octant iff one of its cells has a facet of
# positive area on that coordinate plane (the mirror image of that facet is the same facet)
def glue(comps, F):
    on = []
    for comp in comps:
        s = set()
        for i in comp:
            for (n, d), f in zip(H4[i]['planes'], H4[i]['facets']):
                for ax in range(3):
                    if d == ZERO and all(n[k] == ZERO for k in range(3) if k != ax): s.add(ax)
        on.append(s)
    # parts of the whole space: union-find over 8 octant copies (sign patterns) x parts
    nodes = [(sgn, p) for sgn in itertools.product((0, 1), repeat=3) for p in range(len(comps))]
    par = {x: x for x in nodes}
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for sgn, p in nodes:
        for ax in on[p]:
            t = list(sgn); t[ax] ^= 1; par[find((sgn, p))] = find((tuple(t), p))
    return len({find(x) for x in nodes}), [sorted(s) for s in on]
for r, comps, F in ((r5, c5, F5), (r6, c6, F6), (r7, c7, F7)):
    n_all, on = glue(comps, F); r['parts_whole_space'] = n_all; r['octant_parts_meet_mirrors'] = on
    out.append(f'  {r["pair"]}: {len(comps)} parts in the octant (rooms of the 3 common mirrors: 8 x {len(comps)} = {8 * len(comps)}); '
               f'mirrors met per part {on}; parts in the whole space {n_all}')
rows += [r5, r6, r7]
print('\n'.join(out))
json.dump(rows, open(os.path.join(HERE, '..', 'data', 'stell2_frustrua.json'), 'w'), indent=1)
print(f'({time.time() - t0:.0f} s)')
print('FINAL ok' if ok else 'FINAL FAIL')
