# Build-sheet PDF from sheet.json (21 Dec 2026; with Claude (Anthropic)). Usage: sheet_pdf.py sheet.json OUT.pdf
import json, sys, itertools, numpy as np, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import ConvexHull
d = json.load(open(sys.argv[1])); OUT = sys.argv[2]
RED = np.array([0xcd, 0x3e, 0x28]) / 255; DARK = RED * 0.55
nodes = sorted(d['node_ports'], key=lambda s: tuple(reversed(eval(s))))
num = {s: i + 1 for i, s in enumerate(nodes)}
def hullfaces(V):
    V = np.array(V, float); h = ConvexHull(V); F = {}
    for s, eq in zip(h.simplices, h.equations):
        k = tuple(np.round(eq, 6)); F.setdefault(k, set()).update(s)
    out = []
    for k, idx in F.items():
        P = V[list(idx)]; c = P.mean(0); n = np.array(k[:3]); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        out.append(P[np.argsort([np.arctan2(np.dot(p - c, w), np.dot(p - c, u)) for p in P])])
    return out
VIEW = dict(elev=22, azim=-58)
with PdfPages(OUT) as pdf:
    fig = plt.figure(figsize=(11.69, 8.27))
    fig.text(0.5, 0.965, "PET build: the regular tetrahedron grown by #126's rule, body + whole shell 1 (5 DICTO heptahedra)", ha='center', fontsize=14, weight='bold')
    fig.text(0.5, 0.925, f"{d['bottles']} bottles, all one size  ·  {d['nodes']} RD nodes (12 face ports; at most {d['max_ports']} used at one node)\nexact check: no two pieces overlap; control (window piece moved one step) overlaps, as it must",
             ha='center', fontsize=9, va='top')
    allc = np.mean([np.mean(V, 0) for _, V in d['pieces']], 0)
    for k, (title, ex) in enumerate((('the five pieces together', 0.0), ('pulled apart', 0.9))):
        ax = fig.add_axes([0.0 + 0.33 * k, 0.1, 0.33, 0.75], projection='3d')
        for name, V in d['pieces']:
            col = DARK if 'turned' in name else RED; sh = ex * (np.mean(V, 0) - allc)
            ax.add_collection3d(Poly3DCollection([f + sh for f in hullfaces(V)], facecolor=col, edgecolor='k', lw=0.6, alpha=0.93))
        L = (-1.5, 6) if ex else (-0.5, 5)
        ax.set_xlim(*L); ax.set_ylim(*L); ax.set_zlim(*L); ax.set_box_aspect((1, 1, 1)); ax.view_init(**(dict(elev=-25, azim=125) if ex else VIEW)); ax.set_axis_off()
        ax.set_title(title + (' (seen from below)' if ex else ''), fontsize=10)
    from matplotlib.patches import Patch
    ax.legend(handles=[Patch(facecolor=RED, edgecolor='k', label='body piece and the 3 pieces moved outward (shell 1)'),
                       Patch(facecolor=DARK, edgecolor='k', label='the same piece turned, filling the window')], loc='lower left', fontsize=8, bbox_to_anchor=(0.0, -0.08), frameon=False)
    ax2 = fig.add_axes([0.66, 0.1, 0.34, 0.75], projection='3d')
    for b in d['bottle_list']:
        p, q = np.array(b, float); ax2.plot(*zip(p, q), color='#7aa7c7', lw=3, alpha=0.8)
    for s in nodes:
        p = eval(s); ax2.scatter(*p, s=60, color='white', edgecolor='k', depthshade=False); ax2.text(p[0], p[1], p[2] + 0.18, str(num[s]), fontsize=7, ha='center')
    ax2.set_xlim(-0.5, 5); ax2.set_ylim(-0.5, 5); ax2.set_zlim(-0.5, 5); ax2.set_box_aspect((1, 1, 1)); ax2.view_init(**VIEW); ax2.set_axis_off()
    ax2.set_title('the skeleton: bottles (blue) and numbered nodes', fontsize=10)
    import textwrap; fig.text(0.02, 0.015, "\n".join(textwrap.wrap("Pieces: each is the regular tetrahedron cut at three corners by a third (1 hexagon, 3 pentagons, 3 triangles; 10 corners, 15 edges). Node positions on the node lattice: a bottle joins two nodes whose positions differ by a port step such as (1,1,0) or (0,1,-1). DICTO's construction (#126); computation with Claude (Anthropic).", 200)), fontsize=7.5)
    pdf.savefig(fig); plt.close(fig)
    fig = plt.figure(figsize=(8.27, 11.69)); fig.text(0.5, 0.97, 'Nodes, bottom layer first: position and the ports used (port = step to the neighbour)', ha='center', fontsize=11, weight='bold')
    rows = [[str(num[s]), s.replace(' ', ''), str(len(d['node_ports'][s])), '  '.join('(' + ','.join(f'{x:+d}'.replace('+0', '0') for x in v) + ')' for v in d['node_ports'][s])] for s in nodes]
    ax = fig.add_axes([0.03, 0.03, 0.94, 0.92]); ax.set_axis_off()
    t = ax.table(cellText=rows, colLabels=['node', 'position', 'ports', 'port steps'], loc='upper center', cellLoc='left', colWidths=[0.07, 0.13, 0.07, 0.73])
    t.auto_set_font_size(False); t.set_fontsize(7.2); t.scale(1, 1.32)
    pdf.savefig(fig); plt.close(fig)
print('saved', OUT)
