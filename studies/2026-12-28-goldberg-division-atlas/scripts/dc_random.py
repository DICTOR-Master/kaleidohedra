"""Division completeness (29 Dec 2026), independent brute-force test of the family enumeration (a control, not part of the proof).
For G = Oh (truncated octahedron) or Td (16-I), every subgroup class K of order >= 3, and sample points p (generic, and on each kind
of mirror; all G-images of each base point that are inequivalent under K): every strictly convex spherical polygon with 3 to 5
corners among K.p and the rotation-axis points of K, with p a corner, no point of K.p inside and at most one axis point inside,
is tested exactly for 'the K-images fill space with disjoint interiors'. (An isohedral tiling has fewer than 6 corners per tile on
average by Euler's formula, so 5 is enough; lunes and half-spaces are classes H and L.) For every tiling found, the part of the
parent in the cone must have a (fraction, formula) pair that is already in the complete list of dc_formulas.py.
Usage: [DC_EXTRA=n] dc_random.py Oh|Td list.json [first_class last_class]; DC_EXTRA adds n pseudo-random base points (fixed seed). With Claude (Anthropic)."""
import sys, json, math, time
from dc_lib import *
from dc_families import *
from dc_classify import farea, convex_cycle
def search(X, orb, AK, p):
    out = []; rest = [x for x in X if x != p]
    def rec(S, start):
        for j in range(start, len(rest)):
            S2 = S + [rest[j]]
            if len(S2) >= 3:
                cyc = convex_cycle(S2)
                if cyc is None: continue
                N, _ = cone_normals(cyc)
                if any(x not in S2 and all(dot(n, x) > 0 for n in N) for x in orb): continue
                if sum(1 for x in AK if x not in S2 and all(dot(n, x) > 0 for n in N)) > 1: continue
                out.append((cyc, N))
            if len(S2) < 5: rec(S2, j + 1)
    rec([p], 0); return out
def main(Gname, listfile, lo=0, hi=999):
    t0 = time.time(); G = TD if Gname == 'Td' else frozenset(OH); F, V, E = parent('P16' if Gname == 'Td' else 'TO')
    have = {(d['k'], d['formula']) for d in json.load(open(listfile))}
    subs = sorted(subgroups(G), key=lambda H: (len(H), sorted(H))); cls = [K for K, n in classes(subs, G) if len(K) >= 3][lo:hi + 1]
    base = [(11, 5, 2), (9, 7, 6), (13, 4, 3), (5, 5, 2), (2, 2, 7), (3, 3, -4)] + ([(7, 2, 0), (5, 4, 0)] if Gname == 'Oh' else [])
    import os, random
    rnd = random.Random(29122026); base += [tuple(rnd.randint(-40, 40) for _ in range(3)) for _ in range(int(os.environ.get('DC_EXTRA', '0')))]
    total = new = 0
    for K in cls:
        AK = sorted(rot_axes(K)); nt = 0; seenp = set(); missing = set(); np_ = 0
        for b in base:
            for g in sorted(G):
                p = act(g, b); key = min(act(h, p) for h in K)
                if key in seenp: continue
                seenp.add(key); np_ += 1; orb = sorted({act(h, p) for h in K}); X = sorted(set(orb) | set(AK)); seen = set()
                for cyc, N in search(X, orb, AK, p):
                    st = sum(1 for h in K if {act(h, v) for v in cyc} == set(cyc)); k = len(K) // st
                    if abs(farea(cyc) * k - 4 * math.pi) > 1e-7: continue
                    ck = frozenset(cyc)
                    if ck in seen: continue
                    seen.add(ck); ok, n = tiling(N, K)
                    if ok and n == k:
                        nt += 1; s = signature(part(F, N))
                        if (k, s) not in have: missing.add((k, s, tuple(cyc)))
        total += nt; new += len(missing)
        print(f'   {gname(K):50s} {np_:3d} sample points, {nt:4d} tilings found, pairs not in the complete list: {sorted(missing) if missing else "none"} [{time.time() - t0:.0f}s]', flush=True)
    print(f'== {total} tilings found by brute force; (fraction, formula) pairs not in the complete list: {new}')
    print('FINAL ok' if new == 0 else 'FINAL: the complete list misses something (above)')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2], *map(int, sys.argv[3:]))
