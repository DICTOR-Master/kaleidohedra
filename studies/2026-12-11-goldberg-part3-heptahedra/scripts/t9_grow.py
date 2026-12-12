"""7-IX: grow a patch of James pentagons (13 Dec 2026; with Claude (Anthropic)). Depth-first placement at the open
corner nearest the seed; partial side contact allowed (a corner may lie inside another tile's side); vertex angle sums
restricted to sums of A..E and 180 (generic member: no accidental sums). Mirror images allowed. Stops at a patch that
covers the disc of radius R and saves it (grow_9_<D>.pkl); t9_lattice.py finds its translations and half-turns.
Usage: python t9_grow.py D R"""
import sys, math, itertools, time
import numpy as np
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union
src = open('t_block.py').read(); exec(src[:src.index("if __name__ == '__main__':")])
D0 = float(sys.argv[1]); R = float(sys.argv[2])
P0 = np.array(member(9, D0)[0], float)
if Polygon(P0).exterior.is_ccw is False: P0 = P0[::-1].copy(); LAB = 'EDCBA'
else: LAB = 'ABCDE'
def angle_at(P, i):
    u = P[i - 1] - P[i]; v = P[(i + 1) % 5] - P[i]
    return math.atan2(u[0] * v[1] - u[1] * v[0] if False else (v[0] * u[1] - v[1] * u[0]), u @ v) % (2 * math.pi)
ANG = [angle_at(P0, i) for i in range(5)]
print('labels', LAB, 'angles', [round(math.degrees(a), 3) for a in ANG], 'sum', round(math.degrees(sum(ANG)), 6), flush=True)
MIR = np.array([[-1, 0], [0, 1]]) @ P0.T
MIR = MIR.T[::-1].copy(); LABM = LAB[::-1]   # mirror, re-ordered counter-clockwise
SHAPES = [(P0, LAB, +1), (MIR, LABM, -1)] if (len(sys.argv) < 5 or sys.argv[4] != "nomirror") else [(P0, LAB, +1)]
# achievable angle sums (multisets of corner angles and at most one straight side), up to 2 pi
base = sorted(set(round(a, 9) for a in ANG))
ach = {0.0}
for _ in range(6):
    ach |= {round(s + a, 9) for s in ach for a in base + [math.pi] if s + a <= 2 * math.pi + 1e-7}
ach = sorted(ach)
def achievable(g): return any(abs(g - s) < 1e-6 for s in ach)
TOL = 1e-7
tiles = []          # (verts, labels, chir)
def covered_at(p):
    """list of (start, width) angular sectors covered at p by tiles; corners or side interiors"""
    out = []
    for V, L, c in tiles:
        for i in range(5):
            if np.linalg.norm(V[i] - p) < 1e-6:
                d1 = V[(i + 1) % 5] - V[i]; out.append((math.atan2(d1[1], d1[0]), ANG_T(V, i))); break
        else:
            for i in range(5):
                a, b = V[i], V[(i + 1) % 5]; ab = b - a; t = (p - a) @ ab / (ab @ ab)
                if 1e-6 < t < 1 - 1e-6 and abs(ab[0] * (p - a)[1] - ab[1] * (p - a)[0]) / np.linalg.norm(ab) < 1e-6:
                    out.append((math.atan2(ab[1], ab[0]), math.pi)); break
    return out
def ANG_T(V, i):
    u = V[i - 1] - V[i]; v = V[(i + 1) % 5] - V[i]
    return math.atan2(v[0] * u[1] - v[1] * u[0], u @ v) % (2 * math.pi)
def gap_info(p):
    secs = covered_at(p)
    tot = sum(w for s, w in secs)
    return 2 * math.pi - tot, secs
def free_ray(secs):
    """start direction of the uncovered sector: the end of a covered sector not followed by another"""
    ends = [(s + w) % (2 * math.pi) for s, w in secs]
    starts = [s % (2 * math.pi) for s, w in secs]
    for e in ends:
        if not any(abs(((e - s0 + math.pi) % (2 * math.pi)) - math.pi) < 1e-6 for s0 in starts): return e
    return None
def place(shape, i, p, theta):
    """tile with corner i at p and its side i -> i+1 along direction theta"""
    V, L, c = shape
    d = V[(i + 1) % 5] - V[i]; phi = math.atan2(d[1], d[0]); r = theta - phi
    Rm = np.array([[math.cos(r), -math.sin(r)], [math.sin(r), math.cos(r)]])
    return (Rm @ (V - V[i]).T).T + p
def ok_new(W):
    pw = Polygon(W)
    for V, L, c in tiles:
        if pw.intersection(Polygon(V)).area > 1e-9: return False
    tiles.append((W, None, None))
    good = True
    for q in W:
        g, _ = gap_info(q)
        if g < -1e-6 or not achievable(g): good = False; break
    tiles.pop()
    return good
def open_points():
    pts = []
    for V, L, c in tiles:
        for q in V:
            if np.linalg.norm(q) > R: continue
            if any(np.linalg.norm(q - x) < 1e-6 for x in pts): continue
            pts.append(q)
    res = []
    for q in pts:
        g, secs = gap_info(q)
        if g > 1e-6: res.append((round(float(np.linalg.norm(q)), 6), g, q, secs))
    res.sort(key=lambda x: (x[1] >= math.pi - 1e-6, x[0], x[1]))
    return res
nodes = 0; t0 = time.time(); found = None
def rec():
    global nodes, found
    nodes += 1
    if nodes % 2000 == 0: print(f'PROGRESS nodes {nodes} tiles {len(tiles)} {time.time() - t0:.0f} s', flush=True)
    if time.time() - t0 > float(sys.argv[3] if len(sys.argv) > 3 else 250): return 'time'
    op = open_points()
    if not op: found = list(tiles); return 'done'
    _, g, q, secs = op[0]
    th = free_ray(secs)
    if th is None: return None
    for (V, L, c) in SHAPES:
        for i in range(5):
            if ANG[i if c > 0 else (4 - i)] if False else ANG_T(V, i) > g + 1e-6: continue
            W = place((V, L, c), i, q, th)
            if ok_new(W):
                tiles.append((W, L, c)); r = rec()
                if r: return r
                tiles.pop()
        # a straight side through q (q inside the side): the side starts on the ray behind q at a patch corner
        if g >= math.pi - 1e-6:
            u = np.array([math.cos(th), math.sin(th)])
            cands = set()
            for V2, _, _ in tiles:
                for x in V2:
                    w = x - q; along = w @ u
                    if abs(u[0] * w[1] - u[1] * w[0]) < 1e-6 and abs(along) > 1e-6: cands.add(round(float(along), 9))
            for i in range(5):
                Lside = np.linalg.norm(V[(i + 1) % 5] - V[i])
                for along in cands:
                    for start in (along, along - Lside):     # side ends at that corner, or starts there
                        if not (-Lside + 1e-6 < start < -1e-6): continue
                        W = place((V, L, c), i, q + start * u, th)
                        if ok_new(W):
                            tiles.append((W, L, c)); r = rec()
                            if r: return r
                            tiles.pop()
    return None
tiles.append((P0.copy(), LAB, 1))
r = rec()
print('result', r, 'tiles', len(tiles), 'nodes', nodes, f'{time.time() - t0:.0f} s', flush=True)
if found:
    import pickle; pickle.dump({'D': D0, 'tiles': [(V.tolist(), L, c) for V, L, c in found]}, open(f'grow_9_{D0}.pkl', 'wb'))
    print('patch saved; lattice and symmetry: t9_lattice.py')
print('FINAL ' + ('ok (patch grown)' if found else 'none'))
