"""T3 tie (30 Dec 2026; with Claude (Anthropic)): the seven open Dehn-zero cap leads (caps.json rows 9, 10, 11, 12, 13, 53, 75).
COMPLETE search of one class of tilings: ISOHEDRAL, FACE-TO-FACE tilings in which the tile has trivial stabiliser (S is a fundamental
domain of the tiling's symmetry group). Method of Delone / Poincare's polyhedron theorem:
  a tiling of this class is the same thing as a FACE PAIRING: for every face f of S an isometry g_f (proper or improper) with
  g_f(S) on the other side of f, g_f mapping a face f* of S onto f (a congruence of polygons), g_{f*} = g_f^-1 (g_f^2 = 1 if f* = f),
  such that every EDGE CYCLE closes: walking round an edge e0 through S, g_a0 S, g_a0 g_a1 S, ... the dihedral angles add up to
  2 pi / m and the cycle map h fixes e0 pointwise, is proper and has h^m = 1 (Poincare; for a compact polyhedron the edge conditions
  suffice). Every pairing is enumerated by backtracking (faces in order; partner and polygon congruence chosen; every edge cycle that
  can be traced is checked at once; partial angle sums above 2 pi are cut).
Floats (numpy, tolerance 1e-7) are used to SEARCH; the class is finite and every branch is decided by angle sums and exact-looking
coincidences of order 1e-12 vs 1e-7 thresholds. A FOUND tiling is reported with its face pairing for exact confirmation; NONE FOUND
excludes only tilings of this class (isohedral, face-to-face, trivial stabiliser), not all tilings.
Controls: must find (cube, truncated octahedron, half cube = DICTO Octahedron Heptahedron); must find none (regular tetrahedron,
regular octahedron, caps.json row 8, which fills space in no way, by length balance).
Usage: python t3_isohedral_search.py RESULTS [rows...]   (default rows 9 10 11 12 13 53 75 + controls)
"""
import sys, os, json, time, math, itertools
import numpy as np
OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
ROWS = [int(x) for x in sys.argv[2:]] or [9, 10, 11, 12, 13, 53, 75]
TIME_PER_SOLID = float(os.environ.get('T3_TIME', '120'))
EPS = 1e-7
log = open(os.path.join(OUT, 't3_isohedral_search.log'), 'a')
def say(s): print(s); log.write(s + '\n'); log.flush()

def hull_faces(P):
    """faces of the convex polytope with corners P (n x 3): list of (outward unit normal, offset, cyclic vertex list)"""
    n = len(P); faces = []; seen = set()
    for i, j, k in itertools.combinations(range(n), 3):
        nv = np.cross(P[j] - P[i], P[k] - P[i]); L = np.linalg.norm(nv)
        if L < 1e-9: continue
        nv = nv / L; d = nv @ P[i]; s = P @ nv - d
        if np.all(s <= 1e-9): pass
        elif np.all(s >= -1e-9): nv, d, s = -nv, -d, -s
        else: continue
        on = tuple(sorted(np.where(np.abs(s) < 1e-9)[0]))
        if on in seen: continue
        seen.add(on)
        c = P[list(on)].mean(axis=0); u = P[on[0]] - c; u /= np.linalg.norm(u); w = np.cross(nv, u)
        cyc = sorted(on, key=lambda q: math.atan2((P[q] - c) @ w, (P[q] - c) @ u))   # counter-clockwise seen from outside
        faces.append((nv, d, cyc))
    return faces

class Solid:
    def __init__(self, name, P):
        self.name = name; self.P = np.array(P, float); self.c = self.P.mean(axis=0)
        self.F = hull_faces(self.P); self.nF = len(self.F)
        self.edges = {}
        for fi, (_, _, cyc) in enumerate(self.F):
            for a, b in zip(cyc, cyc[1:] + cyc[:1]):
                self.edges.setdefault(frozenset((a, b)), []).append(fi)
        assert all(len(v) == 2 for v in self.edges.values()), "edge not on two faces"
        assert len(self.P) - len(self.edges) + self.nF == 2, "Euler"
        self.theta = {}
        for e, (f1, f2) in self.edges.items():
            self.theta[e] = math.pi - math.acos(max(-1, min(1, self.F[f1][0] @ self.F[f2][0])))
        self.corr = {}   # (fs, f) -> list of 4x4 isometries g with g(fs) = f, g(S) beyond f
        for fs in range(self.nF):
            for f in range(self.nF):
                self.corr[(fs, f)] = self.congruences(fs, f)
    def congruences(self, fs, f):
        A = self.F[fs][2]; B = self.F[f][2]; k = len(A)
        if len(B) != k: return []
        PA, PB = self.P[A], self.P[B]
        DA = np.linalg.norm(PA[:, None] - PA[None], axis=2)
        out = []
        ns, nf = self.F[fs][0], self.F[f][0]
        for s in range(k):
            for d in (1, -1):
                perm = [(s + d * i) % k for i in range(k)]
                QB = PB[perm]
                if np.max(np.abs(np.linalg.norm(QB[:, None] - QB[None], axis=2) - DA)) > EPS: continue
                # frames: e1 along first side, e2 in plane, third = n_s  ->  e1', e2'', -n_f
                p0, p1 = PA[0], PA[1]; q0, q1 = QB[0], QB[1]
                e1 = (p1 - p0) / np.linalg.norm(p1 - p0); e2 = np.cross(ns, e1)
                f1 = (q1 - q0) / np.linalg.norm(q1 - q0)
                # e2'' from the in-plane coordinates of a far vertex
                j = int(np.argmax([abs((PA[i] - p0) @ e2) for i in range(k)]))
                x, y = (PA[j] - p0) @ e1, (PA[j] - p0) @ e2
                f2 = (QB[j] - q0 - x * f1) / y
                if abs(np.linalg.norm(f2) - 1) > EPS or abs(f2 @ f1) > EPS: continue
                M = np.column_stack([f1, f2, -nf]) @ np.column_stack([e1, e2, ns]).T
                t = q0 - M @ p0
                if np.max(np.abs(PA @ M.T + t - QB)) > EPS: continue
                g = np.eye(4); g[:3, :3] = M; g[:3, 3] = t
                # g(S) must lie beyond f: centre of g(S) on the +n_f side
                if (M @ self.c + t - q0) @ nf <= EPS: continue
                out.append(g)
        return out
    def vid(self, x):
        d = np.linalg.norm(self.P - x, axis=1); i = int(np.argmin(d))
        return i if d[i] < 1e-6 else None

def inv(g):
    h = np.eye(4); h[:3, :3] = g[:3, :3].T; h[:3, 3] = -g[:3, :3].T @ g[:3, 3]; return h

def trace(S, G, e0, a0):
    """edge cycle from edge e0 (frozenset of vertex ids) crossing face a0. G: face -> isometry or None.
    returns ('open', angle so far) | ('bad', why) | ('ok', m)"""
    e, a = e0, a0; h = np.eye(4); tot = 0.0; steps = 0
    while True:
        tot += S.theta[e]
        if tot > 2 * math.pi + 1e-6: return ('bad', 'angle')
        g = G[a]
        if g is None: return ('open', tot)
        h = h @ g
        gi = inv(g); ids = [S.vid(gi[:3, :3] @ S.P[v] + gi[:3, 3]) for v in e]
        if None in ids: return ('bad', 'vertex')
        e2 = frozenset(ids)
        if e2 not in S.edges: return ('bad', 'edge')
        # the face of S at e2 that is the image of a under g^-1 is the partner a*; the next face is the other one
        fa, fb = S.edges[e2]
        astar = S.partner[a]
        nxt = fb if fa == astar else fa
        if astar not in (fa, fb): return ('bad', 'partner')
        e, a = e2, nxt; steps += 1
        if (e, a) == (e0, a0):
            m = round(2 * math.pi / tot)
            if m < 1 or abs(m * tot - 2 * math.pi) > 1e-6: return ('bad', 'angle sum')
            P0 = [S.P[v] for v in e0]
            if any(np.linalg.norm(h[:3, :3] @ p + h[:3, 3] - p) > 1e-6 for p in P0): return ('bad', 'h moves the edge')
            if np.linalg.det(h[:3, :3]) < 0: return ('bad', 'h improper')
            hm = np.linalg.matrix_power(h, m)
            if np.max(np.abs(hm - np.eye(4))) > 1e-6: return ('bad', 'h^m')
            return ('ok', m)
        if steps > 200: return ('bad', 'long')

def search(S, time_limit, want=1, forced=None):
    S.partner = [None] * S.nF; G = [None] * S.nF
    for f, g in (forced or {}).items(): G[f] = g; S.partner[f] = f
    sols = []; t0 = time.time(); nodes = [0]; timed_out = [False]
    def consistent():
        for e, (f1, f2) in S.edges.items():
            for a in (f1, f2):
                r = trace(S, G, e, a)
                if r[0] == 'bad': return False
        return True
    def rec():
        if len(sols) >= want: return
        if time.time() - t0 > time_limit: timed_out[0] = True; return
        free = [f for f in range(S.nF) if G[f] is None]
        if not free:
            sols.append(([int(p) for p in S.partner], [g.copy() for g in G])); return
        f = free[0]
        for fs in free:
            for g in S.corr[(fs, f)]:
                nodes[0] += 1
                if fs == f:
                    if np.max(np.abs(g @ g - np.eye(4))) > 1e-6: continue
                    G[f] = g; S.partner[f] = f
                    if consistent(): rec()
                    G[f] = None; S.partner[f] = None
                else:
                    G[f] = g; G[fs] = inv(g); S.partner[f] = fs; S.partner[fs] = f
                    if consistent(): rec()
                    G[f] = G[fs] = None; S.partner[f] = S.partner[fs] = None
                if len(sols) >= want or timed_out[0]: return
    rec()
    return sols, nodes[0], timed_out[0], time.time() - t0

def describe(S, sol):
    partner, G = sol
    L = []
    for f in range(S.nF):
        g = G[f]; kind = 'proper' if np.linalg.det(g[:3, :3]) > 0 else 'improper'
        L.append(f"f{f}({len(S.F[f][2])}-gon) <-> f{partner[f]}  {kind}")
    return L

def controls():
    cube = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
    TO = [p for q in itertools.permutations((0, 1, 2)) for p in itertools.product(*[(v, -v) if v else (0,) for v in q])]
    TO = list({tuple(p) for p in TO})

    half = [(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (1, 2, 0), (2, 0, 1), (1, 0, 2), (0, 2, 1), (0, 1, 2)]
    tet = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
    octa = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
    hexp = [(math.cos(k * math.pi / 3), math.sin(k * math.pi / 3), z) for k in range(6) for z in (0, 1)]
    rd = [(1, 1, 1), (1, 1, -1), (1, -1, 1), (1, -1, -1), (-1, 1, 1), (-1, 1, -1), (-1, -1, 1), (-1, -1, -1), (2, 0, 0), (-2, 0, 0), (0, 2, 0), (0, -2, 0), (0, 0, 2), (0, 0, -2)]
    tri = [(0, 0, 0), (1, 0, 0), (0.5, math.sqrt(3) / 2, 0), (0, 0, 1), (1, 0, 1), (0.5, math.sqrt(3) / 2, 1)]
    return [('cube', cube, True), ('truncated octahedron', TO, True), ('half cube (DICTO Octahedron Heptahedron)', half, True),
            ('regular hexagonal prism', hexp, True), ('rhombic dodecahedron', rd, True), ('regular triangular prism', tri, True),
            ('regular tetrahedron', tet, False), ('regular octahedron', octa, False)]

HALVING = r"""
STABILISER GENERATED BY MIRRORS. If the tiling keeps S with stabiliser H generated by mirrors of S (one mirror, or two mirrors at
pi/k), then S_H = S cut by those mirrors (a convex fundamental domain of H on S) tiles isohedrally, face to face, with trivial
stabiliser, its cut faces paired with themselves by the mirrors. So the same search on S_H with those pairings forced covers these.
"""
def mirrors(S):
    out = []
    for i, j in itertools.combinations(range(len(S.P)), 2):
        n = S.P[i] - S.P[j]; n = n / np.linalg.norm(n)
        if abs(n @ (0.5 * (S.P[i] + S.P[j]) - S.c)) > 1e-7: continue
        R = S.P - 2 * np.outer((S.P - S.c) @ n, n)
        if all(S.vid(x) is not None for x in R) and not any(abs(abs(n @ m) - 1) < 1e-9 for m in out): out.append(n)
    return out
def reflection(n, c):
    g = np.eye(4); M = np.eye(3) - 2 * np.outer(n, n); g[:3, :3] = M; g[:3, 3] = c - M @ c; return g
def cut(S, normals, name):
    H = [(f[0], f[1]) for f in S.F] + [(n, n @ S.c) for n in normals]
    pts = []
    for a, b, d in itertools.combinations(H, 3):
        A = np.array([a[0], b[0], d[0]])
        if abs(np.linalg.det(A)) < 1e-10: continue
        x = np.linalg.solve(A, np.array([a[1], b[1], d[1]]))
        if all(n @ x <= h + 1e-9 for n, h in H) and not any(np.linalg.norm(x - p) < 1e-7 for p in pts): pts.append(x)
    T = Solid(name, pts); forced = {}
    for fi, (nv, d, cyc) in enumerate(T.F):
        for n in normals:
            if np.linalg.norm(nv - n) < 1e-7: forced[fi] = reflection(n, S.c)
    assert len(forced) == len(normals)
    return T, forced
def subgroups(S):
    M = mirrors(S); out = [([m], "one mirror") for m in M]
    for m1, m2 in itertools.combinations(M, 2):
        ang = math.degrees(math.acos(min(1, abs(m1 @ m2))))   # angle between the mirror planes, <= 90
        k = round(180 / ang) if ang > 1e-6 else 0
        if k and abs(180 / k - ang) < 1e-6:
            # wedge of angle pi/k: half-spaces n1.x <= 0 and s n2.x <= 0 with the wedge angle = pi - angle(n1, s n2)
            s = 1 if (m1 @ m2) < 0 else -1
            out.append(([m1, s * m2], f"two mirrors at {180 / k:.0f} deg"))
    return out, len(M)

if __name__ == '__main__':
    caps = json.load(open(os.path.join(OUT, 'caps.json')))
    say(f"=== t3_isohedral_search {time.strftime('%Y-%m-%d %H:%M')}  time limit per solid {TIME_PER_SOLID:.0f} s ===")
    fails = []
    def run_all(S, label):
        """trivial stabiliser, then every stabiliser generated by mirrors of S; returns (found description or None, complete?)"""
        sols, nodes, to, dt = search(S, TIME_PER_SOLID)
        lines = [f"{label}: trivial stabiliser: {'FOUND' if sols else ('none, complete' if not to else 'TIMED OUT')} ({nodes} nodes, {dt:.1f} s)"]
        found = ('trivial', S, sols[0]) if sols else None; complete = not to
        subs, nm = subgroups(S)
        lines.append(f"{label}: {nm} mirrors; stabilisers generated by mirrors: {len(subs)}")
        for normals, what in subs:
            T, forced = cut(S, normals, label + ' cut')
            s2, n2, to2, dt2 = search(T, TIME_PER_SOLID, forced=forced)
            lines.append(f"    {what}: S_H has {T.nF} faces: {'FOUND' if s2 else ('none, complete' if not to2 else 'TIMED OUT')} ({n2} nodes, {dt2:.1f} s)")
            complete = complete and not to2
            if s2 and not found: found = (what, T, s2[0])
        return found, complete, lines
    for name, P, must in controls():
        S = Solid(name, P); found, complete, lines = run_all(S, f"CONTROL {name}")
        say(lines[0]); nsub = len(lines) - 2; nfound = sum(1 for l in lines[2:] if "FOUND" in l)
        say(f"CONTROL {name}: stabilisers generated by mirrors: {nsub}, tilings found for {nfound} of them")
        ok = (bool(found) == must) and (must or complete)
        say(f"CONTROL {name}: must {'find' if must else 'find none'} -> {'PASS' if ok else 'FAIL'}")
        if not ok: fails.append(name)
    for r in [8] + ROWS:
        row = caps[r]; S = Solid(f"row {r}", row['corners_float'])
        assert S.nF == row['F'] and len(S.P) == row['V'], (S.nF, row['F'])
        say(f"row {r} ({row['solid']}, {row['symmetry']}, V/E/F {row['V']}/{row['E']}/{row['F']}, {row['label']})")
        found, complete, lines = run_all(S, f"row {r}")
        for l in lines: say('  ' + l)
        verdict = 'FOUND' if found else ('none in the class (search COMPLETE)' if complete else 'none so far (INCOMPLETE)')
        say(f"  row {r}: {verdict}")
        if r == 8:
            ok = not found and complete; say(f"  CONTROL row 8 (fills space in no way) must give none, completely: {'PASS' if ok else 'FAIL'}")
            if not ok: fails.append('row 8 control')
        if found:
            what, T, sol = found
            for l in describe(T, sol): say('    ' + l)
            json.dump({'row': r, 'stabiliser': what, 'corners_float': T.P.tolist(), 'partner': sol[0], 'G': [g.tolist() for g in sol[1]]},
                      open(os.path.join(OUT, f't3_isohedral_row{r}.json'), 'w'))
    say(f"FINAL {'ok' if not fails else 'FAIL ' + str(fails)}")
