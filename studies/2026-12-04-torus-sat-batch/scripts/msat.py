#!/usr/bin/env python3
"""Exact torus SAT for periodic tilings by SEVERAL piece kinds (4 Dec 2026, with Claude (Anthropic)).
Built on tsat.py / geom.py of studies/2026-11-21-rt-pyramids-sat (copied unchanged; the method is Kaplan's one-variable-per-placement
SAT on a torus). What is new here:
  * templates carry a label (piece kind) and their own exact volume; the count of each label is fixed per solve by assumptions on
    one incremental totalizer per label, and every count vector with sum(n_l * vol_l) = vol(Lambda) (exact) is tried in turn;
  * lower bounds per label (e.g. every one of C, T, O used);
  * extra translation steps (a finer translation grid than the vertex module);
  * a hook adding case clauses (a required edge combination, a piece not in a whole solid, ...);
  * ring Z[phi] or Z[sqrt2] (ring.py).
Clauses: every sample point covered by a chosen closed piece; no sample point in the interiors of two chosen pieces; counts as above;
a chosen piece has its reference vertex at the origin class. All are necessary conditions of a tiling in the scope, so UNSAT proves
that there is none there. A model is checked exactly for overlaps on the torus (counterexample loop adds an interior point of each
overlap); a model with no overlap and total volume = vol(Lambda) is a tiling of the torus = a periodic tiling of space."""
import sys, os, json, time, itertools, threading
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
if os.environ.get('GEOM_RING') == 'sqrt2':
    import ring; ring.use_sqrt2()
import geom, tsat
from geom import Piece, to3, zf, zsign, zdet3
from pysat.solvers import Solver
from pysat.card import CardEnc, EncType, ITotalizer
from pysat.formula import IDPool
say = tsat.say

class MTorus(tsat.Torus):
    def __init__(self, spec, lat, R2):
        self.kind = spec['name']; self.E = spec['E']; T = spec['templates']; self.k = self.E.shape[0]
        self.T = T; self.labels = spec['labels']; self.P = [Piece(t, self.E, True) for t in T]
        M = int(np.lcm.reduce([p.m for p in self.P]))
        for p in self.P: p.centroid_num = p.centroid_num * (M // p.m); p.m = M     # one common scale for sample points
        self.L = np.array(lat, dtype=np.int64); self.B = to3(self.L, self.E)
        self.Bf = zf(self.B); self.Binv = np.linalg.inv(self.Bf)
        d = zdet3(self.B[0], self.B[1], self.B[2]); self.detB = d if zsign(d) > 0 else -d
        self.names = sorted(set(self.labels))
        self.vol6 = {}
        for p, l in zip(self.P, self.labels):
            v = tsat.exact_volume6(p)
            if l in self.vol6: assert np.array_equal(self.vol6[l], v), ('unequal volumes within label', l)
            else: self.vol6[l] = v
        self.G = self.L @ self.L.T
        self.Ginv = np.array(self.inv3(self.G), dtype=object); self.R2 = R2
        st = set()
        for t in T:
            for a in t:
                for b in t:
                    if not np.array_equal(a, b): st.add(tuple(int(x) for x in a - b))
        for s in spec.get('extra_steps', []): st.add(tuple(s)); st.add(tuple(-x for x in s))
        self.steps = np.array(sorted(st), dtype=np.int64)
    def count_vectors(self, mins, maxs=None):
        """all integer vectors n (per label) with sum n_l vol6_l = 6 det, n_l >= mins[l] (exact)"""
        tgt = 6*self.detB; names = self.names; out = []
        ub = [int(np.floor(zf(tgt)/zf(self.vol6[l]) + 1e-9)) for l in names]
        for n in itertools.product(*[range(mins.get(l, 0), ub[i] + 1) for i, l in enumerate(names)]):
            if maxs and any(n[i] > maxs.get(l, 10**9) for i, l in enumerate(names)): continue
            s = sum((self.vol6[l]*n[i] for i, l in enumerate(names)), np.zeros(2, np.int64))
            if np.array_equal(s, tgt): out.append(dict(zip(names, n)))
        return out

def solve(spec, lat, R2, tmax, out, mins=None, maxs=None, hook=None, max_samples=6000, seed=1, case=None):
    t0 = time.time(); rng = np.random.default_rng(seed); mins = mins or {}
    tor = MTorus(spec, lat, R2)
    res = {'case': case, 'kind': spec['name'], 'lattice': lat, 'R2': R2, 'det_lattice': tor.detB.tolist(),
           'vol6': {l: v.tolist() for l, v in tor.vol6.items()}}
    cvs = tor.count_vectors(mins, maxs); res['count_vectors'] = cvs
    say(f'== {case} {spec["name"]} lattice {lat} R2 {R2}: det {tor.detB.tolist()}, count vectors {cvs}')
    if not cvs:
        res['verdict'] = 'UNSAT (no count vector: volume)'; say(f'RESULT {case} {lat}: ' + res['verdict'])
        json.dump(res, open(out + '.json', 'w'), indent=1); return res
    cl, X, plc, S, shifts, lamS = tsat.build(tor, max_samples, rng)
    res.update(classes=len(cl), placements=len(plc))
    lab = [tor.labels[o] for o, c in plc]
    if not plc or any(not any(l == L for l in lab) for L in tor.names if max(cv[L] for cv in cvs) > 0 and min(cv[L] for cv in cvs) > 0):
        res['verdict'] = 'UNSAT (a required kind has no placement fitting the torus)'; say(f'RESULT {case} {lat}: ' + res['verdict'])
        json.dump(res, open(out + '.json', 'w'), indent=1); return res
    inc = tsat.Incidence(tor, X, plc, shifts, lamS); m = tor.P[0].m
    pool = IDPool(start_from=len(plc) + 1); sol = Solver(name=os.environ.get('MSAT_SOLVER', 'g4'))
    def add_point(s, den):
        old = inc.m; inc.m = den; cl_, op_ = inc.contain(s); inc.m = old
        if not cl_: return 'empty'
        sol.add_clause([i + 1 for i in cl_])
        if len(op_) > 1: sol.append_formula(CardEnc.atmost(lits=[i + 1 for i in op_], bound=1, vpool=pool, encoding=EncType.seqcounter).clauses)
        return len(op_)
    for j, s in enumerate(S):
        if add_point(s, m) == 'empty': raise RuntimeError('centroid sample covered by no placement')
    # per count vector: exact cardinality per label (sequential counter, both directions), each clause guarded by a selector
    # literal s_cv; the solve for that count vector assumes s_cv.
    bylab = {L: [i + 1 for i in range(len(plc)) if lab[i] == L] for L in tor.names}
    sel = {}
    for ci, cv in enumerate(cvs):
        if any(cv[L] > len(bylab[L]) for L in tor.names): continue
        sv = pool.id(('cv', ci)); sel[ci] = sv
        for L in tor.names:
            k, lits = cv[L], bylab[L]
            if not lits: continue
            if k == 0: [sol.add_clause([-sv, -l]) for l in lits]; continue
            for cls in CardEnc.equals(lits=lits, bound=k, vpool=pool, encoding=EncType.seqcounter).clauses: sol.add_clause(cls + [-sv])
    sol.add_clause([i + 1 for i, (o, c) in enumerate(plc) if c == 0])
    if hook is not None:
        info = hook(tor, cl, X, plc, shifts, lamS, sol, pool)
        res['hook'] = info; say(f'hook: {info}')
        if info.get('impossible'):
            res['verdict'] = 'UNSAT (hook: ' + info['impossible'] + ')'; say(f'RESULT {case} {lat}: ' + res['verdict'])
            json.dump(res, open(out + '.json', 'w'), indent=1); return res
    def assumptions(cv):
        ci = cvs.index(cv); return [sel[ci]] if ci in sel else None
    say(f'encoded: {len(plc)} placements, {len(S)} samples ({time.time() - t0:.0f} s)')
    verdicts = []; tiling = None; rounds = 0; undecided = False
    for cv in cvs:
        a = assumptions(cv)
        if a is None: verdicts.append((cv, 'UNSAT (count exceeds placements)')); continue
        while True:
            rounds += 1; left = tmax - (time.time() - t0)
            if left <= 0: verdicts.append((cv, 'UNDECIDED (time cap)')); undecided = True; break
            tm = threading.Timer(left, sol.interrupt); tm.start()
            r = sol.solve_limited(assumptions=a, expect_interrupt=True); tm.cancel(); sol.clear_interrupt()
            if r is None: verdicts.append((cv, 'UNDECIDED (time cap)')); undecided = True; break
            if r is False: verdicts.append((cv, 'UNSAT')); break
            model = sol.get_model(); chosen = [i for i in range(len(plc)) if model[i] > 0]
            bad = tsat.check_tiling(tor, X, plc, chosen, shifts, lamS)
            if not bad:
                vol = sum((tor.vol6[lab[i]] for i in chosen), np.zeros(2, np.int64))
                assert np.array_equal(vol, 6*tor.detB), ('model volume differs from the lattice volume', cv, len(chosen))
                verdicts.append((cv, 'SAT')); tiling = chosen; break
            for a_, b_, li, d in bad[:50]:
                w = tsat.witness_point(tor, X, plc, a_, b_, d)
                if w is None: sol.add_clause([-(a_ + 1), -(b_ + 1)] if a_ != b_ else [-(a_ + 1)]); continue
                add_point(*w)
            if rounds % 20 == 0: say(f'  round {rounds}: {cv} model {len(chosen)} pieces, {len(bad)} overlaps ({time.time() - t0:.0f} s)')
        if tiling is not None or undecided: break
    verdict = 'SAT' if tiling is not None else ('UNDECIDED (time cap)' if undecided else 'UNSAT')
    res.update(verdict=verdict, per_count_vector=[[cv, v] for cv, v in verdicts], rounds=rounds, seconds=round(time.time() - t0, 1))
    if tiling is not None:
        vol = sum((tor.vol6[lab[i]] for i in tiling), np.zeros(2, np.int64))
        res['volume_check'] = bool(np.array_equal(vol, 6*tor.detB))
        res['tiling'] = [{'template': int(plc[i][0]), 'label': lab[i], 'apex_module_coords': list(map(int, cl[plc[i][1]])),
                          'apex_xyz': zf(X[plc[i][1]]).round(6).tolist(), 'apex_exact': X[plc[i][1]].tolist()} for i in tiling]
        if hook is not None and hasattr(hook, 'witness'): res['hook_witness'] = hook.witness(sol.get_model())
    say(f'RESULT {case} {spec["name"]} lattice {lat} R2 {R2}: {verdict} ({time.time() - t0:.0f} s)' + (f" pieces {len(tiling)} volume ok {res['volume_check']}" if tiling else ''))
    json.dump(res, open(out + '.json', 'w'), indent=1, default=str)
    return res
