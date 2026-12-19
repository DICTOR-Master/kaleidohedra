# Control for the shell-deficit run (20 Dec 2026): every ring, both readings: Descartes error < 1e-12, no unpaired half-edges, no open cycles.
import json, sys, math
ok = True
for nm in ('dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron'):
    R = json.load(open(f'../results/deficits_{nm}.json'))
    ok &= abs(R['core_sum_sr'] - 4 * math.pi) < 1e-12 and len(R['rings']) == int(sys.argv[1]) + 1
    for r in R['rings']:
        for m in ('closed', 'open'):
            s = r[m]; ok &= s['descartes_err'] < 1e-12 and s['unpaired_halfedges'] == 0 and s['open_cycles'] == 0
print('FINAL ok' if ok else 'FINAL FAIL')
