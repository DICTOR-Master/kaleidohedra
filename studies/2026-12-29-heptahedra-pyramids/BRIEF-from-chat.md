# Heptahedra pyramids and octahedra: counts and candidate OEIS sequences

Brief for Claude Code, from a Claude chat with DICTO on 29 December 2026.

**Status: candidates only. Nothing here has been submitted or proposed to the OEIS.** DICTO already has other sequences queued, and those come first. Do not submit, propose or publish anything without DICTO's approval.

## What to do

1. Compare the sequences below with DICTO's queued sequences, paper #126 ("The DICTO Heptahedra") and the Concordance. Report overlaps.
2. Recount all five candidates with independently written code. So far they come from one script.
3. Check whether each is already in the OEIS. The chat could not: automated access to the OEIS search page was refused. If it is refused for you too, ask DICTO to paste the rows into the search box at oeis.org.
4. Prove the formulas. They are fitted to computed terms, not proven.
5. Report back in one consolidated pass.

## The solid

DICTO's heptahedron: a regular tetrahedron with three corners cut a third of the way along the edges, and the fourth limb left whole.

- Faces: 1 regular hexagon, 3 equilateral triangles, 3 pentagons
- 10 corners, 15 edges, 8/9 of the tetrahedron's volume
- It fills space together with its turned-over copy (point reflection). Goldberg's 1978 work on space-filling heptahedra is the prior credit.

Coordinates, with tetrahedron corners c0 to c3 and c0 the whole limb:

```
c0 = (-3,-3,-3)   c1 = (3,3,-3)   c2 = (3,-3,3)   c3 = (-3,3,3)
```

- **D (limb down):** this solid, centred at a point `o`.
- **U (limb up):** all signs reversed, centred at `o + (2,2,2)`.
- A **turned pair** is D and U at the same `o`. They share a hexagon.
- All pairs with `o` in `4 * (x,y,z)`, where x+y+z is even, fill space. A 3,000-point random test found every point in exactly one solid. That is a numerical check, not a proof.

## Link to MgCu2

- Copper sites fall on all 10 corners, plus 3 points on the long edges, 1 unit from the limb tip (13 per solid; short edge = 1 unit).
- One magnesium site falls at the centre of the original, uncut tetrahedron.
- There is one heptahedron per MgCu2 formula unit.
- The solids are a way of dividing the structure. They are not physical walls in the metal. The usual division is into truncated and regular tetrahedra; the heptahedron is one of each joined.

## The two pyramids

Layers are numbered k = 0 (top) to n-1 (bottom).

**Triangular base.** Layer k has `o = (-4i-4j, -4i-4m, -4j-4m)` for i, j, m >= 0 and i+j+m = k. U is placed at every position. D is placed at every position **except in the bottom layer**, which leaves the base flat on its hexagons.

**Square base.** Layer k has `o = (-4k+4i+4j, 4i-4j, -4k)` for 0 <= i, j <= k. Both U and D are placed everywhere. The underside is jagged.

The sides are stepped, not flat.

## The octahedron

Two square pyramids of turned pairs, base to base, sharing their middle layer. With n layers from centre to tip, there are 2n-1 layers in all. Its outline is a stepped regular octahedron.

Positions: `o = 4 * (a,b,c)` with |a|+|b|+|c| <= n-1 and a+b+c of the same parity as n-1. When n is even, add 4 to the first coordinate so that every `o` stays on the lattice. Both U and D are placed at every position.

**Two different octahedra: ask DICTO which is meant.**

- **This one** is centred on a turned pair (n odd) or on a gap between pairs (n even). It is the one counted below.
- **Grown from the octahedron's own centre**, with one 1, 4, 9, ... pyramid per face, the totals would be 8, 40, 112, 240, ... (eight times A000330). This was not built or counted in the chat. It may match paper #126 or a queued sequence. Please check.

## Already in the OEIS: do not submit as new

| Count of solids | Terms from n = 1 | Entry |
|---|---|---|
| Triangular base | 1, 5, 14, 30, 55, 91, 140, 204, 285 | A000330, square pyramidal numbers |
| Square base | 2, 10, 28, 60, 110, 182, 280, 408, 570 | A006331, twice A000330 |
| Octahedron | 2, 12, 38, 88, 170, 292, 462, 688, 978 | Twice A005900, the octahedral numbers. The doubled sequence itself was not looked up |

None of the three pages (A000330, A006331, A005900) appeared to mention heptahedra, so a short comment on an existing entry may be possible.

The triangular pyramid adds 1, 4, 9, 16, ... solids as it grows. Paper #126 describes shells of 1, 4, 9, 16, ... bodies, so this may be the same growth already described there. **Please check.**

## Octahedron corners: a link to explain

Corners of the octahedron, n = 1 to 9: 14, 55, 140, 285, 506, 819, 1240, 1785, 2470.

Fitted formula: (n+1)(2n+1)(4n+3)/3. This equals the square pyramidal number P(2n+1), where P(m) = m(m+1)(2m+1)/6, so these are every second term of A000330 and not new as numbers.

It means: **the octahedron with n layers has as many corners as the triangular pyramid with 2n+1 layers has heptahedra.** The two formulas are identical, but the corner formula is only fitted. Open question: is there a geometric reason, such as a direct matching of corners to solids?

## Five candidates

Shared points are counted once. "Copper sites" means the corners plus the 3 long-edge points of each solid.

| Count | Terms from n = 1 | Fitted formula |
|---|---|---|
| Triangular, corners | 10, 32, 71, 131, 216, 330, 477, 661, 886 | (4n^3 + 27n^2 + 23n + 6)/6 |
| Triangular, copper sites | 13, 38, 80, 143, 231, 348, 498, 685, 913 | (4n^3 + 27n^2 + 41n + 6)/6 |
| Square, corners | 14, 49, 114, 217, 366, 569, 834, 1169, 1582 | (4n^3 + 21n^2 + 14n + 3)/3 |
| Square, copper sites | 20, 66, 147, 271, 446, 680, 981, 1357, 1816 | (8n^3 + 57n^2 + 49n + 6)/6 |
| Octahedron, copper sites | 20, 73, 176, 345, 596, 945, 1408, 2001, 2740 | (n+1)(8n^2 + 19n + 3)/3 |

- All five are simple cubics, which may count against a new entry unless the geometry makes them interesting.
- The triangular counts depend on leaving D out of the bottom layer. Any definition must say so.
- Suggested picks, if new: **triangular, copper sites** or **octahedron, copper sites**. They have the clearest physical meaning, and the octahedron needs no special rule for its bottom layer.
- Suggested order: DICTO's Platonic solid sequences first.

## Not checked

- DICTO's other four heptahedra
- The shells around the Platonic and Catalan solids
- The octahedron grown from its own centre
- Whether anyone has published these pyramids, octahedra or counts before

## Script

Python 3, no packages needed. It prints the counts for n = 1 to 12 and compares them with the formulas.

```python
B = [(-3, -3, -3), (3, 3, -3), (3, -3, 3), (-3, 3, 3)]


def points(o, s):
    """Corners and long-edge points of one solid. s = 1 for D, -1 for U."""
    c = [tuple(s * x for x in v) for v in B]

    def p(i, j):
        return tuple(o[a] + (2 * c[i][a] + c[j][a]) // 3 for a in range(3))

    tip = tuple(o[a] + c[0][a] for a in range(3))
    corners = [tip] + [p(i, j) for i in (1, 2, 3) for j in range(4) if j != i]
    return corners, [p(0, i) for i in (1, 2, 3)]


def up(o):
    return tuple(x + 2 for x in o), -1


def triangular(n):
    out = []
    for k in range(n):
        for i in range(k + 1):
            for j in range(k + 1 - i):
                m = k - i - j
                o = (-4 * i - 4 * j, -4 * i - 4 * m, -4 * j - 4 * m)
                out.append(up(o))
                if k < n - 1:
                    out.append((o, 1))
    return out


def square(n):
    out = []
    for k in range(n):
        for i in range(k + 1):
            for j in range(k + 1):
                o = (-4 * k + 4 * i + 4 * j, 4 * i - 4 * j, -4 * k)
                out += [up(o), (o, 1)]
    return out


def octahedron(n):
    m = n - 1
    shift = 4 * (m % 2)
    r = range(-m, m + 1)
    out = []
    for a in r:
        for b in r:
            for c in r:
                if abs(a) + abs(b) + abs(c) <= m and (a + b + c - m) % 2 == 0:
                    o = (4 * a + shift, 4 * b, 4 * c)
                    out += [up(o), (o, 1)]
    return out


def count(solids):
    corners, sites = set(), set()
    for o, s in solids:
        c, e = points(o, s)
        corners.update(c)
        sites.update(c + e)
    return len(solids), len(corners), len(sites)


FORMULAS = {
    "triangular": (triangular, lambda n: (
        n * (n + 1) * (2 * n + 1) / 6,
        (4 * n**3 + 27 * n**2 + 23 * n + 6) / 6,
        (4 * n**3 + 27 * n**2 + 41 * n + 6) / 6)),
    "square": (square, lambda n: (
        n * (n + 1) * (2 * n + 1) / 3,
        (4 * n**3 + 21 * n**2 + 14 * n + 3) / 3,
        (8 * n**3 + 57 * n**2 + 49 * n + 6) / 6)),
    "octahedron": (octahedron, lambda n: (
        2 * n * (2 * n**2 + 1) / 3,
        (n + 1) * (2 * n + 1) * (4 * n + 3) / 3,
        (n + 1) * (8 * n**2 + 19 * n + 3) / 3)),
}

for name, (build, formula) in FORMULAS.items():
    print(name, "(solids, corners, copper sites)")
    for n in range(1, 13):
        got = count(build(n))
        print(n, got, "ok" if got == formula(n) else "MISMATCH")
```
