# One catalogue of Goldberg's space-fillers for the Polyhedraverse / Kaleidohedra build (DICTO 1, 24 Dec 2026).
# Each entry: Goldberg's number, family (faces), name, exact corners of one member (first piece of the tiling
# certificate), the metric G of its frame, the lattice and the copies of the certificate, and the source file.
import json, os
S=os.path.expanduser('~/k-research/studies')
src=[('2026-12-05-goldberg-revisited/data/pentahedra.json',5,'Part I'),
     ('2026-12-05-goldberg-revisited/data/hexahedra.json',6,'Part II'),
     ('2026-12-11-goldberg-part3-heptahedra/data/gallery56.json',7,'Part III'),
     ('2026-12-05-goldberg-revisited/data/octahedra.json',8,'Part IV (Parts I-II run)')]
cat={}
for f,faces,part in src:
    d=json.load(open(os.path.join(S,f)))
    for sym,e in d.items():
        if not isinstance(e,dict): continue
        cd=e.get('certificate_data') or {}
        pcs=cd.get('pieces') or []
        if not pcs: continue
        if sym in cat and faces==8: continue
        cat[sym]=dict(number=sym, faces=faces, part=part, name=e.get('goldberg_name',''),
                      corners=pcs[0], metric_G=e.get('metric_G'), lattice=cd.get('lattice'),
                      copies=len(pcs), certificate=pcs, source=f)
json.dump(dict(note="Exact corners as strings (rationals); frame metric G (identity = Cartesian). Goldberg's numbering; reconstructions and misprints are marked in the papers.", shapes=[cat[k] for k in sorted(cat)]),
          open('goldberg-catalogue.json','w'),indent=1)
from collections import Counter
print(len(cat), Counter(v['faces'] for v in cat.values()), sum(1 for v in cat.values() if v['metric_G'] and v['metric_G']!=[["1","0","0"],["0","1","0"],["0","0","1"]]),'non-Cartesian')
