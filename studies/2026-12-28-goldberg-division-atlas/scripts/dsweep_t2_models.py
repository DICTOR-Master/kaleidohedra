"""Drawing sweep, T2 tie (30 Dec 2026): the model file for B4/B5 = models.json (dsweep_models.py) with the Part V parents that
Goldberg draws on p. 301 (and 9-XII, 9-XII-0 in the rhombic cell) added. Nothing is rebuilt: piece and parent come together from
p5_inparent.py (exact, enneahedra_cat.py; its checks: the piece's row as Goldberg prints it, every piece corner inside the
parent). The piece replaces the models.json piece only if the two are congruent (sorted squared pairwise distances equal to
1e-9 relative), so the sweep fits the same solid it fitted before, now with its parent in the same frame.
Usage (compute host, cwd ~/scratch/dsweep): dsweep_t2_models.py models.json OUT.json STUDIES_DIR. With Claude (Anthropic)."""
import sys, os, io, json, contextlib
import numpy as np
IN, OUT, STUD = sys.argv[1:4]
M = json.load(open(IN))
here5 = os.path.join(STUD, '2026-12-23-goldberg-part5-enneahedra', 'scripts')
src = open(os.path.join(here5, 'p5_inparent.py')).read()
src = src[:src.index('allok = True; rows = []')]
g = {'__name__': 'inparent', '__file__': os.path.join(here5, 'p5_inparent.py')}
sys.argv = [sys.argv[0], os.devnull]
with contextlib.redirect_stdout(io.StringIO()): exec(compile(src, 'p5_inparent.py', 'exec'), g)
ok = True
def d2(P):
    P = np.asarray(P, float); D = ((P[:, None] - P[None]) ** 2).sum(-1); return np.sort(D[np.triu_indices(len(P), 1)])
for sym, pn in g['PAR'].items():
    Vq, Hq = g['STORE'][sym]; s = g['sig'](Vq, Hq); E0, f0 = g['TABLE'][sym]; row_ok = s == f'F9 E{E0} {f0}'
    Vp = g['polyF'](g['G'][pn]); Hp = g['hullH'](Vp)
    inside = all(all(sum(a * b for a, b in zip(n, v)) <= d for n, d in Hp) for v in Vq)
    P = np.array([[float(x) for x in v] for v in Vq]); Q = np.array([[float(x) for x in v] for v in Vp])
    a, b = d2(P), d2(M[sym]['P']); cong = len(a) == len(b) and np.allclose(a, b, rtol=1e-9, atol=1e-9 * a.max())
    print(f'{sym}: {s} (Goldberg E{E0} {f0}) {"ok" if row_ok else "FAIL"}; {"inside parent" if inside else "NOT INSIDE"}; '
          f'{"congruent with models.json" if cong else "NOT congruent with models.json"}; parent {pn}, {len(Q)} corners')
    ok &= row_ok and inside and cong
    if row_ok and inside and cong:
        M[sym] = dict(P=P.tolist(), Q=Q.tolist(), src=f'p5_inparent.py (piece and parent {pn}, exact, one frame)')
json.dump(M, open(OUT, 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
