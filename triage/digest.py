# Daily research digest (DICTO 5 Dec 2026: "a digestive triage approach ... so nothing is wasted"; "with informed decision making at every
# stage so nothing falls by the wayside"). With Claude (Anthropic).
# Reads triage/<date>.json (each result: evidence, certainty, route A-F, destination, next action, decision, status) and checks that
# nothing fell through: every study README changed on that date must appear in some item's evidence; untriaged studies are listed first.
# Writes triage/<date>/paper.html (one-page digest) for papers/print.mjs. Routes: A next version of an existing paper; B core of a planned
# paper; C held for a future success paper; D Palomar / Lean; E app, site, aiXiv; F library or prior-art record only.
# Usage: python3 triage/digest.py 2026-12-05
import sys, os, json, glob, html, datetime
day = sys.argv[1]; R = os.path.expanduser('~/k-research'); T = os.path.join(R, 'triage')
data = json.load(open(os.path.join(T, day + '.json'))); items = data['items']
d0 = datetime.datetime.strptime(day, '%Y-%m-%d'); d1 = d0 + datetime.timedelta(days=1)
changed = []
for p in glob.glob(os.path.join(R, 'studies', '*', 'README.md')):
    t = datetime.datetime.fromtimestamp(os.path.getmtime(p))
    if d0 <= t < d1: changed.append(os.path.basename(os.path.dirname(p)))
covered = ' '.join(i['evidence'] for i in items)
untriaged = sorted(s for s in changed if s not in covered)
ROUTE = {'A': 'next version of an existing paper', 'B': 'core of a planned paper', 'C': 'held for a future success paper',
         'D': 'Palomar / Lean', 'E': 'app, site, aiXiv', 'F': 'library or prior-art record'}
dec = [i for i in items if i.get('decision')]
e = html.escape
rows = ''.join(f"<tr><td>{e(i['id'])}</td><td>{e(i['route'])}</td><td>{e(i['result'])}</td><td>{e(i['certainty'])}</td>"
               f"<td>{e(i['destination'])}</td><td>{e(i['next'])}</td><td>{e(i['status'])}</td></tr>" for i in items)
decs = ''.join(f"<li>{e(i['id'])}: {e(i['decision'])}</li>" for i in dec) or '<li>none</li>'
unt = ''.join(f'<li>{e(s)}</li>' for s in untriaged) or '<li>none: every study changed today is routed</li>'
counts = ', '.join(f"{k} {sum(1 for i in items if i['route'].startswith(k))}" for k in 'ABCDEF')
out = os.path.join(T, day); os.makedirs(out, exist_ok=True)
logo = os.path.relpath(os.path.join(R, 'papers', 'dicto-logo.png'), out)
page = f"""<!doctype html><html><head><meta charset="utf-8"><title>Research digest {day}</title>
<style>body{{font-family:'DejaVu Sans',sans-serif;font-size:7.4pt;margin:12mm 10mm}} h1{{font-size:15pt;margin:0 0 4px}}
table{{border-collapse:collapse;width:100%;table-layout:fixed}} td,th{{border:1px solid #bbb;padding:2px 4px;vertical-align:top}} th{{background:#eee}}
.logo{{position:absolute;top:10mm;right:12mm;width:16mm}} .meta{{color:#555}} ul{{margin:2px 0 6px}}</style></head><body>
<img class="logo" src="{logo}"><h1>Research digest, {day}</h1>
<p class="meta">DICTO · daily triage: every result with its evidence, certainty, best use, next action and any decision needed.
Routes: {'; '.join(f'{k} = {v}' for k, v in ROUTE.items())}. Today: {len(items)} results ({counts}).</p>
<h2 style="font-size:11pt">Not yet triaged (studies changed today without a route)</h2><ul>{unt}</ul>
<h2 style="font-size:11pt">Decisions for DICTO (by number: say no by number, the rest stand)</h2><ol>{decs}</ol>
<table><colgroup><col style='width:6%'><col style='width:5%'><col style='width:31%'><col style='width:12%'><col style='width:20%'><col style='width:16%'><col style='width:10%'></colgroup><tr><th>id</th><th>route</th><th>result</th><th>certainty</th><th>destination</th><th>next action</th><th>status</th></tr>{rows}</table>
<p class="meta">with Claude (Anthropic).</p></body></html>"""
open(os.path.join(out, 'paper.html'), 'w').write(page)
print(f'{len(items)} items; untriaged studies: {untriaged}; decisions: {len(dec)}')
print('FINAL ok' if not untriaged else 'FINAL FAIL (untriaged studies listed in the digest)')
