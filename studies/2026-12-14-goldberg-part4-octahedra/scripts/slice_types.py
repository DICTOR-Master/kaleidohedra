"""Part IV (16 Dec 2026): type of the sliced pinwheel pieces (7-XXVII, 7-XXVIII, 7-XXIX cut at |z| <= h) as a function of f, over h in
(0.05, 0.95); face tolerance 1e-4 (the 1e-7 tolerance of slice_pin.py split near-coplanar faces and gave the stray 9- and 10-faced
hulls). Float survey. With Claude (Anthropic)."""
import numpy as np
exec(open('slice_pin.py').read().split('for n, name, gold')[0].replace('np.round(eq, 7)', 'np.round(eq, 4)'))
src = open('slice_xxvii.py').read(); exec('def corners4' + src.split('def corners')[1].split('def sig')[0])
for name, cf in (('7-XXVII', lambda f: corners4(f)), ('7-XXVIII', lambda f: corners(f, 6)), ('7-XXIX', lambda f: corners(f, 3))):
    row = []
    for f in np.linspace(0.02, 0.98, 49):
        V = np.unique(np.array(cf(f), float), axis=0)
        ts = {sig(cut(V, h)).split(' ', 1)[1] for h in np.linspace(0.05, 0.95, 37)}
        row.append((round(f, 2), sorted(ts)))
    prev = None
    for f, ts in row:
        if ts != prev: print(name, 'from f =', f, ':', ts); prev = ts
