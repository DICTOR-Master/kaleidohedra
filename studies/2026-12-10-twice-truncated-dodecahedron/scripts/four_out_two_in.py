# DICTO 10 Dec 2026: "the cube with four roofs, turning in the other two". Roofs out on +-y, +-z; the +-x roofs folded into the
# cube (each roof reflected in its own base plane = the opposite roof moved across). Where do outward and folded-in faces meet, and
# at what angle (knife edge if the two faces are coplanar and face opposite ways)? With Claude (Anthropic). Float pilot.
exec(open('scripts/render_one_piece.py').read().split("piece = []")[0])
def roof(i, s):
    e = np.zeros(4); e[i] = -s; e[3] = 1.0
    return [(n, Q) for n, d, Q in faces_of(np.vstack([eqD, e])) if not abs(abs(n[i]) - 1) < 1e-9]
out = [(n, Q, f"roof {'+-'[s < 0]}{'xyz'[i]}") for i in (1, 2) for s in (1, -1) for n, Q in roof(i, s)]
inn = []
for s in (1, -1):
    M = np.array([-1, 1, 1.0]); t = np.array([2 * s, 0, 0])
    for n, Q in roof(0, s):
        inn.append((-(n * M), Q * M + t, f"hollow {'+-'[s < 0]}x"))     # reflect in the plane x = s; outward normal of the solid flips
faces = out + inn
knife = 0; meets = {}
for (na, Qa, la), (nb_, Qb, lb) in itertools.combinations(faces, 2):
    if la == lb: continue
    sh = [q for q in Qa if any(np.allclose(q, r, atol=1e-9) for r in Qb)]
    if len(sh) >= 2:
        c = np.dot(na / np.linalg.norm(na), nb_ / np.linalg.norm(nb_)); ang = round(float(np.degrees(np.arccos(np.clip(c, -1, 1)))), 3)
        key = ("roof/roof" if la.startswith("roof") and lb.startswith("roof") else "hollow/hollow" if la.startswith("hollow") and lb.startswith("hollow") else "roof/hollow")
        meets.setdefault((key, ang), 0); meets[(key, ang)] += 1
        if abs(c + 1) < 1e-9: knife += 1
for (k, a), c in sorted(meets.items()): print(f"  {k}: {c} edges, angle between outward normals {a}°")
print("knife edges (coplanar, facing opposite ways):", knife)
# self-crossing: does a folded-in roof poke out of the cube or into another hollow?
inside = all(np.all(np.abs(Q) <= 1 + 1e-9) for n, Q, l in inn); print("hollows inside the cube:", inside)
