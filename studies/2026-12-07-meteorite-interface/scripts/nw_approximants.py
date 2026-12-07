# Network-Frustruus approximants (DICTO 7 Dec 2026): near-coincidence supercells of the meteorite taenite (111) | kamacite (110) interface
# in the Nishiyama-Wassermann orientation. With Claude (Anthropic). Float.
# 1. In-plane nets: fcc (111) hexagonal net (a_f/sqrt2 = 2.5385 A); bcc (110) centred rectangle (a_b by a_b*sqrt2, a_b = 2.866 A), with
#    fcc [1-10] || bcc [001] (both along x). Find pairs of net vectors vf ~ vb (relative misfit < eps), then the smallest-area supercell
#    spanned by two non-parallel matched pairs, for eps = 2%, 1%, 0.5%.
# 2. For each best supercell: strain the bcc so the supercell matches exactly (periodic interface), and count distinct interface cells
#    with the nw_interface.py classifier: it must be FINITE (at most the number of fcc atoms in the supercell).
import itertools, numpy as np
af, ab = 3.59, 2.866
F = np.array([[af / 2 ** .5, 0], [af / 2 ** .5 / 2, af / 2 ** .5 * 3 ** .5 / 2]]).T          # columns: fcc net basis
B = np.array([[ab / 2, ab * 2 ** .5 / 2], [ab / 2, -ab * 2 ** .5 / 2]]).T                  # columns: bcc (110) primitive basis
def vecs(L, rmax):
    out = []
    for m, n in itertools.product(range(-40, 41), repeat=2):
        v = L @ np.array([m, n])
        if 0 < np.linalg.norm(v) < rmax: out.append(((m, n), v))
    return out
VF, VB = vecs(F, 60), vecs(B, 60)
best = {}
for eps in (0.02, 0.01, 0.005):
    matched = []
    for (cf, vf) in VF:
        for (cb, vb) in VB:
            if np.linalg.norm(vf - vb) / np.linalg.norm(vf) < eps: matched.append((cf, cb, vf, vb))
    cand = None
    for (p, q) in itertools.combinations(matched, 2):
        area = abs(p[2][0] * q[2][1] - p[2][1] * q[2][0])
        if area < 1e-6: continue
        strain = max(np.linalg.norm(p[2] - p[3]) / np.linalg.norm(p[2]), np.linalg.norm(q[2] - q[3]) / np.linalg.norm(q[2]))
        if cand is None or area < cand[0] - 1e-9: cand = (area, strain, p, q)
    best[eps] = cand
    if cand:
        area, strain, p, q = cand; nf = area / abs(np.linalg.det(F)); nb = area / abs(np.linalg.det(B))
        print(f'misfit < {eps:.1%}: smallest supercell area {area:.2f} A^2 = {nf:.1f} fcc + {nb:.1f} bcc interface atoms; worst strain {strain:.3%}; '
              f'fcc vectors {p[0]}, {q[0]}  bcc vectors {p[1]}, {q[1]}', flush=True)
    else: print(f'misfit < {eps:.1%}: no supercell within 60 A', flush=True)
ok = all(best[e] is not None for e in (0.02, 0.01))
print('FINAL ok' if ok else 'FINAL FAIL (no supercell found at 2% or 1%)')
