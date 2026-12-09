# DICTO · dictospheres.com — the truncated-triangle planes of the regular dodecahedron (h = 1/φ) as found by plates.py: the 20 planes
# through 6 corners; their axes, distance from the centre, small circles on the circumsphere, crossings (the Sphericus), which edges
# (cube edges, dodecahedron edges) each contains, and where each plane meets the axes of the faces next to its edges (the Vacuus test).
# mpmath; exact proofs in exact.py. With Claude (Anthropic).
import sys, itertools, json
sys.path.insert(0, '.')
from geom import *

def tt_planes(S):
    V = S['V']; out = {}
    for six in itertools.combinations(range(len(V)), 3):
        a, b, c = six; n = cross(sub(V[b], V[a]), sub(V[c], V[a]))
        if norm(n) < 1e-20: continue
        n = unit(n); d = dot(n, V[a])
        if d < 0: n, d = mul(n, -1), -d
        on = tuple(i for i in range(len(V)) if abs(dot(n, V[i]) - d) < 1e-30)
        if len(on) == 6 and abs(d) > 1e-20: out[on] = (n, d)
    return out

def hexagon(S, on, n):
    V = S['V']; m = mul(sum_v([V[i] for i in on]), mp.mpf(1) / 6); e1 = unit(sub(V[on[0]], m)); e2 = cross(n, e1)
    return sorted(on, key=lambda i: mp.atan2(dot(sub(V[i], m), e2), dot(sub(V[i], m), e1)))

if __name__ == '__main__':
    S = solid(1 / PHI); V = S['V']; R = mp.sqrt(3)
    P = tt_planes(S); print('planes through 6 corners, off-centre:', len(P))
    E = edge_faces(S); cube = {frozenset(e) for e in S['cube']}
    fam = {}; res = []
    for on, (n, d) in P.items():
        H = hexagon(S, on, n); sides = [frozenset((H[i], H[(i + 1) % 6])) for i in range(6)]
        kinds = ''.join('L' if s in cube else ('e' if s in E else 'd') for s in sides)
        C = sum(1 for i in on if S['kind'][i] == 'C'); fam.setdefault((C, kinds.count('L')), []).append(on)
        # Vacuus test: each dodecahedron edge in the plane, each face next to it: where the plane meets the face axis (t = fraction of the face distance)
        ts = []
        for s in sides:
            if s in E:
                for fi in E[s]:
                    c = mul(sum_v([V[i] for i in S['F'][fi]]), mp.mpf(1) / 5)
                    ts.append(float(d / dot(n, c)))
        tcube = []
        for s in sides:
            if s in cube:
                a, b = tuple(s)
                for k in range(3):
                    if V[a][k] == V[b][k]: tcube.append((k, float(V[a][k]), float(d / (n[k] * V[a][k]))))
        res.append({'on': on, 'n': [float(x) for x in n], 'd': float(d), 'kinds': kinds, 't_dodeca': sorted(round(x, 12) for x in ts), 't_cube': tcube})
    for k, v in fam.items(): print('family cube corners/cube edges', k, len(v))
    print('distance from centre', set(round(r['d'], 15) for r in res), '1/sqrt3 =', float(1 / mp.sqrt(3)), ' circumradius', float(R))
    print('angular radius of the small circle on the circumsphere', float(deg(mp.acos(1 / mp.sqrt(3) / R))))
    print('sides pattern', set(r['kinds'] for r in res))
    print('t on dodecahedron face axes', set(tuple(r['t_dodeca']) for r in res))
    print('t on cube face axes', [r['t_cube'] for r in res if r['t_cube']][:4])
    # normals: 3-fold axes? (through a corner)
    ax = set()
    for r in res:
        n = r['n']; hits = [i for i, v in enumerate(V) if abs(abs(sum(a * float(b) for a, b in zip(n, v))) - float(R)) < 1e-9]
        ax.add(len(hits))
    print('corners on each normal line (2 = a 3-fold axis through opposite corners):', ax)
    json.dump(res, open('../logs/tt_planes.json', 'w'), indent=1)
    Sx = solid(mp.mpf(1) / 2); ctrl = len(tt_planes(Sx))                     # control: at h = 1/2 no six corners share an off-centre plane
    ok = len(P) == 20 and len(fam[(2, 1)]) == 12 and len(fam[(3, 0)]) == 8 and ctrl == 0
    print('control h = 1/2: planes through six corners', ctrl)
    print('FINAL ok' if ok else 'FINAL FAIL')
