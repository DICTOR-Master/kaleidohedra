# Pilots page: whole shells (21 Dec 2026; with Claude (Anthropic)). Old (build-only, 20 Dec) and new (whole-shell) R1 terms side by side,
# and one picture per solid of whole shell 1: build pieces in the element colour, the turned window pieces in a darker shade, drawn key.
# Usage: python3 fig_pilot.py OUT.pdf
import sys, json, textwrap, numpy as np
sys.argv = [sys.argv[0], 'none'] + sys.argv[1:]
exec(open('whole_shells.py').read().split("if mode == 'check':")[0])
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from matplotlib.patches import Patch
OUT = sys.argv[2]
COL = {'dodecahedron': '#8a5cc4', 'icosahedron': '#3a70cd', 'cube': '#488e48', 'tetrahedron': '#cd3e28', 'octahedron': '#e8c852'}
LET = {'dodecahedron': 'D', 'icosahedron': 'I', 'cube': 'C', 'tetrahedron': 'T', 'octahedron': 'O'}
def rgb(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)])
res = json.load(open('../results/whole_shells_R1.json')); chk = json.load(open('../results/check_depth3.json'))
oeis = open('../results/oeis_summary.txt').read() if __import__('os').path.exists('../results/oeis_summary.txt') else 'OEIS: see README.'
fig = plt.figure(figsize=(11.69, 16.54))
fig.text(0.5, 0.985, "DICTO Heptahedra: angle sequence on whole shells, pilot", ha='center', va='top', fontsize=15, weight='bold')
fig.text(0.5, 0.968, "\n".join(textwrap.wrap(
    "Whole shell n as #126 defines it (Theorem 7(b), Theorem 8 skin n): the pieces moved by (2/3)(aX1 + bX2 + cX3), a + b + c = n, together with the "
    "window pieces that come in with shell n: the same pieces turned (point reflection in the centre of their parallelepiped), moved by (2/3)(aX1 + bX2 + cX3), "
    "a + b + c = n - 1. (n + 1)^2 pieces per body piece. Term = number of distinct directions round the corner axis of all corners of the pieces of "
    "whole shell n (reading R1; nodes on the axis left out). Old = the 20 Dec terms without the window pieces (recomputed here, equal).", 190)),
    ha='center', va='top', fontsize=7.6)
FORM = {'dodecahedron': 'Formula: as on 20 Dec no closed form (new minus the axis-cone totient part 12 Psi(n) fits no quadratic quasi-polynomial of period up to 12).',
        'icosahedron': 'Formula (fits all 101 terms, not yet proved): a(0) = 50; a(n) = 10 (floor(9n^2/2) + 2n + 4 - 2[3|n] + Sum phi[3..n+1] + Sum phi[n+2..2n+3, m odd]).',
        'cube': 'Formula: the 20 Dec cube formula (proved in Lean for the old terms) equals all 121 new terms: the window pieces add no direction.',
        'tetrahedron': 'Formula (fits all 201 terms, not yet proved): a(n) = 3 (1 + Psi(n) + Sum phi[n+2..2n, m even, m = 2n or 2n+4 mod 6]); old: m = 2n mod 6 only.',
        'octahedron': 'Formula: the 20 Dec octahedron formula (proved in Lean for the old terms) equals all 201 new terms: the window pieces add no direction.'}
order = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
el, az = 22, 35
vd = np.array([np.cos(np.radians(el)) * np.cos(np.radians(az)), np.cos(np.radians(el)) * np.sin(np.radians(az)), np.sin(np.radians(el))])
for r, nm in enumerate(order):
    y0 = 0.765 - r * 0.183
    ax = fig.add_axes([-0.01, y0 - 0.005, 0.31, 0.185], projection='3d')
    body, scale, A = setup(nm); base = rgb(COL[nm]); dark = base * 0.55
    polys_ = []; cols = []
    for T in body:
        for kind, c in [('H', (2, 0, 0)), ('H', (0, 2, 0)), ('H', (0, 0, 2)), ('W', (0, 0, 0))]:
            Pp = np.array([vf(world(T, x)) for x in corners(kind, c)]) * scale / 3
            cen = Pp.mean(0)
            for Fc in FACES:
                Q = Pp[Fc]; fc = Q.mean(0); nrm = np.cross(Q[1] - Q[0], Q[2] - Q[0])
                if nrm @ (fc - cen) < 0: nrm = -nrm
                if nrm @ vd <= 1e-9: continue           # back face
                e1 = Q[0] - fc; e2 = np.cross(nrm, e1); ang = np.arctan2((Q - fc) @ e2, (Q - fc) @ e1)
                polys_.append(Q[np.argsort(ang)]); sh = 0.78 + 0.22 * abs(nrm @ vd) / np.linalg.norm(nrm)
                cols.append(np.clip((base if kind == 'H' else dark) * sh, 0, 1))
    pc = Poly3DCollection(polys_, facecolors=cols, edgecolors=(0, 0, 0, 0.55), linewidths=0.25); ax.add_collection3d(pc)
    allp = np.vstack(polys_); m = np.abs(allp).max()
    ax.set_xlim(-m, m); ax.set_ylim(-m, m); ax.set_zlim(-m, m); ax.set_box_aspect((1, 1, 1)); ax.view_init(el, az); ax.set_axis_off()
    nb = len(body)
    ax.text2D(0.02, 0.96, f"{LET[nm]} {nm.capitalize()}: whole shell 1", transform=ax.transAxes, fontsize=8.5, weight='bold')
    ax.text2D(0.02, 0.02, f"{3 * nb} moved pieces + {nb} turned window pieces", transform=ax.transAxes, fontsize=6.5)
    ax.legend(handles=[Patch(facecolor=base, edgecolor='k', lw=0.4, label='piece moved outward (shell 1)'),
                       Patch(facecolor=dark, edgecolor='k', lw=0.4, label='same piece turned, filling a window')],
              loc='lower right', fontsize=6, frameon=False, bbox_to_anchor=(1.02, 0.07))
    R = res[nm]; nshow = 13
    tab = fig.add_axes([0.30, y0 + 0.01, 0.68, 0.15]); tab.set_axis_off()
    rows = [['n'] + [str(i) for i in range(nshow)], ['new'] + [str(x) for x in R['whole_R1'][:nshow]], ['old'] + [str(x) for x in R['build_R1_recomputed'][:nshow]],
            ['new−old'] + [str(a - b) for a, b in zip(R['whole_R1'][:nshow], R['build_R1_recomputed'][:nshow])]]
    t = tab.table(cellText=rows, loc='upper left', cellLoc='center'); t.auto_set_font_size(False); t.set_fontsize(6.3); t.scale(1, 1.25)
    for (i, j), cell in t.get_celld().items():
        cell.set_linewidth(0.3)
        if i == 1 and j > 0: cell.set_facecolor(np.clip(base * 0.35 + 0.65, 0, 1))
    C = chk[nm]
    note = (f"Computed exactly to whole shell {len(R['whole_R1']) - 1}. Exact checks, filled build to depth 3 ({C['pieces']} pieces): overlapping pairs {C['overlapping_pairs']} "
            f"(exact separating planes); the solid scaled by 8/3 covered (cell by cell; {C['sample_points']} exact sample points, {C['sample_points_uncovered']} uncovered); "
            f"controls fail as they must (filler moved by a1/2 overlaps; filler removed leaves a gap). "
            + ("Turned piece = a translated piece of the solid (centrally symmetric)." if C['window_piece_is_translated_piece'] else "Turned piece = the piece turned through its centre (not centrally symmetric)."))
    fig.text(0.305, y0 + 0.004, "\n".join(textwrap.wrap(FORM[nm] + " " + note, 150)), fontsize=6.0, va='bottom')
fig.text(0.02, 0.012, "\n".join(textwrap.wrap(oeis, 230)), fontsize=6.3, va='bottom')
fig.savefig(OUT); print("saved", OUT)
