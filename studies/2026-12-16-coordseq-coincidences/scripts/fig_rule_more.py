"""Rule paper (DICTO 19 Dec 2026, "some more figs needed"): four more figures, each with the facts it shows checked first.
  FIG-rule-layers.png   Section 1: three stackings (3C, 2H, 4H) in the (11-20) section, true proportions: bilayers, vertical and
                        slanted bonds, the Hägg sign of each slanted crossing and the c/h letter of each bilayer.
                        Check: a bilayer is h exactly when the signs on its two sides differ (an h turns the sign, a c keeps it).
  FIG-rule-hexagons.png Lemma 2: the point sets S(4,0), S(3,1), S(2,2) (same s = 4, Hägg sums 4, 2, 0).
                        Check: the Minkowski sum pT + q(-T) equals the triples description and has T(p+q+1) + pq points.
  FIG-rule-walks.png    Theorem 2: running Hägg sums w_k up and v_k down from the hexagonal atom of 4H and the middle cubic atom
                        of 8H: different signs, the same sizes |w_k|, |v_k|.
                        Check: equal sizes for k <= 24, and equal counts to n = 40 from the rule (published_check.fast) and from
                        the breadth-first program (a403005_coordseq).
  FIG-rule-cells.png    Theorem 3: the cell of a lower atom of cubic diamond (16 faces) and of lonsdaleite (11 faces), faces
                        coloured by the kind of neighbour.
                        Check: the faces found by a Voronoi computation on the ideal geometry are exactly the neighbours of the
                        rule (kinds and numbers 6 + 1 + 3 + 3 + 3 = 16 and 6 + 1 + 3 + 1 = 11).
FINAL ok only if every check passes. With Claude (Anthropic). Usage: fig_rule_more.py OUTDIR LOGO"""
import sys, os, itertools
import numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
OUT, LOGO = sys.argv[1], sys.argv[2]
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
ga = {'__name__': 'lib'}; exec(open(os.path.join(H, 'a403005_coordseq.py')).read(), ga); cs = ga['coordseq']
GOLD, BLUE, GREY, RED, GREEN = '#b08d3c', '#3f6f9f', '#9a9a9a', '#b5443a', '#4f8a4f'
ok = {}
def logo(fig):
    lg = plt.imread(LOGO); ia = fig.add_axes([0.93, 0.01, 0.06, 0.09]); ia.imshow(lg); ia.axis('off')
def sgn(L, k):
    P = len(L); return 1 if (L[(k + 1) % P] - L[k % P]) % 3 == 1 else -1
def letter(L, k):
    P = len(L); return 'h' if L[(k - 1) % P] == L[(k + 1) % P] else 'c'

# ---------- Figure: layers ----------
stacks = [('3C (cubic diamond)', 'ABC'), ('2H (lonsdaleite)', 'AB'), ('4H', 'ABAC')]
okL = True
for _, st in stacks:
    L = ['ABC'.index(c) for c in st]
    for k in range(24):
        okL &= (letter(L, k) == 'h') == (sgn(L, k - 1) != sgn(L, k))
ok['layers: h exactly where the sign turns'] = okL
NB = 7                                    # bilayers drawn
dx, dz = np.sqrt(8) / 3, 1 / 3            # bond length 1: sideways step of a slanted bond, its rise
fig, axs = plt.subplots(1, 3, figsize=(13, 6.2), dpi=200)
fig.subplots_adjust(top=0.86)
for ax, (name, st) in zip(axs, stacks):
    L = ['ABC'.index(c) for c in st]
    W = 6 * dx                                                      # two periods of the section sideways
    XS, XL, XR = W + 0.6, -0.5, W + 1.55                          # columns: sign, layer, letter
    for k in range(NB):
        z0 = k * (1 + dz); x0 = L[k % len(L)] * dx
        for j in range(-1, 3):
            xk = x0 + 3 * j * dx
            if -0.05 <= xk <= W + 0.05:
                ax.plot([xk, xk], [z0, z0 + 1], color='#333', lw=2.2, zorder=1)
                ax.scatter([xk, xk], [z0, z0 + 1], s=46, c='#f4f1ea', edgecolors='#222', zorder=3)
            if k + 1 < NB:
                sg = sgn(L, k); xn = xk + sg * dx
                if -0.05 <= min(xk, xn) and max(xk, xn) <= W + 0.05:
                    ax.plot([xk, xn], [z0 + 1, z0 + 1 + dz], color=GOLD if sg == 1 else BLUE, lw=2.2, zorder=1)
        if k + 1 < NB:
            sg = sgn(L, k)
            ax.text(XS, z0 + 1 + dz / 2, '+' if sg == 1 else '−', fontsize=13, va='center', ha='center',
                    color=GOLD if sg == 1 else BLUE, fontweight='bold')
        ax.text(XL, z0 + 0.5, 'ABC'[L[k % len(L)]], fontsize=11, va='center', ha='center', color='#555')
        if 0 < k < NB - 1:
            ax.text(XR, z0 + 0.5, letter(L, k), fontsize=12, va='center', ha='center', fontstyle='italic')
    for x, t in [(XL, 'position'), (XS, 'sign'), (XR, 'letter')]:
        ax.text(x, NB * (1 + dz) + 0.15, t, fontsize=8, ha='center', color='#555')
    ax.set_title(f'{name}: {st}…', fontsize=11); ax.set_aspect('equal'); ax.axis('off')
    ax.set_xlim(XL - 0.4, XR + 0.4); ax.set_ylim(-0.5, NB * (1 + dz) + 0.6)
fig.suptitle('Stackings of diamond in layers: vertical bonds (black) inside a bilayer, slanted bonds between bilayers,\n'
             'each slanted crossing with its Hägg sign (+ gold, − blue); a bilayer is h where the sign turns, c where it is kept',
             fontsize=11)
logo(fig); fig.savefig(os.path.join(OUT, 'FIG-rule-layers.png'), bbox_inches='tight', facecolor='white'); plt.close(fig)

# ---------- Figure: hexagons ----------
T = [(1, 0), (0, 1), (-1, -1)]
add = lambda p, q: (p[0] + q[0], p[1] + q[1]); neg = lambda p: (-p[0], -p[1])
def mink(p, q):
    S = {(0, 0)}
    for _ in range(p): S = {add(a, t) for a in S for t in T}
    for _ in range(q): S = {add(a, neg(t)) for a in S for t in T}
    return S
def triples(p, q):
    out = set()
    for c1 in range(-q, p + 1):
        for c2 in range(-q, p + 1):
            c3 = p - q - c1 - c2
            if -q <= c3 <= p: out.add((c1 - c3, c2 - c3))            # c1 d1 + c2 d2 + c3 d3 with d3 = -d1 - d2
    return out
Tn = lambda r: r * (r + 1) // 2
cases = [(4, 0), (3, 1), (2, 2)]
okH = all(mink(p, q) == triples(p, q) and len(mink(p, q)) == Tn(p + q + 1) + p * q for p, q in cases)
ok['hexagons: Minkowski sum = triples, T(p+q+1) + pq points'] = okH
B = np.array([[1, 0], [-0.5, np.sqrt(3) / 2]])
xy = lambda p: np.array(p, float) @ B
fig, axs = plt.subplots(1, 3, figsize=(12, 4.6), dpi=200)
for ax, (p, q) in zip(axs, cases):
    S = mink(p, q); P = np.array([xy(a) for a in S])
    grid = np.array([xy((i, j)) for i in range(-7, 8) for j in range(-7, 8)])
    grid = grid[np.hypot(grid[:, 0], grid[:, 1]) < 4.9]
    ax.scatter(grid[:, 0], grid[:, 1], s=6, c='#d0d0d0', zorder=1)
    from scipy.spatial import ConvexHull
    hull = ConvexHull(P); V = P[hull.vertices]; V = np.vstack([V, V[:1]])
    ax.fill(V[:, 0], V[:, 1], color=GOLD, alpha=0.13, zorder=0); ax.plot(V[:, 0], V[:, 1], color=GOLD, lw=1.4, zorder=2)
    ax.scatter(P[:, 0], P[:, 1], s=60, c=GOLD, edgecolors='k', zorder=3)
    ax.scatter([0], [0], s=40, marker='x', c='k', zorder=4)
    sig = p - q
    ax.set_title(f'{"+" * p}{"−" * q}:  S({p}, {q}),  s = 4, Hägg sum {sig}\n'
                 f'T₅ + {p}·{q} = 15 + {p * q} = {len(S)} atoms', fontsize=10)
    ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-4.8, 4.8); ax.set_ylim(-4.4, 4.4)
fig.suptitle('Lemma 2: four slanted crossings, the signs in any order; the reachable atoms of the layer form a hexagon\n'
             'with sides p, q, p, q, p, q (p signs +, q signs −). The fewer the signs agree, the more atoms', fontsize=11)
logo(fig); fig.savefig(os.path.join(OUT, 'FIG-rule-hexagons.png'), bbox_inches='tight', facecolor='white'); plt.close(fig)

# ---------- Figure: walks ----------
def walks(st, k0, K):
    L = ['ABC'.index(c) for c in st]
    up = list(itertools.accumulate(sgn(L, k0 + i) for i in range(K)))               # crossings above the lower atom of k0
    dn = list(itertools.accumulate(-sgn(L, k0 - 1 - i) for i in range(K)))          # going down: opposite triangle
    return [0] + up, [0] + dn
A = ('4H', 'ABAC', 1, 'hexagonal atom (bilayer B, an h)')
Bq = ('8H', 'ABACBABC', 3, 'middle cubic atom (bilayer C of c c c)')
K = 24
wa, va = walks(A[1], A[2], K); wb, vb = walks(Bq[1], Bq[2], K)
okW = [abs(x) for x in wa] == [abs(x) for x in wb] and [abs(x) for x in va] == [abs(x) for x in vb] and wa != wb
fa, fb = fast(A[1], A[2], 0, 40), fast(Bq[1], Bq[2], 0, 40)
okW2 = fa == fb == cs(A[1], A[2], 0, 40) == cs(Bq[1], Bq[2], 0, 40)
ok['walks: equal sizes |w|, |v| to k = 24, different signs'] = okW
ok['walks: equal counts to n = 40 (rule and breadth-first)'] = okW2
KK = 12
fig, axs = plt.subplots(1, 2, figsize=(12, 5.0), dpi=200, sharey=True)
for ax, (lab, ww) in zip(axs, [('up from the atom: running sum w_k', (wa, wb)), ('down from the atom: running sum v_k', (va, vb))]):
    k = np.arange(KK + 1)
    ax.axhline(0, color='#bbb', lw=0.8)
    ax.plot(k, np.abs(ww[0][:KK + 1]), color='#ccc', lw=7, solid_capstyle='round', label='the size |w_k| (both)', zorder=1)
    ax.plot(k, ww[0][:KK + 1], 'o-', color=GOLD, lw=2, label=f'{A[0]} {A[1]}, {A[3]}', zorder=3)
    ax.plot(k, ww[1][:KK + 1], 's--', color=BLUE, lw=2, label=f'{Bq[0]} {Bq[1]}, {Bq[3]}', zorder=2)
    ax.set_title(lab, fontsize=10); ax.set_xlabel('k, the number of slanted crossings'); ax.set_xticks(k)
    ax.grid(alpha=0.25)
axs[0].set_ylabel('running Hägg sum'); axs[0].set_yticks([-2, -1, 0, 1, 2]); fig.legend(*axs[0].get_legend_handles_labels(), fontsize=9, loc='lower center', ncol=3, frameon=False)
fig.subplots_adjust(top=0.78, bottom=0.2)
fig.suptitle('Theorem 2: the two atoms have different signs, but where one walk goes down the other goes up, between the same\n'
             'returns to zero; the sizes agree at every k, and so do the counts at every distance (n ≤ 40 checked, all n by the theorem)',
             fontsize=11, y=0.98)
logo(fig); fig.savefig(os.path.join(OUT, 'FIG-rule-walks.png'), bbox_inches='tight', facecolor='white'); plt.close(fig)

# ---------- Figure: cells ----------
from scipy.spatial import Voronoi, ConvexHull
a = np.sqrt(8 / 3)                                  # in-plane lattice constant for bond length 1
e1, e2 = np.array([a, 0, 0]), np.array([a / 2, a * np.sqrt(3) / 2, 0])
off = [np.zeros(3), (e1 + e2) / 3, 2 * (e1 + e2) / 3]   # positions A, B, C
def atoms(st, nb=7, r=4):
    L = ['ABC'.index(c) for c in st]; pts, info = [], []
    for k in range(-nb, nb + 1):
        z = k * 4 / 3
        for i in range(-r, r + 1):
            for j in range(-r, r + 1):
                base = i * e1 + j * e2 + off[L[k % len(L)]]
                pts.append(base + [0, 0, z]); info.append((k, 0, i, j))
                pts.append(base + [0, 0, z + 1]); info.append((k, 1, i, j))
    return np.array(pts), info
def kind(st, ci, cj):
    """the rule's kind of neighbour for two atoms, (k, side) as in Theorem 3; the centre is a lower atom of bilayer 0"""
    L = ['ABC'.index(c) for c in st]
    (k1, u1), (k2, u2) = ci, cj
    if (k1, u1) == (k2, u2): return 'same layer'
    if k1 == k2: return 'vertical bond'
    if abs((2 * k1 + u1) - (2 * k2 + u2)) == 1: return 'slanted bond'
    if abs(k1 - k2) == 1 and u1 == u2: return 'c-contact'
    if abs(k1 - k2) == 2 and u1 != u2: return 'h-contact'
    return 'other'
COL = {'same layer': GREY, 'vertical bond': RED, 'slanted bond': GOLD, 'c-contact': BLUE, 'h-contact': GREEN, 'other': 'k'}
okC = True; cellres = []
for name, st, expect in [('cubic diamond (3C), lower atom', 'ABC', {'same layer': 6, 'vertical bond': 1, 'slanted bond': 3, 'c-contact': 6}),
                         ('lonsdaleite (2H), lower atom', 'AB', {'same layer': 6, 'vertical bond': 1, 'slanted bond': 3, 'h-contact': 1})]:
    P, info = atoms(st)
    c = [n for n, (k, u, i, j) in enumerate(info) if (k, u, i, j) == (0, 0, 0, 0)][0]
    vor = Voronoi(P)
    faces = []
    for (p1, p2), rv in zip(vor.ridge_points, vor.ridge_vertices):
        if c in (p1, p2):
            o = p2 if p1 == c else p1
            if -1 in rv: okC = False; continue
            V = vor.vertices[rv]
            area = 0.5 * np.linalg.norm(sum(np.cross(V[i] - V[0], V[i + 1] - V[0]) for i in range(1, len(V) - 1)))
            if area < 1e-9: continue
            faces.append((kind(st, info[c][:2], info[o][:2]), V, P[o] - P[c]))
    got = {}
    for kd, _, _ in faces: got[kd] = got.get(kd, 0) + 1
    okC &= got == expect
    print(name, 'faces', len(faces), got)
    cellres.append((name, faces, got))
ok['cells: Voronoi faces = the rule (16 and 11, by kind)'] = okC
fig = plt.figure(figsize=(11, 10), dpi=200)
for n, (name, faces, got) in enumerate(cellres):
    for m, (el, az) in enumerate([(18, -60), (-18, 120)]):
        ax = fig.add_subplot(2, 2, 2 * n + m + 1, projection='3d')
        light = np.array([0.4, -0.5, 0.75]); light /= np.linalg.norm(light)
        for kd, V, nrm in faces:
            # order the face corners round their centre
            cen = V.mean(0); u = V[0] - cen; u /= np.linalg.norm(u); w = np.cross(nrm / np.linalg.norm(nrm), u)
            ang = np.arctan2((V - cen) @ w, (V - cen) @ u); V = V[np.argsort(ang)]
            sh = 0.55 + 0.45 * max(0, (nrm / np.linalg.norm(nrm)) @ light)
            rgb = np.array(matplotlib.colors.to_rgb(COL[kd])) * sh
            ax.add_collection3d(Poly3DCollection([V], facecolors=[np.clip(rgb, 0, 1)], edgecolors='#111', linewidths=0.6))
        allV = np.vstack([f[1] for f in faces]); R = np.abs(allV).max() * 0.82
        ax.set_xlim(-R, R); ax.set_ylim(-R, R); ax.set_zlim(-R, R); ax.set_box_aspect((1, 1, 1), zoom=1.25)
        ax.view_init(el, az); ax.axis('off')
        order = ['same layer', 'vertical bond', 'slanted bond', 'c-contact', 'h-contact']
        if m == 0:
            ax.set_title(f'{name}: {sum(got.values())} faces\n' + ' + '.join(f'{got[k]} {k}' for k in order if k in got), fontsize=10, loc='left')
        else:
            ax.set_title('the other side', fontsize=10, loc='left')
from matplotlib.patches import Patch
fig.legend(handles=[Patch(color=COL[k], label=k) for k in ['same layer', 'vertical bond', 'slanted bond', 'c-contact', 'h-contact']],
           loc='lower center', ncol=5, fontsize=9, frameon=False)
fig.suptitle('Theorem 3: the cell of an atom, coloured by the kind of neighbour it touches. A c above or below adds three\n'
             'c-contacts on that side; an h adds one h-contact straight above or below. Diamond 16 faces, lonsdaleite 11', fontsize=11)
logo(fig); fig.savefig(os.path.join(OUT, 'FIG-rule-cells.png'), bbox_inches='tight', facecolor='white'); plt.close(fig)

for k, v in ok.items(): print(('ok   ' if v else 'FAIL ') + k)
print('FINAL ok' if all(ok.values()) else 'FINAL FAIL')
