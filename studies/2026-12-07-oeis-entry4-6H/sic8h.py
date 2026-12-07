# 8H SiC (Zhdanov (44), stacking ABACBABC): distinct site coordination sequences with DICTO's Entry 2 program (coordseq, unchanged),
# for OEIS candidates (DICTO 8 Dec 2026). With Claude (Anthropic). Control: 6H hexagonal atoms reproduce A403066's first terms.
from entry2_prog_copy import coordseq
W = 'ABACBABC'; T = ['h' if W[(i - 1) % 8] == W[(i + 1) % 8] else 'c' for i in range(8)]
seqs = {}
for k in range(8):
    for u in (0, 1):
        s = tuple(coordseq(W, k, u, 40)); seqs.setdefault(s, []).append((k, T[k], u))
print('layers:', ''.join(T))
for s, who in seqs.items(): print(f'{len(who)} atoms {who}: ' + ','.join(map(str, s[:16])))
ctrl = list(coordseq('ABCACB', 0, 0, 7)) == [1, 4, 12, 24, 42, 64, 92, 127]
print('control (6H hexagonal = A403066 start):', ctrl); print('FINAL ok' if ctrl else 'FINAL FAIL')
