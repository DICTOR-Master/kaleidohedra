"""Area 3 Lean (29 Dec 2026): writes lean/Area3Cell12X{a,b,c}.lean, Area3Cell12X0{a,b,c}.lean, Area3Cell12Xmed{a,b,c}.lean (one member each; a: the
certificate and the small checks, b and c: the separation rows and the theorem): members of Goldberg's 12-X and 12-X-0 with P OFF the medians
(and one on a median) as tiling certificates in true coordinates. The cell is the one of fa4_12x.py (area 4):
   x in the hexagon E1 O12 E2 O23 E3 O31,  |height| <= L + d min_k w_k(x) / p_k,
placed with the layer normal along (1, 1, 1): E1 = 0, E2 = (1, -1, 0), E3 = (1, 0, -1) (an equilateral triangle of side
sqrt 2), a point at height h is moved by h (1, 1, 1). In these coordinates the 120 degree turns about the axis through E1
(cyclic changes of the coordinates) and the half-turn about the line E1 E2 at height L are rational isometries, so Part I's
certificate applies to the solid itself: six placed copies (the cell, its two turns, and their half-turned images) and the
lattice (1, -2, 1), (2, -1, -1), 4 L (1, 1, 1). gencert_core.py (Part III) finds the separating planes and checks in Python
(exactly) that the copies do not overlap and that their volumes add up to the lattice cell. Also checked here: the corners
are the image of fa4_12x.py's `cell_pts` under (x, y, h) -> x E2 + y E3 + h (1, 1, 1), and the row. With Claude (Anthropic)."""
import os, sys, tempfile
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from fa_lib import Poly, dot, sub, add, cross
import itertools
def hull_planes(pts):
    """supporting half-spaces (a, b, c, d), a x + b y + c z <= d, through three corners (as in fa6_chipless.py)"""
    H = []
    for a, b, c in itertools.combinations(pts, 3):
        nn = cross(sub(b, a), sub(c, a))
        if not any(nn): continue
        d = dot(nn, a); s = [dot(nn, p) - d for p in pts]
        if all(x <= 0 for x in s): H.append(nn + (d,))
        elif all(x >= 0 for x in s): H.append(tuple(-x for x in nn) + (-d,))
    return H
N = (Fr(1), Fr(1), Fr(1)); EE = [(Fr(0), Fr(0), Fr(0)), (Fr(1), Fr(-1), Fr(0)), (Fr(1), Fr(0), Fr(-1))]
def sc(k, v): return tuple(k * x for x in v)
def refl(i, j, p):
    n = cross(N, sub(EE[j], EE[i])); return sub(p, sc(2 * dot(sub(p, EE[i]), n) / dot(n, n), n))
def corners(Pb, L, d):
    P = add(add(sc(Pb[0], EE[0]), sc(Pb[1], EE[1])), sc(Pb[2], EE[2])); O = [refl(0, 1, P), refl(1, 2, P), refl(2, 0, P)]; pts = []
    for s in (1, -1): pts += [add(e, sc(s * L, N)) for e in EE] + [add(o, sc(s * (L - d), N)) for o in O] + [add(P, sc(s * (L + d), N))]
    return list(dict.fromkeys(pts))
def fa4_corners(Pb, L, d):
    """cell_pts of fa4_12x.py (affine frame E1 = (0,0), E2 = (1,0), E3 = (0,1)), mapped by (x, y, h) -> x E2 + y E3 + h N"""
    E = [(Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(0), Fr(1))]
    bary = lambda w: tuple(sum(wi * e[k] for wi, e in zip(w, E)) for k in range(2)); bc = lambda p: (1 - p[0] - p[1], p[0], p[1])
    def r(i, j, p):
        w = list(bc(p)); k = 3 - i - j; v = [0, 0, 0]; v[i] = w[i] + w[k]; v[j] = w[j] + w[k]; v[k] = -w[k]; return bary(tuple(v))
    P = bary(Pb); O = [r(0, 1, P), r(1, 2, P), r(2, 0, P)]; pts = []
    for s in (1, -1): pts += [(*e, s * L) for e in E] + [(*o, s * (L - d)) for o in O] + [(*P, s * (L + d))]
    return {add(add(sc(x, EE[1]), sc(y, EE[2])), sc(h, N)) for x, y, h in pts}
I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); R1 = ((0, 0, 1), (1, 0, 0), (0, 1, 0)); R2 = ((0, 1, 0), (0, 0, 1), (1, 0, 0)); U = ((0, -1, 0), (-1, 0, 0), (0, 0, -1))
mm = lambda A, B: tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
MEMBERS = [  # prefix, Lean name, symbol, P, L, d, row (faces, sizes, edges), words
 ('c12x', 'cell12X', '12-X', (Fr(1, 5), Fr(1, 3), Fr(7, 15)), Fr(3), Fr(1, 2), ([4]*12, 24, [4]*6 + [3]*8), 'P = (1/5, 1/3, 7/15) off the medians, L = 3, d = 1/2'),
 ('c12x0', 'cell12X0', '12-X-0', (Fr(1, 5), Fr(1, 3), Fr(7, 15)), Fr(3, 2), Fr(3, 2), ([4]*6 + [3]*6, 21, [4]*9 + [3]*2), 'P = (1/5, 1/3, 7/15) off the medians, d = L = 3/2'),
 ('c12xm', 'cell12Xmed', '12-X', (Fr(1, 4), Fr(1, 2), Fr(1, 4)), Fr(2), Fr(1), ([4]*12, 24, [4]*6 + [3]*8), 'P = (1/4, 1/2, 1/4) on a median (the union of four 7-XXIX-1), L = 2, d = 1'),
]
if __name__ == '__main__':
    core = open(os.path.join(HERE, '..', '..', '2026-12-11-goldberg-part3-heptahedra', 'scripts', 'gencert_core.py')).read()
    body = {}; ok = True
    for pfx, name, sym, Pb, L, d, (sizes, E, degs), words in MEMBERS:
        C = corners(Pb, L, d); P = Poly(hull_planes(C))
        good = set(C) == fa4_corners(Pb, L, d) and set(P.V) == set(C) and P.sizes() == sorted(sizes, reverse=True) and len(P.E) == E and sorted(P.deg.values()) == sorted(degs)
        ok &= good; print(f'== {sym} {words}: corners = fa4 cell: {set(C) == fa4_corners(Pb, L, d)}; {P.row()}  {"ok" if good else "FAIL"}')
        t = (2 * L, 2 * L, 2 * L); out = os.path.join(tempfile.mkdtemp(), 'cert.txt')
        G = {'H': [(tuple(h[:3]), h[3]) for h in P.planes], 'mots': [(I3, (0, 0, 0)), (R1, (0, 0, 0)), (R2, (0, 0, 0)), (U, t), (mm(U, R1), t), (mm(U, R2), t)],
             'basis': [(1, -2, 1), (2, -1, -1), (4 * L, 4 * L, 4 * L)], 'PFX': pfx, 'OUT': out}
        exec(compile(core, 'gencert_core.py', 'exec'), G)
        # order the normals so that the first ones separate most pairs (the Lean check scans the list in order)
        cp, bs, nm, tt = G['copies'], G['basis'], list(G['normals']), G['tets']; rng = range(-G['reach'], G['reach'] + 1)
        shifts = [tuple(sum(x[r] * bs[r][k] for r in range(3)) for k in range(3)) for x in itertools.product(rng, repeat=3)]
        sepset = {}
        for n in nm:
            hl = [(max(dot(n, v) for v in c), min(dot(n, v) for v in c)) for c in cp]; ds = [dot(n, sf) for sf in shifts]; S_ = set()
            for i in range(6):
                for j in range(6):
                    for si, sf in enumerate(shifts):
                        if i == j and not any(sf): continue
                        if hl[i][0] <= hl[j][1] + ds[si] or hl[j][0] + ds[si] <= hl[i][1]: S_.add((i, j, si))
                th = [(max(dot(n, cp[i][m]) for m in t_), min(dot(n, cp[i][m]) for m in t_)) for t_ in tt]
                for p_, q_ in itertools.combinations(range(len(tt)), 2):
                    if th[p_][0] <= th[q_][1] or th[q_][0] <= th[p_][1]: S_.add(('t', i, p_, q_))
            sepset[n] = S_
        rem = set().union(*sepset.values()); order = []; left = list(nm)
        while rem:
            best = max(left, key=lambda n: len(sepset[n] & rem)); order.append(best); left.remove(best); rem -= sepset[best]
        v3 = lambda v: '![' + ', '.join(q(x) for x in v) + ']'; q = lambda x: str(x) if x.denominator == 1 else f'{x.numerator} / {x.denominator}'
        cert = open(out).read(); i0 = cert.index(f'def {pfx}Normals'); i1 = cert.index('\n\n', i0)
        cert = cert[:i0] + f'def {pfx}Normals : List Q3 :=\n  [' + ', '.join(v3(n) for n in order) + ']' + cert[i1:]
        print(f'normals kept {len(order)} of {len(nm)} (greedy order)')
        S = name[4:]
        rows = [f'theorem {pfx}Cert_row{i} : {pfx}Cert.sepRow ⟨{i}, by decide⟩ = true := by decide +kernel\n' for i in range(6)]
        body[name] = [f"""/-! ## {sym}: {words} -/

{cert}
theorem {pfx}Cert_rest : ({pfx}Cert.orthoOK && {pfx}Cert.normalsOK && {pfx}Cert.detOK && {pfx}Cert.reachOK && {pfx}Cert.tetsIdxOK &&
    {pfx}Cert.tetSepOK && {pfx}Cert.volOK) = true := by decide +kernel

""", '\n'.join(rows[0:3]) + '\n', '\n'.join(rows[3:6]) + f"""
/-- **the certificate checks** (assembled from its parts, `Cert.check_of_rows`, so that each kernel evaluation stays small) -/
theorem {pfx}Cert_check : {pfx}Cert.check = true :=
  Cert.check_of_rows {pfx}Cert_rest (fun ⟨i, hi⟩ => by
    have hi' : i < 6 := hi
    interval_cases i
    exacts [{', '.join(f'{pfx}Cert_row{i}' for i in range(6))}])

/-- **a member of Goldberg's {sym}**: {words}; triangle `E₁ = 0`, `E₂ = (1, -1, 0)`, `E₃ = (1, 0, -1)`, heights along
`(1, 1, 1)` -/
def {name} : Set Space := {pfx}Cert.piece

/-- **this member of {sym} fills space** -/
theorem area3_{S} : FillsSpace {name} := Cert.fillsSpace {pfx}Cert_check

#print axioms area3_{S}

"""]
    txt = '''import Area3Instances
/-!
# Area 3 (29 Dec 2026): members of Goldberg's 12-X and 12-X-0 with P off the medians

Written by `scripts/area3_gen_12x.py` of the atlas study. Goldberg, Part VII: 12-X is the hexagonal cell
`E₁ O₁₂ E₂ O₂₃ E₃ O₃₁` (the `O` the mirror images of an inner point `P` of the triangle in its sides) with caps of rise `d` at
both ends; with `P` on a median it is a union of four 7-XXIX-1 (Part VII). The cell of the atlas study's
area 4 (`fa4_12x.py`) is placed with the layer normal along `(1, 1, 1)`; then the 120 degree turns about `E₁` and the
half-turn about the line `E₁E₂` at height `L` are rational isometries, and the certificate of Part I checks the tiling of
the solid itself: six placed copies and the lattice `(1, -2, 1)`, `(2, -1, -1)`, `4L (1, 1, 1)`. Members: two with `P` off
the medians (12-X and the reduced 12-X-0, `d = L`), one on a median as a control. The theorem for every `P` (area 4) is not
proved here. Rows: checked by the generator (12 quadrilaterals, 24 edges; reduced: 6 quadrilaterals, 6 triangles, 21 edges).
With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

'''
    assert ok
    for name, parts in body.items():
        base = 'Area3C' + name[1:]; prev = 'Area3Instances'
        for tag, part in zip(('a', 'b', 'c'), parts):
            fn = base + tag; head = txt.replace('import Area3Instances', 'import ' + prev) if tag == 'a' else f'import {prev}\n/-! `{base}`, part {tag} (see part a). -/\nnamespace GoldbergRevisited\nopen Set\n\n'
            open(os.path.join(HERE, '..', 'lean', fn + '.lean'), 'w').write(head + part + 'end GoldbergRevisited\n'); print('wrote lean/' + fn + '.lean'); prev = fn
    print('FINAL ok' if ok else 'FINAL FAIL: a corner list or a row differs')
