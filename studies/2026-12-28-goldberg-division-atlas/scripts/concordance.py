"""The Goldberg concordance (DICTO 28 Dec 2026): one record per Goldberg symbol, the working tool for his papers and the base of the
final connecting paper. Seeded from the earlier parts' own outputs (read-only): constructions (galleries of Parts II-VI and
Part VII notes), printed rows (targets.py), Lean space-filling theorems (the Part III-VI Lean modules, by theorem name), parent and
fraction parsed from the construction, siblings = other symbols with the same parent. Writes ../goldberg-concordance.json and a
short summary. Fields left empty are open work, listed at the end. With Claude (Anthropic)."""
import json, re, os, glob, collections, sys
HERE = os.path.dirname(os.path.abspath(__file__)); S = os.path.join(HERE, '..', '..'); sys.path.insert(0, HERE); import targets
C = json.load(open(os.path.join(HERE, '..', 'results', 'constructions_seed.json')))
P7 = {'12-I': 'pencil cube (Goldberg 1981d; row corrected to 10, 0; Fig. 6 matched 28 Dec at 1.92 px)', '12-II': 'rectangular honeycomb cell',
      '12-II-0': 'rectangular honeycomb cell, reduced', '12-III': 'rhombic honeycomb cell', '12-III-0': 'rhombic honeycomb cell, reduced',
      '12-IV': 'rhombic dodecahedron type = four-zone dodecahedron (Goldberg 1981d: the regular RD is a special case of 12-IV); Fig. 6 member: one zone lengthened, hexagonal prism with rhombic caps, matched 28 Dec at 1.97 px (DICTO: perfect hexagon version)', '12-V': 'trapezoidal honeycomb cell', '12-V-0': 'trapezoidal honeycomb cell, reduced',
      '12-VI': 'double bee-cell (bee-cell hexagonal prism capped both ends; the trapezo-rhombic dodecahedron is its member d = L/2)', '12-VI-0': 'reduced double bee-cell (Goldberg: reduced trapezo-rhombic dodecahedron)',
      '12-VII': 'symmetrical parallelogram honeycomb cell', '12-VII-0': 'reduced symmetrical parallelogram honeycomb cell',
      '12-VIII': '1/2 truncated octahedron', '12-IX': '1/3 16-I', '12-X': 'four 7-XXIX-1 (modified Type 3 hexagonal prism)',
      '12-X-0': 'four 7-XXIX (reduced modified Type 3 hexagonal prism)'}
for k, v in P7.items(): C.setdefault(k, ['VII', v])
D67 = json.load(open(os.path.join(HERE, '..', 'results', 'descriptions_5to7.json')))   # Goldberg's captions, Parts I-III scripts
for k, v in D67.items():
    if k in C and not isinstance(C[k][1], str) or k not in C or str(C[k][1]).startswith('{'): C[k] = [C.get(k, ['II' if k.startswith('6') else 'III'])[0], v]
T = targets.load()
_OUT = os.path.join(HERE, '..', 'goldberg-concordance.json')
if os.path.exists(_OUT) and '--reseed' not in sys.argv:
    sys.exit('goldberg-concordance.json exists and holds hand-entered notes and Lean results (29 Dec); '
             'reseeding would erase them. Edit rows in place; pass --reseed only to rebuild from scratch.')
lean = {}
for f in glob.glob(os.path.join(S, '2026-12-*goldberg*', 'lean', '*.lean')):
    part = re.search(r'part(\d)', f); part = {'3': 'III', '4': 'IV', '5': 'V', '6': 'VI'}.get(part.group(1)) if part else '?'
    for m in re.finditer(r'theorem (goldberg(\d+)([IVXL]+)(\d*)_fillsSpace)', open(f).read()):
        sym = f'{m.group(2)}-{m.group(3)}' + (f'-{m.group(4)}' if m.group(4) else '')
        lean.setdefault(sym, f'{m.group(1)} ({os.path.basename(f)})')
def parent(desc):
    m = re.match(r'\s*(1/\d+|\d+/\d+)\s+(?:of\s+)?(?:the\s+)?(.*)', desc)
    if m: return m.group(1), m.group(2).strip()
    m = re.search(r'(1/\d+|\d+/\d+) of (?:an? |the )?([^,;.(]+)', desc)
    if m: return m.group(1), m.group(2).strip()
    m = re.search(r'join of two ([0-9]+-[IVXL]+(?:-[0-9])?)', desc)
    if m: return '2x', m.group(1)
    m = re.match(r'\s*(two|four|six)\s+(.*)', desc)
    if m: return {'two': '2x', 'four': '4x', 'six': '6x'}[m.group(1)], m.group(2).strip()
    return None, None
# 28 Dec caption scan: 7-VI to 7-IX carried certificate data in place of a caption; Goldberg 1978 (heptahedra, p. 3) gives them:
FIX = {f'7-{r}': f'Pentagonal prism (right or inclined), 15 edges, based on pentagon of Type {t} ({who}) [Goldberg 1978]'
       for r, t, who in (('VI', 6, 'R. B. Kershner'), ('VII', 7, 'R. B. Kershner'), ('VIII', 8, 'R. B. Kershner'), ('IX', 9, 'Richard E. James, III'))}
rec = {}
for sym, (part, desc) in C.items():
    if sym in FIX or not isinstance(desc, str) or desc.lstrip().startswith('{'): desc = FIX.get(sym, desc if isinstance(desc, str) else '')
    fr, par = parent(desc)
    rec[sym] = dict(symbol=sym, part=part, construction=desc, fraction=fr, parent=par, printed=T.get(sym), lean=lean.get(sym))
sib = collections.defaultdict(list)
for r in rec.values():
    if r['parent']: sib[r['parent'].lower().split(' (')[0]].append(r['symbol'])
for r in rec.values():
    r['siblings'] = [s for s in sib.get((r['parent'] or '').lower().split(' (')[0], []) if s != r['symbol']]
json.dump(rec, open(os.path.join(HERE, '..', 'goldberg-concordance.json'), 'w'), indent=1, ensure_ascii=False)
n = len(rec); print(f'{n} symbols; with parent {sum(1 for r in rec.values() if r["parent"])}; printed row {sum(1 for r in rec.values() if r["printed"])}; '
      f'Lean theorem by name {sum(1 for r in rec.values() if r["lean"])}')
print('parents shared by 3 or more symbols:', {p: len(v) for p, v in sib.items() if len(v) >= 3})
print('Part VII:', {k: (rec[k]['parent'], rec[k]['siblings'][:6]) for k in P7 if rec[k]['parent']})
