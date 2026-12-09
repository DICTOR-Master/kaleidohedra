# DICTO · dictospheres.com — the paths DICTO saw on Euclid's roofs (9 Dec 2026), numerically at 50 digits (exact proofs: exact.py).
# 1. The straightest continuation (unfolding) of a long edge (cube edge) and of a short edge (roof ridge), h = 1/φ and along the slider.
# 2. The truncated-triangle planes: all off-centre planes through six corners at h = 1/φ; their sections, normals, distance, small circles
#    on the circumsphere and how they cross (the Sphericus); how far the path turns from straight at each corner on the surface.
# 3. The Vacuus test: where each plane meets the axis of each face next to its edges (dodecahedron and cube).
# 4. Along the slider: the same corner sets (skew for h ≠ 1/φ, defect); every plane through three corners scanned for truncated triangles.
# Writes logs/roofpaths.json. Ends FINAL ok if every check holds and the control (a plane that is not one of the 20) fails the test.
import sys, json, itertools
sys.path.insert(0, '.')
from geom import *
from tt import tt_planes, hexagon
import plates

out = {}; ok = True
def check(cond, msg):
    global ok
    print(('  ok  ' if cond else '  FAIL ') + msg); ok &= bool(cond)

# ---- 1. straightest continuations
print('1. straightest continuations')
geo = {}
for h, lab in [(1 / PHI, '1/phi'), (mp.mpf(1) / 4, '1/4'), (mp.mpf(1) / 2, '1/2'), (mp.mpf(3) / 4, '3/4'), (mp.mpf(9) / 10, '9/10')]:
    S = solid(h); V = S['V']
    for name, (a, b) in [('long', S['cube'][0]), ('short', S['ridges'][0])]:
        r = trace(S, a, unit(sub(V[b], V[a])), max_events=600)
        corners = [e[1] for e in r['events'] if e[0] == 'corner']
        L = sum(norm(sub(p, q)) for p, q in zip(r['pts'], r['pts'][1:]))
        dv, nn = deviation(r['pts'][:-1]) if r['closed'] else (None, None)
        geo[f'{name} h={lab}'] = {'closed': r['closed'], 'pieces': len(r['pts']) - 1, 'corner_passes': len(corners) - 1,
                                  'corners': sorted(set(corners)), 'length': float(L), 'max_dev_deg': dv,
                                  'plane_normal': None if nn is None else [float(x) for x in nn], 'pts': [[float(x) for x in p] for p in r['pts']]}
        print(f"  {name:5s} h={lab:5s} closed {r['closed']}  pieces {len(r['pts']) - 1:3d}  corner passes {len(corners) - 1:3d}  corners {sorted(set(corners))}"
              f"  length {mp.nstr(L, 12)}  max angle from best central plane {dv if dv is None else round(dv, 6)}")
out['geodesics'] = geo
check(geo['short h=1/phi']['closed'] and geo['short h=1/phi']['max_dev_deg'] < 1e-6, 'short edge: straightest path closed and on a great circle (h = 1/φ)')

# ---- 2. truncated-triangle planes at h = 1/phi
print('2. truncated-triangle planes (h = 1/φ)')
S = solid(1 / PHI); V = S['V']; R = mp.sqrt(3); E = edge_faces(S); cube = {frozenset(e) for e in S['cube']}
P = tt_planes(S); check(len(P) == 20, f'20 off-centre planes through six corners (found {len(P)})')
ridges = {frozenset(e) for e in S['ridges']}
rows = []
for on, (n, d) in P.items():
    H = hexagon(S, on, n); sides = [norm(sub(V[H[(i + 1) % 6]], V[H[i]])) for i in range(6)]
    angs = [deg(ang(sub(V[H[i - 1]], V[H[i]]), sub(V[H[(i + 1) % 6]], V[H[i]]))) for i in range(6)]
    kinds = ['L' if frozenset((H[i], H[(i + 1) % 6])) in cube else ('R' if frozenset((H[i], H[(i + 1) % 6])) in ridges else
             ('s' if frozenset((H[i], H[(i + 1) % 6])) in E else 'd')) for i in range(6)]
    tt_ok = all(abs(a - 120) < 1e-40 for a in angs) and all(abs(sides[i] - sides[i % 2]) < 1e-40 for i in range(6)) and abs(sides[0] - sides[1]) > 0.1
    # surface: how far the path turns from straight at each corner (half the total angle on both sides = straight)
    devs = []
    for i in range(6):
        v = H[i]; ch, tot = fan(S, v)
        pin = position(S, v, ch, unit(sub(V[H[i - 1]], V[v]))); pout = position(S, v, ch, unit(sub(V[H[(i + 1) % 6]], V[v])))
        x = abs(pout - pin) % tot; devs.append(float(deg(abs(x - tot / 2))))
    rows.append({'corners': H, 'normal': [float(x) for x in n], 'distance': float(d), 'sides': [float(x) for x in sides], 'kinds': ''.join(kinds),
                 'angles': [float(x) for x in angs], 'truncated_triangle': tt_ok, 'surface_turn_from_straight_deg': devs,
                 'cube_corners': sum(1 for i in on if S['kind'][i] == 'C')})
check(all(r['truncated_triangle'] for r in rows), 'all 20 sections are truncated triangles (six 120° angles, sides 2 and 2/φ alternating)')
check(all(abs(r['distance'] - 1 / 3 ** 0.5) < 1e-14 for r in rows), 'all at distance 1/√3 from the centre (circumradius √3: one third of it)')
check(all(max(abs(x - 18) for x in r['surface_turn_from_straight_deg']) < 1e-12 for r in rows), 'on the surface every corner of every path turns 18° from straight')
fam = {}
for r in rows: fam.setdefault((r['cube_corners'], r['kinds'].count('L'), r['kinds'].count('R')), []).append(r)
for k, v in sorted(fam.items()): print(f'  family: {k[0]} cube corners, {k[1]} cube edge(s), {k[2]} ridge(s) as sides: {len(v)} planes; side kinds {sorted(set(x["kinds"] for x in v))}')
out['tt'] = rows
# each long/short edge: in how many of the planes
inc = {}
for r in rows:
    H = r['corners']
    for i in range(6): inc[frozenset((H[i], H[(i + 1) % 6]))] = inc.get(frozenset((H[i], H[(i + 1) % 6])), 0) + 1
check(all(inc.get(e, 0) == 1 for e in cube), 'each cube edge is a side of exactly one of the 20')
check(all(inc.get(e, 0) == 2 for e in E), 'each of the 30 dodecahedron edges (ridges and slants) is a side of exactly two')
check(len([e for e in inc if e not in E]) == 60 and all(inc[e] == 1 for e in inc if e not in E), 'the long sides are the 60 pentagon diagonals, once each (12 cube edges + 48 others)')
# ---- Sphericus: the 20 small circles on the circumsphere
axes = []
for r in rows:
    n = r['normal']
    if not any(abs(abs(sum(a * b for a, b in zip(n, m))) - 1) < 1e-12 for m in axes): axes.append(n)
check(len(axes) == 10, f'the 20 normals lie on the 10 three-fold axes (two parallel planes each), found {len(axes)}')
import numpy as np
Rf = 3 ** 0.5; pts = []
for i, j in itertools.combinations(range(20), 2):
    n1, d1 = np.array(rows[i]['normal']), rows[i]['distance']; n2, d2 = np.array(rows[j]['normal']), rows[j]['distance']
    u = np.cross(n1, n2)
    if np.linalg.norm(u) < 1e-12: continue                 # parallel planes: the two circles of one axis never meet
    A = np.array([n1, n2, u]); p0 = np.linalg.solve(A, [d1, d2, 0]); uu = u / np.linalg.norm(u)
    b = p0 @ uu; cc = p0 @ p0 - Rf ** 2; disc = b * b - cc
    if disc < -1e-12: continue
    for s in ([0] if abs(disc) < 1e-12 else [-1, 1]):
        x = p0 + (-b + s * np.sqrt(max(disc, 0))) * uu
        cang = abs(np.dot(np.cross(n1, x), np.cross(n2, x))) / (np.linalg.norm(np.cross(n1, x)) * np.linalg.norm(np.cross(n2, x)))
        pts.append((x, i, j, float(np.degrees(np.arccos(min(1, cang)))), abs(disc) < 1e-12))
cl = []
for x, i, j, a, tang in pts:
    for c in cl:
        if np.linalg.norm(c['x'] - x) < 1e-9: c['circ'] |= {i, j}; c['ang'].add(round(a, 6)); c['tang'] |= tang; break
    else: cl.append({'x': x, 'circ': {i, j}, 'ang': {round(a, 6)}, 'tang': tang})
Vf = np.array([[float(c) for c in v] for v in V])
from collections import Counter
summ = Counter((len(c['circ']), any(np.linalg.norm(Vf - c['x'], axis=1) < 1e-9), tuple(sorted(c['ang'])), c['tang']) for c in cl)
print('  Sphericus of the 20 small circles: crossing points by (circles through it, at a corner?, crossing angles, tangent):')
for k, v in sorted(summ.items()): print('   ', v, 'points:', k)
sph = [{'circles': k[0], 'at_corner': k[1], 'angles_deg': list(k[2]), 'tangent': k[3], 'points': v} for k, v in sorted(summ.items())]
out['sphericus'] = {'circles': 20, 'axes': 10, 'angular_radius_deg': float(deg(mp.acos(mp.mpf(1) / 3))), 'crossings': sph,
                    'pairs_meeting': len({(i, j) for _, i, j, _, _ in pts}), 'pairs_parallel': 10}
check(all(k[0] == 6 for k in summ if k[1]), 'six circles through each of the 20 corners')
# ---- 3. Vacuus test
print('3. Vacuus test')
walls = []
for r in rows:
    n = mp.matrix(r['normal']); n = [mp.mpf(x) for x in r['normal']]
for on, (n, d) in P.items():
    H = hexagon(S, on, n)
    for i in range(6):
        e = frozenset((H[i], H[(i + 1) % 6]))
        if e in E:
            for fi in E[e]:
                c = mul(sum_v([V[k] for k in S['F'][fi]]), mp.mpf(1) / 5); t = d / dot(n, c)
                walls.append((fi, e, t))
pos = [w for w in walls if w[2] > 0]
tvals = sorted(set(mp.nstr(w[2], 30) for w in pos))
check(len(pos) == 60 and len({(w[0], w[1]) for w in pos}) == 60 and len(tvals) == 1, f'dodecahedron: 60 (face, edge) walls, all distinct, one t = {tvals}')
check(abs(pos[0][2] - (5 - 2 * mp.sqrt(5))) < 1e-40, 't = 5 − 2√5 (≈ 0.5279): the 60 pit walls of the Vacuus-Solid (dodecahedron, 5 − 2√5) lie on the 20 planes, three walls per plane')
check(all(abs(w[2] + mp.sqrt(5)) < 1e-40 for w in walls if w[2] < 0), 'the other face at each edge: the plane meets its axis at −√5 (beyond the centre): not a wall')
cw = []
for on, (n, d) in P.items():
    H = hexagon(S, on, n)
    for i in range(6):
        a, b = H[i], H[(i + 1) % 6]
        if frozenset((a, b)) in cube:
            for k in range(3):
                if V[a][k] == V[b][k]:
                    t = d / (n[k] * V[a][k]); ed = [k2 for k2 in range(3) if V[a][k2] != V[b][k2]][0]
                    cw.append({'face': (k, int(V[a][k])), 'edge_dir': ed, 't': float(t)})
good = [w for w in cw if w['t'] > 0]
per_face = Counter(w['face'] for w in good)
check(all(abs(w['t'] - float(1 / PHI)) < 1e-14 for w in good) and len(good) == 12 and set(per_face.values()) == {2},
      'cube: each of the 12 cube-edge planes is a wall (tip at t = 1/φ) of one of the two cube faces at its edge: 2 of each face’s 4 walls')
ridge_dir = {(k, s): (k + 1) % 3 for k in range(3) for s in (1, -1)}
print('  cube faces: walled edges run along axis', sorted({(w['face'], w['edge_dir']) for w in good}), ' (ridge of that face along', ridge_dir, ')')
out['vacuus'] = {'dodeca_t': '5 - 2*sqrt(5)', 'dodeca_walls': 60, 'planes': 20, 'cube_t': '1/phi', 'cube_walls': 12,
                 'cube_wall_edges': sorted({(w['face'], w['edge_dir']) for w in good})}
# ---- 4. along the slider
print('4. along the slider')
sl = []
for hq in [mp.mpf(k) / 20 for k in range(1, 20)] + [1 / PHI]:
    Sx = solid(hq); Vx = Sx['V']; row = {'h': float(hq)}
    for r in rows[:1] + [x for x in rows if x['cube_corners'] == 3][:1]:
        C = [Vx[i] for i in r['corners']]
        A = np.array([[float(c) for c in p] for p in C]); m = A.mean(0); _, s_, vt = np.linalg.svd(A - m)
        # Chebyshev defect: minimise the max distance of the six corners from a plane (search around the least-squares plane)
        from scipy.optimize import minimize
        f = lambda x: (lambda nn: np.abs((A - 0) @ nn - x[3]).max())(x[:3] / np.linalg.norm(x[:3]))
        nn0 = vt[2]; x0 = np.r_[nn0, m @ nn0]; res_ = minimize(f, x0, method='Nelder-Mead', options={'xatol': 1e-13, 'fatol': 1e-15, 'maxiter': 40000})
        row['T12' if r['cube_corners'] == 2 else 'T8'] = float(res_.fun)
    hx = (1 - float(hq) - float(hq) ** 2) / (2 * 3 ** 0.5); row['T8_formula'] = abs(hx)
    sl.append(row)
for r in sl: print(f"  h = {r['h']:.4f}  T12 defect {r['T12']:.10f}  T8 defect {r['T8']:.10f} (formula |1 − h − h²|/(2√3) = {r['T8_formula']:.10f})")
check(all(abs(r['T8'] - r['T8_formula']) < 1e-7 for r in sl), 'T8 defect = |1 − h − h²|/(2√3) at every sample')
out['slider'] = sl
scan = {}
for hq, lab in [(mp.mpf(1) / 4, '1/4'), (mp.mpf(1) / 2, '1/2'), (mp.mpf(3) / 4, '3/4'), (mp.mpf(1) / 10, '1/10'), (mp.mpf(9) / 10, '9/10'), (1 / PHI, '1/phi')]:
    rs = plates.run(hq, lab, verbose=False)
    scan[lab] = [{'planes': r['planes'], 'c': r['c'], 'kinds_on': r['kinds_on'], 'n': r['n'], 'sides': r['side_lengths']} for r in rs if r['hexagon'] == 'truncated triangle']
    print(f'  h = {lab}: truncated-triangle sections among planes through 3 corners:', [(x['planes'], x['kinds_on'], round(x['c'], 6)) for x in scan[lab]])
out['tt_scan'] = scan

# ---- 5. parallel pairs, crossings inside the solid, the core (DICTO: "the planes all cross"; "parallel pairs either side of the centre")
print('5. pairs and core')
Nf = [np.array(r['normal']) for r in rows]; Df = [r['distance'] for r in rows]
par = [(i, j) for i, j in itertools.combinations(range(20), 2) if abs(abs(Nf[i] @ Nf[j]) - 1) < 1e-12]
check(len(par) == 10 and all(Nf[i] @ Nf[j] < 0 for i, j in par), '10 parallel pairs, each plane and its partner on opposite sides at the same distance 1/√3 (gap 2/√3)')
FN = [np.array([float(x) for x in normal(S, fi)]) for fi in range(12)]; FD = [float(dot(normal(S, fi), V[S['F'][fi][0]])) for fi in range(12)]
def chord(i, j):                     # the part of the line (plane i ∩ plane j) inside the solid
    u = np.cross(Nf[i], Nf[j]); p0 = np.linalg.solve(np.array([Nf[i], Nf[j], u]), [Df[i], Df[j], 0]); lo, hi = -1e9, 1e9
    for n_, d_ in zip(FN, FD):
        a, b = n_ @ u, d_ - n_ @ p0
        if abs(a) < 1e-14:
            if b < 0: return 0.0
        elif a > 0: hi = min(hi, b / a)
        else: lo = max(lo, b / a)
    mid = p0 + (lo + hi) / 2 * u; inside = min(d_ - n_ @ mid for n_, d_ in zip(FN, FD)) > 1e-9
    return max(0.0, (hi - lo) * np.linalg.norm(u)), inside
CH = [chord(i, j) for i, j in itertools.combinations(range(20), 2) if (i, j) not in par]
check(sum(1 for c, ins in CH if not ins) == 30 and all(abs(c - float(2 / PHI)) < 1e-9 for c, ins in CH if not ins),
      '30 pairs meet along a shared dodecahedron edge (on the surface); the other 150 cross through the interior')
ch = [c for c, _ in CH]
check(len(ch) == 180 and min(ch) > 1e-6, f'all 180 non-parallel pairs cross inside the solid (shortest common chord {min(ch):.6f})')
out['pairs'] = {'parallel': 10, 'meet_along_edge': 30, 'crossing_interior': sum(1 for c, ins in CH if ins), 'chord_min': min(ch), 'chord_max': max(ch)}
# Resonus test: is any pair parallel to a face of the roofed cube (= dodecahedron here), the cube, the rhombic dodecahedron?
hulls = {'dodecahedron (roofed cube)': FN, 'cube': [np.eye(3)[k] for k in range(3)],
         'rhombic dodecahedron': [np.array(v) / 2 ** 0.5 for v in ([1, 1, 0], [1, -1, 0], [0, 1, 1], [0, 1, -1], [1, 0, 1], [1, 0, -1])],
         'octahedron': [np.array(v) / 3 ** 0.5 for v in itertools.product((1, -1), repeat=3)]}
res5 = {k: sum(1 for i in range(20) if any(abs(abs(Nf[i] @ m) - 1) < 1e-12 for m in M)) for k, M in hulls.items()}
print('  planes parallel to a face of:', res5)
check(res5['dodecahedron (roofed cube)'] == 0 and res5['cube'] == 0 and res5['rhombic dodecahedron'] == 0 and res5['octahedron'] == 8,
      'no plane is parallel to a face of the roofed cube, the cube or the rhombic dodecahedron; the 8 three-cube-corner planes are parallel to the octahedron’s faces')
out['resonus'] = res5
# the core along the slider, from the 8 planes that exist for every h (the truncated-triangle pairs on the cube's diagonals)
core = []
for hq in [k / 20 for k in range(0, 21)] + [float(1 / PHI)]:
    s_ = min(hq + hq * hq, 1.0); vc = 4 / 3 * s_ ** 3; vr = 8 + 12 * hq - 4 * hq ** 3
    core.append({'h': hq, 'octahedron |x|+|y|+|z| <=': s_, 'core_volume': vc, 'roofed_cube_volume': vr, 'share': vc / vr})
out['core_T8'] = core
for c in core[::4] + core[-1:]: print(f"  h = {c['h']:.4f}: octahedral core |x|+|y|+|z| ≤ {c['octahedron |x|+|y|+|z| <=']:.6f}, share of the roofed cube {c['share']:.6f}")
# control: a plane through three corners that is not one of the 20 must fail the test
Sx = solid(1 / PHI); a, b, c = 0, 1, 8
n = unit(cross(sub(Sx['V'][b], Sx['V'][a]), sub(Sx['V'][c], Sx['V'][a]))); Pc = plates.section(Sx, n, dot(n, Sx['V'][a]))
check(plates.classify(Pc, Sx)[2] != 'truncated triangle', f'control: the plane through corners 0, 1, 8 is not a truncated triangle ({len(Pc)}-gon)')
json.dump(out, open('../logs/roofpaths.json', 'w'), indent=1, default=str)
print('FINAL ok' if ok else 'FINAL FAIL')
