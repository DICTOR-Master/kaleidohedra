"""OEIS re-search before the worksheets (24 Dec 2026, read-only). Purpose: each of the six cell-contact sequences is still not in
the OEIS: first 8 terms from n = 0 and from n = 1, via the OEIS JSON search, generic client name. Usage: oeis_search_recheck.py"""
import json, time, datetime, urllib.request, urllib.parse
SEQ = {'2H lonsdaleite': [1,11,41,95,173,275,401,551,725], '4H hexagonal atoms': [1,13,51,124,227,361,525,724,953],
       '4H cubic atoms': [1,14,53,125,227,362,527,725,953], '6H hexagonal atoms': [1,13,54,130,245,401,581,793,1051],
       '6H cubic atoms bonded to h': [1,14,58,135,247,401,581,794,1054], '6H cubic atoms bonded to c': [1,16,58,137,256,394,581,808,1042]}
def q(terms):
    url = 'https://oeis.org/search?fmt=json&q=' + urllib.parse.quote(','.join(map(str, terms)))
    d = json.load(urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'seq-check/1.0'}), timeout=30))
    res = d if isinstance(d, list) else ((d or {}).get('results') or [])
    return ', '.join(f"A{r['number']:06d} {r['name'][:60]}" for r in res[:5]) if res else 'no hits'
print('searched', datetime.datetime.now().strftime('%d %b %Y %H:%M'))
for name, s in SEQ.items():
    for st in (0, 1):
        t = s[st:st + 8]; print(f'{name:28s} from n={st}: {",".join(map(str, t))} -> {q(t)}', flush=True); time.sleep(2)
