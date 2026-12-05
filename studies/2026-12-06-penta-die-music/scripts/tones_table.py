# Tables of the Penta-die tones for the README: lowest tones at volume 1 and at true size, cents relations among R, S, A, B and from
# each piece to its pair, the eight tones used by the score (cents above the R piece's lowest tone), and the level agreement.
# Usage: tones_table.py tones_n18.json tones_n24.json
import sys, json, numpy as np
A, B = (json.load(open(p))['shapes'] for p in sys.argv[1:3])
c = lambda x, y: 1200 * np.log2(np.sqrt(x / y))
names = [k + s for k in 'RSAB' for s in ('', ' pair')]
print('| shape | volume (die scale) | lambda1 at volume 1 | lowest tone at true size, cents above R | tones 2-8 over its tone 1 (cents) | n=18 vs n=24, tones 1-8 |')
print('|---|---|---|---|---|---|')
l1R = B['R']['lambda_true'][1]
for n in names:
    lt, lv = np.array(B[n]['lambda_true']), np.array(B[n]['lambda_vol1'])
    d = np.max(np.abs(np.array(A[n]['lambda_true'][1:9]) / lt[1:9] - 1))
    print(f"| {n} | {B[n]['volume']:.10f} | {lv[1]:.5f} | {c(lt[1], l1R):+.1f} | {', '.join(f'{c(x, lt[1]):.0f}' for x in lt[2:9])} | {d:.1e} |")
cube = np.array(B['cube']['lambda_true'][1:]) / np.pi ** 2; ex = np.array([1, 1, 1, 2, 2, 2, 3, 4, 4, 4, 5, 5])
print(f"\ncube control (n = 24): largest relative error {np.max(np.abs(cube - ex) / ex):.1e}")
print('\nlowest tones at true size, cents (row over column):')
print('| | ' + ' | '.join('RSAB') + ' |\n|---|---|---|---|---|')
for x in 'RSAB': print(f'| {x} | ' + ' | '.join(f"{c(B[x]['lambda_true'][1], B[y]['lambda_true'][1]):+.1f}" for y in 'RSAB') + ' |')
print('\neach pair against its piece, true size (lowest tones): ' + '; '.join(f"{x}: pair {c(B[x + ' pair']['lambda_true'][1], B[x]['lambda_true'][1]):+.1f} c" for x in 'RSAB'))
print('score pitches (ANCHOR 220 Hz = R tone 1, true size), Hz: ')
for n in names:
    print(f"  {n}: " + ', '.join(f"{220 * np.sqrt(v / l1R):.2f}" for v in B[n]['lambda_true'][1:9]))
