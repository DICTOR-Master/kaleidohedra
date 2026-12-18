# The Focus v3 figures (DICTO 18 Dec, "1a": three figures). Fig 1 the six stackings of the exact check with Jagodzinski
# types; Fig 2 the law on exact totals (rock salt; cadmium iodide single vs two kinds); Fig 3 the map of section 5.
# Reads focus_fig2_data.json (fig_focus_data.py). Writes focus-stackings.png, focus-law.png, focus-map.png.
import json, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
from fractions import Fraction as Fr
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 9})
INK, MUTE, GOLD = '#222222', '#8a8a8a', '#b8962e'
RED, YEL = '#d62828', '#e0b000'          # tetrahedron red, octahedron yellow (app colours of those solids)
WMAP = {'AC': 'AB', 'ABC': 'ABC', 'ACBC': 'ABCB', 'ACABC': 'ABACB', 'ACBCAC': 'ABCBAB', 'ACBABC': 'ABCACB'}  # run-2 words to the paper's letters (mirror B <-> C)
PAPER = ['AB', 'ABC', 'ABCB', 'ABACB', 'ABCBAB', 'ABCACB']
NAME = {'AB': ' (2H)', 'ABC': ' (3C)', 'ABCB': ' (4H)', 'ABACB': '', 'ABCBAB': '', 'ABCACB': ' (6H)'}
def types(w):
    n = len(w); return ['h' if w[(k - 1) % n] == w[(k + 1) % n] else 'c' for k in range(n)]

# ---------- Figure 1 ----------
fig, ax = plt.subplots(figsize=(7.4, 3.3), dpi=220)
X0 = {'A': 0.0, 'B': 0.28, 'C': 0.56}
for j, w in enumerate(PAPER):
    t = types(w); n = len(w); cx = j * 1.42
    for r in range(6):
        k = r % n; faded = r >= n
        x = cx + X0[w[k]]; y = r * 0.42
        hexa = t[k] == 'h'
        ax.add_patch(plt.Circle((x, y), 0.15, facecolor=(INK if hexa else 'white'), edgecolor=INK, lw=1.1,
                                alpha=0.28 if faded else 1, zorder=3))
        ax.text(x, y, w[k], ha='center', va='center', fontsize=7, color=('white' if hexa else INK), alpha=0.35 if faded else 1, zorder=4)
        ax.text(cx + 0.86, y, t[k], ha='left', va='center', fontsize=7.5, color=MUTE if faded else INK, style='italic')
    for p, x in X0.items():
        ax.plot([cx + x, cx + x], [-0.3, 6 * 0.42 - 0.15], color='#dddddd', lw=0.6, zorder=1)
        ax.text(cx + x, -0.42, p, ha='center', va='top', fontsize=6.5, color=MUTE)
    ax.plot([cx - 0.2, cx + 1.02], [n * 0.42 - 0.21] * 2, color=MUTE, lw=0.6, ls=(0, (2, 2)))
    nh = t.count('h')
    ax.text(cx + 0.38, -0.78, f'{w}{NAME[w]}', ha='center', va='top', fontsize=8, fontweight='bold')
    ax.text(cx + 0.38, -1.12, f'h = {Fr(nh, n)}', ha='center', va='top', fontsize=8)
ax.add_patch(plt.Circle((0.1, 3.05), 0.11, facecolor='white', edgecolor=INK, lw=1)); ax.text(0.28, 3.05, 'cubic layer c (neighbours differ)', va='center', fontsize=7)
ax.add_patch(plt.Circle((4.2, 3.05), 0.11, facecolor=INK, edgecolor=INK, lw=1)); ax.text(4.38, 3.05, 'hexagonal layer h (neighbours alike)', va='center', fontsize=7)
ax.set_xlim(-0.35, 8.25); ax.set_ylim(-1.45, 3.3); ax.set_aspect('equal'); ax.axis('off')
fig.tight_layout(); fig.savefig('focus-stackings.png'); plt.close(fig)

# ---------- Figure 2 ----------
D = json.load(open('focus_fig2_data.json'))
def pick(name, role, lam):
    for r in D[name]:
        if r['role'] == role and r['lam'] == lam: return r
    raise SystemExit(f'missing {name} {role} {lam}')
fig, (a, b) = plt.subplots(1, 2, figsize=(7.4, 3.1), dpi=220)
for axx, (name, role, lam, col, lab, title) in zip((a, b), [
        ('rock salt', 'O', '-1/16', YEL, 'octahedral atom', '(a) Rock salt / nickel arsenide'),
        ('cadmium iodide', 'C', '-1/4', RED, 'tetrahedral hole (lower)', '(b) Cadmium chloride / iodide')]):
    r = pick(name, role, lam); T = {WMAP[k]: v for k, v in r['totals'].items()}
    a0 = T['ABC']['float']; b0 = T['AB']['float']
    axx.plot([0, 1], [a0, b0], color=INK, lw=1.1, zorder=1, label='straight line through 3C and 2H')
    for w in PAPER:
        h = float(Fr(T[w]['h'])); v = T[w]['float']
        off = abs(v - (a0 + h * (b0 - a0))) > 1e-9
        axx.plot(h, v, 'o', ms=6.5, mfc=('white' if off else col), mec=col, mew=1.6, zorder=3)
        OFF = {'ABACB': (7, -10), 'ABCACB': (-44, 4), 'ABC': (6, 4), 'AB': (-14, 7), 'ABCB': (6, -11), 'ABCBAB': (6, -11)}
        axx.annotate(f'{w}', (h, v), textcoords='offset points', xytext=OFF.get(w, (5, 6)), fontsize=7)
    axx.set_xlabel('hexagonality h'); axx.set_ylabel(f'{lab}: volume per layer')
    axx.set_title(title + ', λ = ' + lam.replace('-', '−'), fontsize=8.5, loc='left'); axx.set_xlim(-0.06, 1.1); axx.margins(y=0.12)
    axx.spines[['top', 'right']].set_visible(False); axx.grid(alpha=0.25, lw=0.5)
b.plot([], [], 'o', mfc='white', mec=RED, mew=1.6, label='off the single line (the two kinds of layer\ndiffer in hexagonality; on the two-kinds law)')
for axx in (a, b): axx.legend(fontsize=6.5, frameon=False, loc='best')
fig.tight_layout(); fig.savefig('focus-law.png'); plt.close(fig)

# ---------- Figure 3 ----------
ST = {'proved': dict(lw=1.8, ls='-', fc='white'), 'proved (exact)': dict(lw=0.9, ls='-', fc='white'),
      'classical': dict(lw=0.9, ls='-', fc='#eeeeee'), 'read; credited': dict(lw=1.0, ls=(0, (1, 1.5)), fc='white'),
      'to test / stage 0': dict(lw=1.0, ls=(0, (4, 2)), fc='white'), 'likeness only': dict(lw=0.0, ls='-', fc='white')}
fig, ax = plt.subplots(figsize=(7.4, 4.6), dpi=220)
def box(x, y, text, st, w=2.05, h=0.40, bold=False):
    s = ST[st]
    ax.add_patch(FancyBboxPatch((x - w / 2, y - h / 2), w, h, boxstyle='round,pad=0.02,rounding_size=0.06',
                                facecolor=s['fc'], edgecolor=INK, lw=s['lw'], ls=s['ls'], zorder=2))
    ax.text(x, y, text, ha='center', va='center', fontsize=6.6, zorder=3, fontweight='bold' if bold else 'normal',
            style='italic' if st == 'likeness only' else 'normal', color=MUTE if st == 'likeness only' else INK)
L = [('Rule of halves (#57)', 'proved'), ('Pyrochlore halves (#60)', 'proved'), ('Swap Rule (#61)', 'proved'),
     ('Swap Rule in crystals (#64)', 'proved'), ('Hexagonality Law (#66)', 'proved')]
R = [('White Queen 600-cell (#62, #63)', 'proved'), ('Cleo shells (#63)', 'proved'), ('Shadow-17 (#62)', 'proved'),
     ('Red Queen 120-cell (#65)', 'proved'), ('Five pyramids (#44, #65)', 'proved'), ('Six turnings', 'proved (exact)'),
     ('Radial cell projection', 'classical'), ('Boole Stott 1900', 'read; credited')]
B = [('Kyushindo Cores (#43)', 'to test / stage 0'), ('Gnomon ladders', 'to test / stage 0'), ('Scutoids', 'likeness only')]
cx, cy = 3.7, 2.45
ax.add_patch(FancyBboxPatch((cx - 1.15, cy - 0.62), 2.3, 1.24, boxstyle='round,pad=0.03,rounding_size=0.1', facecolor='#fbf6e8', edgecolor=GOLD, lw=2, zorder=2))
ax.text(cx, cy + 0.33, 'The focus', ha='center', va='center', fontsize=9, fontweight='bold', zorder=3)
ax.text(cx, cy - 0.12, 'space shared into pieces from the\ntetrahedron and the octahedron,\nchanging by swaps', ha='center', va='center', fontsize=6.6, zorder=3)
box(cx, cy + 1.25, 'Atoms: the octet pair', 'classical', w=2.3)
ax.plot([cx, cx], [cy + 0.62, cy + 1.02], color=MUTE, lw=0.8, zorder=1)
ax.text(0.95, 4.35, 'Stackings', ha='center', fontsize=8.5, fontweight='bold')
ax.text(6.45, 4.62, 'Four-dimensional solids', ha='center', fontsize=8.5, fontweight='bold')
for i, (t, s) in enumerate(L):
    y = 3.85 - i * 0.62; box(0.95, y, t, s, bold=(i == 4)); ax.plot([2.0, cx - 1.15], [y, cy], color=MUTE, lw=0.6, zorder=1)
for i, (t, s) in enumerate(R):
    y = 4.2 - i * 0.5; box(6.45, y, t, s); ax.plot([5.4, cx + 1.15], [y, cy], color=MUTE, lw=0.6, zorder=1)
for i, (t, s) in enumerate(B):
    x = 1.75 + i * 1.45; box(x, 0.3, t, s, w=1.35); ax.plot([x, cx], [0.53, cy - 0.62], color=MUTE, lw=0.6, ls=(0, (2, 2)), zorder=1)
ky = -0.45
for i, (k, s) in enumerate(ST.items()):
    x = 0.15 + i * 1.22
    ax.add_patch(FancyBboxPatch((x, ky - 0.11), 0.32, 0.22, boxstyle='round,pad=0.01,rounding_size=0.04', facecolor=s['fc'],
                                edgecolor=INK, lw=s['lw'], ls=s['ls']))
    ax.text(x + 0.4, ky, k, va='center', fontsize=6.3)
    if k == 'likeness only': ax.text(x + 0.16, ky, 'name', ha='center', va='center', fontsize=5.5, style='italic', color=MUTE)
ax.set_xlim(-0.2, 7.6); ax.set_ylim(-0.7, 4.85); ax.axis('off')
fig.tight_layout(); fig.savefig('focus-map.png'); plt.close(fig)
print('ok')
