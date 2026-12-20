# OEIS search of the whole-shell R1 terms (21 Dec 2026). Sends the terms only. Windows of 8 terms from term 1 and term 3, with offset 0
# (list starts at whole shell 0) and offset 1 (starts at whole shell 1); raw, divided by each symmetry factor 3, 4, 6, 12, 60 that divides
# every term sent, and first differences. Records every query and the number of hits; hits listed.
import json, subprocess, time, re, sys
res = json.load(open('../results/whole_shells_R1.json')); out = []; seen = set()
for nm, R in res.items():
    a = R['whole_R1']
    for off in (0, 1):
        s = a[off:]
        for start in (0, 2):                         # term 1, term 3
            w = s[start:start + 8]
            variants = [('raw', w)] + [(f'/{f}', [x // f for x in w]) for f in (3, 4, 6, 12, 60) if all(x % f == 0 for x in w)]
            d = [y - x for x, y in zip(s, s[1:])][start:start + 8]; variants.append(('diff', d))
            for lab, v in variants:
                q = ','.join(map(str, v))
                if q in seen: continue
                seen.add(q)
                r = subprocess.run(['curl', '-s', '-4', f'https://oeis.org/search?q={q}&fmt=short'], capture_output=True, text=True).stdout
                m = re.search(r'Showing \d+-\d+ of (\d+)|Found (\d+) result', r)
                nores = ('No results' in r) or ('Sorry, but the terms do not match' in r)
                hits = re.findall(r'A\d{6}', r)
                cnt = 0 if nores else (int(next(g for g in m.groups() if g)) if m else -1)
                out.append(dict(solid=nm, offset=off, start_term=start + 1, variant=lab, query=q, results=cnt, ids=sorted(set(hits))[:10]))
                print(nm, off, start + 1, lab, q, '->', cnt, sorted(set(hits))[:5], flush=True); time.sleep(1.5)
json.dump(out, open('../results/oeis_search.json', 'w'), indent=1)
