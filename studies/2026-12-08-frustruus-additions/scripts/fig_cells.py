# DICTO · dictospheres.com — figures for the Frustruus additions: the Frustruus parts of chosen pairs, drawn from the exact cells
# (frust_lib.Arr; coordinates exact, drawn in floats) with the house three.js renderer render3d.py (unchanged). With Claude (Anthropic).
# figA: golden cycle — I ⊂ Cleo star (20 parts), ID ⊂ O (12), rTI ⊂ TI (60), M ⊂ I·φ³ (one shell: one Frustruus-Room of 120 drawn).
# figB: stellation cycle — D0 ⊂ sSD (12), sSD ⊂ GD (30), GD ⊂ I1 (20), I1 ⊂ gSD (20), gSD ⊂ D3 (one shell: one room).
# Inner station: solid, in its app colour only where it is a Platonic solid (D violet, I blue), else pale stone; parts: neutral label
# colours, pulled apart along their centroid direction so the separation shows. Checks: the number of drawn parts equals the computed
# part count of cycle12.py / stell.py.
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
from q5 import phipow
REN = os.path.join(HERE, '..', '..', '2026-12-04-ekp-vacuus', 'renders', 'scripts'); sys.path.insert(0, REN)
from render3d import write  # noqa
OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
EDGE = '#2b261e'; KIND = ['#d6b46a', '#7f93a8', '#c99e95', '#9c7448', '#8f8a80', '#6f9a8d', '#a87ca0', '#c8c39a', '#5f6f86', '#b8604f']
VIOLET, BLUE, STONE = '#8a5cc4', '#3a70cd', '#e3d3b8'
P2 = PHI * PHI; phi3 = PHI * P2; IP = PHI - 1
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
I0 = [roll((Q(0), PHI * a, Q(b)), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
D0 = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)] + [roll((Q(0), IP * a, PHI * b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
GEN = np.array([0.1234, 0.3141, 0.9412])

def mesh(hulls, col, shift=np.zeros(3), alpha=1.0, edges=False, rad=0.003):
    V, T, E = [], [], []
    for Hd in hulls:
        base = len(V); V += [fl(c) + shift for c in Hd['corners']]
        for (n, d), f in zip(Hd['planes'], Hd['facets']):
            o = order_facet(Hd['corners'], f, n)
            nn = np.cross(fl(Hd['corners'][o[1]]) - fl(Hd['corners'][o[0]]), fl(Hd['corners'][o[2]]) - fl(Hd['corners'][o[0]]))
            if nn @ fl(n) < 0: o = o[::-1]
            T += [[base + o[0], base + a, base + b] for a, b in zip(o[1:-1], o[2:])]
            if edges: E += [[base + o[i], base + o[(i + 1) % len(o)], EDGE, None] for i in range(len(o))]
    return {'v': np.round(np.array(V), 6).tolist(), 't': T, 'c': [col] * len(T), 'a': alpha, 'tubes': E, 'rad': rad, 'balls': []}

def frustruus_parts(Hq, split, memP, memQ):
    A = Arr(Hq, split); H = [A.as_hull(c) for c in A.cells]; G = [A.interior(c) for c in A.cells]
    F = [i for i, g in enumerate(G) if memQ(g) and not memP(g)]
    comps = components(F, adjacency(H))
    return [[H[i] for i in c] for c in comps]

def chamber_room(Hq, split, memP, memQ):
    pl = []
    for n in ih_mirrors():
        s = np.dot(fl(n), GEN); pl.append((n, ZERO) if s < 0 else (tuple(-x for x in n), ZERO))
    A = Arr(Hq, pl)
    body = next(hull(A.as_hull(c)['corners']) for c in A.cells if all((dot(n, A.interior(c)) - d).sign() < 0 for n, d in pl))
    B = Arr(body, split); H = [B.as_hull(c) for c in B.cells]
    return [H[i] for i, c in enumerate(B.cells) if memQ(B.interior(c)) and not memP(B.interior(c))]

def scene(parts_cells, inner_hull, inner_col, view, pull=0.10, inner_alpha=1.0, glass=None):
    R = max(np.linalg.norm(fl(c)) for comp in parts_cells for Hd in comp for c in Hd['corners'])
    ps = []
    for k, comp in enumerate(parts_cells):
        cen = np.mean([fl(c) for Hd in comp for c in Hd['corners']], 0); u = cen / (np.linalg.norm(cen) + 1e-12)
        ps.append(mesh(comp, KIND[0], shift=pull * R * u))
    parts = [mesh([inner_hull], inner_col, alpha=inner_alpha, edges=True, rad=0.0028)] + ps
    if glass is not None: parts.append(mesh([glass], '#efe6d2', alpha=0.12, edges=True, rad=0.0018))
    E = R * (1 + pull) * 1.06; d = np.asarray(view, float); d /= np.linalg.norm(d)
    return {'E': float(E), 'dir': d.tolist(), 'parts': parts}

VIEW = [0.36, 0.52, 0.78]
out, ok = [], True
# ---------- figA: golden cycle ----------
Dg = json.load(open(os.path.join(HERE, '..', 'data', 'cycle12.json')))
S = {k: dec(Dg[k]) for k in ['I', 'Dp', 'ID', 'O', 'rTI', 'TI', 'M', 'Ip3']}; Hs = {k: hull(v) for k, v in S.items()}
cv = lambda Hd: (lambda g: all((dot(n, g) - d).sign() < 0 for n, d in Hd['planes']))
tips = dec(Dg['Cleo_tips']); tri = dec(Dg['Cleo_faces']); tri = [tri[3 * i:3 * i + 3] for i in range(20)]
spikes = [[hull(t + [tp])] for t, tp in zip(tri, tips)]
scA = [scene(spikes, Hs['I'], BLUE, VIEW, pull=0.08)]
pA = [20]
for a, b in (('ID', 'O'), ('rTI', 'TI')):
    comps = frustruus_parts(Hs[b], Hs[a]['planes'], cv(Hs[a]), cv(Hs[b])); pA.append(len(comps))
    scA.append(scene(comps, Hs[a], STONE, VIEW, pull=0.10))
room = chamber_room(Hs['Ip3'], Hs['M']['planes'], cv(Hs['M']), cv(Hs['Ip3']))
scA.append(scene([room], Hs['M'], STONE, VIEW, pull=0.0, inner_alpha=0.35, glass=Hs['Ip3']))
ok &= pA == [20, 12, 60]; out.append(f'figA parts drawn {pA} (expected [20, 12, 60]) and one room of M ⊂ I·φ³')
write(os.path.join(OUT, 'figA.html'), scA)
# ---------- figB: stellation cycle ----------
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
Dpl = [(n, P2) for n in I0]; I1pl = [(w, P2 * PHI) for w in D0]; HD3 = hull([vsc(phi3, v) for v in D0])
inI1 = lambda g: all((dot(n, g) - d).sign() < 0 for n, d in I1pl)
mem = {'D0': dmem('core'), 'sSD': dmem('ssd'), 'GD': dmem('gd'), 'I1': inI1, 'gSD': dmem('gsd'), 'D3': lambda g: True}
A = Arr(HD3, Dpl + I1pl); H = [A.as_hull(c) for c in A.cells]; G = [A.interior(c) for c in A.cells]; Adj = adjacency(H)
HD0 = hull(D0); HI1 = hull([vsc(PHI, v) for v in I0])
inner = {'D0': (HD0, VIOLET), 'sSD': None, 'GD': None, 'I1': (HI1, BLUE)}
scB, pB = [], []
for a, b in (('D0', 'sSD'), ('sSD', 'GD'), ('GD', 'I1'), ('I1', 'gSD')):
    F = [i for i in range(len(H)) if mem[b](G[i]) and not mem[a](G[i])]; comps = components(F, Adj); pB.append(len(comps))
    inn = [H[i] for i in range(len(H)) if mem[a](G[i])]
    sc = scene([[H[i] for i in c] for c in comps], HD0, VIOLET, VIEW, pull=0.06)
    sc['parts'][0] = mesh(inn, VIOLET if a == 'D0' else (BLUE if a == 'I1' else STONE), edges=False)
    scB.append(sc)
room = chamber_room(HD3, Dpl + I1pl, mem['gSD'], mem['D3'])
gin = [H[i] for i in range(len(H)) if mem['gSD'](G[i])]
sc = scene([room], HD0, STONE, VIEW, pull=0.0); sc['parts'][0] = mesh(gin, STONE, alpha=0.35); sc['parts'].append(mesh([HD3], '#efe6d2', alpha=0.10, edges=True, rad=0.0016))
scB.append(sc)
ok &= pB == [12, 30, 20, 20]; out.append(f'figB parts drawn {pB} (expected [12, 30, 20, 20]) and one room of gSD ⊂ D3')
write(os.path.join(OUT, 'figB.html'), scB)
print('\n'.join(out)); print('FINAL ok' if ok else 'FINAL FAIL')
