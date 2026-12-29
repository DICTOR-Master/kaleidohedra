"""Tables for the stretch cells (sphere cells, 29 Dec 2026): merges results/cells/*.json (stretch_cells.py) into
results/stretch_cells.json and writes results/stretch-cells-table.md. usage: python stretch_cells_table.py OUTDIR
With Claude (Anthropic)."""
import sys, os, json
OUT = sys.argv[1]
ORDER = ['T', 'C', 'O', 'D', 'I', 'TT', 'CO', 'TC', 'TO', 'RCO', 'TCO', 'SC', 'ID', 'TD', 'TI', 'RID', 'TID', 'SD']
R = [json.load(open(os.path.join(OUT, 'cells', a + '.json'))) for a in ORDER]
json.dump(R, open(os.path.join(OUT, 'stretch_cells.json'), 'w'), indent=0)
L = []; W = L.append
dimname = {0: 'vertex', 1: 'arc', 2: 'open'}
W('## Cells of the direction sphere, all 18 solids\n')
W('| solid | face planes (great circles) | cells: vertices, arcs, open | up to symmetry: vertices, arcs, open | face-count types | cells holding the axes (order: cell) | not equal-edged (orbits) | regular-faced members |')
W('|---|---|---|---|---|---|---|---|')
tot = dict(v=0, a=0, f=0, types=0, rows=0, rec=0, reg=0, neq=0, hull=0, n=0); dims = {0: 0, 1: 0, 2: 0}
for r in R:
    c, o = r['cells'], r['orbits']; ax = ', '.join(f'{x["axis"]}-fold: {dimname[x["cell_dim"]]}' for x in r['control_axes'])
    reg = [x for x in r['cells_list'] if x['regular_faced_member']]; neq = [x for x in r['cells_list'] if not x['equal_edged']]
    regs = '; '.join(f'{x["regular_faced_member"]["axis_order"]}-fold axis' if x['regular_faced_member']['axis_order'] else 'general direction ' + str(x['regular_faced_member']['direction']) for x in reg) or 'none'
    W(f'| {r["solid"]} | {r["circles"]} | {c["vertices"]}, {c["arcs"]}, {c["open"]} | {o["vertices"]}, {o["arcs"]}, {o["open"]} | {r["face_count_types"]} | {ax} | {len(neq)} | {regs} |')
    tot['v'] += o['vertices']; tot['a'] += o['arcs']; tot['f'] += o['open']; tot['types'] += r['face_count_types']; tot['rows'] += len(r['control_axes'])
    tot['rec'] += sum(x['recovered'] for x in r['control_axes']); tot['reg'] += len(reg); tot['neq'] += len(neq); tot['hull'] += sum(x['hull_agrees'] for x in r['cells_list']); tot['n'] += len(r['cells_list'])
    for x in r['control_axes']: dims[x['cell_dim']] += 1
W(f'\nTotals: {tot["v"] + tot["a"] + tot["f"]} cell orbits ({tot["v"]} vertices, {tot["a"]} arcs, {tot["f"]} open); {tot["types"]} face-count types summed over the solids; '
  f'exact hull agrees with the sign rule in {tot["hull"]} of {tot["n"]}; axis rows of stretches.json recovered {tot["rec"]} of {tot["rows"]} '
  f'(axes at a vertex: {dims[0]}, on an arc: {dims[1]}, in an open cell: {dims[2]}); regular-faced members: {tot["reg"]}; cell orbits that are not equal-edged: {tot["neq"]}.\n')
W('## Every cell orbit of the smaller solids and of the four Dehn-zero solids\n')
def kept(x): return ', '.join(f'{v} {k}s' for k, v in x['kept'].items())
def wid(x): return ', '.join(f'{w["count"]} x {w["from_n"]}-gon to {w["to_n"]}-gon' for w in x['widened']) or '-'
for r in R:
    dz = r['abbr'] in ('C', 'TO', 'TCO', 'TID')
    if not dz and len(r['cells_list']) > 12: continue
    W(f'**{r["solid"]}**\n')
    W('| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |' + (' zones | belts | space filling |' if dz else ''))
    W('|---|---|---|---|---|---|---|---|---|---|' + ('---|---|---|' if dz else ''))
    for x in sorted(r['cells_list'], key=lambda x: (-x['dim'], x['F'])):
        row = f'| {dimname[x["dim"]]} | {x["cells_in_orbit"]} | {kept(x)} | {wid(x)} | {x["belt"]} | {x["edges_2e"]} | {x["V"]} | {x["E"]} | {x["F"]} | {", ".join(str(a) + "-fold" for a in x["axes"]) or "-"} |'
        if dz:
            t = x['translation']; b = {}
            for q in t['belts']: b[q] = b.get(q, 0) + 1
            v = x['verdict']
            if x.get('edge_angle') and x['edge_angle']['witness']: v += f' (edge of {x["edge_angle"]["witness"]["angle_deg"]:.2f} deg has no completion)'
            row += f' {t["zones"]} | {", ".join(f"{k} x {n}" for k, n in sorted(b.items()))} | {v} |'
        W(row)
    W('')
open(os.path.join(OUT, 'stretch-cells-table.md'), 'w').write('\n'.join(L) + '\n')
print('\n'.join(L[:24])); print(L[23 + 1] if len(L) > 24 else '')
