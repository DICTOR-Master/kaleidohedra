# Addition 1b (DICTO 8 Dec 2026): the Cellular-Frustruus of every nested pair of neighbouring stations of the stellation cycle
# (study 2026-11-25-stellation-cycle), exact in Q(sqrt5), from the cells of the face-plane arrangement. With Claude (Anthropic).
# Dodecahedral turn: D0 ⊂ sSD ⊂ GD ⊂ I1 ⊂ gSD ⊂ D3 (and the Chain of Karma pairs D0 ⊂ I1 ⊂ D3).
# Stations star-shaped from O: along a ray from O the set of planes passed only grows, and every rule is closed under subsets.
# Membership of a cell: the stellation rule of cycle.py (dstell_member, copied unchanged: B = the face planes of D0 a point lies beyond;
# pyramid |B| = 1, wedge B = 2 neighbours, spike B = 3 mutual neighbours); I1 and D3 by their face planes.
# For each pair: volume, number of cells, connected parts (cells joined through common faces of positive area), contact of the two
# boundaries (shared arrangement vertices; dimension of the contact), level of the cells.
# Controls: (+) cell counts 1, 12, 30, 20 per level (classical); sSD and GD have the 12 corners of I1, gSD the 20 of D3; the volumes of
# D0, I1, D3 from the cells equal the exact hull volumes; (−) GD tested against I0 (one step down) must fail containment.
import os, sys, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
t0 = time.time()
P2 = PHI * PHI
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
I0 = [roll((Q(0), PHI * a, Q(b)), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
D0 = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)] + \
     [roll((Q(0), (PHI - 1) * a, PHI * b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
def nadj(a, b): return dot(a, b) == PHI
def dstell_member(kind, normals):
    def member(sg):
        B = [i for i in range(len(normals)) if sg(i) > 0]
        if len(B) == 0: return True
        if len(B) == 1: return kind in ("ssd", "gd", "gsd")
        if len(B) == 2:
            if not nadj(normals[B[0]], normals[B[1]]): return False
            return kind in ("gd", "gsd")
        if len(B) == 3:
            a, b, c = [normals[i] for i in B]
            if not (nadj(a, b) and nadj(b, c) and nadj(a, c)): return False
            return kind == "gsd"
        return False
    return member
phi3 = PHI * PHI * PHI
Dpl = [(n, P2) for n in I0]                      # D0
I1pl = [(w, P2 * PHI) for w in D0]               # I1 = φ I0: w·x <= φ³
D3 = [vsc(phi3, v) for v in D0]; HD3 = hull(D3)
A = Arr(HD3, Dpl + I1pl)
H = [A.as_hull(c) for c in A.cells]
G = [A.interior(c) for c in A.cells]
print(f'{len(H)} cells in D3 ({time.time() - t0:.0f} s)', flush=True)
sgD = lambda g: (lambda i: (dot(Dpl[i][0], g) - Dpl[i][1]).sign())
inI1 = lambda g: all((dot(n, g) - d).sign() < 0 for n, d in I1pl)
lev = [sum(1 for i in range(12) if sgD(g)(i) > 0) for g in G]
mem = {'D0': [dstell_member('core', I0)(sgD(g)) for g in G], 'sSD': [dstell_member('ssd', I0)(sgD(g)) for g in G],
       'GD': [dstell_member('gd', I0)(sgD(g)) for g in G], 'I1': [inI1(g) for g in G], 'gSD': [dstell_member('gsd', I0)(sgD(g)) for g in G],
       'D3': [True] * len(G)}
vols = [volume(h) for h in H]
Adj = adjacency(H)
print(f'adjacency: {len(Adj)} pairs ({time.time() - t0:.0f} s)', flush=True)
bnd = set(range(len(HD3['planes'])))
vset = lambda ids: {vkey(v) for i in ids for v, t in A.cells[i]}
bverts = {vkey(v) for c in A.cells for v, t in c if t & bnd}
out, rows, ok = [], [], True
V = {k: sum((vols[i] for i in range(len(H)) if m[i]), ZERO) for k, m in mem.items()}
for k in V: out.append(f'{k}: volume {V[k]!r} = {V[k].f():.9f}')
ok &= V['D0'] == volume(hull(D0)) and V['I1'] == volume(hull([vsc(PHI, v) for v in I0])) and V['D3'] == volume(HD3)
# controls: layer counts in the stellation arrangement (cells of D0's 12 planes = merge cells split by I1's planes: count by sign vector)
def sigD(g): return tuple(sgD(g)(i) for i in range(12))
layers = {}
for g, m in zip(G, mem['gSD']):
    if m: layers.setdefault(sum(1 for s in sigD(g) if s > 0), set()).add(sigD(g))
cnt = {k: len(v) for k, v in sorted(layers.items())}; out.append(f'control: cells of the 12-plane stellation arrangement per level inside gSD: {cnt} (classical 1, 12, 30, 20)')
ok &= cnt == {0: 1, 1: 12, 2: 30, 3: 20}
def corners_of(ids):
    return hull([v for i in ids for v, t in A.cells[i]])['corners']
for k, target in (('sSD', [vsc(PHI, v) for v in I0]), ('GD', [vsc(PHI, v) for v in I0]), ('gSD', D3)):
    c = corners_of([i for i in range(len(H)) if mem[k][i]]); same = {vkey(v) for v in c} == {vkey(v) for v in target}
    out.append(f'control: hull of {k} has the corners of {"I1" if k != "gSD" else "D3"}: {same}'); ok &= same
# negative control: the containment test must fail for GD against I0 (the icosahedron one step down, w.x <= φ²)
bad = all(all((dot(w, G[i]) - P2).sign() < 0 for w in D0) for i in range(len(H)) if mem['GD'][i])
out.append(f'negative control: GD inside I0 reported {bad} (must be False)')
ok &= not bad
pairs = [('D0', 'sSD'), ('sSD', 'GD'), ('GD', 'I1'), ('I1', 'gSD'), ('gSD', 'D3'), ('D0', 'I1'), ('I1', 'D3')]
for a, b in pairs:
    assert all(mem[b][i] for i in range(len(H)) if mem[a][i]), f'{a} not inside {b}'
    F = [i for i in range(len(H)) if mem[b][i] and not mem[a][i]]
    comps = components(F, Adj)
    Pv = vset([i for i in range(len(H)) if mem[a][i]])
    outside = vset([i for i in range(len(H)) if not mem[b][i]]) | (bverts if b == 'D3' else set())
    touch = Pv & outside
    dim = 0 if not touch else int(np.linalg.matrix_rank(np.array([[float(x[0]) + float(x[1]) * 5 ** .5 for x in k] for k in touch]) -
                                                         np.array([[float(x[0]) + float(x[1]) * 5 ** .5 for x in next(iter(touch))]]), tol=1e-9))
    vf = V[b] - V[a]
    sizes = sorted({len(c) for c in comps}); cvol = sorted({repr(sum((vols[i] for i in c), ZERO)) for c in comps})
    levs = sorted({lev[i] for i in F})
    rows.append(dict(pair=f'{a} ⊂ {b}', vol=repr(vf), volf=vf.f(), share=(vf / V[b]).f(), ratio=repr(V[b] / V[a]), cells=len(F), parts=len(comps),
                     cells_per_part=sizes, part_volumes=cvol, levels=levs, contact_points=len(touch), contact_dim=dim))
    out.append(f'{a} ⊂ {b}: Frustruus {vf!r} = {vf.f():.9f} ({(vf / V[b]).f():.4f} of {b}); vol ratio {(V[b] / V[a])!r}; {len(F)} cells, levels {levs}; '
               f'{len(comps)} parts of {sizes} cells, part volume(s) {cvol}; boundaries meet in {len(touch)} arrangement vertices (span dim {dim})')
print('\n'.join(out))
json.dump(rows, open(os.path.join(HERE, '..', 'data', 'stell_frustrua.json'), 'w'), indent=1)
print(f'({time.time() - t0:.0f} s)')
print('FINAL ok' if ok else 'FINAL FAIL')
