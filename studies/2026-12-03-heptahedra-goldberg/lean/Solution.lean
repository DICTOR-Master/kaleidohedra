module

public import Mathlib
public import DictoHeptahedra

@[expose] public section

/-!
# The DICTO Heptahedra (DICTO, paper #126): proofs

The same definitions and statements as `Challenge.lean`, with proofs transferred from the library `DictoHeptahedra`
(namespace `DictoHeptahedraProof`, whose definitions are copies of these).

With Claude (Anthropic).
-/

namespace DictoHeptahedra

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The point with parameters `s, t, r` of the parallelepiped with corner `o` and edges `a, b, c`. -/
def pt (o a b c : V) (s t r : ℝ) : V := o + s • a + t • b + r • c

/-- The parallelepiped `o + s a + t b + r c`, `s, t, r ∈ [0, 1]`. -/
def par (o a b c : V) : Set V := {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ x = pt o a b c s t r}

/-- Its first half, `s + t + r ≤ 3/2`. -/
def half1 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ r ∧ s + t + r ≤ 3 / 2 ∧ s ≤ 1 ∧ t ≤ 1 ∧ r ≤ 1 ∧ x = pt o a b c s t r}

/-- Its second half, `s + t + r ≥ 3/2`. -/
def half2 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ 3 / 2 ≤ s + t + r ∧ x = pt o a b c s t r}

/-- The point reflection through the centre of the parallelepiped. -/
noncomputable def refl (o a b c : V) (x : V) : V := (2 : ℝ) • (o + (1 / 2 : ℝ) • (a + b + c)) - x

/-- The tetrahedron `O, X₁, X₂, X₃` with its three outer corners cut at a third (kept corner `O`): barycentric coordinate at each
`Xᵢ` at most `2/3`. -/
def cutTet (O X₁ X₂ X₃ : V) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ l₁ + l₂ + l₃ ≤ 1 ∧ l₁ ≤ 2 / 3 ∧ l₂ ≤ 2 / 3 ∧ l₃ ≤ 2 / 3 ∧
    x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

/-- The lattice vector with integer coordinates `i, j, k`. -/
def latv (a b c : V) (i j k : ℤ) : V := (i : ℝ) • a + (j : ℝ) • b + (k : ℝ) • c

/-- The step along an edge: two thirds of it. -/
noncomputable def stp (O X : V) : V := (2 / 3 : ℝ) • (X - O)

/-- A translate of a set. -/
def tshift (v : V) (S : Set V) : Set V := (fun z => z + v) '' S

/-- The cone from `o` over the edges `a, b, c`. -/
def cone (o a b c : V) : Set V := {y | ∃ s t r : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ r ∧ y = pt o a b c s t r}

/-- **Proposition 3 (a).** The parallelepiped is the union of its two halves. -/
theorem par_eq_union (o a b c : V) : par o a b c = half1 o a b c ∪ half2 o a b c := by
  exact DictoHeptahedraProof.par_eq_union o a b c

/-- **Proposition 3 (b).** The second half is the point reflection of the first. -/
theorem half2_eq_refl (o a b c : V) : half2 o a b c = refl o a b c '' half1 o a b c := by
  exact DictoHeptahedraProof.half2_eq_refl o a b c

/-- **Proposition 3 (c).** The cut tetrahedron is the first half of the parallelepiped with edges `(2/3)(Xᵢ - O)`. -/
theorem cutTet_eq_half1 (O X₁ X₂ X₃ : V) :
    cutTet O X₁ X₂ X₃ = half1 O ((2 / 3 : ℝ) • (X₁ - O)) ((2 / 3 : ℝ) • (X₂ - O)) ((2 / 3 : ℝ) • (X₃ - O)) := by
  exact DictoHeptahedraProof.cutTet_eq_half1 O X₁ X₂ X₃

/-- **Theorem 7 (cone).** Build pieces (first halves moved by whole-number steps) stay in the cone. -/
theorem half1_shift_cone (o a b c : V) (i j k : ℕ) {x : V} (hx : x ∈ half1 o a b c) :
    x + latv a b c i j k ∈ cone o a b c := by
  exact DictoHeptahedraProof.half1_shift_cone o a b c i j k hx

/-- **Theorem 7 (cone).** Window pieces (second halves moved by whole-number steps) stay in the cone. -/
theorem half2_shift_cone (o a b c : V) (i j k : ℕ) {x : V} (hx : x ∈ half2 o a b c) :
    x + latv a b c i j k ∈ cone o a b c := by
  exact DictoHeptahedraProof.half2_shift_cone o a b c i j k hx

/-- **Theorem 7 (windows filled).** A cone point with `s + t + r < d + 1` lies in a build piece of depth at most `d` or a window piece of depth at most `d - 1`. -/
theorem window_cover (o a b c : V) (d : ℕ) {s t r : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (hr : 0 ≤ r)
    (hsum : s + t + r < d + 1) :
    (∃ i j k : ℕ, i + j + k ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half1 o a b c) ∨
    (∃ i j k : ℕ, i + j + k + 1 ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half2 o a b c) := by
  exact DictoHeptahedraProof.window_cover o a b c d hs ht hr hsum

section Topology

variable [TopologicalSpace V] [IsTopologicalAddGroup V] [ContinuousSMul ℝ V]

/-- **Corollary 2 (every tetrahedron cut at three corners by a third tiles space).** For a tetrahedron `O, X₁, X₂, X₃` (edges from `O` independent and spanning), the lattice translates of the cut tetrahedron and of its point reflection cover space, and two different tiles have disjoint interiors. -/
theorem corollary2 (O X₁ X₂ X₃ : V)
    (hspan : ∀ x : V, ∃ l₁ l₂ l₃ : ℝ, x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O))
    (hind : ∀ l₁ l₂ l₃ : ℝ, l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O) = 0 → l₁ = 0 ∧ l₂ = 0 ∧ l₃ = 0) :
    (∀ x : V, ∃ i j k : ℤ,
        x ∈ tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) (cutTet O X₁ X₂ X₃) ∨
        x ∈ tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k)
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)) ∧
    (∀ i j k i' j' k' : ℤ, (i, j, k) ≠ (i', j', k') →
      Disjoint (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) (cutTet O X₁ X₂ X₃)))
        (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i' j' k') (cutTet O X₁ X₂ X₃)))) ∧
    (∀ i j k i' j' k' : ℤ, (i, j, k) ≠ (i', j', k') →
      Disjoint (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k)
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)))
        (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i' j' k')
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)))) ∧
    (∀ i j k i' j' k' : ℤ,
      Disjoint (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) (cutTet O X₁ X₂ X₃)))
        (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i' j' k')
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)))) := by
  exact DictoHeptahedraProof.corollary2 O X₁ X₂ X₃ hspan hind

end Topology

/-! ## Theorem 8 (skins have the networks of Goldberg cages): the cone part and the walls

Cone coordinates: `coordMap o a b c x = o + x₀ a + x₁ b + x₂ c` with the steps `a, b, c = (2/3)(Xᵢ - O)`. The piece at
`n ∈ ℤ³` is the half `∑ tᵢ ≤ 3/2` (`t = x - n`) of the unit cell at `n`, the window piece the other half (`coordMap_piece`,
`coordMap_window`: the translates of `half1`, `half2`). A contact of positive area is three points not on a line in the
intersection (`areaContact`); for these convex pieces and faces this is overlap in positive area. -/

/-- A set has positive area (in the sense used here) when it contains three points not on a line. -/
def areaSet (S : Set V) : Prop :=
  ∃ p ∈ S, ∃ q ∈ S, ∃ r ∈ S, LinearIndependent ℝ ![q - p, r - p]

/-- Two sets have a contact of positive area when their intersection contains three points not on a line. -/
def areaContact (A B : Set V) : Prop := areaSet (A ∩ B)

/-- Two sets have a contact of positive length when their intersection contains two different points. -/
def lineContact (A B : Set V) : Prop := ∃ p ∈ A ∩ B, ∃ q ∈ A ∩ B, p ≠ q

/-- Cone coordinates. -/
abbrev Pt3 := Fin 3 → ℝ

/-- Lattice indices. -/
abbrev Z3 := Fin 3 → ℤ

/-- The unit cell at `n`. -/
def cell (n : Z3) : Set Pt3 :=
  {x | ((n 0 : ℝ) ≤ x 0 ∧ x 0 ≤ n 0 + 1) ∧ ((n 1 : ℝ) ≤ x 1 ∧ x 1 ≤ n 1 + 1) ∧
    ((n 2 : ℝ) ≤ x 2 ∧ x 2 ≤ n 2 + 1)}

/-- The sum of the coordinates of `x` measured from the corner `n`. -/
def tsum (n : Z3) (x : Pt3) : ℝ := (x 0 - n 0) + (x 1 - n 1) + (x 2 - n 2)

/-- The piece at `n`: the half `∑ tᵢ ≤ 3/2` of the cell (a heptahedron: three pentagons on the planes `sᵢ = nᵢ`, three
triangles on `sᵢ = nᵢ + 1`, one hexagon). -/
def piece (n : Z3) : Set Pt3 := {x | x ∈ cell n ∧ tsum n x ≤ 3 / 2}

/-- The window piece at `m`: the other half `∑ tᵢ ≥ 3/2` (three pentagons on `sᵢ = mᵢ + 1`, three triangles on `sᵢ = mᵢ`). -/
def window (m : Z3) : Set Pt3 := {x | x ∈ cell m ∧ 3 / 2 ≤ tsum m x}

/-- The pentagon face of the piece at `n` on the plane `s_k = n_k`. -/
def pentPiece (n : Z3) (k : Fin 3) : Set Pt3 := {x | x ∈ piece n ∧ x k = n k}

/-- The pentagon face of the window piece at `m` on the plane `s_k = m_k + 1`. -/
def pentWindow (m : Z3) (k : Fin 3) : Set Pt3 := {x | x ∈ window m ∧ x k = m k + 1}

/-- The triangle face of the window piece at `m` on the plane `s_k = m_k`. -/
def triWindow (m : Z3) (k : Fin 3) : Set Pt3 := {x | x ∈ window m ∧ x k = m k}

/-- The unit lattice vector `e_k`. -/
def eIdx (k : Fin 3) : Z3 := fun l => if l = k then 1 else 0

/-- Indices with no negative entry (the pieces of the build). -/
def nonneg (n : Z3) : Prop := 0 ≤ n 0 ∧ 0 ≤ n 1 ∧ 0 ≤ n 2

/-- The shell number `n₀ + n₁ + n₂`. -/
def isum (n : Z3) : ℤ := n 0 + n 1 + n 2

/-- The plane `s₀ + s₁ + s₂ = c` (the outer face of the cone's tetrahedron scaled by `2c/3`). -/
def level (c : ℝ) : Set Pt3 := {x | x 0 + x 1 + x 2 = c}

/-- The up triangle at `n`: corners `n + e₀, n + e₁, n + e₂`. -/
def upTri (n : Z3) : Set Pt3 :=
  {x | ((n 0 : ℝ) ≤ x 0 ∧ (n 1 : ℝ) ≤ x 1 ∧ (n 2 : ℝ) ≤ x 2) ∧ tsum n x = 1}

/-- The down triangle at `m`: corners `m + e₀ + e₁, m + e₀ + e₂, m + e₁ + e₂`. -/
def downTri (m : Z3) : Set Pt3 :=
  {x | (x 0 ≤ m 0 + 1 ∧ x 1 ≤ m 1 + 1 ∧ x 2 ≤ m 2 + 1) ∧ tsum m x = 2}

/-- Members of a skin: `Sum.inl n` is the piece at `n`, `Sum.inr m` the window piece at `m`. -/
abbrev Tile := Z3 ⊕ Z3

/-- The solid of a member. -/
def solid (X : Tile) : Set Pt3 := Sum.elim piece window X

/-- The section of a member by the plane `∑ sᵢ = d + 1`: up triangle or down triangle. -/
def sect (X : Tile) : Set Pt3 := Sum.elim upTri downTri X

/-- The pentagon faces of a member. -/
def pent (X : Tile) (k : Fin 3) : Set Pt3 := Sum.elim (fun n => pentPiece n k) (fun m => pentWindow m k) X

/-- Membership of skin `d`: pieces of shell `d` and the window pieces that come in with it (shell number `d - 1`). -/
def inSkin (d : ℕ) (X : Tile) : Prop := Sum.elim (fun n => nonneg n ∧ isum n = d) (fun m => nonneg m ∧ isum m + 1 = d) X

/-- The pentagon contact between two members. -/
def pentContact (X Y : Tile) : Prop := ∃ k l, areaContact (pent X k) (pent Y l)

/-- The point of the cone with coordinates `x` (steps `a, b, c` from `o`). -/
def coordMap (o a b c : V) (x : Pt3) : V := o + x 0 • a + x 1 • b + x 2 • c

/-- **Contacts of positive area are kept by the affine coordinate map**, so they can be read in unit cubes. -/
theorem areaContact_image_iff (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (A B : Set Pt3) : areaContact (coordMap o a b c '' A) (coordMap o a b c '' B) ↔ areaContact A B := by
  exact DictoHeptahedraProof.areaContact_image_iff o a b c hind A B

/-- The piece at `n` is the first half of the parallelepiped (`half1`, the cut tetrahedron) moved by the lattice vector `n`. -/
theorem coordMap_piece (o a b c : V) (n : Z3) :
    coordMap o a b c '' piece n = tshift (latv a b c (n 0) (n 1) (n 2)) (half1 o a b c) := by
  exact DictoHeptahedraProof.coordMap_piece o a b c n

/-- The window piece at `m` is the second half of the parallelepiped (`half2`) moved by the lattice vector `m`. -/
theorem coordMap_window (o a b c : V) (m : Z3) :
    coordMap o a b c '' window m = tshift (latv a b c (m 0) (m 1) (m 2)) (half2 o a b c) := by
  exact DictoHeptahedraProof.coordMap_window o a b c m

/-- **Unit-cube contact lemma (pentagons).** In the lattice tiling by pieces and window pieces, a pentagon face of the piece
at `n` and a pentagon face of the window piece at `m` overlap in positive area exactly when `m = n - e_k` for some `k`. -/
theorem pent_contact_iff (n m : Z3) :
    (∃ k l, areaContact (pentPiece n k) (pentWindow m l)) ↔ ∃ k, m = n - eIdx k := by
  exact DictoHeptahedraProof.pent_contact_iff n m

/-- Two different pieces of the tiling never have overlapping pentagon faces. -/
theorem pent_piece_piece {n n' : Z3} {k l : Fin 3} (hc : areaContact (pentPiece n k) (pentPiece n' l)) : n = n' := by
  exact DictoHeptahedraProof.pent_piece_piece hc

/-- Two different window pieces of the tiling never have overlapping pentagon faces. -/
theorem pent_window_window {m m' : Z3} {k l : Fin 3} (hc : areaContact (pentWindow m k) (pentWindow m' l)) :
    m = m' := by
  exact DictoHeptahedraProof.pent_window_window hc

/-- The whole contact of the piece at `n` and the window piece at `n - e_k` lies in their pentagon faces on `s_k = n_k`. -/
theorem contact_in_pentagons (n : Z3) (k : Fin 3) :
    piece n ∩ window (n - eIdx k) ⊆ pentPiece n k ∩ pentWindow (n - eIdx k) k := by
  exact DictoHeptahedraProof.contact_in_pentagons n k

/-- **The overlap is a hexagon**: the pentagon of the piece at `n` on `s_k = n_k` and the pentagon of the window piece at
`n - e_k` overlap in the points of the cell on that plane with `1/2 ≤ ∑ tᵢ ≤ 3/2` (`t = s - n`). -/
theorem pent_overlap (n : Z3) (k : Fin 3) (x : Pt3) :
    x ∈ pentPiece n k ∩ pentWindow (n - eIdx k) k ↔
      x ∈ cell n ∧ x k = n k ∧ 1 / 2 ≤ tsum n x ∧ tsum n x ≤ 3 / 2 := by
  exact DictoHeptahedraProof.pent_overlap n k x

/-- In a skin, the piece at `n` and the window piece at `m` (shell numbers `d` and `d - 1`) meet in positive area exactly when
`m = n - e_k`. -/
theorem skin_piece_window {n m : Z3} (hs : isum m + 1 = isum n) :
    areaContact (piece n) (window m) ↔ ∃ k, m = n - eIdx k := by
  exact DictoHeptahedraProof.skin_piece_window hs

/-- **Sections.** The section of a member of skin `d` by the plane `∑ sᵢ = d + 1` is its small triangle. -/
theorem section_eq (d : ℕ) {X : Tile} (hX : inSkin d X) : solid X ∩ level ((d : ℝ) + 1) = sect X := by
  exact DictoHeptahedraProof.section_eq d hX

/-- **The sections cover the triangle** `sᵢ ≥ 0, ∑ sᵢ = d + 1`: every point of it lies in the up triangle of a piece of skin
`d` or in the down triangle of a window piece of skin `d`. -/
theorem skin_sections_cover (d : ℕ) {x : Pt3} (h0 : 0 ≤ x 0) (h1 : 0 ≤ x 1) (h2 : 0 ≤ x 2)
    (hs : x 0 + x 1 + x 2 = d + 1) : ∃ X : Tile, inSkin d X ∧ x ∈ sect X := by
  exact DictoHeptahedraProof.skin_sections_cover d h0 h1 h2 hs

/-- **No overlaps**: two different small triangles of skin `d` meet in no positive area. -/
theorem sections_no_overlap (d : ℕ) {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) :
    ¬ areaContact (sect X) (sect Y) := by
  exact DictoHeptahedraProof.sections_no_overlap d hX hY hXY

/-- **Theorem 8, one cone.** For two different members of skin `d` in one cone, a pentagon contact, and also any contact of
positive area, happens exactly when their small triangles in the plane `∑ sᵢ = d + 1` share a side. So the bond network of
skin `d` in a cone is the dual graph of the triangle cut into `(d + 1)²` small triangles (pieces up, window pieces down). -/
theorem skin_network (d : ℕ) {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) :
    (pentContact X Y ↔ lineContact (sect X) (sect Y)) ∧
      (areaContact (solid X) (solid Y) ↔ lineContact (sect X) (sect Y)) := by
  exact DictoHeptahedraProof.skin_network d hX hY hXY

/-- **Theorem 8, one cone, real pieces.** The same statement for the real pieces of the cone of any tetrahedron (edges from
`o` independent). -/
theorem skin_network_real (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (d : ℕ) {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) :
    ((∃ k l, areaContact (coordMap o a b c '' pent X k) (coordMap o a b c '' pent Y l)) ↔
        lineContact (sect X) (sect Y)) ∧
      (areaContact (coordMap o a b c '' solid X) (coordMap o a b c '' solid Y) ↔ lineContact (sect X) (sect Y)) := by
  exact DictoHeptahedraProof.skin_network_real o a b c hind d hX hY hXY

/-- **Wall, pieces.** A piece of one cone (index `n ≥ 0`) and a piece of the neighbouring cone (index `n' ≥ 0`, coordinates
of the neighbour) meet in positive area exactly when both sit on the wall (`n₂ = 0`) in the same wall cell (`n' = n`); then
they meet in their pentagon faces on the wall. -/
theorem wall_piece_piece (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {n n' : Z3} (hn : nonneg n) (hn' : nonneg n') :
    (areaContact (coordMap o a b c '' piece n) (coordMap o a b (α • a + β • b - γ • c) '' piece n') ↔
        n 2 = 0 ∧ n' = n) ∧
      (areaContact (coordMap o a b c '' pentPiece n 2) (coordMap o a b (α • a + β • b - γ • c) '' pentPiece n' 2) ↔
        n 2 = 0 ∧ n' = n) := by
  exact DictoHeptahedraProof.wall_piece_piece o a b c hind hγ hn hn'

/-- **Wall, window pieces.** A window piece of one cone and one of the neighbouring cone meet in positive area exactly when
both sit on the wall in the same wall cell; they meet in a triangle face (on the wall), and no pentagon face of either takes
part in any contact of positive area across the wall. -/
theorem wall_window_window (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {m m' : Z3} (hm : nonneg m) (hm' : nonneg m') :
    (areaContact (coordMap o a b c '' window m) (coordMap o a b (α • a + β • b - γ • c) '' window m') ↔
        m 2 = 0 ∧ m' = m) ∧
      (∀ k l : Fin 3, ¬ areaContact (coordMap o a b c '' pentWindow m k)
        (coordMap o a b (α • a + β • b - γ • c) '' pentWindow m' l)) ∧
      (coordMap o a b c '' window m ∩ coordMap o a b (α • a + β • b - γ • c) '' window m' ⊆
        coordMap o a b c '' triWindow m 2) := by
  exact DictoHeptahedraProof.wall_window_window o a b c hind hγ hm hm'

/-- **Wall, a piece and a window piece** of the two cones never meet in positive area. -/
theorem wall_piece_window (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {n m : Z3} (hn : nonneg n) (hm : nonneg m) :
    ¬ areaContact (coordMap o a b c '' piece n) (coordMap o a b (α • a + β • b - γ • c) '' window m) ∧
      ¬ areaContact (coordMap o a b c '' window m) (coordMap o a b (α • a + β • b - γ • c) '' piece n) := by
  exact DictoHeptahedraProof.wall_piece_window o a b c hind hγ hn hm

end DictoHeptahedra
