"""T1 tie (30 Dec 2026), part (a), one closed case of the RUNNER reading: tiles whose corners all lie on rotation axes of G.
RUNNER: k convex parts, each the image of the first under some element of G (the images need not form a group orbit).
Corner lemma (README, T1 TIE): in a RUNNER tiling of the sphere by convex polygons, every corner of the tile lies on a
rotation axis of G, or on a mirror of G, or is G-equivalent to another corner of the same tile. This script settles the
first case completely, for every k: every strictly convex spherical polygon with 3 to 5 corners among the rotation-axis
points of G (5 suffices: a monohedral tiling has fewer than 6 corners per tile on average, by Euler's formula) whose area is
4 pi / k (k integer, 2 <= k <= 48; floats only as a prefilter, margin 1e-9) is tested EXACTLY for every subset of its
G-images that tiles the sphere (exact cover of one test point per sector at every vertex of the arrangement of all walls of
all images: dc_lib's test, run as an exact-cover search). For every RUNNER tiling found the script asks whether the same
cone tiles under some subgroup of G (STRICT); the (fraction, formula) pair of the part of the parent is compared with the list.
Usage: dc_runner_axes.py TO|P16 list.json out.json [control], control 'nogroup' = skip the STRICT test (every runner tiling
then counts as unexplained: must FAIL). With Claude (Anthropic)."""
import sys, json, math, itertools, time
from functools import cmp_to_key
from dc_lib import *
from dc_families import rot_axes
from dc_classify import farea, convex_cycle

def test_points(tiles):
    """one test point per sector at every vertex of the arrangement of all walls (as dc_lib.tiling): list of (v, u)"""
    planes = sorted({pline(n) for t in tiles for n in t}); verts = set(); P = []
    for a, b in itertools.combinations(planes, 2):
        v = cross(a, b)
        if any(v): v = prim(v); verts.add(v); verts.add(tuple(-x for x in v))
    for v in sorted(verts):
        thr = [n for n in planes if dot(n, v) == 0]; rays = []
        for n in thr: t = cross(v, n); rays.append(t); rays.append(tuple(-x for x in t))
        r0 = rays[0]
        def half(r):
            c = dot(v, cross(r0, r)); d = dot(r0, r); return 0 if (c > 0 or (c == 0 and d > 0)) else 1
        def cmp(r1, r2):
            h1, h2 = half(r1), half(r2)
            if h1 != h2: return h1 - h2
            c = dot(v, cross(r1, r2)); return -1 if c > 0 else (1 if c < 0 else 0)
        rays = sorted(set(prim(r) for r in rays), key=cmp_to_key(cmp))
        for i in range(len(rays)):
            r1, r2 = rays[i], rays[(i + 1) % len(rays)]; u = tuple(r1[k] + r2[k] for k in range(3))
            assert any(u) and dot(v, cross(r1, u)) > 0 and dot(v, cross(u, r2)) > 0
            P.append((v, u))
    return P
def inside(t, v, u):
    for n in t:
        s = dot(n, v)
        if s == 0: s = dot(n, u)
        if s <= 0: return False
    return True
def exact_covers(tiles, k, limit=50):
    """all subsets of exactly k tiles that cover every test point exactly once (up to `limit` solutions)"""
    P = test_points(tiles); cov = [frozenset(i for i, (v, u) in enumerate(P) if inside(t, v, u)) for t in tiles]
    sols = []; byp = {}
    for j, c in enumerate(cov):
        for i in c: byp.setdefault(i, []).append(j)
    if len(byp) < len(P): return []
    def rec(chosen, covered):
        if len(sols) >= limit: return
        if len(covered) == len(P):
            if len(chosen) == k: sols.append(tuple(sorted(chosen)))
            return
        if len(chosen) >= k: return
        i = min((i for i in range(len(P)) if i not in covered), key=lambda i: len(byp[i]))
        for j in byp[i]:
            if cov[j] & covered: continue
            rec(chosen + [j], covered | cov[j])
    rec([], frozenset()); return sols
def main(pname, listfile, outfile, control=''):
    t0 = time.time(); F, V, E = parent(pname); G = frozenset(OH) if pname == 'TO' else TD; vol = volume6(F)
    subs = sorted(subgroups(G), key=lambda H: (len(H), sorted(H)))
    have = {(d['k'], d['formula']) for d in json.load(open(listfile))}
    A = sorted(rot_axes(G)); print(f'== parent {pname}, group of order {len(G)}: {len(A)} rotation-axis points; control: {control or "none"}')
    cand = []; seen = set()
    for m in (3, 4, 5):
        for S in itertools.combinations(A, m):
            cyc = convex_cycle(list(S))
            if cyc is None: continue
            key = min(tuple(sorted(act(g, v) for v in cyc)) for g in G)
            if key in seen: continue
            seen.add(key); a = farea(cyc); k = 4 * math.pi / a
            if abs(k - round(k)) < 1e-9 and 2 <= round(k) <= 48: cand.append((cyc, round(k)))
    print(f'== convex polygons with 3 to 5 corners on rotation axes, up to G: {len(seen)}; of area 4 pi / k: {len(cand)} [{time.time() - t0:.0f}s]')
    nrun = nstrict = 0; bad = []; pairs = {}
    for cyc, k in cand:
        N, _ = cone_normals(cyc); imgs = sorted({cone_key([act(g, n) for n in N]) for g in G}); tiles = [list(t) for t in imgs]
        sols = exact_covers(tiles, k)
        if not sols: continue
        nrun += 1
        strict = False if control == 'nogroup' else any(tiling([prim(n) for n in N], K) == (True, k) for K in subs if len(K) % k == 0)
        P = part(F, N); s = signature(P); assert volume6(P) * k == vol
        pairs[(k, s)] = pairs.get((k, s), False) or strict
        if strict: nstrict += 1
        else: bad.append((cyc, k, s, len(sols)))
        print(f'   1/{k:<3d} corners {cyc}: {len(sols)}{"+" if len(sols) >= 50 else ""} runner tilings by its images; STRICT cone: {strict}; part {s}; in the list: {(k, s) in have}')
    print(f'== polygons with a RUNNER tiling: {nrun}; of them STRICT cones: {nstrict}; not strict: {len(bad)}')
    notin = sorted(p for p in pairs if p not in have)
    print(f'== their (fraction, formula) pairs: {len(pairs)}; not in the list: {notin}')
    ok = not bad and not notin
    json.dump(dict(parent=pname, candidates=len(cand), runner=nrun, strict=nstrict, not_strict=[[list(map(list, c)), k, s, n] for c, k, s, n in bad], pairs_not_in_list=notin, ok=ok), open(outfile, 'w'), indent=0)
    print(('FINAL ok' if ok else 'FINAL: some runner tilings are not explained (above)') + f' ({time.time() - t0:.0f}s)')
if __name__ == '__main__': main(*sys.argv[1:])
