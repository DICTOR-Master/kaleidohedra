"""Exact checks for a seven-tetrapak counterexample. Python 3.9+, standard library."""
import json
import sys
from collections import Counter
from fractions import Fraction
from itertools import combinations, permutations
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def unique_fields(pairs):
    obj = dict(pairs)
    require(len(obj) == len(pairs), "duplicate JSON key")
    return obj


def dot(p, q):
    return sum(a*b for a, b in zip(p, q))


def sub(p, q):
    return tuple(a-b for a, b in zip(p, q))


def cross(p, q):
    a, b, c = p
    d, e, f = q
    return (b*f-c*e, c*d-a*f, a*e-b*d)


def det(p, q, r):
    return dot(p, cross(q, r))


def volume6(a, b, c, d):
    return abs(det(sub(b, a), sub(c, a), sub(d, a)))


def planes(points, labels):
    """Return all outward supporting halfspaces keyed by maximal face."""
    result = {}
    for i, j, k in combinations(labels, 3):
        p = points[i]
        n = cross(sub(points[j], p), sub(points[k], p))
        if not any(n):
            continue
        for normal in (n, tuple(-s for s in n)):
            h = dot(normal, p)
            slack = {t: h-dot(normal, points[t]) for t in labels}
            if min(slack.values()) >= 0:
                face = ''.join(sorted(t for t in labels if slack[t] == 0))
                result[face] = normal, h
    return result


def corners(bounds):
    """Vertices of a bounded intersection, including a segment or a point."""
    result = set()
    for (a, h), (b, k), (c, m) in combinations(bounds, 3):
        den = det(a, b, c)
        if den == 0:
            continue
        # Cramer's rule. Fractions also handle a negative determinant.
        p = tuple(Fraction(h*x+k*y+m*z, den)
                  for x, y, z in zip(cross(b, c), cross(c, a), cross(a, b)))
        if all(dot(n, p) <= level for n, level in bounds):
            result.add(p)
    return result


def verify(data):
    require(type(data) is dict and set(data) == {"points", "hull", "cells", "edge"},
            "unexpected witness fields")
    raw, hull, cells, mark = (data[k] for k in ("points", "hull", "cells", "edge"))
    require(type(raw) is dict and len(raw) == 9, "need nine points")
    for label, coords in raw.items():
        require(len(label) == 1 and "A" <= label <= "Z", "invalid point label")
        require(type(coords) is list and len(coords) == 3 and
                all(type(x) is int for x in coords), "integer triples required")
    p = {s: tuple(x) for s, x in raw.items()}
    require(len(set(p.values())) == len(p), "coincident points")
    require(type(cells) is list and len(cells) == 7, "need seven cells")

    def labels(s, count):
        return (type(s) is str and len(s) == len(set(s)) == count
                and set(s) <= p.keys())

    require(labels(hull, 6) and labels(mark, 2) and
            all(labels(t, 4) for t in cells), "invalid hull, edge or cell")
    require(set(''.join(cells)) == p.keys(), "unused point")

    def d2(i, j):
        v = sub(p[i], p[j])
        return dot(v, v)

    # Each long edge is incident to two vertices, each vertex to one long edge.
    cell_bounds, total6 = [], 0
    for t in cells:
        for i in t:
            require(sorted(d2(i, j) for j in t if j != i) == [3, 3, 4],
                    "wrong shape at " + t)
        v6 = volume6(*(p[x] for x in t))
        require(v6 == 4, "wrong volume at " + t)
        total6 += v6
        bounds = list(planes(p, t).values())
        require(len(bounds) == 4, "degenerate cell")
        cell_bounds.append(bounds)

    faces = planes(p, hull)
    require(sorted(map(len, faces)) == [3, 3, 4, 4, 4], "unexpected hull facets")
    require(corners(list(faces.values())) == {p[i] for i in hull}, "wrong extreme points")
    require(all(dot(n, x) <= h for n, h in faces.values() for x in p.values()),
            "point outside hull")
    counts = Counter()
    for i, j in combinations(range(len(cells)), 2):
        common = set(cells[i]) & set(cells[j])
        require(len(common) < 4, "repeated cell")
        actual = corners(cell_bounds[i] + cell_bounds[j])
        require(actual == {p[s] for s in common},
                "bad intersection of " + cells[i] + " and " + cells[j])
        counts[len(common)] += 1

    # Triangulate each polygon by a fan and cone to the mean of all hull vertices.
    edges = {''.join(sorted(set(f) & set(g))) for f, g in combinations(faces, 2)
             if len(set(f) & set(g)) == 2}
    centre = tuple(Fraction(sum(col), len(hull)) for col in zip(*(p[i] for i in hull)))
    hull6 = 0
    for f in faces:
        fan = [e for e in edges if set(e) <= set(f) and f[0] not in e]
        require(len(fan) == len(f)-2, "incomplete facet fan")
        hull6 += sum(volume6(centre, p[f[0]], p[a], p[b]) for a, b in fan)
    require(total6 == hull6, "volume mismatch")

    # Close the marked edge under every distance-preserving facet bijection.
    # Include both orientations. A superset of realisable local moves is safe.
    seen, pending = set(), {''.join(sorted(mark))}
    while pending:
        e = pending.pop()
        require(e in edges, "mark is not an edge")
        seen.add(e)
        incident = [f for f in faces if set(e) <= set(f)]
        require(sorted(map(len, incident)) == [3, 4], "facet types at " + e)
        a, b = (faces[f][0] for f in incident)
        require(dot(a, b) > 0 and 4*dot(a, b)**2 == dot(a, a)*dot(b, b),
                "interior angle is not 120 degrees at " + e)
        for f in incident:
            for g in faces:
                if len(g) != len(f):
                    continue
                for perm in permutations(g):
                    image = dict(zip(f, perm))
                    if all(d2(i, j) == d2(image[i], image[j])
                           for i, j in combinations(f, 2)):
                        pending.add(''.join(sorted(image[x] for x in e)))
        pending -= seen

    print("Cells:", len(cells), "   Hull volume:", hull6 / 6)
    print("Pairs (empty, vertex, edge, triangle):", tuple(counts[j] for j in range(4)))
    print("Maximal facets (vertex sets):", ' '.join(sorted(faces)))
    print("Reachable edges:", ' '.join(sorted(seen)))
    print("Each sector is 120 degrees between one triangle and one quadrilateral.")
    print("PASS. Three sectors cannot alternate the two facet types cyclically.")


if __name__ == "__main__":
    if len(sys.argv) > 2:
        raise SystemExit("Usage: python verify.py [witness.json]")
    source = Path(sys.argv[1]) if len(sys.argv) == 2 else Path(__file__).with_name("witness.json")
    try:
        verify(json.loads(source.read_text(encoding="utf-8"), object_pairs_hook=unique_fields))
    except (OSError, ValueError) as problem:
        raise SystemExit("FAIL: " + str(problem))
