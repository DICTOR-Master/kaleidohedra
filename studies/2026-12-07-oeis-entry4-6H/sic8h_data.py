# Data lines (<= 280 characters with ', '), offsets and programs for the 8H entries A403317-A403320 (DICTO reserved 8 Dec 2026). With Claude.
from entry2_prog_copy import coordseq
REP = {'A403317': (1, 0), 'A403318': (0, 1), 'A403319': (0, 0), 'A403320': (3, 0)}
for a, (k, u) in REP.items():
    s = coordseq('ABACBABC', k, u, 80); n = 1
    while len(', '.join(map(str, s[:n + 1]))) <= 280: n += 1
    print(a, k, u, n - 1, ','.join(map(str, s[:n])))
