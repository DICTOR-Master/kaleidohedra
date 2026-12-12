# control for t69_explore.py's method: type 5 (A = 60, C = 120, EA = AB, BC = CD) must tile from the corner A x 6 (all turned)
import numpy as np, itertools
exec(open('t69_explore.py').read().split('typ = int(sys.argv[1])')[0])
s3 = 3 ** .5
A = np.zeros(2); E = np.array([1.0, 0]); B = np.array([0.5, -s3 / 2]); C = np.array([0.9, -1.3])
R120 = np.array([[np.cos(-2 * np.pi / 3), -np.sin(-2 * np.pi / 3)], [np.sin(-2 * np.pi / 3), np.cos(-2 * np.pi / 3)]])
D = C + R120 @ (B - C)
P = np.array([A, B, C, D, E])
cw = sum((P[(i+1)%5]-P[i])[0]*(P[(i+2)%5]-P[(i+1)%5])[1]-(P[(i+1)%5]-P[i])[1]*(P[(i+2)%5]-P[(i+1)%5])[0] for i in range(5))
if cw < 0: P = P[::-1].copy(); P = np.roll(P, 1, axis=0)   # make it counter-clockwise, A first
ang = [np.arccos(np.clip((P[(i+1)%5]-P[i]) @ (P[(i-1)%5]-P[i]) / np.linalg.norm(P[(i+1)%5]-P[i]) / np.linalg.norm(P[(i-1)%5]-P[i]), -1, 1)) for i in range(5)]
print('angles', np.round(np.degrees(ang), 2), 'order', P.round(3).tolist())
for mirs in [(False,) * 6]:
    g = gens_from(P, ang, ('A',) * 6, mirs)
    print('A x 6 turned:', None if g is None else test_gens(P, g, 6.0))
gA = gens_from(P, ang, ('A',) * 6, (False,) * 6)
gC = gens_from(P, ang, ('C',) * 3, (False,) * 3)
print('A x 6 + C x 3 turned:', None if gC is None else test_gens(P, gA + gC, 6.0))
