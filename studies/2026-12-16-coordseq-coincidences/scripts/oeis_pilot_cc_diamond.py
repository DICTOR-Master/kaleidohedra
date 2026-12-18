"""OEIS pilot worksheet (18 Dec 2026; DICTO: "one pilot worksheet for the Hagg sum figures to submit to OEIS eventually", "the copy and
paste type"; the cell-contact counts, which part atoms whose atom counts agree). Purpose: the terms of the cell-contact sequence of
cubic diamond, two independent ways: (1) the cell-contact rule (cc_rule.predict: layer hexagons from the walk sizes), n = 0..200;
(2) breadth-first search over exact Voronoi cells (cellcontact_counts.py), n = 0..K (from its saved output). Also the closed form
20n^2 - 10n + 6 (n >= 1) against (1) to n = 200, and the same for lonsdaleite (word h) as the second candidate. Control: the cell-contact
counts of c must differ from the bond counts A008253 from n = 1. EXACT (integers). With Claude (Anthropic). Usage: oeis_pilot_cc_diamond.py EXACTFILE"""
import sys, os, re, io, contextlib
H = os.path.dirname(os.path.abspath(__file__)); EX = sys.argv[1]; sys.argv = [sys.argv[0]]
src = open(os.path.join(H, 'cc_rule.py')).read(); g = {}
exec(src[:src.index('args = sys.argv')], g)
N = 200; c = g['predict']('c', 0, 0, N); h = g['predict']('h', 0, 0, N)
ok_form = all(c[n] == 20 * n * n - 10 * n + 6 for n in range(1, N + 1)) and c[0] == 1
txt = open(EX).read()
def exact(word):
    for ln in txt.splitlines():
        m = re.match(word + r' layer 0 lower: cells \[([0-9, ]+)\]', ln)
        if m and ',' in m.group(1): return [int(x) for x in m.group(1).replace(' ', '').strip(',').split(',')]
ec = exact('c'); eh = exact('h')
okc = ec is not None and c[:len(ec)] == ec; okh = eh is not None and h[:len(eh)] == eh
dia = [1, 4, 12, 24, 42, 64, 92, 124, 162, 204, 252]; ctrl = all(c[n] != dia[n] for n in range(1, 11))
print('c rule n = 0..30:', c[:31]); print('h rule n = 0..30:', h[:31])
print(f'c: rule = exact Voronoi BFS for n = 0..{len(ec) - 1 if ec else "?"}: {okc}; closed form 20n^2 - 10n + 6 (n >= 1) to n = {N}: {ok_form}')
print(f'h: rule = exact Voronoi BFS for n = 0..{len(eh) - 1 if eh else "?"}: {okh}; control c differs from A008253 for n = 1..10: {ctrl}')
data = []; s = ''
for v in c:
    t = (s + ', ' if s else '') + str(v)
    if len(t) > 260: break
    s = t; data.append(v)
print(f'DATA (<= 260 chars with ", "): n = 0..{len(data) - 1}, {len(s)} chars'); print(','.join(map(str, data)))
print('FINAL ok' if okc and okh and ok_form and ctrl else 'FINAL FAIL')
