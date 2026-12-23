def cellcontacts(stack, k0, u0, N):
    # cells (Voronoi cells) of the atoms of the tetrahedral (diamond-type) net on the periodic stacking `stack`;
    # two atoms are neighbors when their cells share a face (the neighbour rule).
    # Atom (k,x,y,u): bilayer k, in-plane point (x*a1+y*a2)/3, u = 0 lower / 1 upper atom.
    p = len(stack); L = ['ABC'.index(c) for c in stack]
    D = [(1,1), (-2,1), (1,-2)]                         # the 3 shortest vectors from a point of A to B
    H = [(3,0), (-3,0), (0,3), (0,-3), (3,-3), (-3,3)]  # the 6 nearest atoms in the same layer
    eps = lambda k: 1 if (L[(k+1)%p]-L[k%p]) % 3 == 1 else -1
    cub = lambda k: eps(k) == eps(k-1)                  # bilayer k is cubic (c), else hexagonal (h)
    def nbrs(v):
        k, x, y, u = v
        out = [(k,x+a,y+b,u) for a,b in H]
        if u:
            e = eps(k); out += [(k,x,y,0)] + [(k+1,x+e*a,y+e*b,0) for a,b in D]
            if cub(k+1): out += [(k+1,x+e*a,y+e*b,1) for a,b in D]
            else: out.append((k+2,x,y,0))
            if cub(k): out += [(k-1,x-e*a,y-e*b,1) for a,b in D]
        else:
            e = eps(k-1); out += [(k,x,y,1)] + [(k-1,x-e*a,y-e*b,1) for a,b in D]
            if cub(k-1): out += [(k-1,x-e*a,y-e*b,0) for a,b in D]
            else: out.append((k-2,x,y,1))
            if cub(k): out += [(k+1,x+e*a,y+e*b,0) for a,b in D]
        return out
    v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [1]
    for _ in range(N):
        front = {w for v in front for w in nbrs(v) if w not in seen}
        seen |= front; out.append(len(front))
    return out
print(cellcontacts('ABCACB', 1, 0, 41))
