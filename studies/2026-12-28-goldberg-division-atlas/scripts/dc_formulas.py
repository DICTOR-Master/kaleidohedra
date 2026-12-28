"""Division completeness (29 Dec 2026), certificate step. For a parent (TO = truncated octahedron, group Oh; P16 = 16-I, group Td):
every cone of the classification (dc_classify.py: class D and reflective wedges; dc_families.py: the parameter families) is laid on
the parent, with one exact sample in every stratum of every family (strata: the sign vectors of the forms that govern the
combinatorial type), and the Goldberg formula of the part is recorded. Result: the complete list of formulas of the convex parts of
divisions of the parent by its own symmetries, by fraction; compared with the atlas run and with the printed rows.
Usage: dc_formulas.py TO|P16 discrete.json targets.json [atlas.out [list.json]]. With Claude (Anthropic)."""
import sys, json, re, time
from dc_lib import *
from dc_families import *
from dc_quad import quad_samples
def main(pname, discfile, targfile, atlasfile=None, listfile=None):
    t0 = time.time(); F, V, E = parent(pname); G = frozenset(OH) if pname == 'TO' else TD
    print(f'== parent {pname}: {signature(F)}, group of order {len(G)}')
    found = {}      # (k, formula) -> (family, example, normals)
    vol = volume6(F)
    def rec(k, N, fam, ex):
        P = part(F, N)
        assert P is not None, ('empty part', fam, ex)
        s = signature(P); key = (k, s)
        if key not in found:
            assert volume6(P) * k == vol, ('volume of the part is not 1/k of the parent', fam, ex)
            found[key] = (fam, ex, [tuple(str(x) for x in n) for n in N])
        return s
    D = json.load(open(discfile))
    loc = set()
    for d in D['polygons']:
        N, _ = cone_normals([tuple(c) for c in d['corners']])
        for k in d['k']: loc.add((k, rec(k, N, 'D', f'corner rays {[tuple(c) for c in d["corners"]]}')))
    print(f'class D ({len(D["polygons"])} cones): ' + ', '.join(f'1/{k} {s}' for k, s in sorted(loc)))
    loc = set()
    for d in D['wedges']:
        N = [tuple(n) for n in d['normals']]; loc.add((d['k'], rec(d['k'], N, 'L-B', f'walls normal to {N}')))
    print(f'reflective wedges ({len(D["wedges"])} cones): ' + ', '.join(f'1/{k} {s}' for k, s in sorted(loc)))
    for fam in families(G):
        if fam['kind'] == 'quad': S, info = quad_samples(fam, V, E)
        else: S, info = samples(fam, V, E)
        loc = {}; deg = 0
        for p in S:
            N = cone_at(fam, p)
            if N is None:
                deg += 1; continue
            s = rec(fam['k'], N, fam['name'].split(':')[0].split(',')[0], 'p = (' + ', '.join(str(x) for x in p) + ')')
            loc.setdefault(s, p)
        print(f'1/{fam["k"]} {fam["name"]}: {info} forms/curves, {len(S)} strata samples, {deg} degenerate (boundary) members, {len(loc)} formulas [{time.time() - t0:.0f}s]', flush=True)
        for s, p in sorted(loc.items()): print(f'      {s:28s} e.g. p = (' + ', '.join(str(x) for x in p) + ')')
    print(f'== COMPLETE LIST for {pname}: {len(found)} (fraction, formula) pairs')
    T = json.load(open(targfile)); byf = {}
    for sym, (e, f) in T['targets'].items(): byf.setdefault(f, []).append(sym)
    for (k, s), (fam, ex, _) in sorted(found.items()):
        hits = byf.get(s.split()[-1], [])
        print(f'   1/{k:<3d} {s:28s} {("= " + ", ".join(hits)) if hits else "":36s} [{fam}] {ex}')
    forms = {s.split()[-1] for (k, s) in found}; byk = {}
    for (k, s) in found: byk.setdefault(s.split()[-1], set()).add(k)
    if atlasfile:
        A = set()
        for l in open(atlasfile):
            m = re.match(r'\s+1/(\d+)\s+(F\d+ E\d+ \S+)', l)
            if m: A.add((int(m.group(1)), m.group(2)))
        miss = sorted(A - set(found)); new = sorted(set(found) - A)
        print(f'== atlas run 1: {len(A)} pairs; in the complete list: {len(A & set(found))}; atlas pairs NOT in the complete list: {miss}')
        print(f'== in the complete list but not in the atlas run: {len(new)}')
    print('== Goldberg rows with this parent (concordance):')
    for sym, r in T['rows'].items():
        if r['parent'] != pname: continue
        if not r['printed']:
            m = re.search(r'(\d+) edges', r.get('construction') or ''); nf = sym.split('-')[0]; kk = int(r['fraction'][2:])
            c = sorted(s for (k, s) in found if k == kk and s.startswith(f'F{nf} ') and (not m or f' E{m.group(1)} ' in s))
            print(f'   {sym}: {r["fraction"]}, {r.get("construction")}: no printed formula held; parts at 1/{kk} with {nf} faces' + (f' and {m.group(1)} edges' if m else '') + f': {c if c else "NONE"}'); continue
        f = r['printed'][1]; k = int(r['fraction'][2:])
        st = 'FOUND at its fraction' if k in byk.get(f, ()) else (f'formula occurs only at 1/{sorted(byk[f])}' if f in byk else 'NOT a division of this parent by its symmetries into convex parts (formula absent at every fraction)')
        print(f'   {sym}: {r["fraction"]}, {f}: {st}')
    print(f'== every listed part has exactly 1/k of the volume of the parent (exact): {len(found)} of {len(found)}')
    if listfile: json.dump([dict(k=k, formula=s, family=fam, example=ex, normals=N) for (k, s), (fam, ex, N) in sorted(found.items())], open(listfile, 'w'), indent=0)
    print(f'FINAL ok ({time.time() - t0:.0f}s)')
if __name__ == '__main__': main(*sys.argv[1:])
