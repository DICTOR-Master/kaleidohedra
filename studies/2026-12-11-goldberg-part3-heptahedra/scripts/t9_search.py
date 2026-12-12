"""7-IX search (13 Dec 2026; with Claude (Anthropic)): the full 3-block search of t_block.py on ONE type-9 (James)
member (D = t radians), PROGRESS per block; saves every tiling key (block, member-independent motion signature) to
keys_9_3_<t>.pkl for checking on other members. FINAL ok when a tiling is found, FINAL none otherwise.
Usage: python t9_search.py t [k]"""
import sys, time, pickle
src = open('t_block.py').read()
exec(src[:src.index("if __name__ == '__main__':")])
t0 = float(sys.argv[1]); k = int(sys.argv[2]) if len(sys.argv) > 2 else 3
P0, ang0 = member(9, t0)
lens0 = sorted({round(float(np.linalg.norm(P0[(i + 1) % 5] - P0[i])), 9) for i in range(5)})
bl = blocks(P0, k)
print('member D =', t0, 'blocks', len(bl), flush=True)
st = time.time(); got = set()
for bi, (how, pieces) in enumerate(bl):
    B = boundary(pieces)
    if B is not None:
        for gens, desc in pairings(B, lens0, pieces):
            if grow(pieces, gens, 6.0) == 'tiles':
                key = (how, signature(pieces, gens))
                if key not in got: print('  TILING', key, flush=True)
                got.add(key)
    print(f'PROGRESS {(bi + 1) / len(bl):.3f} block {bi} {how} tilings so far {len(got)} {time.time() - st:.0f} s', flush=True)
    pickle.dump({'member': P0.tolist(), 'D': t0, 'keys': list(got)}, open(f'keys_9_{k}_{t0}.pkl', 'wb'))
print('tilings', len(got))
print('FINAL ok' if got else 'FINAL none')
