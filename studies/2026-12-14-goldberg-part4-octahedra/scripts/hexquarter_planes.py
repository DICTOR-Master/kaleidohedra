# DICTO's diagonal quarters of the regular hexagonal prism (29 Dec 2026): censuses by planes.
# Purpose: exact censuses of divisions of the prism into four pieces by planes, with an exact congruence test, to find
# every division into four congruent pieces inside each family and to decide whether any has 8-XXX's row 3113-(12).
# Two planes that cut the prism into four equal volumes both pass through the centre (README), so the two-plane families
# use central planes only:
#   base : every plane through the centre and two of: the 12 corners, 18 edge midpoints, 8 face centres;
#   rich : the same plus the quarter points of the 18 edges (so: planes through opposite edges, through the axis, through
#          corners, edge midpoints, quarter points);
#   gridN: normals (i, j sqrt3, k) with |i|, |j|, |k| <= N and all their images under the prism's 24 symmetries;
#   guil : first cut = one of the base central planes (one per symmetry class), second cut = any plane through three of
#          the 39 marked points (corners, edge midpoints, face centres, centre), cutting one half in two; the other half is
#          cut by the image under the point reflection.
# For every division (two-plane families: one pair per orbit under the 24 symmetries): pieces A, B (the other two are their
# images under the point reflection); exact volume of A; exact congruence test A ~ B (mirror image allowed); whether a
# symmetry of the prism carries A onto B; Goldberg formulas.
# base, rich, guil planes stretch with the prism, so equal volume and the formulas do not depend on the height; for the
# equal-volume divisions with A, B of the same formula that are not congruent, special_heights finds every height at which
# they are (run at half-height 1).
# usage: hexquarter_planes.py base|rich|gridN|guil OUT H1 H2 ... [jWORKERS]
#        (H = half-height "p/q" or "p/q,r/s" for p/q + (r/s) sqrt3)
import sys, itertools
from multiprocessing import Pool
from hexquarter_lib import *

TARGET = '3113-(12)'
G = d6h()

def parse(t):
    p = t.split(','); return q3(Fr(p[0]), Fr(p[1]) if len(p) > 1 else 0)

def marked(H, rich):
    half = ONE / 2; z = ZERO
    hexv = [(ONE, z), (half, S), (-half, S), (-ONE, z), (-half, -S), (half, -S)]
    pts = []
    for (x, y) in hexv:
        pts += [(x, y, H), (x, y, -H), (x, y, z)]                     # corners, vertical edge midpoints
        if rich: pts += [(x, y, H / 2), (x, y, -H / 2)]
    for i in range(6):
        (x1, y1), (x2, y2) = hexv[i], hexv[(i + 1) % 6]
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        pts += [(mx, my, H), (mx, my, -H), (mx, my, z)]               # rim edge midpoints, lateral face centres
        if rich:
            for w in (Fr(1, 4), Fr(3, 4)):
                qx, qy = x1 + (x2 - x1) * w, y1 + (y2 - y1) * w
                pts += [(qx, qy, H), (qx, qy, -H)]
    pts += [(z, z, H), (z, z, -H)]                                    # end face centres
    return pts

def canon(n):
    for c in n:
        if sgn(c) != 0:
            return tuple(x / c for x in n)
    return None

def nkey(n): return tuple(c.key() for c in n)

def central(H, mode):
    N = {}
    if mode.startswith('grid'):
        b = int(mode[4:])
        for i in range(-b, b + 1):
            for j in range(-b, b + 1):
                for k in range(-b, b + 1):
                    if (i, j, k) == (0, 0, 0): continue
                    for M in G:
                        n = canon(apply(M, (q3(i), q3(0, j), q3(k)))); N[nkey(n)] = n
    else:
        pts = marked(H, mode == 'rich')
        for i in range(len(pts)):
            for j in range(i + 1, len(pts)):
                n = cross(pts[i], pts[j])
                if all(sgn(c) == 0 for c in n): continue
                n = canon(n); N[nkey(n)] = n
    keys = sorted(N); idx = {k: i for i, k in enumerate(keys)}
    ns = [N[k] for k in keys]
    img = [[idx[nkey(canon(apply(M, n)))] for n in ns] for M in G]
    return ns, img

def special_heights(A, B):
    """A, B built at half-height 1 from planes that stretch with the prism. At half-height H the corners are (x, y, H z),
    so each squared distance is p + H^2 q. Returns every t = H^2 > 0 at which some bijection of the corners keeps all
    distances (A, B congruent at that height, mirror image allowed); 'all' if one does so at every height."""
    n = len(A.V)
    if n != len(B.V): return []
    def pq(Pl):
        return [[((Pl.V[i][0] - Pl.V[j][0]) * (Pl.V[i][0] - Pl.V[j][0]) + (Pl.V[i][1] - Pl.V[j][1]) * (Pl.V[i][1] - Pl.V[j][1]),
                  (Pl.V[i][2] - Pl.V[j][2]) * (Pl.V[i][2] - Pl.V[j][2])) for j in range(n)] for i in range(n)]
    a, b = pq(A), pq(B)
    sols = set(); m = [None] * n; used = [False] * n
    def rec(i, t):
        if i == n:
            sols.add('all' if t is None else str(t)); return
        for j in range(n):
            if used[j] or A.deg[i] != B.deg[j]: continue
            tt = t; ok = True
            for k in range(i):
                dp = a[i][k][0] - b[j][m[k]][0]; dq = a[i][k][1] - b[j][m[k]][1]
                if sgn(dq) == 0:
                    if sgn(dp) != 0: ok = False; break
                else:
                    v = -dp / dq
                    if sgn(v) <= 0 or (tt is not None and not (v == tt)): ok = False; break
                    tt = v
            if ok:
                used[j] = True; m[i] = j; rec(i + 1, tt); used[j] = False
    rec(0, None)
    return sorted(sols)

def work(job):
    H, n1, n2, d2 = job
    K = prism_hs(H); V4 = 3 * R3 * H / 4
    Kp = K + [cut(n1)]
    A = Poly(Kp + [((-n2[0], -n2[1], -n2[2]), -d2)]); B = Poly(Kp + [(n2, d2)])
    if not (A.ok and B.ok): return None
    ca, cb = A.summary(), B.summary()
    eqv = (A.volume() == V4)
    cong = sym = False; sp = None
    if eqv:
        if congruent(A, B):
            cong = True
            kb = vkeyset(B.V)
            sym = any(vkeyset([apply(M, p) for p in A.V]) == kb for M in G)
        elif A.code() == B.code() and H == ONE:
            sp = special_heights(A, B)
    return (ca, cb, eqv, cong, sym, [[float(c) for c in n1], [float(c) for c in n2], float(d2)], sp, sgn(d2) == 0)

if __name__ == '__main__':
    mode, outf = sys.argv[1], sys.argv[2]
    out = []
    def P(*a):
        s = ' '.join(str(x) for x in a); print(s, flush=True); out.append(s)
    # controls
    H = ONE; K = prism_hs(H); Z = ZERO
    A = Poly(K + [cut((ONE, Z, Z)), cut((Z, ONE, Z))]); B = Poly(K + [cut((ONE, Z, Z)), cut((Z, -ONE, Z))])
    C = Poly(K + [cut((ONE, Z, Z)), cut((Z, -ONE, ONE))]); D = Poly(K + [cut((ONE, Z, Z)), cut((Z, -2 * ONE, ONE))])
    def box(a, b, c): return Poly([((ONE, Z, Z), q3(a)), ((-ONE, Z, Z), Z), ((Z, ONE, Z), q3(b)), ((Z, -ONE, Z), Z), ((Z, Z, ONE), q3(c)), ((Z, Z, -ONE), Z)])
    c1, c2, c3 = congruent(A, B), congruent(A, C), congruent(C, D)
    s1 = special_heights(A, B); s2 = special_heights(box(1, 2, 3), box(1, 1, 6)); s3 = special_heights(box(1, 2, 3), box(1, 3, 5))
    P('CONTROLS congruence: mirror quarters', c1, '(must be True); mirror quarter against a wedge', c2, '(must be False); two unequal wedges', c3, '(must be False)')
    P('CONTROLS special heights: mirror quarters', s1, "(must be ['all']); boxes 1x2x3H against 1x1x6H", s2, '(must be H^2 = 1/9 only); boxes 1x2x3H against 1x3x5H', s3, '(must be none)')
    assert c1 and not c2 and not c3 and s1 == ['all'] and s2 == [str(q3(Fr(1, 9)))] and s3 == []
    tot_hit = 0; tot_nonsym = 0; tot_special = 0
    workers = int(sys.argv[-1][1:]) if sys.argv[-1].startswith('j') else 10
    with Pool(workers) as pool:
        for ht in [x for x in sys.argv[3:] if not x.startswith('j')]:
            H = parse(ht)
            if mode == 'guil':
                ns, img = central(H, 'base')
                reps = [i for i in range(len(ns)) if min(r[i] for r in img) == i]
                pts = marked(H, False) + [(Z, Z, Z)]
                P3 = {}
                for a, b, c in itertools.combinations(pts, 3):
                    n = cross(sub(b, a), sub(c, a))
                    if all(sgn(x) == 0 for x in n): continue
                    n = canon(n); d = dot(n, a); P3[nkey(n) + d.key()] = (n, d)
                jobs = [(H, ns[i], n, d) for i in reps for (n, d) in P3.values()]
                desc = 'first cuts %d (classes of %d central planes), second cuts %d' % (len(reps), len(ns), len(P3))
            else:
                ns, img = central(H, mode)
                pairs = [(i, j) for i in range(len(ns)) for j in range(i + 1, len(ns))
                         if min(tuple(sorted((r[i], r[j]))) for r in img) == (i, j)]
                jobs = [(H, ns[i], ns[j], Z) for i, j in pairs]
                desc = 'central planes %d, pairs up to symmetry %d' % (len(ns), len(pairs))
            res = [r for r in pool.map(work, jobs, chunksize=8) if r is not None]
            n_eq = sum(1 for r in res if r[2]); n_c = sum(1 for r in res if r[3]); n_s = sum(1 for r in res if r[4])
            cells_t = sum((TARGET in r[0] and r[0].startswith('F8')) + (TARGET in r[1] and r[1].startswith('F8')) for r in res)
            eq_t = sum(1 for r in res if r[2] and ((TARGET in r[0]) or (TARGET in r[1])))
            hit = [r for r in res if r[3] and TARGET in r[0]]
            nonsym = [r for r in res if r[3] and not r[4]]
            tot_hit += len(hit); tot_nonsym += len(nonsym)
            codes = {}
            for r in res:
                if r[3]: codes[r[0]] = codes.get(r[0], 0) + 1
            P('H = %s (h = %.4f) %s: %s, divisions into four pieces %d; equal volumes %d; four congruent pieces %d, of them carried by a symmetry of the prism %d'
              % (ht, 2 * float(H), mode, desc, len(res), n_eq, n_c, n_s))
            P('   pieces with 3113-(12): %d; in equal-volume divisions: %d; in congruent divisions: %d' % (cells_t, eq_t, len(hit)))
            P('   congruent divisions by formula:', ', '.join('%s x%d' % kv for kv in sorted(codes.items())))
            if mode == 'guil':
                P('   congruent divisions whose second cut misses the centre:', sum(1 for r in res if r[3] and not r[7]))
            seen = set()
            for r in res:
                if r[2] and not r[3]:
                    line = '   equal volumes, not congruent: A %s | B %s%s' % (r[0], r[1], '' if r[6] is None else ' | same formula; H^2 at which A, B are congruent: %s' % (r[6] or 'none'))
                    if r[6]: tot_special += 1
                    if line not in seen or r[6]:
                        seen.add(line); P(line + ('' if not r[6] else ' | planes %s' % (r[5],)))
            for r in nonsym: P('   CONGRUENT, NOT BY A PRISM SYMMETRY:', r)
            for r in hit: P('   TARGET HIT:', r)
    P('TOTAL %s: congruent divisions with 3113-(12): %d; congruent divisions not carried by a prism symmetry: %d; same-formula equal-volume divisions congruent at a special height: %d'
      % (mode, tot_hit, tot_nonsym, tot_special))
    P('FINAL ok')
    open(outf, 'a').write('\n'.join(out) + '\n\n')
