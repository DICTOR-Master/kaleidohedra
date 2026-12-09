# DICTO · dictospheres.com — is alternative B RIGID? (DICTO's bottle frame: one octet course of 0.31 m bottle units round an empty
# core; 12-cap nodes.) Exact infinitesimal rigidity of the pin-jointed bar framework of every vessel of vessels.py: rank of the
# rigidity matrix against 3j - 6, flexes = 3j - 6 - rank, self-stresses = b - rank. With Claude (Anthropic).
#
# Rigidity matrix (Maxwell 1864; e.g. Graver, Servatius and Servatius, Combinatorial Rigidity, 1993): one row per strut ij, with
# p_i - p_j in the three columns of node i and p_j - p_i in those of node j. Nodes are integer points (fcc, strut sqrt2), so the
# matrix is an integer matrix and its rank is computed EXACTLY over the integers (= over Q) with FLINT's fmpz_mat.rank, and again
# modulo two primes as a cross-check (rank mod p <= rank over Q for any integer matrix; rank over Q <= 3j - 6 for any framework
# spanning space, so rank mod p = 3j - 6 alone already certifies infinitesimal rigidity).
# Square panels as rigid plates: each plate is a rigid body (6 columns: v, w) pinned at its 4 corners (rows u_i - v - w x p_i = 0);
# the whole is rigid iff rank = 3j + 6P - 6.
# Single-strut redundancy: a strut lies in the support of some self-stress mod p  =>  its row is in the span of the other rows mod p
# =>  the frame without it still has rank mod p = 3j - 6  =>  still rigid over Q (exact certificate, no probability).
# Usage: rigidity.py [case-name filters]   (no filter: all cases; the controls always run)
import json, os, sys, time, itertools
from collections import Counter
import flint
from rigidity_frame import frame
from vessels import CASES

T0 = time.time()
HERE = os.path.dirname(os.path.abspath(__file__)); LOG = os.path.join(HERE, '..', 'logs')
PRIMES = (2**61 - 1, 1000000007)
ONLY = sys.argv[1:]
REDUNDANCY = ('TO-t4', 'TO-t5', 'TO-t6')                     # DICTO's vessels (the stress nullspace is the slow step)
PLATES = ('TO-t4', 'TO-t5', 'TO-t6', 'CO-t3', 'CO-t5', 'box-node-n2', 'box-node-n4')


def rmat(nodes, bars, plates=(), ring=None):
    """Rigidity matrix (bars, then 3 rows per plate corner). ring None: fmpz_mat; else a prime (nmod_mat). Columns: 3 per node,
    then 6 per plate (v, w)."""
    m = len(bars) + 3 * sum(len(pl) for pl in plates); n = 3 * len(nodes) + 6 * len(plates)
    M = flint.fmpz_mat(m, n) if ring is None else flint.nmod_mat(m, n, ring)
    put = (lambda r, c, v: M.__setitem__((r, c), v)) if ring is None else (lambda r, c, v: M.__setitem__((r, c), v % ring))
    for r, (i, j) in enumerate(bars):
        for k in range(3):
            d = nodes[i][k] - nodes[j][k]
            if d: put(r, 3 * i + k, d); put(r, 3 * j + k, -d)
    r = len(bars); c0 = 3 * len(nodes)
    for q, pl in enumerate(plates):
        cv = c0 + 6 * q
        for i in pl:
            x = nodes[i]
            # u_i - v - w x x = 0 ; (w x x) = (w2 x3 - w3 x2, w3 x1 - w1 x3, w1 x2 - w2 x1)
            for k in range(3):
                put(r + k, 3 * i + k, 1); put(r + k, cv + k, -1)
            if x[2]: put(r + 0, cv + 4, -x[2]); put(r + 1, cv + 3, x[2])
            if x[1]: put(r + 0, cv + 5, x[1]); put(r + 2, cv + 3, -x[1])
            if x[0]: put(r + 1, cv + 5, -x[0]); put(r + 2, cv + 4, x[0])
            r += 3
    return M


def ranks(nodes, bars, plates=(), primes=PRIMES, exact=True):
    rp = [rmat(nodes, bars, plates, p).rank() for p in primes]
    rq = rmat(nodes, bars, plates).rank() if exact else None
    return rq, rp


def report(nodes, bars, plates=(), primes=PRIMES, exact=True):
    """exact=False: rank over Q not computed; rank_Q is then reported as the mod-p rank, which is a LOWER bound for it (and so
    exact whenever it equals 3j - 6; flexes are then an upper bound, self-stresses a lower bound)."""
    rq, rp = ranks(nodes, bars, plates, primes, exact)
    if rq is None: rq = max(rp)
    dof = 3 * len(nodes) + 6 * len(plates) - 6
    rows = len(bars) + 3 * sum(len(pl) for pl in plates)
    return {'j': len(nodes), 'b': len(bars), 'plates': len(plates), 'rank_Q': rq, 'rank_mod_p': rp, 'dof_3j-6': dof,
            'flexes': dof - rq, 'self_stresses': rows - rq, 'rigid': rq == dof, 'maxwell_b-(3j-6)': rows - dof}


def stress_support(nodes, bars, p=PRIMES[0]):
    """Struts in the support of some self-stress mod p (left kernel of the rigidity matrix)."""
    m, n = len(bars), 3 * len(nodes)
    MT = flint.nmod_mat(n, m, p)
    for r, (i, j) in enumerate(bars):
        for k in range(3):
            d = nodes[i][k] - nodes[j][k]
            if d: MT[3 * i + k, r] = d % p; MT[3 * j + k, r] = (-d) % p
    X, nul = MT.nullspace()
    sup = {r for r in range(m) if any(int(X[r, c]) for c in range(nul))}
    return sup, nul


def surface_frame(nodes, bars, on, which):
    """Sub-frame of one surface layer: its nodes, and the struts whose two ends lie in one common plane of that surface (so the
    sub-frame is the triangle-and-square net of the surface). Also returns how many struts join two nodes of the surface
    without lying in it (chords; 0 expected)."""
    keep = [i for i in range(len(nodes)) if any(w == which for w, _ in on(i))]
    ix = {v: k for k, v in enumerate(keep)}
    sb, chords = [], 0
    for a, b in bars:
        if a in ix and b in ix:
            if {x for x in on(a) if x[0] == which} & {x for x in on(b) if x[0] == which}: sb.append((ix[a], ix[b]))
            else: chords += 1
    return [nodes[i] for i in keep], sb, chords


# ---------------- controls ----------------
def controls():
    C = {}
    octa = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
    ob = [(i, j) for i, j in itertools.combinations(range(6), 2) if sum(a * b for a, b in zip(octa[i], octa[j])) == 0]
    C['octahedron'] = report(octa, ob)                       # 12 bars, rigid (Cauchy 1813; Dehn 1916)
    cube = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
    cb = [(i, j) for i, j in itertools.combinations(range(8), 2) if sum(abs(a - b) for a, b in zip(cube[i], cube[j])) == 1]
    C['cube'] = report(cube, cb)                             # 12 bars, 6 flexes (one per square face)
    diag = []
    for ax in range(3):
        for v in (0, 1):
            f = [i for i in range(8) if cube[i][ax] == v]
            a = f[0]; b = next(i for i in f if sum(abs(s - t) for s, t in zip(cube[a], cube[i])) == 2); diag.append((a, b))
    C['cube + one diagonal per face'] = report(cube, cb + diag)   # 18 bars, rigid
    sqf = [tuple(i for i in range(8) if cube[i][ax] == v) for ax in range(3) for v in (0, 1)]
    sqf = [(f[0], f[1], f[3], f[2]) for f in sqf]
    C['cube + 6 square plates'] = report(cube, cb, sqf)       # rigid
    C['cube + 5 square plates'] = report(cube, cb, sqf[:5])   # rigid (a box with one open face: 5 plates are enough? reported)
    pyr = [(0, 0, 0), (1, 1, 0), (2, 0, 0), (1, -1, 0), (1, 0, 1)]   # square pyramid: 8 bars, 1 flex
    pb = [(0, 1), (1, 2), (2, 3), (3, 0), (0, 4), (1, 4), (2, 4), (3, 4)]
    C['square pyramid (half-octahedron)'] = report(pyr, pb)
    ok = (C['octahedron']['rigid'] and C['octahedron']['self_stresses'] == 0 and C['cube']['flexes'] == 6
          and C['cube + one diagonal per face']['rigid'] and C['cube + 6 square plates']['rigid']
          and C['square pyramid (half-octahedron)']['flexes'] == 1)
    return C, ok


if __name__ == '__main__':
    C, cok = controls()
    for k, v in C.items(): print('control', k, v, flush=True)
    res = {}; allok = cok
    todo = [x for x in CASES if not ONLY or any(o == x[0] or x[0].startswith(o) for o in ONLY)]
    for step, (name, c, p, q) in enumerate(todo):
        print(f'PROGRESS {step}/{len(todo)} {name}', flush=True)
        t = time.time()
        nodes, bars, squares, sector, layer, on = frame(c, p, q)
        r = report(nodes, bars)
        r['squares_out_in'] = dict(Counter(s for _, s in squares))
        r['valences'] = dict(sorted(Counter(Counter(v for e in bars for v in e).values()).items()))
        # square panels as rigid plates (a triangle plate adds nothing: its 3 sides are struts)
        if name in PLATES:
            rp_ = report(nodes, bars, [s for s, _ in squares], primes=PRIMES[:1], exact=False)
            r['with_square_plates'] = {k: rp_[k] for k in ('rank_Q', 'rank_mod_p', 'dof_3j-6', 'flexes', 'self_stresses', 'rigid')}
        else: r['with_square_plates'] = {'rigid': True, 'flexes': 'not run (frame already rigid; plates only add constraints)'}
        # each surface layer alone (the outer and inner skins of triangles and squares, without the struts between them)
        for which in ('outer', 'inner'):
            sn, sb, ch = surface_frame(nodes, bars, on, which)
            rs = report(sn, sb, primes=PRIMES[:1], exact=False)
            r[which + '_surface_alone'] = {k: rs[k] for k in ('j', 'b', 'rank_Q', 'flexes', 'self_stresses', 'rigid')}
            r[which + '_surface_alone']['chords'] = ch
        # negative control: one outer node keeps only 2 of its struts -> it must hinge (exactly 1 flex)
        i0 = next(i for i in range(len(nodes)) if layer(i) == 'outer')
        mine = [e for e in bars if i0 in e]
        nb = [e for e in bars if i0 not in e] + mine[:2]
        rn = report(nodes, nb, primes=PRIMES[:1], exact=False)
        r['NEG_node_with_2_struts'] = {'flexes': rn['flexes'], 'rank_Q': rn['rank_Q']}
        if name in REDUNDANCY:
            sup, nul = stress_support(nodes, bars)
            r['struts_in_some_self_stress_mod_p'] = len(sup); r['stress_nullity_mod_p'] = nul
            r['every_single_strut_removable'] = (len(sup) == len(bars))
            # direct check of the certificate on one strut
            rr = rmat(nodes, bars[1:]).rank(); r['check_remove_strut0_rank_Q'] = rr
        ok = (r['rigid'] and all(x == r['rank_Q'] for x in r['rank_mod_p']) and r['self_stresses'] == r['maxwell_b-(3j-6)']
              and r['NEG_node_with_2_struts']['flexes'] == 1 and r['with_square_plates']['rigid'])
        if name in REDUNDANCY:
            ok = ok and r['stress_nullity_mod_p'] == r['self_stresses'] and r['check_remove_strut0_rank_Q'] == r['dof_3j-6']
        r['ok'] = ok; allok = allok and ok; res[name] = r
        print(name, {k: r[k] for k in ('j', 'b', 'rank_Q', 'rank_mod_p', 'dof_3j-6', 'flexes', 'self_stresses', 'squares_out_in')},
              'plates', r['with_square_plates']['flexes'], 'outer alone', r['outer_surface_alone'], 'inner alone', r['inner_surface_alone'],
              'NEG', r['NEG_node_with_2_struts'], {k: r[k] for k in r if k.startswith(('struts_in', 'every', 'check'))},
              'ok', ok, f'{time.time() - t:.0f}s', flush=True)
    os.makedirs(LOG, exist_ok=True)
    tag = 'rigidity' + ('-' + '-'.join(ONLY) if ONLY else '')
    json.dump({'controls': C, 'results': res}, open(os.path.join(LOG, tag + '.json'), 'w'), indent=1, default=str)
    print(f'time {time.time() - T0:.0f}s')
    print('checks:', '(controls: octahedron rigid 0 stresses, cube 6 flexes, braced cube rigid, '
          'square pyramid 1 flex; every vessel: rank over Q = rank mod both primes = 3j - 6, stresses = Maxwell excess, '
          'square plates keep it rigid, negative 2-strut node gives exactly 1 flex)')
    print('FINAL ok' if allok else 'FINAL FAIL')
