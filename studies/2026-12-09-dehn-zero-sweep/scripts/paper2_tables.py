# DICTO · dictospheres.com — Tables 2 and 3 of the paper "Which Golden Zonohedra Fill Space" (draft 5, 9 Dec 2026), as HTML rows, from
# data/golden_zonohedra.json (golden_zono.py) and data/mixed_zonohedra.json (mixed_zono.py). With Claude (Anthropic).
#   Table 2: the heptahedral cuts of the non-tilers with lengths 1 or phi (rhombic icosahedron and RT types): kinds, pieces per kind, hands.
#   Table 3: the 15 non-tilers of Theorem 3 (row ids R1-R15, belt sizes in axis order): axes, faces, dihedral angles, and the proof (local test at an angle, or the vector u of Lemma 5
#            over the angle classes in increasing order).
#   Table 4 (appendix): the configuration vectors n_c and zone vectors z_g behind each u of Table 3.
# Checks: every cut has 80 or 120 pieces, all kinds equal in size, both hands equal; Table 3 has 15 rows, 5 local test + 10 edge balance,
# and each u is re-verified here in exact rational arithmetic against the stored configurations and zone vectors.
import os, json
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..')
gold = json.load(open(os.path.join(STUDY, 'data', 'golden_zonohedra.json'))); mix = json.load(open(os.path.join(STUDY, 'data', 'mixed_zonohedra.json')))
ok = True
def check(c, m):
    global ok
    print(('  ok   ' if c else '  FAIL ') + m, flush=True); ok &= bool(c)
L = lambda ls: ' '.join('φ' if x == 'phi' else '1' for x in ls)
out = ['<!-- Table 2 -->']
for r in gold:
    if r['k'] < 5: continue
    h = r['hepta']; sizes = {n for n, _ in h['list']}; hands = {s for _, s in h['list']}
    n = next(iter(sizes)); a, b = next(iter(hands)).split()[1].split('+')
    check(len(sizes) == 1 and len(hands) == 1 and a == b and n * h['kinds'] == h['pieces'] == (80 if r['k'] == 5 else 120), f"{r['member']}: {h['kinds']} kinds of {n} ({a} + {b})")
    nm = 'rhombic icosahedron' if r['k'] == 5 else 'rhombic triacontahedron'
    out.append(f"<tr><td>{nm}</td><td>{L(r['lengths'])}</td><td>{h['pieces']}</td><td>{h['kinds']}</td><td>{n} ({a} + {b})</td></tr>")
out.append('<!-- Table 3 -->')
rows = [r for r in mix['family'] if r['status'] in ('L', 'B')]; app = []
def ang(a): return f'{a:.0f}' if abs(a - round(a)) < 1e-6 else f'≈ {a:.2f}'
for r in sorted(rows, key=lambda r: (r['five_fold'], r['extra'], r['status'], r['faces'])):
    fs = r['face_sizes']; faces = f"{fs.get('4', 0)} + {fs.get('6', 0)}"
    if r['status'] == 'L': proof = 'local test at ' + ', '.join(ang(a) for a in r['local_fails_at'])
    else:
        u = [Fr(x) for x in r['certificate']]
        good = all(sum(a * b for a, b in zip(n, u)) <= 0 for n in r['configs']) and all(sum(a * b for a, b in zip(z, u)) >= 0 for z in r['zone_vectors']) \
            and any(sum(a * b for a, b in zip(z, u)) > 0 for z in r['zone_vectors'])
        check(good, f"u re-verified exactly for {r['axes']}")
        proof = 'Lemma 5, u = (' + ', '.join(str(x).replace('-', '−') for x in u) + ')'
    rid = 'R' + str(len([x for x in out if x.startswith('<tr><td>R')]) + 1)
    out.append(f"<tr><td>{rid}</td><td>{r['five_fold']}</td><td>{r['extra'].replace('-', '\u2011')}</td><td>{', '.join(map(str, r['belts']))}</td><td>{faces}</td><td>{', '.join(ang(a) for a in r['angles'])}</td><td>{proof}</td></tr>")
    if r['status'] == 'B':
        app.append(f"<tr><td>{rid}</td><td>{'; '.join('(' + ', '.join(map(str, n)) + ')' for n in r['configs'])}</td><td>{'; '.join('(' + ', '.join(map(str, z)) + ')' for z in r['zone_vectors'])}</td></tr>")
check(len(rows) == 15 and sum(r['status'] == 'L' for r in rows) == 5, 'Table 3: 15 non-tilers, 5 by the local test, 10 by Lemma 5')
check(len(app) == 10, 'appendix: n_c and z_g for the 10 rows proved by Lemma 5')
out.append('<!-- Table 4 -->'); out += app
open(os.path.join(STUDY, 'data', 'paper2_tables.html'), 'w').write('\n'.join(out) + '\n')
print('FINAL ok' if ok else 'FINAL FAIL')
