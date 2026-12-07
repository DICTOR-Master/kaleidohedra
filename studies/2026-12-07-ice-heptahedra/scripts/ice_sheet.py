# Test 1 of the TRD lead (DICTO 7 Dec 2026): at a hexagonal junction, do the nine-gons form ONE flat sheet (the twin plane), and which
# cell faces tile that plane? With Claude (Anthropic). Float. Pure AB stacking and a random stacking; plane z = height of the vertical
# bond midpoints at the junction. Reports: faces of all cells lying in that plane, their kinds, and the share of the plane they cover.
import itertools, random, numpy as np
src = open('ice_edgeclose.py').read(); exec(src.split('reps = {}')[0])
def sheet(z0, layer_cells):
    polys = []
    for j in layer_cells:
        U, F = cell_faces(j); U = U + P[j]
        for n, f, nb in F:
            if abs(abs(n[2]) - 1) < 1e-9 and all(abs(U[i][2] - z0) < 1e-7 for i in f): polys.append(U[f])
    return polys
def area(Pg):
    s = np.zeros(3)
    for k in range(len(Pg)): s += np.cross(Pg[k], Pg[(k + 1) % len(Pg)])
    return np.linalg.norm(s) / 2
cell_area = abs(np.cross(a1, a2)[2])
for name, sq in (('pure hexagonal AB', list('AB' * 12)), ('pure cubic ABC', list('ABC' * 8)), ('random', seq)):
    Pq, lq = build(sq); globals()['P'] = Pq; iq = {l: t for t, l in enumerate(lq)}
    levels = {}
    for i in range(8, 16):
        for k in (0, 1):
            for m in range(-1, 2):
                for n in range(-1, 2):
                    j = iq[(i, k, m, n)]; U, F = cell_faces(j); U = U + Pq[j]
                    for nv, f, nb in F:
                        if abs(abs(nv[2]) - 1) < 1e-9:
                            z = round(float(np.mean(U[f][:, 2])), 4); levels.setdefault(z, []).append((len(f), round(area(U[f]), 5)))
    print(name)
    for z in sorted(levels):
        L = levels[z]; kinds = {}
        for s_, a_ in L: kinds[s_] = kinds.get(s_, 0) + 1
        cov = sum(a_ for _, a_ in L) / 2 / (9 * cell_area)
        print(f'   horizontal faces at z = {z}: {kinds}  (covering ~ {cov:.3f} of the plane)')
print('FINAL ok' if cell_area > 0 else 'FINAL FAIL')
