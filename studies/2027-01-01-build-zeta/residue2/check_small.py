"""Check: divisor-pair counts Z equal brute enumeration (n <= NB) and the paper's table of A, B (n <= 320)."""
import json, sys
sys.path.insert(0, __import__('os').path.dirname(__file__))
from golden import brute_AB, Z
NB = int(sys.argv[1]); table = json.load(open(sys.argv[2]))
br = brute_AB(NB)
bad = 0
for row in table[1:]:
    n = row['n']
    z = Z(n)
    for k in 'AB':
        v = sum(val for key, val in z.items() if key[0] == k)
        if v != row['parts'][k]: bad += 1; print('table mismatch', n, k, v, row['parts'][k])
        if n <= NB and v != br[k][n]: bad += 1; print('brute mismatch', n, k, v, br[k][n])
print('mismatches', bad, 'brute to', NB, 'table to', table[-1]['n'])
