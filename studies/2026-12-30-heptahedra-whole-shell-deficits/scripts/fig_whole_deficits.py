# Pilot page for the shell deficits on WHOLE shells (30 Dec 2026, with Claude (Anthropic)); the 20 Dec fig_deficits.py, reading
# results/table.json and results/sequences.json (post.py), results/mesh_whole_<solid>_<n>.json and results/ring_whole_<solid>_<n>.json
# (corner lists). Per solid (D I C T O, element colours): the outer surface of body + whole shells 1..VIEW_N drawn by painter's order
# (orthographic), spike corners (deficit > 0) as open triangles, pit corners (deficit < 0) as filled circles, only where not hidden
# by a nearer face; table n = 0..7.
# Usage: python3 fig_whole_deficits.py OUT.pdf LOGO.png
import sys, json, math, numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.collections import PolyCollection
from matplotlib.path import Path
from matplotlib.lines import Line2D
out, logo = sys.argv[1], sys.argv[2]
T = json.load(open('../results/table.json'))
ORDER = [('dodecahedron', 'D', 'Dodecahedron', (138, 92, 196)), ('icosahedron', 'I', 'Icosahedron', (58, 112, 205)),
         ('cube', 'C', 'Cube', (72, 142, 72)), ('tetrahedron', 'T', 'Tetrahedron', (205, 62, 40)), ('octahedron', 'O', 'Octahedron', (232, 200, 82))]
VIEW_N = 1
READ = 'closed'
def view(nm, ax, col):
    M = json.load(open(f'../results/mesh_whole_{nm}_{VIEW_N}.json')); X = np.array(M['XF']); F = M['F']
    C = json.load(open(f'../results/ring_whole_{nm}_{VIEW_N}.json'))[READ]['corner_list']
    az, el = math.radians(28), math.radians(22)
    d = np.array([math.cos(el) * math.cos(az), math.cos(el) * math.sin(az), math.sin(el)])     # towards the viewer
    u = np.cross([0, 0, 1], d); u /= np.linalg.norm(u); w = np.cross(d, u)
    P2 = np.c_[X @ u, X @ w]; Z = X @ d
    light = np.array([0.4, 0.3, 0.85]); light /= np.linalg.norm(light)
    base = np.array(col) / 255
    polys, cols, depth, keep = [], [], [], []
    for f in F:
        P = X[f]; n = sum(np.cross(P[i], P[(i + 1) % len(P)]) for i in range(len(P))); n /= np.linalg.norm(n)
        if n @ d <= 1e-9: continue                    # back faces (closed surface, outward normals)
        sh = 0.45 + 0.55 * max(0.0, n @ light)
        polys.append(P2[f]); cols.append(np.clip(base * sh + 0.18 * (1 - sh), 0, 1)); depth.append(Z[f].mean()); keep.append(f)
    o = np.argsort(depth)
    ax.add_collection(PolyCollection([polys[i] for i in o], facecolors=[cols[i] for i in o], edgecolors=[tuple(np.array(cols[i]) * 0.55) for i in o], linewidths=0.15))
    # visibility of corners: hidden if a front face whose projection contains the point lies nearer (plane depth at the point)
    paths = [(Path(polys[i]), polys[i].min(0), polys[i].max(0), keep[i]) for i in range(len(polys))]
    def visible(p3):
        p2 = np.array([p3 @ u, p3 @ w]); z = p3 @ d
        for pa, lo, hi, f in paths:
            if (p2 < lo - 1e-9).any() or (p2 > hi + 1e-9).any(): continue
            if not pa.contains_point(p2, radius=-1e-6): continue
            P = X[f]; n = np.cross(P[1] - P[0], P[2] - P[0])
            if abs(n @ d) < 1e-12: continue
            zf = z + ((P[0] - p3) @ n) / (n @ d)          # depth of the face plane along the view ray through p3
            if zf > z + 1e-6: return False
        return True
    for c in C:
        p = np.array(c['xyz'])
        if c['sign'] == 'flat' or not visible(p): continue
        q = (p @ u, p @ w)
        if c['sign'] == 'spike': ax.plot(*q, marker='^', ms=2.6, mfc='white', mec='black', mew=0.45, zorder=5)
        else: ax.plot(*q, marker='o', ms=2.4, mfc='black', mec='black', mew=0.3, zorder=5)
    ax.set_xlim(P2[:, 0].min() - .2, P2[:, 0].max() + .2); ax.set_ylim(P2[:, 1].min() - .2, P2[:, 1].max() + .2)
    ax.set_aspect('equal'); ax.axis('off')
S = json.load(open('../results/sequences.json'))
import textwrap
fig = plt.figure(figsize=(8.27, 11.69))
fig.text(0.05, 0.972, "DICTO Heptahedra: angle deficits at the corners of the whole-shell surfaces (3D pilot)", fontsize=11.3, weight="bold")
head = ("Each cluster is the body plus whole shells 1 to n as #126 defines them (Theorems 7(b), 8): shell n of moved pieces together with the turned pieces that fill "
        "its windows, (n+1)²·N pieces in whole shell n. At every corner of the outer surface the face angles are added; the deficit is 360° minus that sum (spike: "
        "deficit > 0, pit: deficit < 0). By shape a corner is convex, a dimple (all its edges are valleys) or a saddle: dimples also have deficit > 0, and every pit is "
        "a saddle. Descartes' theorem: the deficits add to 360° × χ = 720° × (1 − tunnels); checked exactly in every ring (exact forms reduced to 720°, and the integer "
        "count 360·V − 180·Σ(sides − 2) = 360·χ). With the windows filled no two pieces of the surface meet along an edge only, so the closed reading (edge contacts kept) "
        "and the opened reading (edge contacts opened) give the same surface. Control: the 20 Dec shells without window pieces, recomputed, reproduce the 20 Dec numbers.")
fig.text(0.05, 0.953, '\n'.join(textwrap.wrap(head, 182)), fontsize=6.0, va='top', linespacing=1.35)
mins = {nm: min(r[READ]['min_abs'] for r in T[nm]['rings']) for nm, *_ in ORDER}
nv = {nm: len({round(d['deg'], 9) for r in T[nm]['rings'] for d in r[READ]['distinct']}) for nm, *_ in ORDER}
find = ("FINDINGS (proved for every n, see README PROOF). On whole shells the deficits do not get finer outwards: for every solid the list of values is complete at n = 1 and is the "
        f"same at every later shell: D {nv['dodecahedron']}, I {nv['icosahedron']}, C {nv['cube']}, T {nv['tetrahedron']}, O {nv['octahedron']} values. "
        f"Smallest |deficit|: D {mins['dodecahedron']:.4f}°, I {mins['icosahedron']:.4f}°, C {mins['cube']:.4f}° (D, I, C: the body's), T {mins['tetrahedron']:.4f}° (new at n = 1). "
        "No tunnels at any shell (the windows are filled). What grows is the number of corners: corners = N(5n²/2 + kn) + c0 per solid, exact quadratics for every n.")
fig.text(0.05, 0.078, '\n'.join(textwrap.wrap(find, 148)), fontsize=6.3, va='top', linespacing=1.35, weight='bold', color='0.15')
row_h = 0.162; top = 0.897
for r, (nm, L, name, col) in enumerate(ORDER):
    y0 = top - (r + 1) * row_h
    t = T[nm]; hexc = '#%02x%02x%02x' % col
    axv = fig.add_axes([0.035, y0 + 0.008, 0.24, row_h - 0.03]); view(nm, axv, col)
    fig.text(0.04, y0 + row_h - 0.012, f"{L}  {name}", fontsize=10, weight='bold', color=hexc)
    N = t['N']
    fig.text(0.04, y0 + 0.004, f"drawn: n = {VIEW_N}.  Core: {N} pieces, each 4π/{N} sr = {720 // N if 720 % N == 0 else 720 / N}°", fontsize=5.6, color='0.25')
    axt = fig.add_axes([0.29, y0 + 0.006, 0.68, row_h - 0.016]); axt.axis('off')
    hdr = ['n', 'pieces\n(all)', 'corners', 'spikes\ndef > 0', 'pits\ndef < 0', 'flat\ndef = 0', 'convex', 'dimple', 'saddle', 'distinct\ndeficits', 'new\nvalues', 'smallest\n|deficit|', 'χ', 'tunnels', 'tunnels\n(opened)']
    rows = []
    for row in t['rings'][:8]:
        s, so = row[READ], row['open']
        rows.append([row['n'], row['pieces'], s['corners'], s['spikes'], s['pits'], s['flat'], s['convex'], s['concave'], s['saddle'], len(s['distinct']), len(s['new_values']),
                     f"{s['min_abs']:.4f}°", s['chi'], int(s['tunnels']), int(so['tunnels'])])
    tb = axt.table(cellText=[[str(x) for x in rr] for rr in rows], colLabels=hdr, bbox=[0, 0.38, 1, 0.62], cellLoc='center')
    tb.auto_set_font_size(False); tb.set_fontsize(5.6)
    for (i, j), cell in tb.get_celld().items():
        cell.set_linewidth(0.3); cell.set_edgecolor('0.6')
        if i == 0: cell.set_facecolor(tuple(np.array(col) / 255 * 0.35 + 0.65)); cell.set_text_props(fontsize=5.2, weight='bold')
    allv = {}
    for row in t['rings']:
        for d in row[READ]['distinct']: allv.setdefault(round(d['deg'], 9), d['exact'])
    basis = '; '.join(f"{g} = {b['label']} = {b['deg']:.4f}°" for g, b in t['basis'].items())
    vals = '   '.join(f"{v:.4f}° = {e}" for v, e in sorted(allv.items()))
    nl = len(t['rings']) - 1
    txt = (f"All deficit values, rings 0–{nl} ({len(allv)}): " + vals + ('' if not basis else f".   With {basis}."))
    fig.text(0.295, y0 + row_h * 0.37, '\n'.join(textwrap.wrap(txt, 150)), fontsize=4.9, va='top', linespacing=1.3, family='DejaVu Sans')
    sq = S[nm]
    fits = '   '.join(f"{k}: {sq[k + '_closed']['formula']}" for k in ('corners', 'spikes', 'pits', 'convex', 'dimple', 'saddle'))
    fig.text(0.295, y0 + 0.006, '\n'.join(textwrap.wrap(f"Per ring n, every n ≥ 0 (proved: locality argument, classes from n = 3; computed n = 0–{nl} agree):  " + fits, 150)), fontsize=4.9, va='bottom', linespacing=1.3, color='0.15')
kx = fig.add_axes([0.05, 0.016, 0.5, 0.016]); kx.axis('off')
kx.legend(handles=[Line2D([], [], marker='^', ls='', mfc='white', mec='black', ms=5, label='spike corner (deficit > 0)'),
                   Line2D([], [], marker='o', ls='', mfc='black', mec='black', ms=4.5, label='pit corner (deficit < 0)')],
          loc='center left', ncol=2, fontsize=7, frameon=False)
fig.text(0.05, 0.006, "DICTO, 30 Dec 2026. Computation and drafting with Claude (Anthropic). Exact coordinates in Q(√5); angle identities found by PSLQ and checked to 1e-30. Open: DICTO's choice of terms.", fontsize=5.5, color='0.35')
img = plt.imread(logo); la = fig.add_axes([0.875, 0.004, 0.1, 0.045]); la.imshow(img); la.axis('off')
fig.savefig(out); print('wrote', out)
