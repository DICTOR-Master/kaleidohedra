# OEIS search of every sequence in oeis_queries.json (written by closed_forms.py): https://oeis.org/search?q=<terms>&fmt=json
# (generic client, no personal details). Usage: python3 oeis_search.py START END -> appends to oeis_search.jsonl
import json, sys, time, urllib.request
Q = json.load(open('oeis_queries.json')); a, b = int(sys.argv[1]), int(sys.argv[2])
with open('oeis_search.jsonl', 'a') as out:
    for i in range(a, min(b, len(Q))):
        name, terms = Q[i]; q = ",".join(str(t) for t in terms); url = "https://oeis.org/search?q=" + q + "&fmt=json"
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'python-urllib (sequence lookup)'})
            raw = urllib.request.urlopen(req, timeout=30).read().decode(); js = json.loads(raw)
            res = js if isinstance(js, list) else (js or {}).get('results') or []
            hits = [dict(A="A%06d" % r['number'], name=r['name'], offset=r.get('offset'), data=r['data'][:80]) for r in res[:5]]
            rec = dict(i=i, seq=name, query=url, n_hits=len(res), hits=hits)
        except Exception as e:
            rec = dict(i=i, seq=name, query=url, error=repr(e))
        out.write(json.dumps(rec) + "\n"); out.flush()
        print(i, name, q, '->', [h['A'] for h in rec.get('hits', [])] if 'hits' in rec else rec['error'], flush=True)
        time.sleep(1.0)
