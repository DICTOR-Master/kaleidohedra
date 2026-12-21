"""The cell-contact network of the c/h stackings as a layered network (Fable for DICTO, 16 Dec 2026). Purpose: one statement of the
network, the same as in the Lean module CellContact.lean, used by cc_nbr_proof.py (compared with the exact cells), cc_model_check.py
(compared with the exact BFS counts) and cc_sigma_law.py. Atomic layers t: bilayer k has its lower atoms in layer 2k and its upper atoms
in layer 2k + 1. e(k) (True = +) is the Haegg sign of the slanted bonds between layers 2k + 1 and 2k + 2; letter k is h when
e(k) != e(k - 1), c when they are equal. Sideways positions are written in the coordinates (m, n) of Z^2 in which the three slanted
bonds of a + crossing, going up, are TRI = {(1,0), (0,1), (-1,-1)}; NEG = -TRI. A step from layer t to layer t' adds an element of
S(a, b) = a TRI + b NEG (Minkowski sums). The steps:
   in the layer        t -> t        the six non-zero elements of HX = TRI + NEG                       size 2
   vertical bond       2k <-> 2k+1   S(0, 0) = {0}                                                     size 0
   slanted bond        2k+1 -> 2k+2  TRI if e(k) else NEG (and the opposite set going down)            size 1
   c-step (letter k)   2k -> 2k+2 and 2k-1 -> 2k+1: the same set as the slanted bond of e(k)           size 1
   h-step (letter k)   2k-1 <-> 2k+2: {0}                                                              size 0
With Claude (Anthropic)."""
TRI = frozenset({(1, 0), (0, 1), (-1, -1)}); NEG = frozenset({(-1, 0), (0, -1), (1, 1)})
def msum(X, Y): return frozenset((a + c, b + d) for (a, b) in X for (c, d) in Y)
HX = msum(TRI, NEG)
def S(a, b):
    out = frozenset({(0, 0)})
    for _ in range(a): out = msum(out, TRI)
    for _ in range(b): out = msum(out, NEG)
    return out
def up(s): return (1, 0) if s else (0, 1)
def dn(s): return (0, 1) if s else (1, 0)
def bonds(e, t):
    """the steps out of layer t that leave the layer: list of (t', a, b, name); the step adds an element of S(a, b)"""
    k, r = divmod(t, 2); out = []
    if r == 0:                                                              # lower atom of bilayer k
        out.append((2 * k + 1, 0, 0, 'vertical bond'))
        out.append((2 * k - 1, *dn(e(k - 1)), 'slanted bond'))
        if e(k) == e(k - 1): out.append((2 * k + 2, *up(e(k)), 'c-step'))               # letter k = c
        if e(k - 1) == e(k - 2): out.append((2 * k - 2, *dn(e(k - 1)), 'c-step'))       # letter k - 1 = c
        if e(k - 1) != e(k - 2): out.append((2 * k - 3, 0, 0, 'h-step'))                # letter k - 1 = h
    else:                                                                   # upper atom of bilayer k
        out.append((2 * k, 0, 0, 'vertical bond'))
        out.append((2 * k + 2, *up(e(k)), 'slanted bond'))
        if e(k + 1) == e(k): out.append((2 * k + 3, *up(e(k + 1)), 'c-step'))           # letter k + 1 = c
        if e(k) == e(k - 1): out.append((2 * k - 1, *dn(e(k)), 'c-step'))               # letter k = c
        if e(k + 1) != e(k): out.append((2 * k + 4, 0, 0, 'h-step'))                    # letter k + 1 = h
    return out
def signs_of_word(word, lo, hi, first=True):
    """signs e(k), lo <= k <= hi, of the periodic word (letter k = word[k mod p]); e(lo) = first"""
    p = len(word); e = {lo: first}
    for k in range(lo + 1, hi + 1): e[k] = (not e[k - 1]) if word[k % p] == 'h' else e[k - 1]
    return e
