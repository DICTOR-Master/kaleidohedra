# oeis_search.py (29 Dec 2026): OEIS search of the 4D growth sequences (network only: one curl per query, run on the interface machine).
# PURPOSE: Question 3 of the tie "heptahedra growth in four dimensions". Terms from results/growth_summary.json.
# usage: python3 oeis_search.py ../results/growth_summary.json ../results/oeis_search.json
import sys, json, subprocess, time
S = json.load(open(sys.argv[1]))
queries = [('CONTROL square pyramidal numbers', [1, 5, 14, 30, 55, 91, 140, 204])]
for p in ['5-cell', '16-cell', '600-cell', 'tesseract', '120-cell']:      # the 24-cell's terms equal the tesseract's
    q = S[p]['sequences']
    queries += [(p + ': pieces per whole shell', q['pieces']), (p + ': pieces in all', q['pieces in all']),
                (p + ': corners of whole shell', q['corners of whole shell']), (p + ': corners of the filled build', q['corners of the filled build']),
                (p + ': corners on the scaled polytope (skin)', S[p]['skin'])]
from math import gcd
from functools import reduce
extra = []
for label, terms in queries[1:]:
    g = reduce(gcd, terms)
    if g > 1: extra.append((label + f', divided by {g}', [x // g for x in terms]))
    if 'corners of' in label:
        t1 = terms[1:]; g1 = reduce(gcd, t1)
        extra.append((label + ', from shell 1', t1))
        if g1 > 1: extra.append((label + f', from shell 1, divided by {g1}', [x // g1 for x in t1]))
queries += extra
out = []
for label, terms in queries:
    t = terms[:8] if len(terms) >= 8 else terms
    url = 'https://oeis.org/search?fmt=json&q=' + ','.join(map(str, t))
    r = subprocess.run(['curl', '-s', '-m', '40', '-A', 'curl', url], capture_output=True, text=True)
    try:
        js = json.loads(r.stdout)
        res = [] if js is None else (js if isinstance(js, list) else (js.get('results') or []))      # null = no entry
        hits = [{'A': 'A%06d' % x['number'], 'name': x['name'][:110]} for x in (res or [])[:5]]
        n = len(res or [])
    except Exception as e:
        hits = None; n = 'ERROR ' + str(e)[:80] + ' ' + r.stdout[:80]
    out.append({'sequence': label, 'terms sent': t, 'results': n, 'first hits': hits})
    print(label, t, '->', n, hits, flush=True)
    time.sleep(1)
json.dump({'date': '2026-12-29', 'searches': out}, open(sys.argv[2], 'w'), indent=1)
