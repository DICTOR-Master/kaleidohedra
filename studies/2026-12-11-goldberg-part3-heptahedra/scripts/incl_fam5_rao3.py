import mpmath as mp
mp.mp.dps = 50
c1, c = (7 + mp.sqrt(5))/8, -(3 + mp.sqrt(5))/8
P = [(0, 0), (mp.mpf(1)/2, -mp.mpf(1)/2), (c1, c), (3*c1/2 - 3*c/2 - 1, c1/2 + 3*c/2), (1, 0)]
q, r = mp.sqrt(3) - 1, 3*mp.sqrt(3) - 2
Z = [mp.mpc(x + q*y, q*x + r*y) for x, y in P]          # S = [[1, q], [q, r]]
if sum(mp.im(mp.conj(Z[i]) * Z[(i+1) % 5]) for i in range(5)) < 0: Z = [mp.conj(z) for z in Z]
n = 5
ang = [mp.degrees(mp.pi - mp.arg((Z[(i+1) % n] - Z[i]) / (Z[i] - Z[i-1]))) for i in range(n)]
side = [abs(Z[(i+1) % n] - Z[i]) for i in range(n)]
print('corners', [mp.nstr(a, 12) for a in ang]); print('sides (from corner i to i+1)', [mp.nstr(x, 12) for x in side])
print('sum', mp.nstr(sum(ang), 15))
print('adjacent angle sums', [mp.nstr(ang[i] + ang[(i+1) % 5], 10) for i in range(5)])
