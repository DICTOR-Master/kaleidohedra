# DICTO 10 Dec 2026: trying to invert the roofs fully does not seem possible in his model. Geometry of the cube with all six roofs
# turned in (Hart's concave dodecahedron = DICTO's Dogstar): (1) do the turned-in trapezoid of one roof and the turned-in triangle of
# the next still lie in one plane (as on the dodecahedron, where they form one pentagon)? (2) do hollows touch where they should
# not (pinch)? With Claude (Anthropic). Float pilot.
exec(open('scripts/render_one_piece.py').read().split("piece = []")[0])
H = {}
for i in range(3):
    for s in (1, -1):
        e = np.zeros(4); e[i] = -s; e[3] = 1.0
        t = np.zeros(3); t[i] = -2 * s
        H[(i, s)] = [(-n, Q + t) for n, d, Q in faces_of(np.vstack([eqD, e])) if not abs(abs(n[i]) - 1) < 1e-9]   # turned in
# (1) pairs of hollow faces from different hollows sharing an edge: same plane?
pairs = 0; flat = 0; angles = []
keys = list(H)
for a, b in itertools.combinations(keys, 2):
    for na, Qa in H[a]:
        for nb_, Qb in H[b]:
            sh = [q for q in Qa if any(np.allclose(q, r, atol=1e-9) for r in Qb)]
            if len(sh) >= 2:
                pairs += 1; c = np.dot(na / np.linalg.norm(na), nb_ / np.linalg.norm(nb_))
                angles.append(round(float(np.degrees(np.arccos(np.clip(c, -1, 1)))), 4))
                if abs(c - 1) < 1e-9: flat += 1
print("turned-in faces of different hollows meeting along an edge:", pairs, "; in one plane:", flat, "; angles between their normals:", sorted(set(angles)))
# (2) pinch: smallest distance between non-neighbouring (opposite) hollows, and between hollow ridges and the centre
def pts(k): return np.vstack([Q for n, Q in H[k]])
for i in range(3):
    A_, B_ = pts((i, 1)), pts((i, -1))
    print(f"opposite hollows on axis {'xyz'[i]}: closest corners {min(np.linalg.norm(a - b) for a in A_ for b in B_):.4f} (cube edge 2)")
print("deepest point of a hollow from the centre:", round(min(np.linalg.norm(q) for k in H for n, Q in H[k] for q in Q), 4))
# the one-piece tile: hollows only in -x, -y, -z (keys (i, +1): the +x_i roof moved into the -x_i face)
sub = [(0, 1), (1, 1), (2, 1)]
pin = 0
for a, b in itertools.combinations(sub, 2):
    for na, Qa in H[a]:
        for nb_, Qb in H[b]:
            sh = [q for q in Qa if any(np.allclose(q, r, atol=1e-9) for r in Qb)]
            if len(sh) >= 2 and abs(np.dot(na / np.linalg.norm(na), nb_ / np.linalg.norm(nb_)) + 1) < 1e-9: pin += 1
print("one-piece tile (3 + 3): knife edges between its own hollows:", pin)
# and a roof of the piece against its own hollows? roofs sit on +x_i faces, hollows in -x_i faces: they share no points
R3 = [Q for i in range(3) for n, d, Q in faces_of(np.vstack([eqD, np.r_[np.eye(3)[i] * -1, 1.0]])) if not abs(abs(n[i]) - 1) < 1e-9]
touch = sum(1 for Q in R3 for k in sub for n, Qh in H[k] for q in Q if any(np.allclose(q, r, atol=1e-9) for r in Qh))
print("one-piece tile: corners shared between a roof and a hollow:", touch)
