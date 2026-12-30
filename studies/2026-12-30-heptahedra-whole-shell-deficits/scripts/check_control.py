# Control (30 Dec 2026): the shells of the 20 Dec pilot (build pieces only, no window pieces), recomputed with whole_deficits.py in mode
# "build", must reproduce the 20 Dec numbers ring by ring and in both readings: pieces, corners, spikes, pits, flat, convex, dimple,
# saddle, chi, components, non-manifold half-edges and the list of distinct deficit values (to 1e-9 degrees).
# Usage: python3 check_control.py OLD_RESULTS_DIR NMAX   (OLD_RESULTS_DIR = ../../2026-12-20-heptahedra-shell-deficits/results)
import json, sys
old_dir, nmax = sys.argv[1], int(sys.argv[2]); ok = True; out = {}
KEYS = ('corners', 'spikes', 'pits', 'flat', 'convex', 'concave', 'saddle', 'chi', 'nonmanifold_halfedges', 'unpaired_halfedges', 'open_cycles')
for nm in ('dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron'):
    old = json.load(open(f'{old_dir}/deficits_{nm}.json'))['rings']; res = []
    for n in range(nmax + 1):
        new = json.load(open(f'../results/ring_build_{nm}_{n}.json')); o = old[n]
        good = new['pieces'] == o['pieces']
        for rd in ('closed', 'open'):
            a, b = new[rd], o[rd]
            good &= all(a[k] == b[k] for k in KEYS) and len(a['components']) == len(b['components'])
            va = sorted(d['deg'] for d in a['distinct']); vb = sorted(d['deg'] for d in b['distinct'])
            good &= len(va) == len(vb) and all(abs(x - y) < 1e-9 for x, y in zip(va, vb))
            good &= [d['count'] for d in sorted(a['distinct'], key=lambda d: d['deg'])] == [d['count'] for d in sorted(b['distinct'], key=lambda d: d['deg'])]
        res.append({'n': n, 'pieces': new['pieces'], 'corners_closed': new['closed']['corners'], 'genus_closed': (2 - new['closed']['chi']) // 2,
                    'genus_open': (2 - new['open']['chi']) // 2, 'equals_20dec': good})
        ok &= good
    out[nm] = res; print(nm, [(r['n'], r['corners_closed'], r['genus_closed'], r['equals_20dec']) for r in res])
json.dump(out, open('../results/control_build_20dec.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
