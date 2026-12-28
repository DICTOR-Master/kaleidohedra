"""Tables of the 52 stretches from results/stretches.json (Markdown for the README, HTML rows for the summary).
Purpose: one row per stretch, faces by polygon type, V/E/F, symmetry kept, equal-edged, regular-faced, known identity,
Dehn invariant (= that of the solid, README Proposition 2).
usage: python tables.py RESULTS_DIR
"""
import sys, os, json
R = sys.argv[1]
res = json.load(open(os.path.join(R, 'stretches.json')))
DEHN0 = {'C', 'TO', 'TCO', 'TID'}  # Dehn invariant zero (exact, studies/2026-12-09-dehn-zero-census)
ORDER = ['triangle', 'square', 'pentagon', 'hexagon', 'octagon', 'decagon']


def faces(r):
    fb = r['faces_by_type']
    parts = []
    for k in ORDER:
        if k in fb:
            parts.append(f'{fb[k]} {k}{"s" if fb[k] > 1 else ""}')
    for k, v in sorted(fb.items()):
        if k.startswith('rhombus'):
            parts.append(f'{v} rhomb{"i" if v > 1 else "us"} {k.split()[1]}°')
    for k, v in sorted(fb.items()):
        if 'gon from' in k:
            parts.append(f'{v} × {k}')
    return ', '.join(parts)


EXTRA = {('D', 2): "DICTO's F11", ('C', 3): 'parallelohedron, rhombic-dodecahedron type',
         ('TO', 2): 'truncated octahedron with one zone lengthened (parallelohedron)'}  # README: identified by hand, reasons there


def known(r):
    if (r['abbr'], r['axis']) in EXTRA:
        return EXTRA[(r['abbr'], r['axis'])]
    if r['known']:
        good = [k for k in r['known'] if 'NOT' not in k]
        return good[0].split('_')[0] + ' ' + ' '.join(good[0].split('_')[1:]).lower()
    if r['prism']:
        return 'right ' + r['prism'] if r['prism'] != 'parallelepiped' else 'box 1 × 1 × 2'
    return ''


md = ['| solid | axis (ends) | faces of the stretch (edge e) | V | E | F | symmetry | all edges e | regular faces | identity | Dehn |',
      '|---|---|---|---|---|---|---|---|---|---|---|']
html = []
for r in res:
    ax = r['axis_label'].split(':')[1].strip()
    row = [r['solid'], f"{r['axis']}-fold ({ax})", faces(r), r['V'], r['E'], r['F'], f"{r['symmetry']} ({r['symmetry_order']})",
           'yes' if r['equal_edged'] else f"no ({r['edges_by_kind']['merged']} of 2e)", 'yes' if r['regular_faced'] else 'no',
           known(r), '0' if r['abbr'] in DEHN0 else '≠ 0']
    md.append('| ' + ' | '.join(str(x) for x in row) + ' |')
    cls = ' class="reg"' if r['regular_faced'] else (' class="five"' if r['axis'] == 5 else '')
    html.append(f'<tr{cls}>' + ''.join(f'<td>{x}</td>' for x in row) + '</tr>')
open(os.path.join(R, 'table.md'), 'w').write('\n'.join(md) + '\n')
open(os.path.join(R, 'table-rows.html'), 'w').write('\n'.join(html) + '\n')
n_eq = sum(r['equal_edged'] for r in res)
n_reg = sum(r['regular_faced'] for r in res)
print(len(res), 'stretches;', n_eq, 'equal-edged;', n_reg, 'regular-faced')
