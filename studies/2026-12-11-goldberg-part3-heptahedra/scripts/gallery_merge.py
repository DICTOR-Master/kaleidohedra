# Merge (this Part's pieces take precedence: 7-X and 7-X-0 are the type-3 halves of Goldberg's drawings) the 5 Dec study's exact heptahedra with data/gallery_supplement.json into data/gallery56.json, in the order of
# Goldberg's table (data/table.json), names from the table. Input to render_pentahedra.py: TITLE="Goldberg's 56 space-filling heptahedra
# (1978), rebuilt exactly" EXPECT=56 PREFIX=7- COLS=8 render_pentahedra.py data/gallery56.json RENDER-goldberg-56-heptahedra-8col.png LOGO RENDER_CLEO. MARKS=data/gallery_marks.json (27 Dec 2026: reconstructions blue, readings violet) -> RENDER-goldberg-56-heptahedra-8col-marked.png.
# With Claude (Anthropic).
import json, os
H = os.path.expanduser('~/k-research/studies')
rows = json.load(open(f'{H}/2026-12-11-goldberg-part3-heptahedra/data/table.json'))['rows']
d5 = json.load(open(f'{H}/2026-12-05-goldberg-revisited/data/heptahedra.json'))
sup = json.load(open(f'{H}/2026-12-11-goldberg-part3-heptahedra/data/gallery_supplement.json'))
out = {}
for r in rows:
    s = r['sym']; e = sup[s] if s in sup else d5.get(s) if s in d5 and isinstance(d5[s], dict) and 'certificate_data' in d5[s] else sup.get(s)
    if e is None: print('MISSING', s); continue
    out[s] = {'metric_G': e['metric_G'], 'certificate_data': {'pieces': [e['certificate_data']['pieces'][0]]}, 'goldberg_name': r['name']}
json.dump(out, open(f'{H}/2026-12-11-goldberg-part3-heptahedra/data/gallery56.json', 'w'))
print('pieces', len(out)); print('FINAL ok' if len(out) == 56 else 'FINAL FAIL')
