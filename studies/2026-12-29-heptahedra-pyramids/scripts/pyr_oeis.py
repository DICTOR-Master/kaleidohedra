import json, time, urllib.request, urllib.parse
S = {
 'control A000330': [1,5,14,30,55,91,140,204],
 'tri corners': [10,32,71,131,216,330,477,661],
 'tri copper': [13,38,80,143,231,348,498,685],
 'sq corners': [14,49,114,217,366,569,834,1169],
 'sq copper': [20,66,147,271,446,680,981,1357],
 'oct copper': [20,73,176,345,596,945,1408,2001],
 'oct solids (2*A005900)': [2,12,38,88,170,292,462,688],
 'oct from centre 8*A000330': [8,40,112,240,440,728,1120,1632],
 'oct corners P(2n+1)': [14,55,140,285,506,819,1240,1785],
}
def q(t):
    url = 'https://oeis.org/search?fmt=json&q=' + urllib.parse.quote(','.join(map(str, t)))
    req = urllib.request.Request(url, headers={'User-Agent': 'seq-check/1.0'})
    for _ in range(3):
        try: d = json.load(urllib.request.urlopen(req, timeout=30)); break
        except Exception as ex: err = ex; time.sleep(5)
    else: return f'ERROR {err}'
    res = d if isinstance(d, list) else ((d or {}).get('results') or [])
    return '; '.join(f"A{r['number']:06d} {r['name'][:60]}" for r in res[:4]) if res else 'no hits'
for k, t in S.items():
    for sub in (t, t[1:7]):
        print(f'{k:28s} {",".join(map(str,sub))} -> {q(sub)}', flush=True); time.sleep(2)
