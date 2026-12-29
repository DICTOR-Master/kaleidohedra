# Complete quarterings of the regular hexagonal prism (29 Dec 2026): censuses by the six kinds of division.
# Purpose: the README section "Complete quarterings of the hexagonal prism" proves that a division of a convex body into
# four convex pieces is one of six kinds (S slabs, X four half-planes from one chord, Y1 cap + three half-planes from a
# chord, YY two wedges + a strip, DELTA one piece inside three chords, F four cones from an inner point). This script
# searches every kind for divisions of the prism into four congruent pieces (mirror image allowed, ANY congruence, also one
# that turns part of the prism's surface into a cut face), with all cut planes through marked points of the prism.
# Marked points: 12 corners, 18 edge midpoints, 8 face centres, the centre (39). Plane pool: every plane through three
# marked points that cuts the prism, plus the two planes at quarter height.
#   modes  pieces : every piece prism n (one or two pool half-spaces) of volume 1/4 (float filter, then exact);
#                   A: four such pieces with the same formula, pairwise apart -> kinds S (path), X, two-stage;
#                   B: three caps + the middle (S star);  D: two wedges on two coplanar chords + the strip (YY);
#          capfan : a cap of volume 1/4, then three half-planes from a chord of the rest (Y1, and F with a flat piece);
#          lune   : three half-planes from a chord through the centre (1/4, 1/4, 1/2), the half cut by a central pool
#                   plane across the chord (F with two wedge pieces);
#          fan    : four cones from an inner point (the centre; half-way points to the 5 kinds of marked point), rays
#                   through marked points (F);
#          delta  : apex at a marked point of the surface; one piece = cone on three chords, three half-planes outwards.
# All volumes and congruences are exact (Q(sqrt3)); floats only pre-select candidates (tolerance 1e-7), every candidate
# is then confirmed exactly. Planes through marked points stretch with the prism, so volumes and formulas hold for every
# height; for equal-volume same-formula divisions that are not congruent at H = 1 the heights at which they are congruent
# are solved (special_heights).
# usage: hexquarter_types.py MODE OUT [jWORKERS]
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
from multiprocessing import Pool
from hexquarter_lib import *
from hexquarter_planes import marked, canon, nkey, special_heights

H = ONE; Z = ZERO; K = prism_hs(H); VOL = 3 * R3 * H; V4 = VOL / 4; V2 = VOL / 2
V4f = float(V4); V2f = float(V2); TOL = 1e-7
G = d6h()
PTS = marked(H, False) + [(Z, Z, Z)]
CORNERS = Poly(K).V
TARGET = '3113-(12)'


# ---------- float pre-filter ----------
def fl(v): return [float(c) for c in v]

def fhs(hs):
    return np.array([fl(n) for n, d in hs]), np.array([float(d) for n, d in hs])

KA, KB = fhs(K)
_TRI = {}

def fvol(A, b):
    m = len(b)
    if m not in _TRI: _TRI[m] = np.array(list(itertools.combinations(range(m), 3)))
    idx = _TRI[m]; M = A[idx]; det = np.linalg.det(M); ok = np.abs(det) > 1e-9
    if not ok.any(): return 0.0
    X = np.linalg.solve(M[ok], b[idx][ok][:, :, None])[:, :, 0]
    X = X[(X @ A.T <= b + 1e-9).all(axis=1)]
    if len(X) < 4: return 0.0
    X = np.unique(np.round(X, 9), axis=0)
    if len(X) < 4 or np.linalg.matrix_rank(X - X.mean(0), tol=1e-7) < 3: return 0.0
    try: return ConvexHull(X).volume
    except Exception: return 0.0

def fvol_hs(hs):
    A, b = fhs(hs); return fvol(np.vstack([KA, A]), np.concatenate([KB, b]))


# ---------- exact helpers ----------
def side(pl, s):
    """Half-space n.x >= d (s = +1) or n.x <= d (s = -1) of the plane (n, d), in the library's form n'.x <= d'."""
    n, d = pl
    return ((-n[0], -n[1], -n[2]), -d) if s > 0 else (n, d)

def opp(h):
    n, d = h; return ((-n[0], -n[1], -n[2]), -d)

def verts(hs):
    V = {}
    for i, j, k in itertools.combinations(range(len(hs)), 3):
        n1, d1 = hs[i]; n2, d2 = hs[j]; n3, d3 = hs[k]
        D = det3(n1, n2, n3)
        if sgn(D) == 0: continue
        c23 = cross(n2, n3); c31 = cross(n3, n1); c12 = cross(n1, n2)
        p = tuple((d1 * c23[t] + d2 * c31[t] + d3 * c12[t]) / D for t in range(3))
        if all(sgn(dot(n, p) - d) <= 0 for n, d in hs):
            V[tuple(c.key() for c in p)] = p
    return list(V.values())

def dim(points):
    """Affine dimension of a point set (-1 empty)."""
    if not points: return -1
    p0 = points[0]; d1 = None; d2 = None
    for p in points[1:]:
        v = sub(p, p0)
        if all(sgn(c) == 0 for c in v): continue
        if d1 is None: d1 = v; continue
        c = cross(d1, v)
        if all(sgn(x) == 0 for x in c): continue
        if d2 is None: d2 = c; continue
        if sgn(dot(d2, v)) != 0: return 3
    return 0 if d1 is None else (1 if d2 is None else 2)

def piece(hs):
    """Exact piece prism n hs, or None if it has no volume."""
    try:
        P = Poly(K + list(hs))
    except AssertionError:
        return None
    if not P.ok or dim(P.V) < 3: return None
    P.cuts = [h for h in hs if sum(1 for p in P.V if sgn(dot(h[0], p) - h[1]) == 0) >= 3]
    P.key = vkeyset(P.V)
    return P

class Lite(Poly):
    def __init__(self, V, F, E, deg, cuts):
        self.V = V; self.F = F; self.E = E; self.deg = deg; self.ok = True; self.cuts = cuts; self.key = vkeyset(V)

def image(P, M):
    return Lite([apply(M, v) for v in P.V], [(f, apply(M, n)) for f, n in P.F], P.E, P.deg,
                [(apply(M, n), d) for n, d in P.cuts])

def apart(P, Q):
    """Exact: the two pieces share no inner point."""
    return dim(verts(K + P.cuts + Q.cuts)) < 3

def sym_carried(P, Q):
    return any(vkeyset([apply(M, p) for p in P.V]) == Q.key for M in G)

def kind(pcs):
    """Adjacency (pairs sharing a wall) and the dimension of the set common to all four."""
    edges = 0; deg = [0] * 4
    for i, j in itertools.combinations(range(4), 2):
        if dim(verts(K + pcs[i].cuts + pcs[j].cuts)) == 2:
            edges += 1; deg[i] += 1; deg[j] += 1
    q = dim(verts(K + sum((p.cuts for p in pcs), [])))
    graph = {(3, (1, 1, 2, 2)): 'path', (3, (1, 1, 1, 3)): 'star', (4, (2, 2, 2, 2)): 'C4', (4, (1, 2, 2, 3)): 'paw',
             (5, (2, 2, 3, 3)): 'K4-e', (6, (3, 3, 3, 3)): 'K4'}.get((edges, tuple(sorted(deg))), '?')
    return '%s, common set %s' % (graph, {-1: 'empty', 0: 'point', 1: 'segment'}.get(q, '?'))

SEEN = {}

def canon_div(pcs):
    best = None
    for M in G:
        k = tuple(sorted(tuple(sorted(tuple(c.key() for c in apply(M, p)) for p in P.V)) for P in pcs))
        if best is None or k < best: best = k
    return best

def report(pcs, where, out, stats):
    """Four exact pieces, pairwise apart. Checks volumes, congruence at every height; prints one line per new division."""
    if any(p is None for p in pcs): return
    if any(not (p.volume() == V4) for p in pcs): return
    if any(not apart(pcs[i], pcs[j]) for i, j in itertools.combinations(range(4), 2)): return
    ck = canon_div(pcs)
    if ck in SEEN: return
    SEEN[ck] = 1
    stats['equal'] = stats.get('equal', 0) + 1
    codes = [p.summary() for p in pcs]
    if any(TARGET in c and c.startswith('F8') for c in codes): stats['target_equal'] = stats.get('target_equal', 0) + 1
    if len(set(codes)) > 1:
        stats['eq_codes'] = stats.get('eq_codes', set()) | {' | '.join(sorted(set(codes)))}
        return
    cong = all(congruent(pcs[0], p) for p in pcs[1:])
    if not cong:
        hs = None
        for p in pcs[1:]:
            s = set(special_heights(pcs[0], p))
            if 'all' in s: continue
            hs = s if hs is None else (hs & s)
        if hs:
            stats['special'] = stats.get('special', 0) + 1
            out('   SPECIAL HEIGHT (same formula, congruent only at H^2 in %s): %s | %s | %s' % (sorted(hs), where, codes[0], kind(pcs)))
        else:
            stats['samecode_not'] = stats.get('samecode_not', 0) + 1
        return
    stats['congruent'] = stats.get('congruent', 0) + 1
    if TARGET in codes[0] and codes[0].startswith('F8'):
        stats['target_congruent'] = stats.get('target_congruent', 0) + 1; out('   TARGET HIT: %s | %s' % (where, codes[0]))
    sc = all(sym_carried(pcs[0], p) for p in pcs[1:])
    zt = all(all(sgn(v[2]) >= 0 for v in p.V) or all(sgn(v[2]) <= 0 for v in p.V) for p in pcs)
    lab = 'carried by prism symmetries (Theorem G)' if sc else ('mid-height section (family Z)' if zt else 'OTHER')
    stats[lab] = stats.get(lab, 0) + 1
    kd = kind(pcs)
    stats.setdefault('by', {})
    stats['by'][(lab, codes[0], kd)] = stats['by'].get((lab, codes[0], kd), 0) + 1
    if lab == 'OTHER':
        out('   OTHER CONGRUENT DIVISION: %s | %s | %s | cuts %s' % (where, codes[0], kd,
            [[([round(float(c), 4) for c in n], round(float(d), 4)) for n, d in p.cuts] for p in pcs]))

def summary(out, stats, name):
    out('SUMMARY %s: divisions into four pieces of equal volume %d; with one formula but not congruent at any height %d; congruent only at a special height %d; four congruent pieces %d'
        % (name, stats.get('equal', 0), stats.get('samecode_not', 0), stats.get('special', 0), stats.get('congruent', 0)))
    out('   of the congruent: carried by prism symmetries %d; family Z %d; OTHER %d' % (
        stats.get('carried by prism symmetries (Theorem G)', 0), stats.get('mid-height section (family Z)', 0), stats.get('OTHER', 0)))
    out('   3113-(12) pieces: in equal-volume divisions %d; in congruent divisions %d' % (stats.get('target_equal', 0), stats.get('target_congruent', 0)))
    for (lab, code, kd), n in sorted(stats.get('by', {}).items()):
        out('   congruent: %s | %s | %s | x%d' % (lab, code, kd, n))
    for c in sorted(stats.get('eq_codes', set())):
        out('   equal volumes, different formulas: %s' % c)


# ---------- the plane pool ----------
def pkey(n, d):
    for c in n:
        if sgn(c) != 0:
            return nkey(tuple(x / c for x in n)) + (d / c).key()

def pool_planes():
    P3 = {}
    for a, b, c in itertools.combinations(PTS, 3):
        n = cross(sub(b, a), sub(c, a))
        if all(sgn(x) == 0 for x in n): continue
        n = canon(n); d = dot(n, a); P3[pkey(n, d)] = (n, d)
    for s in (1, -1):
        n = (Z, Z, ONE); d = H * s / 2; P3[pkey(n, d)] = (n, d)
    keep = {}
    for k, (n, d) in P3.items():
        sg = [sgn(dot(n, c) - d) for c in CORNERS]
        if max(sg) > 0 and min(sg) < 0: keep[k] = (n, d)
    keys = sorted(keep)
    planes = [keep[k] for k in keys]
    idx = {k: i for i, k in enumerate(keys)}
    reps = [i for i, (n, d) in enumerate(planes) if min(idx[pkey(apply(M, n), d)] for M in G) == i]
    return planes, reps

PLANES, REPS = pool_planes()
PN = np.array([fl(n) for n, d in PLANES]); PD = np.array([float(d) for n, d in PLANES]); CAPV = None

def init_pool():
    return REPS

def capvol(i):
    return [fvol(np.vstack([KA, [-s * PN[i]]]), np.concatenate([KB, [-s * PD[i]]])) for s in (1, -1)]

def stage1(i):
    """Float: rep plane i (either side) alone or with any plane j (either side): volume 1/4?"""
    hits = []
    for a, s1 in enumerate((1, -1)):
        if CAPV[i][a] < V4f - TOL: continue
        if abs(CAPV[i][a] - V4f) < TOL: hits.append((i, s1, -1, 0))
        A1 = np.vstack([KA, [-s1 * PN[i]]]); b1 = np.concatenate([KB, [-s1 * PD[i]]])
        for j in range(len(PD)):
            if j == i: continue
            for b, s2 in enumerate((1, -1)):
                if CAPV[j][b] < V4f - TOL: continue
                v = fvol(np.vstack([A1, [-s2 * PN[j]]]), np.concatenate([b1, [-s2 * PD[j]]]))
                if abs(v - V4f) < TOL: hits.append((i, s1, j, s2))
    return hits

def stage2(hit):
    i, s1, j, s2 = hit
    hs = [side(PLANES[i], s1)] + ([side(PLANES[j], s2)] if j >= 0 else [])
    P = piece(hs)
    if P is None or not (P.volume() == V4): return None
    return P


# ---------- line machinery: half-planes from a chord ----------
def line_fan(p, u, pts):
    """Half-planes from the line p + t u through the given points, in cyclic order: list of (normal n = u x (m - p), points)."""
    hp = []
    for m in pts:
        n = cross(u, sub(m, p))
        if all(sgn(c) == 0 for c in n): continue
        for h in hp:
            if all(sgn(c) == 0 for c in cross(h[0], n)) and sgn(dot(h[0], n)) > 0:
                h[1].append(m); break
        else:
            hp.append((n, [m]))
    if len(hp) < 3: return None
    n0 = hp[0][0]
    def half(a):
        s1 = sgn(dot(u, cross(n0, a)))
        if s1 > 0: return 0
        if s1 == 0 and sgn(dot(n0, a)) > 0: return 0
        return 1
    def cmp(x, y):
        hx, hy = half(x[0]), half(y[0])
        if hx != hy: return hx - hy
        return -sgn(dot(u, cross(x[0], y[0])))
    hp.sort(key=cmp_to_key(cmp))
    return hp

def turn(u, ni, nj):
    """+1: the angle from half-plane i to half-plane j (counter-clockwise about u) is below 180; 0: equal; -1: above."""
    return sgn(dot(u, cross(ni, nj)))

def sector(p, u, ni, nj):
    """Half-spaces of the wedge from half-plane i counter-clockwise to half-plane j (angle <= 180), else None."""
    t = turn(u, ni, nj)
    if t < 0: return None
    hs = [((-ni[0], -ni[1], -ni[2]), -dot(ni, p))]
    if t > 0: hs.append((nj, dot(nj, p)))
    return hs


# ---------- modes ----------
def mode_pieces(out, pool):
    global CAPV
    reps = init_pool()
    out('plane pool: %d planes that cut the prism, %d classes under the 24 symmetries' % (len(PLANES), len(reps)))
    CAPV = pool.map(capvol, range(len(PLANES)))
    globals()['CAPV'] = CAPV
    hits = [h for r in pool.starmap(_stage1, [(i, CAPV) for i in reps], chunksize=1) for h in r]
    out('float candidates of volume 1/4 (one or two half-spaces): %d' % len(hits))
    ps = {}
    for P in pool.imap_unordered(stage2, hits, chunksize=16):
        if P is not None: ps[P.key] = P
    # orbits
    place = {}
    for P in ps.values():
        for M in G:
            Q = image(P, M)
            if Q.key not in place: place[Q.key] = Q
    pl = list(place.values()); index = {P.key: i for i, P in enumerate(pl)}
    for P in pl: P.code_ = P.summary()
    ncut = {}
    for P in pl: ncut[len(P.cuts)] = ncut.get(len(P.cuts), 0) + 1
    out('exact pieces of volume 1/4: %d placements (%s by number of cut faces)' % (len(pl), ncut))
    bycode = {}
    for i, P in enumerate(pl): bycode.setdefault(P.code_, []).append(i)
    out('   formulas: ' + ', '.join('%s x%d' % (c, len(v)) for c, v in sorted(bycode.items())))
    out('   3113-(12) pieces of volume 1/4 with one or two cut faces: %d' % sum(len(v) for c, v in bycode.items() if TARGET in c and c.startswith('F8')))
    act = [[index[image(P, M).key] for P in pl] for M in G]
    orep = [min(a[i] for a in act) == i for i in range(len(pl))]
    for P in pl:
        P.Vf = np.array([fl(v) for v in P.V])
        c = P.cuts if len(P.cuts) == 2 else P.cuts * 2
        P.Cf = np.array([fl(n) for n, d in c]); P.Df = np.array([float(d) for n, d in c])
    # A: four pieces with one formula, pairwise separated by a cut plane of one of the two
    stA = {}
    ncl = 0
    for code, ids in sorted(bycode.items()):
        VALL = np.array([pl[i].Vf for i in ids]); CALL = np.array([pl[i].Cf for i in ids]); DALL = np.array([pl[i].Df for i in ids])
        def compat(a):
            P = pl[ids[a]]
            v1 = np.einsum('kc,nvc->knv', P.Cf, VALL) - P.Df[:, None, None]
            m1 = (v1.min(axis=2) >= -1e-9).any(axis=0)
            v2 = np.einsum('nkc,vc->nkv', CALL, P.Vf) - DALL[:, :, None]
            m2 = (v2.min(axis=2) >= -1e-9).any(axis=1)
            m = m1 | m2; m[a] = False
            return m
        cache = {}
        def cm(a):
            if a not in cache: cache[a] = compat(a)
            return cache[a]
        seen = set()
        for a in range(len(ids)):
            if not orep[ids[a]]: continue
            na = np.nonzero(cm(a))[0]
            for b in na:
                nb = cm(b)
                for c in na:
                    if c <= b or not nb[c]: continue
                    nc = cm(c)
                    for d in na:
                        if d <= c or not nb[d] or not nc[d]: continue
                        cl = (ids[a], ids[b], ids[c], ids[d])
                        ck = min(tuple(sorted(g[x] for x in cl)) for g in act)
                        if ck in seen: continue
                        seen.add(ck); ncl += 1
                        report([pl[x] for x in cl], 'A', out, stA)
    out('A: four pieces of one formula, pairwise separated (classes under the symmetries): %d' % ncl)
    summary(out, stA, 'A (kinds S path, X, two-stage; pieces with at most two cut faces)')
    # B: three caps + the middle
    stB = {}
    caps = [i for i, P in enumerate(pl) if len(P.cuts) == 1]
    out('B: caps of volume 1/4: %d placements' % len(caps))
    nB = 0
    for a in caps:
        if not orep[a]: continue
        for b, c in itertools.combinations(caps, 2):
            if a in (b, c): continue
            if apart(pl[a], pl[b]) and apart(pl[a], pl[c]) and apart(pl[b], pl[c]):
                mid = piece([opp(pl[x].cuts[0]) for x in (a, b, c)])
                nB += 1
                report([pl[a], pl[b], pl[c], mid], 'B', out, stB)
    out('B: triples of caps pairwise apart: %d' % nB)
    summary(out, stB, 'B (kind S star)')
    # D: two wedges on coplanar chords + the strip
    stD = {}
    def chord(P):
        e = [v for v in P.V if all(sgn(dot(n, v) - d) == 0 for n, d in P.cuts)]
        return (e[0], e[1]) if len(e) >= 2 and len(P.cuts) == 2 else None
    for P in pl: P.chord = chord(P)
    nD = 0
    for code, ids in sorted(bycode.items()):
        w = [i for i in ids if pl[i].chord is not None]
        for a in w:
            if not orep[a]: continue
            c1, c2 = pl[a].chord; u = sub(c2, c1)
            for b in w:
                if b == a: continue
                d1, d2 = pl[b].chord
                if sgn(det3(u, sub(d1, c1), sub(d2, c1))) != 0: continue
                n = cross(u, sub(d1, c1))
                if all(sgn(x) == 0 for x in n): n = cross(u, sub(d2, c1))
                if all(sgn(x) == 0 for x in n): continue                       # same line: kind X
                if not apart(pl[a], pl[b]): continue
                d = dot(n, c1)
                for ca in pl[a].cuts:
                    for cb in pl[b].cuts:
                        cA = [x for x in pl[a].cuts if x is not ca][0]; cB = [x for x in pl[b].cuts if x is not cb][0]
                        for s in (1, -1):
                            A = piece([side((n, d), s), opp(ca), opp(cb)]); B = piece([side((n, d), -s), opp(cA), opp(cB)])
                            if A is None or B is None: continue
                            nD += 1
                            report([pl[a], pl[b], A, B], 'D', out, stD)
    out('D: wedge pairs on coplanar chords completed by a strip plane (candidates with volume): %d' % nD)
    summary(out, stD, 'D (kind YY)')

def _stage1(i, capv):
    global CAPV
    CAPV = capv
    return stage1(i)

def caps_exact():
    init_pool()
    caps = {}
    for i in range(len(PLANES)):
        for s in (1, -1):
            if abs(fvol(np.vstack([KA, [-s * PN[i]]]), np.concatenate([KB, [-s * PD[i]]])) - V4f) < TOL:
                P = piece([side(PLANES[i], s)])
                if P is not None and P.volume() == V4: caps[P.key] = P
    reps = {}
    for P in caps.values():
        k = min(tuple(sorted(tuple(c.key() for c in apply(M, v)) for v in P.V)) for M in G)
        reps.setdefault(k, P)
    return list(reps.values())

def capfan_job(job):
    """One cap and one line through two marked points of the rest: float sectors, exact confirmation."""
    cap_cut, p, q = job
    base = [opp(cap_cut)]
    pts = [m for m in PTS if sgn(dot(base[0][0], m) - base[0][1]) <= 0]
    u = sub(q, p)
    hp = line_fan(p, u, pts)
    if hp is None: return []
    m = len(hp)
    el = []
    for i in range(m):
        sc = sector(p, u, hp[i][0], hp[(i + 1) % m][0])
        if sc is None: return []
        el.append(fvol_hs(base + sc))
    if abs(sum(el) - 3 * V4f) > 1e-6: return []
    res = []
    pre = [0.0]
    for x in el + el: pre.append(pre[-1] + x)
    for i in range(m):
        for j in range(i + 1, i + m):
            if abs(pre[j] - pre[i] - V4f) > TOL: continue
            for k in range(j + 1, i + m):
                if abs(pre[k] - pre[j] - V4f) > TOL: continue
                scs = [sector(p, u, hp[a % m][0], hp[b % m][0]) for a, b in ((i, j), (j, k), (k, i + m))]
                if any(s is None for s in scs): continue
                res.append([base + s for s in scs])
    return res

def mode_capfan(out, pool):
    caps = caps_exact()
    out('caps of volume 1/4 (classes under the symmetries): %d: %s' % (len(caps), ', '.join(sorted(P.summary() for P in caps))))
    st = {}; n = 0
    for C in caps:
        cut = C.cuts[0]
        pts = [m for m in PTS if sgn(dot(cut[0], m) - cut[1]) >= 0]
        jobs = [(cut, p, q) for p, q in itertools.combinations(pts, 2)]
        for res in pool.imap_unordered(capfan_job, jobs, chunksize=8):
            for three in res:
                n += 1
                report([C] + [piece(h) for h in three], 'capfan', out, st)
    out('cap + three half-planes from a chord, three sectors of volume 1/4 (float candidates): %d' % n)
    summary(out, st, 'capfan (kind Y1, and F with a flat piece)')

def mode_lune(out, pool):
    st = {}; n = 0; O = (Z, Z, Z)
    CEN = [nn for nn, d in PLANES if sgn(d) == 0]
    out('central planes of the pool: %d' % len(CEN))
    seen = set()
    for q in PTS[:-1]:
        k = min(nkey(canon(apply(M, q))) for M in G)
        if k in seen: continue
        seen.add(k)
        hp = line_fan(O, q, PTS)
        m = len(hp)
        el = []
        for i in range(m):
            sc = sector(O, q, hp[i][0], hp[(i + 1) % m][0])
            el.append(fvol_hs(sc))
        pre = [0.0]
        for x in el + el: pre.append(pre[-1] + x)
        for a in range(m):
            for mm in range(a + 1, a + m):
                if abs(pre[mm] - pre[a] - V4f) > TOL: continue
                for b in range(mm + 1, a + m):
                    if abs(pre[b] - pre[mm] - V4f) > TOL: continue
                    sA = sector(O, q, hp[a][0], hp[mm % m][0]); sB = sector(O, q, hp[mm % m][0], hp[b % m][0])
                    sE = sector(O, q, hp[b % m][0], hp[a][0])
                    if sA is None or sB is None or sE is None: continue
                    for nn in CEN:
                        if sgn(dot(nn, q)) == 0: continue
                        if abs(fvol_hs(sE + [(nn, Z)]) - V4f) > TOL: continue
                        n += 1
                        report([piece(sA), piece(sB), piece(sE + [(nn, Z)]), piece(sE + [opp((nn, Z))])], 'lune', out, st)
    out('three half-planes from a central chord (1/4, 1/4, 1/2) + a plane across the chord (float candidates): %d' % n)
    summary(out, st, 'lune (kind F with two wedge pieces)')

def rays(o, need_inside):
    ds = []
    for m in PTS:
        d = sub(m, o)
        if all(sgn(c) == 0 for c in d): continue
        if need_inside:
            mid = tuple((o[t] + m[t]) / 2 for t in range(3))
            if not all(sgn(dot(n, mid) - dd) < 0 for n, dd in K): continue
        if any(all(sgn(c) == 0 for c in cross(e, d)) and sgn(dot(e, d)) > 0 for e in ds): continue
        ds.append(d)
    return ds

def cone_hs(o, da, db, dc):
    hs = []
    for x, y, z in ((da, db, dc), (db, dc, da), (dc, da, db)):
        n = cross(x, y); s = sgn(dot(n, z))
        if s == 0: return None
        n = tuple(c * s for c in n)
        hs.append(((-n[0], -n[1], -n[2]), -dot(n, o)))
    return hs

def fan_job(job):
    o, ds, i = job
    hits = []
    for j in range(i + 1, len(ds)):
        for k in range(j + 1, len(ds)):
            hs = cone_hs(o, ds[i], ds[j], ds[k])
            if hs is None: continue
            if abs(fvol_hs(hs) - V4f) < TOL: hits.append((i, j, k))
    return hits

def apexes():
    half = lambda p: tuple(c / 2 for c in p)
    return [('centre', (Z, Z, Z)), ('half-way to a corner', half((ONE, Z, H))), ('half-way to a vertical edge midpoint', half((ONE, Z, Z))),
            ('half-way to an end edge midpoint', half((ONE * 3 / 4, S / 2, H))), ('half-way to a lateral face centre', half((ONE * 3 / 4, S / 2, Z))),
            ('half-way to an end face centre', half((Z, Z, H)))]

def mode_fan(out, pool):
    tot = {}
    for name, o in apexes():
        ds = rays(o, False)
        T = set(h for r in pool.imap_unordered(fan_job, [(o, ds, i) for i in range(len(ds))], chunksize=1) for h in r)
        st = {}; n = 0
        for (i, j, k) in sorted(T):
            for l in range(k + 1, len(ds)):
                if (i, j, l) in T and (i, k, l) in T and (j, k, l) in T:
                    hs = cone_hs(o, ds[i], ds[j], ds[k])
                    if not all(sgn(dot(nn, ds[l])) > 0 for nn, dd in hs): continue      # the fourth ray opposite the cone
                    n += 1
                    pcs = [piece(cone_hs(o, ds[a], ds[b], ds[c])) for a, b, c in ((i, j, k), (i, j, l), (i, k, l), (j, k, l))]
                    report(pcs, 'fan at ' + name, out, st)
        out('apex %s: rays %d, cones of volume 1/4: %d, fans of four such cones: %d' % (name, len(ds), len(T), n))
        summary(out, st, 'fan, apex ' + name)
        for k2, v in st.items():
            if isinstance(v, int): tot[k2] = tot.get(k2, 0) + v
    return tot

def delta_job(job):
    o, ds, i, es = job
    res = []
    for j in range(i + 1, len(ds)):
        for k in range(j + 1, len(ds)):
            d = (ds[i], ds[j], ds[k])
            A = cone_hs(o, *d)
            if A is None or abs(fvol_hs(A) - V4f) > TOL: continue
            # A[0] = plane(d0, d1) (opposite ray 2), A[1] = plane(d1, d2) (opposite ray 0), A[2] = plane(d2, d0) (opposite ray 1)
            L = []
            for t in range(3):
                a, b, c = d[t], d[(t + 1) % 3], d[(t + 2) % 3]
                lst = {}
                for e in es:
                    n = cross(a, e)
                    if all(sgn(x) == 0 for x in n): continue
                    sb, sc = sgn(dot(n, b)), sgn(dot(n, c))
                    if sb * sc >= 0: continue
                    if sb < 0: n = tuple(-x for x in n)                # n.b > 0, n.c < 0
                    lst[nkey(canon(n))] = n
                L.append(list(lst.values()))
            # outer piece beyond A[0] (shares chords 0 and 1): side of h0 holding d1 (n0.d1 > 0), side of h1 holding d0 (n1.d0 < 0)
            def outer(t, na, nb):   # beyond face A[t] = plane(d_t, d_t+1); na at chord t (side of d_t+1: +), nb at chord t+1 (side of d_t: -)
                return [opp(A[t]), ((-na[0], -na[1], -na[2]), -dot(na, o)), (nb, dot(nb, o))]
            for n0 in L[0]:
                for n1 in L[1]:
                    if abs(fvol_hs(outer(0, n0, n1)) - V4f) > TOL: continue
                    for n2 in L[2]:
                        if abs(fvol_hs(outer(1, n1, n2)) - V4f) > TOL: continue
                        res.append([A, outer(0, n0, n1), outer(1, n1, n2), outer(2, n2, n0)])
    return res

def mode_delta(out, pool):
    aps = [('a corner', (ONE, Z, H)), ('a vertical edge midpoint', (ONE, Z, Z)), ('an end edge midpoint', (ONE * 3 / 4, S / 2, H)),
           ('a lateral face centre', (ONE * 3 / 4, S / 2, Z)), ('an end face centre', (Z, Z, H))]
    for name, o in aps:
        ds = rays(o, True); es = rays(o, False)
        st = {}; n = 0
        for res in pool.imap_unordered(delta_job, [(o, ds, i, es) for i in range(len(ds))], chunksize=1):
            for four in res:
                n += 1
                report([piece(h) for h in four], 'delta at ' + name, out, st)
        out('apex %s: chords %d, divisions with one cone on three chords and three outer pieces, float volumes 1/4: %d' % (name, len(ds), n))
        summary(out, st, 'delta, apex ' + name)


def controls(out):
    X1 = (ONE, Z, Z); Y1 = (Z, ONE, Z); Z1 = (Z, Z, ONE)
    q = lambda *hs: piece(list(hs))
    good = [q(side((X1, Z), 1), side((Y1, Z), 1)), q(side((X1, Z), 1), side((Y1, Z), -1)), q(side((X1, Z), -1), side((Y1, Z), 1)), q(side((X1, Z), -1), side((Y1, Z), -1))]
    bad = [good[0], good[1], q(side((X1, Z), -1), side((Z1, Z), 1)), q(side((X1, Z), -1), side((Z1, Z), -1))]
    over = [good[0], good[0], good[2], good[3]]
    s1 = {}; s2 = {}; s3 = {}
    report(good, 'control', out, s1); report(bad, 'control', out, s2); report(over, 'control', out, s3)
    SEEN.clear()
    fv = abs(fvol_hs([side((X1, Z), 1), side((Y1, Z), 1)]) - V4f) < 1e-9
    k = kind(good)
    out('CONTROLS pass: mirror quarters counted as congruent and symmetry-carried: %s; float volume of a mirror quarter = 1/4: %s; kind: %s'
        % (s1.get('carried by prism symmetries (Theorem G)', 0) == 1, fv, k))
    out('CONTROLS fail: two mirror quarters + two half-height halves (equal volumes, not congruent): congruent %d (must be 0), equal %d (must be 1); a piece used twice: equal %d (must be 0)'
        % (s2.get('congruent', 0), s2.get('equal', 0), s3.get('equal', 0)))
    assert s1.get('carried by prism symmetries (Theorem G)', 0) == 1 and fv and s2.get('congruent', 0) == 0 and s2.get('equal', 0) == 1 and s3.get('equal', 0) == 0
    assert k == 'C4, common set segment'


if __name__ == '__main__':
    mode, outf = sys.argv[1], sys.argv[2]
    lines = []
    def out(*a):
        s = ' '.join(str(x) for x in a); print(s, flush=True); lines.append(s)
    out('MODE %s (half-height H = 1; planes stretch with the prism)' % mode)
    controls(out)
    workers = int(sys.argv[-1][1:]) if sys.argv[-1].startswith('j') else 16
    with Pool(workers) as pool:
        {'pieces': mode_pieces, 'capfan': mode_capfan, 'lune': mode_lune, 'fan': mode_fan, 'delta': mode_delta}[mode](out, pool)
    out('FINAL ok')
    open(outf, 'a').write('\n'.join(lines) + '\n\n')
