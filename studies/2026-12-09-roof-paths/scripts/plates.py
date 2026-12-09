# DICTO · dictospheres.com — the plate set of Euclid's roofs (DICTO 9 Dec 2026: "they are planes or sphericus"): every plane through
# three corners of the roof solid that cuts it (not a face plane, not a supporting plane); its section polygon; central or not; the
# hexagons tested for a truncated triangle (six 120° angles, sides alternating two lengths) — else an irregular hexagon. Orbits under the
# 24 symmetries of the roofs (T_h). mpmath 50 digits; the families found are proved exactly in exact.py. With Claude (Anthropic).
import sys, itertools, json
sys.path.insert(0, '.')
from geom import *
from edgepaths import symmetries, act

TOL = mp.mpf(10) ** -30

def plane_key(n, c):
    k = max(range(3), key=lambda i: abs(n[i])); s = 1 / n[k]
    if abs(c) > TOL and c * s < 0: pass
    n = mul(n, s); c = c * s
    return tuple(round(float(x), 12) + 0.0 for x in n + [c])

def section(S, n, c):
    V = S['V']; pts = []
    for f in S['F']:
        for a, b in zip(f, f[1:] + f[:1]):
            da, db = dot(n, V[a]) - c, dot(n, V[b]) - c
            if abs(da) < TOL: pts.append(V[a])
            if abs(db) < TOL: pts.append(V[b])
            if da * db < 0 and abs(da) > TOL and abs(db) > TOL:
                t = da / (da - db); pts.append(add(V[a], mul(sub(V[b], V[a]), t)))
    U = []
    for p in pts:
        if all(norm(sub(p, q)) > mp.mpf(10) ** -25 for q in U): U.append(p)
    if len(U) < 3: return None
    m = mul(sum_v(U), mp.mpf(1) / len(U)); e1 = unit(sub(U[0], m)); e2 = cross(unit(n), e1)
    U.sort(key=lambda p: mp.atan2(dot(sub(p, m), e2), dot(sub(p, m), e1)))
    P = []                                       # drop points where the polygon does not turn
    for i in range(len(U)):
        a, b, c2 = U[i - 1], U[i], U[(i + 1) % len(U)]
        if norm(cross(sub(b, a), sub(c2, b))) > mp.mpf(10) ** -25: P.append(b)
    return P

def classify(P, S):
    n = len(P); sides = [norm(sub(P[(i + 1) % n], P[i])) for i in range(n)]
    angs = [deg(ang(sub(P[i - 1], P[i]), sub(P[(i + 1) % n], P[i]))) for i in range(n)]
    tt = None
    if n == 6:
        eq = all(abs(a - 120) < 1e-25 for a in angs)
        alt = abs(sides[0] - sides[2]) < 1e-25 and abs(sides[2] - sides[4]) < 1e-25 and abs(sides[1] - sides[3]) < 1e-25 and abs(sides[3] - sides[5]) < 1e-25
        tt = 'regular hexagon' if eq and alt and abs(sides[0] - sides[1]) < 1e-25 else ('truncated triangle' if eq and alt else 'irregular hexagon')
    return sides, angs, tt

def run(h, label, verbose=True):
    S = solid(h); V = S['V']; NV = len(V)
    faces = set()
    for f in S['F']:
        nn = normal(S, S['F'].index(f)); faces.add(plane_key(nn, dot(nn, V[f[0]])))
    planes = {}
    for a, b, c in itertools.combinations(range(NV), 3):
        nn = cross(sub(V[b], V[a]), sub(V[c], V[a]))
        if norm(nn) < 1e-20: continue
        nn = unit(nn); cc = dot(nn, V[a]); key = plane_key(nn, cc)
        if key in planes or key in faces: continue
        d = [dot(nn, v) - cc for v in V]
        if max(d) < TOL or min(d) > -TOL: planes[key] = None; continue   # supporting plane
        planes[key] = (nn, cc)
    planes = {k: v for k, v in planes.items() if v is not None}
    G = symmetries(); orbits = {}
    for key, (nn, cc) in planes.items():
        rep = min(plane_key(act(g, nn), cc) for g in G for _ in [0]) if False else None
        imgs = set()
        for g in G:
            m = act(g, nn); imgs.add(plane_key(m, cc)); imgs.add(plane_key(mul(m, -1), -cc))
        rep = min(imgs); orbits.setdefault(rep, []).append(key)
    rows = []
    for rep, mem in orbits.items():
        nn, cc = planes[mem[0]]
        P = section(S, nn, cc); sides, angs, tt = classify(P, S)
        on = [i for i, v in enumerate(V) if abs(dot(nn, v) - cc) < TOL]
        rows.append({'n': [float(x) for x in nn], 'c': float(cc), 'central': bool(abs(cc) < TOL), 'planes': len(mem),
                     'corners_on': len(on), 'kinds_on': ''.join(sorted(S['kind'][i] for i in on)), 'sides': len(P),
                     'side_lengths': [float(x) for x in sides], 'angles': [float(x) for x in angs], 'hexagon': tt,
                     'circle_angular_radius_deg_R3': float(deg(mp.acos(abs(cc) / mp.sqrt(3)))) if abs(cc) < mp.sqrt(3) else None})
    rows.sort(key=lambda r: (r['sides'], -r['planes']))
    S['_planes'] = planes; S['_orbits'] = orbits
    if verbose:
        print(f'h = {label}: {len(planes)} cutting planes through 3 corners, {len(orbits)} orbits')
        for r in rows:
            if r['sides'] == 6 or r['central']:
                print(f"  {r['planes']:3d} planes  {'central' if r['central'] else 'c=%.6f' % r['c']:12s} corners {r['corners_on']:2d} {r['kinds_on']:8s} {r['sides']}-gon {r['hexagon'] or '':20s}"
                      f" sides {[round(x, 6) for x in r['side_lengths']]} angles {[round(x, 4) for x in r['angles']]}  n {[round(x, 5) for x in r['n']]}")
        from collections import Counter
        print('  all orbits by side count:', dict(Counter(r['sides'] for r in rows)))
    return rows

if __name__ == '__main__':
    out = {}
    for h, lab in [(1 / PHI, '1/phi'), (mp.mpf(1) / 2, '1/2')]:
        out[lab] = run(h, lab)
    json.dump(out, open('../logs/plates.json', 'w'), indent=1)
    tt = sum(r['planes'] for r in out['1/phi'] if r['hexagon'] == 'truncated triangle')
    ctrl = [r for r in out['1/2'] if r['kinds_on'] == 'CCC' and r['sides'] == 6]
    ok = tt == 20 and ctrl and all(r['hexagon'] == 'irregular hexagon' for r in ctrl)
    print(f'h = 1/φ: {tt} planes with truncated-triangle sections; control h = 1/2: plane through three cube corners is', ctrl[0]['hexagon'] if ctrl else None)
    print('FINAL ok' if ok else 'FINAL FAIL')
