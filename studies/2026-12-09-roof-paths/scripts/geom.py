# DICTO · dictospheres.com — Euclid's roofs as a surface, and paths on it (DICTO 9 Dec 2026: "with a Euclid roof construction there
# are nearly great circles formed that would join lines of irregular hexagons ... start with any cube edge and follow in a straight path
# across the form of the dodecahedron"; and "the same starting with the short edges"). With Claude (Anthropic).
# The solid of k-mix src/app/euclid-roofs.js: cube corners (±1, ±1, ±1) and the cyclic permutations of (0, ±(1 + h), ±(1 − h²)). For
# 0 < h < 1 the roofs' trapezoids and the neighbouring gables are coplanar: 12 pentagons (checked exactly in exact.py); h = 1: 12 rhombi
# (Kepler); h = 0: the cube (its 6 squares; the ridges are the mid-lines of the faces). Arithmetic: mpmath at 50 digits.
# Straightest continuation through a corner (Polthier and Schmies, "Straightest geodesics on polyhedral surfaces", 1998): leave at half
# the total angle on both sides. Across an edge: the unfolding (the angle with the edge is kept).
import itertools
import mpmath as mp

mp.mp.dps = 50
PHI = (1 + mp.sqrt(5)) / 2
EPS = mp.mpf(10) ** -30

def vec(*a): return [mp.mpf(x) for x in a]
def add(a, b): return [x + y for x, y in zip(a, b)]
def sub(a, b): return [x - y for x, y in zip(a, b)]
def mul(a, s): return [x * s for x in a]
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
def norm(a): return mp.sqrt(dot(a, a))
def unit(a): return mul(a, 1 / norm(a))
def ang(a, b): return mp.acos(max(-1, min(1, dot(a, b) / (norm(a) * norm(b)))))
def deg(x): return x * 180 / mp.pi


def solid(h):
    """{V: corners, F: faces (corner lists, outward order), kind: per corner 'C' cube corner or 'R' ridge end, ridges: [(i, j)],
    cube: [(i, j)] cube edges}. h = 0: the cube with V the 8 corners and the ridges as mid-line segments (end points added to V as
    flat points of the faces' edges is avoided: the ridges are kept as segments only)."""
    h = mp.mpf(h)
    V = [vec(x, y, z) for x in (1, -1) for y in (1, -1) for z in (1, -1)]; kind = ['C'] * 8
    ridges = []
    for k in range(3):                      # the roof over x_k = s, ridge along axis i = k + 1 (euclid-roofs.js roofsAt)
        for s in (1, -1):
            i = (k + 1) % 3; r = 1 - h * h; top = s * (1 + h)
            pair = []
            for a in (r, -r):
                p = [mp.mpf(0)] * 3; p[i] = a; p[k] = top; pair.append(p)
            ridges.append((k, s, pair))
    if h == 0:
        F = []
        for k in range(3):
            for s in (1, -1):
                i, j = (k + 1) % 3, (k + 2) % 3
                def at(a, b):
                    p = [mp.mpf(0)] * 3; p[k] = s; p[i] = a; p[j] = b; return V.index(p)
                F.append(orient(V, [at(1, 1), at(-1, 1), at(-1, -1), at(1, -1)]))
        cube = cube_edges(V)
        return {'V': V, 'F': F, 'kind': kind, 'ridge_segs': [p for _, _, p in ridges], 'cube': cube, 'h': h, 'ridges': []}
    idx = {}
    for k, s, pair in ridges:
        for p in pair:
            key = tuple(mp.nstr(x, 20) for x in p)
            if key not in idx: idx[key] = len(V); V.append(p); kind.append('R')
    def vid(p):
        for n, q in enumerate(V):
            if norm(sub(p, q)) < EPS: return n
        raise KeyError(p)
    F = []
    for k, s, (R1, R2) in ridges:
        i, j = (k + 1) % 3, (k + 2) % 3
        def C(a, b):
            p = [mp.mpf(0)] * 3; p[i] = a; p[j] = b; p[k] = s; return vid(p)
        r1, r2 = vid(R1), vid(R2)
        for sj in (1, -1):                  # the trapezoid towards sj·j and the gable of the roof over x_j = sj that shares its cube edge
            a, b = C(1, sj), C(-1, sj)
            apex = None
            for k2, s2, (Q1, Q2) in ridges:
                if k2 == j and s2 == sj:
                    for Q in (Q1, Q2):          # the gable apex: the ridge end of that roof nearest the cube edge a-b (its x_k sign = s)
                        if Q[k] * s > 0: apex = vid(Q)
            face = [a, apex, b, r2, r1] if h != 1 else [a, apex, b, r1]
            F.append(orient(V, face))
    S = {'V': V, 'F': F, 'kind': kind, 'h': h, 'cube': cube_edges(V[:8]),
         'ridges': [(vid(R1), vid(R2)) for _, _, (R1, R2) in ridges] if h != 1 else []}
    return S


def cube_edges(V8):
    return [(a, b) for a, b in itertools.combinations(range(8), 2) if sum(1 for x, y in zip(V8[a], V8[b]) if x != y) == 1]


def orient(V, f):
    """Order the corners of a planar convex face cyclically, outward normal."""
    c = mul(sum_v([V[i] for i in f]), mp.mpf(1) / len(f)); n = None
    for a, b in itertools.combinations(f, 2):
        n = cross(sub(V[a], c), sub(V[b], c))
        if norm(n) > 1e-10: break
    if dot(n, c) < 0: n = mul(n, -1)
    u = unit(sub(V[f[0]], c)); w = cross(unit(n), u)
    return sorted(f, key=lambda i: mp.atan2(dot(sub(V[i], c), w), dot(sub(V[i], c), u)))


def sum_v(L):
    s = [mp.mpf(0)] * 3
    for v in L: s = add(s, v)
    return s


def normal(S, f):
    V = S['V']; F = S['F'][f]; c = mul(sum_v([V[i] for i in F]), mp.mpf(1) / len(F))
    return unit(cross(sub(V[F[1]], V[F[0]]), sub(V[F[2]], V[F[0]])))


def edge_faces(S):
    E = {}
    for fi, f in enumerate(S['F']):
        for a, b in zip(f, f[1:] + f[:1]): E.setdefault(frozenset((a, b)), []).append(fi)
    return E


def fan(S, v):
    """The faces round corner v in cyclic order: [(face, first edge end, second edge end, angle)], and the total angle."""
    V = S['V']; out = []
    for fi, f in enumerate(S['F']):
        if v in f:
            n = len(f); k = f.index(v); a, b = f[(k + 1) % n], f[(k - 1) % n]  # outward order: a after v, b before v
            out.append([fi, a, b, ang(sub(V[a], V[v]), sub(V[b], V[v]))])
    # chain: face whose 'b' edge is the next face's 'a' edge
    ch = [out[0]]
    while len(ch) < len(out):
        nxt = [o for o in out if o[1] == ch[-1][2]]; assert len(nxt) == 1; ch.append(nxt[0])
    return ch, sum(o[3] for o in ch)


def dir_in_face(S, v, fa, a, b, alpha):
    """Unit direction from corner v in face fa at angle alpha from edge v->a towards edge v->b."""
    V = S['V']; u = unit(sub(V[a], V[v])); w = sub(V[b], V[v]); w = unit(sub(w, mul(u, dot(w, u))))
    return add(mul(u, mp.cos(alpha)), mul(w, mp.sin(alpha)))


def position(S, v, ch, ray, face_hint=None):
    """Angle position (from the first edge of the fan, going round) of a ray from v lying in one of the fan's faces."""
    V = S['V']; cum = mp.mpf(0); best = None
    for fi, a, b, t in ch:
        n = normal(S, fi)
        if abs(dot(n, ray)) < 1e-25:
            x = ang(sub(V[a], V[v]), ray); y = ang(sub(V[b], V[v]), ray)
            if abs(x + y - t) < 1e-25 and (face_hint is None or fi == face_hint or best is None):
                best = cum + x
        cum += t
    assert best is not None
    return best


def face_of_ray(S, v, ch, ray):
    V = S['V']
    for fi, a, b, t in ch:
        if abs(dot(normal(S, fi), ray)) < 1e-25:
            x = ang(sub(V[a], V[v]), ray); y = ang(sub(V[b], V[v]), ray)
            if abs(x + y - t) < 1e-25: return fi
    raise ValueError('ray in no face')


def ray_at(S, v, ch, pos, total):
    """(face, direction, edge end or None) of the ray at angle position pos round v."""
    pos = pos % total; cum = mp.mpf(0)
    for fi, a, b, t in ch:
        if abs(pos - cum) < 1e-25: return fi, unit(sub(S['V'][a], S['V'][v])), a
        if pos < cum + t - mp.mpf(10) ** -25: return fi, dir_in_face(S, v, fi, a, b, pos - cum), None
        cum += t
    fi, a, b, t = ch[0]; return fi, unit(sub(S['V'][a], S['V'][v])), a


def trace(S, v0, d0, face0=None, max_events=400):
    """The straightest geodesic from corner v0 leaving in direction d0 (in face0, or along an edge). Returns
    {'pts': event points, 'events': [(kind, data)], 'closed': bool, 'turns': vertex turning data}."""
    V = S['V']; E = edge_faces(S)
    pts = [V[v0]]; events = [('corner', v0)]; seen = {}
    state = ('corner', v0, d0, face0); turns = []
    for step in range(max_events):
        kind, x, d, fa = state
        if kind == 'corner':
            v = x; ch, tot = fan(S, v)
            key = ('c', v, tuple(mp.nstr(c, 18) for c in d))
            if key in seen: return {'pts': pts, 'events': events, 'closed': True, 'turns': turns, 'start': seen[key]}
            seen[key] = len(pts) - 1
            # does d run along an edge?
            along = None
            for fi, a, b, t in ch:
                if norm(sub(unit(sub(V[a], V[v])), d)) < 1e-25: along = a
            if along is not None:
                nxt = along; pts.append(V[nxt]); events.append(('corner', nxt))
                back = unit(sub(V[v], V[nxt])); state = ('arrive', nxt, back, None); continue
            # inside a face: exit
            fi = fa if fa is not None else face_of_ray(S, v, ch, d)
            p, d, nxt = exit_face(S, fi, V[v], d, E, start_corner=v)
            state = nxt; pts.append(p); events.append(nxt[:2] if nxt[0] == 'edge' else ('corner', nxt[1]))
            continue
        if kind == 'arrive':                    # at corner x, back ray d (unit, pointing to where we came from)
            v = x; ch, tot = fan(S, v); bp = position(S, v, ch, d)
            op = bp + tot / 2; fi, dn, a = ray_at(S, v, ch, op, tot)
            turns.append({'corner': v, 'total': tot, 'back': bp})
            state = ('corner', v, dn, fi if a is None else None); continue
        if kind == 'edge':                      # at point x on an edge, direction d, now in face fa
            key = ('e', tuple(mp.nstr(c, 18) for c in x), tuple(mp.nstr(c, 18) for c in d))
            if key in seen: return {'pts': pts, 'events': events, 'closed': True, 'turns': turns, 'start': seen[key]}
            seen[key] = len(pts) - 1
            p, d2, nxt = exit_face(S, fa, x, d, E)
            state = nxt; pts.append(p); events.append(nxt[:2] if nxt[0] == 'edge' else ('corner', nxt[1]))
    return {'pts': pts, 'events': events, 'closed': False, 'turns': turns}


def exit_face(S, fi, p, d, E, start_corner=None):
    """Leave face fi from p in direction d: the first edge hit. Returns (point, direction, next state)."""
    V = S['V']; f = S['F'][fi]; n = normal(S, fi); best = None
    for a, b in zip(f, f[1:] + f[:1]):
        if start_corner in (a, b): continue
        A, B = V[a], V[b]; e = sub(B, A)
        # p + t d = A + s e  (in the plane): solve with the in-plane perpendiculars
        m = cross(n, e)                         # in-plane, perpendicular to e
        den = dot(d, m)
        if abs(den) < 1e-30: continue
        t = dot(sub(A, p), m) / den
        if t <= mp.mpf(10) ** -25: continue
        q = add(p, mul(d, t)); s = dot(sub(q, A), e) / dot(e, e)
        if s < -1e-20 or s > 1 + 1e-20: continue
        if best is None or t < best[0]: best = (t, q, a, b, s)
    t, q, a, b, s = best
    if abs(s) < 1e-25: return V[a], d, ('arrive', a, mul(d, -1), None)
    if abs(s - 1) < 1e-25: return V[b], d, ('arrive', b, mul(d, -1), None)
    g = [x for x in E[frozenset((a, b))] if x != fi][0]
    e = unit(sub(V[b], V[a])); m1 = unit(cross(e, n))
    if dot(m1, sub(q, mul(sum_v([V[i] for i in S['F'][fi]]), mp.mpf(1) / len(S['F'][fi])))) < 0: m1 = mul(m1, -1)   # outward from fi
    n2 = normal(S, g); m2 = unit(cross(e, n2))
    c2 = mul(sum_v([V[i] for i in S['F'][g]]), mp.mpf(1) / len(S['F'][g]))
    if dot(m2, sub(c2, q)) < 0: m2 = mul(m2, -1)                                  # into g
    d2 = add(mul(e, dot(d, e)), mul(m2, dot(d, m1)))
    return q, d2, ('edge', q, unit(d2), g)


# fix up: 'edge' state tuples carry (kind, point, direction, face)
def deviation(pts, n=None, samples=60):
    """Max angle (degrees) of the radial projection of the polyline pts (closed) from the plane through 0 with normal n; if n is None,
    the minimax plane (search + refinement). Returns (deg, n)."""
    P = []
    for A, B in zip(pts, pts[1:] + pts[:1]):
        for k in range(samples): P.append(add(A, mul(sub(B, A), mp.mpf(k) / samples)))
    import numpy as np
    Pf = np.array([[float(x) for x in p] for p in P]); Pf /= np.linalg.norm(Pf, axis=1)[:, None]
    f = lambda nn: np.abs(Pf @ (nn / np.linalg.norm(nn))).max()
    if n is None:
        from scipy.optimize import minimize
        best = None
        for th in np.linspace(0, np.pi, 19):
            for ph in np.linspace(0, 2 * np.pi, 37):
                nn = np.array([np.sin(th) * np.cos(ph), np.sin(th) * np.sin(ph), np.cos(th)])
                v = f(nn)
                if best is None or v < best[0]: best = (v, nn)
        r = minimize(f, best[1], method='Nelder-Mead', options={'xatol': 1e-12, 'fatol': 1e-14, 'maxiter': 20000})
        nn = r.x / np.linalg.norm(r.x)
    else:
        nn = np.array([float(x) for x in n]); nn /= np.linalg.norm(nn)
    return float(np.degrees(np.arcsin(min(1.0, f(nn))))), nn
