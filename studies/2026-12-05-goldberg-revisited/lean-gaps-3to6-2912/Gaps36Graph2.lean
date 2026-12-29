import Gaps36Graph
/-!
# Lean gaps Parts III-VI (29 Dec 2026): spanning trees counted edge by edge

`treeCountP n E`: the number of ways to choose `n - 1` edges of the list `E`, going through the list once and taking an
edge only if it closes no cycle with those taken before. It counts the same sets as `treeCount` (the sets of `n - 1` edges
without a cycle) and leaves a branch as soon as a cycle appears, which is faster in the kernel. The equality with
`treeCount` is not proved in general; it is checked on the controls and on the hexagonal prism.

With Claude (Anthropic).
-/
namespace GoldbergRevisited

/-- the choices of `k` more edges from the list without a cycle, the classes so far being `l` -/
def treesFrom : List (ℕ × ℕ) → ℕ → List ℕ → ℕ
  | [], k, _ => if k = 0 then 1 else 0
  | e :: es, k, l =>
    if k = 0 then 1 else if es.length + 1 < k then 0 else
      (match joinLab l e with
        | some l' => treesFrom es (k - 1) l'
        | none => 0) + treesFrom es k l

/-- **the number of spanning trees**, counted edge by edge -/
def treeCountP (n : ℕ) (E : List (ℕ × ℕ)) : ℕ := treesFrom E (n - 1) (List.range n)

/-- controls: the triangular prism (75), the cube (384); the hexagonal prism (8100, equal to `treeCount`) -/
theorem treeCountP_controls :
    treeCountP 6 [(0, 1), (1, 2), (0, 2), (3, 4), (4, 5), (3, 5), (0, 3), (1, 4), (2, 5)] = 75 ∧
    treeCountP 8 [(0, 1), (1, 2), (2, 3), (0, 3), (4, 5), (5, 6), (6, 7), (4, 7), (0, 4), (1, 5), (2, 6), (3, 7)] = 384 ∧
    treeCountP 12 (edgesOf hexPrismI) = 8100 := by
  decide +kernel

end GoldbergRevisited
