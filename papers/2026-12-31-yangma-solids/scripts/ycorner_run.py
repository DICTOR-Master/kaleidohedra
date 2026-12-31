# Run the exact corner-surround searches (study scripts xcorner.py: any isometric copies; xcorner_f2f.py: face to face)
# at every corner of the named solids, in parallel, with a cap on the number of states per corner.
import sys, json, time
sys.path.insert(0, '../work')
import xcorner, xcorner_f2f
S = {s['id']: s['corners'] for s in json.load(open('../yangma/solids.json'))}
S.update({o['name']: o['corners'] for o in json.load(open('new_solids.json')) if o['kind'] == 'yangma'})
mode = sys.argv[1]; ids = sys.argv[2].split(','); cap = int(sys.argv[3]) if len(sys.argv) > 3 else 200000
mod = xcorner if mode == 'fill' else xcorner_f2f
tasks = []
import os
DONE = sys.argv[4] if len(sys.argv) > 4 else None
done = set()
if DONE and os.path.exists(DONE):
    for line in open(DONE):
        p = line.split(" ", 2)
        if len(p) > 2 and p[0] == mode: done.add((p[1], p[2].split(")")[0] + ")"))
for sid in ids:
    germs, _ = mod.solid_germs(S[sid])
    for vi, g in enumerate(germs):
        if (sid, str(tuple(int(x) for x in g["v"]))) not in done: tasks.append((sid, vi))
def run(t):
    sid, vi = t; t0 = time.time()
    germs, out = mod.search(S[sid], vi, cap=cap)
    g = germs[vi]
    return (sid, tuple(int(x) for x in g['v']), g['units'], sorted(e[3] * 15 for e in g['edges']), out['status'], out['states'],
            len(out['complete']), len(out['flex']), out['dead_gap'], out['dead_overlap'], out['dead_area'], round(time.time() - t0, 1))
import multiprocessing as mp
with mp.get_context('fork').Pool(min(20, len(tasks))) as pool:
    it = pool.imap_unordered(run, tasks); t0 = time.time(); got = 0
    try:
        while got < len(tasks):
            r = it.next(timeout=max(1, 100 - (time.time() - t0))); got += 1
            print(mode, *r, flush=True)
            if DONE: open(DONE, "a").write(" ".join(map(str, (mode,) + r)) + "\n")
    except mp.TimeoutError:
        print('TIMEOUT: %d of %d corners finished' % (got, len(tasks)))
    pool.terminate()
