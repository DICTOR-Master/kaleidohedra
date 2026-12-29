"""OEIS search of the deltahedron-build sequences (terms only; JSON search, as scripts/pyr_oeis.py of the pyramids study).
Network requests only (run from the interface machine; the compute host is not used).  Reads ../results/counts.json and
geometry.json; writes ../results/oeis_search.json (resumable: rerun until DONE) and oeis_summary.txt.
Two searches per sequence: 8 terms from n = 0, and terms n = 1..7.  Positive control: the squares."""
import json, os, sys, time, urllib.request, urllib.parse
HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, '..', 'results')
C = json.load(open(os.path.join(RES, 'counts.json')))
G = json.load(open(os.path.join(RES, 'geometry.json')))
S = {'control: squares A000290': [1, 4, 9, 16, 25, 36, 49, 64, 81]}
for nm, D in C.items():
    if nm.startswith('_'):
        continue
    S[nm + ' | pieces per whole shell'] = D['pieces_per_whole_shell'][:9]
    S[nm + ' | pieces, filled build'] = D['pieces_filled_build'][:9]
    S[nm + ' | corners per whole shell'] = D['corners_per_whole_shell'][:9]
    S[nm + ' | corners, filled build'] = D['corners_filled_build'][:9]
    S[nm + ' | distinct distances per whole shell'] = G[nm]['distinct_distances_per_whole_shell'][:9]
S['shape count 2(n+1)^2 (J51 end faces)'] = [2 * (n + 1) ** 2 for n in range(9)]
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
    for tag, sub in (('from n=0', t[:8]), ('n=1..7', t[1:8])):
        kk = k + ' | ' + tag
        if kk in done and done[kk]['hits'] is not None:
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
