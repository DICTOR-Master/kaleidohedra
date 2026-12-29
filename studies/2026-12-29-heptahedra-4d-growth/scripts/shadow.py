# shadow.py (29 Dec 2026): is the 3D whole-shell growth of DICTO's heptahedra a shadow or a section of a 4D growth? Exact, Q(sqrt5).
# PURPOSE: Question 2 of the tie "heptahedra growth in four dimensions": extend P3 of the Cleo-Icos study (12 Dec: one vertex star
# of the 5-cell, 16-cell, 600-cell shadows to the T, O, I heptahedra bodies) from the star to whole shells.
# Four tests on the vertex star of v in {3,3,3}, {3,3,4}, {3,3,5}:
#  1. the 3D growth carried by the 20 (8, 4) cell hyperplanes through v (the regular piece, cut by a third), projected along v;
#  2. the 4D growth (cut by a half) cut by the bent hypersurface s_v = 1/2 of the star's cones, then projected along v;
#  3. the 4D growth cut by flat hyperplanes at right angles to v (DICTO's slices);
#  4. the 4D body pieces of the star projected along v.
# usage: python shadow.py out.json
import sys, json, itertools, time
from fractions import Fraction as Fr
from collections import Counter
from q5 import *
t0 = time.time()
H3 = [(Fr(0), Fr(0), Fr(0))] + [tuple(Fr(int(i == k)) for i in range(3)) for k in range(3)] + \
     [p for p in set(itertools.permutations((Fr(1), Fr(1, 2), Fr(0))))]          # corners of {[0,1]^3, sum <= 3/2}
assert len(H3) == 10
def comps(total, k):
    if k == 1: return [(total,)]
    return [(a,) + r for a in range(total + 1) for r in comps(total - a, k - 1)]
def lin(A, B, s):
    x = A
    for bi, si in zip(B, s): x = vadd(x, vscale(si, bi))
    return x
def growth3d(A, Y, d, cut=Fr(1, 3), post=lambda x: x):
    """pieces of whole shell d of the tetrahedron (A; Y1, Y2, Y3) cut at its three outer corners; frozensets of corner keys."""
    out = set()
    if cut == Fr(1, 3):
        B = [vscale(Fr(2, 3), vsub(y, A)) for y in Y]; corners = H3
    else:                                                                      # control: cut by a half, steps of a half
        B = [vscale(Fr(1, 2), vsub(y, A)) for y in Y]
        corners = [tuple(map(Fr, u)) for u in itertools.product([0, 1], repeat=3) if sum(u) <= 2]
    for n in comps(d, 3):
        out.add(frozenset(vkey(post(lin(A, B, [n[i] + u[i] for i in range(3)]))) for u in corners))
    if d >= 1:
        for m in comps(d - 1, 3):
            out.add(frozenset(vkey(post(lin(A, B, [m[i] + 1 - u[i] for i in range(3)]))) for u in corners))
    return out
# the 4D piece: corners and edges of {[0,1]^4, sum <= 2} and of its point reflection
U = list(itertools.product([0, 1], repeat=4))
def half(kind):
    C = [u for u in U if (sum(u) <= 2 if kind == 'build' else sum(u) >= 2)]
    E = []
    for p, q in itertools.combinations(C, 2):
        dif = sum(a != b for a, b in zip(p, q))
        if dif == 1 or (dif == 2 and sum(p) == 2 and sum(q) == 2): E.append((p, q))
    Fc = []
    for i in range(4):
        for val in (0, 1):
            f = [u for u in C if u[i] == val]
            if len(f) >= 4: Fc.append(f)
    Fc.append([u for u in C if sum(u) == 2])
    return C, E, Fc
HALF = {k: half(k) for k in ('build', 'turned')}
for k in HALF: assert len(HALF[k][0]) == 11 and len(HALF[k][1]) == 28 and len(HALF[k][2]) == 9      # as piece4d.py: 11, 28, 26, 9
def rank(rows):
    A = [list(r) for r in rows]; rk = 0
    for c in range(len(A[0]) if A else 0):
        p = next((r for r in range(rk, len(A)) if A[r][c].sign() != 0), None)
        if p is None: continue
        A[rk], A[p] = A[p], A[rk]; iv = A[rk][c].inv()
        for r in range(len(A)):
            if r != rk and A[r][c].sign() != 0:
                f = A[r][c] * iv; A[r] = [x - f * y for x, y in zip(A[r], A[rk])]
        rk += 1
    return rk
out = {}; CHECKS = []
LINK = {'5-cell': 'tetrahedron (T)', '16-cell': 'octahedron (O)', '600-cell': 'icosahedron (I, the Cleo-Icos)'}
for name in ('5-cell', '16-cell', '600-cell'):
    V, cells = polytope(name); rec = {}
    v = V[0]; vv = dot(v, v)
    star = [c for c in cells if 0 in c]; link = sorted(set(i for c in star for i in c if i != 0))
    h = dot(V[link[0]], v); assert all(dot(V[i], v) == h for i in link)
    c0 = vscale(h / vv, v)
    proj = lambda x: vadd(x, vscale((h - dot(x, v)) / vv, v))
    assert vkey(proj(v)) == vkey(c0)
    rec['star'] = {'cells': len(star), 'link corners': len(link), 'link solid': LINK[name]}
    tets = [[V[i] for i in c if i != 0] for c in star]
    e2 = dot(vsub(tets[0][0], tets[0][1]), vsub(tets[0][0], tets[0][1]))
    assert all(dot(vsub(y, v), vsub(y, v)) == e2 for T in tets for y in T)             # the cells are regular
    rec['squash'] = {'edge^2 of the cell': repr(e2), '(centre to corner)^2 in the shadow': repr(dot(vsub(tets[0][0], c0), vsub(tets[0][0], c0)))}
    # ---- test 1: the regular 3D piece on the cell hyperplanes through v, projected along v ------------------------------
    t1 = {}
    for d in range(3):
        up = set(); down = set(); ctl = set()
        for T in tets:
            up |= growth3d(v, T, d, post=proj); down |= growth3d(c0, T, d); ctl |= growth3d(c0, T, d, cut=Fr(1, 2))
        assert len(up) == len(star) * (d + 1) ** 2 == len(down)
        t1[d] = {'pieces': len(up), 'shadow = whole shell of the link solid, piece by piece': up == down, 'control (pieces cut by a half)': up == ctl}
        assert up == down and up != ctl
        CHECKS.append(up == down and up != ctl)
    # where shell 1 lies: in the cell's hyperplane, outside the polytope (not on its surface)
    T = tets[0]; q = lin(v, [vscale(Fr(2, 3), vsub(y, v)) for y in T], [Fr(5, 4), Fr(1, 4), Fr(1, 4)])    # inside the piece moved by a1
    normals = []
    for c in [star[0]] + [c for c in cells if c != star[0]]:
        Nc = [r[0] for r in solve([list(V[i]) for i in c], [[ONE]] * 4)]; normals.append(tuple(Nc))
    N0 = normals[0]; assert dot(q, N0) == 1                                           # in the hyperplane of its cell
    viol = max(float(dot(q, Nn)) for Nn in normals); assert any(dot(q, Nn) > 1 for Nn in normals)
    t1['shell 1 leaves the surface'] = f'a point of a shell-1 piece lies in its cell hyperplane and outside the polytope (cell inequality {viol:.4f} > 1)'
    rec['test 1: growth on the cell hyperplanes through v, projected along v'] = t1
    # ---- test 2: the 4D growth cut by s_v = 1/2 (bent hypersurface), projected along v ----------------------------------
    t2 = {}
    def section_pieces(d, level):
        pieces = set(); allpts = []
        for T in tets:
            X = [v] + T                                                               # cone (O; v, a, b, c), steps X_i / 2
            B = [vscale(Fr(1, 2), x) for x in X]
            todo = [('build', (0,) + n) for n in comps(d, 3)] + ([('turned', (0,) + m) for m in comps(d - 1, 3)] if d >= 1 else [])
            for kind, n in todo:
                C, E, Fc = HALF[kind]; pts = []
                for p, q_ in E:
                    if p[0] != q_[0]:                                                 # the edge crosses 0 < s_v < 1
                        s = [Fr(n[i] + (p[i] if p[0] == 0 else q_[i])) for i in range(4)]; s[0] = level
                        if p[1:] != q_[1:]:                                           # octahedron edge: interpolate the other coordinates
                            lo, hi = (p, q_) if p[0] == 0 else (q_, p)
                            s = [Fr(n[i]) + lo[i] + (hi[i] - lo[i]) * level for i in range(4)]
                        pts.append(lin(qv(0, 0, 0, 0), B, s))
                allpts += pts
                pieces.add(frozenset(vkey(proj(x)) for x in pts))
        return pieces, allpts
    for d in range(3):
        sec, pts = section_pieces(d, Fr(1, 2))
        want = set()
        for T in tets: want |= growth3d(c0, [vadd(c0, vscale(Fr(3, 4), vsub(y, c0))) for y in T], d)
        ctl, _ = section_pieces(d, Fr(1, 3))
        assert all(len(p) == 10 for p in sec) and len(sec) == len(star) * (d + 1) ** 2
        t2[d] = {'pieces': len(sec), 'corners of each section': 10,
                 'section at s_v = 1/2, projected = whole shell of the link solid scaled by 3/4': sec == want,
                 'control (section at s_v = 1/3)': ctl == want}
        assert sec == want and ctl != want
        CHECKS.append(sec == want and ctl != want)
        if d == 0:
            dim = rank([list(vsub(x, pts[0])) for x in pts[1:]])
            t2['affine dimension of the section hypersurface over the star'] = dim
            # bent (4) for the 5-cell and 600-cell; FLAT (3) for the 16-cell, whose link lies in a hyperplane through the centre
            assert dim == {'5-cell': 4, '16-cell': 3, '600-cell': 4}[name]
    rec['test 2: 4D growth cut by s_v = 1/2, projected along v'] = t2
    # ---- test 3: flat slices at right angles to v ------------------------------------------------------------------------
    heights = sorted(set((dot(w, v) / vv).key() for w in V), key=lambda k: float(Q5(*k)))
    hs = [Q5(*k) for k in heights]
    levels = []
    for i, x in enumerate(hs):
        if 0 < i < len(hs) - 1: levels.append(('layer', x))
        if i + 1 < len(hs): levels.append(('between', (x + hs[i + 1]) * Fr(1, 2)))
    levels += [('quarter', Q5(Fr(1, 4))), ('quarter', Q5(Fr(3, 4)))]
    cones = [[V[i] for i in c] for c in cells]
    t3 = {}; DEPTH3 = 1 if name == '600-cell' else 3       # filled build to this depth (depth 1 already contains the polytope)
    def frank(P):
        return rank([[Q5(a - b) for a, b in zip(p, P[0])] for p in P[1:]]) if len(P) > 1 else 0
    for kind_l, t in levels:
        hist = Counter()
        for X in cones:
            hx = [dot(x, v) / vv * Fr(1, 2) for x in X]                               # height of one step along each ray
            for d in range(DEPTH3 + 1):
                todo = [('build', n) for n in comps(d, 4)] + ([('turned', m) for m in comps(d - 1, 4)] if d >= 1 else [])
                for kind, n in todo:
                    C, E, Fc = HALF[kind]
                    sg = {u: (hx[0] * (n[0] + u[0]) + hx[1] * (n[1] + u[1]) + hx[2] * (n[2] + u[2]) + hx[3] * (n[3] + u[3]) - t).sign() for u in C}
                    if not (any(s > 0 for s in sg.values()) and any(s < 0 for s in sg.values())): continue
                    corners = sum(1 for u in C if sg[u] == 0) + sum(1 for p, q_ in E if sg[p] * sg[q_] < 0)
                    faces = 0; flat = set()                                          # flat: 2-faces of the piece lying in the slice
                    for f in Fc:
                        if any(sg[u] > 0 for u in f) and any(sg[u] < 0 for u in f): faces += 1
                        else:
                            on = [u for u in f if sg[u] == 0]
                            if len(on) >= 3 and frank(on) == 2: flat.add(frozenset(on))
                    faces += len(flat)
                    hist[(d, corners, faces)] += 1
        tot = sum(hist.values()); hep = sum(c for (d, k, f), c in hist.items() if (k, f) == (10, 7))
        t3[f'{kind_l} {float(t):+.4f} ({t!r})'] = {'pieces cut': tot, 'sections with 10 corners and 7 faces': hep,
                                                    '(shell, corners, faces): count': {str(k): c for k, c in sorted(hist.items())}}
    rec['test 3: flat slices at right angles to v'] = t3
    allhep = [k for k, x in t3.items() if x['sections with 10 corners and 7 faces'] == x['pieces cut'] > 0]
    rec['test 3: depth of the filled build cut'] = DEPTH3
    assert (name == '16-cell') == bool(allhep)
    if name == '16-cell': assert all(k.startswith('quarter') for k in allhep) and len(allhep) == 2
    rec['test 3: slices made of heptahedra only'] = allhep
    # ---- test 4: the 4D body pieces of the star, projected along v -------------------------------------------------------
    sh = set(); outer = set()
    for T in tets:
        B = [vscale(Fr(1, 2), x) for x in [v] + T]
        P = frozenset(vkey(proj(lin(qv(0, 0, 0, 0), B, u))) for u in HALF['build'][0])
        want = frozenset(vkey(lin(c0, [vscale(Fr(1, 2), vsub(y, c0)) for y in T], u)) for u in itertools.product([0, 1], repeat=3) if sum(u) <= 2)
        assert P == want and len(P) == 7
        sh.add(P)
        for u in itertools.product([0, 1], repeat=3):
            if sum(u) == 2: outer.add(vkey(lin(c0, [vscale(Fr(1, 2), vsub(y, c0)) for y in T], u)))
    mids = set(vkey(vscale(Fr(1, 2), vadd(V[i], V[j]))) for i, j in itertools.combinations(link, 2) if dot(vsub(V[i], V[j]), vsub(V[i], V[j])) == e2)
    assert outer == mids
    CHECKS.append(outer == mids and (name == '16-cell') == bool(allhep))
    rec['test 4: shadow of the 4D body pieces of the star'] = {
        'pieces': len(sh), 'each shadow': 'the link tetrahedron (centre, a, b, c) cut at a, b, c by a half: 7 corners, 7 faces (3 four-sided, 4 triangles)',
        'outer corners = edge midpoints of the link solid': len(outer)}
    out[name] = rec
    print(name, 'done', f'{time.time() - t0:.0f}s', flush=True)
# ---- test 2 for a cell centre: the cones (O; C, F, e1, e2) or (O; C, a, b, c) of one cell, cut by s_C = 1/2, projected along C ----
def cen(ps):
    x = ps[0]
    for q in ps[1:]: x = vadd(x, q)
    return vscale(Fr(1, len(ps)), x)
def cell_cases():
    cs = {}
    C = qv(1, 0, 0, 0); T = []                                                         # tesseract (+-1)^4, cell x1 = 1 (a cube)
    for j in (1, 2, 3):
        for sj in (1, -1):
            k, l = [m for m in (1, 2, 3) if m != j]
            for fix, free in ((k, l), (l, k)):
                for sf in (1, -1):
                    F = [1, 0, 0, 0]; F[j] = sj; e1 = list(F); e1[fix] = sf; e2_ = list(e1); e1[free] = 1; e2_[free] = -1
                    T.append([qv(*F), qv(*e1), qv(*e2_)])
    cs['tesseract, one cell (cube: C heptahedra)'] = (C, T, 24)
    oct_ = []                                                                          # 24-cell, cell x1 = 1 (an octahedron)
    for j in (1, 2, 3):
        for sj in (1, -1):
            e = [1, 0, 0, 0]; e[j] = sj; oct_.append(qv(*e))
    T = [list(tr) for tr in itertools.combinations(oct_, 3) if all(dot(p, q) == 1 for p, q in itertools.combinations(tr, 2))]
    cs['24-cell, one cell (octahedron: O heptahedra)'] = (C, T, 8)
    V6 = v600(); adj, cells6 = cells600(V6)                                            # 120-cell (Red Queen) as the dual of the 600-cell
    w = lambda c: vadd(vadd(V6[c[0]], V6[c[1]]), vadd(V6[c[2]], V6[c[3]]))
    st = [c for c in cells6 if 0 in c]; C = cen([w(c) for c in st]); T = []
    for a in adj[0]:
        ring = [c for c in st if a in c]; F = cen([w(c) for c in ring])
        for c1, c2 in itertools.combinations(ring, 2):
            if len(set(c1) & set(c2)) == 3: T.append([F, w(c1), w(c2)])
    cs['120-cell (Red Queen), one cell (dodecahedron: D heptahedra)'] = (C, T, 60)
    return cs
for cname, (C, tets, ntet) in cell_cases().items():
    assert len(tets) == ntet
    cc = dot(C, C); assert all(dot(y, C) == cc for T in tets for y in T)                # the cell lies in the hyperplane x.C = C.C
    proj = lambda x: vadd(x, vscale((cc - dot(x, C)) / cc, C))
    rec = {'tetrahedra of the cell from its centre': ntet}
    for d in range(3):
        sec = set(); ctl = set()
        for T in tets:
            B = [vscale(Fr(1, 2), x) for x in [C] + T]
            todo = [('build', (0,) + n) for n in comps(d, 3)] + ([('turned', (0,) + m) for m in comps(d - 1, 3)] if d >= 1 else [])
            for kind, n in todo:
                Cc, E, Fc = HALF[kind]
                for level, acc in ((Fr(1, 2), sec), (Fr(1, 3), ctl)):
                    pts = []
                    for p, q_ in E:
                        if p[0] != q_[0]:
                            lo, hi = (p, q_) if p[0] == 0 else (q_, p)
                            pts.append(lin(qv(0, 0, 0, 0), B, [Fr(n[i]) + lo[i] + (hi[i] - lo[i]) * level for i in range(4)]))
                    acc.add(frozenset(vkey(proj(x)) for x in pts))
        want = set()
        for T in tets: want |= growth3d(C, [vadd(C, vscale(Fr(3, 4), vsub(y, C))) for y in T], d)
        rec[d] = {'pieces': len(sec), 'section at s_C = 1/2, projected = whole shell of the cell scaled by 3/4': sec == want,
                  'control (section at s_C = 1/3)': ctl == want}
        assert sec == want and ctl != want and len(sec) == ntet * (d + 1) ** 2
        CHECKS.append(sec == want and ctl != want)
    out[cname] = rec
    print(cname, 'done', f'{time.time() - t0:.0f}s', flush=True)
ok = len(CHECKS) == 3 * 3 + 3 * 3 + 3 + 3 * 3 and all(CHECKS)
out['FINAL'] = 'ok' if ok else 'FAIL'
json.dump(out, open(sys.argv[1], 'w'), indent=1)
for name in ('5-cell', '16-cell', '600-cell'):
    r = out[name]; print(name, json.dumps({k: r[k] for k in r if not k.startswith('test 3: flat')}, indent=1))
    for k, x in r['test 3: flat slices at right angles to v'].items(): print('  ', k, x['pieces cut'], x['sections with 10 corners and 7 faces'])
for k in out:
    if 'one cell' in k: print(k, json.dumps(out[k]))
print('FINAL ok' if ok else 'FINAL FAIL: a shadow or section check did not hold')
