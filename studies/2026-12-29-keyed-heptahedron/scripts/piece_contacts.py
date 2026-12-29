# piece_contacts.py -- tie 8, step 1 (exact). The piece, its 10 contacts in the regular tiling of #127, and the PINNED key.
# Purpose: (1) facts the proofs use (C3v, dihedral angles, 10 sub-faces, contact motions); (2) build the pinned key K_reg by
# closure (a mark on a contact patch forces the mate on the neighbour) and check that every mark has exactly one mate on the
# piece (hypothesis of the pinning lemma). Controls: a mirror contact and an order-3 contact must give a contradiction.
import sys, json, itertools
from geom import *
out = {}; ok = True
# --- the piece
assert len(HVERT) == 10
faces = {'X': SUB['X']}
for i in A: faces[f'Q{i}'] = SUB[f'hexQ{i}'] | SUB[f'triQ{i}']; faces[f'T{i}'] = SUB[f'T{i}']
for nme, f in faces.items():
    n = normal(f); assert all(dot(n, sub(v, sorted(f)[0])) == 0 for v in f), nme
hullQ = {nme: frozenset(v for v in f if v in HVERT) for nme, f in faces.items()}
sizes = sorted(len(f) for f in hullQ.values()); assert sizes == [3, 3, 3, 5, 5, 5, 6], sizes
sym = [g for g in SYMH if img(g, HVERT) == HVERT]; assert len(sym) == 6
import math
def outn(f):
    n = normal(f); c = centroid(HVERT)
    return n if dot(n, sub(sorted(f)[0], c)) > 0 else scal(-1, n)
cosd = {}
for (a, fa), (b, fb) in itertools.combinations(hullQ.items(), 2):
    if len(fa & fb) == 2:
        na, nb = outn(fa), outn(fb); c2 = dot(na, nb)**2 / (dot(na, na) * dot(nb, nb)); sg = 1 if dot(na, nb) > 0 else -1
        cosd[(a, b)] = (sg, c2)                      # cos(interior dihedral) = -cos(angle between outward normals)
kinds = sorted({(-sg, c2) for sg, c2 in cosd.values()})
print('edges', len(cosd), 'cos(interior dihedral) = sign*sqrt(c2):', [(sg, str(c2)) for sg, c2 in kinds])
assert len(cosd) == 15 and kinds == [(-1, Fr(1, 9)), (1, Fr(1, 9))]     # arccos(1/3) = 70.53 and arccos(-1/3) = 109.47: they add to 180
out['dihedral_cos'] = ['+1/3 (70.53 deg)', '-1/3 (109.47 deg)']; out['sector_control'] = 'the two angles add to exactly 180 degrees: the RD sector lemma of 12 Nov (120+120+120 only) FAILS for this piece'
# --- regular tiling: pieces g(H), g in L x {1, iota}; contacts = equal sub-faces
def nbrs(iota):
    res = []
    for a, b, c in itertools.product(range(-2, 3), repeat=3):
        l = add(add(scal(a, LB[0]), scal(b, LB[1])), scal(c, LB[2]))
        for e in (0, 1):
            g = comp(trans(l), iota) if e else trans(l)
            if g == ID: continue
            im = {img(g, f): nme for nme, f in SUB.items()}
            for nme, f in SUB.items():
                if f in im: res.append((nme, im[f], g, e, l))
    return res
vol = lambda T: abs(det3(cols(sub(T[1], T[0]), sub(T[2], T[0]), sub(T[3], T[0])))) / 6
vH = vol((V0, A[1], A[2], A[3])) * Fr(8, 9); cell = abs(det3(cols(*LB)))
assert 2 * vH == cell; print('volume: 2 pieces =', cell, '= one cell of L (regular tiling fills space by volume count + #127)')
rows = []
for design, iota in (('i', IOTA_I), ('C2', IOTA_C2)):
    N = nbrs(iota); assert len(N) == 10, len(N)
    assert sorted(n[0] for n in N) == sorted(SUB), 'each sub-face meets exactly one neighbour'
    for nme, pn, g, e, l in sorted(N, key=lambda r: r[0]):
        f = SUB[nme]; invol = comp(g, g) == ID; fixes = all(app(g, v) == v for v in f)
        order = None
        if img(g, f) == f:
            h = g; order = 1
            while not all(app(h, v) == v for v in f): h = comp(g, h); order += 1
        stack = all(s(v) == 0 for v in f) or all(s(v) == -4 for v in f)
        rows.append(dict(design=design, face=nme, partner_face=pn, motion='inverted copy' if e else 'translate', lattice=[str(x) for x in l],
                         involution=invol, order_on_patch=order, fixes_patch_pointwise=fixes, on_stacking_plane=stack))
        assert not fixes
        if design == 'i': print(f'  {nme:6s} meets {pn:6s} of the {"inverted copy" if e else "translate    "} involution {invol} order on patch {order} stacking plane {stack}')
out['contacts'] = rows
st = [r['face'] for r in rows if r['design'] == 'i' and r['on_stacking_plane']]; assert sorted(st) == ['T1', 'hexQ1', 'triQ1'], st
# --- pinned key by closure
def closure(nb, seeds):
    """nb: sub-face -> motion g of the neighbour across it. A mark (triple of points, label, charge q) on the patch forces the
    mark (g^-1 points, label, -q) on the piece. Returns triples or None on contradiction."""
    marks = {}; triples = []; todo = [(lab, 1, seed_triple(lab)) for lab in seeds]
    while todo:
        lab, q, pts = todo.pop()
        if pts[0] in marks:
            if marks[pts[0]] != (lab, 0, q): return None
            continue
        for k, p in enumerate(pts):
            if p in marks: return None
            marks[p] = (lab, k, q)
        triples.append((lab, q, pts))
        f = [nme for nme, ff in SUB.items() if all(in_poly(p, ff, normal(ff)) for p in pts)]; assert len(f) == 1
        g = nb[f[0]]; todo.append((lab, -q, tuple(app(inv(g), p) for p in pts)))
    return triples
for design, iota in (('i', IOTA_I), ('C2', IOTA_C2)):
    nb = {nme: g for nme, pn, g, e, l in nbrs(iota)}
    K = closure(nb, ['X'] + [f'hexQ{i}' for i in A] + [f'T{i}' for i in A])
    assert K is not None
    bumps = sum(1 for t in K if t[1] == 1); dents = len(K) - bumps
    mates = [sum(1 for u in K if u[0] == t[0] and u[1] == -t[1]) for t in K]
    onface = {nme: sum(1 for t in K if in_poly(t[2][0], f, normal(f))) for nme, f in SUB.items()}
    print(f'pinned key ({design} design): {bumps} bumps, {dents} dents, marks per sub-face {onface}, mates per mark {sorted(set(mates))}')
    assert bumps == dents == 7 and set(mates) == {1} and all(v >= 1 for v in onface.values())
    out[f'pinned_key_{design}'] = dict(bumps=bumps, dents=dents, per_subface=onface, every_mark_has_exactly_one_mate=True,
                                       triples=[(t[0], t[1], [[str(x) for x in p] for p in t[2]]) for t in K])
    # in-layer contacts connect the whole layer
    inl = [g for nme, pn, g, e, l in nbrs(iota) if nme not in ('hexQ1', 'triQ1', 'T1')]
    seen = {ID}; fr = [ID]
    for _ in range(4):
        nx = []
        for h in fr:
            for g in inl:
                k = comp(h, g)
                if k not in seen: seen.add(k); nx.append(k)
        fr = nx
    tl = {k[1] for k in seen if k[0] == I3}; inside = all(all(-4 <= s(v) <= 0 for v in img(k, HVERT)) for k in seen)
    conn = V(2, 2, 0) in tl and V(2, 0, 2) in tl and any(k[0] != I3 for k in seen) and inside
    print(f'  in-layer contacts (7 sub-faces): reach the layer lattice (2,2,0),(2,0,2) and the inverted copies, stay in the layer: {conn}')
    ok &= conn; out[f'layer_connected_{design}'] = conn
# --- controls (must FAIL): a neighbour that is the mirror image in the contact plane; a neighbour turned 120 about the hexagon axis
nI = {nme: g for nme, pn, g, e, l in nbrs(IOTA_I)}
n = SUB['X']; c = centroid(n)
refl = lambda nrm, c: (tuple(tuple(I3[i][j] - 2 * nrm[i] * nrm[j] / dot(nrm, nrm) for j in range(3)) for i in range(3)), scal(2 * dot(nrm, c) / dot(nrm, nrm), nrm))
mir = refl(V(1, 1, 1), c)
c1 = closure({**nI, 'X': mir}, ['X'])
rot3 = (PERMS[3], V0) if PERMS[3] != I3 and det3(PERMS[3]) == 1 else [(P, V0) for P in PERMS if det3(P) == 1 and P != I3][0]
c2 = closure({**nI, 'X': comp(IOTA_I, rot3)}, ['X']); c3 = closure({**nI, 'X': comp(comp(IOTA_I, rot3), comp(IOTA_I, rot3))}, ['X'])
print('controls: mirror contact keyable:', c1 is not None, '| contact inversion*C3 (order 6 on the patch) keyable:', c2 is not None, '| contact C3 (order 3) keyable:', c3 is not None)
assert c1 is None and c2 is not None and c3 is None
out['controls'] = dict(mirror_contact_keyable=False, order6_contact_keyable=True, order3_contact_keyable=False)
json.dump(out, open(sys.argv[1], 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
