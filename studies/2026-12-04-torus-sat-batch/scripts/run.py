#!/usr/bin/env python3
"""Driver for the torus-SAT batch of 4 Dec 2026 (with Claude (Anthropic)).
Usage: run.py PART WORKERS TCAP [options]
  PART = info | r12 | trdp | cto
  r12  NMAX     : the ten wedge combinations of #93 Table 1 for R12, every period lattice of index n (N = 3n/4 pieces, N <= NMAX) in Z^3,
                  up to the cube group; per combination stop at the first SAT level
  trdp NMAX     : TRD pyramid control (hcp, must be SAT) + Z alone + a Z not in a whole TRD; all sublattices of the vertex module with
                  N <= NMAX, up to the hexagonal frame group
  cto  LISTFILE R2 : C + T + O, lattices from LISTFILE (cto_lattices.py), height bound R2
Prints PROGRESS lines and one RESULT line per instance; writes data/<case>/<...>.json."""
import sys, os, json, time, itertools
from multiprocessing import Pool
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
PART = sys.argv[1]
if PART == 'cto': os.environ['GEOM_RING'] = 'sqrt2'
import msat, kinds
DATA = os.path.join(HERE, '..', 'data')
def say(*a): print(*a, flush=True)
COMBOS = [  # #93 Table 1, R12: wedges pi/3, pi/2, 2pi/3 round an edge (sum 2pi) or on a face (sum pi; 'F' = the face of the other tile)
    ('E600', {60: 6}), ('E320', {60: 3, 90: 2}), ('E040', {90: 4}), ('E401', {60: 4, 120: 1}), ('E121', {60: 1, 90: 2, 120: 1}),
    ('E202', {60: 2, 120: 2}), ('E003', {120: 3}),
    ('F300', {60: 3, 'F': 1}), ('F020', {90: 2, 'F': 1}), ('F101', {60: 1, 120: 1, 'F': 1})]

def hnf(M):
    import sympy as sp
    from sympy.matrices.normalforms import hermite_normal_form
    H = hermite_normal_form(sp.Matrix(M).T).T
    return tuple(tuple(int(x) for x in H.row(i)) for i in range(H.rows) if any(H.row(i)))
def sublattices(n):
    for a in range(1, n + 1):
        if n % a: continue
        for d in range(1, n // a + 1):
            if (n // a) % d: continue
            f = n // (a*d)
            for b in range(a):
                for c in range(a):
                    for e in range(d):
                        yield np.array([[a, 0, 0], [b, d, 0], [c, e, f]], dtype=np.int64)
def reduced_lattices(MB, group, n):
    """sublattices of index n of the module with basis rows MB, one per orbit of the group (acting on coordinates); returned as
    bases in real (k = 3) coordinates"""
    MBi = np.linalg.inv(MB.astype(float)); out = {}
    for H in sublattices(n):
        L = H @ MB; keys = []
        for g in group:
            Lg = L @ g.T; C = np.rint(Lg @ MBi).astype(np.int64); assert (C @ MB == Lg).all()
            keys.append(hnf(C.tolist()))
        k = min(keys)
        if k not in out: out[k] = (np.array(k) @ MB)
    return [v.tolist() for v in out.values()]

def task(args):
    case, specname, lat, R2, tcap, extra = args
    spec = SPECS[specname]
    out = os.path.join(DATA, case.split(':')[0] + os.environ.get('R12_SCALE', '1').replace('1', '')); os.makedirs(out, exist_ok=True)
    tag = case.replace(':', '_') + (f'_R{R2}' if R2 else '') + '_' + '_'.join('.'.join(map(str, v)) for v in lat).replace('-', 'm')
    hook = None
    if extra.get('combo'): hook = kinds.ComboHook(dict(COMBOS)[extra['combo']])
    if extra.get('notwhole'): hook = kinds.NotWholeHook(spec, 'Z')
    import contextlib, io
    buf = io.StringIO()
    t0 = time.time()
    try:
        with contextlib.redirect_stdout(buf):
            r = msat.solve(spec, lat, R2, tcap, os.path.join(out, tag), mins=extra.get('mins'), maxs=extra.get('maxs'), hook=hook, case=case)
        v = r['verdict']
    except Exception as e:
        v = f'ERROR {type(e).__name__}: {e}'
    open(os.path.join(out, tag + '.log'), 'w').write(buf.getvalue())
    return case, lat, v, round(time.time() - t0, 1), os.path.join(out, tag + '.json')

SPECS = {}
def init():
    if PART == 'r12' or PART == 'info': SPECS['R12'] = kinds.r12()
    if PART == 'trdp' or PART == 'info': SPECS['TRDP'] = kinds.trdp()
    if PART == 'cto' or PART == 'info': SPECS['CTO'] = kinds.cto()
init()

if __name__ == '__main__':
    W = int(sys.argv[2]); TCAP = float(sys.argv[3]); t0 = time.time()
    summary = []
    if PART == 'info':
        for k, s in SPECS.items():
            from collections import Counter
            say(k, 'templates', len(s['templates']), dict(Counter(s['labels'])), 'module basis', s['module_basis'].tolist())
        say('FINAL ok' if SPECS and all(len(s['templates']) == len(s['labels']) for s in SPECS.values()) else 'FINAL FAIL'); sys.exit()
    if PART == 'r12':
        NMAX = int(sys.argv[4]); spec = SPECS['R12']; G = kinds.signed_perms()
        open_combos = [c for c, _ in COMBOS] if len(sys.argv) <= 5 else sys.argv[5].split(',')
        SC = int(os.environ.get('R12_SCALE', '1')); levels = [n for n in range(4*SC**3, 4*SC**3*NMAX//3 + 1, 4*SC**3)]
        found = {}
        with Pool(W) as pool:
            for li, n in enumerate(levels):
                lats = reduced_lattices(spec['module_basis'], G, n)
                todo = [(f'r12:{c}', 'R12', L, 0, TCAP, {'combo': c}) for c in open_combos if c not in found for L in lats]
                say(f'PROGRESS {li/len(levels):.3f} level n={n} N={3*n//(4*SC**3)}: {len(lats)} lattices, {len(todo)} instances, open {[c for c in open_combos if c not in found]} ({time.time()-t0:.0f} s)')
                for case, lat, v, sec, f in pool.imap_unordered(task, todo):
                    c = case.split(':')[1]; say(f'RESULT {case} N={3*n//(4*SC**3)} lattice {lat}: {v} ({sec} s)'); summary.append([case, 3*n//(4*SC**3), lat, v, f])
                    if v == 'SAT' and c not in found: found[c] = f
                if all(c in found for c in open_combos): break
        say('SUMMARY found: ' + json.dumps(found))
        undec = [s for s in summary if not (s[3] == 'SAT' or s[3].startswith('UNSAT'))]
        json.dump({'summary': summary, 'found': found, 'levels': levels}, open(os.path.join(DATA, f'r12_summary_S{SC}_N{NMAX}.json'), 'w'), indent=0)
        say(f'not decided or error: {len(undec)}'); [say('  ', u) for u in undec[:20]]
        ok = not any(s[3].startswith('ERROR') for s in summary); say('FINAL ok' if ok else 'FINAL FAIL (errors)'); sys.exit(0 if ok else 1)
    if PART == 'trdp':
        NMAX = int(sys.argv[4]); spec = SPECS['TRDP']; G = spec['group']
        det_M = abs(round(np.linalg.det(spec['module_basis'].astype(float))))
        # vol6 of one pyramid in these coordinates
        import tsat, geom
        v6 = int(tsat.exact_volume6(geom.Piece(spec['templates'][0], spec['E']))[0])
        say(f'module det {det_M}, 6 vol(pyramid) {v6}')
        # positive control: the hcp lattice a1, a2, 2c (2 atoms, N = 24); in scaled coordinates (3,0,0), (0,3,0), (0,0,8)
        jobs = [('trdp:control_hcp', 'TRDP', [[3, 0, 0], [0, 3, 0], [0, 0, 8]], 0, TCAP, {'mins': {'Z': 1}})]
        for n_idx in range(1, 200):
            N = 6*det_M*n_idx // v6 if (6*det_M*n_idx) % v6 == 0 else None
            if N is None: continue
            if N > NMAX: break
            for L in reduced_lattices(spec['module_basis'], G, n_idx):
                jobs.append(('trdp:Z_alone', 'TRDP', L, 0, TCAP, {'maxs': {'R': 0}}))
                jobs.append(('trdp:Z_not_whole', 'TRDP', L, 0, TCAP, {'notwhole': True}))
        say(f'{len(jobs)} instances')
        res = []
        with Pool(W) as pool:
            for i, (case, lat, v, sec, f) in enumerate(pool.imap_unordered(task, jobs)):
                say(f'RESULT {case} lattice {lat}: {v} ({sec} s)'); res.append([case, lat, v, f])
                if i % 10 == 0: say(f'PROGRESS {i/len(jobs):.3f} ({time.time()-t0:.0f} s)')
        json.dump(res, open(os.path.join(DATA, f'trdp_summary_N{NMAX}.json'), 'w'), indent=0)
        ctrl = [r for r in res if r[0] == 'trdp:control_hcp']
        for c in sorted(set(r[0] for r in res)):
            from collections import Counter
            say(c, dict(Counter(r[2] for r in res if r[0] == c)))
        ok = ctrl and ctrl[0][2] == 'SAT' and not any(r[2].startswith('ERROR') for r in res)
        say('CONTROL hcp TRD tiling found: ' + str(bool(ctrl and ctrl[0][2] == 'SAT')))
        say('FINAL ok' if ok else 'FINAL FAIL')
    if PART == 'cto':
        lst = json.load(open(sys.argv[4])); R2s = [int(x) for x in sys.argv[5].split(',')]
        jobs = [('cto:CTO', 'CTO', L['basis_real'], R2, TCAP, {'mins': {'C': 1, 'T': 1, 'O': 1}}) for R2 in R2s for L in lst]
        say(f'{len(jobs)} instances')
        res = []
        with Pool(W) as pool:
            for i, (case, lat, v, sec, f) in enumerate(pool.imap_unordered(task, jobs)):
                say(f'RESULT {case} lattice {lat}: {v} ({sec} s)'); res.append([case, lat, v, f])
                say(f'PROGRESS {(i+1)/len(jobs):.3f} ({time.time()-t0:.0f} s)')
        json.dump(res, open(os.path.join(DATA, 'cto_summary_' + os.path.basename(sys.argv[4]).replace('.json', '') + f'_R{sys.argv[5]}.json'), 'w'), indent=0)
        from collections import Counter; say(dict(Counter(r[2] for r in res)))
        say('FINAL ok' if not any(r[2].startswith('ERROR') for r in res) else 'FINAL FAIL')
