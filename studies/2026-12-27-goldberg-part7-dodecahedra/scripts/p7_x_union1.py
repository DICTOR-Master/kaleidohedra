"""(Variant p7_x_union1.py: 12-X with lateral edges from four 7-XXIX-1, pinwheel with prism g; model d < L, L - d = h free.)
Part VII (28 Dec 2026), one connected study (DICTO): Goldberg builds 12-X also from "four seven-faced space-fillers 7-XXIX or
7-XXIX-0 (two pairs of opposite hand)", and in 1982 (enneahedra, 9-XXX) calls the same solid "the 12-faced space-filler (66-92) made
of four 7-XXIX (two opposite-hand)". Part V (pinunions9.py) already found that union exactly: in the layer of Part III's pinwheel
triangular prisms (7-XXIX, Hepta7XXIX.lean pin3), with layers mirrored along z, pieces (0, 6, 54, 60) form a convex F12 E21 66-92.
Here: is that union our 12-X-0 (p7_x.py: Kershner type-3 hexagon E1 E2 E3 + reflections of P, kite caps, d = L), and for which P?
Method: vertex-edge graph isomorphisms union -> 12-X-0 (networkx), affine map fixed by E1, E2, E3 (top) and E1 (bottom), the other
seven corners solved exactly for P's barycentric (a, b). Affine maps keep convexity, faces and space filling, and the type-3
reflections are affine images of reflections, so an affine match means the union is a 12-X-0 member up to an affine map; then the
metric: with the union's true (Gram) metric, is E1 E2 E3 equilateral and are O's the reflections? FINAL ok when every f tested gives
a member. With Claude (Anthropic)."""
import os, sys, itertools
from fractions import Fraction as Fr
import sympy as sp, networkx as nx
P5 = os.path.expanduser('~/scratch/2026-12-23-goldberg-part5-enneahedra/scripts') if len(sys.argv) < 2 else sys.argv[1]
src = open(os.path.join(P5, 'pinunions9.py')).read(); G = {'__file__': os.path.join(P5, 'pinunions9.py'), '__name__': 'u9'}
exec(src[:src.index('allok = True')], G)
tri_cluster, unions, polyF, hullH, faces = G['tri_cluster'], G['unions'], G['polyF'], G['hullH'], G['faces']
def edges_of(V, H):
    Fs = [set(fc) for fc in faces(V, H)]     # faces as vertex sets: an edge = two corners sharing two faces
    return {frozenset((p, q)) for p, q in itertools.combinations(V, 2) if sum(1 for fc in Fs if p in fc and q in fc) >= 2}
a, b, h = sp.symbols('a b h')
def model():   # 12-X-0, L = 1, affine frame E1 = (0,0), E2 = (1,0), E3 = (0,1); P barycentric (1 - a - b... ) written as (w1, w2, w3)
    w1, w2, w3 = 1 - a - b, a, b
    bary = lambda u: (u[1], u[2])
    E = [(0, 0), (1, 0), (0, 1)]; P = bary((w1, w2, w3))
    O12 = bary((w1 + w3, w2 + w3, -w3)); O23 = bary((-w1, w2 + w1, w3 + w1)); O31 = bary((w1 + w2, -w2, w3 + w2))
    pts = {'E1t': (*E[0], 1), 'E2t': (*E[1], 1), 'E3t': (*E[2], 1), 'E1b': (*E[0], -1), 'E2b': (*E[1], -1), 'E3b': (*E[2], -1),
           'O12t': (*O12, h), 'O23t': (*O23, h), 'O31t': (*O31, h), 'O12b': (*O12, -h), 'O23b': (*O23, -h), 'O31b': (*O31, -h),
           'Pt': (*P, 2 - h), 'Pb': (*P, h - 2)}
    edges = set()
    for s in 'tb':
        for i, j in ((1, 2), (2, 3), (3, 1)):
            o = (f'O{i}{j}' if f'O{i}{j}t' in pts else f'O{j}{i}') + s
            edges |= {frozenset((f'P{s}', f'E{i}{s}')), frozenset((f'E{i}{s}', o)), frozenset((o, f'E{j}{s}'))}
    for k in (1, 2, 3): edges.add(frozenset((f'E{k}t', f'E{k}b')))
    for o in ('O12', 'O23', 'O31'): edges.add(frozenset((o + 't', o + 'b')))
    return pts, edges
mp, me = model(); MG = nx.Graph(); MG.add_edges_from(tuple(e) for e in me)
ok = True
for f in (Fr(1, 4), Fr(1, 3), Fr(1, 5), Fr(2, 5)):
    pcs, gram = tri_cluster(f, Fr(1, 2), True); u4 = unions(pcs, 4)
    hits = [(S, VJ, HJ) for k, L in u4.items() if k.startswith('F12 E24') for S, VJ, HJ in L]
    if not hits: print(f'f = {f}: no F12 E24 union'); ok = False; continue
    S, VJ, HJ = hits[0]; UG = nx.Graph(); UG.add_edges_from(tuple(e) for e in edges_of(VJ, HJ))
    sols = set(); metric = set()
    for iso in nx.algorithms.isomorphism.GraphMatcher(UG, MG).isomorphisms_iter():
        inv = {v: k for k, v in iso.items()}
        X = sp.Matrix([[*inv[n], 1] for n in ('E1t', 'E2t', 'E3t', 'E1b')]); Y = sp.Matrix([list(mp[n]) for n in ('E1t', 'E2t', 'E3t', 'E1b')])
        if X.det() == 0: continue
        T = X.inv() * Y; eqs = []
        for n in mp:
            r = sp.Matrix([[*inv[n], 1]]) * T; eqs += [sp.expand(r[0, j] - mp[n][j]) for j in range(3)]
        eqs = [e for e in eqs if e != 0]; s = sp.solve(eqs, [a, b, h], dict=True)
        for so in s:
            if a in so and b in so and all(sp.simplify(e.subs(so)) == 0 for e in eqs):
                sols.add((so[a], so[b], so.get(h)))
                # metric, in the union's own Gram metric: E1 E2 E3 equilateral, |E_i O_ij| = |E_i P| (O = true reflection of P)
                D = lambda m, n: G['d2'](inv[m], inv[n], gram)
                eq = D('E1t', 'E2t') == D('E2t', 'E3t') == D('E3t', 'E1t')
                refl = all(G['d2'](inv[f'E{i}t'][:2] + (0,), inv[o][:2] + (0,), gram) == G['d2'](inv[f'E{i}t'][:2] + (0,), inv['Pt'][:2] + (0,), gram) and G['d2'](inv[f'E{j}t'][:2] + (0,), inv[o][:2] + (0,), gram) == G['d2'](inv[f'E{j}t'][:2] + (0,), inv['Pt'][:2] + (0,), gram) for i, j, o in ((1, 2, 'O12t'), (2, 3, 'O23t'), (3, 1, 'O31t')))
                metric.add((eq, refl))
    print(f'f = {f}: union of pieces {S}, {len(VJ)} corners; affine 12-X members (P weights on E2, E3; h = height of the outer corners, E at 1):', sorted(map(lambda t: tuple(map(str, t)), sols)) or 'NONE', '; metric (equilateral, true reflections):', metric)
    ok &= metric == {(True, True)}
    ok &= bool(sols)
print('FINAL ok' if ok else 'FINAL FAIL')
