#!/usr/bin/env python3
# Backtrack + crosscheck (DICTO 4 Dec 2026: "backtracking and crosschecking when new discoveries happen").
# Usage: crosscheck.py "term1" "term2" ...   Lists every earlier paper, concept, name and gap in the Concordance, and every
# released paper text (papers/*/paper.html with a zenodo-state.json), that mentions any term. Output: one line per hit with the
# paper number, where, and a short context, so each hit can be judged as a possible link and checked exactly.
import json, re, sys, glob, os, html
here = os.path.dirname(os.path.abspath(__file__)); P = os.path.dirname(here)
d = json.load(open(os.path.join(here, 'concordance.json')))
terms = [t.lower() for t in sys.argv[1:]]
if not terms: sys.exit('usage: crosscheck.py term ...')
def hit(s): s = s.lower(); return [t for t in terms if t in s]
def ctx(s, t, w=90):
    i = s.lower().find(t); return re.sub(r'\s+', ' ', s[max(0, i - w):i + len(t) + w])
seen = 0
for k, v in d['papers'].items():
    h = hit(json.dumps(v, ensure_ascii=False))
    if h: print(f"#{k:>4} concordance.papers  [{', '.join(h)}]  {v.get('title','')}"); seen += 1
for c in d.get('concepts', []):
    s = json.dumps(c, ensure_ascii=False); h = hit(s)
    if h: print(f"concept {c.get('id')}  [{', '.join(h)}]  first #{c.get('first')} used {c.get('used')}"); seen += 1
for sec in ('names', 'gaps', 'strands'):
    blob = d.get(sec)
    items = blob.items() if isinstance(blob, dict) else enumerate(blob or [])
    for k, v in items:
        s = json.dumps(v, ensure_ascii=False); h = hit(s)
        if h: print(f"{sec}[{k}]  [{', '.join(h)}]  {ctx(s, h[0])[:200]}"); seen += 1
for st in glob.glob(os.path.join(P, '*/zenodo-state.json')):
    f = os.path.join(os.path.dirname(st), 'paper.html')
    if not os.path.exists(f): continue
    t = html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'<style.*?</style>', '', open(f, errors='ignore').read(), flags=re.S)))
    m = re.search(r'Paper #(\d+)', t); num = m.group(1) if m else '?'
    for tt in terms:
        n = t.lower().count(tt)
        if n: print(f"#{num:>4} text {os.path.basename(os.path.dirname(f))}: '{tt}' x{n}: …{ctx(t, tt)[:220]}…"); seen += 1
print(f"-- {seen} hits for {terms}")
