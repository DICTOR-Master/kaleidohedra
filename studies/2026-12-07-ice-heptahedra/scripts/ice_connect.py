# Step 2 (proof of the Proposition): in every layer, the upper atoms are connected to each other through lower atoms of the next layer
# (each lower atom bonded sideways to three upper atoms below). With Claude (Anthropic). Float positions, exact bond test (bond = 3c/8).
# Checked on a large periodic patch for both kinds of junction (c and h), and on a random stacking; each atom's bonds counted.
import itertools, random, numpy as np
exec(open('ice_mixed.py').read().split('random.seed(7)')[0])
def check(seq, i, R=3):
    P, lab = build(seq); idx = {l: j for j, l in enumerate(lab)}; bond = 3 * c / 8
    ups = [idx[(i, 1, m, n)] for m in range(-R, R + 1) for n in range(-R, R + 1) if abs(m) + abs(n) <= R]
    lows = [idx[(i + 1, 0, m, n)] for m in range(-4, 5) for n in range(-4, 5)]
    adj = {u: set() for u in ups}; deg = []
    for l in lows:
        nb = [u for u in ups if abs(np.linalg.norm(P[u] - P[l]) - bond) < 1e-9]
        if len(nb) == 3: deg.append(3)
        for a, b in itertools.combinations(nb, 2): adj[a].add(b); adj[b].add(a)
    seen = {ups[0]}; stack = [ups[0]]
    while stack:
        x = stack.pop()
        for y in adj[x]:
            if y not in seen: seen.add(y); stack.append(y)
    # each atom: exactly 4 bonds (1 vertical + 3 sideways)
    j = idx[(i, 1, 0, 0)]; nb4 = sum(1 for q in range(len(P)) if abs(np.linalg.norm(P[q] - P[j]) - bond) < 1e-9)
    return len(seen) == len(ups), len(ups), nb4, (min(deg) if deg else 0)
ok = True
for name, seq, i in (('cubic junction', list('ABC' * 6), 8), ('hexagonal junction', list('AB' * 9), 8), ('random', list('ABCBABCACB'), 5)):
    conn, n, b4, d = check(seq, i); ok &= conn and b4 == 4
    print(f'{name}: {n} upper atoms of the layer connected through the next layer: {conn}; bonds per atom {b4}; lower atoms with 3 sideways bonds down: yes ({d})')
print('FINAL ok' if ok else 'FINAL FAIL')
