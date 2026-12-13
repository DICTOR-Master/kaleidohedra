# Section 5 row-by-row table: Goldberg 1978's printed Federico number and edge count for each of the 56 symbols, against
# our exact pieces (5 Dec study data/heptahedra.json; the rows it did not build from this Part's exact shape scripts).
# Writes data/section5_table.html. With Claude (Anthropic).
import json, os
H = os.path.expanduser('~/k-research/studies')
rows = json.load(open(f'{H}/2026-12-11-goldberg-part3-heptahedra/data/table.json'))['rows']
d5 = json.load(open(f'{H}/2026-12-05-goldberg-revisited/data/heptahedra.json'))
# rows not in the 5 Dec data: corners/faces/edges from this Part (README; scripts named), Federico number where computed
PART3 = {s: (10, 15, 23, 'pentagonal prism (any convex pentagon)') for s in ('7-VI', '7-VII', '7-VIII', '7-IX')}
PART3.update({'7-II-s': (10, 15, None, 't2s_edges.py, general slopes'), '7-IX-s': (10, 15, None, 't9s_edges.py, general slopes'),
              '7-II-s-0': (9, 14, None, 't2s_edges.py, four slopes'), '7-IX-s-0': (9, 14, None, 't9s_edges.py, m = ±1/2, ±1'),
              '7-XVIII': (8, 13, 18, 'quarter of the 1981 cell, u ≠ v'), '7-XVIII-0': (None, 11, 44, 'quarter of the 1981 cell, H = 0')})
out = []; n_match = n_differ = n_part = 0
for r in rows:
    s = r['sym']; pF, pE = r['F'], r['edges']
    if s in d5:
        e = d5[s]; V, E, F = e['type']['V'], e['type']['E'], e['federico'][0]; src = '5 Dec study'
    else:
        V, E, F, src = PART3[s]
    okE = (E == pE); okF = (F is None) or (F == pF)
    if okE and F is not None and okF: verdict = 'agrees'; n_match += 1
    elif okE and F is None: verdict = 'edges agree (F not computed)'; n_part += 1
    else: verdict = 'differs'; n_differ += 1
    out.append((s, pF, pE, V, E, F, verdict, src))
html = ['<table class="data"><tr><th>Symbol</th><th>Printed F</th><th>Printed edges</th><th>Our corners</th><th>Our edges</th><th>Our F</th><th>Comparison</th><th>Ours from</th></tr>']
for s, pF, pE, V, E, F, v, src in out:
    html.append(f'<tr><td>{s}</td><td>F{pF}</td><td>{pE}</td><td>{V if V is not None else "–"}</td><td>{E}</td><td>{"F%d" % F if F else "–"}</td><td>{v}</td><td>{src}</td></tr>')
html.append('</table>')
open(f'{H}/2026-12-11-goldberg-part3-heptahedra/data/section5_table.html', 'w').write('\n'.join(html) + '\n')
print('rows', len(out), '| agree', n_match, '| edges agree, F not computed', n_part, '| differ', n_differ)
print('differ:', [(o[0], 'printed F%s/%s' % (o[1], o[2]), 'ours F%s/%s' % (o[5], o[4])) for o in out if o[6] == 'differs'])
print('FINAL ok' if len(out) == 56 and n_match + n_part + n_differ == 56 else 'FINAL FAIL')
