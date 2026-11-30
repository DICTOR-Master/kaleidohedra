# PDF table of the pieces (30 Nov 2026; with Claude (Anthropic)), from /tmp/piece_table.json (piece_table.py).
import json, sys
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
T = json.load(open('/tmp/piece_table.json')); OUT = sys.argv[1]
EC = {'dodecahedron': '#8a5cc4', 'icosahedron': '#3a70cd', 'cube': '#488e48', 'tetrahedron': '#cd3e28', 'octahedron': '#e8c852'}
cols = ['piece', 'group', 'solid', 'from', 'in body', 'edges / longest', 'shared with', 'status']
cell = [[str(r['piece']), r['group'], r['solid'], r['source'], str(r['count']), ', '.join(f'{x:.3f}' for x in r['edges_over_longest']), '; '.join(r['shared_with']) or '-', r['status']] for r in T]
with PdfPages(OUT) as pdf:
    fig = plt.figure(figsize=(11.69, 8.27)); ax = fig.add_axes([0.02, 0.04, 0.96, 0.84]); ax.axis('off')
    fig.text(0.02, 0.95, 'DICTO Heptahedra: the pieces of 31 solids, the 3D Penrose halves and the regular tetrahedron', fontsize=12, weight='bold')
    fig.text(0.02, 0.92, f'{len({r["piece"] for r in T})} distinct pieces up to scale (kept corner fixed, mirror images as one). One piece is shared (highlighted): the icosahedron piece is half the prolate golden rhombohedron.', fontsize=8.5)
    fig.text(0.02, 0.895, 'Known shapes: the regular piece (Conway-Torquato), the half cube (Steinhaus). The others were not found stated in the sources checked.', fontsize=8.5)
    tb = ax.table(cellText=cell, colLabels=cols, loc='upper left', cellLoc='left', colLoc='left', colWidths=[0.03, 0.075, 0.14, 0.1, 0.04, 0.2, 0.19, 0.205])
    tb.auto_set_font_size(False); tb.set_fontsize(5.6); tb.scale(1, 0.74)
    for (i, j), c in tb.get_celld().items():
        c.set_linewidth(0.3)
        if i == 0: c.set_text_props(weight='bold'); c.set_facecolor('#eeeeee')
        elif j == 2 and T[i - 1]['solid'] in EC and T[i - 1]['group'] == 'Platonic': c.get_text().set_color(EC[T[i - 1]['solid']])
        if i > 0 and T[i - 1]['shared_with']: c.set_facecolor('#fff3d6')
    fig.text(0.02, 0.012, 'Each piece: a tetrahedron from the centre (face pyramid, or split through the face centre into one tetrahedron per edge), cut at its three outer corners by 1/3. Each tiles space alone. With Claude (Anthropic). DICTO', fontsize=7, color='#555555')
    pdf.savefig(fig)
print('FINAL ok' if len(T) in (40, 44, 54) else 'FINAL FAIL (row count)')
