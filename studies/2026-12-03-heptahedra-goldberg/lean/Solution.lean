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

/-! ## Theorem 8 for the whole build; the icosahedron and dodecahedron builds

A closed fan (`ClosedFan`) is the cone-adjacency hypothesis: independent steps per cone; across each wall a partner cone
sharing two steps, its third step strictly on the other side; any two cones that are not partners separated by a linear form
vanishing at most along one edge ray. The two concrete builds are given by exact data in `ℤ[φ]` (`a + b φ` as `(a, b)`) and
are proved to be closed fans from their coordinates. The Goldberg graphs are built from coordinates (dodecahedron,
truncated icosahedron), the chamfer (Goldberg–Coxeter operation GC(2,0)) and the leapfrog (GC(1,1)). -/

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

/-- `a + b φ`. -/
abbrev ZP := ℤ × ℤ

/-- A vector with entries in `ℤ[φ]`. -/
abbrev ZV := ZP × ZP × ZP

def zpAdd (x y : ZP) : ZP := (x.1 + y.1, x.2 + y.2)

def zpNeg (x : ZP) : ZP := (-x.1, -x.2)

def zpSub (x y : ZP) : ZP := (x.1 - y.1, x.2 - y.2)

def zpMul (x y : ZP) : ZP := (x.1 * y.1 + x.2 * y.2, x.1 * y.2 + x.2 * y.1 + x.2 * y.2)

/-- Exact positivity of `a + b φ`. -/
def zpPos (x : ZP) : Bool :=
  (decide (0 ≤ x.1) && decide (0 ≤ x.2) && decide (0 < x.1 + x.2)) ||
  (decide (0 < x.1) && decide (x.2 < 0) && decide (0 < x.1 * x.1 + x.1 * x.2 - x.2 * x.2)) ||
  (decide (x.1 < 0) && decide (0 < x.2) && decide (x.1 * x.1 + x.1 * x.2 - x.2 * x.2 < 0))

def zpNonneg (x : ZP) : Bool := decide (x = (0, 0)) || zpPos x

def zvAdd (u v : ZV) : ZV := (zpAdd u.1 v.1, zpAdd u.2.1 v.2.1, zpAdd u.2.2 v.2.2)

def zvSub (u v : ZV) : ZV := (zpSub u.1 v.1, zpSub u.2.1 v.2.1, zpSub u.2.2 v.2.2)

def zvSmul (c : ZP) (u : ZV) : ZV := (zpMul c u.1, zpMul c u.2.1, zpMul c u.2.2)

def zvDot (u v : ZV) : ZP := zpAdd (zpAdd (zpMul u.1 v.1) (zpMul u.2.1 v.2.1)) (zpMul u.2.2 v.2.2)

def zvCross (u v : ZV) : ZV :=
  (zpSub (zpMul u.2.1 v.2.2) (zpMul u.2.2 v.2.1), zpSub (zpMul u.2.2 v.1) (zpMul u.1 v.2.2),
    zpSub (zpMul u.1 v.2.1) (zpMul u.2.1 v.1))

def zvDet (u v w : ZV) : ZP := zvDot u (zvCross v w)

/-- The golden ratio. -/
noncomputable def gold : ℝ := (1 + Real.sqrt 5) / 2

/-- The real number `a + b φ`. -/
noncomputable def ev (x : ZP) : ℝ := x.1 + x.2 * gold

/-- The real vector of a `ℤ[φ]` vector. -/
noncomputable def evV (u : ZV) : Fin 3 → ℝ := ![ev u.1, ev u.2.1, ev u.2.2]

/-- Entry `i` of a triple. -/
def g3 {α : Type*} (x : α × α × α) (i : ℕ) : α := if i = 0 then x.1 else if i = 1 then x.2.1 else x.2.2

def zv0 : ZV := ((0, 0), (0, 0), (0, 0))

/-- The six permutations of three positions. -/
def perm6N (n : ℕ) : Equiv.Perm (Fin 3) :=
  if n = 1 then Equiv.swap 0 1 else if n = 2 then Equiv.swap 0 2 else if n = 3 then Equiv.swap 1 2
  else if n = 4 then Equiv.swap 0 1 * Equiv.swap 1 2 else if n = 5 then Equiv.swap 1 2 * Equiv.swap 0 1 else 1

/-- The squared distance of two directions. -/
def zvD2 (u v : ZV) : ZP := zvDot (zvSub u v) (zvSub u v)

/-- Corner directions (`a + b φ` per coordinate). -/
def icoDirs : List ZV :=
  [((0, 0), (1, 0), (0, 1)),
   ((1, 0), (0, 1), (0, 0)),
   ((0, 1), (0, 0), (1, 0)),
   ((0, 0), (1, 0), (0, -1)),
   ((1, 0), (0, -1), (0, 0)),
   ((0, -1), (0, 0), (1, 0)),
   ((0, 0), (-1, 0), (0, 1)),
   ((-1, 0), (0, 1), (0, 0)),
   ((0, 1), (0, 0), (-1, 0)),
   ((0, 0), (-1, 0), (0, -1)),
   ((-1, 0), (0, -1), (0, 0)),
   ((0, -1), (0, 0), (-1, 0))]

/-- The triangles (cones), corner labels. -/
def icoTri : List (ℕ × ℕ × ℕ) :=
  [(0, 1, 2), (0, 1, 7), (0, 2, 6), (0, 5, 6), (0, 5, 7), (1, 2, 8), (1, 3, 7), (1, 3, 8), (2, 4, 6), (2, 4, 8), (3, 7, 11), (3, 8, 9), (3, 9, 11), (4, 6, 10), (4, 8, 9), (4, 9, 10), (5, 6, 10), (5, 7, 11), (5, 10, 11), (9, 10, 11)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def icoPart : List (ℕ × ℕ × ℕ) :=
  [(5, 2, 1), (6, 4, 0), (8, 3, 0), (16, 2, 4), (17, 1, 3), (9, 7, 0), (10, 1, 7), (11, 5, 6), (13, 2, 9), (14, 5, 8), (17, 12, 6), (14, 12, 7), (19, 10, 11), (16, 15, 8), (11, 15, 9), (19, 13, 14), (13, 18, 3), (10, 18, 4), (19, 17, 16), (18, 12, 15)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def icoSg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def icoSg' : List (ℕ × ℕ × ℕ) :=
  [(0, 0, 0), (3, 3, 0), (3, 3, 3), (0, 3, 0), (0, 3, 0), (3, 3, 4), (0, 4, 0), (0, 3, 0), (0, 4, 0), (0, 4, 0), (4, 3, 4), (4, 0, 4), (3, 3, 3), (4, 3, 4), (4, 0, 4), (0, 3, 3), (4, 0, 4), (4, 3, 4), (4, 3, 3), (4, 4, 4)]

/-- Corner directions (`a + b φ` per coordinate). -/
def dodDirs : List ZV :=
  [((1, 0), (1, 0), (1, 0)),
   ((1, 0), (1, 0), (-1, 0)),
   ((1, 0), (-1, 0), (1, 0)),
   ((1, 0), (-1, 0), (-1, 0)),
   ((-1, 0), (1, 0), (1, 0)),
   ((-1, 0), (1, 0), (-1, 0)),
   ((-1, 0), (-1, 0), (1, 0)),
   ((-1, 0), (-1, 0), (-1, 0)),
   ((0, 0), (-1, 1), (0, 1)),
   ((-1, 1), (0, 1), (0, 0)),
   ((0, 1), (0, 0), (-1, 1)),
   ((0, 0), (-1, 1), (0, -1)),
   ((-1, 1), (0, -1), (0, 0)),
   ((0, -1), (0, 0), (-1, 1)),
   ((0, 0), (1, -1), (0, 1)),
   ((1, -1), (0, 1), (0, 0)),
   ((0, 1), (0, 0), (1, -1)),
   ((0, 0), (1, -1), (0, -1)),
   ((1, -1), (0, -1), (0, 0)),
   ((0, -1), (0, 0), (1, -1)),
   ((0, 0), (0, 1), (1, 0)),
   ((0, 1), (1, 0), (0, 0)),
   ((1, 0), (0, 0), (0, 1)),
   ((0, 0), (0, 1), (-1, 0)),
   ((0, 1), (-1, 0), (0, 0)),
   ((-1, 0), (0, 0), (0, 1)),
   ((0, 0), (0, -1), (1, 0)),
   ((0, -1), (1, 0), (0, 0)),
   ((1, 0), (0, 0), (0, -1)),
   ((0, 0), (0, -1), (-1, 0)),
   ((0, -1), (-1, 0), (0, 0)),
   ((-1, 0), (0, 0), (0, -1))]

/-- The triangles (cones), corner labels. -/
def dodTri : List (ℕ × ℕ × ℕ) :=
  [(20, 0, 8), (20, 0, 9), (20, 4, 8), (20, 4, 15), (20, 9, 15), (21, 0, 9), (21, 0, 10), (21, 1, 9), (21, 1, 16), (21, 10, 16), (22, 0, 8), (22, 0, 10), (22, 2, 10), (22, 2, 14), (22, 8, 14), (23, 1, 9), (23, 1, 11), (23, 5, 11), (23, 5, 15), (23, 9, 15), (24, 2, 10), (24, 2, 12), (24, 3, 12), (24, 3, 16), (24, 10, 16), (25, 4, 8), (25, 4, 13), (25, 6, 13), (25, 6, 14), (25, 8, 14), (26, 2, 12), (26, 2, 14), (26, 6, 14), (26, 6, 18), (26, 12, 18), (27, 4, 13), (27, 4, 15), (27, 5, 15), (27, 5, 19), (27, 13, 19), (28, 1, 11), (28, 1, 16), (28, 3, 16), (28, 3, 17), (28, 11, 17), (29, 3, 12), (29, 3, 17), (29, 7, 17), (29, 7, 18), (29, 12, 18), (30, 6, 13), (30, 6, 18), (30, 7, 18), (30, 7, 19), (30, 13, 19), (31, 5, 11), (31, 5, 19), (31, 7, 17), (31, 7, 19), (31, 11, 17)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def dodPart : List (ℕ × ℕ × ℕ) :=
  [(10, 2, 1), (5, 4, 0), (25, 0, 3), (36, 4, 2), (19, 3, 1), (1, 7, 6), (11, 9, 5), (15, 5, 8), (41, 9, 7), (24, 8, 6), (0, 14, 11), (6, 12, 10), (20, 11, 13), (31, 14, 12), (29, 13, 10), (7, 19, 16), (40, 17, 15), (55, 16, 18), (37, 19, 17), (4, 18, 15), (12, 24, 21), (30, 22, 20), (45, 21, 23), (42, 24, 22), (9, 23, 20), (2, 29, 26), (35, 27, 25), (50, 26, 28), (32, 29, 27), (14, 28, 25), (21, 34, 31), (13, 32, 30), (28, 31, 33), (51, 34, 32), (49, 33, 30), (26, 39, 36), (3, 37, 35), (18, 36, 38), (56, 39, 37), (54, 38, 35), (16, 44, 41), (8, 42, 40), (23, 41, 43), (46, 44, 42), (59, 43, 40), (22, 49, 46), (43, 47, 45), (57, 46, 48), (52, 49, 47), (34, 48, 45), (27, 54, 51), (33, 52, 50), (48, 51, 53), (58, 54, 52), (39, 53, 50), (17, 59, 56), (38, 58, 55), (47, 59, 58), (53, 56, 57), (44, 57, 55)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def dodSg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def dodSg' : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 3, 0), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3), (4, 0, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 3)]

/-- Corner `i` of triangle `t` of a triangle table. -/
def triAt (tri : List (ℕ × ℕ × ℕ)) (t i : ℕ) : ℕ := g3 (tri.getD t (0, 0, 0)) i

/-- Direction `v` of a direction table. -/
def dirAt (dirs : List ZV) (v : ℕ) : ZV := dirs.getD v zv0

/-- The steps of the build with directions `dirs` and triangles `tri` (`N` cones from the centre `0`), corner `v` placed at
`λ_v` times its direction: two thirds of the edges. -/
noncomputable def stepsOf (dirs : List ZV) (tri : List (ℕ × ℕ × ℕ)) (N : ℕ) (lam : ℕ → ℝ) (t : Fin N) (i : Fin 3) :
    Fin 3 → ℝ :=
  (2 / 3 : ℝ) • (lam (g3 (tri.getD t (0, 0, 0)) i) • evV (dirs.getD (g3 (tri.getD t (0, 0, 0)) i) zv0))

/-- The partner cone across the wall opposite position `k`, from a partner table. -/
def partOf (part : List (ℕ × ℕ × ℕ)) (N : ℕ) (t : Fin N) (k : Fin 3) : Fin N :=
  ⟨g3 (part.getD t (0, 0, 0)) k % N, Nat.mod_lt _ (Nat.pos_of_ne_zero fun h => by subst h; exact t.elim0)⟩

/-- The permutation at the wall opposite position `k`, from a permutation table. -/
def sgOf (sg : List (ℕ × ℕ × ℕ)) (N : ℕ) (t : Fin N) (k : Fin 3) : Equiv.Perm (Fin 3) := perm6N (g3 (sg.getD t (0, 0, 0)) k)

/-- The icosahedron surface: 12 directions, the vertices `(0, ±1, ±φ)` (cyclic); 20 different triangles, each of three
vertices at mutual distance 2 (an edge of the icosahedron), so they are its 20 faces. -/
def icoSurfOk : Bool :=
  decide (icoDirs.length = 12) && decide (icoTri.length = 20) &&
  (List.range 20).all (fun t => (List.range 3).all fun i => (List.range 3).all fun j =>
    decide (triAt icoTri t i < 12) && (decide (i = j) || decide (zvD2 (dirAt icoDirs (triAt icoTri t i))
      (dirAt icoDirs (triAt icoTri t j)) = (4, 0)))) &&
  (List.range 20).all (fun t => (List.range 20).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (triAt icoTri t i = triAt icoTri t' j)))

/-- The pentakis dodecahedron surface: labels 0 to 19 the dodecahedron's vertices, 20 to 31 its face-centre directions; 60
different triangles `(c, a, b)` with `a, b` vertices at the edge distance `2/φ` lying on the face of `c` (largest value of
`c · v` over all vertices `v`). -/
def dodSurfOk : Bool :=
  decide (dodDirs.length = 32) && decide (dodTri.length = 60) &&
  (List.range 60).all (fun t =>
    decide (20 ≤ triAt dodTri t 0) && decide (triAt dodTri t 0 < 32) && decide (triAt dodTri t 1 < 20) &&
    decide (triAt dodTri t 2 < 20) &&
    decide (zvD2 (dirAt dodDirs (triAt dodTri t 1)) (dirAt dodDirs (triAt dodTri t 2)) = (8, -4)) &&
    decide (zvDot (dirAt dodDirs (triAt dodTri t 0)) (dirAt dodDirs (triAt dodTri t 1)) =
      zvDot (dirAt dodDirs (triAt dodTri t 0)) (dirAt dodDirs (triAt dodTri t 2))) &&
    (List.range 20).all fun v => zpNonneg (zpSub (zvDot (dirAt dodDirs (triAt dodTri t 0)) (dirAt dodDirs (triAt dodTri t 1)))
      (zvDot (dirAt dodDirs (triAt dodTri t 0)) (dirAt dodDirs v)))) &&
  (List.range 60).all (fun t => (List.range 60).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (triAt dodTri t i = triAt dodTri t' j)))

/-- The cone map from the centre `0` with steps `st`. -/
def cmap (st : Fin 3 → V) : Pt3 → V := coordMap 0 (st 0) (st 1) (st 2)

/-- Independent steps. -/
def Indep (st : Fin 3 → V) : Prop := ∀ x : Pt3, cmap st x = 0 → x = 0

/-- The solid of a member `(t, X)` of the build: member `X` of cone `t`. -/
def rSolid (s : Fin N → Fin 3 → V) (P : Fin N × Tile) : Set V := cmap (s P.1) '' solid P.2

/-- The section (small triangle) of a member. -/
def rSect (s : Fin N → Fin 3 → V) (P : Fin N × Tile) : Set V := cmap (s P.1) '' sect P.2

/-- The pentagon faces of a member. -/
def rPent (s : Fin N → Fin 3 → V) (P : Fin N × Tile) (k : Fin 3) : Set V := cmap (s P.1) '' pent P.2 k

/-- A bond: a pentagon face of one member and a pentagon face of the other overlap in positive area. -/
def rPentContact (s : Fin N → Fin 3 → V) (P Q : Fin N × Tile) : Prop :=
  ∃ k l, areaContact (rPent s P k) (rPent s Q l)

/-- Two cones separated by a linear form: nonnegative on the steps of `t`, positive on all but at most one of them
(`k`, the shared edge), nonpositive on the steps of `t'`. -/
def SepPair (s : Fin N → Fin 3 → V) (t t' : Fin N) : Prop :=
  ∃ f : V →ₗ[ℝ] ℝ, ∃ k : Fin 3, (∀ i, 0 ≤ f (s t i)) ∧ (∀ i, i ≠ k → 0 < f (s t i)) ∧ ∀ j, f (s t' j) ≤ 0

/-- **The cone-adjacency hypothesis** of a build (a closed fan). -/
structure ClosedFan (s : Fin N → Fin 3 → V) (partner : Fin N → Fin 3 → Fin N)
    (σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)) : Prop where
  ind : ∀ t, Indep (s t)
  opp : ∀ t k, σ t k 2 = k
  ne : ∀ t k, partner t k ≠ t
  inj : ∀ t, Function.Injective (partner t)
  wall : ∀ t k, ∃ α β γ : ℝ, 0 < γ ∧ s (partner t k) (σ' t k 0) = s t (σ t k 0) ∧
    s (partner t k) (σ' t k 1) = s t (σ t k 1) ∧
    s (partner t k) (σ' t k 2) = α • s t (σ t k 0) + β • s t (σ t k 1) - γ • s t (σ t k 2)
  sep : ∀ t t', t ≠ t' → (∀ k, partner t k ≠ t') → SepPair s t t'

/-- The members of skin `d` in one cone, listed by `(i, j) ∈ [0, d]²`: up triangles for `i + j ≤ d`, down triangles else. -/
def skinTile (d : ℕ) (p : ℕ × ℕ) : Tile :=
  if p.1 + p.2 ≤ d then Sum.inl ![(p.1 : ℤ), (p.2 : ℤ), (d : ℤ) - p.1 - p.2]
  else Sum.inr ![(d : ℤ) - p.2, (d : ℤ) - p.1, (p.1 : ℤ) + p.2 - d - 1]

/-- The members of skin `d` in one cone. -/
def skinFinset (d : ℕ) : Finset Tile := (Finset.range (d + 1) ×ˢ Finset.range (d + 1)).image (skinTile d)

/-- The members of skin `d` of a build with `N` cones. -/
def skinMembers {N : ℕ} (d : ℕ) : Finset (Fin N × Tile) := Finset.univ ×ˢ skinFinset d

/-- The bond graph of skin `d`: members, joined by pentagon contacts. -/
def bondGraph (s : Fin N → Fin 3 → V) (d : ℕ) : SimpleGraph (skinMembers (N := N) d) :=
  SimpleGraph.fromRel fun P Q => rPentContact s P.1 Q.1

def sgnZ (b : Bool) (x : ZP) : ZP := if b then zpNeg x else x

def cycV (v : ZV) : List ZV := [v, (v.2.1, v.2.2, v.1), (v.2.2, v.1, v.2.1)]

def bools : List Bool := [false, true]

/-- `(0, ±a, ±b)` and its cyclic permutations. -/
def cyc0 (a b : ZP) : List ZV :=
  bools.flatMap fun s1 => bools.flatMap fun s2 => cycV ((0, 0), sgnZ s1 a, sgnZ s2 b)

/-- `(±1, ±1, ±1)`. -/
def cube1 : List ZV :=
  bools.flatMap fun s1 => bools.flatMap fun s2 => bools.map fun s3 => (sgnZ s1 (1, 0), sgnZ s2 (1, 0), sgnZ s3 (1, 0))

/-- `(±a, ±b, ±c)` and its cyclic permutations. -/
def cyc3 (a b c : ZP) : List ZV :=
  bools.flatMap fun s1 => bools.flatMap fun s2 => bools.flatMap fun s3 => cycV (sgnZ s1 a, sgnZ s2 b, sgnZ s3 c)

/-- A convex polyhedron with exact vertices, outer face normals and squared edge length. -/
structure Poly where
  verts : List ZV
  normals : List ZV
  e2 : ZP
  faces : List (List ℕ)

namespace Poly

def nv (P : Poly) : ℕ := P.verts.length
def nf (P : Poly) : ℕ := P.normals.length
def vert (P : Poly) (v : ℕ) : ZV := P.verts.getD v ((0, 0), (0, 0), (0, 0))
def normal (P : Poly) (f : ℕ) : ZV := P.normals.getD f ((0, 0), (0, 0), (0, 0))
def face (P : Poly) (f : ℕ) : List ℕ := P.faces.getD f []

/-- Squared distance. -/
def d2 (u v : ZV) : ZP := zvDot (zvSub u v) (zvSub u v)

/-- Two vertices are adjacent when at the edge distance. -/
def adj (P : Poly) (v w : ℕ) : Bool := decide (v ≠ w) && decide (d2 (P.vert v) (P.vert w) = P.e2)

/-- The largest value of `n · v` over the vertices. -/
def maxDot (P : Poly) (f : ℕ) : ZP :=
  P.verts.foldl (fun m v => if zpPos (zpSub (zvDot (P.normal f) v) m) then zvDot (P.normal f) v else m)
    (zvDot (P.normal f) (P.vert 0))

/-- The face of normal `f`, computed. -/
def faceC (P : Poly) (f : ℕ) : List ℕ :=
  (List.range P.nv).filter fun v => decide (zvDot (P.normal f) (P.vert v) = P.maxDot f)

/-- The faces table is the computed faces, each face has at least three vertices, every vertex lies in exactly three
faces. -/
def facesOk (P : Poly) : Bool :=
  decide (P.faces.length = P.nf) &&
  (List.range P.nf).all (fun f => decide (P.face f = P.faceC f) && decide (3 ≤ (P.face f).length)) &&
  (List.range P.nv).all (fun v => decide (((List.range P.nf).filter fun f => decide (v ∈ P.face f)).length = 3))

/-- Neighbours in the graph of the polyhedron. -/
def nbrs (P : Poly) (v : ℕ) : List ℕ := (List.range P.nv).filter (P.adj v)

/-- The corners `(f, v)` of the faces, in order. -/
def corners (P : Poly) : List (ℕ × ℕ) := (List.range P.nf).flatMap fun f => (P.face f).map fun v => (f, v)

/-- The vertex of the chamfer at corner `(f, v)`. -/
def cidx (P : Poly) (f v : ℕ) : ℕ := P.nv + P.corners.idxOf (f, v)

/-- Neighbours in the chamfer: an old vertex has its three corners; a corner `(f, v)` has `v` and the corners `(f, w)` of
the same face with `w` adjacent to `v`. -/
def chNbrs (P : Poly) (a : ℕ) : List ℕ :=
  if a < P.nv then
    ((List.range P.nf).filter fun f => decide (a ∈ P.face f)).map fun f => P.cidx f a
  else
    (P.corners.getD (a - P.nv) (0, 0)).2 ::
      ((P.face (P.corners.getD (a - P.nv) (0, 0)).1).filter fun w => P.adj (P.corners.getD (a - P.nv) (0, 0)).2 w).map
        fun w => P.cidx (P.corners.getD (a - P.nv) (0, 0)).1 w

/-- The number of vertices of the chamfer. -/
def nch (P : Poly) : ℕ := P.nv + P.corners.length

end Poly

/-- A graph on `Fin M` from neighbour lists (symmetrised). -/
def listGraph (M : ℕ) (nb : ℕ → List ℕ) : SimpleGraph (Fin M) :=
  SimpleGraph.fromRel fun a b => (b : ℕ) ∈ nb a

def dodFaces : List (List ℕ) := [[0, 4, 8, 9, 15], [0, 1, 9, 10, 16], [0, 2, 8, 10, 14], [1, 5, 9, 11, 15], [2, 3, 10, 12, 16], [4, 6, 8, 13, 14], [2, 6, 12, 14, 18], [4, 5, 13, 15, 19], [1, 3, 11, 16, 17], [3, 7, 12, 17, 18], [6, 7, 13, 18, 19], [5, 7, 11, 17, 19]]

def tiFaces : List (List ℕ) := [[0, 12, 24, 36, 48], [1, 13, 25, 37, 49], [2, 14, 26, 38, 50], [3, 15, 27, 39, 51], [4, 16, 28, 40, 52], [5, 17, 29, 41, 53], [6, 18, 30, 42, 54], [7, 19, 31, 43, 55], [8, 20, 32, 44, 56], [9, 21, 33, 45, 57], [10, 22, 34, 46, 58], [11, 23, 35, 47, 59], [12, 13, 14, 36, 37, 38], [15, 20, 25, 39, 44, 49], [16, 18, 26, 40, 42, 50], [21, 28, 32, 45, 52, 56], [17, 19, 24, 41, 43, 48], [23, 27, 31, 47, 51, 55], [22, 29, 30, 46, 53, 54], [33, 34, 35, 57, 58, 59], [1, 7, 12, 24, 37, 43], [2, 8, 13, 25, 38, 44], [0, 6, 14, 26, 36, 42], [1, 7, 15, 27, 49, 55], [2, 8, 16, 28, 50, 56], [0, 6, 17, 29, 48, 54], [4, 10, 18, 30, 40, 46], [5, 11, 19, 31, 41, 47], [3, 9, 20, 32, 39, 45], [4, 10, 21, 33, 52, 58], [5, 11, 22, 34, 53, 59], [3, 9, 23, 35, 51, 57]]

/-- The dodecahedron: vertices `(±1, ±1, ±1)`, `(0, ±1/φ, ±φ)` and cyclic; faces by the normals `(0, ±φ, ±1)` and cyclic. -/
def dodPoly : Poly := ⟨cube1 ++ cyc0 (-1, 1) (0, 1), cyc0 (0, 1) (1, 0), (8, -4), dodFaces⟩

/-- The truncated icosahedron: vertices `(0, ±1, ±3φ)`, `(±1, ±(2+φ), ±2φ)`, `(±φ, ±2, ±(2φ+1))` and cyclic; pentagon normals
`(0, ±1, ±φ)`, hexagon normals `(±1, ±1, ±1)` and `(0, ±φ, ±1/φ)`, cyclic. -/
def tiPoly : Poly :=
  ⟨cyc0 (1, 0) (0, 3) ++ cyc3 (1, 0) (2, 1) (0, 2) ++ cyc3 (0, 1) (2, 0) (1, 2),
    cyc0 (1, 0) (0, 1) ++ cube1 ++ cyc0 (0, 1) (-1, 1), (4, 0), tiFaces⟩

/-- GP(1,0) = C20, the graph of the dodecahedron. -/
def gpC20 : SimpleGraph (Fin 20) := listGraph 20 dodPoly.nbrs

/-- GP(2,0) = C80, the chamfered dodecahedron. -/
def gpC80 : SimpleGraph (Fin 80) := listGraph 80 dodPoly.chNbrs

/-- GP(1,1) = C60, the graph of the truncated icosahedron. -/
def gpC60 : SimpleGraph (Fin 60) := listGraph 60 tiPoly.nbrs

/-- GP(2,2) = C240, the chamfered truncated icosahedron. -/
def gpC240 : SimpleGraph (Fin 240) := listGraph 240 tiPoly.chNbrs

/-- A plane graph: vertices `0, …, n - 1`, neighbour lists, faces as vertex lists. -/
structure PG where
  n : ℕ
  nb : List (List ℕ)
  faces : List (List ℕ)

namespace PG

def nbrs (G : PG) (v : ℕ) : List ℕ := G.nb.getD v []
def face (G : PG) (f : ℕ) : List ℕ := G.faces.getD f []
def nf (G : PG) : ℕ := G.faces.length

/-- The edges `(a, b)`, `a < b`, of face `f`. -/
def fedges (G : PG) (f : ℕ) : List (ℕ × ℕ) :=
  (G.face f).flatMap fun a => ((G.face f).filter fun b => decide (a < b) && decide (b ∈ G.nbrs a)).map fun b => (a, b)

/-- Corners before face `f`. -/
def foff (G : PG) (f : ℕ) : ℕ := ((List.range f).map fun g => (G.face g).length).sum

/-- Face edges before face `f`. -/
def eoff (G : PG) (f : ℕ) : ℕ := ((List.range f).map fun g => (G.fedges g).length).sum

/-- The chamfer vertex of corner `(f, v)`. -/
def chC (G : PG) (f v : ℕ) : ℕ := G.n + G.foff f + (G.face f).idxOf v

/-- The chamfer (GC(2,0)). -/
def chamfer (G : PG) : PG where
  n := G.n + (G.faces.map List.length).sum
  nb := (List.range G.n).map (fun v => ((List.range G.nf).filter fun f => decide (v ∈ G.face f)).map fun f => G.chC f v) ++
    (List.range G.nf).flatMap fun f => (G.face f).map fun v =>
      v :: ((G.face f).filter fun w => decide (w ∈ G.nbrs v)).map fun w => G.chC f w
  faces := (List.range G.nf).map (fun f => (G.face f).map fun v => G.chC f v) ++
    (List.range G.n).flatMap fun u => ((G.nbrs u).filter fun v => decide (u < v)).map fun v =>
      [u, v] ++ ((List.range G.nf).filter fun f => decide (u ∈ G.face f) && decide (v ∈ G.face f)).flatMap
        fun f => [G.chC f u, G.chC f v]

/-- The leapfrog vertex of face `f` and its edge `e`. -/
def lfD (G : PG) (f : ℕ) (e : ℕ × ℕ) : ℕ := G.eoff f + (G.fedges f).idxOf e

/-- The leapfrog (GC(1,1)). -/
def leapfrog (G : PG) : PG where
  n := ((List.range G.nf).map fun f => (G.fedges f).length).sum
  nb := (List.range G.nf).flatMap fun f => (G.fedges f).map fun e =>
    (((G.fedges f).filter fun e' => decide (e' ≠ e) &&
        decide (e'.1 = e.1 ∨ e'.1 = e.2 ∨ e'.2 = e.1 ∨ e'.2 = e.2)).map fun e' => G.lfD f e') ++
      (((List.range G.nf).filter fun g => decide (g ≠ f) && decide (e.1 ∈ G.face g) && decide (e.2 ∈ G.face g)).map
        fun g => G.lfD g e)
  faces := (List.range G.nf).map (fun f => (G.fedges f).map (G.lfD f)) ++
    (List.range G.n).map fun v => (List.range G.nf).flatMap fun f =>
      ((G.fedges f).filter fun e => decide (e.1 = v ∨ e.2 = v)).map (G.lfD f)

end PG

/-- The dodecahedron as a plane graph (GP(1,0)). -/
def dodPG : PG := ⟨20, (List.range 20).map dodPoly.nbrs, dodFaces⟩

/-- The truncated icosahedron as a plane graph (GP(1,1)). -/
def tiPG : PG := ⟨60, (List.range 60).map tiPoly.nbrs, tiFaces⟩

/-- GP(3,0) = C180: the leapfrog of C60. -/
def gpC180 : SimpleGraph (Fin 180) := listGraph 180 (PG.leapfrog tiPG).nbrs

/-- GP(4,0) = C320: the chamfer of C80, the chamfer of C20. -/
def gpC320 : SimpleGraph (Fin 320) := listGraph 320 (PG.chamfer (PG.chamfer dodPG)).nbrs

/-- GP(3,3) = C540: the leapfrog of C180. -/
def gpC540 : SimpleGraph (Fin 540) := listGraph 540 (PG.leapfrog (PG.leapfrog tiPG)).nbrs

/-- GP(4,4) = C960: the chamfer of C240, the chamfer of C60. -/
def gpC960 : SimpleGraph (Fin 960) := listGraph 960 (PG.chamfer (PG.chamfer tiPG)).nbrs

/-- The steps of the cone over the face of the octahedron with signs `ε` (`true`: negative). -/
noncomputable def octStep (ε : Fin 3 → Bool) (i : Fin 3) : Fin 3 → ℝ := Pi.single i (if ε i then -2 else 2)

/-- The truncated octahedron. -/
def truncOct : Set (Fin 3 → ℝ) := {x | (∀ i, |x i| ≤ 2) ∧ |x 0| + |x 1| + |x 2| ≤ 3}

/-- Corner directions (`a + b φ` per coordinate). -/
def octDirs : List ZV :=
  [((1, 0), (0, 0), (0, 0)),
   ((-1, 0), (0, 0), (0, 0)),
   ((0, 0), (1, 0), (0, 0)),
   ((0, 0), (-1, 0), (0, 0)),
   ((0, 0), (0, 0), (1, 0)),
   ((0, 0), (0, 0), (-1, 0))]

/-- The triangles (cones), corner labels. -/
def octTri : List (ℕ × ℕ × ℕ) :=
  [(0, 2, 4), (0, 2, 5), (0, 3, 4), (0, 3, 5), (1, 2, 4), (1, 2, 5), (1, 3, 4), (1, 3, 5)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def octPart : List (ℕ × ℕ × ℕ) :=
  [(4, 2, 1), (5, 3, 0), (6, 0, 3), (7, 1, 2), (0, 6, 5), (1, 7, 4), (2, 4, 7), (3, 5, 6)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def octSg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def octSg' : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- Corner directions (`a + b φ` per coordinate). -/
def cubDirs : List ZV :=
  [((1, 0), (1, 0), (1, 0)),
   ((1, 0), (1, 0), (-1, 0)),
   ((1, 0), (-1, 0), (1, 0)),
   ((1, 0), (-1, 0), (-1, 0)),
   ((-1, 0), (1, 0), (1, 0)),
   ((-1, 0), (1, 0), (-1, 0)),
   ((-1, 0), (-1, 0), (1, 0)),
   ((-1, 0), (-1, 0), (-1, 0)),
   ((1, 0), (0, 0), (0, 0)),
   ((-1, 0), (0, 0), (0, 0)),
   ((0, 0), (1, 0), (0, 0)),
   ((0, 0), (-1, 0), (0, 0)),
   ((0, 0), (0, 0), (1, 0)),
   ((0, 0), (0, 0), (-1, 0))]

/-- The triangles (cones), corner labels. -/
def cubTri : List (ℕ × ℕ × ℕ) :=
  [(8, 0, 1), (8, 0, 2), (8, 1, 3), (8, 2, 3), (9, 4, 5), (9, 4, 6), (9, 5, 7), (9, 6, 7), (10, 0, 1), (10, 0, 4), (10, 1, 5), (10, 4, 5), (11, 2, 3), (11, 2, 6), (11, 3, 7), (11, 6, 7), (12, 0, 2), (12, 0, 4), (12, 2, 6), (12, 4, 6), (13, 1, 3), (13, 1, 5), (13, 3, 7), (13, 5, 7)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def cubPart : List (ℕ × ℕ × ℕ) :=
  [(8, 2, 1), (16, 3, 0), (20, 3, 0), (12, 2, 1), (11, 6, 5), (19, 7, 4), (23, 7, 4), (15, 6, 5), (0, 10, 9), (17, 11, 8), (21, 11, 8), (4, 10, 9), (3, 14, 13), (18, 15, 12), (22, 15, 12), (7, 14, 13), (1, 18, 17), (9, 19, 16), (13, 19, 16), (5, 18, 17), (2, 22, 21), (10, 23, 20), (14, 23, 20), (6, 22, 21)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def cubSg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def cubSg' : List (ℕ × ℕ × ℕ) :=
  [(4, 0, 0), (4, 0, 0), (4, 3, 3), (4, 3, 3), (4, 0, 0), (4, 0, 0), (4, 3, 3), (4, 3, 3), (4, 0, 0), (4, 0, 0), (4, 3, 3), (4, 3, 3), (4, 0, 0), (4, 0, 0), (4, 3, 3), (4, 3, 3), (4, 0, 0), (4, 0, 0), (4, 3, 3), (4, 3, 3), (4, 0, 0), (4, 0, 0), (4, 3, 3), (4, 3, 3)]

/-- The octahedron surface: 6 directions `±e_i`; 8 different triangles of mutually adjacent corners (distance `√2`). -/
def octSurfOk : Bool :=
  decide (octDirs.length = 6) && decide (octTri.length = 8) &&
  (List.range 8).all (fun t => (List.range 3).all fun i => (List.range 3).all fun j =>
    decide (triAt octTri t i < 6) && (decide (i = j) || decide (zvD2 (dirAt octDirs (triAt octTri t i))
      (dirAt octDirs (triAt octTri t j)) = (2, 0)))) &&
  (List.range 8).all (fun t => (List.range 8).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (triAt octTri t i = triAt octTri t' j)))

/-- The tetrakis hexahedron surface: labels 0 to 7 the cube's vertices `(±1, ±1, ±1)`, 8 to 13 its face centres; 24 different
triangles `(c, a, b)` with `a, b` adjacent cube vertices on the face of `c`. -/
def cubSurfOk : Bool :=
  decide (cubDirs.length = 14) && decide (cubTri.length = 24) &&
  (List.range 24).all (fun t =>
    decide (8 ≤ triAt cubTri t 0) && decide (triAt cubTri t 0 < 14) && decide (triAt cubTri t 1 < 8) &&
    decide (triAt cubTri t 2 < 8) &&
    decide (zvD2 (dirAt cubDirs (triAt cubTri t 1)) (dirAt cubDirs (triAt cubTri t 2)) = (4, 0)) &&
    decide (zvDot (dirAt cubDirs (triAt cubTri t 0)) (dirAt cubDirs (triAt cubTri t 1)) =
      zvDot (dirAt cubDirs (triAt cubTri t 0)) (dirAt cubDirs (triAt cubTri t 2))) &&
    (List.range 8).all fun v => zpNonneg (zpSub (zvDot (dirAt cubDirs (triAt cubTri t 0)) (dirAt cubDirs (triAt cubTri t 1)))
      (zvDot (dirAt cubDirs (triAt cubTri t 0)) (dirAt cubDirs v)))) &&
  (List.range 24).all (fun t => (List.range 24).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (triAt cubTri t i = triAt cubTri t' j)))

/-- The cube `(±1, ±1, ±1)`, edges at distance 2. -/
def cubePoly : Poly := ⟨cube1, [], (4, 0), []⟩

/-- The truncated octahedron, vertices the permutations of `(0, ±1, ±2)`, edges at distance `√2`. -/
def truncOctPoly : Poly := ⟨cyc0 (1, 0) (2, 0) ++ cyc0 (2, 0) (1, 0), [], (2, 0), []⟩

/-- The graph of the cube, Q3. -/
def gpQ3 : SimpleGraph (Fin 8) := listGraph 8 cubePoly.nbrs

/-- The graph of the truncated octahedron (the permutohedron of order 4). -/
def gpTruncOct : SimpleGraph (Fin 24) := listGraph 24 truncOctPoly.nbrs

def zc (n : ℤ) : ZP := (n, 0)

def lin3 (a b c : ℤ) (A B C : ZV) : ZV := zvAdd (zvAdd (zvSmul (zc a) A) (zvSmul (zc b) B)) (zvSmul (zc c) C)

/-- Face `f` of the icosahedron, oriented outward. -/
def icoFace (f : ℕ) : ZV × ZV × ZV :=
  if zpPos (zvDet (dirAt icoDirs (triAt icoTri f 0)) (dirAt icoDirs (triAt icoTri f 1)) (dirAt icoDirs (triAt icoTri f 2)))
  then (dirAt icoDirs (triAt icoTri f 0), dirAt icoDirs (triAt icoTri f 1), dirAt icoDirs (triAt icoTri f 2))
  else (dirAt icoDirs (triAt icoTri f 0), dirAt icoDirs (triAt icoTri f 2), dirAt icoDirs (triAt icoTri f 1))

/-- The third corner of the face through `a` and `c` that does not contain `b`. -/
def icoOther (a c b : ZV) : ZV :=
  ((List.range 20).filterMap fun f =>
    if a ∈ [(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2] ∧ c ∈ [(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2] ∧
        b ∉ [(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2] then
      ([(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2].filter fun x => decide (x ≠ a) && decide (x ≠ c)).head?
    else none).headD zv0

/-- The point of lattice point `a + b τ` of face `F` (scaled by `T`), unfolding across one edge if needed. -/
def netPt (h k : ℤ) (F : ZV × ZV × ZV) (a b : ℤ) : Option ZV :=
  if 0 ≤ a * (h + k) + b * k ∧ 0 ≤ b * h - a * k ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k) then
    some (lin3 (h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k)) (a * (h + k) + b * k) (b * h - a * k)
      F.1 F.2.1 F.2.2)
  else if a * (h + k) + b * k < 0 ∧ 0 ≤ (b * h - a * k) + (a * (h + k) + b * k) ∧
      0 ≤ h * h + h * k + k * k - (b * h - a * k) then
    some (lin3 (h * h + h * k + k * k - (b * h - a * k)) ((b * h - a * k) + (a * (h + k) + b * k))
      (-(a * (h + k) + b * k)) F.1 F.2.2 (icoOther F.1 F.2.2 F.2.1))
  else if b * h - a * k < 0 ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) ∧
      0 ≤ (a * (h + k) + b * k) + (b * h - a * k) then
    some (lin3 (h * h + h * k + k * k - (a * (h + k) + b * k)) ((a * (h + k) + b * k) + (b * h - a * k))
      (-(b * h - a * k)) F.1 F.2.1 (icoOther F.1 F.2.1 F.2.2))
  else if h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k) < 0 ∧
      0 ≤ h * h + h * k + k * k - (b * h - a * k) ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) then
    some (lin3 (h * h + h * k + k * k - (b * h - a * k)) (h * h + h * k + k * k - (a * (h + k) + b * k))
      (-(h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k))) F.2.1 F.2.2 (icoOther F.2.1 F.2.2 F.1))
  else none

/-- Is the point with three times the lattice coordinates `(x, y)` in the face (closed)? -/
def inFace3 (h k x y : ℤ) : Bool :=
  decide (0 ≤ x * (h + k) + y * k) && decide (0 ≤ y * h - x * k) &&
    decide ((x * (h + k) + y * k) + (y * h - x * k) ≤ 3 * (h * h + h * k + k * k))

/-- The lattice range around a face. -/
def netRange (h k : ℤ) : List ℤ := (List.range (2 * (h + k).toNat + 5)).map fun i => (i : ℤ) - ((h + k).toNat + 2)

/-- The lattice unit triangles of face `f` whose centre lies in the face, as point lists. -/
def faceTris (h k : ℤ) (f : ℕ) : List (List ZV) :=
  (netRange h k).flatMap fun a => (netRange h k).flatMap fun b =>
    (if inFace3 h k (3 * a + 1) (3 * b + 1) then
      ([netPt h k (icoFace f) a b, netPt h k (icoFace f) (a + 1) b, netPt h k (icoFace f) a (b + 1)].mapM id).toList
     else []) ++
    (if inFace3 h k (3 * a + 2) (3 * b + 2) then
      ([netPt h k (icoFace f) (a + 1) b, netPt h k (icoFace f) a (b + 1),
        netPt h k (icoFace f) (a + 1) (b + 1)].mapM id).toList
     else [])

/-- Same triangle (same points). -/
def sameTri (x y : List ZV) : Bool := x.all (· ∈ y) && y.all (· ∈ x)

/-- The geodesic triangles of class `(h, k)`, duplicates removed. -/
def netTris (h k : ℤ) : List (List ZV) :=
  ((List.range 20).flatMap (faceTris h k)).foldl (fun acc t => if acc.any (sameTri t) then acc else acc ++ [t]) []

/-- The dual graph of a list of triangles: neighbours share exactly two points. -/
def nbrsOf (L : List (List ZV)) : List (List ℕ) :=
  (List.range L.length).map fun i => (List.range L.length).filter fun j =>
    decide (i ≠ j) && decide (((L.getD i []).filter (· ∈ L.getD j [])).length = 2)

/-- **GP(h, k)**: the dual graph of the class-`(h, k)` geodesic triangulation of the icosahedron, on `n` vertices. -/
def gpNet (h k : ℤ) (n : ℕ) : SimpleGraph (Fin n) := listGraph n fun a => (nbrsOf (netTris h k)).getD a []

/-- **Theorem 8, the whole build.** For a closed fan (the cone-adjacency hypothesis), two different members of skin `d`
have a bond exactly when their small triangles share a side: the bond network is the dual graph of the surface cut into
`(d + 1)²` small triangles per face. -/
theorem global_network {N : ℕ} {s : Fin N → Fin 3 → V} {partner : Fin N → Fin 3 → Fin N}
    {σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)} (hF : ClosedFan s partner σ σ') (d : ℕ) {P Q : Fin N × Tile}
    (hP : inSkin d P.2) (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact s P Q ↔ lineContact (rSect s P) (rSect s Q) := by
  exact DictoHeptahedraProof.global_network ⟨hF.ind, hF.opp, hF.ne, hF.inj, hF.wall, hF.sep⟩ d hP hQ hPQ

/-- **The icosahedron build is a closed fan**, proved from exact coordinates, for any positive placement `λ` of the corners
along their directions. -/
theorem ico_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf icoDirs icoTri 20 lam) (partOf icoPart 20) (sgOf icoSg 20) (sgOf icoSg' 20) := by
  have h := DictoHeptahedraProof.ico_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- The triangles of the icosahedron build are the faces of the icosahedron (see the definition). -/
theorem ico_surface : icoSurfOk = true := by
  exact DictoHeptahedraProof.ico_surface

/-- **Icosahedron build, skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision.** -/
theorem ico_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 20 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf icoDirs icoTri 20 lam) P Q ↔ lineContact (rSect (stepsOf icoDirs icoTri 20 lam) P) (rSect (stepsOf icoDirs icoTri 20 lam) Q) := by
  exact DictoHeptahedraProof.ico_network lam hlam d hP hQ hPQ

/-- Skin `d` of the icosahedron build has `20 (d + 1)²` members. -/
theorem ico_pieces (d : ℕ) : (skinMembers (N := 20) d).card = 20 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.ico_pieces d

open Classical in
/-- Icosahedron build: every member has three bonds; `30 (d + 1)²` bonds. -/
theorem ico_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (∀ P, (bondGraph (stepsOf icoDirs icoTri 20 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf icoDirs icoTri 20 lam) d).edgeFinset.card = 30 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.ico_bonds lam hlam d

/-- **The dodecahedron build is a closed fan**, proved from exact coordinates, for any positive placement `λ` of the corners
along their directions. -/
theorem dod_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf dodDirs dodTri 60 lam) (partOf dodPart 60) (sgOf dodSg 60) (sgOf dodSg' 60) := by
  have h := DictoHeptahedraProof.dod_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- The triangles of the dodecahedron build are the faces of the pentakis dodecahedron (see the definition). -/
theorem dod_surface : dodSurfOk = true := by
  exact DictoHeptahedraProof.dod_surface

/-- **Dodecahedron build, skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision.** -/
theorem dod_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 60 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf dodDirs dodTri 60 lam) P Q ↔ lineContact (rSect (stepsOf dodDirs dodTri 60 lam) P) (rSect (stepsOf dodDirs dodTri 60 lam) Q) := by
  exact DictoHeptahedraProof.dod_network lam hlam d hP hQ hPQ

/-- Skin `d` of the dodecahedron build has `60 (d + 1)²` members. -/
theorem dod_pieces (d : ℕ) : (skinMembers (N := 60) d).card = 60 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.dod_pieces d

open Classical in
/-- Dodecahedron build: every member has three bonds; `90 (d + 1)²` bonds. -/
theorem dod_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (∀ P, (bondGraph (stepsOf dodDirs dodTri 60 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf dodDirs dodTri 60 lam) d).edgeFinset.card = 90 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.dod_bonds lam hlam d

/-- **The octahedron body is the truncated octahedron**: the union of the 8 half cubes. -/
theorem octBody : (⋃ ε : Fin 3 → Bool, cmap (octStep ε) '' piece 0) = truncOct := by
  exact DictoHeptahedraProof.octBody

/-- Two different half cubes of the body meet only on a coordinate plane. -/
theorem octBody_disjoint {ε ε' : Fin 3 → Bool} (h : ε ≠ ε') {x : Fin 3 → ℝ}
    (hx : x ∈ cmap (octStep ε) '' piece 0) (hx' : x ∈ cmap (octStep ε') '' piece 0) : ∃ i, x i = 0 := by
  exact DictoHeptahedraProof.octBody_disjoint h hx hx'

/-- **The octahedron build is a closed fan**, from exact coordinates. -/
theorem oct_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf octDirs octTri 8 lam) (partOf octPart 8) (sgOf octSg 8) (sgOf octSg' 8) := by
  have h := DictoHeptahedraProof.oct_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- The triangles of the octahedron build are the faces of the octahedron. -/
theorem oct_surface : octSurfOk = true := by
  exact DictoHeptahedraProof.oct_surface

/-- Octahedron build, skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem oct_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 8 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf octDirs octTri 8 lam) P Q ↔ lineContact (rSect (stepsOf octDirs octTri 8 lam) P) (rSect (stepsOf octDirs octTri 8 lam) Q) := by
  exact DictoHeptahedraProof.oct_network lam hlam d hP hQ hPQ

open Classical in
/-- Octahedron build: `8 (d + 1)²` members, three bonds each, `12 (d + 1)²` bonds. -/
theorem oct_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 8) d).card = 8 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf octDirs octTri 8 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf octDirs octTri 8 lam) d).edgeFinset.card = 12 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.oct_bonds lam hlam d

/-- **The cube build is a closed fan**, from exact coordinates. -/
theorem cub_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf cubDirs cubTri 24 lam) (partOf cubPart 24) (sgOf cubSg 24) (sgOf cubSg' 24) := by
  have h := DictoHeptahedraProof.cub_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- The triangles of the cube build are the faces of the tetrakis hexahedron. -/
theorem cub_surface : cubSurfOk = true := by
  exact DictoHeptahedraProof.cub_surface

/-- Cube build, skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem cub_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 24 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf cubDirs cubTri 24 lam) P Q ↔ lineContact (rSect (stepsOf cubDirs cubTri 24 lam) P) (rSect (stepsOf cubDirs cubTri 24 lam) Q) := by
  exact DictoHeptahedraProof.cub_network lam hlam d hP hQ hPQ

open Classical in
/-- Cube build: `24 (d + 1)²` members, three bonds each, `36 (d + 1)²` bonds. -/
theorem cub_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 24) d).card = 24 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf cubDirs cubTri 24 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf cubDirs cubTri 24 lam) d).edgeFinset.card = 36 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.cub_bonds lam hlam d

/-- **Swap 1: the octahedron build's body has the bond network of the cube.** -/
theorem oct_skin0_Q3 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf octDirs octTri 8 lam) 0 ≃g gpQ3) := by
  exact DictoHeptahedraProof.oct_skin0_Q3 lam hlam

/-- **Swap 2: the cube build's body has the bond network of the truncated octahedron** (the octahedron build's body). -/
theorem cub_skin0_truncOct (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf cubDirs cubTri 24 lam) 0 ≃g gpTruncOct) := by
  exact DictoHeptahedraProof.cub_skin0_truncOct lam hlam

/-- **Icosahedron build, skin 0: C20 = GP(1,0).** -/
theorem ico_skin0_C20 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf icoDirs icoTri 20 lam) 0 ≃g gpC20) := by
  exact DictoHeptahedraProof.ico_skin0_C20 lam hlam

/-- **Icosahedron build, skin 1: C80 = GP(2,0).** -/
theorem ico_skin1_C80 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf icoDirs icoTri 20 lam) 1 ≃g gpC80) := by
  exact DictoHeptahedraProof.ico_skin1_C80 lam hlam

/-- **Dodecahedron build, skin 0: C60 = GP(1,1).** -/
theorem dod_skin0_C60 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf dodDirs dodTri 60 lam) 0 ≃g gpC60) := by
  exact DictoHeptahedraProof.dod_skin0_C60 lam hlam

/-- **Dodecahedron build, skin 1: C240 = GP(2,2).** -/
theorem dod_skin1_C240 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf dodDirs dodTri 60 lam) 1 ≃g gpC240) := by
  exact DictoHeptahedraProof.dod_skin1_C240 lam hlam

/-- **Icosahedron build, skin 2: C180 = GP(3,0).** -/
theorem ico_skin2_C180 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf icoDirs icoTri 20 lam) 2 ≃g gpC180) := by
  exact DictoHeptahedraProof.ico_skin2_C180 lam hlam

/-- **Icosahedron build, skin 3: C320 = GP(4,0).** -/
theorem ico_skin3_C320 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf icoDirs icoTri 20 lam) 3 ≃g gpC320) := by
  exact DictoHeptahedraProof.ico_skin3_C320 lam hlam

/-- **Dodecahedron build, skin 2: C540 = GP(3,3).** -/
theorem dod_skin2_C540 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf dodDirs dodTri 60 lam) 2 ≃g gpC540) := by
  exact DictoHeptahedraProof.dod_skin2_C540 lam hlam

/-- **Dodecahedron build, skin 3: C960 = GP(4,4).** -/
theorem dod_skin3_C960 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf dodDirs dodTri 60 lam) 3 ≃g gpC960) := by
  exact DictoHeptahedraProof.dod_skin3_C960 lam hlam

/-! ## Proposition 10: the star law

The corner cut at `v` (a third of the way along the edges from `v`) is the one-third homothety, centre `v`, of the
tetrahedron; it has `1/27` of the volume, and the heptahedron keeps `8/9`. At an atom of the close-packed
(tetrahedral-octahedral) honeycomb the 48 corners cut there (24 from tetrahedra, 24 from octahedra) form one solid star:
they cover a neighbourhood of the atom, their open cones are disjoint, and each inner wall belongs to exactly two corners. -/

section Stars

open MeasureTheory

/-- The tetrahedron with corners `v, P₁, P₂, P₃`. -/
def tetra (v P₁ P₂ P₃ : V) : Set V :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 ∧ x = v + a • (P₁ - v) + b • (P₂ - v) + c • (P₃ - v)}

/-- The corner of that tetrahedron cut at `v`, a third of the way along the edges from `v`. -/
def cornerAt (v P₁ P₂ P₃ : V) : Set V :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 / 3 ∧ x = v + a • (P₁ - v) + b • (P₂ - v) + c • (P₃ - v)}

/-- The homothety of centre `v` and ratio `1/3`. -/
noncomputable def third (v x : V) : V := v + (1 / 3 : ℝ) • (x - v)

/-- **Proposition 10.** The cut corner is the one-third homothety, centre the corner, of the tetrahedron. -/
theorem cornerAt_eq_third (v P₁ P₂ P₃ : V) : cornerAt v P₁ P₂ P₃ = third v '' tetra v P₁ P₂ P₃ := by
  exact DictoHeptahedraProof.cornerAt_eq_third v P₁ P₂ P₃

/-- **Proposition 10.** A tetrahedron is its heptahedron (kept corner `O`) and the corners cut at `X₁, X₂, X₃`. -/
theorem tetra_eq_cut_union (O X₁ X₂ X₃ : V) :
    tetra O X₁ X₂ X₃ = cutTet O X₁ X₂ X₃ ∪ cornerAt X₁ O X₂ X₃ ∪ cornerAt X₂ O X₁ X₃ ∪ cornerAt X₃ O X₁ X₂ := by
  exact DictoHeptahedraProof.tetra_eq_cut_union O X₁ X₂ X₃

/-- **Proposition 10.** The cut corner has `1/27` of the volume of its tetrahedron (any Haar measure in dimension 3). -/
theorem volume_cornerAt {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [MeasurableSpace E] [BorelSpace E]
    [FiniteDimensional ℝ E] (μ : Measure E) [μ.IsAddHaarMeasure] (h3 : Module.finrank ℝ E = 3) (v P₁ P₂ P₃ : E) :
    27 * μ (cornerAt v P₁ P₂ P₃) = μ (tetra v P₁ P₂ P₃) := by
  exact DictoHeptahedraProof.volume_cornerAt μ h3 v P₁ P₂ P₃

/-- **Proposition 10 (the 1/9 law).** The heptahedron has exactly `8/9` of the volume of its tetrahedron (any tetrahedron of
`ℝ³`, Lebesgue measure). -/
theorem volume_cutTet (O X₁ X₂ X₃ : Fin 3 → ℝ) :
    9 * volume (cutTet O X₁ X₂ X₃) = 8 * volume (tetra O X₁ X₂ X₃) := by
  exact DictoHeptahedraProof.volume_cutTet O X₁ X₂ X₃

/-- Signs: `true ↦ 1`, `false ↦ -1`. -/
def sgz (b : Bool) : ℤ := if b then 1 else -1

/-- A corner of the close-packed vertex star: coordinate `m`, signs `s`, kind `o` (`true`: from an octahedron). -/
abbrev SIdx := Fin 3 × (Fin 3 → Bool) × Bool

/-- The cell centre of the corner's tetrahedron: octahedron centre `(±6, 0, 0)`, … or tetrahedron centre `(±3, ±3, ±3)`
(the atom at `0`, its 12 neighbours at `(±6, ±6, 0)`, …). -/
def ZcZ (i : SIdx) : Fin 3 → ℤ := fun t =>
  if i.2.2 then (if t = i.1 then 6 * sgz (i.2.1 t) else 0) else 3 * sgz (i.2.1 t)
/-- The first neighbouring atom of the corner's tetrahedron, `6 s_m e_m + 6 s_(m+1) e_(m+1)`. -/
def BcZ (i : SIdx) : Fin 3 → ℤ := fun t =>
  if t = i.1 then 6 * sgz (i.2.1 t) else if t = i.1 + 1 then 6 * sgz (i.2.1 t) else 0
/-- The second neighbouring atom, `6 s_m e_m + 6 s_(m+2) e_(m+2)`. -/
def CcZ (i : SIdx) : Fin 3 → ℤ := fun t =>
  if t = i.1 then 6 * sgz (i.2.1 t) else if t = i.1 + 2 then 6 * sgz (i.2.1 t) else 0

/-- Real points. -/
def toR (p : Fin 3 → ℤ) : Fin 3 → ℝ := fun t => (p t : ℝ)

/-- The corner at the atom `0` of the tetrahedron (atom, cell centre, two neighbouring atoms). -/
def starCorner (i : SIdx) : Set (Fin 3 → ℝ) := cornerAt 0 (toR (ZcZ i)) (toR (BcZ i)) (toR (CcZ i))

/-- The open cone from the atom over the corner. -/
def starCone (i : SIdx) : Set (Fin 3 → ℝ) :=
  {x | ∃ a b c : ℝ, 0 < a ∧ 0 < b ∧ 0 < c ∧ x = a • toR (ZcZ i) + b • toR (BcZ i) + c • toR (CcZ i)}

/-- The three outer points of a corner's tetrahedron. -/
def starPt (i : SIdx) : Fin 3 → Fin 3 → ℤ := ![ZcZ i, BcZ i, CcZ i]

/-- **Proposition 10, close-packed star.** The 48 corners at an atom cover a neighbourhood of it. -/
theorem fcc_star_cover (x : Fin 3 → ℝ) (hx : |x 0| + |x 1| + |x 2| ≤ 2) : ∃ i : SIdx, x ∈ starCorner i := by
  exact DictoHeptahedraProof.fcc_star_cover x hx

/-- **Proposition 10, close-packed star.** The open cones of the 48 corners are disjoint. -/
theorem fcc_star_disjoint (i j : SIdx) (x : Fin 3 → ℝ) (hi : x ∈ starCone i) (hj : x ∈ starCone j) : i = j := by
  exact DictoHeptahedraProof.fcc_star_disjoint i j x hi hj

/-- **Proposition 10, close-packed star.** Each inner wall (through the atom and two outer points of a corner) belongs to
exactly two corners. -/
theorem fcc_star_walls : ∀ i : SIdx, ∀ w : Fin 3,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt i (w + 1) ∧
      starPt j q = starPt i (w + 2))).card = 2 := by
  exact DictoHeptahedraProof.fcc_star_walls

/-- **Proposition 10, close-packed star.** There are 48 corners. -/
theorem fcc_star_card : Fintype.card SIdx = 48 := by
  exact DictoHeptahedraProof.fcc_star_card

end Stars

end DictoHeptahedra
