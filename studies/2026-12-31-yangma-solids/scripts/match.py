# Exact similarity test of the 19 yangma solids against Goldberg's families as rebuilt in our study scripts.
# For each family with the same face-vertex formula (at its representative), and vertex-mode construction:
# solve D_family(params)(sigma i, sigma j) = lam * D_target(i, j) for every graph isomorphism sigma (exact, sympy).
import os, sys, json, itertools
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # also put the Goldberg study scripts on sys.path
import sympy as sp
import pentahedra as P5, hexahedra as H6, octahedra as O8
try:
    import heptahedra as H7
except Exception as ex:
    H7 = None; print('heptahedra import failed', ex)
from geom import info

def formula_of_piece(P):
    fs = sorted((len(f['verts']) for f in P.faces), reverse=True)
    deg = {}
    for i, j in P.edges: deg[i] = deg.get(i, 0) + 1; deg[j] = deg.get(j, 0) + 1
    ds = sorted(deg.values(), reverse=True)
    form = lambda L: ''.join(str(L.count(k)) for k in range(max(L), 2, -1))
    return form(fs) + '-' + form(ds), len(P.pts)

def entries():
    out = []
    for e in P5.ENTRIES:
        key, cons, syms, reps, cert, G, desc = e
        out.append((key, lambda *a, c=cons: ('V', c(*a)), tuple(syms) if syms else (), reps[0], G))
    for e in H6.ENTRIES:
        out.append((e['key'], e['build'], tuple(e['syms']) if e['syms'] else (), e['reps'][0], e.get('G', P5.I3)))
    if H7:
        for e in H7.ENTRIES:
            out.append((e['key'], e['build'], tuple(e['syms']) if e['syms'] else (), e['reps'][0], e.get('G', P5.I3)))
    for e in O8.ENTRIES:
        def b(*a, c=e['cons']):
            d = c(*a)
            return ('V', d['V']) if 'V' in d else ('H', d['H'])
        out.append((e['key'], b, tuple(e['syms']) if e['syms'] else (), e['reps'][0], e['G']))
    return out

def norm_build(r):
    if isinstance(r, tuple) and len(r) == 2 and r[0] in ('V', 'H'): return r
    if isinstance(r, dict) and 'V' in r: return ('V', r['V'])
    if isinstance(r, dict) and 'H' in r: return ('H', r['H'])
    if isinstance(r, dict): return ('V', r)
    return ('?', r)

def rep_piece(build, rep):
    mode, data = norm_build(build(*[sp.sympify(x) for x in rep]))
    if mode == 'V':
        pts = [tuple(Fr(str(sp.nsimplify(x))) for x in v) for v in data.values()]
        return P5.Piece(pts), mode, data
    if mode == 'H':
        H = [(tuple(Fr(str(sp.nsimplify(x))) for x in n), Fr(str(sp.nsimplify(c)))) for n, c in data]
        return P5.Piece(P5.from_halfspaces(H)), mode, data
    return None, mode, data

def graph_isos(E1, n1, E2, n2):
    if n1 != n2: return
    A1 = {i: set() for i in range(n1)}; A2 = {i: set() for i in range(n2)}
    for i, j in E1: A1[i].add(j); A1[j].add(i)
    for i, j in E2: A2[i].add(j); A2[j].add(i)
    def ext(m):
        k = len(m)
        if k == n1: yield list(m); return
        for j in range(n2):
            if j in m or len(A1[k]) != len(A2[j]): continue
            if all(((i in A1[k]) == (m[i] in A2[j])) for i in range(k)):
                yield from ext(m + [j])
    yield from ext([])

def d2G(G, a, b):
    d = [a[i] - b[i] for i in range(3)]
    return sp.expand(sum(d[i]*G[i][j]*d[j] for i in range(3) for j in range(3)))

def run(target_ids):
    S = {s['id']: s['corners'] for s in json.load(open(os.environ.get('YANGMA_SOLIDS', 'solids.json')))}
    fams = entries()
    reps = []
    for key, build, syms, rep, G in fams:
        try:
            P, mode, data = rep_piece(build, rep)
            reps.append((key, build, syms, rep, G, P, mode, data, formula_of_piece(P) if P else None))
        except Exception as ex:
            reps.append((key, build, syms, rep, G, None, 'err', str(ex)[:80], None))
    print('families loaded', len(reps), 'errors', [r[0] for r in reps if r[6] == 'err'])
    lam = sp.Symbol("LAMBDA"); global LAMBDA; LAMBDA = lam
    for tid in target_ids:
        I = info(S[tid]); form = I['faceform'] + '-' + I['vertform']
        T = P5.Piece([tuple(Fr(x) for x in p) for p in S[tid]])
        cands = [r for r in reps if r[8] and r[8][0] == form]
        print('==', tid, form, 'candidates', [c[0] for c in cands], flush=True)
        for key, build, syms, rep, G, P, mode, data, ff in cands:
            if mode != 'V':
                if not syms:
                    # no parameters: direct exact similarity test
                    ok = similar_pts(T.pts, P.pts, G, T.edges, P.edges)
                    print('   ', key, 'H-mode, no parameters: similar =', ok, flush=True)
                else:
                    # H-mode with parameters: symbolic vertices from three incident planes chosen at the representative
                    try:
                        H7.PROBE.clear(); H7.PROBE.update({x: sp.sympify(v) for x, v in zip(syms, rep)}) if H7 else None
                        Hs = norm_build(build(*syms))[1]
                    except Exception as ex:
                        print("   ", key, "symbolic build failed:", str(ex)[:60], flush=True); continue
                    Hr = [(tuple(Fr(str(sp.nsimplify(x))) for x in n), Fr(str(sp.nsimplify(c)))) for n, c in data]
                    Dsym = {}
                    okH = True
                    for vi, p in enumerate(P.pts):
                        inc = [k for k, (n, c) in enumerate(Hr) if sum(n[x]*p[x] for x in range(3)) == c]
                        trip = None
                        for a3 in itertools.combinations(inc, 3):
                            M = sp.Matrix([list(Hr[k][0]) for k in a3])
                            if M.det() != 0: trip = a3; break
                        if trip is None: okH = False; break
                        Ms = sp.Matrix([list(Hs[k][0]) for k in trip]); bs = sp.Matrix([Hs[k][1] for k in trip])
                        Dsym[vi] = tuple(sp.simplify(x) for x in Ms.LUsolve(bs))
                    if not okH:
                        print('   ', key, 'H-mode: vertex without three independent planes', flush=True); continue
                    sols = []
                    for sig in graph_isos(T.edges, len(T.pts), P.edges, len(P.pts)):
                        eqs = []
                        for i, j in itertools.combinations(range(len(T.pts)), 2):
                            t = sum((T.pts[i][x] - T.pts[j][x])**2 for x in range(3))
                            num = sp.together(d2G(G, Dsym[sig[i]], Dsym[sig[j]]) - lam*sp.Rational(t.numerator, t.denominator))
                            eqs.append(sp.expand(sp.numer(num)))
                        eqs = [e for e in eqs if e != 0]
                        gens = [x for x in list(syms) + [lam] if any(e.has(x) for e in eqs)]
                        gb = sp.groebner(eqs + [LAMBDA*sp.Symbol("WINV") - 1], *(gens + [sp.Symbol("WINV")]), order="lex")
                        if list(gb.exprs) == [1]: continue
                        s_ = str(list(gb.exprs))
                        if s_ not in sols: sols.append(s_)
                    print('   ', key, 'H-mode params', syms, 'solutions (denominators cleared; check they do not vanish)', sols[:4], flush=True)
                continue
            Ds = norm_build(build(*syms))[1] if syms else data
            labels = list(Ds.keys()) if isinstance(Ds, dict) else None
            # map piece-vertex index -> label at the representative
            repmap = {}
            for k, v in data.items():
                pv = tuple(Fr(str(sp.nsimplify(x))) for x in v)
                if pv in P.pts: repmap.setdefault(P.pts.index(pv), k)
            sols = []
            for sig in graph_isos(T.edges, len(T.pts), P.edges, len(P.pts)):
                eqs = []
                for i, j in itertools.combinations(range(len(T.pts)), 2):
                    a, b = Ds[repmap[sig[i]]], Ds[repmap[sig[j]]]
                    t = sum((T.pts[i][x] - T.pts[j][x])**2 for x in range(3))
                    eqs.append(sp.expand(d2G(G, a, b) - lam*sp.Rational(t.numerator, t.denominator)))
                eqs = [e for e in eqs if e != 0]
                gens = [x for x in list(syms) + [lam] if any(e.has(x) for e in eqs)]
                gb = sp.groebner(eqs + [LAMBDA*sp.Symbol("WINV") - 1], *(gens + [sp.Symbol("WINV")]), order="lex") if eqs else None
                if gb is not None and list(gb.exprs) == [1]: continue
                sols.append((tuple(sig), str(list(gb.exprs)) if gb is not None else "identical"))
            uniq = []
            for sg, s in sols:
                if s not in [u for _, u in uniq]: uniq.append((sg, s))
            print('   ', key, 'params', syms, 'solutions', [u for _, u in uniq][:6], flush=True)

def similar_pts(A, B, G, EA, EB):
    lam = None
    for sig in graph_isos(EA, len(A), EB, len(B)):
        ok = True; l = None
        for i, j in itertools.combinations(range(len(A)), 2):
            ta = sum((A[i][x] - A[j][x])**2 for x in range(3))
            tb = d2G(G, B[sig[i]], B[sig[j]])
            r = sp.nsimplify(tb) / ta
            if l is None: l = r
            elif sp.simplify(r - l) != 0: ok = False; break
        if ok: return 'yes (scale^2 %s)' % l
    return 'no'

if __name__ == '__main__':
    run(sys.argv[1].split(','))
