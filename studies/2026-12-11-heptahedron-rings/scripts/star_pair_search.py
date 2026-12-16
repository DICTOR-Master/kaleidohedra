"""DICTO 16 Dec 2026 (pyrochlore idea), TT-core star, second form of the search: as in the quarter cubic honeycomb (truncated
tetrahedra and tetrahedra, each in BOTH orientations, 'up and down' like the pyrochlore lattice), two stars per period (one turned
over, -x) and two small tetrahedra (either way round each). Dehn invariants cancel (2 x -6s + 2 x +6s); period covolume 2 x 320.
Periods: lattices in D3; offsets in D3. Test on sample points (1/16 + Z/8)^3 as before. SETTING 0 = control: TT alone in place of the
star (must find the quarter cubic honeycomb, covolume 128). Usage: star_pair_search.py SETTING [limit]. With Claude (Anthropic)."""
import sys, time, itertools, numpy as np
exec(open('ttstar_tetra_search.py').read().split("t0 = time.time()")[0].replace("SET = int(sys.argv[1])", "SET = int(sys.argv[1]); sys.argv = sys.argv[:1] + sys.argv[1:2]"))
V2 = 2 * VOLP
def reps(L):
    a, b, c, d, e, f = L
    for i, j, k in itertools.product(range(a), range(d), range(f)):
        if (i + j + k) % 2 == 0: yield np.array([i, j, k])
def cands(P, L, occ):   # offsets t (reps) for which the first sample point of P lands on a free class
    R = np.array(list(reps(L))); k0 = key(reduce(P[:1] + 16 * R, L))
    return R[~np.isin(k0, occ)]
def fits(P, t, L, occ):
    k = key(reduce(P + 16 * t, L))
    return (len(np.unique(k)) == len(P) and not np.isin(k, occ).any()), k
t0 = time.time(); tested = packs = 0; found = []
LIM = int(sys.argv[2]) if len(sys.argv) > 2 else 10 ** 12
for L in hnfs(V2):
    tested += 1
    if tested > LIM: break
    kA = key(reduce(S, L))
    if len(np.unique(kA)) != len(S): continue
    packs += 1; hit = None
    for t1 in cands(-S, L, kA):
        ok, kA2 = fits(-S, t1, L, kA)
        if not ok: continue
        occ = np.concatenate([kA, kA2])
        for (n2, B2), (n3, B3) in itertools.product((('T', T1), ('-T', T2)), repeat=2):
            for t2 in cands(B2, L, occ):
                ok, kB = fits(B2, t2, L, occ)
                if not ok: continue
                occ2 = np.concatenate([occ, kB])
                for t3 in cands(B3, L, occ2):
                    ok, kC = fits(B3, t3, L, occ2)
                    if ok: hit = (L, tuple(t1), n2, tuple(t2), n3, tuple(t3)); break
                if hit: break
            if hit: break
        if hit: break
    if hit: found.append(hit)
    if time.time() - t0 > 3600 * 6: print('TIME CAP'); break
print(f'setting {SET}: {tested} period lattices (covolume {V2}) tested in {time.time() - t0:.0f} s; packing one star: {packs}; tilings found (first per lattice): {len(found)}')
for x in found[:20]: print('  TILING', x)
print('FINAL ok (search ran; result above)')
