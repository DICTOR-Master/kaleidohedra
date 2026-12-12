# Cap-by-cap tie positions for the 13-cap rim node (DICTO 12 Dec: "I need caps and their radial contact patterns first on a
# clockdial, how many are the same ... I will then punch holes diagonally through the cap to join them"). Format of his turned
# node sheet (the Rhombiverse project/scripts/turned_node_network.py): each cap read from OUTSIDE, hour-hand times (1 minute =
# 0.5 deg). 12 o'clock on every cap: toward the red cap (cap 6); on cap 6 itself: toward cap 9 (the hexagon blue socket).
# A tie point on cap a toward cap b = the direction of b's centre seen in a's plane. Caps with the same pattern up to turning
# the cap are grouped (a mirror pattern is listed separately: a cap cannot be flipped). With Claude (Anthropic).
import itertools, sys, numpy as np, networkx as nx, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
src = open(__file__.replace('rim13_clock.py', 'render_rim13.py')).read()
g = {'__file__': __file__.replace('rim13_clock.py', 'render_rim13.py')}
exec(src[:src.index("COL = {")], g)
two, caps, num, order, ring, red, G, best, role = g['two'], g['caps'], g['num'], g['order'], g['ring'], g['red'], g['G'], g['best'], g['role']
U = {num[i]: two[i] for i in caps}; U[num['red']] = red
ROLE = {num[i]: role[i] for i in caps}; ROLE[num['red']] = 'socket red'
ties = sorted({tuple(sorted((num[a], num[b]))) for a, b in G.subgraph(best).edges()} | {tuple(sorted((num['red'], num[i]))) for i in ring})
nb = {c: [] for c in U}
for a, b in ties: nb[a].append(b); nb[b].append(a)
def clock_angle(c, target_dir, ref):
    p = U[c]; up = ref - ref @ p * p; up /= np.linalg.norm(up); right = np.cross(up, p)   # viewed from outside: clockwise
    d = target_dir - target_dir @ p * p
    return np.degrees(np.arctan2(d @ right, d @ up)) % 360
def hm(a):
    m = round(a * 2); h, mm = divmod(m, 60); h %= 12; return f'{h or 12}:{mm:02d}'
rows = {}
for c in sorted(U):
    ref = U[num['red']] if c != num['red'] else U[9]
    rows[c] = sorted((clock_angle(c, U[o], ref), o) for o in nb[c])
def pattern(c):
    a = [x for x, _ in rows[c]]; n = len(a)
    gaps = [round((a[(i + 1) % n] - a[i]) % 360, 1) for i in range(n)]
    rots = [tuple(gaps[i:] + gaps[:i]) for i in range(n)]
    return min(rots)
groups = {}
for c in U: groups.setdefault(pattern(c), []).append(c)
for c in sorted(U):
    print(f'cap {c:2d} ({ROLE[c]}): ' + ', '.join(f'{hm(a)} to cap {o}' for a, o in rows[c]))
print()
for k, (pat, cs) in enumerate(sorted(groups.items(), key=lambda t: (-len(t[1]), t[0])), 1):
    print(f'pattern {chr(64 + k)}: caps {sorted(cs)}; {len(pat)} holes, gaps between neighbouring holes {list(pat)} deg')
# the dials: one per cap, grouped by pattern
pats = sorted(groups.items(), key=lambda t: (-len(t[1]), t[0])); label = {}
for k, (pat, cs) in enumerate(pats, 1):
    for c in cs: label[c] = chr(64 + k)
fig, axs = plt.subplots(3, 5, figsize=(17, 11)); axs = axs.ravel()
COLR = {'rosette': '#d9d0bd', 'filler': '#f1ead9', 'socket blue (pentagon)': '#2b5fa8', 'socket blue (hexagon)': '#163f7a', 'socket red': '#c8322b'}
for ax, c in zip(axs, sorted(U, key=lambda c: (label[c], c))):
    ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-1.5, 1.5); ax.set_ylim(-1.5, 1.6)
    ax.add_patch(plt.Circle((0, 0), 1, fc=COLR[ROLE[c]], ec='#333333', lw=1.5, alpha=0.6))
    for hh in range(12):
        t = np.radians(90 - 30 * hh); ax.plot([0.88 * np.cos(t), np.cos(t)], [0.88 * np.sin(t), np.sin(t)], color='#666666', lw=1)
    ax.text(0, 1.08, '12', ha='center', fontsize=8, color='#666666')
    for a, o in rows[c]:
        t = np.radians(90 - a)
        ax.scatter([0.94 * np.cos(t)], [0.94 * np.sin(t)], s=60, c='black', zorder=5)
        ax.text(1.27 * np.cos(t), 1.27 * np.sin(t), f'{hm(a)}\n→{o}', ha='center', va='center', fontsize=8)
    ax.text(0, 0, f'cap {c}', ha='center', va='center', fontsize=12, weight='bold')
    ax.text(0, -0.3, f'pattern {label[c]}', ha='center', va='center', fontsize=9)
    ax.set_title(ROLE[c], fontsize=9)
for ax in axs[len(U):]: ax.axis('off')
lines = [f'pattern {chr(64 + k)}: caps {", ".join(map(str, sorted(cs)))}' for k, (pat, cs) in enumerate(pats, 1)]
axs[-1].text(0, 0.9, 'How many are the same\n(same holes up to turning the cap):\n\n' + '\n'.join(lines), fontsize=10, va='top', transform=axs[-1].transAxes)
fig.suptitle('13-cap rim node: tie holes on each cap, read from OUTSIDE (hour-hand times; 12 o\'clock toward the red cap 6; on cap 6 toward cap 9)', fontsize=13)
fig.text(0.5, 0.01, 'Black dot = punch a hole there; "→7" = tie to cap 7. 1 minute = 0.5°. Struts screw into the sockets: red into cap 6, blues into 7, 8, 9. With Claude (Anthropic). DICTO',
         ha='center', fontsize=9, color='#555555')
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight'); print('saved')
