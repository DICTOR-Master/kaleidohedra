"""Shell surfaces, exact (14 Dec 2026; with Claude (Anthropic)); replaces the floating-point shell_surfaces.py. In every cone's
frame the plane u+v+w = s + 3/2 (the parent scaled by 1 + 2s/3) cuts the unit cubes of corner sum s-1, s, s+1 in polygons:
hexagons (sum s: the heptahedron / window interface) and triangles. Section points have rational frame coordinates; points of
different cones are identified by their exact keys (exact_fans.py); each polygon's cyclic order comes from adjacency (two section
points are neighbours iff they lie on a common face of the cube). Assembled over all cones of each parent: V, E, F, Euler
characteristic, unpaired edges, the hexagon count F*T(s+1) of Proposition 3 (F = number of cones), and every hexagon corner on
the scaled parent (exact gauge 1 + 2s/3). FINAL ok iff all hold for every parent and every s <= SMAX."""
import sys, itertools
from fractions import Fraction as Fr
from exact_fans import fan, key, point, gauge, Q5
SMAX = int(sys.argv[1]); ok = True
def section(n, t):
    pts = []
    for e in itertools.product((0, 1), repeat=3):
        for k in range(3):
            if e[k] == 0:
                a = [Fr(n[i] + e[i]) for i in range(3)]; b = list(a); b[k] += 1
                sa, sb = sum(a) - t, sum(b) - t
                if sa * sb < 0: pts.append(tuple(a[i] + (b[i] - a[i]) * sa / (sa - sb) for i in range(3)))
    def cubefaces(p): return {(i, p[i]) for i in range(3) if p[i] == n[i] or p[i] == n[i] + 1}
    cyc = [pts[0]]; rest = pts[1:]
    while rest:
        nxt = [p for p in rest if cubefaces(p) & cubefaces(cyc[-1])]; assert nxt
        cyc.append(nxt[0]); rest.remove(nxt[0])
    assert cubefaces(cyc[0]) & cubefaces(cyc[-1])
    return cyc
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    G, cones, F, _ = fan(nm)
    for s in range(SMAX + 1):
        t = Fr(2 * s + 3, 2); VS = set(); ES = {}; nh = nt = 0; okg = True
        for cone in cones:
            for n in itertools.product(range(s + 2), repeat=3):
                if sum(n) not in (s - 1, s, s + 1): continue
                P = section(n, t); ks = [key(cone, p) for p in P]
                if sum(n) == s:
                    nh += 1; okg &= len(P) == 6 and all(gauge(F, point(G, cone, p)) == Q5(1) + Q5(Fr(2 * s, 3)) for p in P)
                else: nt += 1
                VS.update(ks)
                for a, b in zip(ks, ks[1:] + ks[:1]): ES.setdefault(frozenset((a, b)), []).append(1)
        Vn, En, Fn = len(VS), len(ES), nh + nt; chi = Vn - En + Fn; bad = sum(1 for v in ES.values() if len(v) != 2)
        good = chi == 2 and bad == 0 and okg and nh == len(cones) * (s + 1) * (s + 2) // 2; ok &= good
        print(f"{nm} s={s}: cones {len(cones)}, hexagons {nh}, triangles {nt}, V {Vn}, E {En}, chi {chi}, unpaired edges {bad}, "
              f"hexagons on scale 1+2s/3 {okg}", 'ok' if good else 'FAIL', flush=True)
print('FINAL ok' if ok else 'FINAL FAIL')
