# Is the roof-and-hollow piece chiral? (DICTO 10 Dec 2026: "but perhaps we still have an unusual variant as a vacuus solid or other")
# Test: is the piece's mirror image congruent to it by a rotation? Compare face sets (rounded) under all 24 rotations of the cube
# (any congruence must map the cube to itself). Control: the 6-roof dodecahedron (achiral) and the 4-roof solid. With Claude (Anthropic).
exec(open('scripts/render_one_piece.py').read().split("Lt = np.array")[0])
import itertools
def key(faces):
    return sorted(tuple(sorted(tuple(np.round(q, 6)) for q in Q)) for Q in faces)
rots = []
for perm in itertools.permutations(range(3)):
    for sg in itertools.product((1, -1), repeat=3):
        M = np.zeros((3, 3))
        for i in range(3): M[i, perm[i]] = sg[i]
        if np.linalg.det(M) > 0: rots.append(M)
def chiral(faces, label):
    K = key(faces); mirror = [Q * np.array([-1, 1, 1]) for Q in faces]
    selfsym = sum(1 for R in rots if key([Q @ R.T for Q in faces]) == K)
    same = any(key([Q @ R.T for Q in mirror]) == K for R in rots)
    print(f"{label}: rotations onto itself {selfsym}; mirror image congruent by a rotation: {same} -> {'ACHIRAL' if same else 'CHIRAL'}")
chiral([Q for n, Q, k in piece], "roof-and-hollow piece (3 + 3)")
D6 = []
for i in range(3):
    for s in (1, -1):
        e = np.zeros(4); e[i] = -s; e[3] = 1.0
        D6 += [Q for n, d, Q in faces_of(np.vstack([eqD, e])) if not abs(abs(n[i]) - 1) < 1e-9]
chiral(D6, "CONTROL dodecahedron (cube + 6 roofs)")
two = []
for i in range(2):
    e = np.zeros(4); e[i] = -1; e[3] = 1.0
    two += [Q for n, d, Q in faces_of(np.vstack([eqD, e])) if not abs(abs(n[i]) - 1) < 1e-9]
    t = np.zeros(3); t[i] = -2
    two += [Q + t for n, d, Q in faces_of(np.vstack([eqD, e])) if not abs(abs(n[i]) - 1) < 1e-9]
two += [np.array([[x, y, s] for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))], float) for s in (1, -1)]
chiral(two, "roof-and-hollow piece (2 + 2, bare z faces)")
