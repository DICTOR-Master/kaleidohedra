"""Part VI (23 Dec 2026): generate GoldbergRevisited/P6Cuts.lean: the face data of the Part VI pieces that are cuts of a parent
(one member each, as named in the Decahedra block: fd10XXV ... fd10XIV) and of 12-VI-0. Route (#134 v3): each parent and each piece
gets its own PCert (corners, interior point, face planes with cyclic corners and edge partners), checked by `decide +kernel`;
`PCert.S_eq` (HexaFill) makes the hull of the corners the solid of the face planes, and `hull_cut` (P6Cut) makes the hull of the
piece's corners the parent cut by the plane (`cutOK`, decidable). The face data (Decahedra.FaceData: corners, planes,
incidences, numbers of faces, edges, corners and Goldberg's face-vertex formula) are then checked as for 10-II. Every count and
formula is asserted against Goldberg's printed row before any Lean is written. Usage (entry directory): python3
scripts/gen_cuts6.py. Uses gen_certs.py of #134 (facets). With Claude (Anthropic)."""
import re, sys, itertools, math
from fractions import Fraction as Fr
from collections import Counter
sys.path.insert(0, 'scripts')
import gen_certs as G
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))
def sc(k, a): return tuple(k * x for x in a)
def prim(n):
    den = 1
    for x in n: den = den * x.denominator // math.gcd(den, x.denominator)
    m = [int(x * den) for x in n]; g = 0
    for x in m: g = math.gcd(g, abs(x))
    return tuple(Fr(x // g) for x in m)
def q(x):
    x = Fr(x)
    if x.denominator == 1: return str(x.numerator) if x >= 0 else '(%d)' % x.numerator
    return '(%d / %d)' % (x.numerator, x.denominator)
def vec(v): return '![%s]' % ', '.join(q(x) for x in v)

ST = open('GoldbergRevisited/Statement.lean').read()
BLK = ST[ST.index('namespace Decahedra'):ST.index('end Decahedra')]
def corners(name, env=None):
    m = re.search(r'^def ' + name + r'\b[^\n]*?:=\s*convexHull ℝ (\{.*?\})\s*$', BLK, re.M | re.S)
    assert m, name
    env = dict(env or {})
    out = []
    for p in re.findall(r'!₂\[([^\]]*)\]', m.group(1)):
        out.append(tuple(Fr(eval(c.replace('nr ', '').replace('/', '*Fr(1)/'), {'Fr': Fr}, {k: Fr(v) for k, v in env.items()})) for c in p.split(',')))
    return out

def cert(V):
    """PCert data with the corners in the given order"""
    n = len(V); o = tuple(sum(p[i] for p in V) / n for i in range(3))
    fs = G.facets(V); faces = []
    for nm, cyc in fs:
        a = prim(nm); b = dot(a, sub(V[cyc[0]], o)); assert b > 0
        rel = [sub(V[k], o) for k in cyc]
        if det3(rel[0], rel[1], rel[2]) < 0: cyc = [cyc[0]] + cyc[1:][::-1]
        faces.append((a, b, list(cyc)))
    used = set(i for f in faces for i in f[2]); assert used == set(range(n)), 'a listed point is not a corner'
    fe = []
    for j, (a, b, cyc) in enumerate(faces):
        row = []; m = len(cyc)
        for k in range(m):
            p, r = cyc[k], cyc[(k + 1) % m]
            partner = [i for i, f in enumerate(faces) if i != j and p in f[2] and r in f[2]]; assert len(partner) == 1
            i = partner[0]; ai, bi = faces[i][0], faces[i][1]
            w = sub(sc(bi, a), sc(b, ai)); cr = cross(sub(V[p], o), sub(V[r], o))
            kk = next(t for t in range(3) if w[t] != 0); mu = cr[kk] / w[kk]
            assert sc(mu, w) == cr and mu > 0
            row.append((i, mu))
        fe.append(row)
    return dict(V=V, o=o, faces=faces, fe=fe)
def certterm(c):
    rc = ', '.join(vec(v) for v in c['V']); fa = ', '.join(vec(f[0]) for f in c['faces']); fb = ', '.join(q(f[1]) for f in c['faces'])
    fl = ', '.join('[%s]' % ', '.join(str(k) for k in f[2]) for f in c['faces'])
    fes = ', '.join('[%s]' % ', '.join('(%d, %s)' % (i, q(mu)) for i, mu in row) for row in c['fe'])
    return f'⟨[{rc}],\n    {vec(c["o"])},\n    [{fa}],\n    [{fb}],\n    [{fl}],\n    [{fes}]⟩'
def planes(c): return [(f[0], f[1] + dot(f[0], c['o'])) for f in c['faces']]
def cut(V, n, d):
    """corners of hull(V) cut by n.z <= d"""
    H = planes(cert(V)) + [(n, d)]; pts = set()
    for (a1, b1), (a2, b2), (a3, b3) in itertools.combinations(H, 3):
        D = det3(a1, a2, a3)
        if D == 0: continue
        x = tuple((b1 * c1 + b2 * c2 + b3 * c3) / D for c1, c2, c3 in zip(cross(a2, a3), cross(a3, a1), cross(a1, a2)))
        if all(dot(a, x) <= b for a, b in H): pts.add(x)
    return sorted(pts)
def fmt(Cn): return ''.join(str(Cn[k]) if Cn[k] < 10 else f'({Cn[k]})' for k in range(max(Cn), 2, -1))

TOD = corners('tenOfDiamonds'); PEN = corners('pencil'); TRAP = corners('trap12V'); TO = corners('truncOct')
BEE = corners('doubleBee'); RBEE = corners('reducedBee')
C12 = corners('cell12', dict(a=1, b=2, u=Fr(1, 2), w=Fr(1, 2), L=1))
PAR = {'tenOfDiamonds': (TOD, 'Decahedra.tenOfDiamonds'), 'pencil': (PEN, 'Decahedra.pencil'), 'trap12V': (TRAP, 'Decahedra.trap12V'),
       'truncOct': (TO, 'Decahedra.truncOct'), 'doubleBee': (BEE, 'Decahedra.doubleBee'), 'reducedBee': (RBEE, 'Decahedra.reducedBee'),
       'cell12': (C12, 'Decahedra.cell12 1 (Decahedra.nr 2) (1 / Decahedra.nr 2) (1 / Decahedra.nr 2) 1')}
T3 = Fr(1, 3)
# member def, symbol, parent, cuts (n, d) in the form n.z <= d, nesting of the def, Goldberg's edges and formula
MEM = [('fd10XXV', '10-XXV', 'tenOfDiamonds', [((0, 0, 1), Fr(1, 2))], 'one', 20, '100054-20(10)'),
       ('fd10XIII', '10-XIII', 'pencil', [((1, 0, 0), 0)], 'one', 18, '1036-64'),
       ('fd10XX', '10-XX', 'trap12V', [((8, 0, 1), 0)], 'one', 21, '2260-1(14)'),
       ('fd10XXI', '10-XXI', 'cell12', [((3, 1, 0), 0)], 'one', None, None),
       ('fd10XXII', '10-XXII', 'truncOct', [((2, 2, -1), 0)], 'one', None, None),
       ('fd10XXVI', '10-XXVI', 'truncOct', [((0, 0, 1), 0)], 'one', None, None),
       ('fd10XVIII', '10-XVIII', 'truncOct', [((-1, -1, 0), 0), ((0, -1, -1), 0), ((-1, 0, -1), 0)], 'cone3', None, None),
       ('fd10XIX', '10-XIX', 'truncOct', [(tuple(-x for x in (-1 - 2 * T3, 2 + T3, T3 - 1)), 0), ((T3 - 1, -1 - 2 * T3, 2 + T3), 0)], 'cone2', None, None),
       ('fd10XV', '10-XV', 'doubleBee', [((2, 1, 3), 0)], 'one', None, None),
       ('fd10XVI', '10-XVI', 'doubleBee', [((1, 1, 1), 0)], 'one', None, None),
       ('fd10XVII', '10-XVII', 'doubleBee', [((1, 0, 2), 0)], 'one', None, None),
       ('fd10XII', '10-XII', 'reducedBee', [((1, 1, 1), 0)], 'one', 18, '1036-64'),
       ('fd10XIV', '10-XIV', 'reducedBee', [((1, 0, 2), 0)], 'one', 19, '1054-56')]
import json
ROWS = {s: (f, E) for s, f, E in json.load(open('scripts/rows6_printed.json'))}
out = []; W = out.append; defs = []; thms = []
pc = {}
for nm, (V, lean) in PAR.items():
    c = cert(V); pc[nm] = c
    W(f'/-- PCert of the parent `{nm}` (corners in the order of its definition) -/\ndef pc_{nm} : PCert :=\n  {certterm(c)}\n\n'
      f'theorem pc_{nm}_check : pc_{nm}.check = true := by decide +kernel\n\n'
      f'theorem pc_{nm}_hull : {lean} = hullL pc_{nm}.rc := by\n'
      f'  unfold {lean.split()[0]} hullL; congr 1; ext z\n'
      f'  simp only [cornerSet, Set.mem_setOf_eq, pc_{nm}, List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, exists_eq_left,\n'
      f'    Set.mem_insert_iff, Set.mem_singleton_iff, toSp_mk3]\n'
      f'  norm_num [Decahedra.nr]\n')
def facedata(name, lean_set, c, hullproof, sym, E0, F0, cname):
    V = c['V']; faces = c['faces']; nv, nf = len(V), len(faces)
    N = planes(c)
    I = [[dot(a, v) == b for (a, b) in N] for v in V]
    E = sum(1 for j, k in itertools.combinations(range(nf), 2) if sum(1 for i in range(nv) if I[i][j] and I[i][k]) >= 2)
    fs = Counter(sum(I[i][j] for i in range(nv)) for j in range(nf)); vs = Counter(sum(I[i]) for i in range(nv))
    form = f'{fmt(fs)}-{fmt(vs)}'
    pr = ROWS.get(sym)
    assert nv - E + nf == 2 and (pr is None or (pr[0] == form and pr[1] == E)), (sym, nf, E, form, pr)
    fsl = [(k, fs[k]) for k in range(max(fs), 2, -1)]; vsl = [(k, vs[k]) for k in range(max(vs), 2, -1)]
    tri = []
    for j in range(nf):
        on = [i for i in range(nv) if I[i][j]]
        tri.append(next((a, b, cc) for a, b, cc in itertools.combinations(on, 3) if any(cross(sub(V[b], V[a]), sub(V[cc], V[a])))))
    Vs = '![' + ', '.join(f'toSp {vec(p)}' for p in V) + ']'
    Ns = '![' + ', '.join(f'(toSp {vec(n)}, {q(d)})' for n, d in N) + ']'
    Is = '![' + ', '.join('![' + ', '.join('true' if x else 'false' for x in r) + ']' for r in I) + ']'
    nz = [next(k for k in range(3) if n[k] != 0) for n, d in N]
    facet = '\n'.join(f'''    · refine ⟨{a}, {b}, {cc}, rfl, rfl, rfl, ?_⟩
      rw [LinearIndependent.pair_iff]; intro s t h
      have h0 := congrArg (fun z : Space => z 0) h; have h1 := congrArg (fun z : Space => z 1) h
      have h2 := congrArg (fun z : Space => z 2) h
      norm_num at h0 h1 h2
      constructor <;> linarith''' for a, b, cc in tri)
    W(f'''set_option maxHeartbeats 8000000 in
/-- face data of {sym} ({name}): {nv} corners, {nf} faces, {E} edges, formula {form} -/
theorem p6_{name}_faces : Decahedra.FaceData {lean_set} {nv} {nf} {E} {fsl} {vsl} := by
  refine ⟨{Vs}, {Ns}, {Is}, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [{hullproof}]
    unfold hullL; congr 1; ext z
    simp only [cornerSet, Set.mem_setOf_eq, {cname}, List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, exists_eq_left,
      Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union, Set.mem_insert_iff, Set.mem_singleton_iff]
  · intro i j h
    fin_cases i <;> fin_cases j <;> first | rfl | (exfalso; have := congrArg (fun z : Space => (z 0, z 1, z 2)) h; norm_num at this)
  · intro i j
    fin_cases i <;> fin_cases j <;> rw [inner3] <;> norm_num
  · intro i j
    fin_cases i <;> fin_cases j <;> rw [inner3] <;> norm_num
  · intro j
    fin_cases j
''' + '\n'.join(f'    · exact toSp_ne_zero_of_nz (by decide)' for k in nz) + '''
  · intro j
    fin_cases j
''' + facet + '''
  all_goals decide
''')
    thms.append((name, sym, nv, nf, E, fsl, vsl, form))
for name, sym, par, cuts, nest, E0, F0 in MEM:
    V = pc[par]['V']; cur = f'pc_{par}'; steps = []
    for s, (n, d) in enumerate(cuts):
        n = tuple(Fr(x) for x in n); d = Fr(d)
        V = cut(V, n, d); c = cert(V); cn = f'pk_{name}_{s}'
        W(f'def {cn} : PCert :=\n  {certterm(c)}\n\ntheorem {cn}_check : {cn}.check = true := by decide +kernel\n\n'
          f'theorem {cn}_cut : cutOK {cur} {cn} {vec(n)} {q(d)} = true := by decide +kernel\n\n')
        steps.append((cur, cn, n, d)); cur = cn
    # the member set = the chain of cuts
    chain = f'hullL pc_{par}.rc'
    for prev, cn, n, d in steps: chain = f'({chain} ∩ {{z | inner ℝ (toSp {vec(n)}) z ≤ (({q(d)} : ℚ) : ℝ)}})'
    k = {'one': 1, 'cone2': 2, 'cone3': 3}[nest]
    pat = ('⟨hP, ' + ', '.join(f'h{i}' for i in range(1, k + 1)) + '⟩', '⟨hP, ' + ', '.join('?_' for i in range(k)) + '⟩', k)
    hs = ' '.join(f'h{i}' for i in range(1, pat[2] + 1))
    rws = ', '.join(f'hull_cut {p}_check {cn}_check {cn}_cut' if p.startswith('pk_') else f'hull_cut pc_{par}_check {cn}_check {cn}_cut'
                    for p, cn, n, d in reversed(steps))
    W(f'''theorem p6_{name}_hull : Decahedra.{name} = hullL {cur}.rc := by
  rw [{rws}]
  unfold Decahedra.{name}
  rw [pc_{par}_hull]
  ext z
  simp only [Set.mem_inter_iff, Set.mem_setOf_eq, and_assoc, Decahedra.p6XVIIIcone, Decahedra.p6XIXcone, inner3, toSp_apply,
    PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  norm_num [Decahedra.nr]
  first
  | done
  | (intro hP; constructor <;> rintro ⟨h1, h2, h3⟩ <;> exact ⟨by linarith, by linarith, by linarith⟩)
  | (intro hP h1; constructor <;> intro h <;> linarith)

''')
    facedata(name, f'Decahedra.{name}', cert(V), f'p6_{name}_hull', sym, E0, F0, cur)
# 12-VI-0 itself
facedata('reducedBee', 'Decahedra.reducedBee', pc['reducedBee'], 'pc_reducedBee_hull', '12-VI-0', 21, '66-92', 'pc_reducedBee')
hdr = '''module

public import GoldbergRevisited.Statement
public import GoldbergRevisited.P6Cut

@[expose] public section

/-!
# Part VI: faces, edges and formula of the pieces cut from a parent, and of 12-VI-0

Each parent and each piece has its own `PCert` (#134 v3), checked by `decide +kernel`; `hull_cut` gives each member as the hull
of its corners; the face data follow as for 10-II. Generated by `scripts/gen_cuts6.py`.
-/

namespace GoldbergRevisited

open Set DictoNesting

'''
open('GoldbergRevisited/P6Cuts.lean', 'w').write(hdr + '\n'.join(out) + '\nend GoldbergRevisited\n')
json.dump(thms, open('scripts/cuts6_summary.json', 'w'))
for t in thms: print(*t)
print('P6Cuts.lean written:', len(thms), 'face-data theorems')
