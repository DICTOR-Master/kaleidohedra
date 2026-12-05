#!/usr/bin/env python3
"""Do plan B's new shapes fill space? (DICTO 5 Dec "1 ok"; with Claude (Anthropic)).
Each shape (a union of copies of the TRD trapezoid pyramid, exact integer TRDP coordinates from z_shapes_grid.py) is one piece kind;
its orientations are the 24 of the hexagonal close-packed frame group; translations on the vertex module; every sublattice of the
module with N <= NMAX copies of the shape per period, up to the frame group (same engine and lattice reduction as run.py trdp).
Per shape: stop at the first SAT level. Positive control: the oblique prism (plan A, 2 copies), which must be SAT.
Usage: run_shapes.py WORKERS TCAP NMAX GLUE.json"""
import sys, os, json, time, itertools, contextlib, io
from multiprocessing import Pool
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import msat, kinds, tsat, geom
from sympy.matrices.normalforms import hermite_normal_form
import sympy as sp
W, TCAP, NMAX, GJ = int(sys.argv[1]), float(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
DATA = os.path.join(HERE, '..', 'data', 'shapes'); os.makedirs(DATA, exist_ok=True)
say = lambda *a: print(*a, flush=True)
base = kinds.trdp(); G = base['group']; MB = base['module_basis']
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
Zi = next(np.array(T, float) for T, l in zip(base['templates'], base['labels']) if l == 'Z'); c0 = (Zi @ A.T).mean(0); Ai = np.linalg.inv(A)
from scipy.spatial import ConvexHull
def corners(P):
    X = np.unique(np.vstack(P), axis=0); h = ConvexHull(X.astype(float)); return X[sorted(set(h.vertices))]
shapes = {}
for k, cl in enumerate(json.load(open(GJ))['classes']):
    pcs = [np.rint((np.array(V) + c0) @ Ai.T).astype(np.int64) for V in cl['pieces']]
    S = corners(pcs)
    name = cl.get('name') or {0: 'a_octahedron', 1: 'b_prism_control', 2: 'c_hexahedron', 3: 'd_octahedron_pentagon', 4: 'e_truncated_prism'}[k]
    if not cl.get('name') and k == 4: continue                                                     # plan A: already known to tile (column blocks)
    if os.environ.get('SHAPES') and name not in os.environ['SHAPES'].split(',') + ['b_prism_control']: continue   # the control always runs
    T = []; seen = set()
    for g in G:
        Sg = S @ g.T; key = tuple(sorted(map(tuple, Sg - Sg.min(0))))
        if key not in seen: seen.add(key); T.append(Sg)
    shapes[name] = ({'name': name, 'E': base['E'], 'templates': T, 'labels': ['S'] * len(T), 'extra_steps': [], 'module_basis': MB}, cl['n'])
def sublattices(n):
    for a in range(1, n + 1):
        if n % a: continue
        for d in range(1, n // a + 1):
            if (n // a) % d: continue
            f = n // (a * d)
            for b in range(a):
                for c in range(a):
                    for e in range(d): yield np.array([[a, 0, 0], [b, d, 0], [c, e, f]], dtype=np.int64)
def hnf(M):
    H = hermite_normal_form(sp.Matrix(M).T).T
    return tuple(tuple(int(x) for x in H.row(i)) for i in range(H.rows) if any(H.row(i)))
def reduced_lattices(n):
    MBi = np.linalg.inv(MB.astype(float)); out = {}
    for H in sublattices(n):
        L = H @ MB; keys = []
        for g in G:
            Lg = L @ g.T; C = np.rint(Lg @ MBi).astype(np.int64); assert (C @ MB == Lg).all(); keys.append(hnf(C.tolist()))
        kk = min(keys)
        if kk not in out: out[kk] = np.array(kk) @ MB
    return [v.tolist() for v in out.values()]
def task(args):
    name, lat = args; spec = shapes[name][0]
    tag = name + '_' + '_'.join('.'.join(map(str, v)) for v in lat).replace('-', 'm'); buf = io.StringIO(); t0 = time.time()
    try:
        with contextlib.redirect_stdout(buf): r = msat.solve(spec, lat, 0, TCAP, os.path.join(DATA, tag), mins={'S': 1}, case=name)
        v = r['verdict']
    except Exception as e: v = 'ERROR ' + repr(e)[:120]
    return name, lat, v, round(time.time() - t0, 1)
det_M = abs(round(np.linalg.det(MB.astype(float))))
v6Z = int(tsat.exact_volume6(geom.Piece(base['templates'][0], base['E']))[0])
if __name__ == '__main__':
    t0 = time.time(); summary = {}
    with Pool(W) as pool:
        for name, (spec, ncop) in shapes.items():
            v6 = v6Z * ncop; found = None; tried = 0
            say(f'== {name}: {ncop} copies of the pyramid, {len(spec["templates"])} orientations')
            for n_idx in range(1, 400):
                if (6 * det_M * n_idx) % v6: continue
                N = 6 * det_M * n_idx // v6
                if N > NMAX: break
                jobs = [(name, L) for L in reduced_lattices(n_idx)]
                res = pool.map(task, jobs); tried += len(res)
                for _, lat, v, sec in res: say(f'RESULT {name} N={N} lattice {lat}: {v} ({sec} s)')
                say(f'PROGRESS {name} level N={N}: {len(res)} lattices ({time.time() - t0:.0f} s)')
                sat = [lat for _, lat, v, _ in res if v == 'SAT']
                if sat: found = (N, sat[0]); break
            summary[name] = {'copies': ncop, 'tiles': found is not None, 'first': found, 'lattices_tried': tried, 'NMAX': NMAX}
            say(f'SUMMARY {name}: ' + (f'SAT at N={found[0]} lattice {found[1]}' if found else f'no tiling up to N={NMAX} ({tried} lattices)'))
    json.dump(summary, open(os.path.join(DATA, f'summary_N{NMAX}.json'), 'w'), indent=1)
    ok = summary.get('b_prism_control', summary.get('trd_trapezoid_bipyramid_control', {})).get('tiles', False)
    say('CONTROL (prism or trapezoid bipyramid) found: ' + str(ok)); say('FINAL ok' if ok else 'FINAL FAIL')
