module

public import Mathlib

@[expose] public section

/-!
# Close-packed stackings: keyed assemblies are exactly the stackings, words and stackings correspond

Source: DICTO, *A Key for the Close-Packed Stackings*, draft of 8 December 2026, Theorem 6 (rigidity and words), its
combinatorial core, and the dot rule in an abstract form.

**Model.** Layers are indexed by `ℤ`; the sites of a layer are the points of the triangular lattice, coordinates `ℤ × ℤ`,
with the six in-plane neighbours `±(1,0)`, `±(0,1)`, `±(1,-1)` (`tri`). An assembly of keyed cells gives each site of
each layer a position `pos i p : ZMod 3` (A, B, C) and a cell `τ i p : Bool` (`true` = trapezo-rhombic dodecahedron, h;
`false` = rhombic dodecahedron, c). The geometric facts proved exactly in the paper enter as hypotheses of
`assembly_is_stacking`: in-plane faces join translates, so in-plane neighbours have the same position (`hpos`);
between-layer faces join a cell to the layer above over a different position (`hstep`); each cell fits the layers next
to it, the RD (turned) with them over two different positions, the TRD (mirrored) over the same one (`htype`). The
indexing of layers and sites itself (one layer per height, the sites of a layer forming one triangular lattice) is the
paper's steps (1)-(2) and is presupposed here.

**Informal statements.** `assembly_is_stacking`: such an assembly is a close-packed stacking, every layer over one
position, consecutive layers different, every cell the cell of its layer's letter; `stacking_is_assembly`: conversely.
`tri_connected`: the triangular lattice is connected through in-plane neighbours; `layers_uniform`: the abstract lemma;
`keep_iff_word`: a labelling of the sites that agrees across in-plane neighbours is exactly one given by a word, one value
per layer, and the word is unique. `next_position`: the letter of a layer decides the next position (h repeats the layer
below, c takes the third). `stacking_of_word`: every word in h and c is the letter word of exactly one stacking for each
choice of two different first positions. Controls: `needs_inplane_keep`, `needs_step` (drop `hpos`, or drop `hstep`, and
an assembly that is not a stacking exists), `no_keep_mixed` (abstract). `dot_fits_iff`, `dot_kills_half_turn`: on an
abstract between-layer rhombus, of the four matchings that keep obtuse corners on obtuse corners the dot admits exactly
two, never a matching together with its half-turn; the rhombus geometry is a modelling assumption.
-/

namespace DictoMetal

/-- The six in-plane neighbours of the triangular lattice. -/
def tri (p q : ℤ × ℤ) : Prop :=
  q = p + (1, 0) ∨ q = p + (-1, 0) ∨ q = p + (0, 1) ∨ q = p + (0, -1) ∨ q = p + (1, -1) ∨ q = p + (-1, 1)

/-- A stacking: positions of the layers, consecutive layers different. -/
def IsStacking (a : ℤ → ZMod 3) : Prop := ∀ i, a (i + 1) ≠ a i

/-- The letter of a layer: `true` (h) when the layers below and above lie over the same position. -/
def letter (a : ℤ → ZMod 3) (i : ℤ) : Bool := decide (a (i - 1) = a (i + 1))

/-- The third position: for `p ≠ q` in `ZMod 3`, `-p - q` is the position other than `p` and `q`. -/
def nxt (p q : ZMod 3) (b : Bool) : ZMod 3 := if b then p else -p - q

/-- The four matchings of two between-layer rhombi that keep obtuse corners on obtuse corners, as maps of corner indices
(corners in cyclic order 0 = the pole corner, obtuse, carrying the dot; 1 acute; 2 = the obtuse corner opposite the dot; 3 acute): the rotations `k ↦ k + r` and
the reflections `k ↦ r - k`, `r ∈ {0, 2}`. -/
abbrev matching (r : Fin 4) (s : Bool) (k : Fin 4) : Fin 4 := if s then r - k else k + r

/-- The dot rule: B's dot (corner 0) lands on the corner of A opposite A's dot (corner 2). -/
abbrev dotFits (r : Fin 4) (s : Bool) : Prop := matching r s 0 = 2

-- END DEFINITIONS

variable {P : Type*}

/-- Abstract core: in-plane keep plus in-plane connectedness make every layer carry one value. -/
theorem layers_uniform {α : Type*} (adj : P → P → Prop) (τ : ℤ → P → α)
    (hk : ∀ i p q, adj p q → τ i p = τ i q)
    (hconn : ∀ p q, Relation.ReflTransGen adj p q) (p0 : P) :
    ∀ i p, τ i p = τ i p0 := by
  sorry

/-- Every layer of the triangular lattice is connected through in-plane neighbours. -/
theorem tri_connected (p q : ℤ × ℤ) : Relation.ReflTransGen tri p q := by
  sorry

/-- In-plane keep on the triangular lattice holds exactly for the labellings given by a word, and the word is unique. -/
theorem keep_iff_word {α : Type*} (τ : ℤ → ℤ × ℤ → α) :
    (∀ i p q, tri p q → τ i p = τ i q) ↔ ∃! x : ℤ → α, ∀ i p, τ i p = x i := by
  sorry

/-- **Theorem 6, combinatorial core**: an assembly whose in-plane faces join translates, whose between-layer faces join cells
over different positions, and whose cells fit the layers next to them, is a close-packed stacking with every cell the cell of its
layer's letter. -/
theorem assembly_is_stacking (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool)
    (hpos : ∀ i p q, tri p q → pos i p = pos i q)
    (hstep : ∀ i p, pos (i + 1) p ≠ pos i p)
    (htype : ∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) :
    ∃ a : ℤ → ZMod 3, IsStacking a ∧ (∀ i p, pos i p = a i) ∧ ∀ i p, τ i p = letter a i := by
  sorry

/-- Conversely every stacking is such an assembly. -/
theorem stacking_is_assembly (a : ℤ → ZMod 3) (ha : IsStacking a) :
    (∀ i p q, tri p q → (fun i (_ : ℤ × ℤ) => a i) i p = (fun i (_ : ℤ × ℤ) => a i) i q) ∧
    (∀ i (_ : ℤ × ℤ), a (i + 1) ≠ a i) ∧
    (∀ i (_ : ℤ × ℤ), letter a i = decide (a (i - 1) = a (i + 1))) := by
  sorry

/-- The letter of a layer decides the next position: mirrored (h) repeats the layer below, turned (c) takes the third. -/
theorem next_position (a : ℤ → ZMod 3) (ha : IsStacking a) (i : ℤ) :
    a (i + 1) = nxt (a (i - 1)) (a i) (letter a i) := by
  sorry

/-- **Words and stackings** (the construction of the ice entry): for every word `x` and every two different first positions,
there is exactly one stacking with these first positions whose letter word is `x`. -/
theorem stacking_of_word (x : ℤ → Bool) (a0 a1 : ZMod 3) (h01 : a0 ≠ a1) :
    ∃! a : ℤ → ZMod 3, IsStacking a ∧ a 0 = a0 ∧ a 1 = a1 ∧ ∀ i, letter a i = x i := by
  sorry

/-- Control: the in-plane keep cannot be dropped (one site of layer 0 shifted: steps and cell types still fit). -/
theorem needs_inplane_keep :
    ∃ (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool),
      (∀ i p, pos (i + 1) p ≠ pos i p) ∧ (∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) ∧
      ¬ ∃ a : ℤ → ZMod 3, ∀ i p, pos i p = a i := by
  sorry

/-- Control: the between-layer step cannot be dropped (all layers over one position: in-plane keep and cell types fit, but
no stacking). -/
theorem needs_step :
    ∃ (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool),
      (∀ i p q, tri p q → pos i p = pos i q) ∧ (∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) ∧
      ¬ ∃ a : ℤ → ZMod 3, IsStacking a ∧ ∀ i p, pos i p = a i := by
  sorry

/-- Control (abstract): without the in-plane keep a layer can mix values. -/
theorem no_keep_mixed : ∃ τ : ℤ → Bool → Bool, ¬ ∃ x : ℤ → Bool, ∀ i p, τ i p = x i := by
  sorry

/-- Of the four matchings (`r ∈ {0, 2}`, either `s`), the dot admits exactly those with `r = 2`. -/
theorem dot_fits_iff (r : Fin 4) (s : Bool) (hr : r = 0 ∨ r = 2) : dotFits r s ↔ r = 2 := by
  sorry

/-- The dot never admits a matching together with its half-turn (the matching followed by `k ↦ k + 2`, which is `r ↦ r + 2`). -/
theorem dot_kills_half_turn (r : Fin 4) (s : Bool) : dotFits r s → ¬ dotFits (r + 2) s := by
  sorry

end DictoMetal
