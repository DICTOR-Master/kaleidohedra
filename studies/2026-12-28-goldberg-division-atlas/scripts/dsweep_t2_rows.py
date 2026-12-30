"""Drawing sweep, T2 tie (30 Dec 2026): the rows of batches B4 (Part IV, Goldberg 1981 Geom. Dedicata 11, table pp. 329-335 =
PDF pages 7-13 at 200 dpi, pages t2/g8o-NN.png) and B5 (Part V, Goldberg 1982 enneahedra pp. 300-305 = PDF pages 4-9 at 200 dpi,
t2/g9m-0N.png), for dsweep_global.py. One drawing may stand for several symbols (p. 329: one hexagonal prism for 8-I, 8-II,
8-III); each symbol is a row on that drawing.
B4 boxes: dsweep_crops.py (XMIN 0.5, YMIN 0.12; DIL 14, p. 330 DIL 8 since 8-VI-0 and 8-VII-1 touch at 14), blob count equal to
the drawing count on every page, order checked on the montages; p. 335: 8-XXXV is two views in one blob, the left (main) view
taken (x up to 905), as p5_drawcrops takes the main view. B5 boxes: p5_drawcrops.py (27 Dec), main (left) view.
Control rule (fixed before any fit): the model of the next drawing in batch order (cyclic), first symbol with a model, and if our
model has a parent, first symbol whose model has a parent; never a model congruent with ours (sorted squared distances: 8-XVI and 8-XVIII are one solid in the model file, as Goldberg gives both as F117 1214-28, 1/6 of the truncated octahedron; 9-I-3 and 9-II are one solid too), added after the first run showed two such pairs. Symbols with no model in models_t2.json get no row (listed).
Usage (compute host, cwd ~/scratch/dsweep): dsweep_t2_rows.py MODELS.json OUT.json. With Claude (Anthropic)."""
import sys, os, json
import numpy as np
def d2(P):
    P = np.asarray(P, float); D = ((P[:, None] - P[None]) ** 2).sum(-1); return np.sort(D[np.triu_indices(len(P), 1)])
MOD, OUT = sys.argv[1:3]
M = json.load(open(MOD))
B4 = [  # (page, box x0 y0 x1 y1, symbols drawn)
 (7, (684, 255, 812, 470), ['8-I', '8-II', '8-III']), (7, (685, 488, 848, 717), ['8-I-s', '8-II-s', '8-III-s']),
 (7, (685, 738, 985, 889), ['8-I-s-0', '8-II-s-0', '8-III-s-0']), (7, (685, 911, 970, 1059), ['8-I-1', '8-I-2']),
 (7, (682, 1085, 862, 1245), ['8-IV']), (7, (683, 1263, 903, 1467), ['8-V']), (7, (681, 1489, 849, 1731), ['8-VI']),
 (8, (687, 257, 817, 423), ['8-VI-0']), (8, (687, 434, 863, 647), ['8-VII-1', '8-VII-2', '8-VII-3']),
 (8, (688, 662, 856, 898), ['8-VIII']), (8, (690, 912, 908, 1098), ['8-IX']), (8, (690, 1128, 936, 1330), ['8-X']),
 (8, (691, 1355, 904, 1569), ['8-XI']), (8, (693, 1592, 822, 1716), ['8-XII']),
 (9, (685, 255, 840, 415), ['8-XIII']), (9, (686, 435, 859, 639), ['8-XIV']), (9, (686, 654, 904, 877), ['8-XV']),
 (9, (687, 890, 907, 1108), ['8-XVI']), (9, (689, 1120, 955, 1300), ['8-XVII']), (9, (689, 1315, 837, 1540), ['8-XVIII']),
 (9, (689, 1561, 915, 1729), ['8-XIX']),
 (10, (681, 256, 891, 457), ['8-XX']), (10, (678, 481, 923, 637), ['8-XXI']), (10, (679, 661, 943, 814), ['8-XXI-1']),
 (10, (678, 840, 915, 996), ['8-XXII']), (10, (677, 1020, 949, 1177), ['8-XXII-1']), (10, (677, 1196, 913, 1354), ['8-XXIII']),
 (10, (659, 1379, 929, 1534), ['8-XXIII-1']), (10, (674, 1544, 911, 1726), ['8-XXIV']),
 (11, (684, 256, 942, 461), ['8-XXV']), (11, (681, 535, 897, 763), ['8-XXVI']), (11, (686, 816, 996, 1181), ['8-XXVII']),
 (11, (689, 1237, 850, 1424), ['8-XXVII-0']), (11, (688, 1469, 916, 1727), ['8-XXVIII']),
 (12, (681, 249, 934, 449), ['8-XXIX']), (12, (682, 470, 1020, 676), ['8-XXX']), (12, (682, 696, 940, 890), ['8-XXXI']),
 (12, (684, 925, 950, 1174), ['8-XXXII']), (12, (698, 1217, 903, 1420), ['8-XXXIII']), (12, (679, 1456, 881, 1724), ['8-XXXIV']),
 (13, (682, 250, 905, 398), ['8-XXXV']), (13, (683, 421, 932, 670), ['8-XXXVI'])]
B5SYMS = ['9-I-1', '9-I-2', '9-I-3', '9-II', '9-II-0', '9-III', '9-IV', '9-V', '9-VI', '9-VII', '9-VIII', '9-IX', '9-IX-0', '9-X',
          '9-X-1', '9-X-2', '9-XI-0', '9-XI-1', '9-XI-2', '9-XII', '9-XII-0', '9-XIX', '9-XX', '9-XXI', '9-XXI-1', '9-XXII',
          '9-XXII-1', '9-XXX', '9-XVII', '9-XVIII', '9-XXIII', '9-XXIV', '9-XXV', '9-XXVI', '9-XXVII', '9-XXVIII', '9-XXIX']
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '2026-12-23-goldberg-part5-enneahedra', 'scripts',
                        'p5_drawcrops.py')).read()
g = {}; exec(src, g); C = g['C']
B5 = [(p, b, [s]) for p in sorted(C) for s, b in C[p].items()]     # all 41 drawings (9-XIII to 9-XVI serve as controls only)
rows = {}; nomodel = []
for batch, D, pagef, rowsyms in (('B4', B4, 't2/g8o-%02d.png', None), ('B5', B5, 't2/g9m-%02d.png', set(B5SYMS))):
    for k, (p, box, syms) in enumerate(D):
        for s in syms:
            if rowsyms is not None and s not in rowsyms: continue
            if s not in M: nomodel.append(s); continue
            par = bool(M[s].get("Q") or M[s].get("Qs")); w = None
            cong = lambda a, b: len(M[a]["P"]) == len(M[b]["P"]) and np.allclose(d2(M[a]["P"]), d2(M[b]["P"]), rtol=1e-6, atol=1e-9)
            for j in range(1, len(D)):
                for t in D[(k + j) % len(D)][2]:
                    if t in M and (not par or M[t].get("Q") or M[t].get("Qs")) and not cong(s, t): w = t; break
                if w: break
            rows[s] = dict(batch=batch, drawing='/'.join(syms), page=pagef % p, box=list(box), own=s, wrong=w)
missing5 = [s for s in B5SYMS if s not in rows and s not in nomodel]
rows['_note'] = dict(no_model=nomodel, b5_not_found=missing5)
json.dump(rows, open(OUT, 'w'), indent=1)
print(f'rows: B4 {sum(r["batch"] == "B4" for k, r in rows.items() if k[0] != "_")}, B5 {sum(r["batch"] == "B5" for k, r in rows.items() if k[0] != "_")}')
print('no model in the model file (no row):', ' '.join(nomodel)); print('B5 symbols with no crop:', ' '.join(missing5) or 'none')
for k, r in rows.items():
    if k[0] != '_': print(f'  {k}: page {r["page"]} box {r["box"]} control {r["wrong"]}{" (parent)" if M[k].get("Q") else ""}')
print('FINAL ok' if not missing5 and all(r['wrong'] for k, r in rows.items() if k[0] != '_') else 'FINAL FAIL')
