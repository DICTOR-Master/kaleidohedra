"""Area 3 Lean (29 Dec 2026): data of the family 12-X(a, b, L, d) in cubic coordinates (layer normal (1,1,1)), shared by
area3_gen_12xfam.py. Triangle E1 = 0, E2 = (1,-1,0), E3 = (1,0,-1); P = a E2 + b E3 (0 < a, 0 < b, a + b < 1);
corners 0-2: E_i + L N; 3-5: O12, O23, O31 + (L - d) N; 6: P + (L + d) N; 7-13: the same with -. With Claude (Anthropic)."""
import itertools
N = (1, 1, 1)
def add(u, v): return tuple(x + y for x, y in zip(u, v))
def sub(u, v): return tuple(x - y for x, y in zip(u, v))
def sc(k, v): return tuple(k * x for x in v)
def dot(u, v): return sum(x * y for x, y in zip(u, v))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def corners(a, b, L, d):
    E = [(0, 0, 0), (1, -1, 0), (1, 0, -1)]; P = (a + b, -a, -b)
    O = [(a, -a - b, b), (2 - a - b, b - 1, a - 1), (b, a, -a - b)]; out = []
    for s in (1, -1): out += [add(e, sc(s * L, N)) for e in E] + [add(o, sc(s * (L - d), N)) for o in O] + [add(P, sc(s * (L + d), N))]
    return out
I3 = ((1,0,0),(0,1,0),(0,0,1)); R1 = ((0,0,1),(1,0,0),(0,1,0)); R2 = ((0,1,0),(0,0,1),(1,0,0)); U = ((0,-1,0),(-1,0,0),(0,0,-1))
mm = lambda A, B: tuple(tuple(sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
mv = lambda A, v: tuple(sum(A[i][k]*v[k] for k in range(3)) for i in range(3))
LIN = [I3, R1, R2, U, mm(U, R1), mm(U, R2)]
def trans(k, L): return (0, 0, 0) if k < 3 else (2*L, 2*L, 2*L)
def basis(L): return [(1, -2, 1), (2, -1, -1), (4*L, 4*L, 4*L)]
def lat(x, L): 
    B = basis(L); return tuple(sum(x[r]*B[r][i] for r in range(3)) for i in range(3))
def moved(k, x, C, L): 
    t = add(trans(k, L), lat(x, L)); return [add(t, mv(LIN[k], v)) for v in C]
TOP = [(0, 1, 6), (1, 2, 6), (2, 0, 6)]; BOT = [(7, 8, 13), (8, 9, 13), (9, 7, 13)]
SIDE = [(0, 3, 7), (3, 1, 8), (1, 4, 8), (4, 2, 9), (2, 5, 9), (5, 0, 7)]
PLANES = TOP + BOT + SIDE
