# DICTO · dictospheres.com — float scan of the in-plane angle θ for every hexagon kind × group (step 0.01°, then bisection to 1e-11
# rad at every change of the labelled hull face structure). Finds the events (angles where the hull is not the generic one of the
# neighbouring interval) and the generic structure of every interval. The events are made exact in exact.py. With Claude (Anthropic).
# usage: scan.py KINDS GROUPS [step_deg]    e.g. scan.py 1,2 T,O,I 0.01
import os, sys, json, math, time
from collections import Counter
from multiprocessing import Pool
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from pacioli import GROUPS, FAMILY, merged_faces
LOG = os.path.join(HERE, '..', 'logs')

_kinds = None
def kinds_float():
    global _kinds
    if _kinds is None:
        from kinds import KINDS
        _kinds = {}
        for kd, r in KINDS.items():
            _kinds[kd] = {'rot': r['rot_order'], 'place': {f: (np.array([[float(z) for z in a] for a in pl['A']]), np.array(pl['m'], float)) for f, pl in r['place'].items()}}
        json.dump({str(k): {'rot': v['rot'], 'place': {f: (A.tolist(), m.tolist()) for f, (A, m) in v['place'].items()}} for k, v in _kinds.items()},
                  open(os.path.join(LOG, 'kinds_float.json'), 'w'))
    return _kinds


def load_case(kd, gname):
    kf = json.load(open(os.path.join(LOG, 'kinds_float.json')))[str(kd)]
    fam = '3' if '3' in kf['place'] else FAMILY[gname]
    A, m = (np.array(x) for x in kf['place'][fam]); mn = m / np.linalg.norm(m)
    B = np.cross(mn, A)
    G = np.array([[[float(x) for x in r] for r in g] for g in GROUPS[gname]])
    GA = np.einsum('gij,kj->gki', G, A).reshape(-1, 3); GB = np.einsum('gij,kj->gki', G, B).reshape(-1, 3)
    # labels that coincide for all θ (two generic angles) share one representative
    def P(t): return math.cos(t) * GA + math.sin(t) * GB
    P1, P2 = P(0.3711), P(1.1234); rep = list(range(len(GA)))
    for i in range(len(GA)):
        for j in range(i):
            if rep[j] == j and np.abs(P1[i] - P1[j]).max() < 1e-9 and np.abs(P2[i] - P2[j]).max() < 1e-9: rep[i] = j; break
    keep = sorted(set(rep))
    return GA[keep], GB[keep], keep, kf['rot']


def sig(GA, GB, t, tol=1e-9):
    P = math.cos(t) * GA + math.sin(t) * GB
    faces, ext = merged_faces(P, tol)
    return frozenset(faces)


def summary(GA, GB, t, tol=1e-7):
    P = math.cos(t) * GA + math.sin(t) * GB
    # coincident points
    cl = list(range(len(P)))
    for i in range(len(P)):
        for j in range(i):
            if cl[j] == j and np.abs(P[i] - P[j]).max() < tol: cl[i] = j; break
    U = sorted(set(cl)); Pu = P[U]
    faces, ext = merged_faces(Pu, tol)
    hexes = {tuple(sorted(map(tuple, np.round(P[6 * c:6 * c + 6], 6).tolist()))) for c in range(len(P) // 6)} if len(P) % 6 == 0 else set()
    return {'points': len(U), 'corners': len(ext), 'faces': dict(sorted(Counter(len(f) for f in faces).items())),
            'nfaces': len(faces), 'edges': sum(len(f) for f in faces) // 2}


def events_in(GA, GB, a, b, sa, sb, out, depth=0):
    if sa == sb: return
    if b - a < 1e-11 or depth > 60: out.append(0.5 * (a + b)); return
    m = 0.5 * (a + b); sm = sig(GA, GB, m)
    events_in(GA, GB, a, m, sa, sm, out, depth + 1); events_in(GA, GB, m, b, sm, sb, out, depth + 1)


def chunk(args):
    kd, gname, t0, t1, step = args
    GA, GB, keep, rot = load_case(kd, gname)
    n = max(1, int(round((t1 - t0) / step))); ts = np.linspace(t0, t1, n + 1)
    S = [sig(GA, GB, t) for t in ts]; ev = []
    for i in range(n):
        if S[i] != S[i + 1]: events_in(GA, GB, ts[i], ts[i + 1], S[i], S[i + 1], ev)
    return kd, gname, ev


if __name__ == '__main__':
    kinds = [int(x) for x in sys.argv[1].split(',')]; groups = sys.argv[2].split(','); step = math.radians(float(sys.argv[3]) if len(sys.argv) > 3 else 0.01)
    kinds_float(); t_start = time.time()
    tasks = []
    for kd in kinds:
        for g in groups:
            GA, GB, keep, rot = load_case(kd, g); per = 2 * math.pi / rot
            nch = 24; w = per / nch
            # start just off θ = 0 (θ = 0 is often an alignment event itself)
            off = 1e-7
            for c in range(nch): tasks.append((kd, g, off + c * w, off + (c + 1) * w, step))
    res = {}
    with Pool(24) as pool:
        for kd, g, ev in pool.imap_unordered(chunk, tasks): res.setdefault((kd, g), []).extend(ev)
    ok = True
    for (kd, g), ev in sorted(res.items()):
        GA, GB, keep, rot = load_case(kd, g); per = 2 * math.pi / rot
        ev = sorted(ev); cl = []
        for t in ev:
            if cl and abs(t - cl[-1][-1]) < 1e-8: cl[-1].append(t)
            else: cl.append([t])
        evs = [float(np.mean(c)) % per for c in cl]
        evs = sorted(evs)
        recs = []
        for t in evs:
            recs.append({'theta_deg': math.degrees(t), 'theta': t, 'at': summary(GA, GB, t)})
        ints = []
        bounds = evs + [evs[0] + per] if evs else [0, per]
        for a, b in zip(bounds[:-1], bounds[1:]):
            mid = 0.5 * (a + b); ints.append({'from_deg': math.degrees(a), 'to_deg': math.degrees(b), 'generic': summary(GA, GB, mid, 1e-9)})
        out = {'kind': kd, 'group': g, 'labels': len(keep), 'period_deg': math.degrees(per), 'events': recs, 'intervals': ints}
        json.dump(out, open(os.path.join(LOG, f'scan_k{kd}_{g}{os.environ.get("SCANTAG", "")}.json'), 'w'), indent=1)
        print(f'kind {kd} {g:2s}: points {len(keep)}, period {math.degrees(per):.0f}°, events {len(recs)}')
        for r in recs: print(f"    event θ = {r['theta_deg']:.9f}°: {r['at']}")
        for r in ints: print(f"    interval {r['from_deg']:.4f}°–{r['to_deg']:.4f}°: {r['generic']}")
    print('time', round(time.time() - t_start, 1), 's')
    from pacioli import controls
    print('FINAL ok' if controls() and ok else 'FINAL FAIL')
