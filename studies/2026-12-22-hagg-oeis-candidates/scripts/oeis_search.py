"""OEIS search for the candidate sequences (22 Dec 2026, read-only). Purpose: is any of the #138 cell-contact sequences (shell counts,
ball counts, first differences) already in the OEIS? For each sequence: terms from n = 0 and from n = 1 (8 terms each), via the OEIS
JSON search. Generic client name. With Claude (Anthropic). Usage: oeis_search.py TERMSFILE"""
import sys, json, time, urllib.request, urllib.parse
rows = []; cur = None
for ln in open(sys.argv[1]):
    if ln.startswith('KINDS'): cur = ln.split(None, 1)[1].strip()
    elif ln.strip().startswith(('SHELL', 'BALL', 'DIFF')):
        kind, terms = ln.split(); rows.append((cur, kind, [int(x) for x in terms.split(',')]))
def q(terms):
    url = 'https://oeis.org/search?fmt=json&q=' + urllib.parse.quote(','.join(map(str, terms)))
    req = urllib.request.Request(url, headers={'User-Agent': 'seq-check/1.0'})
    for _ in range(3):
        try:
            d = json.load(urllib.request.urlopen(req, timeout=30)); break
        except Exception as ex: err = ex; time.sleep(5)
    else: return f'ERROR {err}'
    res = d if isinstance(d, list) else ((d or {}).get('results') or [])
    return ', '.join(f"A{r['number']:06d} {r['name'][:70]}" for r in res[:5]) if res else 'no hits'
for who, kind, s in rows:
    for start in (0, 1):
        t = s[start:start + 8]
        print(f'{who:16s} {kind:5s} from n={start}: {",".join(map(str, t))} -> {q(t)}', flush=True); time.sleep(2)
