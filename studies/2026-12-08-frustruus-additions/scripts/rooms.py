# Addition 1d (DICTO 8 Dec 2026): Frustruus-Rooms of every pair, exact. A Frustruus-Room is a part of the Frustruus cut by the mirror
# planes both stations keep (as Pacioli's planes cut Frustruus (D0, Sunstar) into 8). SECTOR PILOT: one chamber of the common mirrors
# (a cone bounded by mirror planes) is cut out of the outer station, split by the face planes of both stations, and the Frustruus cells in
# it are joined through common faces; all chambers are congruent under the common group, so rooms = (chambers) x (parts in one chamber).
# Ih pairs: 15 mirrors, 120 chambers. Th pairs (Dogstar, Sunstar): the 3 coordinate mirrors, 8 chambers. With Claude (Anthropic).
# Controls: (+) the chamber volumes x chambers must give the Frustruus volume of cycle12/stell/stell2; (D0, hull) must give 8 rooms
# (Theorem 1 of the draft). (−) cutting with a mirror that is NOT common (a non-coordinate Ih mirror for the Sunstar) must break the
# congruence: the two halves of that octant differ in volume.
import os, sys, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
from q5 import phipow
t0 = time.time(); P2 = PHI * PHI; phi3 = PHI * P2; IP = PHI - 1
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
I0 = [roll((Q(0), PHI * a, Q(b)), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
D0 = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)] + [roll((Q(0), IP * a, PHI * b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
MIR = ih_mirrors(); COORD = [(Q(1), Q(0), Q(0)), (Q(0), Q(1), Q(0)), (Q(0), Q(0), Q(1))]
GEN = np.array([0.1234, 0.3141, 0.9412])          # a generic direction: its chamber is the pilot chamber


def chamber_body(Hq, mirrors):
    pl = []
    for n in mirrors:
        s = np.dot(fl(n), GEN); pl.append((n, ZERO) if s < 0 else (tuple(-x for x in n), ZERO))
    A = Arr(Hq, pl)
    for c in A.cells:
        g = A.interior(c)
        if all((dot(n, g) - d).sign() < 0 for n, d in pl): return hull(A.as_hull(c)['corners']), pl
    raise RuntimeError('no chamber cell')


def rooms(name, Hq, split, memP, memQ, mirrors, nch, vfr=None):
    body, pl = chamber_body(Hq, mirrors)
    A = Arr(body, split)
    H = [A.as_hull(c) for c in A.cells]; G = [A.interior(c) for c in A.cells]
    F = [i for i, g in enumerate(G) if memQ(g) and not memP(g)]
    Adj = adjacency([H[i] for i in F]); comps = components(range(len(F)), Adj)
    v = sum((volume(H[i]) for i in F), ZERO) * nch
    good = vfr is None or v == vfr
    return dict(pair=name, chambers=nch, parts_in_chamber=len(comps), rooms=nch * len(comps), vol_check=good,
                room_volumes=sorted({repr(sum((volume(H[F[i]]) for i in c), ZERO)) for c in comps}), cells=len(F)), good


def convex_mem(Hd):
    return lambda g: all((dot(n, g) - d).sign() < 0 for n, d in Hd['planes'])


out, rows, ok = [], [], True
# ---- golden cycle (Ih) ----
Dg = json.load(open(os.path.join(HERE, '..', 'data', 'cycle12.json')))
S = {k: dec(Dg[k]) for k in ['I', 'Dp', 'ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M', 'Ip3']}
Hs = {k: hull(v) for k, v in S.items()}
c12 = {r['pair']: r for r in json.load(open(os.path.join(HERE, '..', 'data', 'cycle12_frustrua.json')))}
tips = dec(Dg['Cleo_tips']); tri = dec(Dg['Cleo_faces']); tri = [tri[3 * i:3 * i + 3] for i in range(20)]
spk = [hull(t + [tp]) for t, tp in zip(tri, tips)]
inI = convex_mem(Hs['I'])
cleo = lambda g: inI(g) or any(convex_mem(s)(g) for s in spk)
spl = [p for s in spk for p in s['planes']]
pairs = [('I', 'Cleo'), ('Cleo', 'Dp')] + list(zip(['Dp', 'ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M'], ['ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M', 'Ip3']))
for a, b in pairs:
    if a == 'I': r, g = rooms('I ⊂ Cleo', Hs['Dp'], Hs['I']['planes'] + spl, inI, cleo, MIR, 120, volume(Hs['I']))
    elif a == 'Cleo': r, g = rooms('Cleo ⊂ Dp', Hs['Dp'], Hs['I']['planes'] + spl, cleo, convex_mem(Hs['Dp']), MIR, 120, Q(Fr(35, 18), Fr(-17, 54)))
    else: r, g = rooms(f'{a} ⊂ {b}', Hs[b], Hs[a]['planes'], convex_mem(Hs[a]), convex_mem(Hs[b]), MIR, 120, volume(Hs[b]) - volume(Hs[a]))
    ok &= g
    rows.append(r); out.append(f'{r["pair"]}: {r["parts_in_chamber"]} part(s) in one chamber -> {r["rooms"]} rooms; room volume(s) {r["room_volumes"]}')
    print(out[-1], f'({time.time() - t0:.0f} s)', flush=True)
# ---- stellation cycle, dodecahedral turn (Ih) ----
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
HD3 = hull([vsc(phi3, v) for v in D0])
inI1 = lambda g: all((dot(n, g) - d).sign() < 0 for n, d in I1pl)
memS = {'D0': dmem('core'), 'sSD': dmem('ssd'), 'GD': dmem('gd'), 'I1': inI1, 'gSD': dmem('gsd'), 'D3': lambda g: True}
VS = {'D0': Q(10, 2), 'sSD': Q(10, 10), 'GD': Q(30, 10), 'I1': Q(Fr(110, 3), Fr(50, 3)), 'gSD': Q(110, 50), 'D3': Q(550, 246)}   # stell.py
for a, b in [('D0', 'sSD'), ('sSD', 'GD'), ('GD', 'I1'), ('I1', 'gSD'), ('gSD', 'D3'), ('D0', 'I1'), ('I1', 'D3')]:
    r, g = rooms(f'{a} ⊂ {b}', HD3, Dpl + I1pl, memS[a], memS[b], MIR, 120, VS[b] - VS[a]); ok &= g
    rows.append(r); out.append(f'{r["pair"]}: {r["parts_in_chamber"]} part(s) in one chamber -> {r["rooms"]} rooms; room volume(s) {r["room_volumes"]}')
    print(out[-1], f'({time.time() - t0:.0f} s)', flush=True)
# ---- great icosahedron (Ih): winding number as in stell2.py ----
I3 = [vsc(phi3, v) for v in I0]; HI3 = hull(I3); faces = []
for w in D0:
    t3 = [v for v in I3 if dot(w, v) == P2]; a_, b_, c_ = [fl(v) for v in t3]
    if np.dot(np.cross(b_ - a_, c_ - a_), fl(w)) < 0: b_, c_ = c_, b_
    faces.append((a_, b_, c_))
def winding(g):
    p = fl(g); s = 0.0
    for a_, b_, c_ in faces:
        A_, B_, C_ = a_ - p, b_ - p, c_ - p; la, lb, lc = map(np.linalg.norm, (A_, B_, C_))
        s += 2 * math.atan2(np.dot(A_, np.cross(B_, C_)), la * lb * lc + np.dot(A_, B_) * lc + np.dot(A_, C_) * lb + np.dot(B_, C_) * la)
    w = s / (4 * math.pi); k = round(w); assert abs(w - k) < 1e-6; return k
inGI = lambda g: winding(g) != 0; inI0 = lambda g: all((dot(w, g) - P2).sign() < 0 for w in D0)
Ipl = [(w, P2) for w in D0]
for a, b, ma, mb, vf in (('I0', 'GI', inI0, inGI, Q(180, Fr(248, 3))), ('GI', 'I3', inGI, lambda g: True, Q(Fr(1420, 3), Fr(632, 3)))):
    r, g = rooms(f'{a} ⊂ {b}', HI3, Ipl, ma, mb, MIR, 120, vf); ok &= g
    rows.append(r); out.append(f'{r["pair"]}: {r["parts_in_chamber"]} part(s) in one chamber -> {r["rooms"]} rooms; room volume(s) {r["room_volumes"]}')
    print(out[-1], f'({time.time() - t0:.0f} s)', flush=True)
# ---- Dogstar and Sunstar (Th; common mirrors = the 3 coordinate planes) ----
dcore = P2 * phipow(-3)
def dog(g, c=(ZERO, ZERO, ZERO)):
    B = [i for i in range(12) if (dot(I0[i], vsub(g, c)) - dcore).sign() > 0]
    if len(B) <= 1: return True
    if len(B) == 2:
        if not nadj(I0[B[0]], I0[B[1]]): return False
        s = vadd(I0[B[0]], I0[B[1]]); return sum(1 for x in s if x.sign() == 0) != 2
    if len(B) == 3:
        a, b, c3 = [I0[i] for i in B]
        if not (nadj(a, b) and nadj(b, c3) and nadj(a, c3)): return False
        s = vadd(vadd(a, b), c3); return all(x.sign() != 0 for x in s) and s[0] * s[0] == s[1] * s[1] == s[2] * s[2]
    return False
cube = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)]; Hc = hull(cube)
Cpl = [(n, dcore) for n in I0]
core = lambda g: all((dot(n, g) - dcore).sign() < 0 for n in I0)
for a, b, ma, mb, vf in (('D_{-3}', 'Dogstar', core, dog, Q(216, -96)), ('Dogstar', 'cube cell', dog, lambda g: True, Q(2, 2))):
    r, g = rooms(f'{a} ⊂ {b}', Hc, Cpl, ma, mb, COORD, 8, vf); ok &= g
    rows.append(r); out.append(f'{r["pair"]}: {r["parts_in_chamber"]} part(s) in one chamber -> {r["rooms"]} rooms; room volume(s) {r["room_volumes"]}')
    print(out[-1], f'({time.time() - t0:.0f} s)', flush=True)
s2 = json.load(open(os.path.join(HERE, '..', 'data', 'stell2_frustrua.json')))
for r in s2:
    if 'octant' in r['pair']:
        rr = dict(pair=r['pair'].replace(' (octant)', '').split(' (')[0], chambers=8, parts_in_chamber=r['parts'], rooms=8 * r['parts'],
                  room_volumes=r['part_volumes'], source='stell2.py octant pilot')
        rows.append(rr); out.append(f'{rr["pair"]}: {rr["parts_in_chamber"]} part(s) in one octant -> {rr["rooms"]} rooms (from stell2.py)')
        if rr['pair'].startswith('D0 ⊂ hull'): ok &= rr['rooms'] == 8
# negative control: an Ih mirror that is not a coordinate plane cuts the (D0, hull) octant room into two halves of different volume
pts = list(D0)
cen = [vsc(Q(2), e) for e in COORD]
for c in cen + [vsc(Q(-1), c) for c in cen]: pts += [vadd(c, vsc(phipow(-2), v)) for v in I0] + [vadd(c, v) for v in cube]
Hh = hull(pts)
m = next(n for n in MIR if any(x.sign() > 0 for x in n) and any(x.sign() < 0 for x in n))   # a mirror crossing the positive octant
body, _ = chamber_body(Hh, COORD)
A = Arr(body, [(m, ZERO)] + Dpl)
half = [ZERO, ZERO]
for c in A.cells:
    g = A.interior(c)
    if all((dot(n, g) - P2).sign() < 0 for n in I0): continue
    half[0 if dot(m, g).sign() < 0 else 1] += volume(A.as_hull(c))
neg = half[0] != half[1] and half[0].sign() > 0 and half[1].sign() > 0
out.append(f'negative control: a non-common Ih mirror {tuple(repr(x) for x in m)} splits the (D0, hull) octant room into {half[0].f():.6f} + {half[1].f():.6f}: unequal {neg}')
ok &= neg
print('\n'.join(out[-3:]))
json.dump(rows, open(os.path.join(HERE, '..', 'data', 'rooms.json'), 'w'), indent=1)
print(f'({time.time() - t0:.0f} s)')
print('FINAL ok' if ok else 'FINAL FAIL')
