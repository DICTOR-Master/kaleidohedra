module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XIV-0 (the diamond-seven) and 7-XXV (its halves through the axis): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table: 7-XIV-0 "1/4 of double rhombic honeycomb
(diamond-seven)", 7-XXV "infinite family, 1/2 of 7-XIV-0" (the caption's "14 edges" is a misprint for 13, 5 Dec study
finding 1); the diamond-seven from M. Goldberg, Several new space-filling polyhedra, Geom. Dedicata 5 (1976) §5.

* **7-XIV-0**: the diamond-seven with corners `(±1, 0, 0)`, `(0, ±1, 1)`, `(0, ±1/2, 0)`. Its half `y ≥ 0` is Goldberg's 6-XX
  (`HexaXX.lean`), and the eight copies of the 6-XX certificate pair up under the mirror `y ↦ -y` (up to lattice vectors),
  so four copies of the diamond-seven tile space by the same body-centred cubic lattice (`scripts/gen_ds.py`). The
  certificate is checked by `decide +kernel`.
* **7-XXV**: the half `x + t y ≤ 0` (every `t`, indeed every plane through the `z`-axis): the half-turn about the
  `z`-axis maps the diamond-seven to itself and exchanges the two sides of every plane through that axis
  (`fillsSpace_half`).
-/

namespace GoldbergRevisited

open Set

def ds7Corners : List Q3 :=
  [![-1, 0, 0], ![0, 1 / 2, 0], ![0, -1 / 2, 0], ![1, 0, 0], ![0, 1, 1], ![0, -1, 1]]

def ds7Mots : Fin 4 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![1, 1, 1]⟩,
  ⟨![![0, 0, -1], ![0, 1, 0], ![1, 0, 0]], ![2, 1, 0]⟩,
  ⟨![![0, 0, 1], ![0, 1, 0], ![-1, 0, 0]], ![0, 1, 0]⟩]

def ds7Normals : List Q3 :=
  [![0, 0, 1], ![1, -2, 1], ![1, 2, 1], ![1, 0, -1], ![1, 2, -1], ![1, -2, -1], ![1, 0, 1], ![1, 0, 0], ![0, 1, -1], ![0, 1, 1], ![1, 1, 0], ![1, -1, 0]]

def ds7Basis : Fin 3 → Q3 := ![![-1, -1, 1], ![-2, 0, 0], ![-1, -1, -1]]

def ds7Cert : Cert where
  corners := ds7Corners
  m := 4
  mot := ds7Mots
  basis := ds7Basis
  reach := 2
  normals := ds7Normals
  tets := [(0, 3, 1, 4), (0, 5, 3, 4), (0, 5, 2, 3)]

theorem ds7Cert_check : ds7Cert.check = true := by decide +kernel

/-- **Goldberg's 7-XIV-0**, the diamond-seven (its corners) -/
def goldberg7XIV0 : Set Space :=
  convexHull ℝ {!₂[-1, 0, 0], !₂[0, 1 / 2, 0], !₂[0, -1 / 2, 0], !₂[1, 0, 0], !₂[0, 1, 1], !₂[0, -1, 1]}

theorem ds7Cert_piece : ds7Cert.piece = goldberg7XIV0 := by
  rw [Cert.piece, hullL, goldberg7XIV0]
  congr 1
  simp only [ds7Cert, ds7Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem goldberg7XIV0_fillsSpace : FillsSpace goldberg7XIV0 :=
  ds7Cert_piece ▸ Cert.fillsSpace ds7Cert_check

theorem sigZ_pt (a b c : ℝ) : sigZ !₂[a, b, c] = !₂[-a, -b, c] := by
  ext i; fin_cases i <;> simp [sigZ_apply]

theorem sigZ_ds7_sub : sigZ '' goldberg7XIV0 ⊆ goldberg7XIV0 := by
  rw [goldberg7XIV0, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl <;> rw [sigZ_pt] <;> norm_num

/-- **every plane through the axis of the diamond-seven halves it into space-fillers** -/
theorem ds7Half_fillsSpace {n₁ n₂ : ℝ} (hn : ¬ (n₁ = 0 ∧ n₂ = 0)) :
    FillsSpace (goldberg7XIV0 ∩ {z | inner ℝ (!₂[n₁, n₂, 0] : Space) z ≤ 0}) := by
  refine fillsSpace_half goldberg7XIV0_fillsSpace
    (by rw [goldberg7XIV0]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [goldberg7XIV0]; exact convex_convexHull ℝ _) sigZ (image_eq_of_invol sigZ_sigZ sigZ_ds7_sub) sigZ_sigZ ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩
  · intro z; simp [inner3, sigZ_apply]; ring

/-- **Goldberg's 7-XXV**: the half `x + t y ≤ 0` of the diamond-seven -/
def goldberg7XXV (t : ℝ) : Set Space := goldberg7XIV0 ∩ {z | inner ℝ (!₂[1, t, 0] : Space) z ≤ 0}

/-- **every member of 7-XXV fills space** (every `t`) -/
theorem goldberg7XXV_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXV t) :=
  ds7Half_fillsSpace (fun h => one_ne_zero h.1)

end GoldbergRevisited
