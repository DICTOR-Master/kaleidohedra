"""Generate DeltahedraHeptahedra/DehnJ17.lean and DehnJ84.lean (1 Jan 2027): edge tables, Gram entries of the two
faces of each edge and the residue certificates at a place above 3, for J17 and J84, from the corners and faces of
Coords.lean. Exact arithmetic (sympy); every certificate is checked again by Lean. Run on the compute host:
  python3 gen_dehn_j17_j84.py <folder of Coords.lean> j17|j84"""
import re, sys, itertools
import sympy as sp
X = sp.Symbol('X')
src = open(sys.argv[1] + '/Coords.lean').read()
nm = sys.argv[2]
CFG = {'j17': dict(rel=X**4 - 2, v='g4', hn='g4_four', x0=2**.25, edge=4, NN=192,
                   cos=[sp.Rational(-1, 3), (1 - 2*X**2)/3, (1 - 2*X - X**2)/3]),
       'j84': dict(rel=2*X**6 + 11*X**4 + 4*X**2 - 1, v='r84', hn='r84_rel', x0=.41112313170651907615, edge=2, NN=12,
                   cos=[(4*X**2 - 1)/3, -3*X**2 - 2*X**4/3, -(1 + 11*X**2 + 2*X**4)/3])}[nm]
rel, v = CFG['rel'], CFG['v']


def vecs(k):
    m = re.search(r'def ' + k + r' : Fin \d+ → R3 :=\n\s*!\[(.*?)\]\]', src, re.S).group(1) + ']'
    out = []
    for t in re.findall(r'!₂\[(.*?)\]', m, re.S):
        t = t.replace(' : ℝ', '').replace('^', '**').replace(v, 'X')
        out.append([sp.sympify(c, locals={'X': X}, rational=True) for c in t.split(', ')])
    return out


def ints(k):
    return list(map(int, re.search(r'def ' + k + r' : .*?:= !\[(.*?)\]\n', src).group(1).split(',')))


N = vecs(nm + 'N')
Fs = [tuple(map(int, t.split(','))) for t in
      re.findall(r'\((.*?)\)', re.search(r'def ' + nm + r'F : Fin.*?:= !\[(.*?)\]\n', src).group(1))]
Ea, Eb = ints(nm + 'Ea'), ints(nm + 'Eb')
nf, nc, ne = len(Fs), max(max(f) for f in Fs) + 1, len(Ea)
fi, fj = [], []
for a, b in zip(Ea, Eb):
    i, j = [f for f in range(nf) if a in Fs[f] and b in Fs[f]]
    fi.append(i); fj.append(j)
A = [[next(j for j in range(nf) if j != i and set(Fs[i]) - {Fs[i][s]} <= set(Fs[j])) for s in range(3)] for i in range(nf)]
T = [[f for f in range(nf) if k in Fs[f]][:3] for k in range(nc)]


def lp(e):
    e = sp.expand(e)
    if e == 0:
        return '0'
    out = []
    for (k,), c in sorted(sp.Poly(e, X).terms()):
        c = sp.Rational(c)
        cs = f'({c.p} : ℝ)' if c.q == 1 else f'({c.p} / {c.q} : ℝ)'
        out.append(cs if k == 0 else f'{cs} * {v}' if k == 1 else f'{cs} * {v} ^ {k}')
    return '(' + ' + '.join(out) + ')'


def quo(e):
    q, r = sp.div(sp.Poly(sp.expand(e), X), sp.Poly(rel, X))
    assert r.is_zero, r
    return q.as_expr()


dot = lambda a, b: sum(p*q for p, q in zip(a, b))
cl, gram = [], []
for i, j in zip(fi, fj):
    for c in range(3):
        r = sp.rem(sp.expand(dot(N[i], N[j]) + CFG['NN']*CFG['cos'][c]), rel, X)
        if r == 0:
            cl.append(c); gram.append(quo(dot(N[i], N[j]) + CFG['NN']*CFG['cos'][c])); break
    else:
        raise SystemExit('no class')
norm = [quo(dot(n, n) - CFG['NN']) for n in N]
L = []
w = L.append
vec = lambda l: '![' + ', '.join(map(str, l)) + ']'
w(f'/-- The two faces of each edge (corners `{nm}Ea`, `{nm}Eb`). -/')
w(f'def {nm}Fi : Fin {ne} → Fin {nf} := {vec(fi)}')
w(f'def {nm}Fj : Fin {ne} → Fin {nf} := {vec(fj)}')
w('/-- The three corners of each face, and its neighbour across the side opposite each corner. -/')
w(f'def {nm}Q : Fin {nf} → Fin 3 → Fin {nc} := {vec([vec(f) for f in Fs])}')
w(f'def {nm}A : Fin {nf} → Fin 3 → Fin {nf} := {vec([vec(f) for f in A])}')
w('/-- Three faces through each corner. -/')
w(f'def {nm}T : Fin {nc} → Fin 3 → Fin {nf} := {vec([vec(f) for f in T])}')
w(f'/-- The class of the dihedral angle at each edge ({", ".join(str(cl.count(c)) for c in range(3))} edges). -/')
w(f'def {nm}C : Fin {ne} → Fin 3 := {vec(cl)}')
w('')
w(f'lemma {nm}_normal_sq (f : Fin {nf}) : ⟪{nm}N f, {nm}N f⟫ = {CFG["NN"]} := by')
w(f'  have h := {CFG["hn"]}')
w(f'  rw [inner_self3]; fin_cases f')
for q in norm:
    w(f'  · simp [{nm}N] <;> linear_combination {lp(q)} * h')
w('')
w(f'lemma {nm}_gram (e : Fin {ne}) : ⟪{nm}N ({nm}Fi e), {nm}N ({nm}Fj e)⟫ = -({CFG["NN"]} * {nm}Cos ({nm}C e)) := by')
w(f'  have h := {CFG["hn"]}')
w('  fin_cases e')
for q in gram:
    w(f'  · simp [{nm}N, {nm}Fi, {nm}Fj, {nm}C, {nm}Cos, inner3] <;> linear_combination {lp(q)} * h')
print('\n'.join(L))
