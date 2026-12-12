# Which DICTO Heptahedra can be built with Zometool (DICTO 12 Dec: "is there a build recipe we can make for zome tool for
# heptahedra?"). Zome directions in the icosahedral frame: blue = 2-fold (30), yellow = 3-fold (20), red = 5-fold (12);
# green (octahedral, sold separately) = the 2-fold axes of the cube frame that are not icosahedral. Strut lengths (centre to
# centre, relative): blue b_n = phi^n, yellow y_n = phi^n sqrt3/2, red r_n = phi^n sqrt(phi+2)/2 (n = 0, 1, 2).
# For each piece (tetrahedron from the solid's centre, three outer corners cut at 1/3): each edge's colour and its length in
# units of the shortest strut of that colour; integer multiples mean struts in a row. With Claude (Anthropic).
import itertools, numpy as np
p = (1 + 5 ** .5) / 2
def norm(v): return v / np.linalg.norm(v)
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
dod = [np.array(v, float) for v in itertools.product((1, -1), repeat=3)] + [np.array(v, float) for a in (1, -1) for b in (1, -1)
       for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
idd = [ (a + b) / 2 for a, b in itertools.combinations(ico, 2) if abs(np.linalg.norm(a - b) - 2) < 1e-9]
DIRS = {'red': [norm(v) for v in ico], 'yellow': [norm(v) for v in dod], 'blue': [norm(v) for v in idd]}
UNIT = {'blue': 1.0, 'yellow': 3 ** .5 / 2, 'red': (p + 2) ** .5 / 2}
def colour(d):
    d = norm(d)
    for c, L in DIRS.items():
        if any(abs(abs(d @ u) - 1) < 1e-9 for u in L): return c
    return None
def piece(O, X):   # X: three outer corners
    pts = [O]; E = []
    cut = {}
    for i, x in enumerate(X):
        others = [O] + [X[j] for j in range(3) if j != i]
        cut[i] = [x + (y - x) / 3 for y in others]
        pts += cut[i]
    for i in range(3):                       # cut triangles
        E += [(cut[i][a], cut[i][b]) for a, b in ((0, 1), (0, 2), (1, 2))]
        E.append((O, cut[i][0]))             # shortened radial edges
    for i, j in ((0, 1), (0, 2), (1, 2)):    # middle thirds of the face edges
        E.append((cut[i][1 + (j if j < i else j - 1)], cut[j][1 + (i if i < j else i - 1)]))
    return E
def report(name, E):
    rows = []
    for a, b in E:
        c = colour(b - a); L = np.linalg.norm(b - a)
        rows.append((c, round(L / UNIT[c], 6) if c else None))
    ok = all(c for c, _ in rows)
    from collections import Counter
    print(f'{name}: {len(E)} edges; all Zome directions (no green): {ok}; edges by colour and length in shortest-strut units:',
          dict(Counter(rows)))
O = np.zeros(3)
# I (Cleo-Icos): icosahedron of edge 2 (corners ico), one face
f = [v for v in itertools.combinations(ico, 3) if all(abs(np.linalg.norm(a - b) - 2) < 1e-9 for a, b in itertools.combinations(v, 2))][0]
report('I  Cleo-Icos (icosahedron edge 2)', piece(O, list(f)))
# D: dodecahedron, tetrahedron (centre, face centre, edge)
pent = None
for v in dod:
    nb = [w for w in dod if abs(np.linalg.norm(v - w) - 2 / p) < 1e-9]
    for a, b in itertools.combinations(nb, 2):
        n = np.cross(a - v, b - v); n = n / np.linalg.norm(n); d = n @ v
        face = [w for w in dod if abs(n @ w - d) < 1e-9]
        if len(face) == 5: pent = face; break
    if pent: break
C = sum(pent) / 5; e = [(a, b) for a, b in itertools.combinations(pent, 2) if abs(np.linalg.norm(a - b) - 2 / p) < 1e-9][0]
report('D  dodecahedron piece (centre, face centre, edge)', piece(O, [C, e[0], e[1]]))
# C: cube (corners of dod's cube), (centre, face centre, edge)
cube = [v for v in dod if all(abs(abs(x) - 1) < 1e-9 for x in v)]
Cc = np.array([1., 0, 0]); ce = [v for v in cube if v[0] > 0 and v[1] > 0]
report('C  cube piece (centre, face centre, edge)', piece(O, [Cc, ce[0], ce[1]]))
# O: octahedron (corners on the three 2-fold coordinate axes), centre + face
report('O  octahedron piece', piece(O, [np.array([1., 0, 0]), np.array([0, 1., 0]), np.array([0, 0, 1.])]))
# T: tetrahedron (alternate cube corners), centre + face
T = [np.array(v, float) for v in ((1, 1, 1), (1, -1, -1), (-1, 1, -1))]
report('T  tetrahedron piece', piece(O, T))

# Parts list (scale 3/2: every Cleo-Icos edge is 1 or 2 struts of one size): one piece and the 20-piece cluster round a centre.
def parts(pieces):
    segs = {}
    for E in pieces:
        for a, b in E:
            a2, b2 = a * 1.5, b * 1.5
            c = colour(b2 - a2); n = int(round(np.linalg.norm(b2 - a2) / UNIT[c]))
            for k in range(n):   # split into unit struts with balls between
                s = a2 + (b2 - a2) * k / n; t = a2 + (b2 - a2) * (k + 1) / n
                key = tuple(sorted((tuple(np.round(s, 6)), tuple(np.round(t, 6)))))
                segs[key] = c
    balls = {p for k in segs for p in k}
    from collections import Counter
    return dict(Counter(segs.values())), len(balls)
faces = [v for v in itertools.combinations(ico, 3) if all(abs(np.linalg.norm(a - b) - 2) < 1e-9 for a, b in itertools.combinations(v, 2))]
print('one Cleo-Icos piece: struts', parts([piece(O, list(f))])[0], ' balls', parts([piece(O, list(f))])[1])
print('cluster of 20 round one centre: struts', parts([piece(O, list(f)) for f in faces])[0], ' balls', parts([piece(O, list(f)) for f in faces])[1])
# smaller builds: the pieces round one 5-fold axis (a cap of 5) and round one 3-fold axis... (pieces sharing one icosahedron corner)
apex = ico[0]
cap = [f for f in faces if any(np.allclose(apex, v) for v in f)]
print('cap of 5 round one corner: struts', parts([piece(O, list(f)) for f in cap])[0], ' balls', parts([piece(O, list(f)) for f in cap])[1])
two = cap[:2]
print('two neighbouring pieces: struts', parts([piece(O, list(f)) for f in two])[0], ' balls', parts([piece(O, list(f)) for f in two])[1])
# DICTO's kits (12 Dec): per size 60 blue, 40 yellow, 24 red; 120 balls. Largest groups of pieces round one centre within
# 24 red, 60 blue, 120 balls (one strut size): search over connected sets of faces of the icosahedron.
adj = {i: [j for j in range(20) if i != j and sum(any(np.allclose(a, b) for b in faces[j]) for a in faces[i]) >= 1] for i in range(20)}
best = {}
def grow(S):
    r = parts([piece(O, list(faces[i])) for i in S]); red, blue = r[0].get('red', 0), r[0].get('blue', 0)
    if red > 24 or blue > 60 or r[1] > 120: return
    key = len(S)
    if key not in best or red < best[key][1]: best[key] = (sorted(S), red, blue, r[1])
    if len(S) >= 4: return
    for i in S:
        for j in adj[i]:
            if j not in S and j > min(S): grow(S | {j})
grow({0})
for n, (S, red, blue, balls) in sorted(best.items()): print(f'{n} pieces round one centre: {red} red, {blue} blue, {balls} balls')
