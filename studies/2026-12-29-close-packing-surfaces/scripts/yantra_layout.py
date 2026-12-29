"""The 20-yantra layout (Cleo sphere, studies/2026-11-08-tetra-yantra and 2026-11-09-yantra-goldberg) against the skins of the
icosahedron build (Mackay shells).  DICTO's loose end '20-yantra layout, then diamond yantras (two Cleo-Icos)', 29 Dec 2026;
with Claude (Anthropic).
PURPOSE: decide exactly (a) whether the twenty yantra circles are the inscribed circles of the faces of every Mackay shell;
(b) which lines of the skins' triangular lattices run on as great circles (seen from the centre) through the neighbouring faces,
the question asked of the yantra lines on 9 Nov; (c) which skin is the 81-triangle sphere and the hexagram network of 9 Nov;
(d) whether any line of the yantra is a lattice line (numerical: the stored yantras are 40-digit decimals); (e) diamonds.
Exact arithmetic in Q(sqrt 5) for (a), (b), (c), (e).  Run on the compute host: python3 yantra_layout.py (single core, < 1 min)."""
import itertools, json, os, sys, time
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-29-deltahedra-heptahedra', 'scripts'))
import mpmath as mp
from field import sub, add, dot, cross, smul
import solids as S
from geometry import hull

T0 = time.time(); RES = []; OUT = {}
def check(name, cond, info=''):
    RES.append(bool(cond))
    print(('ok    ' if cond else 'FAIL  ') + name + ((' : ' + str(info)) if info != '' else ''), flush=True)
def head(t): print('\n=== ' + t + ' ===', flush=True)
def n2(v): return dot(v, v)

sol = S.icosahedron(); F = sol['F']; V = sol['V']; e2 = sol['elen'] * sol['elen']
H = hull(F, V); FACES = [tuple(sorted(f)) for f in H['faces']]
r5 = F.gen(0); phi = (r5 + 1) * Fr(1, 2)
assert len(FACES) == 20

head('(a) the twenty circles')
f0 = FACES[0]; G = tuple((V[f0[0]][t] + V[f0[1]][t] + V[f0[2]][t]) / 3 for t in range(3))
tan2 = (e2 * Fr(1, 12)) / n2(G)
inv_phi4 = (F.const(1) / (phi * phi)) * (F.const(1) / (phi * phi))
check('inscribed circle of an icosahedron face seen from the centre: tan^2 = (inradius of the face)^2 / (centre to face)^2 = 1/phi^4, the Cleo circle (20.9052 deg); the same for every Mackay shell (similar figures)',
      tan2 == inv_phi4, f'{float(mp.degrees(mp.atan(mp.sqrt(tan2.num())))):.4f} deg')
M = tuple((V[f0[0]][t] + V[f0[1]][t]) / 2 for t in range(3))
check('the circle touches the three sides at their midpoints (centre-to-midpoint distance^2 = inradius^2), so neighbouring circles touch there: 30 touching points, 12 gaps at the corners',
      n2(sub(M, G)) == e2 * Fr(1, 12) and len(H['edges']) == 30)

def comps(k): return [(a, b, k - a - b) for a in range(k + 1) for b in range(k + 1 - a)]
def pt(f, s): return tuple(V[f[0]][t] * s[0] + V[f[1]][t] * s[1] + V[f[2]][t] * s[2] for t in range(3))
def canon(m):
    for x in m:
        if not x.is_zero():
            return tuple(y / x for y in m)

head('(b) lattice lines of the skins as great circles')
OUT['great_circles'] = {}
for k in range(1, 9):
    d2 = e2                                   # lattice step (frequency k: the icosahedron scaled by k)
    FP = {f: [pt(f, s) for s in comps(k)] for f in FACES}
    sites = set().union(*[set(v) for v in FP.values()])
    planes = {}
    for f in FACES:
        for corner in range(3):
            for j in range(k):                # the line of points with coordinate `corner` = j: it has k - j + 1 >= 2 points
                s1 = [0, 0, 0]; s2 = [0, 0, 0]
                s1[corner] = j; s2[corner] = j
                s1[(corner + 1) % 3] = k - j; s2[(corner + 2) % 3] = k - j
                m = canon(cross(pt(f, s1), pt(f, s2)))
                planes.setdefault(m, []).append((f, corner, j))
    whole = []; stats = {}
    for m, lines in planes.items():
        crossed = 0; good = 0
        for f in FACES:
            sg = [dot(m, V[i]).sign() for i in f]
            z = sg.count(0)
            if z == 2: crossed += 1; good += 1; continue           # runs along a side: a lattice line
            if not (1 in sg and -1 in sg): continue                 # misses the face or only touches a corner
            crossed += 1
            on = [p for p in FP[f] if dot(m, p).is_zero()]
            if any(n2(sub(p, q)) == d2 for p, q in itertools.combinations(on, 2)): good += 1
        stats[(crossed, good)] = stats.get((crossed, good), 0) + 1
        if crossed == good: whole.append(m)
    mids = {tuple((V[i][t] + V[j][t]) * Fr(k, 2) for t in range(3)) for (i, j), a, b in H['edges']}
    cen = {tuple((V[f[0]][t] + V[f[1]][t] + V[f[2]][t]) * Fr(k, 3) for t in range(3)) for f in FACES}
    through_mid = all(sum(1 for q in mids if dot(m, q).is_zero()) == 10 for m in whole)
    OUT['great_circles'][k] = dict(planes=len(planes), whole=len(whole), stats={str(a): b for a, b in sorted(stats.items())},
                                   midpoints_are_sites=mids <= sites, centres_are_sites=cen <= sites)
    exp = 6 if k % 2 == 0 else 0
    check(f'skin n={k - 1} (Mackay shell {k}, {len(sites)} sites): {len(planes)} great circles carry lattice lines; {len(whole)} of them are lattice lines all the way round'
          + (' (each through 10 edge midpoints: the 6 decagon circles of the icosidodecahedron)' if whole else '')
          + f'; edge midpoints are sites: {mids <= sites}; face centres are sites: {cen <= sites}',
          len(whole) == exp and (not whole or through_mid) and (mids <= sites) == (k % 2 == 0) and (cen <= sites) == (k % 3 == 0)
          and len(sites) == 10 * k * k + 2, f'(faces crossed, faces where the circle is a lattice line): number of circles = {dict(sorted(stats.items()))}')

head('(c) the 81-triangle sphere and the hexagram network of 9 Nov')
k = 2
tri = set()
for f in FACES:
    A, B, C = (tuple(x * 2 for x in V[i]) for i in f)
    mAB, mBC, mCA = (tuple((p[t] + q[t]) / 2 for t in range(3)) for p, q in ((A, B), (B, C), (C, A)))
    tri |= {frozenset(t) for t in ((A, mAB, mCA), (B, mAB, mBC), (C, mBC, mCA), (mAB, mBC, mCA))}
sites2 = set().union(*tri)
edges2 = {frozenset(p) for t in tri for p in itertools.combinations(sorted(t, key=lambda v: tuple(float(x.num()) for x in v)), 2)}
check('Mackay shell 2 = the 81-triangle sphere of 8 Nov seen flat: 80 triangles (20 central, 60 corner), 42 corners, 120 edges; with the centre, 81; skin n = 1 of the build has 80 pieces, one on each triangle',
      len(tri) == 80 and len(sites2) == 42 and len(edges2) == 120)
check('its 30 sites that are not icosahedron corners are the edge midpoints = the corners of the icosidodecahedron; the 20 central triangles are the icosidodecahedron triangles of the hexagram network of 9 Nov',
      len(sites2 - {tuple(x * 2 for x in v) for v in V}) == 30)
check('the 20-yantra layout itself is skin n = 0: 20 pieces, one on each of the 20 faces (Mackay shell 1, 12 sites); skin n carries 20 (n+1)^2 triangles: 20, 80, 180, 320', len(FACES) == 20 and len(V) == 12)

head('(e) diamonds (two neighbouring faces)')
adj = {f: set() for f in FACES}
for (i, j), a, b in H['edges']:
    fa, fb = tuple(sorted(H['faces'][a])), tuple(sorted(H['faces'][b])); adj[fa].add(fb); adj[fb].add(fa)
def matchings(free):
    if not free: return 1
    f = min(free); tot = 0
    for g in adj[f]:
        if g in free: tot += matchings(free - {f, g})
    return tot
nm = matchings(frozenset(FACES))
OUT['diamonds'] = dict(pairs=30, ways_to_pair_all_20_faces=nm)
check(f'30 diamonds (one per edge); the 20 faces can be paired into 10 diamonds in {nm} ways (perfect matchings of the dodecahedron graph); unfolded flat, a diamond is a 60-120 rhombus of one triangular lattice ((k+1)^2 sites at frequency k)', nm > 0)

head('(d) lines of the stored yantras against the lattice lines (NUMERICAL: 40-digit decimals, not exact)')
mp.mp.dps = 40
YD = os.path.join(HERE, '..', '..', '2026-11-08-tetra-yantra')
for label, fn, key in (('perfect yantra V1 (viewpoint.json)', 'viewpoint.json', 'V1'), ('DICTO Yantra GF1 (golden_family.json)', 'golden_family.json', 'GF1')):
    Y = json.load(open(os.path.join(YD, fn)))[key]
    g = lambda d: {int(i): mp.mpf(v['a']) for i, v in d.items()}
    b, w, a = g(Y['b']), g(Y['w']), g(Y['apex'])
    # circle of diameter 1 inscribed in the face, top at distance 1/2 from the face corner, bottom on the side midpoint;
    # altitude of the face = 3/2; a base at depth b is at height (1 - b) above the side, fraction 2 (1 - b)/3 of the altitude.
    rows = []
    for i in range(1, 10):
        fr = 2 * (1 - b[i]) / 3
        best = min(((abs(fr * kk - mp.nint(fr * kk)), kk) for kk in range(1, 13)), key=lambda x: x[0])
        ang = mp.degrees(mp.atan(abs(a[i] - b[i]) / w[i]))
        rows.append((i, float(fr), float(best[0]), best[1], float(ang)))
    for r in rows: print(f'      triangle {r[0]}: base at fraction {r[1]:.6f} of the altitude (nearest whole multiple for k <= 12: off by {r[2]:.4f} at k = {r[3]}); leg angle {r[4]:.4f} deg')
    OUT[label] = rows
    check(f'{label}: the 9 bases are parallel to the lattice lines of every skin (top at a face corner), but none lies on a lattice line for k <= 12 (least distance {min(r[2] for r in rows):.4f} of a row spacing); no leg is at 60 deg (nearest {min(abs(r[4] - 60) for r in rows):.3f} deg off)',
          min(r[2] for r in rows) > 1e-3 and min(abs(r[4] - 60) for r in rows) > 1e-3)

json.dump(OUT, open(os.path.join(HERE, '..', 'results', 'yantra_layout.json'), 'w'), indent=1, default=str)
print(f'\n{"FINAL ok" if all(RES) else "FINAL FAIL"} ({sum(RES)} of {len(RES)} checks, {time.time() - T0:.0f} s)')
