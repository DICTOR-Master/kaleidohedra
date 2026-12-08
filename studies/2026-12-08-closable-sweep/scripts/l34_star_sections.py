"""L34 (#89, #91): the "no section" search of #89 Section 6 (s11_star_polytopes.py, floating point, 3000 heights) redone EXACTLY.
Question (#89): is any of the eight golden cuts of the Kepler-Poinsot polyhedra (#89 Proposition 4) a section of one of the ten
Schlaefli-Hess regular star polytopes, in the only direction whose stabiliser contains the icosahedral group (a corner of the
600-cell, (1,0,0,0))? And is a Golden Cut Cube a central section in the A3 direction (1,1,0,0)?
Method (exact, Q(sqrt5), no floats in any decision; LEADS 1 of studies/2026-11-21-normaliz-queens, done here with exact linear
algebra instead of Normaliz): between consecutive corner heights every crossing point of a chord with the hyperplane x1 = h is
A + hB (A, B in Q(sqrt5)^3). If the section equals lambda * T (T a target corner set, either icosahedral orientation), each crossing
point is parallel to a target point: (A + hB) x t = 0 is linear in h, so the candidate heights are finitely many and exact.
Candidates common to several chords are then verified by building the whole section exactly and comparing corner sets.
Every corner height itself is tested directly.
Chord classes: all 8 of the 600-cell's corners (the edge classes of nine star polytopes: 12 and 20 neighbours) and the
{5/2,3,3} class of the 120-cell's corners (4 neighbours, edges meeting at 36 degrees).
Positive controls (must reproduce #89's float hits exactly): the 120-cell's own edges (4 hits: Greater Golden Cut Great
Dodecahedron twice, Greater Golden Cut Great Icosahedron, Greater Golden Cut Small Stellated Dodecahedron) and its 4-neighbour
class at 98.18 degrees (3 hits: Lesser Golden Cut Great Icosahedron, Small and Great Stellated Dodecahedron)."""
import itertools, sys, os, time, json
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI, sub, add, scl, dot, cross, iszero
from h4 import v600, v120
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)
Z = Q5(0)
def n2(u): return dot(u, u)

# ---------------- targets (exact)
ip = PHI - 1
ICO = [p for s in (1, -1) for t in (1, -1) for p in [(Z, Q5(s), PHI * t)]]
ICO = [tuple(p[(i - k) % 3] for i in range(3)) for p in ICO for k in range(3)]
DOD = [tuple(Q5(s) for s in sg) for sg in itertools.product((1, -1), repeat=3)] + \
      [tuple(p[(i - k) % 3] for i in range(3)) for s in (1, -1) for t in (1, -1) for p in [(Z, ip * s, PHI * t)] for k in range(3)]
s5 = Q5(0, 1)
def cut_chords(Vs, mult2, x):
    m = min(n2(sub(a, b)) for a, b in itertools.combinations(Vs, 2)) * mult2
    E = [(a, b) for a, b in itertools.combinations(Vs, 2) if n2(sub(a, b)) == m]
    assert len(E) == 30, len(E)
    return frozenset([add(a, scl(x, sub(b, a))) for a, b in E] + [add(b, scl(x, sub(a, b))) for a, b in E])
TARGETS = {'Greater Golden Cut Great Dodecahedron': (ICO, Q5(1), Q5(Fr(1, 3))),
           'Lesser Golden Cut Great Dodecahedron': (ICO, Q5(1), (Q5(7) - s5) / 22),
           'Greater Golden Cut Great Icosahedron': (ICO, PHI * PHI, Q5(1) / (PHI * PHI)),
           'Lesser Golden Cut Great Icosahedron': (ICO, PHI * PHI, Q5(1) / (PHI * s5)),
           'Greater Golden Cut Small Stellated Dodecahedron': (ICO, PHI * PHI, (Q5(7) + s5) / 22),
           'Lesser Golden Cut Small Stellated Dodecahedron': (ICO, PHI * PHI, Q5(Fr(1, 3))),
           'Greater Golden Cut Great Stellated Dodecahedron': (DOD, PHI * PHI * PHI * PHI, (Q5(7) + s5) / 22),
           'Lesser Golden Cut Great Stellated Dodecahedron': (DOD, PHI * PHI * PHI * PHI, Q5(Fr(1, 3)))}
T = {}
for k, (Vs, m2, x) in TARGETS.items():
    S = cut_chords(Vs, m2, x)
    T[(k, 'a')] = S
    T[(k, 'b')] = frozenset((p[1], p[0], p[2]) for p in S)     # the other icosahedral orientation (swap x, y)
cnt = {k: len(v) for k, v in T.items()}
chk(f'targets built exactly: {len(TARGETS)} golden cut star polyhedra x 2 orientations; distinct corners 60 each, except the Greater Golden '
    f'Cut Great Icosahedron (x = 1/phi^2), whose 60 cut points coincide in threes at the 20 corners of a dodecahedron: {sorted(set(cnt.values()))}',
    all(c == (20 if k[0] == 'Greater Golden Cut Great Icosahedron' else 60) for k, c in cnt.items()))

# ---------------- chord classes
def classes(V):
    d0 = {}
    for v in V[1:]: d0.setdefault(n2(sub(v, V[0])), 0); d0[n2(sub(v, V[0]))] += 1
    out = []
    for d2, nb in sorted(d0.items(), key=lambda kv: float(kv[0])):
        E = [(i, j) for i in range(len(V)) for j in range(i + 1, len(V)) if n2(sub(V[i], V[j])) == d2]
        out.append((d2, nb, E))
    return out

def edge_angles(V, d2):
    v0 = V[0]; nb = [v for v in V if n2(sub(v, v0)) == d2]
    return sorted(set(round(float(dot(sub(a, v0), sub(b, v0)) / d2), 9) for a, b in itertools.combinations(nb, 2)))

def section_at(V, E, h):
    pts = set()
    for i, j in E:
        a, b = V[i][0] - h, V[j][0] - h
        sa, sb = a.sign(), b.sign()
        if sa == 0: pts.add(V[i][1:])
        if sb == 0: pts.add(V[j][1:])
        if sa * sb < 0:
            t = a / (a - b); p = add(V[i], scl(t, sub(V[j], V[i]))); pts.add(p[1:])
    return frozenset(pts)

def match(S, Tset):
    if len(S) != len(Tset): return False
    p = next(iter(S)); pn = n2(p)
    for t in Tset:
        if not iszero(cross(p, t)): continue
        lam = dot(p, t) / n2(t)
        if lam.iszero(): continue
        if frozenset(tuple(x / lam for x in q) for q in S) == Tset: return True
    return False

def candidates_for_chord(V, i, j, Tset, lo, hi):
    """heights h in (lo, hi) where the chord's crossing point is parallel to a point of Tset; None = degenerate (all h)"""
    u, v = V[i], V[j]; du = v[0] - u[0]
    # p(h) = u + (h - u0)/du (v - u); 3D part: A + h B
    B = tuple(x / du for x in sub(v, u)[1:]); A = tuple(a - u[0] * b for a, b in zip(u[1:], B))
    out = set(); degen = False
    for t in Tset:
        a, b = cross(A, t), cross(B, t)
        if iszero(b):
            if iszero(a): degen = True
            continue
        k = next(m for m in range(3) if not b[m].iszero()); h = -a[k] / b[k]
        if all((a[m] + h * b[m]).iszero() for m in range(3)) and lo < h < hi: out.add(h)
    return None if degen else out

degenerate_intervals = []
def search(V, E, label):
    hits = []
    H = sorted(set(v[0] for v in V), key=float)
    # corner heights directly
    for h in H:
        S = section_at(V, E, h)
        for key, Tset in T.items():
            if match(S, Tset): hits.append((label, key, h, 'corner height' + (' (extreme: the hyperplane supports the corner set)' if h in (H[0], H[-1]) else '')))
    # open intervals
    for lo, hi in zip(H[:-1], H[1:]):
        cross_ch = [(i, j) for i, j in E if (V[i][0] <= lo and V[j][0] >= hi) or (V[j][0] <= lo and V[i][0] >= hi)]
        if len(cross_ch) < 20: continue            # the crossing set is fixed on the interval; at least 20 chords are needed for 20 corners
        for key, Tset in T.items():
            cand = None; used = 0
            for (i, j) in cross_ch:
                c = candidates_for_chord(V, i, j, Tset, lo, hi)
                if c is None: continue
                cand = c if cand is None else cand & c
                used += 1
                if not cand or used >= 6: break
            if cand is None:
                # every crossing chord meets the axis: p_c(h) = s_c(h) t_c with fixed target directions t_c (all |t| equal) and s_c
                # linear in h. A match needs the direction set of T (tested at the midpoint) and |s_c(h)| equal for all chords.
                hm = (lo + hi) / 2; Sm = section_at(V, E, hm)
                dirs_ok = len(Sm) == len(Tset) and all(any(iszero(cross(p, t)) for t in Tset) for p in Sm)
                degenerate_intervals.append((label, key, str(lo), str(hi), dirs_ok))
                if not dirs_ok: continue
                fs = []
                for (i, j) in cross_ch:
                    u, v = V[i], V[j]; du = v[0] - u[0]
                    B = tuple(x / du for x in sub(v, u)[1:]); A = tuple(a - u[0] * b for a, b in zip(u[1:], B))
                    t = next(t for t in Tset if iszero(cross(A, t)) and iszero(cross(B, t)))
                    k = next(m for m in range(3) if not t[m].iszero()); fs.append((A[k] / t[k], B[k] / t[k]))
                a0, b0 = fs[0]; cand = set(); whole = True
                for a1, b1 in fs[1:]:
                    for sg in (1, -1):
                        da, db = a1 - sg * a0, b1 - sg * b0
                        if db.iszero(): continue
                        hh = -da / db
                        if lo < hh < hi: cand.add(hh)
                    if not ((a1 == a0 and b1 == b0) or (a1 == -a0 and b1 == -b0)): whole = False
                if whole:
                    # one similarity class on the whole interval: every crossing point moves along its own ray at a common rate
                    common = set(cross_ch[0])
                    for (i, j) in cross_ch: common &= {i, j}
                    hits.append((label, key, f'({lo}, {hi})', 'whole interval' + (' (every chord through one corner: the scaled vertex figure)' if common else ' (no common corner)')))
                    continue
            for h in cand:
                S = section_at(V, E, h)
                if match(S, Tset): hits.append((label, key, h, 'interval'))
    return hits

V6 = v600(); V12 = v120()
results = {'600': [], '120': []}
t0 = time.time()
C6 = classes(V6)
chk(f'600-cell corners: {len(C6)} chord classes, neighbours {[c[1] for c in C6]}', len(C6) == 8)
for d2, nb, E in C6:
    hs = search(V6, E, f'600-cell corners, chord^2 {d2} ({nb} neighbours)')
    results['600'].append({'chord2': str(d2), 'neighbours': nb, 'chords': len(E), 'hits': [(k[0], k[1], str(h), w) for _, k, h, w in hs]})
    print(f'  600-cell chord^2 {d2} (~{float(d2):.6f}), {nb} neighbours, {len(E)} chords: {len(hs)} exact matches  [{time.time() - t0:.0f}s]', flush=True)
GGI = 'Greater Golden Cut Great Icosahedron'
chk('no section of any chord class of the 600-cell corners (all nine Schlaefli-Hess star polytopes on these corners) in the direction '
    '(1,0,0,0) has the corner set of any of the seven golden cuts with 60 distinct corners (exact, every height)',
    all(h[0] == GGI for r in results['600'] for h in r['hits']))
g6 = [(r['chord2'], h) for r in results['600'] for h in r['hits'] if h[0] == GGI]
print(f'  Greater Golden Cut Great Icosahedron (corner set = a dodecahedron\'s 20 corners): corner-set matches on 600-cell classes: {len(g6)}')
for c2, h in g6: print(f'     chord^2 {c2}: {h}')
C12 = classes(V12)
four = [(d2, nb, E) for d2, nb, E in C12 if nb == 4]
ang = {str(d2): edge_angles(V12, d2) for d2, nb, E in four}
print('  120-cell 4-neighbour classes, cos of edge angles:', ang)
cos36 = round(float((PHI) / 2), 9)
star = [c for c in four if edge_angles(V12, c[0]) == [cos36]]
chk(f'120-cell corners: exactly one 4-neighbour class with edges at 36 degrees (cos = phi/2): the edges of {{5/2,3,3}}', len(star) == 1)
own = four[0]                               # shortest chords: the 120-cell's own edges (108 degrees)
cos98 = [c for c in four if c is not own and c is not star[0] and abs(edge_angles(V12, c[0])[0] - (-0.1418)) < 0.01]
for (d2, nb, E), lab in [(star[0], '{5/2,3,3}'), (own, 'control: 120-cell edges'), (cos98[0] if cos98 else None, 'control: 98.18-degree class')]:
    if E is None: continue
    hs = search(V12, E, lab)
    edge2 = own[0]
    results['120'].append({'class': lab, 'chord2': str(d2), 'hits': [(k[0], k[1], str(h), w) for _, k, h, w in hs]})
    print(f'  {lab}: chord^2 {d2}: {len(hs)} exact matches: ' + '; '.join(f'{k[0]} ({k[1]}) at h = {h} ({w})' for _, k, h, w in hs) + f'  [{time.time() - t0:.0f}s]', flush=True)
r = {x['class']: x for x in results['120']}
chk('no section of {5/2,3,3} in the direction (1,0,0,0) has the corner set of any of the seven golden cuts with 60 distinct corners (exact)',
    all(h[0] == GGI for h in r['{5/2,3,3}']['hits']))
print('  {5/2,3,3}: Greater Golden Cut Great Icosahedron corner-set matches:', [h for h in r['{5/2,3,3}']['hits'] if h[0] == GGI])
edge = float(own[0]) ** .5
def pos_hits(lab):
    out = []
    for h in r[lab]['hits']:
        if h[0] == GGI or not (h[3] == 'interval' or h[3].startswith('corner height')): continue
        x = float(eval(h[2].replace('sqrt5', '5 ** .5'))) / edge
        out.append((h[0], round(x, 5)))
    return out
S11 = {'control: 120-cell edges': [('Greater Golden Cut Great Dodecahedron', 1.713525), ('Greater Golden Cut Great Dodecahedron', 2.256231),
                                   ('Greater Golden Cut Small Stellated Dodecahedron', 2.841641)],
       'control: 98.18-degree class': [('Lesser Golden Cut Great Icosahedron', 3.217140), ('Lesser Golden Cut Small Stellated Dodecahedron', 3.327051),
                                       ('Lesser Golden Cut Great Stellated Dodecahedron', 2.990712)]}
for lab, ref in S11.items():
    ph = pos_hits(lab)
    found = all(any(n == m and abs(xe - xr) < 1e-5 for m, xe in ph) for n, xr in ref)
    sym = sorted((n, x) for n, x in ph if x > 0) == sorted((n, -x) for n, x in ph if x < 0)
    extra = [(n, xe) for n, xe in ph if xe > 0 and not any(n == m and abs(xe - xr) < 1e-5 for m, xr in ref)]
    chk(f'positive control ({lab}): every float hit of #89 (s11, positive heights, h/edge) is found exactly {ref}; the exact hits are symmetric '
        f'under h -> -h (s11 searched h > 0 only); exact hits the float grid missed (at corner heights): {extra}', found and sym)
gg = [h for h in r['control: 120-cell edges']['hits'] if h[0] == GGI]
chk(f'positive control: #89\'s float hit "Greater Golden Cut Great Icosahedron" on the 120-cell edges (a dodecahedral layer of corners, '
    f'h/edge ~ 2.927) is among the exact corner-set matches: {[(h[2], h[3]) for h in gg]}', any('corner height' in h[3] for h in gg))
allg = [h for r_ in results['600'] for h in r_['hits']] + list(r['{5/2,3,3}']['hits'])
chk('every corner-set match of the Greater Golden Cut Great Icosahedron on a star polytope is either a section next to a corner (every '
    'crossing chord through that corner: the scaled vertex figure, whose faces are the regular polygons {q} of the cells\' vertex figures) '
    'or the supporting hyperplane at an extreme corner height (the faces lying in it: a cell, faces {5/2} or {5}); the golden cut has '
    '20 golden hexagons (sides 1/phi^3 : 1/phi^2 of the great icosahedron edge), so none is a match of faces',
    all(('vertex figure' in h[3]) or ('extreme' in h[3]) for h in allg))
results['degenerate_intervals'] = degenerate_intervals
print(f'  intervals where every crossing chord meets the axis (handled by the scale equations): {len(degenerate_intervals)}, direction set equal to a target in {sum(1 for d in degenerate_intervals if d[4])}')
json.dump(results, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'logs', 'l34_results.json'), 'w'), indent=1)
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
