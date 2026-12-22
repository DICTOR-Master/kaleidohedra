"""Table A recheck (DICTO, 22 Dec 2026; decision 1a).

Purpose: the first Table A run (commit of 22 Dec, results/dehn-table-published.json) passed every squared edge length and
every total through sympy's nsimplify, which can return a numerically guessed nested radical (seen on the truncated
cuboctahedron in heptahedra_rows.py).  dehn_engine.py now has an exact edge pass that never guesses (see its docstring);
dehn_table.py was rerun with it (results/dehn-table.json).  This script compares the two tables row by row, EXACTLY:
for every piece and every basis angle, new coefficient - published coefficient has minimal polynomial x; the new angles
N1, N2 are compared by their exact cosines; every control and unit of the new run must pass.
Usage: python dehn_table.py && python table_a_recheck.py   (writes ../results/table-a-recheck.log)
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dehn_engine import sp, is_zero

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, '..', 'results')
log = open(os.path.join(RES, 'table-a-recheck.log'), 'w')


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    log.write(s + '\n'); log.flush()


old = json.load(open(os.path.join(RES, 'dehn-table-published.json')))
new = json.load(open(os.path.join(RES, 'dehn-table.json')))

# the extra angles: same names, same exact cosines
angles_ok = len(old['new_angles']) == len(new['new_angles'])
for (n0, c0, f0), (n1, c1, f1) in zip(old['new_angles'], new['new_angles']):
    same = n0 == n1 and is_zero(sp.sympify(c0) - sp.sympify(c1))
    angles_ok &= same
    say(f'angle {n0}: published cos = {c0}; new cos = {c1}; exactly equal: {same}')

rows_same, changed = True, []
keys = list(old['table'])
missing = [k for k in old['table'] if k not in new['table']] + [k for k in new['table'] if k not in old['table']]
for k in keys:
    if k not in new['table']:
        continue
    o, n = old['table'][k], new['table'][k]
    same = True
    for b in sorted(set(o) | set(n)):
        d = sp.sympify(n.get(b, '0')) - sp.sympify(o.get(b, '0'))
        if not is_zero(d):
            same = False
            changed.append((k, b, o.get(b, '0'), n.get(b, '0')))
    rows_same &= same
    say(f"{'SAME   ' if same else 'CHANGED'} {k:10s} published {o}  |  new {n}")
ctrl_ok = all(ok for _, ok in new['controls'])
units_ok = all(u[1] for u in new['units'])
say(f'rows compared: {len(keys) - len(missing)}; rows missing on either side: {missing or "none"}')
say(f'rows changed (exact comparison): {changed or "none"}')
say(f'new run: controls {sum(ok for _, ok in new["controls"])}/{len(new["controls"])} pass; units with bridges all zero: {units_ok}')
for lab, ok in new['controls']:
    if not ok:
        say('  FAILED control:', lab)
ok = angles_ok and rows_same and not missing and ctrl_ok and units_ok
say('FINAL ' + ('ok' if ok else 'FAIL'))
