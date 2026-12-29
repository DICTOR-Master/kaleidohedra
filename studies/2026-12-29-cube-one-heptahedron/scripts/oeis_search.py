"""OEIS search of the counts of the one-type cube builds (terms only; JSON search, as in the deltahedra study).
Network requests only (run from the interface machine; the compute host is not used). Reads ../results/counts.json;
writes ../results/oeis_search.json (resumable: rerun until DONE) and ../results/oeis_summary.txt.
Two searches per sequence: from the first term, and from the second. Positive control: the squares."""
import json, os, sys, time, urllib.request, urllib.parse
HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, '..', 'results')
C = json.load(open(os.path.join(RES, 'counts.json')))
S = {'control: squares A000290': [1, 4, 9, 16, 25, 36, 49, 64, 81]}
a1 = C['a_division1']; a2 = C['a_division2_edge_2m']
S['(a) pieces 2n^3'] = a1['pieces'][:9]
S['(a) sites (n+1)^2 (4n+1)'] = a1['sites'][:9]
S['(a) division 1, corners 4n^3+9n^2+1'] = a1['corners'][:9]
S['(a) division 2 from a corner, corners'] = C['a_division2_from_corner']['corners'][:9]
S['(a) division 2, edge 2m, pieces 16m^3'] = a2['pieces']
S['(a) division 2, edge 2m, corners 20m^3+24m^2+6m+1'] = a2['corners']
S['(a) division 2, edge 2m, sites'] = a2['sites']
S['(a) pieces in layer m: 16(3m^2-3m+1)'] = [16 * (3 * m * m - 3 * m + 1) for m in range(1, 9)]
S['(a) fully symmetric divisions of the cube of edge 2m'] = C['a_symmetric_divisions_edge_2m']
for k, D in C.items():
    if k.startswith('build '):
        for f in ('pieces_open', 'pieces_filled', 'corners_open', 'corners_filled', 'sites_filled'):
            S[k[6:30] + ' | ' + f] = D[f]
path = os.path.join(RES, 'oeis_search.json')
done = json.load(open(path)) if os.path.exists(path) else {}


def q(t):
    url = 'https://oeis.org/search?fmt=json&q=' + urllib.parse.quote(','.join(map(str, t)))
    req = urllib.request.Request(url, headers={'User-Agent': 'seq-check/1.0'})
    for _ in range(3):
        try:
            d = json.load(urllib.request.urlopen(req, timeout=30))
            break
        except Exception:
            time.sleep(4)
    else:
        return None
    res = d if isinstance(d, list) else ((d or {}).get('results') or [])
    return [dict(number='A%06d' % r['number'], name=r['name'], offset=r.get('offset', ''), data=r.get('data', '')[:120]) for r in res[:6]]


t0 = time.time()
LIMIT = 100
for k, t in S.items():
    for tag, sub in (('from the first term', t[:8]), ('from the second term', t[1:8])):
        kk = k + ' | ' + tag
        if len(sub) < 4 or (kk in done and done[kk]['hits'] is not None):
            continue
        if time.time() - t0 > LIMIT:
            json.dump(done, open(path, 'w'), indent=1)
            print('PARTIAL: rerun to continue (%d searches stored)' % len(done))
            sys.exit(0)
        h = q(sub)
        done[kk] = dict(terms=sub, hits=h)
        print(kk, sub, '->', 'ERROR' if h is None else ('no hits' if not h else '; '.join(x['number'] + ' ' + x['name'][:50] for x in h[:3])), flush=True)
        json.dump(done, open(path, 'w'), indent=1)
        time.sleep(1.2)
lines = []
for kk, v in done.items():
    h = v['hits']
    lines.append('%s | %s -> %s' % (kk, ','.join(map(str, v['terms'])), 'ERROR' if h is None else ('no hits' if not h else '; '.join(x['number'] + ' ' + x['name'][:70] for x in h[:4]))))
open(os.path.join(RES, 'oeis_summary.txt'), 'w').write('\n'.join(lines) + '\n')
print('DONE %d searches, %d errors' % (len(done), sum(1 for v in done.values() if v['hits'] is None)))
