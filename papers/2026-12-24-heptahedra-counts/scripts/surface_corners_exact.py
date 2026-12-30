# Surface corners of the filled build (body + whole shells 1..n) of the five Platonic builds of the DICTO Heptahedra, recounted
# independently of the whole-shell deficit study (studies/2026-12-30-heptahedra-whole-shell-deficits, which merges coplanar faces of
# the exact surface). 31 Dec 2026, counts paper review; with Claude (Anthropic).
# METHOD: the refined cell complex of gnomon_whole_exact.py (same construction, same exact bodies). A 2-cell is on the surface when
# exactly one piece of the filled build has it. The surface is a closed 2-manifold (deficit study, proved), so at a surface point v
# the surface cells round v lie in 1 plane (flat point), 2 planes (a point inside a straight fold: transitions between two planes
# can happen only on the two rays of their common line through v), or at least 3 planes: a CORNER. Planes through v are compared
# exactly (normals in Z[sqrt5]^3, parallel iff their cross product is 0). Spikes and pits: sign of the deficit 360 deg minus the sum
# of the face angles at v, computed in floating point as a cross-check only (smallest |deficit| of the study 2.75 deg; tolerance
# 1e-6 deg), not used for the corner count.
# CHECK (must pass): corners = the study's proved quadratics D 150n^2+360n+212, I 50n^2+120n+72, C 60n^2+120n+62, T 10n^2+24n+16,
# O 20n^2+36n+24; spikes and pits = its quadratics.
# Run in a directory holding angle_seq_20dec.py, layer2.py (shell-distances study) and gnomon_whole_exact.py.
# Usage: python surface_corners_exact.py ND NI NC NT NO
import sys, math, time
src = open('gnomon_whole_exact.py').read().split('res = {}; t0')[0]
sys.argv = sys.argv[:6]; exec(src)
CORN = {'dodecahedron': (150, 360, 212), 'icosahedron': (50, 120, 72), 'cube': (60, 120, 62), 'tetrahedron': (10, 24, 16), 'octahedron': (20, 36, 24)}
SPIKE = {'dodecahedron': (60, 150, 92), 'icosahedron': (20, 90, 72), 'cube': (24, 60, 38), 'tetrahedron': (4, 12, 16), 'octahedron': (8, 24, 24)}
def toq(p): return tuple((p[2 * q], p[2 * q + 1]) for q in range(3))
def normal(P):
    a, b, c = toq(P[0]), toq(P[1]), toq(P[2]); return vcross(vsub(b, a), vsub(c, a))
def par(N1, N2): return all(x == (0, 0) for x in vcross(N1, N2))
ok = True; t0 = time.time()
for nm in ORDER:
    if NM[nm] < 0: continue
    body, scale, V, k = exact_body(nm, Sf)
    mult, poly = {}, {}
    for n in range(NM[nm] + 1):
        for (T, base, kind) in shell_pieces(body, n, False):
            ref = REF_L if kind == 'L' else REF_U
            for PP in ref:
                pts = tuple(world(T, (base[0] + p[0], base[1] + p[1], base[2] + p[2])) for p in PP)
                kk = frozenset(pts); mult[kk] = mult.get(kk, 0) + 1; poly[kk] = pts
        assert max(mult.values()) <= 2
        star = {}
        for kk, m in mult.items():
            if m != 1: continue
            pts = poly[kk]; N = normal(pts); L = len(pts)
            for i, v in enumerate(pts):
                u, w = vf(toq(pts[i - 1])) - vf(toq(v)), vf(toq(pts[(i + 1) % L])) - vf(toq(v))
                ang = math.degrees(math.acos(max(-1.0, min(1.0, float(u @ w) / math.sqrt(float(u @ u) * float(w @ w))))))
                star.setdefault(v, []).append((N, ang))
        corners = spikes = pits = 0
        for v, lst in star.items():
            planes = []
            for N, _ in lst:
                if not any(par(N, M) for M in planes): planes.append(N)
            if len(planes) >= 3:
                corners += 1; d = 360 - sum(a for _, a in lst)
                if d > 1e-6: spikes += 1
                elif d < -1e-6: pits += 1
                else: ok = False; print('corner with deficit ~0', nm, n)
        a, b, c = CORN[nm]; s1, s2, s3 = SPIKE[nm]
        chk = corners == a * n * n + b * n + c and spikes == s1 * n * n + s2 * n + s3 and pits == corners - spikes
        ok &= chk
        print(nm, n, 'surface points', len(star), 'corners', corners, 'spikes', spikes, 'pits', pits, 'check', chk, f'{time.time() - t0:.1f}s', flush=True)
print('FINAL ok' if ok else 'FINAL FAIL')
