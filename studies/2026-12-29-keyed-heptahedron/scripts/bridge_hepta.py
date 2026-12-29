# bridge_hepta.py -- tie 8, step 4 (exact). The RD bridge of 12 Nov read with the heptahedron as carrier.
# Fact used: the regular tiling of #127 = the tiling by fcc primitive rhombohedra (the affine image of the cube lattice, stretched
# along one body diagonal), each rhombohedron cut in two heptahedra through its centre. So a cube of the chair tiling <-> one
# rhombohedron <-> two heptahedra, and cube faces <-> rhombohedron faces.
# Mechanism: Tsiokos (Chair44, arXiv 2609.19214); frame marking, certified assignment, Theorem A and the code in vendor/:
# Kamenetsky (arXiv 2610.00916), used unchanged from studies/2026-11-12-rd-bridge/scripts/vendor.
# Counts: (1) states (chair frame, cell) of a cube; (2) marked heptahedra = those states x 2 halves, up to the turns that keep the
# chosen body diagonal (the heptahedron tiling has only these: D3, 6 proper turns); (3) face contacts of chairs seen through
# cube pairs = the hierarchical language P0, inside the certified P*. Controls: the RD's 24 turns give 7 centre types (12 Nov);
# all four diagonals give the same count.
# usage: bridge_hepta.py <vendor dir> out.json
import sys, os, json, itertools, time
sys.path.insert(0, sys.argv[1])
from chairN import Chair, apply, compose, inverse, make_group, det, vsub, vadd
from cert3 import language
from cert6 import closure, subgroup
t0 = time.time()
FR = {'0': (0, 1, 2), (0, 0, 0): (0, 1, 2), (0, 0, 1): (0, 2, 1), (0, 1, 0): (2, 1, 0), (0, 1, 1): (1, 2, 0), (1, 0, 0): (1, 0, 2), (1, 0, 1): (0, 1, 2), (1, 1, 0): (2, 0, 1)}
C = Chair(3, FR); ROT = [g for g in make_group(3) if det(g) == 1]; out = {}; ok = True
P0, _ = language(C, verbose=False); Pstar, hist, status, _ = closure(C, subgroup(3, 'trivial'))
print(f'P0 {len(P0)}, P* {len(Pstar)} ({status})'); ok &= len(P0) == 30 and len(Pstar) == 44 and set(P0) <= set(Pstar)
for k in (3, 4):
    tiles = C.patch(k); owner = {}
    for ti, (g, t) in enumerate(tiles):
        for ui, c in enumerate(C.cubes((g, t))): assert c not in owner; owner[c] = (ti, ui)
    states = {(tiles[ti][0], ui) for ti, ui in owner.values()}
    rd = {min((compose(R, g), u) for R in ROT) for g, u in states}
    row = dict(chairs=len(tiles), cube_states=len(states), rd_centre_types=len(rd))
    for dg in ((1, 1, 1), (1, 1, -1), (1, -1, 1), (-1, 1, 1)):
        D3 = [R for R in ROT if apply(R, dg) in (dg, tuple(-x for x in dg))]; assert len(D3) == 6
        sgn = lambda R: 1 if apply(R, dg) == dg else -1
        types = {min((compose(R, g), u, h * sgn(R)) for R in D3) for g, u in states for h in (1, -1)}
        row[f'hepta_types_diag_{dg}'] = len(types)
    cont = C.contacts(tiles)
    row['chair_face_contacts_seen_through_cube_pairs'] = len(cont); row['inside_P0'] = set(cont) <= set(P0); row['inside_Pstar'] = set(cont) <= set(Pstar)
    # cube pairs across a face: allowed pairs (state, direction, state)
    pairs = set()
    for c, (ti, ui) in owner.items():
        for d in C.dirs:
            c2 = vadd(c, d)
            if c2 in owner: pairs.add(((tiles[ti][0], ui), d, (tiles[owner[c2][0]][0], owner[c2][1]), ti == owner[c2][0]))
    row['cube_pair_rules'] = len(pairs)
    # whole chairs are forced by the pair rules: for a state and a face direction, the neighbour is either always a chair-mate
    # (then its state is unique) or never one
    by = {}
    for sa, d, sb, same in pairs: by.setdefault((sa, d), set()).add((sb, same))
    row['mate_rule_single_valued'] = all(len({same for sb, same in v}) == 1 and (not next(iter(v))[1] or len(v) == 1) for v in by.values())
    row['mate_keeps_frame'] = all(sb[0] == sa[0] for (sa, d), v in by.items() for sb, same in v if same)
    out[k] = row; print(k, row, f'{time.time() - t0:.0f}s', flush=True)
a, b = out[3], out[4]
stable = all(a[x] == b[x] for x in a if x != 'chairs')
ht = {b[x] for x in b if x.startswith('hepta_types')}
ok &= stable and b['cube_states'] == 168 and b['rd_centre_types'] == 7 and ht == {56} and b['inside_P0'] and b['inside_Pstar'] and b['mate_rule_single_valued'] and b['mate_keeps_frame']
print(f"stable 3 -> 4: {stable}; cube states {b['cube_states']} (7 cells x 24 frames); marked RDs for the same information {b['rd_centre_types']}; marked heptahedra {sorted(ht)}")
print('one keyed heptahedron, tiling pinned: 6 states per position (3 without mirror copies); needed per position:', b['cube_states'], '-> not one piece')
json.dump(out, open(sys.argv[2], 'w'), indent=1); print('FINAL ok' if ok else 'FINAL FAIL')
