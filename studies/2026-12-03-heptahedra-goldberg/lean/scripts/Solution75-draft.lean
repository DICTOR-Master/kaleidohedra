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

/-- Corner directions (`a + b φ` per coordinate). -/
def c11Dirs : List ZV :=
  [((3, 0), (0, 3), (0, 0)),
   ((0, 0), (3, 0), (0, 3)),
   ((1, 1), (1, 1), (1, 1)),
   ((0, 3), (0, 0), (3, 0)),
   ((-3, 0), (0, 3), (0, 0)),
   ((0, 0), (1, 2), (0, 1)),
   ((0, 1), (0, 0), (1, 2)),
   ((0, 0), (-3, 0), (0, 3)),
   ((0, -1), (0, 0), (1, 2)),
   ((0, -3), (0, 0), (3, 0)),
   ((-1, -1), (1, 1), (1, 1)),
   ((0, 3), (0, 0), (-3, 0)),
   ((1, 2), (0, 1), (0, 0)),
   ((0, 0), (1, 2), (0, -1)),
   ((0, 0), (3, 0), (0, -3)),
   ((1, 1), (1, 1), (-1, -1)),
   ((3, 0), (0, -3), (0, 0)),
   ((1, 1), (-1, -1), (1, 1)),
   ((1, 2), (0, -1), (0, 0)),
   ((-1, -1), (1, 1), (-1, -1)),
   ((0, -3), (0, 0), (-3, 0)),
   ((0, 0), (-3, 0), (0, -3)),
   ((0, 1), (0, 0), (-1, -2)),
   ((0, -1), (0, 0), (-1, -2)),
   ((-3, 0), (0, -3), (0, 0)),
   ((0, 0), (-1, -2), (0, 1)),
   ((1, 1), (-1, -1), (-1, -1)),
   ((0, 0), (-1, -2), (0, -1)),
   ((-1, -1), (-1, -1), (1, 1)),
   ((-1, -2), (0, 1), (0, 0)),
   ((-1, -2), (0, -1), (0, 0)),
   ((-1, -1), (-1, -1), (-1, -1))]

/-- The triangles (cones), corner labels. -/
def c11Tri : List (ℕ × ℕ × ℕ) :=
  [(0, 12, 15), (0, 15, 13), (24, 25, 28), (5, 13, 4), (5, 0, 13), (20, 23, 31), (14, 15, 22), (14, 13, 15), (14, 22, 23), (2, 12, 0), (2, 1, 6), (2, 5, 1), (2, 0, 5), (21, 23, 22), (21, 31, 23), (21, 22, 26), (11, 15, 12), (11, 12, 18), (11, 22, 15), (11, 18, 26), (11, 26, 22), (10, 1, 5), (10, 5, 4), (10, 4, 29), (10, 29, 9), (8, 6, 1), (8, 9, 28), (8, 1, 10), (8, 10, 9), (30, 28, 9), (30, 24, 28), (30, 9, 29), (30, 29, 20), (30, 31, 24), (30, 20, 31), (19, 29, 4), (19, 20, 29), (19, 4, 13), (19, 13, 14), (19, 23, 20), (19, 14, 23), (16, 26, 18), (16, 18, 17), (16, 17, 25), (3, 18, 12), (3, 17, 18), (3, 6, 17), (3, 2, 6), (3, 12, 2), (7, 17, 6), (7, 25, 17), (7, 28, 25), (7, 6, 8), (7, 8, 28), (27, 21, 26), (27, 26, 16), (27, 24, 31), (27, 31, 21), (27, 25, 24), (27, 16, 25)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def c11Part : List (ℕ × ℕ × ℕ) :=
  [(16, 1, 9), (7, 4, 0), (51, 30, 58), (37, 22, 4), (1, 3, 12), (14, 34, 39), (18, 8, 7), (1, 6, 38), (13, 40, 6), (0, 12, 48), (25, 47, 11), (21, 10, 12), (4, 11, 9), (8, 15, 14), (5, 13, 57), (20, 54, 13), (0, 17, 18), (44, 19, 16), (6, 16, 20), (41, 20, 17), (15, 18, 19), (11, 22, 27), (3, 23, 21), (35, 24, 22), (31, 28, 23), (10, 27, 52), (29, 53, 28), (21, 28, 25), (24, 26, 27), (26, 31, 30), (2, 29, 33), (24, 32, 29), (36, 34, 31), (56, 30, 34), (5, 33, 32), (23, 37, 36), (32, 35, 39), (3, 38, 35), (7, 40, 37), (5, 36, 40), (8, 39, 38), (19, 42, 55), (45, 43, 41), (50, 59, 42), (17, 48, 45), (42, 44, 46), (49, 45, 47), (10, 46, 48), (9, 47, 44), (46, 52, 50), (43, 49, 51), (2, 50, 53), (25, 53, 49), (26, 51, 52), (15, 55, 57), (41, 59, 54), (33, 57, 58), (14, 54, 56), (2, 56, 59), (43, 58, 55)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def c11Sg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def c11Sg' : List (ℕ × ℕ × ℕ) :=
  [(2, 0, 2), (2, 4, 3), (2, 4, 2), (2, 4, 3), (3, 0, 2), (2, 4, 2), (2, 0, 3), (2, 0, 2), (2, 4, 3), (1, 0, 2), (2, 4, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 2), (2, 4, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 2), (3, 0, 3), (2, 0, 3), (2, 4, 3), (2, 0, 2), (2, 4, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 2), (2, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3)]

/-- Corner directions (`a + b φ` per coordinate). -/
def c20Dirs : List ZV :=
  [((0, 0), (4, 0), (0, 4)),
   ((2, 0), (2, 2), (0, 2)),
   ((4, 0), (0, 4), (0, 0)),
   ((0, 2), (2, 0), (2, 2)),
   ((2, 2), (0, 2), (2, 0)),
   ((0, 4), (0, 0), (4, 0)),
   ((-2, 0), (2, 2), (0, 2)),
   ((-4, 0), (0, 4), (0, 0)),
   ((0, 0), (0, 4), (0, 0)),
   ((0, 0), (0, 0), (0, 4)),
   ((0, 2), (-2, 0), (2, 2)),
   ((0, 0), (-4, 0), (0, 4)),
   ((0, -2), (2, 0), (2, 2)),
   ((0, -2), (-2, 0), (2, 2)),
   ((0, -4), (0, 0), (4, 0)),
   ((-2, -2), (0, 2), (2, 0)),
   ((2, 2), (0, 2), (-2, 0)),
   ((0, 4), (0, 0), (-4, 0)),
   ((0, 4), (0, 0), (0, 0)),
   ((2, 0), (2, 2), (0, -2)),
   ((-2, 0), (2, 2), (0, -2)),
   ((0, 0), (4, 0), (0, -4)),
   ((0, 2), (2, 0), (-2, -2)),
   ((2, 2), (0, -2), (2, 0)),
   ((4, 0), (0, -4), (0, 0)),
   ((2, 0), (-2, -2), (0, 2)),
   ((2, 2), (0, -2), (-2, 0)),
   ((0, -2), (2, 0), (-2, -2)),
   ((-2, -2), (0, 2), (-2, 0)),
   ((0, -4), (0, 0), (-4, 0)),
   ((0, 0), (0, 0), (0, -4)),
   ((0, 0), (-4, 0), (0, -4)),
   ((0, 2), (-2, 0), (-2, -2)),
   ((0, -2), (-2, 0), (-2, -2)),
   ((0, 0), (0, -4), (0, 0)),
   ((-4, 0), (0, -4), (0, 0)),
   ((-2, 0), (-2, -2), (0, 2)),
   ((2, 0), (-2, -2), (0, -2)),
   ((-2, 0), (-2, -2), (0, -2)),
   ((-2, -2), (0, -2), (2, 0)),
   ((0, -4), (0, 0), (0, 0)),
   ((-2, -2), (0, -2), (-2, 0))]

/-- The triangles (cones), corner labels. -/
def c20Tri : List (ℕ × ℕ × ℕ) :=
  [(17, 18, 26), (39, 40, 41), (23, 26, 18), (11, 10, 9), (11, 9, 13), (31, 33, 30), (29, 41, 40), (29, 33, 41), (19, 20, 8), (14, 40, 39), (14, 39, 13), (7, 6, 8), (7, 8, 20), (1, 8, 6), (35, 39, 41), (5, 23, 18), (5, 10, 23), (24, 34, 37), (24, 37, 26), (24, 26, 23), (32, 26, 37), (32, 17, 26), (32, 37, 31), (32, 31, 30), (27, 30, 33), (27, 33, 29), (22, 32, 30), (22, 17, 32), (12, 13, 9), (12, 14, 13), (28, 29, 40), (28, 20, 27), (28, 7, 20), (28, 27, 29), (16, 18, 17), (16, 22, 19), (16, 17, 22), (38, 37, 34), (38, 31, 37), (38, 34, 35), (38, 41, 33), (38, 33, 31), (38, 35, 41), (36, 11, 13), (36, 13, 39), (36, 39, 35), (36, 35, 34), (3, 9, 10), (3, 10, 5), (25, 10, 11), (25, 23, 10), (25, 24, 23), (25, 34, 24), (25, 11, 36), (25, 36, 34), (21, 20, 19), (21, 30, 27), (21, 27, 20), (21, 19, 22), (21, 22, 30), (15, 12, 6), (15, 6, 7), (15, 14, 12), (15, 40, 14), (15, 7, 28), (15, 28, 40), (4, 1, 3), (4, 3, 5), (4, 5, 18), (4, 18, 16), (0, 1, 6), (0, 12, 9), (0, 6, 12), (0, 3, 1), (0, 9, 3), (2, 8, 1), (2, 19, 8), (2, 16, 19), (2, 4, 16), (2, 1, 4)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def c20Part : List (ℕ × ℕ × ℕ) :=
  [(2, 21, 34), (6, 14, 9), (0, 15, 19), (47, 4, 49), (28, 43, 3), (24, 23, 41), (1, 30, 7), (40, 6, 25), (12, 76, 55), (1, 10, 63), (44, 29, 9), (13, 12, 61), (8, 32, 11), (11, 70, 75), (1, 42, 45), (2, 68, 16), (50, 15, 48), (37, 18, 52), (20, 19, 17), (2, 51, 18), (18, 22, 21), (0, 20, 27), (38, 23, 20), (5, 26, 22), (5, 25, 56), (7, 33, 24), (23, 59, 27), (21, 26, 36), (4, 71, 29), (10, 28, 62), (6, 65, 33), (57, 33, 32), (12, 31, 64), (25, 30, 31), (0, 36, 69), (58, 77, 36), (27, 35, 34), (17, 39, 38), (22, 37, 41), (46, 42, 37), (7, 41, 42), (5, 38, 40), (14, 40, 39), (4, 44, 53), (10, 45, 43), (14, 46, 44), (39, 54, 45), (3, 48, 74), (16, 67, 47), (3, 53, 50), (16, 49, 51), (19, 50, 52), (17, 51, 54), (43, 54, 49), (46, 52, 53), (8, 58, 57), (24, 57, 59), (31, 55, 56), (35, 59, 55), (26, 56, 58), (72, 61, 62), (11, 64, 60), (29, 60, 63), (9, 62, 65), (32, 65, 61), (30, 63, 64), (73, 67, 79), (48, 68, 66), (15, 69, 67), (34, 78, 68), (13, 72, 73), (28, 74, 72), (60, 71, 70), (66, 70, 74), (47, 73, 71), (13, 79, 76), (8, 75, 77), (35, 76, 78), (69, 77, 79), (66, 78, 75)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def c20Sg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def c20Sg' : List (ℕ × ℕ × ℕ) :=
  [(2, 4, 2), (2, 4, 2), (2, 4, 2), (2, 0, 2), (2, 4, 3), (2, 4, 2), (2, 4, 3), (2, 0, 2), (2, 4, 2), (1, 0, 2), (2, 4, 3), (2, 0, 2), (2, 4, 3), (2, 4, 2), (3, 4, 2), (3, 4, 3), (2, 0, 2), (2, 0, 2), (2, 0, 3), (1, 4, 3), (2, 0, 3), (3, 0, 2), (2, 0, 3), (3, 4, 3), (2, 0, 2), (1, 4, 3), (3, 4, 3), (1, 0, 2), (2, 4, 3), (3, 0, 2), (3, 4, 3), (2, 0, 3), (3, 0, 2), (3, 0, 3), (1, 0, 2), (2, 4, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 2), (2, 0, 3), (1, 0, 3), (2, 4, 3), (2, 0, 2), (1, 4, 3), (1, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 2), (3, 0, 3), (3, 0, 3), (1, 4, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3)]

/-- Corner directions (`a + b φ` per coordinate). -/
def c21Dirs : List ZV :=
  [((7, 0), (0, 7), (0, 0)),
   ((0, 0), (7, 0), (0, 7)),
   ((2, 1), (4, 2), (1, 4)),
   ((4, 2), (1, 4), (2, 1)),
   ((1, 4), (2, 1), (4, 2)),
   ((0, 7), (0, 0), (7, 0)),
   ((-7, 0), (0, 7), (0, 0)),
   ((-1, 0), (4, 3), (0, 4)),
   ((-2, 0), (1, 6), (0, 1)),
   ((3, 0), (2, 5), (0, 2)),
   ((0, 2), (3, 0), (2, 5)),
   ((0, 4), (-1, 0), (4, 3)),
   ((0, 1), (-2, 0), (1, 6)),
   ((0, 0), (-7, 0), (0, 7)),
   ((0, -1), (2, 0), (1, 6)),
   ((0, -2), (-3, 0), (2, 5)),
   ((0, -4), (1, 0), (4, 3)),
   ((0, -7), (0, 0), (7, 0)),
   ((-1, -2), (4, 1), (2, 4)),
   ((-2, -4), (1, 2), (4, 1)),
   ((-4, -1), (2, 4), (1, 2)),
   ((0, 7), (0, 0), (-7, 0)),
   ((4, 3), (0, 4), (-1, 0)),
   ((1, 6), (0, 1), (-2, 0)),
   ((2, 5), (0, 2), (3, 0)),
   ((2, 0), (1, 6), (0, -1)),
   ((-3, 0), (2, 5), (0, -2)),
   ((1, 0), (4, 3), (0, -4)),
   ((0, 0), (7, 0), (0, -7)),
   ((4, 1), (2, 4), (-1, -2)),
   ((1, 2), (4, 1), (-2, -4)),
   ((2, 4), (1, 2), (-4, -1)),
   ((7, 0), (0, -7), (0, 0)),
   ((2, 4), (-1, -2), (4, 1)),
   ((4, 1), (-2, -4), (1, 2)),
   ((1, 2), (-4, -1), (2, 4)),
   ((1, 6), (0, -1), (2, 0)),
   ((2, 5), (0, -2), (-3, 0)),
   ((4, 3), (0, -4), (1, 0)),
   ((-2, -1), (4, 2), (-1, -4)),
   ((-4, -2), (1, 4), (-2, -1)),
   ((-1, -4), (2, 1), (-4, -2)),
   ((0, -7), (0, 0), (-7, 0)),
   ((0, 0), (-7, 0), (0, -7)),
   ((0, 1), (2, 0), (-1, -6)),
   ((0, 2), (-3, 0), (-2, -5)),
   ((0, 4), (1, 0), (-4, -3)),
   ((0, -2), (3, 0), (-2, -5)),
   ((0, -4), (-1, 0), (-4, -3)),
   ((0, -1), (-2, 0), (-1, -6)),
   ((-7, 0), (0, -7), (0, 0)),
   ((2, 0), (-1, -6), (0, 1)),
   ((-3, 0), (-2, -5), (0, 2)),
   ((1, 0), (-4, -3), (0, 4)),
   ((4, 2), (-1, -4), (-2, -1)),
   ((1, 4), (-2, -1), (-4, -2)),
   ((2, 1), (-4, -2), (-1, -4)),
   ((3, 0), (-2, -5), (0, -2)),
   ((-1, 0), (-4, -3), (0, -4)),
   ((-2, 0), (-1, -6), (0, -1)),
   ((-1, -4), (-2, -1), (4, 2)),
   ((-2, -1), (-4, -2), (1, 4)),
   ((-4, -2), (-1, -4), (2, 1)),
   ((-1, -6), (0, 1), (2, 0)),
   ((-2, -5), (0, 2), (-3, 0)),
   ((-4, -3), (0, 4), (1, 0)),
   ((-2, -5), (0, -2), (3, 0)),
   ((-4, -3), (0, -4), (-1, 0)),
   ((-1, -6), (0, -1), (-2, 0)),
   ((-1, -2), (-4, -1), (-2, -4)),
   ((-2, -4), (-1, -2), (-4, -1)),
   ((-4, -1), (-2, -4), (-1, -2))]

/-- The triangles (cones), corner labels. -/
def c21Tri : List (ℕ × ℕ × ℕ) :=
  [(52, 51, 53), (31, 22, 23), (29, 31, 30), (29, 22, 31), (24, 22, 3), (24, 23, 22), (24, 3, 4), (38, 54, 37), (38, 32, 54), (20, 18, 7), (65, 20, 6), (59, 51, 52), (59, 71, 58), (61, 60, 62), (61, 52, 53), (61, 62, 52), (11, 35, 33), (11, 12, 35), (11, 10, 12), (11, 4, 10), (34, 35, 53), (34, 53, 51), (34, 51, 32), (34, 33, 35), (34, 38, 33), (34, 32, 38), (69, 58, 71), (66, 63, 68), (66, 62, 60), (67, 62, 66), (67, 66, 68), (14, 12, 10), (14, 18, 16), (2, 9, 7), (2, 3, 9), (2, 10, 4), (2, 4, 3), (36, 33, 38), (36, 38, 37), (36, 37, 23), (36, 23, 24), (19, 16, 18), (19, 18, 20), (19, 20, 65), (19, 65, 63), (64, 68, 63), (64, 63, 65), (27, 29, 30), (27, 30, 28), (27, 25, 29), (39, 47, 41), (39, 28, 47), (39, 27, 28), (15, 60, 61), (15, 16, 60), (15, 12, 14), (15, 14, 16), (57, 58, 56), (57, 59, 58), (57, 54, 32), (57, 56, 54), (57, 32, 51), (57, 51, 59), (55, 37, 54), (55, 54, 56), (42, 64, 41), (42, 68, 64), (43, 56, 58), (43, 58, 69), (43, 69, 49), (50, 52, 62), (50, 71, 59), (50, 59, 52), (50, 67, 71), (50, 62, 67), (8, 9, 25), (8, 7, 9), (8, 6, 20), (8, 20, 7), (0, 22, 29), (0, 9, 3), (0, 3, 22), (0, 29, 25), (0, 25, 9), (1, 18, 14), (1, 7, 18), (1, 14, 10), (1, 10, 2), (1, 2, 7), (5, 24, 4), (5, 11, 33), (5, 4, 11), (5, 36, 24), (5, 33, 36), (17, 60, 16), (17, 63, 66), (17, 66, 60), (17, 16, 19), (17, 19, 63), (26, 25, 27), (26, 6, 8), (26, 8, 25), (26, 27, 39), (40, 39, 41), (40, 41, 64), (40, 6, 26), (40, 26, 39), (40, 65, 6), (40, 64, 65), (13, 53, 35), (13, 35, 12), (13, 61, 53), (13, 15, 61), (13, 12, 15), (46, 30, 31), (70, 67, 68), (70, 68, 42), (70, 71, 67), (70, 69, 71), (48, 41, 47), (48, 42, 41), (48, 47, 49), (48, 49, 69), (48, 69, 70), (48, 70, 42), (45, 55, 56), (45, 56, 43), (45, 46, 55), (45, 43, 49), (21, 31, 23), (21, 23, 37), (21, 37, 55), (21, 55, 46), (21, 46, 31), (44, 46, 45), (44, 28, 30), (44, 30, 46), (44, 45, 49), (44, 49, 47), (44, 47, 28)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def c21Part : List (ℕ × ℕ × ℕ) :=
  [(21, 14, 11), (5, 129, 3), (114, 47, 3), (1, 2, 79), (81, 6, 5), (1, 4, 40), (36, 89, 4), (63, 38, 8), (59, 7, 25), (85, 78, 42), (77, 107, 43), (0, 72, 62), (26, 58, 71), (28, 15, 53), (0, 111, 15), (70, 14, 13), (23, 90, 17), (110, 16, 18), (31, 17, 19), (35, 18, 91), (109, 21, 23), (0, 22, 20), (61, 25, 21), (16, 20, 24), (37, 23, 25), (8, 24, 22), (12, 118, 68), (45, 30, 95), (13, 96, 29), (28, 30, 74), (27, 115, 29), (18, 86, 55), (41, 56, 84), (76, 88, 34), (80, 33, 36), (19, 36, 87), (6, 34, 35), (24, 38, 93), (7, 39, 37), (130, 40, 38), (5, 92, 39), (32, 42, 97), (9, 43, 41), (10, 44, 42), (46, 98, 43), (27, 46, 66), (44, 108, 45), (2, 48, 49), (135, 52, 47), (82, 47, 99), (119, 103, 51), (139, 50, 52), (48, 51, 102), (13, 112, 54), (94, 53, 56), (31, 56, 113), (32, 54, 55), (67, 60, 58), (12, 57, 62), (8, 61, 60), (64, 59, 57), (22, 62, 59), (11, 58, 61), (7, 64, 131), (60, 125, 63), (104, 120, 66), (45, 65, 116), (57, 68, 126), (26, 69, 67), (122, 128, 68), (15, 74, 72), (12, 72, 73), (11, 70, 71), (117, 71, 74), (29, 73, 70), (83, 101, 76), (33, 75, 78), (10, 78, 100), (9, 76, 77), (3, 82, 81), (34, 81, 83), (4, 79, 80), (49, 83, 79), (75, 80, 82), (32, 86, 85), (9, 84, 88), (31, 87, 84), (35, 88, 86), (33, 85, 87), (6, 91, 92), (16, 93, 91), (19, 90, 89), (40, 89, 93), (37, 92, 90), (54, 97, 96), (27, 96, 98), (28, 94, 95), (41, 98, 94), (44, 95, 97), (49, 102, 101), (77, 101, 105), (75, 99, 100), (52, 106, 99), (50, 104, 106), (65, 108, 103), (100, 106, 107), (102, 103, 105), (10, 105, 108), (46, 107, 104), (20, 110, 111), (17, 113, 109), (14, 109, 112), (53, 111, 113), (55, 112, 110), (2, 133, 136), (30, 116, 117), (66, 124, 115), (73, 115, 118), (26, 117, 123), (50, 121, 120), (65, 119, 124), (138, 122, 119), (69, 123, 121), (118, 124, 122), (116, 120, 123), (64, 126, 127), (67, 128, 125), (132, 125, 134), (69, 137, 126), (1, 130, 133), (39, 131, 129), (63, 132, 130), (127, 133, 131), (114, 129, 132), (127, 137, 136), (48, 136, 139), (114, 134, 135), (128, 138, 134), (121, 139, 137), (51, 135, 138)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def c21Sg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def c21Sg' : List (ℕ × ℕ × ℕ) :=
  [(2, 4, 2), (2, 4, 2), (2, 4, 3), (1, 0, 2), (2, 0, 3), (2, 0, 2), (2, 4, 3), (2, 4, 3), (2, 0, 2), (2, 4, 2), (2, 4, 2), (1, 4, 2), (2, 4, 2), (2, 0, 2), (3, 4, 3), (2, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (2, 4, 2), (2, 4, 2), (2, 4, 2), (1, 0, 2), (3, 4, 3), (2, 4, 2), (2, 4, 2), (2, 4, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (2, 0, 2), (3, 0, 3), (2, 0, 3), (1, 4, 3), (2, 0, 2), (1, 0, 3), (1, 0, 3), (2, 4, 3), (2, 0, 2), (2, 4, 3), (3, 0, 3), (2, 4, 3), (2, 0, 2), (2, 4, 3), (2, 0, 3), (3, 0, 2), (1, 4, 3), (2, 0, 3), (1, 0, 2), (3, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 2), (2, 4, 3), (2, 4, 3), (1, 0, 2), (2, 0, 2), (1, 0, 3), (2, 4, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 2), (3, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 2), (3, 0, 3), (1, 4, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (2, 4, 2), (3, 0, 3), (1, 4, 3), (2, 0, 3), (3, 0, 2), (2, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 2), (3, 4, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3)]

/-- Corner directions (`a + b φ` per coordinate). -/
def c31Dirs : List ZV :=
  [((13, 0), (0, 13), (0, 0)),
   ((0, 0), (13, 0), (0, 13)),
   ((3, 1), (9, 3), (1, 9)),
   ((6, 2), (5, 6), (2, 5)),
   ((9, 3), (1, 9), (3, 1)),
   ((2, 5), (6, 2), (5, 6)),
   ((5, 6), (2, 5), (6, 2)),
   ((1, 9), (3, 1), (9, 3)),
   ((0, 13), (0, 0), (13, 0)),
   ((-13, 0), (0, 13), (0, 0)),
   ((-2, 0), (9, 4), (0, 9)),
   ((-4, 0), (5, 8), (0, 5)),
   ((-6, 0), (1, 12), (0, 1)),
   ((3, 0), (6, 7), (0, 6)),
   ((1, 0), (2, 11), (0, 2)),
   ((8, 0), (3, 10), (0, 3)),
   ((0, 3), (8, 0), (3, 10)),
   ((0, 6), (3, 0), (6, 7)),
   ((0, 9), (-2, 0), (9, 4)),
   ((0, 2), (1, 0), (2, 11)),
   ((0, 5), (-4, 0), (5, 8)),
   ((0, 1), (-6, 0), (1, 12)),
   ((0, 0), (-13, 0), (0, 13)),
   ((0, -1), (6, 0), (1, 12)),
   ((0, -2), (-1, 0), (2, 11)),
   ((0, -3), (-8, 0), (3, 10)),
   ((0, -5), (4, 0), (5, 8)),
   ((0, -6), (-3, 0), (6, 7)),
   ((0, -9), (2, 0), (9, 4)),
   ((0, -13), (0, 0), (13, 0)),
   ((-1, -3), (9, 1), (3, 9)),
   ((-2, -6), (5, 2), (6, 5)),
   ((-3, -9), (1, 3), (9, 1)),
   ((-5, -2), (6, 5), (2, 6)),
   ((-6, -5), (2, 6), (5, 2)),
   ((-9, -1), (3, 9), (1, 3)),
   ((0, 13), (0, 0), (-13, 0)),
   ((9, 4), (0, 9), (-2, 0)),
   ((5, 8), (0, 5), (-4, 0)),
   ((1, 12), (0, 1), (-6, 0)),
   ((6, 7), (0, 6), (3, 0)),
   ((2, 11), (0, 2), (1, 0)),
   ((3, 10), (0, 3), (8, 0)),
   ((6, 0), (1, 12), (0, -1)),
   ((-1, 0), (2, 11), (0, -2)),
   ((-8, 0), (3, 10), (0, -3)),
   ((4, 0), (5, 8), (0, -5)),
   ((-3, 0), (6, 7), (0, -6)),
   ((2, 0), (9, 4), (0, -9)),
   ((0, 0), (13, 0), (0, -13)),
   ((9, 1), (3, 9), (-1, -3)),
   ((5, 2), (6, 5), (-2, -6)),
   ((1, 3), (9, 1), (-3, -9)),
   ((6, 5), (2, 6), (-5, -2)),
   ((2, 6), (5, 2), (-6, -5)),
   ((3, 9), (1, 3), (-9, -1)),
   ((13, 0), (0, -13), (0, 0)),
   ((3, 9), (-1, -3), (9, 1)),
   ((6, 5), (-2, -6), (5, 2)),
   ((9, 1), (-3, -9), (1, 3)),
   ((2, 6), (-5, -2), (6, 5)),
   ((5, 2), (-6, -5), (2, 6)),
   ((1, 3), (-9, -1), (3, 9)),
   ((1, 12), (0, -1), (6, 0)),
   ((2, 11), (0, -2), (-1, 0)),
   ((3, 10), (0, -3), (-8, 0)),
   ((5, 8), (0, -5), (4, 0)),
   ((6, 7), (0, -6), (-3, 0)),
   ((9, 4), (0, -9), (2, 0)),
   ((-3, -1), (9, 3), (-1, -9)),
   ((-6, -2), (5, 6), (-2, -5)),
   ((-9, -3), (1, 9), (-3, -1)),
   ((-2, -5), (6, 2), (-5, -6)),
   ((-5, -6), (2, 5), (-6, -2)),
   ((-1, -9), (3, 1), (-9, -3)),
   ((0, -13), (0, 0), (-13, 0)),
   ((0, 0), (-13, 0), (0, -13)),
   ((0, 1), (6, 0), (-1, -12)),
   ((0, 2), (-1, 0), (-2, -11)),
   ((0, 3), (-8, 0), (-3, -10)),
   ((0, 5), (4, 0), (-5, -8)),
   ((0, 6), (-3, 0), (-6, -7)),
   ((0, 9), (2, 0), (-9, -4)),
   ((0, -3), (8, 0), (-3, -10)),
   ((0, -6), (3, 0), (-6, -7)),
   ((0, -9), (-2, 0), (-9, -4)),
   ((0, -2), (1, 0), (-2, -11)),
   ((0, -5), (-4, 0), (-5, -8)),
   ((0, -1), (-6, 0), (-1, -12)),
   ((-13, 0), (0, -13), (0, 0)),
   ((6, 0), (-1, -12), (0, 1)),
   ((-1, 0), (-2, -11), (0, 2)),
   ((-8, 0), (-3, -10), (0, 3)),
   ((4, 0), (-5, -8), (0, 5)),
   ((-3, 0), (-6, -7), (0, 6)),
   ((2, 0), (-9, -4), (0, 9)),
   ((9, 3), (-1, -9), (-3, -1)),
   ((5, 6), (-2, -5), (-6, -2)),
   ((1, 9), (-3, -1), (-9, -3)),
   ((6, 2), (-5, -6), (-2, -5)),
   ((2, 5), (-6, -2), (-5, -6)),
   ((3, 1), (-9, -3), (-1, -9)),
   ((8, 0), (-3, -10), (0, -3)),
   ((3, 0), (-6, -7), (0, -6)),
   ((-2, 0), (-9, -4), (0, -9)),
   ((1, 0), (-2, -11), (0, -2)),
   ((-4, 0), (-5, -8), (0, -5)),
   ((-6, 0), (-1, -12), (0, -1)),
   ((-1, -9), (-3, -1), (9, 3)),
   ((-2, -5), (-6, -2), (5, 6)),
   ((-3, -1), (-9, -3), (1, 9)),
   ((-5, -6), (-2, -5), (6, 2)),
   ((-6, -2), (-5, -6), (2, 5)),
   ((-9, -3), (-1, -9), (3, 1)),
   ((-1, -12), (0, 1), (6, 0)),
   ((-2, -11), (0, 2), (-1, 0)),
   ((-3, -10), (0, 3), (-8, 0)),
   ((-5, -8), (0, 5), (4, 0)),
   ((-6, -7), (0, 6), (-3, 0)),
   ((-9, -4), (0, 9), (2, 0)),
   ((-3, -10), (0, -3), (8, 0)),
   ((-6, -7), (0, -6), (3, 0)),
   ((-9, -4), (0, -9), (-2, 0)),
   ((-2, -11), (0, -2), (1, 0)),
   ((-5, -8), (0, -5), (-4, 0)),
   ((-1, -12), (0, -1), (-6, 0)),
   ((-1, -3), (-9, -1), (-3, -9)),
   ((-2, -6), (-5, -2), (-6, -5)),
   ((-3, -9), (-1, -3), (-9, -1)),
   ((-5, -2), (-6, -5), (-2, -6)),
   ((-6, -5), (-2, -6), (-5, -2)),
   ((-9, -1), (-3, -9), (-1, -3))]

/-- The triangles (cones), corner labels. -/
def c31Tri : List (ℕ × ℕ × ℕ) :=
  [(64, 41, 63), (64, 63, 66), (110, 109, 112), (85, 127, 128), (85, 128, 75), (74, 72, 84), (74, 85, 75), (74, 84, 85), (83, 84, 72), (83, 86, 84), (69, 83, 72), (69, 49, 83), (53, 55, 54), (53, 54, 51), (31, 34, 32), (31, 32, 28), (101, 76, 79), (89, 122, 131), (111, 112, 109), (67, 64, 66), (94, 110, 112), (94, 95, 110), (94, 91, 93), (94, 93, 95), (130, 131, 122), (130, 128, 127), (130, 129, 131), (130, 127, 129), (124, 130, 122), (124, 128, 130), (116, 74, 75), (116, 115, 118), (52, 51, 54), (88, 86, 78), (88, 78, 79), (88, 79, 76), (29, 32, 114), (29, 28, 32), (117, 114, 32), (117, 115, 114), (117, 118, 115), (117, 32, 34), (6, 4, 3), (6, 40, 4), (24, 19, 23), (57, 18, 60), (57, 66, 63), (20, 17, 19), (20, 18, 17), (20, 62, 60), (20, 60, 18), (38, 55, 53), (38, 40, 41), (43, 46, 44), (43, 44, 14), (50, 51, 46), (50, 53, 51), (50, 43, 0), (50, 46, 43), (48, 49, 69), (48, 46, 51), (48, 51, 52), (48, 52, 49), (15, 3, 4), (15, 4, 0), (15, 0, 43), (15, 43, 14), (16, 23, 19), (16, 19, 17), (90, 91, 105), (90, 93, 91), (102, 56, 90), (102, 90, 105), (106, 131, 129), (65, 97, 98), (65, 67, 97), (65, 64, 67), (100, 101, 79), (100, 99, 101), (100, 97, 99), (100, 98, 97), (82, 54, 55), (113, 112, 111), (113, 122, 89), (96, 97, 67), (96, 99, 97), (96, 102, 99), (96, 56, 102), (68, 67, 66), (68, 56, 96), (68, 96, 67), (92, 94, 112), (92, 112, 113), (92, 113, 89), (92, 91, 94), (125, 75, 128), (125, 128, 124), (125, 115, 116), (125, 116, 75), (73, 72, 74), (73, 74, 116), (73, 116, 118), (77, 49, 52), (77, 78, 86), (77, 83, 49), (77, 86, 83), (126, 88, 76), (126, 129, 127), (108, 111, 109), (108, 109, 27), (108, 27, 28), (108, 28, 29), (119, 118, 117), (119, 117, 34), (119, 34, 35), (119, 35, 9), (12, 9, 35), (12, 14, 44), (12, 44, 45), (12, 45, 9), (42, 40, 6), (42, 63, 41), (42, 41, 40), (61, 95, 93), (61, 62, 95), (61, 60, 62), (21, 19, 24), (21, 20, 19), (21, 62, 20), (37, 38, 53), (37, 50, 0), (37, 53, 50), (37, 40, 38), (37, 0, 4), (37, 4, 40), (47, 48, 69), (47, 45, 44), (47, 44, 46), (47, 46, 48), (13, 10, 2), (13, 15, 14), (13, 2, 3), (13, 3, 15), (26, 23, 30), (26, 28, 27), (26, 27, 24), (26, 24, 23), (26, 30, 31), (26, 31, 28), (33, 30, 10), (33, 35, 34), (33, 34, 31), (33, 31, 30), (5, 16, 17), (5, 2, 16), (5, 3, 2), (5, 6, 3), (1, 2, 10), (1, 30, 23), (1, 10, 30), (1, 16, 2), (1, 23, 16), (107, 106, 105), (107, 105, 91), (107, 89, 131), (107, 131, 106), (107, 91, 92), (107, 92, 89), (103, 102, 105), (103, 105, 106), (103, 101, 99), (103, 99, 102), (104, 106, 129), (104, 126, 76), (104, 129, 126), (104, 103, 106), (104, 76, 101), (104, 101, 103), (39, 64, 65), (39, 41, 64), (39, 38, 41), (39, 55, 38), (81, 79, 78), (81, 82, 98), (81, 100, 79), (81, 98, 100), (121, 124, 122), (121, 113, 111), (121, 122, 113), (70, 47, 69), (70, 45, 47), (70, 69, 72), (70, 72, 73), (80, 77, 52), (80, 52, 54), (80, 54, 82), (80, 78, 77), (80, 82, 81), (80, 81, 78), (87, 88, 126), (87, 84, 86), (87, 85, 84), (87, 86, 88), (87, 127, 85), (87, 126, 127), (11, 12, 35), (11, 33, 10), (11, 35, 33), (11, 14, 12), (11, 13, 14), (11, 10, 13), (8, 18, 57), (8, 57, 63), (8, 63, 42), (58, 57, 60), (58, 60, 61), (58, 66, 57), (58, 68, 66), (59, 61, 93), (59, 90, 56), (59, 93, 90), (59, 58, 61), (59, 56, 68), (59, 68, 58), (25, 109, 110), (25, 27, 109), (25, 24, 27), (25, 21, 24), (36, 65, 98), (36, 82, 55), (36, 98, 82), (36, 39, 65), (36, 55, 39), (120, 29, 114), (120, 121, 111), (120, 111, 108), (120, 108, 29), (71, 70, 73), (71, 73, 118), (71, 9, 45), (71, 45, 70), (71, 118, 119), (71, 119, 9), (7, 6, 5), (7, 42, 6), (7, 8, 42), (7, 5, 17), (7, 17, 18), (7, 18, 8), (22, 95, 62), (22, 110, 95), (22, 62, 21), (22, 21, 25), (22, 25, 110), (123, 124, 121), (123, 125, 124), (123, 121, 120), (123, 120, 114), (123, 114, 115), (123, 115, 125)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def c31Part : List (ℕ × ℕ × ℕ) :=
  [(121, 1, 179), (46, 19, 0), (18, 20, 224), (25, 4, 203), (95, 6, 3), (8, 7, 99), (4, 30, 7), (201, 6, 5), (5, 10, 9), (200, 8, 105), (8, 191, 11), (104, 10, 59), (81, 13, 51), (32, 56, 12), (41, 15, 151), (37, 148, 14), (35, 77, 176), (24, 164, 83), (2, 108, 82), (1, 88, 76), (2, 91, 21), (250, 20, 23), (70, 23, 94), (123, 21, 22), (17, 28, 26), (3, 27, 29), (73, 24, 27), (107, 26, 25), (24, 186, 29), (25, 28, 96), (6, 98, 100), (40, 101, 97), (13, 194, 61), (103, 34, 202), (182, 35, 33), (16, 106, 34), (38, 233, 37), (15, 36, 111), (36, 41, 39), (258, 38, 40), (31, 39, 112), (14, 113, 38), (63, 156, 43), (134, 42, 120), (67, 146, 126), (50, 214, 211), (1, 212, 216), (68, 127, 48), (247, 47, 50), (125, 50, 128), (45, 48, 49), (12, 129, 181), (122, 180, 132), (137, 54, 58), (117, 66, 53), (60, 58, 56), (13, 55, 131), (65, 130, 58), (53, 57, 55), (11, 135, 62), (55, 61, 138), (32, 62, 60), (102, 59, 61), (42, 64, 142), (133, 65, 63), (57, 66, 64), (54, 140, 65), (44, 68, 161), (47, 153, 67), (163, 72, 70), (22, 69, 220), (219, 72, 87), (69, 168, 71), (26, 172, 165), (80, 228, 75), (84, 74, 76), (19, 75, 178), (16, 184, 78), (170, 77, 79), (85, 78, 80), (74, 79, 185), (12, 229, 195), (18, 187, 92), (17, 93, 188), (75, 90, 85), (79, 84, 86), (171, 85, 87), (71, 86, 89), (19, 217, 90), (87, 90, 222), (84, 88, 89), (20, 92, 94), (82, 93, 91), (83, 167, 92), (22, 91, 166), (4, 96, 98), (29, 255, 95), (31, 98, 259), (30, 95, 97), (5, 100, 192), (30, 101, 99), (31, 238, 100), (62, 193, 104), (33, 105, 196), (11, 102, 105), (9, 104, 103), (35, 173, 199), (27, 204, 174), (18, 109, 235), (225, 110, 108), (144, 111, 109), (37, 236, 110), (40, 113, 241), (41, 114, 112), (150, 115, 113), (116, 242, 114), (115, 205, 119), (54, 118, 208), (136, 119, 117), (239, 116, 118), (43, 244, 122), (0, 122, 213), (52, 120, 121), (23, 218, 124), (249, 123, 125), (49, 124, 215), (44, 227, 127), (47, 126, 128), (49, 127, 251), (51, 131, 132), (57, 133, 131), (56, 130, 129), (52, 129, 134), (64, 134, 130), (43, 132, 133), (59, 189, 138), (118, 137, 190), (53, 138, 136), (60, 135, 137), (157, 141, 210), (66, 209, 142), (155, 142, 139), (63, 140, 141), (158, 147, 146), (110, 145, 148), (226, 146, 144), (44, 143, 145), (152, 148, 143), (15, 144, 147), (159, 206, 152), (114, 151, 207), (14, 152, 150), (147, 149, 151), (68, 246, 154), (160, 153, 155), (141, 154, 156), (42, 155, 243), (139, 159, 160), (143, 161, 159), (149, 158, 157), (154, 157, 161), (67, 160, 158), (169, 163, 165), (69, 166, 162), (17, 165, 167), (73, 162, 164), (94, 167, 163), (93, 164, 166), (72, 169, 171), (162, 175, 168), (78, 171, 177), (86, 168, 170), (73, 174, 175), (106, 176, 174), (107, 173, 172), (169, 172, 177), (16, 177, 173), (170, 175, 176), (76, 231, 179), (0, 178, 180), (52, 179, 181), (51, 180, 232), (34, 198, 184), (230, 185, 197), (77, 182, 185), (80, 184, 183), (28, 188, 254), (82, 234, 188), (83, 187, 186), (135, 191, 190), (136, 189, 240), (10, 192, 189), (99, 237, 191), (102, 194, 196), (32, 195, 193), (81, 197, 194), (103, 193, 198), (183, 198, 195), (182, 196, 197), (106, 204, 202), (9, 202, 201), (7, 200, 203), (33, 199, 200), (3, 201, 204), (107, 203, 199), (116, 207, 208), (149, 210, 207), (150, 206, 205), (117, 205, 209), (140, 208, 210), (139, 209, 206), (45, 212, 248), (46, 213, 211), (121, 245, 212), (45, 215, 216), (125, 221, 214), (46, 214, 217), (88, 216, 223), (123, 220, 221), (71, 222, 220), (70, 219, 218), (215, 218, 223), (89, 223, 219), (217, 221, 222), (2, 253, 225), (109, 224, 226), (145, 225, 227), (126, 226, 252), (74, 230, 231), (81, 232, 230), (183, 229, 228), (178, 228, 232), (181, 231, 229), (36, 257, 236), (187, 235, 256), (108, 236, 234), (111, 233, 235), (192, 238, 240), (101, 241, 237), (119, 240, 242), (190, 237, 239), (112, 242, 238), (115, 239, 241), (156, 246, 244), (120, 243, 245), (213, 244, 248), (153, 247, 243), (48, 248, 246), (211, 245, 247), (124, 251, 250), (21, 249, 253), (128, 252, 249), (227, 253, 251), (224, 250, 252), (186, 256, 255), (96, 254, 259), (234, 257, 254), (233, 258, 256), (39, 259, 257), (97, 255, 258)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def c31Sg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def c31Sg' : List (ℕ × ℕ × ℕ) :=
  [(2, 0, 2), (2, 4, 3), (2, 4, 2), (2, 0, 2), (2, 4, 3), (2, 0, 2), (3, 4, 3), (2, 0, 3), (2, 4, 3), (2, 0, 2), (3, 4, 3), (2, 0, 2), (2, 0, 2), (2, 4, 3), (2, 0, 2), (2, 4, 3), (2, 4, 2), (2, 4, 2), (2, 4, 2), (3, 4, 2), (3, 4, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (3, 4, 3), (1, 0, 2), (3, 4, 2), (2, 4, 2), (2, 4, 2), (2, 0, 2), (2, 0, 3), (2, 4, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 2), (2, 4, 3), (2, 4, 3), (2, 0, 2), (2, 4, 2), (2, 4, 2), (2, 4, 2), (2, 4, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (1, 4, 2), (2, 4, 2), (2, 0, 2), (2, 4, 3), (2, 0, 3), (3, 0, 2), (2, 4, 3), (1, 0, 3), (1, 4, 3), (2, 0, 2), (1, 0, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (3, 4, 3), (2, 0, 2), (2, 4, 3), (2, 4, 3), (2, 0, 2), (2, 0, 2), (3, 4, 3), (2, 4, 2), (2, 4, 3), (2, 0, 3), (1, 0, 2), (3, 4, 3), (2, 0, 3), (2, 0, 3), (2, 0, 2), (2, 4, 2), (1, 4, 2), (1, 4, 2), (2, 4, 3), (2, 0, 3), (2, 0, 3), (1, 0, 2), (3, 4, 3), (1, 0, 2), (3, 0, 3), (3, 0, 3), (1, 0, 3), (3, 4, 3), (1, 0, 2), (2, 0, 3), (1, 4, 3), (1, 0, 2), (3, 0, 3), (1, 0, 2), (1, 0, 3), (3, 4, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (1, 0, 3), (3, 4, 2), (2, 4, 2), (3, 0, 2), (2, 0, 3), (2, 0, 3), (1, 4, 3), (1, 0, 2), (3, 0, 3), (2, 0, 3), (2, 4, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (1, 4, 3), (2, 0, 2), (2, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 2), (1, 4, 3), (3, 0, 3), (1, 0, 2), (3, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (3, 4, 3), (2, 0, 2), (2, 0, 3), (1, 0, 3), (2, 0, 2), (3, 4, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (3, 0, 3), (2, 4, 3), (2, 0, 2), (1, 0, 3), (2, 0, 3), (3, 4, 3), (2, 0, 3), (2, 0, 3), (3, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (1, 4, 3), (1, 0, 3), (3, 0, 3), (1, 0, 2), (2, 4, 3), (2, 0, 2), (3, 0, 3), (1, 0, 3), (3, 0, 2), (3, 4, 3), (1, 0, 3), (3, 0, 3), (1, 0, 2), (3, 0, 3), (1, 4, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 2), (3, 0, 3), (1, 4, 3), (3, 0, 3), (1, 4, 3), (1, 0, 3), (3, 0, 2), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (1, 4, 3), (2, 0, 3), (2, 0, 3), (3, 0, 2), (3, 0, 3), (3, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (3, 4, 3), (3, 0, 2), (1, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3)]

/-- Corner directions (`a + b φ` per coordinate). -/
def c32Dirs : List ZV :=
  [((19, 0), (0, 19), (0, 0)),
   ((11, 1), (7, 11), (1, 7)),
   ((14, 3), (2, 14), (3, 2)),
   ((0, 0), (19, 0), (0, 19)),
   ((3, 2), (14, 3), (2, 14)),
   ((6, 4), (9, 6), (4, 9)),
   ((9, 6), (4, 9), (6, 4)),
   ((1, 7), (11, 1), (7, 11)),
   ((4, 9), (6, 4), (9, 6)),
   ((7, 11), (1, 7), (11, 1)),
   ((2, 14), (3, 2), (14, 3)),
   ((0, 19), (0, 0), (19, 0)),
   ((-19, 0), (0, 19), (0, 0)),
   ((-10, 0), (7, 12), (0, 7)),
   ((-11, 0), (2, 17), (0, 2)),
   ((-1, 0), (14, 5), (0, 14)),
   ((-2, 0), (9, 10), (0, 9)),
   ((-3, 0), (4, 15), (0, 4)),
   ((6, 0), (11, 8), (0, 11)),
   ((5, 0), (6, 13), (0, 6)),
   ((4, 0), (1, 18), (0, 1)),
   ((12, 0), (3, 16), (0, 3)),
   ((0, 11), (6, 0), (11, 8)),
   ((0, 14), (-1, 0), (14, 5)),
   ((0, 3), (12, 0), (3, 16)),
   ((0, 6), (5, 0), (6, 13)),
   ((0, 9), (-2, 0), (9, 10)),
   ((0, 1), (4, 0), (1, 18)),
   ((0, 4), (-3, 0), (4, 15)),
   ((0, 7), (-10, 0), (7, 12)),
   ((0, 2), (-11, 0), (2, 17)),
   ((0, 0), (-19, 0), (0, 19)),
   ((0, -1), (-4, 0), (1, 18)),
   ((0, -3), (-12, 0), (3, 16)),
   ((0, -2), (11, 0), (2, 17)),
   ((0, -4), (3, 0), (4, 15)),
   ((0, -6), (-5, 0), (6, 13)),
   ((0, -7), (10, 0), (7, 12)),
   ((0, -9), (2, 0), (9, 10)),
   ((0, -11), (-6, 0), (11, 8)),
   ((0, -14), (1, 0), (14, 5)),
   ((0, -19), (0, 0), (19, 0)),
   ((-1, -11), (7, 1), (11, 7)),
   ((-3, -14), (2, 3), (14, 2)),
   ((-2, -3), (14, 2), (3, 14)),
   ((-4, -6), (9, 4), (6, 9)),
   ((-6, -9), (4, 6), (9, 4)),
   ((-7, -1), (11, 7), (1, 11)),
   ((-9, -4), (6, 9), (4, 6)),
   ((-11, -7), (1, 11), (7, 1)),
   ((-14, -2), (3, 14), (2, 3)),
   ((0, 19), (0, 0), (-19, 0)),
   ((7, 12), (0, 7), (-10, 0)),
   ((2, 17), (0, 2), (-11, 0)),
   ((14, 5), (0, 14), (-1, 0)),
   ((9, 10), (0, 9), (-2, 0)),
   ((4, 15), (0, 4), (-3, 0)),
   ((11, 8), (0, 11), (6, 0)),
   ((6, 13), (0, 6), (5, 0)),
   ((1, 18), (0, 1), (4, 0)),
   ((3, 16), (0, 3), (12, 0)),
   ((-4, 0), (1, 18), (0, -1)),
   ((-12, 0), (3, 16), (0, -3)),
   ((11, 0), (2, 17), (0, -2)),
   ((3, 0), (4, 15), (0, -4)),
   ((-5, 0), (6, 13), (0, -6)),
   ((10, 0), (7, 12), (0, -7)),
   ((2, 0), (9, 10), (0, -9)),
   ((-6, 0), (11, 8), (0, -11)),
   ((1, 0), (14, 5), (0, -14)),
   ((0, 0), (19, 0), (0, -19)),
   ((7, 1), (11, 7), (-1, -11)),
   ((2, 3), (14, 2), (-3, -14)),
   ((14, 2), (3, 14), (-2, -3)),
   ((9, 4), (6, 9), (-4, -6)),
   ((4, 6), (9, 4), (-6, -9)),
   ((11, 7), (1, 11), (-7, -1)),
   ((6, 9), (4, 6), (-9, -4)),
   ((1, 11), (7, 1), (-11, -7)),
   ((3, 14), (2, 3), (-14, -2)),
   ((19, 0), (0, -19), (0, 0)),
   ((11, 7), (-1, -11), (7, 1)),
   ((14, 2), (-3, -14), (2, 3)),
   ((3, 14), (-2, -3), (14, 2)),
   ((6, 9), (-4, -6), (9, 4)),
   ((9, 4), (-6, -9), (4, 6)),
   ((1, 11), (-7, -1), (11, 7)),
   ((4, 6), (-9, -4), (6, 9)),
   ((7, 1), (-11, -7), (1, 11)),
   ((2, 3), (-14, -2), (3, 14)),
   ((1, 18), (0, -1), (-4, 0)),
   ((3, 16), (0, -3), (-12, 0)),
   ((2, 17), (0, -2), (11, 0)),
   ((4, 15), (0, -4), (3, 0)),
   ((6, 13), (0, -6), (-5, 0)),
   ((7, 12), (0, -7), (10, 0)),
   ((9, 10), (0, -9), (2, 0)),
   ((11, 8), (0, -11), (-6, 0)),
   ((14, 5), (0, -14), (1, 0)),
   ((-11, -1), (7, 11), (-1, -7)),
   ((-14, -3), (2, 14), (-3, -2)),
   ((-3, -2), (14, 3), (-2, -14)),
   ((-6, -4), (9, 6), (-4, -9)),
   ((-9, -6), (4, 9), (-6, -4)),
   ((-1, -7), (11, 1), (-7, -11)),
   ((-4, -9), (6, 4), (-9, -6)),
   ((-7, -11), (1, 7), (-11, -1)),
   ((-2, -14), (3, 2), (-14, -3)),
   ((0, -19), (0, 0), (-19, 0)),
   ((0, 0), (-19, 0), (0, -19)),
   ((0, 1), (-4, 0), (-1, -18)),
   ((0, 3), (-12, 0), (-3, -16)),
   ((0, 2), (11, 0), (-2, -17)),
   ((0, 4), (3, 0), (-4, -15)),
   ((0, 6), (-5, 0), (-6, -13)),
   ((0, 7), (10, 0), (-7, -12)),
   ((0, 9), (2, 0), (-9, -10)),
   ((0, 11), (-6, 0), (-11, -8)),
   ((0, 14), (1, 0), (-14, -5)),
   ((0, -11), (6, 0), (-11, -8)),
   ((0, -14), (-1, 0), (-14, -5)),
   ((0, -3), (12, 0), (-3, -16)),
   ((0, -6), (5, 0), (-6, -13)),
   ((0, -9), (-2, 0), (-9, -10)),
   ((0, -1), (4, 0), (-1, -18)),
   ((0, -4), (-3, 0), (-4, -15)),
   ((0, -7), (-10, 0), (-7, -12)),
   ((0, -2), (-11, 0), (-2, -17)),
   ((-19, 0), (0, -19), (0, 0)),
   ((-4, 0), (-1, -18), (0, 1)),
   ((-12, 0), (-3, -16), (0, 3)),
   ((11, 0), (-2, -17), (0, 2)),
   ((3, 0), (-4, -15), (0, 4)),
   ((-5, 0), (-6, -13), (0, 6)),
   ((10, 0), (-7, -12), (0, 7)),
   ((2, 0), (-9, -10), (0, 9)),
   ((-6, 0), (-11, -8), (0, 11)),
   ((1, 0), (-14, -5), (0, 14)),
   ((7, 11), (-1, -7), (-11, -1)),
   ((2, 14), (-3, -2), (-14, -3)),
   ((14, 3), (-2, -14), (-3, -2)),
   ((9, 6), (-4, -9), (-6, -4)),
   ((4, 9), (-6, -4), (-9, -6)),
   ((11, 1), (-7, -11), (-1, -7)),
   ((6, 4), (-9, -6), (-4, -9)),
   ((1, 7), (-11, -1), (-7, -11)),
   ((3, 2), (-14, -3), (-2, -14)),
   ((6, 0), (-11, -8), (0, -11)),
   ((-1, 0), (-14, -5), (0, -14)),
   ((12, 0), (-3, -16), (0, -3)),
   ((5, 0), (-6, -13), (0, -6)),
   ((-2, 0), (-9, -10), (0, -9)),
   ((4, 0), (-1, -18), (0, -1)),
   ((-3, 0), (-4, -15), (0, -4)),
   ((-10, 0), (-7, -12), (0, -7)),
   ((-11, 0), (-2, -17), (0, -2)),
   ((-1, -7), (-11, -1), (7, 11)),
   ((-3, -2), (-14, -3), (2, 14)),
   ((-2, -14), (-3, -2), (14, 3)),
   ((-4, -9), (-6, -4), (9, 6)),
   ((-6, -4), (-9, -6), (4, 9)),
   ((-7, -11), (-1, -7), (11, 1)),
   ((-9, -6), (-4, -9), (6, 4)),
   ((-11, -1), (-7, -11), (1, 7)),
   ((-14, -3), (-2, -14), (3, 2)),
   ((-1, -18), (0, 1), (-4, 0)),
   ((-3, -16), (0, 3), (-12, 0)),
   ((-2, -17), (0, 2), (11, 0)),
   ((-4, -15), (0, 4), (3, 0)),
   ((-6, -13), (0, 6), (-5, 0)),
   ((-7, -12), (0, 7), (10, 0)),
   ((-9, -10), (0, 9), (2, 0)),
   ((-11, -8), (0, 11), (-6, 0)),
   ((-14, -5), (0, 14), (1, 0)),
   ((-11, -8), (0, -11), (6, 0)),
   ((-14, -5), (0, -14), (-1, 0)),
   ((-3, -16), (0, -3), (12, 0)),
   ((-6, -13), (0, -6), (5, 0)),
   ((-9, -10), (0, -9), (-2, 0)),
   ((-1, -18), (0, -1), (4, 0)),
   ((-4, -15), (0, -4), (-3, 0)),
   ((-7, -12), (0, -7), (-10, 0)),
   ((-2, -17), (0, -2), (-11, 0)),
   ((-1, -11), (-7, -1), (-11, -7)),
   ((-3, -14), (-2, -3), (-14, -2)),
   ((-2, -3), (-14, -2), (-3, -14)),
   ((-4, -6), (-9, -4), (-6, -9)),
   ((-6, -9), (-4, -6), (-9, -4)),
   ((-7, -1), (-11, -7), (-1, -11)),
   ((-9, -4), (-6, -9), (-4, -6)),
   ((-11, -7), (-1, -11), (-7, -1)),
   ((-14, -2), (-3, -14), (-2, -3))]

/-- The triangles (cones), corner labels. -/
def c32Tri : List (ℕ × ℕ × ℕ) :=
  [(155, 153, 129), (95, 81, 96), (160, 159, 162), (16, 17, 13), (151, 150, 153), (189, 186, 188), (93, 95, 96), (93, 96, 94), (88, 85, 87), (88, 134, 85), (156, 159, 160), (156, 33, 36), (79, 53, 51), (52, 79, 77), (52, 53, 79), (144, 146, 145), (144, 141, 143), (142, 141, 144), (142, 144, 145), (125, 110, 127), (125, 126, 123), (125, 127, 126), (71, 75, 72), (99, 68, 102), (70, 72, 112), (70, 112, 121), (38, 36, 35), (49, 173, 171), (170, 171, 168), (170, 49, 171), (169, 168, 171), (169, 166, 165), (169, 165, 168), (7, 8, 5), (14, 17, 61), (14, 13, 17), (50, 48, 13), (50, 49, 48), (50, 14, 12), (50, 13, 14), (50, 12, 173), (50, 173, 49), (19, 17, 16), (111, 145, 146), (111, 146, 109), (111, 127, 110), (111, 109, 127), (185, 188, 186), (185, 186, 126), (185, 126, 127), (185, 127, 109), (82, 81, 85), (82, 85, 134), (147, 150, 151), (147, 143, 150), (147, 146, 144), (147, 144, 143), (148, 151, 188), (148, 188, 185), (148, 185, 109), (148, 147, 151), (148, 109, 146), (148, 146, 147), (154, 189, 188), (154, 188, 151), (154, 153, 155), (154, 151, 153), (183, 126, 186), (183, 123, 126), (178, 177, 180), (178, 175, 174), (178, 174, 177), (178, 190, 175), (178, 180, 181), (178, 181, 190), (182, 165, 166), (182, 180, 165), (182, 184, 181), (182, 181, 180), (6, 8, 9), (6, 5, 8), (90, 93, 94), (90, 59, 93), (132, 133, 129), (130, 155, 129), (130, 129, 133), (78, 75, 77), (78, 77, 79), (138, 141, 142), (122, 125, 123), (122, 123, 119), (124, 121, 112), (124, 122, 121), (124, 125, 122), (124, 110, 125), (104, 119, 105), (104, 105, 102), (104, 121, 122), (104, 122, 119), (108, 182, 166), (108, 184, 182), (76, 52, 77), (62, 12, 14), (62, 14, 61), (69, 71, 72), (69, 72, 70), (101, 102, 68), (101, 104, 102), (101, 68, 69), (101, 69, 70), (101, 70, 121), (101, 121, 104), (39, 36, 38), (39, 159, 156), (39, 156, 36), (37, 44, 45), (37, 38, 35), (167, 170, 168), (167, 43, 170), (179, 180, 177), (179, 177, 176), (179, 176, 167), (179, 165, 180), (179, 168, 165), (179, 167, 168), (161, 174, 162), (161, 162, 159), (161, 177, 174), (161, 176, 177), (172, 171, 173), (172, 169, 171), (46, 48, 49), (46, 49, 170), (46, 170, 43), (46, 45, 48), (10, 9, 8), (84, 87, 85), (84, 81, 95), (84, 85, 81), (86, 29, 87), (86, 87, 84), (86, 26, 29), (86, 23, 26), (3, 15, 44), (28, 25, 27), (28, 26, 25), (28, 29, 26), (0, 2, 54), (47, 16, 13), (47, 15, 16), (47, 13, 48), (47, 44, 15), (47, 48, 45), (47, 45, 44), (20, 17, 19), (20, 61, 17), (20, 64, 61), (20, 63, 64), (1, 5, 6), (1, 6, 2), (18, 16, 15), (18, 19, 16), (18, 1, 19), (18, 5, 1), (98, 96, 81), (98, 81, 82), (149, 150, 143), (191, 154, 155), (191, 189, 154), (191, 175, 190), (191, 190, 189), (187, 190, 181), (187, 189, 190), (187, 181, 184), (187, 186, 189), (187, 183, 186), (187, 184, 183), (57, 2, 6), (57, 6, 9), (57, 9, 58), (57, 54, 2), (55, 76, 54), (55, 52, 76), (55, 54, 57), (55, 57, 58), (163, 160, 162), (163, 136, 160), (163, 133, 136), (163, 130, 133), (157, 160, 136), (157, 136, 137), (157, 156, 160), (157, 33, 156), (135, 136, 133), (135, 137, 136), (135, 133, 132), (135, 88, 137), (135, 134, 88), (135, 132, 134), (89, 87, 29), (89, 88, 87), (89, 137, 88), (115, 72, 75), (115, 75, 78), (115, 112, 72), (118, 79, 51), (118, 78, 79), (91, 94, 138), (91, 90, 94), (91, 51, 53), (91, 53, 90), (107, 108, 166), (107, 105, 119), (120, 119, 123), (120, 123, 183), (120, 107, 119), (120, 108, 107), (120, 183, 184), (120, 184, 108), (74, 75, 71), (74, 77, 75), (74, 76, 77), (65, 68, 99), (65, 99, 62), (65, 61, 64), (65, 62, 61), (158, 159, 39), (158, 161, 159), (158, 176, 161), (42, 37, 45), (42, 46, 43), (42, 45, 46), (42, 38, 37), (100, 12, 62), (100, 62, 99), (100, 173, 12), (100, 172, 173), (106, 166, 169), (106, 169, 172), (106, 107, 166), (106, 105, 107), (92, 93, 59), (92, 95, 93), (22, 7, 25), (22, 23, 10), (22, 8, 7), (22, 10, 8), (22, 25, 26), (22, 26, 23), (60, 58, 9), (60, 9, 10), (60, 59, 58), (60, 92, 59), (24, 27, 25), (24, 25, 7), (34, 35, 27), (34, 37, 35), (34, 27, 24), (34, 24, 3), (34, 44, 37), (34, 3, 44), (4, 7, 5), (4, 5, 18), (4, 24, 7), (4, 3, 24), (4, 15, 3), (4, 18, 15), (32, 28, 27), (32, 27, 35), (32, 35, 36), (32, 36, 33), (21, 20, 19), (21, 19, 1), (21, 0, 63), (21, 63, 20), (21, 2, 0), (21, 1, 2), (97, 141, 138), (97, 138, 94), (97, 94, 96), (97, 96, 98), (80, 98, 82), (152, 153, 150), (152, 150, 149), (152, 129, 153), (152, 132, 129), (128, 155, 130), (128, 191, 155), (128, 175, 191), (56, 55, 58), (56, 90, 53), (56, 53, 52), (56, 52, 55), (56, 58, 59), (56, 59, 90), (30, 29, 28), (30, 89, 29), (30, 32, 33), (30, 28, 32), (139, 118, 51), (139, 138, 142), (139, 51, 91), (139, 91, 138), (113, 112, 115), (113, 110, 124), (113, 124, 112), (66, 74, 71), (66, 64, 63), (73, 76, 74), (73, 54, 76), (73, 0, 54), (73, 74, 66), (73, 63, 0), (73, 66, 63), (67, 69, 68), (67, 68, 65), (67, 65, 64), (67, 71, 69), (67, 64, 66), (67, 66, 71), (40, 42, 43), (40, 38, 42), (40, 39, 38), (40, 158, 39), (103, 105, 106), (103, 106, 172), (103, 172, 100), (103, 102, 105), (103, 99, 102), (103, 100, 99), (83, 23, 86), (83, 86, 84), (83, 84, 95), (83, 95, 92), (140, 149, 143), (140, 80, 149), (140, 143, 141), (140, 141, 97), (140, 97, 98), (140, 98, 80), (131, 132, 152), (131, 134, 132), (131, 149, 80), (131, 152, 149), (131, 82, 134), (131, 80, 82), (164, 130, 163), (164, 128, 130), (164, 163, 162), (164, 162, 174), (164, 174, 175), (164, 175, 128), (31, 157, 137), (31, 33, 157), (31, 137, 89), (31, 89, 30), (31, 30, 33), (117, 118, 139), (117, 142, 145), (117, 139, 142), (41, 167, 176), (41, 43, 167), (41, 176, 158), (41, 158, 40), (41, 40, 43), (11, 60, 10), (11, 10, 23), (11, 92, 60), (11, 83, 92), (11, 23, 83), (116, 118, 117), (116, 78, 118), (116, 115, 78), (116, 113, 115), (114, 117, 145), (114, 116, 117), (114, 145, 111), (114, 113, 116), (114, 111, 110), (114, 110, 113)]

/-- The partner cone across the wall opposite position 0, 1, 2. -/
def c32Part : List (ℕ × ℕ × ℕ) :=
  [(284, 84, 65), (164, 6, 137), (126, 185, 10), (35, 148, 42), (282, 66, 53), (47, 63, 174), (1, 7, 242), (279, 81, 6), (136, 200, 9), (52, 8, 197), (2, 191, 113), (270, 114, 192), (209, 205, 14), (87, 101, 14), (12, 13, 291), (43, 18, 55), (336, 56, 17), (16, 18, 88), (15, 358, 17), (45, 21, 94), (68, 89, 21), (49, 20, 19), (202, 104, 219), (106, 328, 222), (204, 25, 105), (91, 110, 24), (269, 116, 112), (129, 29, 41), (30, 117, 29), (27, 28, 132), (28, 130, 32), (75, 32, 237), (123, 30, 31), (80, 261, 245), (155, 103, 35), (3, 34, 39), (150, 39, 37), (131, 36, 41), (102, 40, 39), (35, 38, 36), (235, 41, 38), (27, 37, 40), (3, 161, 154), (15, 44, 376), (61, 46, 43), (19, 378, 46), (50, 45, 44), (5, 48, 58), (67, 49, 47), (21, 50, 48), (46, 59, 49), (138, 52, 165), (9, 344, 51), (4, 60, 54), (166, 53, 56), (15, 56, 62), (16, 54, 55), (64, 58, 60), (47, 59, 57), (50, 61, 58), (53, 57, 62), (44, 62, 59), (55, 60, 61), (5, 64, 168), (57, 66, 63), (0, 167, 66), (4, 65, 64), (48, 175, 68), (20, 67, 214), (119, 73, 71), (350, 71, 72), (127, 69, 70), (169, 70, 74), (78, 74, 69), (171, 72, 73), (31, 99, 76), (122, 75, 78), (173, 78, 100), (73, 76, 77), (135, 178, 80), (33, 79, 158), (7, 208, 82), (241, 81, 294), (85, 285, 195), (0, 85, 286), (83, 188, 84), (220, 87, 203), (13, 206, 86), (17, 300, 277), (20, 90, 93), (213, 98, 89), (25, 305, 92), (97, 91, 93), (89, 92, 94), (19, 93, 304), (212, 96, 98), (327, 107, 95), (92, 98, 111), (90, 95, 97), (75, 211, 100), (77, 99, 218), (13, 221, 182), (38, 103, 233), (34, 225, 102), (22, 105, 317), (24, 109, 104), (23, 108, 107), (96, 106, 111), (314, 109, 106), (105, 110, 108), (25, 111, 109), (97, 107, 110), (26, 322, 114), (10, 114, 226), (11, 112, 113), (153, 229, 259), (26, 256, 232), (28, 124, 118), (133, 117, 361), (69, 120, 122), (128, 121, 119), (360, 124, 120), (76, 119, 123), (32, 122, 124), (117, 123, 121), (349, 126, 127), (2, 227, 125), (71, 125, 128), (120, 127, 228), (27, 236, 130), (30, 129, 238), (37, 132, 134), (29, 133, 131), (118, 230, 132), (152, 131, 231), (79, 246, 250), (8, 138, 140), (1, 332, 138), (51, 137, 136), (199, 140, 141), (136, 331, 139), (146, 139, 142), (248, 141, 330), (151, 260, 265), (253, 267, 145), (247, 144, 146), (141, 145, 295), (180, 310, 275), (3, 150, 149), (160, 148, 151), (36, 152, 148), (143, 149, 153), (134, 153, 150), (115, 151, 152), (42, 271, 155), (34, 154, 156), (224, 155, 157), (307, 156, 274), (80, 159, 163), (177, 276, 158), (149, 266, 161), (42, 160, 162), (272, 161, 163), (158, 162, 262), (1, 165, 280), (51, 281, 164), (54, 334, 283), (65, 287, 168), (63, 167, 170), (72, 170, 288), (172, 168, 169), (74, 173, 172), (170, 171, 174), (77, 176, 171), (5, 172, 175), (67, 174, 176), (217, 175, 173), (159, 178, 180), (79, 179, 177), (249, 184, 178), (147, 177, 183), (309, 183, 182), (101, 181, 292), (180, 184, 181), (179, 289, 183), (2, 348, 186), (189, 185, 187), (193, 186, 188), (85, 187, 346), (186, 190, 191), (194, 352, 189), (10, 189, 192), (11, 191, 353), (187, 195, 194), (190, 193, 196), (83, 198, 193), (201, 194, 197), (9, 196, 198), (341, 197, 195), (139, 296, 200), (8, 199, 201), (196, 200, 354), (22, 203, 204), (86, 372, 202), (24, 202, 303), (12, 299, 206), (87, 205, 371), (278, 302, 208), (81, 207, 210), (12, 210, 301), (290, 208, 209), (99, 239, 216), (95, 215, 240), (90, 214, 215), (68, 217, 213), (212, 213, 216), (211, 215, 218), (176, 218, 214), (100, 216, 217), (22, 306, 220), (86, 219, 221), (101, 220, 308), (23, 223, 315), (234, 225, 222), (156, 316, 225), (103, 224, 223), (113, 323, 227), (126, 226, 228), (128, 227, 362), (115, 231, 232), (133, 320, 231), (134, 230, 229), (116, 229, 321), (102, 234, 235), (223, 329, 233), (40, 233, 236), (129, 235, 326), (31, 238, 239), (130, 325, 237), (211, 237, 240), (212, 239, 324), (82, 252, 242), (6, 241, 333), (254, 247, 245), (366, 246, 248), (33, 243, 246), (135, 245, 244), (145, 248, 243), (142, 244, 247), (179, 250, 251), (135, 365, 249), (293, 249, 252), (241, 251, 367), (144, 254, 257), (243, 263, 253), (268, 257, 256), (116, 255, 259), (253, 258, 255), (264, 260, 257), (115, 256, 260), (143, 259, 258), (33, 262, 263), (163, 266, 261), (254, 261, 264), (258, 263, 265), (143, 264, 266), (160, 265, 262), (144, 268, 298), (255, 269, 267), (26, 270, 268), (11, 297, 269), (154, 272, 274), (162, 276, 271), (312, 274, 275), (157, 271, 273), (147, 273, 276), (159, 275, 272), (88, 278, 337), (207, 279, 277), (7, 280, 278), (164, 338, 279), (165, 345, 339), (4, 283, 284), (166, 343, 282), (0, 282, 285), (83, 284, 340), (84, 347, 287), (167, 286, 288), (169, 287, 351), (184, 293, 292), (210, 291, 294), (14, 292, 290), (182, 289, 291), (251, 294, 289), (82, 290, 293), (146, 298, 296), (199, 295, 355), (270, 356, 298), (267, 297, 295), (205, 301, 357), (88, 359, 302), (209, 302, 299), (207, 300, 301), (204, 373, 305), (94, 305, 379), (91, 303, 304), (219, 319, 311), (157, 313, 318), (221, 311, 309), (181, 308, 310), (147, 309, 312), (306, 313, 308), (273, 310, 313), (307, 312, 311), (108, 315, 317), (222, 316, 314), (224, 318, 315), (104, 314, 319), (307, 319, 316), (306, 317, 318), (230, 364, 321), (232, 320, 322), (112, 321, 323), (226, 322, 363), (240, 325, 327), (238, 326, 324), (236, 329, 325), (96, 324, 328), (23, 327, 329), (234, 328, 326), (142, 331, 369), (140, 332, 330), (137, 333, 331), (242, 368, 332), (166, 336, 335), (342, 334, 339), (16, 337, 334), (277, 338, 336), (280, 339, 337), (281, 335, 338), (285, 343, 341), (198, 340, 344), (335, 345, 343), (283, 342, 340), (52, 341, 345), (281, 344, 342), (188, 348, 347), (286, 346, 351), (185, 349, 346), (125, 350, 348), (70, 351, 349), (288, 347, 350), (190, 354, 353), (192, 352, 356), (201, 355, 352), (296, 356, 354), (297, 353, 355), (299, 359, 370), (18, 374, 359), (300, 358, 357), (121, 362, 361), (118, 360, 364), (228, 363, 360), (323, 364, 362), (320, 361, 363), (250, 366, 367), (244, 369, 365), (252, 365, 368), (333, 367, 369), (330, 368, 366), (357, 375, 371), (206, 370, 372), (203, 371, 373), (303, 372, 377), (358, 376, 375), (370, 374, 377), (43, 378, 374), (373, 375, 379), (45, 379, 376), (304, 377, 378)]

/-- The permutation (`perm6N`) of the cone at each wall. -/
def c32Sg : List (ℕ × ℕ × ℕ) :=
  [(4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0), (4, 3, 0)]

/-- The permutation (`perm6N`) of the partner at each wall. -/
def c32Sg' : List (ℕ × ℕ × ℕ) :=
  [(2, 4, 2), (2, 4, 2), (2, 4, 2), (2, 4, 2), (2, 4, 2), (2, 4, 2), (3, 0, 2), (2, 4, 3), (2, 4, 3), (2, 0, 2), (1, 4, 2), (2, 4, 2), (2, 4, 2), (2, 4, 3), (1, 0, 2), (2, 4, 2), (2, 4, 2), (1, 0, 2), (3, 4, 3), (2, 0, 2), (2, 4, 3), (2, 0, 3), (2, 4, 2), (2, 4, 2), (2, 0, 2), (2, 4, 3), (2, 4, 2), (2, 4, 2), (2, 4, 3), (3, 0, 2), (2, 4, 3), (2, 0, 2), (2, 0, 3), (2, 4, 2), (2, 4, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (1, 4, 2), (2, 0, 2), (2, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 4, 3), (2, 0, 2), (2, 4, 3), (1, 4, 3), (2, 0, 3), (1, 0, 2), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 2), (2, 0, 3), (1, 4, 3), (3, 0, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 2), (2, 0, 3), (2, 4, 3), (2, 0, 2), (3, 4, 3), (2, 0, 2), (2, 4, 2), (3, 0, 2), (2, 4, 3), (2, 0, 2), (2, 4, 3), (1, 4, 2), (3, 0, 2), (2, 4, 3), (2, 4, 3), (2, 0, 3), (1, 0, 3), (1, 0, 2), (2, 0, 3), (2, 4, 3), (2, 0, 2), (3, 0, 3), (3, 4, 3), (1, 0, 2), (3, 4, 2), (2, 0, 2), (3, 4, 3), (3, 0, 2), (1, 4, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (1, 4, 3), (1, 0, 2), (3, 0, 3), (2, 4, 2), (3, 4, 2), (3, 4, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (2, 4, 3), (2, 0, 3), (2, 0, 2), (2, 4, 3), (3, 0, 2), (2, 0, 3), (1, 0, 3), (2, 4, 3), (2, 0, 2), (2, 4, 2), (2, 0, 2), (1, 4, 3), (2, 0, 3), (2, 0, 3), (1, 4, 3), (2, 0, 3), (2, 0, 2), (2, 4, 2), (2, 4, 3), (2, 0, 3), (2, 0, 2), (2, 4, 2), (3, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 4, 3), (2, 0, 3), (2, 0, 3), (2, 0, 2), (1, 0, 2), (2, 4, 3), (2, 4, 3), (3, 0, 3), (2, 0, 3), (1, 0, 2), (2, 0, 2), (1, 4, 3), (2, 4, 2), (3, 4, 3), (1, 0, 3), (2, 0, 2), (2, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (2, 4, 3), (2, 0, 2), (2, 0, 3), (1, 0, 2), (1, 0, 3), (3, 4, 3), (3, 4, 3), (2, 0, 3), (2, 0, 3), (3, 0, 2), (2, 0, 3), (2, 4, 3), (3, 0, 3), (1, 0, 2), (2, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (2, 0, 3), (2, 4, 3), (3, 0, 3), (2, 0, 2), (2, 0, 3), (1, 4, 3), (2, 0, 2), (3, 4, 3), (3, 0, 2), (2, 4, 3), (3, 0, 3), (2, 0, 2), (2, 0, 3), (3, 4, 2), (2, 4, 2), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (1, 4, 3), (2, 0, 3), (3, 0, 2), (1, 0, 2), (2, 0, 3), (2, 4, 3), (3, 0, 3), (1, 4, 3), (3, 0, 3), (1, 0, 2), (3, 0, 3), (3, 4, 3), (1, 0, 3), (1, 0, 2), (1, 0, 3), (2, 4, 3), (2, 0, 3), (3, 0, 2), (1, 0, 3), (1, 4, 3), (3, 0, 3), (1, 0, 2), (2, 4, 3), (1, 0, 2), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (2, 0, 3), (1, 4, 3), (2, 0, 3), (3, 0, 2), (2, 0, 2), (2, 4, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 2), (2, 0, 3), (2, 0, 3), (2, 4, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 2), (2, 0, 3), (2, 0, 3), (1, 4, 3), (3, 4, 2), (2, 0, 3), (1, 4, 3), (2, 0, 3), (3, 0, 2), (1, 4, 3), (3, 0, 3), (1, 0, 2), (3, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 2), (3, 4, 3), (1, 0, 3), (3, 0, 2), (3, 4, 3), (1, 0, 3), (3, 0, 3), (1, 4, 3), (1, 0, 2), (3, 0, 3), (3, 4, 2), (2, 4, 2), (1, 0, 3), (2, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (3, 4, 3), (1, 0, 3), (3, 0, 3), (3, 0, 2), (1, 0, 3), (3, 0, 3), (1, 0, 3), (2, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 2), (3, 0, 3), (3, 0, 3), (1, 4, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (2, 0, 3), (2, 0, 3), (3, 0, 3), (3, 0, 3), (3, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 2), (3, 4, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (3, 0, 3), (2, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3), (1, 4, 3), (1, 0, 3), (3, 0, 3), (3, 0, 2), (3, 0, 3), (3, 0, 3), (1, 0, 3), (1, 0, 3), (3, 0, 3), (1, 0, 3)]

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

/-- **The class-(1,1) set is a closed fan**, from exact coordinates (convexity certificate). -/
theorem c11_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf c11Dirs c11Tri 60 lam) (partOf c11Part 60) (sgOf c11Sg 60) (sgOf c11Sg' 60) := by
  have h := DictoHeptahedraProof.c11_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- Class (1,1), skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem c11_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 60 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf c11Dirs c11Tri 60 lam) P Q ↔ lineContact (rSect (stepsOf c11Dirs c11Tri 60 lam) P) (rSect (stepsOf c11Dirs c11Tri 60 lam) Q) := by
  exact DictoHeptahedraProof.c11_network lam hlam d hP hQ hPQ

open Classical in
/-- Class (1,1): `60 (d + 1)²` members, three bonds each, `90 (d + 1)²` bonds. -/
theorem c11_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 60) d).card = 60 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf c11Dirs c11Tri 60 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf c11Dirs c11Tri 60 lam) d).edgeFinset.card = 90 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.c11_bonds lam hlam d

/-- **Class (1,1): the body's bond network is GP(1,1)**, built from the lattice net. -/
theorem c11_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf c11Dirs c11Tri 60 lam) 0 ≃g gpNet 1 1 60) := by
  have e : netTris = DictoHeptahedraProof.netTris := rfl
  unfold gpNet
  rw [e]
  exact DictoHeptahedraProof.c11_body_GP lam hlam

/-- **The class-(2,0) set is a closed fan**, from exact coordinates (convexity certificate). -/
theorem c20_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf c20Dirs c20Tri 80 lam) (partOf c20Part 80) (sgOf c20Sg 80) (sgOf c20Sg' 80) := by
  have h := DictoHeptahedraProof.c20_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- Class (2,0), skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem c20_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 80 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf c20Dirs c20Tri 80 lam) P Q ↔ lineContact (rSect (stepsOf c20Dirs c20Tri 80 lam) P) (rSect (stepsOf c20Dirs c20Tri 80 lam) Q) := by
  exact DictoHeptahedraProof.c20_network lam hlam d hP hQ hPQ

open Classical in
/-- Class (2,0): `80 (d + 1)²` members, three bonds each, `120 (d + 1)²` bonds. -/
theorem c20_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 80) d).card = 80 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf c20Dirs c20Tri 80 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf c20Dirs c20Tri 80 lam) d).edgeFinset.card = 120 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.c20_bonds lam hlam d

/-- **Class (2,0): the body's bond network is GP(2,0)**, built from the lattice net. -/
theorem c20_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf c20Dirs c20Tri 80 lam) 0 ≃g gpNet 2 0 80) := by
  have e : netTris = DictoHeptahedraProof.netTris := rfl
  unfold gpNet
  rw [e]
  exact DictoHeptahedraProof.c20_body_GP lam hlam

/-- **The class-(2,1) set is a closed fan**, from exact coordinates (convexity certificate). -/
theorem c21_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf c21Dirs c21Tri 140 lam) (partOf c21Part 140) (sgOf c21Sg 140) (sgOf c21Sg' 140) := by
  have h := DictoHeptahedraProof.c21_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- Class (2,1), skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem c21_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 140 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf c21Dirs c21Tri 140 lam) P Q ↔ lineContact (rSect (stepsOf c21Dirs c21Tri 140 lam) P) (rSect (stepsOf c21Dirs c21Tri 140 lam) Q) := by
  exact DictoHeptahedraProof.c21_network lam hlam d hP hQ hPQ

open Classical in
/-- Class (2,1): `140 (d + 1)²` members, three bonds each, `210 (d + 1)²` bonds. -/
theorem c21_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 140) d).card = 140 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf c21Dirs c21Tri 140 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf c21Dirs c21Tri 140 lam) d).edgeFinset.card = 210 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.c21_bonds lam hlam d

/-- **Class (2,1): the body's bond network is GP(2,1)**, built from the lattice net. -/
theorem c21_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf c21Dirs c21Tri 140 lam) 0 ≃g gpNet 2 1 140) := by
  have e : netTris = DictoHeptahedraProof.netTris := rfl
  unfold gpNet
  rw [e]
  exact DictoHeptahedraProof.c21_body_GP lam hlam

/-- **The class-(3,1) set is a closed fan**, from exact coordinates (convexity certificate). -/
theorem c31_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf c31Dirs c31Tri 260 lam) (partOf c31Part 260) (sgOf c31Sg 260) (sgOf c31Sg' 260) := by
  have h := DictoHeptahedraProof.c31_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- Class (3,1), skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem c31_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 260 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf c31Dirs c31Tri 260 lam) P Q ↔ lineContact (rSect (stepsOf c31Dirs c31Tri 260 lam) P) (rSect (stepsOf c31Dirs c31Tri 260 lam) Q) := by
  exact DictoHeptahedraProof.c31_network lam hlam d hP hQ hPQ

open Classical in
/-- Class (3,1): `260 (d + 1)²` members, three bonds each, `390 (d + 1)²` bonds. -/
theorem c31_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 260) d).card = 260 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf c31Dirs c31Tri 260 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf c31Dirs c31Tri 260 lam) d).edgeFinset.card = 390 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.c31_bonds lam hlam d

/-- **Class (3,1): the body's bond network is GP(3,1)**, built from the lattice net. -/
theorem c31_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf c31Dirs c31Tri 260 lam) 0 ≃g gpNet 3 1 260) := by
  have e : netTris = DictoHeptahedraProof.netTris := rfl
  unfold gpNet
  rw [e]
  exact DictoHeptahedraProof.c31_body_GP lam hlam

/-- **The class-(3,2) set is a closed fan**, from exact coordinates (convexity certificate). -/
theorem c32_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (stepsOf c32Dirs c32Tri 380 lam) (partOf c32Part 380) (sgOf c32Sg 380) (sgOf c32Sg' 380) := by
  have h := DictoHeptahedraProof.c32_closedFan lam hlam
  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩

/-- Class (3,2), skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem c32_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 380 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (stepsOf c32Dirs c32Tri 380 lam) P Q ↔ lineContact (rSect (stepsOf c32Dirs c32Tri 380 lam) P) (rSect (stepsOf c32Dirs c32Tri 380 lam) Q) := by
  exact DictoHeptahedraProof.c32_network lam hlam d hP hQ hPQ

open Classical in
/-- Class (3,2): `380 (d + 1)²` members, three bonds each, `570 (d + 1)²` bonds. -/
theorem c32_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 380) d).card = 380 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (stepsOf c32Dirs c32Tri 380 lam) d).degree P = 3) ∧
      (bondGraph (stepsOf c32Dirs c32Tri 380 lam) d).edgeFinset.card = 570 * (d + 1) ^ 2 := by
  exact DictoHeptahedraProof.c32_bonds lam hlam d

/-- **Class (3,2): the body's bond network is GP(3,2)**, built from the lattice net. -/
theorem c32_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf c32Dirs c32Tri 380 lam) 0 ≃g gpNet 3 2 380) := by
  have e : netTris = DictoHeptahedraProof.netTris := rfl
  unfold gpNet
  rw [e]
  exact DictoHeptahedraProof.c32_body_GP lam hlam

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

end DictoHeptahedra
