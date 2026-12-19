# Check (20 Dec 2026): tunnels of the closed union = N n(n+1)(4n+5)/12 in every ring; opened reading = the same one shell later.
import json
T = json.load(open('../results/table.json')); ok = True
for nm, t in T.items():
    N = t['pieces'][0]
    for r in t['rings']:
        n = r['n']; gc = sum(r['closed']['genus']); go = sum(r['open']['genus'])
        ok &= gc * 12 == N * n * (n + 1) * (4 * n + 5) and go * 12 == N * (n - 1) * n * (4 * n + 1)
        ok &= len(r['closed']['kinds']) == 1 and r['closed']['kinds'] == ['outer'] and r['open']['kinds'] == ['outer']
    print(nm, [sum(r['closed']['genus']) for r in t['rings']], [sum(r['open']['genus']) for r in t['rings']])
print('tunnel formula holds in all rings, one outer surface, no cavities:', ok)
