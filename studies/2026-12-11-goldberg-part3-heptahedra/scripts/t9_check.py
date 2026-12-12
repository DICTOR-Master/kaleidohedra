"""7-IX key check (13 Dec 2026; with Claude (Anthropic)): runs the 3-block search only on the blocks that tiled member
D = 1.2 (keys_9_3_1.2.pkl), on another member D, and reports which of the four tilings recur (same block, same motion
signature). Usage: python t9_check.py D"""
import sys, pickle
src = open('t_block.py').read()
exec(src[:src.index("if __name__ == '__main__':")])
ref = pickle.load(open('keys_9_3_1.2.pkl', 'rb'))['keys']
want = {k[0] for k in ref}
t0 = float(sys.argv[1]); m = member(9, t0)
if m is None: print('member', t0, 'NONE'); sys.exit()
P0, ang0 = m
lens0 = sorted({round(float(np.linalg.norm(P0[(i + 1) % 5] - P0[i])), 9) for i in range(5)})
got = set()
for how, pieces in blocks(P0, 3):
    if how not in want: continue
    B = boundary(pieces)
    if B is None: continue
    for gens, desc in pairings(B, lens0, pieces):
        if grow(pieces, gens, 6.0) == 'tiles': got.add((how, signature(pieces, gens)))
print('D =', t0, ':', [i for i, k in enumerate(ref) if k in got], 'of the 4 recur; other tilings in these blocks:', len(got - set(ref)), flush=True)
