# Addition 1a (DICTO 8 Dec 2026): the Cellular-Frustruus of every neighbouring pair of the twelve-station golden cycle of #35,
# exact in Q(sqrt5): volume, share of the outer station, tight (contact) or loose, contact corners/edges/faces, connected parts of
# the open Frustruus, the common mirrors (of the 15) and the rooms they cut. With Claude (Anthropic).
# Convex pairs: parts = components of the sphere of directions minus the contact set (radial map from the centre; both convex).
# Cleo pairs: the Frustruus as a union of exact convex pieces (spikes; inward pyramids + valley tetrahedra), parts by common faces.
# Controls: (+) the layer volumes of the cycle must equal the published ones (o-dharma, gap-pieces-exact, progenitors-exact) and the
# twelve layers must sum to vol(I·φ³) − vol(I) = (φ⁹ − 1)·vol(I); (−) a pair given in the wrong order must report 'inside False'.
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
D = json.load(open(os.path.join(HERE, '..', 'data', 'cycle12.json')))
S = {k: dec(D[k]) for k in ['I', 'Dp', 'ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M', 'Ip3']}
Hs = {k: hull(v) for k, v in S.items()}
vol = {k: volume(h) for k, h in Hs.items()}
mir = ih_mirrors(); assert len(mir) == 15
out, rows, ok = [], [], True
for k, h in Hs.items():
    kp = keeps(mir, h['corners'])
    out.append(f'{k}: {len(h["corners"])} corners, {len(h["planes"])} faces, vol {vol[k]!r} = {vol[k].f():.9f}; keeps {sum(kp)} of 15 mirrors')
    ok &= sum(kp) == 15
# Cleo star = I + 20 spikes (face triangle + tip)
tips = dec(D['Cleo_tips']); tri = dec(D['Cleo_faces']); tri = [tri[3 * i:3 * i + 3] for i in range(20)]
spikes = [hull(t + [tp]) for t, tp in zip(tri, tips)]
vsp = sum((volume(s) for s in spikes), ZERO); vol['Cleo'] = vol['I'] + vsp
# Cleo star -> D′: 12 inward pyramids (apex an I corner, base a D′ pentagon) + 30 valley tetrahedra (I edge + the two tips beside it)
I = S['I']; HD = Hs['Dp']
pyr = []
for (n, d), f in zip(HD['planes'], HD['facets']):
    apex = max(I, key=lambda v: dot(n, v).f()); pyr.append(hull([HD['corners'][i] for i in f] + [apex]))
e2 = min(dot(vsub(a, b), vsub(a, b)).f() for a, b in itertools.combinations(I, 2)); val = []
for a, b in itertools.combinations(I, 2):
    if abs(dot(vsub(a, b), vsub(a, b)).f() - e2) > 1e-9: continue
    two = [tp for t, tp in zip(tri, tips) if vkey(a) in {vkey(x) for x in t} and vkey(b) in {vkey(x) for x in t}]
    val.append(hull([a, b] + two))
vpv = sum((volume(p) for p in pyr + val), ZERO)
ok &= (vol['Cleo'] + vpv) == vol['Dp']
out.append(f'Cleo star: vol {vol["Cleo"]!r}; inward pyramids + valleys {vpv!r}; Cleo + both = vol D′ exactly: {(vol["Cleo"] + vpv) == vol["Dp"]}')
p1, adj1 = piece_parts(spikes); p2, adj2 = piece_parts(pyr + val)
order = D['order']
mirrors_common = 15   # every station keeps all 15 (checked above); the Cleo star too (I and the tips (2/3)·D are both Ih)
for A, B in zip(order, order[1:]):
    V = vol[B] - vol[A]
    if A == 'I':
        r = dict(inside=True, contact_corners='12 + 30 edges', parts=p1, kind='20 spikes (tetrahedra), edges of I shared', tight=True)
    elif A == 'Cleo':
        r = dict(inside=True, contact_corners='20 tips on D′ corners', parts=p2, kind=f'12 inward pyramids + 30 valley tetrahedra, {len(adj2)} common faces', tight=True)
    else:
        c = contact(Hs[A], Hs[B]); r = dict(c); r['tight'] = c['contact_corners'] > 0
        r['kind'] = f"{c['contact_corners']} corners of {A} on {c['Q_faces_touched']} faces of {B}; {c['contact_edges']} contact edges, {c['contact_faces']} contact faces"
        ok &= c['inside']
    rows.append(dict(pair=f'{A} ⊂ {B}', vol=repr(V), volf=V.f(), share=(V / vol[B]).f(), ratio=repr(vol[B] / vol[A]),
                     tight=r['tight'], parts=r['parts'], contact=r['kind'], thinnest=r.get('thinnest')))
    out.append(f'{A} ⊂ {B}: Frustruus {V!r} = {V.f():.9f} ({(V / vol[B]).f():.4f} of {B}); vol ratio {(vol[B] / vol[A])!r}; '
               f'{"tight" if r["tight"] else "LOOSE"}; parts {r["parts"]}; {r["kind"]}' + (f'; thinnest {r["thinnest"]:.6f}' if 'thinnest' in r else ''))
tot = vol['Ip3'] - vol['I']; phi9 = Q(38, 17)
ok &= tot == (phi9 - 1) * vol['I']
out.append(f'sum of the eleven Frustrua = vol I·φ³ − vol I = (φ⁹ − 1) vol I: {tot == (phi9 - 1) * vol["I"]}')
# published layer volumes (controls)
pub = {('RT', 'M'): Q(Fr(353, 72), Fr(-149, 72)) * 30, ('M', 'Ip3'): Q(Fr(1, 8), Fr(1, 18)) * 60}
for (a, b), v in pub.items():
    ok &= (vol[b] - vol[a]) == v; out.append(f'control {a}->{b} equals gap-pieces-exact: {(vol[b] - vol[a]) == v}')
neg = contact(Hs['ID'], Hs['Dp'])['inside']; out.append(f'negative control ID ⊂ D′ (wrong order) reports inside {neg} (must be False)')
ok &= not neg
print('\n'.join(out))
json.dump(rows, open(os.path.join(HERE, '..', 'data', 'cycle12_frustrua.json'), 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
