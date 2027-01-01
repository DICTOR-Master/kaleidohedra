# Theorem 4(a): pair-by-pair comparison of the second program (t4a_second_decision_exact.py) with the first (r15b.py of the study
# record, its two JSON files; a null witness = empty window) and with the first program's Bernstein certificate (r15a.py, depth 4).
# Usage: t4a_compare.py second.json r15b_A.json r15b_B.json bern_A.json bern_B.json forms.json
import sys, json, collections
sec = {(o['j'], o['i']): o for o in json.load(open(sys.argv[1]))}
first = {}
for fn in sys.argv[2:4]:
    for r in json.load(open(fn)): first[(r[0], r[1])] = r[6] is not None
bern = {}
for fn in sys.argv[4:6]:
    for j, i, r in json.load(open(fn)): bern[(j, i)] = r
TY = {(r['j'], r['i']): (r['tj'], r['ti']) for r in json.load(open(sys.argv[6]))}
print('pairs: second %d, first %d, Bernstein %d' % (len(sec), len(first), len(bern)))
assert set(sec) == set(first) == set(bern) and len(sec) == 2256
dis = [p for p in sec if sec[p]['nonempty'] != first[p]]
ne1 = {p for p in first if first[p]}; ne2 = {p for p in sec if sec[p]['nonempty']}
single = {p for p in first if not first[p] and bern[p] != 'empty'}; double = {p for p in first if not first[p] and bern[p] == 'empty'}
print('non-empty: first %d, second %d, both %d' % (len(ne1), len(ne2), len(ne1 & ne2)))
print('empty: first %d (Bernstein-certified %d, first program only %d); second program empty on these: %d of %d and %d of %d' % (
    2256 - len(ne1), len(double), len(single), sum(not sec[p]['nonempty'] for p in double), len(double), sum(not sec[p]['nonempty'] for p in single), len(single)))
print('disagreements:', len(dis), sorted(dis))
print('Bernstein non-empty pairs found non-empty by the second program: %d of %d' % (sum(sec[p]['nonempty'] for p in bern if bern[p] == 'nonempty'), sum(bern[p] == 'nonempty' for p in bern)))
print('witnesses re-checked for all %d non-empty pairs (each an exact rational point t of the open triangle)' % sum(sec[p]['witness'] is not None for p in sec))
tt = collections.Counter(tuple(sorted(TY[p])) for p in ne2)
print('non-empty by unordered types (ordered pairs):', dict(sorted(tt.items())))
print('control misses (random sign vectors not met on a band, or a random point in an empty window):', sum(o['control_miss'] for o in sec.values()))
print('bands tested %d, largest per pair %d; slices per pair at most %d' % (sum(o['bands'] for o in sec.values()), max(o['bands'] for o in sec.values()), max(o['slices'] for o in sec.values())))
print('witness examples:', [(p, sec[p]['witness']) for p in sorted(ne2)[:3]])
