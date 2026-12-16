"""Part IV (17 Dec 2026): EXACT check of the joins 8-XXII, 8-XXIII and 8-XXII-1, 8-XXIII-1 (Goldberg Section 6), as 8-XXI
(exact_join21.py) but from Part III's hexagonal and triangular pinwheels 7-XXVIII and 7-XXIX, in Q(sqrt3). The half-turn about the
x axis (through a corner of the base polygon) is in the prism's group, so the top pinwheel is the mirror (y -> -y) of the bottom one;
a column of ordinary and mirrored prisms (heights 2 H1, 2 H2) meets quad to quad, and J = ordinary piece (quad on top) + mirrored
piece above. Exact: quads coincide, J convex (hull volume = sum), F8 E14 125-44 = Goldberg's 8-XXII / 8-XXIII for H1 != H2; with a
prism of height t over the quad inserted, F8 E16 1052-28 = 8-XXII-1 / 8-XXIII-1; chirality by exact symmetry search (squared
distances in Q(sqrt3)). With Claude (Anthropic)."""
exec(open('exact_slice25_26.py').read().split('res = []')[0])
def vol_of(P): H = hull_H(P); V = polytope(H); F = faces(V, H); return V, F, volume(V, F)
def chiral(V):
    n = len(V); D = [[dot(sub(V[i], V[j]), sub(V[i], V[j])) for j in range(n)] for i in range(n)]; isos = []
    def bt(m):
        if len(m) == n: isos.append(m); return
        i = len(m)
        for j in range(n):
            if j not in m and all(D[i][k] == D[j][m[k]] for k in range(i)): bt(m + [j])
    bt([])
    for i, j, k in itertools.combinations(range(1, n), 3):
        d0 = det3(*[sub(V[q], V[0]) for q in (i, j, k)])
        if d0 != 0: break
    signs = {(det3(*[sub(V[m[q]], V[m[0]]) for q in (i, j, k)]) / d0).sign() for m in isos}
    return -1 not in signs, len(isos)
res = []
for n, name, gold in ((6, '7-XXVIII', '8-XXII'), (3, '7-XXIX', '8-XXIII')):
    for f in (Fr(1, 4), Fr(1, 3)):
        P = corners(Q3(f), n)
        for H1, H2, t in [(Fr(1, 2), Fr(1), Fr(1, 3)), (Fr(1, 2), Fr(1, 2), Fr(1, 2))]:
            L = [(x, -y, -z * H1 - H1) for x, y, z in P]; U = [(x, -y, z * H2 + H2) for x, y, z in P]
            qL = sorted(((x, y) for x, y, z in L if z == 0), key=lambda p: (float(p[0]), float(p[1])))
            qU = sorted(((x, y) for x, y, z in U if z == 0), key=lambda p: (float(p[0]), float(p[1])))
            vL, vU = vol_of(L)[2], vol_of(U)[2]
            VJ, FJ, vJ = vol_of(L + U); sJ = signature(VJ, FJ)
            U1 = [(x, y, z + t) for x, y, z in U]; qp = [(x, y, Q3(z)) for x, y in qL for z in (0, t)]
            VJ1, FJ1, vJ1 = vol_of(L + U1); sJ1 = signature(VJ1, FJ1)
            ch, ns = chiral(VJ)
            ok = qL == qU and vJ == vL + vU and vJ1 == vL + vU + vol_of(qp)[2] and sJ1 == 'F8 E16 1052-28' and (sJ == 'F8 E14 125-44' or H1 == H2)
            res.append(ok)
            print(f'{gold} from {name}, f {f}, H1 {H1}, H2 {H2}, t {t}: quads coincide {qL == qU}; J convex {vJ == vL + vU}, {sJ}{"" if H1 != H2 else " (equal heights)"}; '
                  f'J1 {sJ1}; J {"achiral" if not ch else "CHIRAL"} ({ns} symmetries)  {"ok" if ok else "FAIL"}', flush=True)
print('FINAL ok (8-XXII, 8-XXIII and -1 exact)' if all(res) else 'FINAL FAIL (see above)')
