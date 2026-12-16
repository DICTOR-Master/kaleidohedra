"""Part IV (16 Dec 2026): EXACT check of 8-XXXI (161-28): the truncated octahedron cut into three 120-degree wedges about the 3-fold
axis (1,1,1) (half-planes, Goldberg's wording), each halved by the central plane x+y+z = 0. Two starting directions for the half-planes
(toward a square face: (2,-1,-1) family; toward an edge: (1,-1,0) family) and their negatives. Same tests as exact_parts.py: cover,
congruence by a cell symmetry, Goldberg's formula. With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
ax = (1, 1, 1)
V0 = polytope(TO); vol0 = volume(V0, faces(V0, TO)); res = []
for start in ((2, -1, -1), (-2, 1, 1), (1, -1, 0), (-1, 1, 0)):
    dirs = [start, (start[2], start[0], start[1]), (start[1], start[2], start[0])]   # 120-degree turns about (1,1,1)
    parts = []
    for j in range(3):
        u, v = dirs[j], dirs[(j + 1) % 3]
        na, nb = cross(ax, u), cross(v, ax)
        if dot(na, v) < 0: na, nb = cross(u, ax), cross(ax, v)
        for s in (1, -1):
            H = TO + [(tuple(-x for x in na), 0), (tuple(-x for x in nb), 0), (tuple(-s * x for x in ax), 0)]
            V = polytope(H); F = faces(V, H); parts.append((V, F))
    tot = sum(volume(V, F) for V, F in parts); first = set(parts[0][0])
    cong = all(any({act(g, v) for v in V} == first for g in SYM) for V, F in parts)
    sigs = {signature(V, F) for V, F in parts}
    ok = tot == vol0 and cong and len(sigs) == 1 and next(iter(sigs)).endswith('161-28')
    res.append(ok)
    print(f'half-planes from {start}: 6 parts, cover exactly {tot == vol0} ({tot} of {vol0}), all congruent by a cell symmetry {cong}, part {sorted(sigs)}{"  <- Goldberg 8-XXXI, ok" if ok else ""}')
print('FINAL ok (8-XXXI exact)' if any(res) else 'FINAL: 8-XXXI not reproduced exactly')
