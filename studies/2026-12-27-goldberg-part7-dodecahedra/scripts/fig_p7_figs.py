"""Part VII (30 Dec 2026): the two figures of the paper, drawn from the exact models of this study's build scripts.
  gallery  - Figure 6: the sixteen dodecahedra of Goldberg's 1981 table rebuilt exactly, one member of each construction (the members
             of Section 4), in the house style of Parts IV to VI (figs_part2_common.py of the 5 Dec study: render_cleo renderer,
             best_view, panel, sheet with the DICTO mark); tan where the overlay on Goldberg's drawing agrees line for line (Section
             4.9, Table 2), pink where it is close or not matched, grey where Goldberg gives no drawing (12-X-0). Labels: Goldberg's numeral, a short form of his
             description, the face-vertex formula of the solid.
  parents  - Figure 7: the parents, see-through, with the pieces in colour: the truncated octahedron with the 12-VIII cut (plane
             -x/4 + y = 0 through the 4-fold axis z, t = 1/4, the drawn member), 16-I with the three 12-IX wedges (t = 1/6, the
             3-fold axis (1, 1, 1)), and 12-X-0 as the union of four 7-XXIX (Part V pinunions9.tri_cluster, f = 1/4, pieces 0, 6,
             54, 60). Left: the parent as glass with one piece (tan); right: all pieces pulled apart.
Models (exact, Fractions), each taken from the script that checks it: p7_rowcheck.py (pencil cube 12-I and Goldberg's printed rows,
read from the scan), p7_honeycomb.cell (12-II, -II-0, -III, -III-0, -VII, -VII-0), Part IV exact_xx.cell via p7_v.py (12-V, -V-0),
p7_vi.solid (12-VI, -VI-0), p7_viii.half (12-VIII), Part IV exact_16i H16 + wedge via p7_ix.py (12-IX), p7_x.solid (12-X, -X-0);
12-IV the rhombic dodecahedron (corners (+-1, +-1, +-1) and the permutations of (+-2, 0, 0), as the fitter's RDV) swept along the
3-fold axis (1, 1, 1) by 3/10 of it, so its zone of length sqrt3 becomes 1.3 sqrt3 (Goldberg's drawing: about 1.29; Section 4.9).
CHECKS (exact, before drawing): every piece has twelve faces and Goldberg's printed numbers of faces by sides, edges and vertices of
degree 4 and 3, except 12-I and 12-VII-0, whose printed vertex counts no polyhedron can have (Section 5): there the solid's 10, 0 and
6, 8 are asserted. Parents: each piece has its printed row (12-VIII, 12-IX) or 7 faces and 12 edges (7-XXIX, Part III's table), the
pieces are images of one another under a symmetry of the parent (point reflection; turn by 120 deg about (1, 1, 1)) or, for the four
7-XXIX, their union is convex with twelve faces, 21 edges, 66-92 (12-X-0), and the pieces' volumes add up to the parent's.
Drawing metric (floats, drawing only): 12-VI, 12-VI-0 are built on the affine-regular hexagon (1, 0), (1, 1), (0, 1), ... and drawn
on the regular hexagon of radius 3 (12-VI, L, d = 2, 1) and 2 (12-VI-0, L = d = 1); 12-X, 12-X-0 are built in the affine frame
E1 = (0, 0), E2 = (1, 0), E3 = (0, 1) and drawn with E1 E2 E3 equilateral of side 5 (L, d = 2, 1) and 3 (L = d = 1); the 7-XXIX in
the Gram metric of pinunions9. Affine maps keep faces and incidences, so the checks hold for the drawn solids.
Usage (from this scripts folder): fig_p7_figs.py gallery|parents OUT.png. Needs RENDER_CLEO and LOGO for figs_part2_common.
"FINAL ok" only if every check passes. With Claude (Anthropic)."""
import sys, os, io, contextlib, itertools
from fractions import Fraction as F
from collections import Counter
WHAT, OUT = sys.argv[1], sys.argv[2]; sys.argv = sys.argv[:1]
HERE = os.path.dirname(os.path.abspath(__file__)); os.chdir(HERE)
P4 = os.path.join(HERE, '..', '..', '2026-12-14-goldberg-part4-octahedra', 'scripts')
P5 = os.path.join(HERE, '..', '..', '2026-12-23-goldberg-part5-enneahedra', 'scripts')
P2 = os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts')
sys.path.insert(0, P4); sys.path.insert(0, P2)
def run(path, stop=None, glb=None):
    s = open(path).read(); s = s[:s.index(stop)] if stop else s; g = dict(glb or {}, __name__='p7fig', __file__=path)
    with contextlib.redirect_stdout(io.StringIO()): exec(compile(s, path, 'exec'), g)
    return g
with contextlib.redirect_stdout(io.StringIO()):
    from exact_parts import polytope, faces, volume, signature, dot
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hullH(pts):
    out = []
    for a, b, c in itertools.combinations(pts, 3):
        n = cross([b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)])
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(F(x) / g for x in n), F(d) / g)
        if key not in out: out.append(key)
    return out
def solidH(H):
    V = polytope(H); return V, faces(V, H)
def solidP(P): return solidH(hullH(sorted(set(tuple(F(x) for x in p) for p in P))))
def row(V, Fs):
    """faces by sides 8..3, vertices of degree 4, 3, edges; and the face-vertex formula"""
    E = {frozenset(e) for f in Fs for e in itertools.combinations(f, 2) if sum(1 for g in Fs if set(e) <= g) == 2}
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in Fs); dg = Counter(deg.values())
    assert set(fs) <= set(range(3, 9)) and set(dg) <= {3, 4, 5, 6}, (fs, dg)
    return tuple(fs[k] for k in (8, 7, 6, 5, 4, 3)), (dg[4], dg[3]), len(E), signature(V, Fs).split(' ', 2)[2], dg

# ---- the models, from the build scripts
RC = run('p7_rowcheck.py'); ROWS = RC['ROWS']; PENCIL = RC['P']
cell = run('p7_honeycomb.py', 'rows = {')['cell']
vi_solid = run('p7_vi.py', 'out = {}')['solid']
_g8 = run('p7_viii.py', 'AXES ='); half, TOV = _g8['half'], _g8['TO']
x_solid = run('p7_x.py', 'want =')['solid']
import exact_xx as X
_s = open(os.path.join(P4, 'exact_16i.py')).read()
G16 = {'__name__': 'p7'}
with contextlib.redirect_stdout(io.StringIO()):
    exec(_s[:_s.index("# (b) eleven-faced")].replace("H = H9 + wedge(t)", "H = None and H9 + wedge(t)").split("bk = sorted")[0], G16)
H16, wedge, vol16, V16 = G16['H16'], G16['wedge'], G16['vol16'], G16['V16']
RDV = [(F(a), F(b), F(c)) for a in (1, -1) for b in (1, -1) for c in (1, -1)] + [tuple(F(s * (i == j) * 2) for j in range(3)) for i in range(3) for s in (1, -1)]
def rd_swept(s): return RDV + [tuple(x + s for x in v) for v in RDV]
r3 = 3 ** 0.5
def hexmetric(r): return lambda p: (r * (float(p[0]) - float(p[1]) / 2), r * r3 / 2 * float(p[1]), float(p[2]))
def trimetric(s): return lambda p: (s * (float(p[0]) + float(p[1]) / 2), s * r3 / 2 * float(p[1]), float(p[2]))
q = F(1, 2)
# symbol: (short description, build -> (V, faces), drawing map or None)
GAL = [('12-I', 'pencil cube', lambda: solidP(PENCIL), None),
       ('12-II', 'rectangular honeycomb cell', lambda: solidP(cell((2, 0), (0, 1), 1, q, q)), None),
       ('12-II-0', 'reduced rectangular cell', lambda: solidP(cell((2, 0), (0, 1), 0, q, q)), None),
       ('12-III', 'rhombic honeycomb cell', lambda: solidP(cell((1, 1), (1, -1), 1, q, F(1, 3), (F(1, 3), F(1, 5)), (F(-1, 4), F(1, 6)))), None),
       ('12-III-0', 'reduced rhombic cell', lambda: solidP(cell((1, 1), (1, -1), 0, q, q, (F(1, 3), F(1, 5)), (F(1, 3), F(1, 5)))), None),
       ('12-IV', 'rhombic dodecahedron, one zone longer', lambda: solidP(rd_swept(F(3, 10))), None),
       ('12-V', 'trapezoidal honeycomb cell', lambda: solidH(X.cell(F(3, 2), q, 2, 2, F(1, 3), F(1, 3))[0]), None),
       ('12-V-0', 'reduced trapezoidal cell', lambda: solidH(X.cell(F(3, 2), q, 0, 0, F(1, 3), F(1, 3))[0]), None),
       ('12-VI', 'trapezo-rhombic dodecahedron', lambda: solidP(vi_solid(F(2), F(1))), hexmetric(3)),
       ('12-VI-0', 'reduced trapezo-rhombic', lambda: solidP(vi_solid(F(1), F(1))), hexmetric(2)),
       ('12-VII', 'parallelogram honeycomb cell', lambda: solidP(cell((2, 0), (1, 1), 1, q, q)), None),
       ('12-VII-0', 'reduced parallelogram cell', lambda: solidP(cell((2, 0), (1, 1), 0, q, q)), None),
       ('12-VIII', '1/2 truncated octahedron', lambda: solidP(half((-F(1, 4), 1, 0))), None),
       ('12-IX', '1/3 of 16-I', lambda: solidH(H16 + wedge(F(1, 6))), None),
       ('12-X', 'modified type-3 hexagonal prism', lambda: solidP(x_solid((F(1, 4), q, F(1, 4)), 2, 1)), trimetric(5)),
       ('12-X-0', 'reduced modified type-3 prism', lambda: solidP(x_solid((F(1, 4), q, F(1, 4)), 1, 1)), trimetric(3))]
CORRECTED = {'12-I': (10, 0), '12-VII-0': (6, 8)}     # Section 5: printed 2, 8 and 2, 12 are impossible
VIEW = {'12-VI': (0.5, -0.7, 0.5), '12-VI-0': (0.9, 0.1, 0.4), '12-IX': (0.3, 0.8, 0.35)}   # chosen by eye (30 Dec); others best_view
# Table 2 drawing verdicts (30 Dec 2026; README "REMAINING DRAWINGS BY THE PLAIN THREE VIEWS", "12-V and 12-VII drawings", "OLD SIX
# ROWS UNDER THE FIXED RULE" and "PICTORIAL THIRD VIEWS"): matched = overlay agrees line for line; close = outline on his lines, inner lines not;
# not matched; none = Goldberg gives no drawing
MATCH = {'12-I': 'matched', '12-II': 'matched', '12-II-0': 'matched', '12-III': 'matched', '12-III-0': 'matched',
         '12-IV': 'matched', '12-V': 'close', '12-V-0': 'close', '12-VI': 'close', '12-VI-0': 'close',
         '12-VII': 'matched', '12-VII-0': 'matched', '12-VIII': 'matched', '12-IX': 'not matched',
         '12-X': 'not matched', '12-X-0': 'none'}
def fmt_printed(f, v):
    c = lambda n: str(n) if n < 10 else f'({n})'
    fs = list(f); fs = fs[next(i for i, x in enumerate(fs) if x):]; vs = list(v); vs = vs[next(i for i, x in enumerate(vs) if x):]
    return ''.join(map(c, fs)) + '-' + ''.join(map(c, vs))

allok = True
import numpy as np
import figs_part2_common as FC
PAL, panel, best_view, sheet, explode, Mof, font = FC.PAL, FC.panel, FC.best_view, FC.sheet, FC.explode, FC.Mof, FC.font
Image, ImageDraw = FC.Image, FC.ImageDraw
def fl(V, mp=None): return np.array([mp(p) if mp else [float(x) for x in p] for p in V])

if WHAT == 'gallery':
    PINK = ((224, 158, 152), (150, 40, 35), 'drawing close or not matched (Table 2)')
    GREY = ((200, 200, 200), (90, 90, 90), 'no drawing by Goldberg')
    TONE = {'close': PINK, 'not matched': PINK, 'none': GREY}
    MARK = {'close': 'drawing close (Table 2)', 'not matched': 'drawing not matched (Table 2)', 'none': 'no drawing by Goldberg'}
    assert len(MATCH) == 16 and set(MATCH.values()) <= {'matched', 'close', 'not matched', 'none'}
    cells = []; CELL = 340; meas = ImageDraw.Draw(Image.new('RGB', (10, 10)))
    for sym, desc, build, mp in GAL:
        V, Fs = build(); fc, dv, e, form, dg = row(V, Fs)
        pf, pv, pe = ROWS[sym]; want_v = CORRECTED.get(sym, pv)
        ok = len(Fs) == 12 and fc == pf and e == pe and dv == want_v and sum(dg.values()) == len(V) and set(dg) <= {3, 4}
        ok &= form == fmt_printed(pf, want_v); allok &= ok
        print(f'{sym:9s} faces {len(Fs)} by sides {fc} (printed {pf}) edges {e} (printed {pe}) vertices 4,3 {dv} (printed {pv}'
              f'{", corrected " + str(want_v) if sym in CORRECTED else ""}) formula {form}  {"ok" if ok else "FAIL"}', flush=True)
        assert ok, sym
        Vf = fl(V, mp); ok_d = MATCH[sym] == 'matched'
        tone = np.array(PAL[0] if ok_d else np.array(TONE[MATCH[sym]][0]) / 255)
        im = panel([(Vf, tone)], FC.view(VIEW[sym]) if sym in VIEW else best_view(Vf), size=700, pad=1.08)
        f2 = form + (f' (printed {fmt_printed(pf, pv)})' if sym in CORRECTED else '')
        l1 = f'{desc} · {f2}'
        lines = [l1] if meas.textlength(l1, font=font(15)) <= CELL - 14 else [desc, f2]
        for t in lines + [m.upper() for m in MARK.values()]: assert meas.textlength(t, font=font(15)) <= CELL - 14, (sym, t)   # labels inside the cell
        cells.append((im, sym, '\n'.join(lines)) + (() if ok_d else ((MARK[MATCH[sym]], TONE[MATCH[sym]][1]),)))
    note = 'One member of each construction (Section 4); formula of the solid, faces by sides then vertices by degree.'
    sheet(cells, 4, f"Goldberg's space-filling dodecahedra (1981), rebuilt exactly: {len(cells)} symbols", cell=CELL, lab=80, out=OUT,
          note=note, key=[((201, 180, 138), (80, 80, 80), "agrees with Goldberg's drawing (Table 2)"), PINK, GREY])
    print('drawn', len(cells), 'to', OUT)

elif WHAT == 'parents':
    rows_out = []
    # (a) truncated octahedron and the two halves by -x/4 + y = 0 (12-VIII at t = 1/4)
    TO_V, TO_F = solidP(TOV); vTO = volume(TO_V, TO_F)
    h1 = solidP(half((-F(1, 4), 1, 0))); h2 = solidP(half((F(1, 4), -1, 0)))
    okA = all(row(*h)[0:3] == (ROWS['12-VIII'][0], ROWS['12-VIII'][1], ROWS['12-VIII'][2]) for h in (h1, h2))
    okA &= {tuple(-x for x in v) for v in h1[0]} == set(h2[0]) and volume(*h1) + volume(*h2) == vTO
    print('truncated octahedron', row(TO_V, TO_F)[3], 'volume', vTO, '; halves', row(*h1)[3], row(*h2)[3], 'point-reflected, volumes add up:', okA)
    rows_out.append(('12-VIII in the truncated octahedron', f'cut through the 4-fold axis, t = 1/4 · {row(*h1)[3]}', TO_V, [h1[0], h2[0]], None))
    # (b) 16-I and its three wedges (12-IX at t = 1/6)
    rot3 = lambda v: (v[1], v[2], v[0])
    w0 = solidH(H16 + wedge(F(1, 6))); w1 = solidP([rot3(v) for v in w0[0]]); w2 = solidP([rot3(v) for v in w1[0]])
    okB = all(row(*w)[0:3] == (ROWS['12-IX'][0], ROWS['12-IX'][1], ROWS['12-IX'][2]) for w in (w0, w1, w2))
    okB &= volume(*w0) + volume(*w1) + volume(*w2) == vol16 and len({frozenset(w[0]) for w in (w0, w1, w2)}) == 3
    V16s, F16s = solidH(H16)
    print('16-I', row(V16s, F16s)[3], 'volume', vol16, '; thirds', [row(*w)[3] for w in (w0, w1, w2)], 'turned by 120 deg, volumes add up:', okB)
    rows_out.append(('12-IX in 16-I', f'half-planes at 120° about (1, 1, 1), t = 1/6 · {row(*w0)[3]}', V16s, [w0[0], w1[0], w2[0]], None))
    # (c) four 7-XXIX (two of each hand) = 12-X-0 (Part V pinunions9, f = 1/4)
    PU = run(os.path.join(P5, 'pinunions9.py'), 'allok = True')
    pcs, gram = PU['tri_cluster'](F(1, 4), F(0), True); four = [solidP(pcs[j]) for j in (0, 6, 54, 60)]
    U = solidP([v for p in four for v in p[0]]); ru = row(*U)
    okC = all(len(p[1]) == 7 and row(*p)[2] == 12 for p in four) and len(U[1]) == 12 and ru[2] == 21 and ru[3] == '66-92'
    okC &= ru[0:3] == (ROWS['12-X-0'][0], ROWS['12-X-0'][1], ROWS['12-X-0'][2]) and sum(volume(*p) for p in four) == volume(*U)
    print('four 7-XXIX', [row(*p)[3] + ' E' + str(row(*p)[2]) for p in four], '; union', ru[3], 'E', ru[2], 'convex (volumes add up):', okC)
    rows_out.append(('12-X-0 as four 7-XXIX', f'two of each hand, f = 1/4 · 7-XXIX {row(*four[0])[3]} · union {ru[3]}', U[0], [p[0] for p in four], Mof(gram)))
    allok &= okA and okB and okC
    assert okA and okB and okC
    cells = []
    for title, sub, PV, pieces, M in rows_out:
        tr = (lambda A: A @ M.T) if M is not None else (lambda A: A)
        Pf = tr(fl(PV)); Qs = [tr(fl(p)) for p in pieces]; c0 = Pf.mean(0)
        Rv = FC.view((0.72, 0.48, 0.5)) if M is not None else best_view(Pf)   # 12-X-0: the view showing all four pieces (chosen by eye)
        Gl = c0 + 0.997 * (Pf - c0)   # glass a hair inside the parent, so faces of the piece on the parent's surface are not tinted
        lim = np.abs((Pf - c0) @ Rv.T)[:, :2].max() * 1.12
        cells.append((panel([(Qs[0], PAL[0])], Rv, glass=Gl, size=700, center=c0, lim=lim), title, sub))
        Ex = explode(Qs, 0.55, c0); allv = np.vstack(Ex); limE = np.abs((allv - c0) @ Rv.T)[:, :2].max() * 1.08
        cells.append((panel([(E, PAL[i % len(PAL)]) for i, E in enumerate(Ex)], Rv, size=700, center=c0, lim=limE), 'pulled apart', f'{len(Qs)} pieces, in colour'))
    sheet(cells, 2, "The parents of 12-VIII, 12-IX and 12-X-0, rebuilt exactly", cell=520, lab=62, out=OUT,
          note='Left: the parent see-through with one piece (tan). Right: all its pieces pulled apart.')
    print('drawn', len(cells), 'panels to', OUT)
print('FINAL ok' if allok else 'FINAL FAIL')
