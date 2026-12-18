"""Rule paper, item (4) (DICTO 18 Dec 2026, "bullet proof"): the worked example, checked and drawn. Lonsdaleite against cubic diamond,
upper atom (layer t0 = 1), n = 3 and 4. Checks (exact): 2T has 6 points and T + (-T) has 7 (T the small triangle d1, d2, d3 with
d1 + d2 + d3 = 0, in lattice coordinates); the layer at d = 3 above lies beyond two slanted crossings (+ + in diamond, + - in
lonsdaleite), the layer at d = 3 below beyond one; S(3) = 24 + 1 + 0 = 25 and S(4) = 42 + 1 + 1 = 44 against 24 and 42, from the
Hägg sum rule (published_check.fast) and from the A403005 program. Draws FIG-rule-worked.png: the two point sets in the layer, the
moves as arrows. FINAL ok only if every check passes. With Claude (Anthropic). Usage: fig_rule_worked.py OUT LOGO"""
import sys, os
OUT, LOGO = sys.argv[1], sys.argv[2]
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
ga = {'__name__': 'lib'}; exec(open(os.path.join(H, 'a403005_coordseq.py')).read(), ga); cs = ga['coordseq']
T = [(1, 0), (0, 1), (-1, -1)]                                   # d1, d2, d3 in the basis d1, d2 (sum 0)
add = lambda p, q: (p[0] + q[0], p[1] + q[1]); neg = lambda p: (-p[0], -p[1])
twoT = {add(a, b) for a in T for b in T}; hexa = {add(a, neg(b)) for a in T for b in T}
ok1 = len(twoT) == 6 and len(hexa) == 7
dia, lon = fast('ABC', 0, 1, 6), fast('AB', 0, 1, 6)
ok2 = dia[3] == 24 and lon[3] == 25 and dia[4] == 42 and lon[4] == 44 and cs('AB', 0, 1, 6) == lon and cs('ABC', 0, 1, 6) == dia
# crossings from layer 1: slanted between 2k+1 and 2k+2; up to layer 4: k = 0, 1; down to layer -2: k = -1
up3 = [k for k in range(-5, 5) if 1 <= 2 * k + 1 and 2 * k + 2 <= 4]; dn3 = [k for k in range(-5, 5) if -2 <= 2 * k + 1 and 2 * k + 2 <= 1]
ok3 = len(up3) == 2 and len(dn3) == 1
print(f'2T: {len(twoT)} points, T + (-T): {len(hexa)}: {ok1}; S(3), S(4): diamond {dia[3]}, {dia[4]}, lonsdaleite {lon[3]}, {lon[4]} (rule = program): {ok2}; crossings to d = 3: up {len(up3)}, down {len(dn3)}: {ok3}')
import numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
B = np.array([[1, 0], [-0.5, np.sqrt(3) / 2]])                  # d1, d2 as vectors at 120 degrees
xy = lambda p: np.array(p) @ B
fig, axs = plt.subplots(1, 2, figsize=(9, 4.6), dpi=200)
for ax, pts, moves, title, col in [(axs[0], twoT, [(T, T)], 'cubic diamond: + +, the triangle 2T, 6 atoms', '#9c8a5a'),
                                    (axs[1], hexa, [(T, [neg(t) for t in T])], 'lonsdaleite: + −, the hexagon T + (−T), 7 atoms', '#4f6f8f')]:
    grid = [xy((i, j)) for i in range(-3, 4) for j in range(-3, 4)]
    G = np.array([p for p in grid if np.hypot(*p) < 2.7]); ax.scatter(G[:, 0], G[:, 1], s=10, c='#cccccc', zorder=1)
    for a in moves[0][0]:
        A = xy(a); ax.annotate('', A, (0, 0), arrowprops=dict(arrowstyle='->', color='#777', lw=1.2))
    P = np.array([xy(p) for p in pts]); ax.scatter(P[:, 0], P[:, 1], s=90, c=col, edgecolors='k', zorder=3)
    ax.scatter([0], [0], s=40, marker='x', c='k', zorder=4)
    ax.set_title(title, fontsize=10); ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-2.6, 2.6); ax.set_ylim(-2.4, 2.4)
fig.suptitle('The layer three steps above an atom, reached across two slanted crossings', fontsize=11, fontweight='bold')
lg = plt.imread(LOGO); ia = fig.add_axes([0.92, 0.02, 0.06, 0.1]); ia.imshow(lg); ia.axis('off')
fig.savefig(OUT, bbox_inches='tight', facecolor='white')
print('FINAL ok' if ok1 and ok2 and ok3 else 'FINAL FAIL')
