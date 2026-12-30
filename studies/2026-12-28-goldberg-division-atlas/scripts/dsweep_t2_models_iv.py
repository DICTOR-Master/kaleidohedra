"""Drawing sweep, T2 tie follow-up (30 Dec 2026): the twelve Part IV rows that had no model in the fitter file (8-II-s, 8-III-s,
8-II-s-0, 8-III-s-0, 8-XIV, 8-XV, 8-XVII, 8-XX, 8-XXVII, 8-XXVII-0, 8-XXVIII, 8-XXX), put in fitter form. Nothing is rebuilt: the
pieces are the exact members of the Part IV gallery (fig_p4_gallery.py, which takes each from octahedra_cat.py / exact_hexprisms.py
/ x30_build.py and checks 8 faces and Goldberg's printed edge count and formula; the same check is repeated here). 8-XXVII is
the drawn reading, the hexagonal sixth (atlas README, famfit 30 Dec): 7-XXIX (exact_slice25_26.py, f = 1/4, the example value of
exact_xxvii0.py and octahedra_cat.g8_XXVII_0) cut by the regular hexagonal prism of inradius 1/2, checked F8 E17 341-1(10); the
gallery's TO sixth (the Lean reading) is not used. 8-XXX: gallery frame (x/L, y/sqrt3, z) mapped to true shape at L = 3, as the
gallery draws it. Parents (exact, same frame), where the construction names one: 8-II-s, 8-III-s (and -0) the hexagonal prism
|z| <= 1 over their hexagon (exact_hexprisms.py); 8-XV, 8-XVII the square honeycomb cell H = t = 1/2 (exact_parts.py); 8-XX the
trapezoidal cell 12-V of exact_xx.py (the same half-spaces without the cut x <= 0); 8-XXVIII the type-2 pentagonal prism of
exact_xxviii.py; 8-XXVII the triangular prism (circumradius 1, |z| <= 1) and the hexagonal prism of inradius 1/2 (both drawn
dashed, two parents, key Qs); 8-XXX the hexagonal prism (side 1, 0 <= x <= 3) whose quarter it is. 8-XIV and 8-XXVII-0: no parent.
Usage (compute host, cwd ~/scratch/dsweep, RENDER_CLEO set): dsweep_t2_models_iv.py IN.json OUT.json STUDIES_DIR. With Claude (Anthropic)."""
import sys, os, io, contextlib, json
import numpy as np
IN, OUT, STUD = sys.argv[1:4]; STUD = os.path.abspath(STUD); OUT = os.path.abspath(OUT); IN = os.path.abspath(IN)
here4 = os.path.join(STUD, '2026-12-14-goldberg-part4-octahedra', 'scripts')
sys.path.insert(0, here4); sys.path.insert(0, os.path.join(STUD, '2026-12-05-goldberg-revisited', 'scripts'))
src = open(os.path.join(here4, 'fig_p4_gallery.py')).read(); src = src[:src.index('for sym, fn in CAT:')]
g = {'__name__': 'gal', '__file__': os.path.join(here4, 'fig_p4_gallery.py')}
sys.argv = [sys.argv[0], os.devnull, os.path.join(here4, '..', 'README.md')]
cwd = os.getcwd(); os.chdir(here4)
with contextlib.redirect_stdout(io.StringIO()): exec(compile(src, 'fig_p4_gallery.py', 'exec'), g)
os.chdir(cwd)
C, CAT, combin, GOLD = g['C'], dict(g['CAT']), g['combin'], g['GOLD']
Fr = g['Fr']; Q = C.Q; Q3, Z, R3 = C.Q3, C.Z, C.R3
fl = lambda P: np.array([[float(x) for x in p] for p in P])
M = json.load(open(IN)); ok = True
SYMS = ['8-II-s', '8-III-s', '8-II-s-0', '8-III-s-0', '8-XIV', '8-XV', '8-XVII', '8-XX', '8-XXVII', '8-XXVII-0', '8-XXVIII', '8-XXX']
# 8-XXVII, the hexagonal sixth (exact_xxvii0.py's piece A at f = 1/4)
hexH = [((Q3(1), Z, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), R3, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), -R3, Z), Q3(Fr(1, 2)))]
H27 = Q['hull_H'](Q['corners'](Q3(Fr(1, 4)), 3)) + hexH
PIECE = {s: CAT[s]() for s in SYMS if s != '8-XXVII'}; PIECE['8-XXVII'] = Q['polytope'](H27)
# parents
gx = g['_g']
def hexprism(Hx):
    if gx['area2'](Hx).sign() < 0: Hx = Hx[::-1]
    return gx['polytope'](gx['prism_H'](Hx, 1))
PAR = {'8-II-s': [hexprism(g['_H2s'])], '8-II-s-0': [hexprism(g['_H2s'])], '8-III-s': [hexprism(g['_H3s'])], '8-III-s-0': [hexprism(g['_H3s'])],
       '8-XV': [C.polyF(C._SQ)], '8-XVII': [C.polyF(C._SQ)]}
def xx_cell(c=Fr(3, 2), gg=Fr(1, 2), T=Fr(2), B=Fr(2), k=Fr(1, 3), kk=Fr(1, 3)):   # octahedra_cat.g8_XX without the cut x <= 0
    A = (0, (c * c - gg * gg) / 4); K = [(-c, Fr(1)), (c, Fr(1)), (gg, Fr(-1)), (-gg, Fr(-1))]
    H = [((0, 1, 0), Fr(1)), ((0, -1, 0), Fr(1))]
    for P, Qp in [(K[0], K[3]), (K[1], K[2])]:
        n = (Qp[1] - P[1], -(Qp[0] - P[0]), 0); d = n[0] * P[0] + n[1] * P[1]
        if 0 > d: n, d = tuple(-x for x in n), -d
        H.append((n, d))
    for Kp in K:
        w = (A[0] - Kp[0], A[1] - Kp[1]); kd = w[0] * Kp[0] + w[1] * Kp[1]
        H.append(((-k * w[0], -k * w[1], 1), T - k * kd)); H.append(((-kk * w[0], -kk * w[1], -1), B - kk * kd))
    return C.polyF(C.Hs(H))
def xxviii_prism():                       # octahedra_cat.g8_XXVIII without the cut
    P, h = [(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)], 8
    return [(Fr(x), Fr(y), Fr(z)) for x, y in P for z in (0, h)]
PAR['8-XX'] = [xx_cell()]; PAR['8-XXVIII'] = [xxviii_prism()]
tri = [(Q3(1), Z), (Q3(Fr(-1, 2)), R3), (Q3(Fr(-1, 2)), -R3)]
PAR['8-XXVII'] = [[(x, y, Q3(s)) for x, y in tri for s in (1, -1)], Q['polytope'](hexH + [((Z, Z, Q3(1)), Q3(1)), ((Z, Z, Q3(-1)), Q3(1))])]
c = 3 ** .5 / 2
HEXP = np.array([[x, y, z] for x in (0.0, 3.0) for y, z in ((0, 1), (c, .5), (c, -.5), (0, -1), (-c, -.5), (-c, .5))])
for s in SYMS:
    P = PIECE[s]; nf, ne, fv, allv = combin(P); E0, fv0 = GOLD.get(s, (None, None))
    good = allv and nf == 8 and ne == E0 and fv == fv0; ok &= good
    Pf = fl(P); Qs = [fl(q) for q in PAR.get(s, [])]
    if s == '8-XXX': Pf = Pf @ np.diag([3.0, 3 ** .5, 1.0]); Qs = [HEXP]
    inside = True
    for q in Qs:
        from scipy.spatial import Delaunay
        inside &= bool(Delaunay(q).find_simplex(Pf, tol=1e-9).min() >= 0)
    ok &= inside
    print(f'{s}: {len(P)} corners, F{nf} E{ne} {fv}; Goldberg E{E0} {fv0} {"ok" if good else "FAIL"}; parents {len(Qs)}'
          f'{", piece inside each" if Qs else ""}{"" if inside else " NOT INSIDE"}')
    M[s] = dict(P=Pf.tolist(), Q=Qs[0].tolist() if len(Qs) == 1 else None, Qs=[q.tolist() for q in Qs] if len(Qs) > 1 else None,
                src='fig_p4_gallery.py member' + (' (8-XXVII: hexagonal sixth, exact_xxvii0.py piece A, f = 1/4)' if s == '8-XXVII' else ''))
json.dump(M, open(OUT, 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
