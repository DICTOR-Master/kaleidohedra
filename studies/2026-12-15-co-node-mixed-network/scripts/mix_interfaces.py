# Border between a dodecahedron region and an RD region (DICTO 15 Dec, mixing patterns). Whites R where n.w <= t, P where
# n.w > t (n = (1,0,0), (1,1,0), (1,1,1); every offset t): the black cells near the border, layer by layer (by n.b), with their
# number of roof caps; mixed cells per unit area of border. Exact integers. With Claude (Anthropic).
import itertools, numpy as np
from collections import Counter, defaultdict
R = 8
for n in [(1, 0, 0), (1, 1, 0), (1, 1, 1)]:
    nn = np.array(n); area = np.linalg.norm(nn)
    best = None
    for t in range(0, 4):
        layers = defaultdict(Counter); mixed = 0; tot_layer = Counter()
        for b in itertools.product(range(-R, R + 1), repeat=3):
            if sum(b) % 2: continue
            roofs = sum(1 for a in range(3) for d in (1, -1) if np.dot(nn, [b[k] + d * (k == a) for k in range(3)]) <= t)
            h = int(np.dot(nn, b)); layers[h][roofs] += 1; tot_layer[h] += 1
        rows = [(h, dict(sorted(layers[h].items()))) for h in sorted(layers) if any(k not in (0, 6) for k in layers[h])]
        # mixed cells per unit border area: count in the central column |b_perp| bounded -> use density per layer
        dens = sum(sum(v for k, v in layers[h].items() if k not in (0, 6)) / tot_layer[h] for h, _ in rows)
        # black cells per unit area per layer: black density 1/2 per unit volume, layer spacing 1/|n| along n
        per_area = dens * 0.5 / area
        print(f'n={n} t={t}: mixed layers {len(rows)}: ' + '; '.join(f'layer {h}: {dict((k, round(v / tot_layer[h], 3)) for k, v in c.items())}' for h, c in rows) + f'  | mixed cells per unit area {per_area:.4f}')
