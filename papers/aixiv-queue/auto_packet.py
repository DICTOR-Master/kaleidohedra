# Build an aiXiv packet automatically from a paper's latest Zenodo version (DICTO 6 Dec 2026: the drip stalled because packets were
# hand-made; automate it). usage: auto_packet.py <paper number>; prints the packet's paper dir (relative to papers/) for aixiv_drip.py.
# Fields: title, abstract (first paragraph of the Zenodo description), DOI, licence (must be CC BY-SA 4.0), Lean repository (from the
# record's related identifiers), PDF (the record's paper PDF). Statements follow the queue rule's definition of the label; only
# ai-derived papers are built (others stop for DICTO). Credit: with Claude (Anthropic).
import json, os, re, sys, html, urllib.request
import socket
_gai = socket.getaddrinfo   # this machine has no IPv6 route; Python tries zenodo.org's IPv6 address first and stalls
socket.getaddrinfo = lambda *a, **k: [x for x in _gai(*a, **k) if x[0] == socket.AF_INET]
n = sys.argv[1]; B = os.path.expanduser('~/k-research/papers'); Q = json.load(open(f'{B}/aixiv-queue/queue.json'))
e = next(x for x in Q['queue'] if x['n'] == n)
if e['label'] != 'ai-derived': sys.exit(f'STOP: #{n} label {e["label"]}: statement needs DICTO')
rid = re.sub(r'\D', '', e['zenodo'].split('zenodo.')[-1])
def get(u): return json.load(urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'research-client'}), timeout=120))
r = get(f'https://zenodo.org/api/records/{rid}/versions/latest'); m = r['metadata']
lic = (m.get('license') or {}).get('id', '')
if lic.lower() != 'cc-by-sa-4.0': sys.exit(f'STOP: #{n} licence {lic}')
paras = [html.unescape(re.sub(r'<[^>]+>', '', p)).strip() for p in re.split(r'</p>|<br\s*/?>\s*<br\s*/?>', m['description'])]
paras = [re.sub(r'\s+', ' ', p) for p in paras if len(p) > 80]
ab = paras[0]
if len(ab) > 1500: ab = ab[:1500].rsplit('. ', 1)[0] + '.'
repos = [x['identifier'] for x in m.get('related_identifiers', []) if 'github.com' in x.get('identifier', '')]
pdfs = [f for f in r['files'] if f['key'].lower().endswith('.pdf') and 'readme' not in f['key'].lower()]
if len(pdfs) != 1: sys.exit(f'STOP: #{n} has {len(pdfs)} PDFs on Zenodo: {[f["key"] for f in pdfs]}')
d = f'aixiv-auto/{n}'; P = f'{B}/{d}/aixiv-packet'; os.makedirs(P, exist_ok=True)
data = urllib.request.urlopen(urllib.request.Request(pdfs[0]['links']['self'], headers={'User-Agent': 'research-client'}), timeout=300).read()
if len(data) != pdfs[0]['size']: sys.exit(f'STOP: #{n} PDF size {len(data)} != {pdfs[0]["size"]}')
open(f'{P}/{pdfs[0]["key"]}', 'wb').write(data)
leanrepos = [u for u in repos if 'lean' in u.split('github.com/')[1].split('/')[1].lower()]
lean = bool(leanrepos)                     # Lean claimed only when a linked repository is a Lean repository
repos = leanrepos + [u for u in repos if u not in leanrepos]
cats = e['categories'] if isinstance(e['categories'], list) else json.loads(e['categories'].replace("'", '"'))   # 16 Dec: the queue now stores lists
f = {'title': m['title'], 'authors': 'DICTO', 'abstract': ab, 'primary_category': cats[0],
     'categories': cats, 'license': 'CC BY-SA 4.0', 'ai_contribution': 'ai-derived',
     'ai_models': 'Claude Code (Opus)',
     'ai_statement': "DICTO directed the work: the questions, the constructions he proposed and the names are his. Proofs, exact computations" + (", the Lean formalisation" if lean else "") + " and drafting were done with Claude (Anthropic). Results due to others are credited in the paper.",
     'process_summary': f"DICTO posed the questions; the results were computed exactly and checked as described in the paper{' and in part machine-checked in Lean 4' if lean else ''}. Published on Zenodo {m.get('publication_date', '')}.",
     'verification_notes': 'Exact checks as described in the paper' + ('; Lean 4 files with Mathlib in the linked repository' if lean else '') + ('; scripts and data in the linked study folder' if any('/studies/' in u for u in repos) else '') + '.',
     'external_url': 'https://doi.org/' + r['conceptdoi'],
     'comments': f"Paper #{n} of DICTO's series; version {m.get('version', '')} of Zenodo concept {r['conceptdoi']}."}
if repos:   # aiXiv takes only https://github.com/owner/repo; the exact tree or study link goes in the comments
    f['repo_url'] = 'https://github.com/' + '/'.join(repos[0].split('github.com/')[1].split('/')[:2])
    if repos[0].rstrip('/') != f['repo_url']: f['comments'] += ' Code: ' + repos[0]
if e.get('lean_repo') and not lean:   # registered Lean repository, when the Zenodo version predates its link
    f['repo_url'] = e['lean_repo']
    for k, s in (('ai_statement', (" and drafting", ", the Lean formalisation and drafting")), ('process_summary', (" as described in the paper", " as described in the paper and in part machine-checked in Lean 4")), ('verification_notes', ("as described in the paper", "as described in the paper; Lean 4 files with Mathlib in the linked repository"))):
        if s[1] not in f[k]: f[k] = f[k].replace(s[0], s[1], 1)
if str(e.get('palomar', '')).startswith('PALOMAR-'):   # DICTO 1 Jan 2027 (option 2): the aiXiv post names the registered Palomar entry
    f['comments'] = f['comments'].rstrip('.') + '.'
    f['comments'] += f" Lean proofs registered in the Palomar registry as entry {e['palomar']}."
    f['verification_notes'] = f['verification_notes'].rstrip('.') + f"; registered Palomar entry {e['palomar']}."
json.dump({'pdf': pdfs[0]['key'], 'fields': f}, open(f'{P}/fields.json', 'w'), indent=1, ensure_ascii=False)
print(d)
