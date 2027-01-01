"""Exact partial sums T(map,l,l')(N) = sum_{n<=N} Z_{l l'}(n) by divisor pairs, at checkpoints (parallel).
usage: sums.py N step out.json   (checkpoints every `step`)"""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from golden import Z
from multiprocessing import Pool
def work(rng):
    a, b = rng
    tot, ab = {}, []
    for n in range(a, b):
        z = Z(n)
        for k, v in z.items():
            kk = f'{k[0]}|{k[1]}|{k[2]}'
            tot[kk] = tot.get(kk, 0) + v
        ab.append(sum(z.values()))
    return b - 1, tot, ab
if __name__ == '__main__':
    N, step = int(sys.argv[1]), int(sys.argv[2])
    chunks = [(a, min(a + step, N + 1)) for a in range(1, N + 1, step)]
    with Pool(24) as pool:
        parts = pool.map(work, chunks)
    acc, out, AB = {}, {}, []
    for end, tot, ab in parts:
        for k, v in tot.items(): acc[k] = acc.get(k, 0) + v
        out[end] = dict(acc); AB += ab
    json.dump({'N': N, 'checkpoints': out, 'AplusB': AB}, open(sys.argv[3], 'w'))
    print('done', N)
