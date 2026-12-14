import Mathlib

/-!
# Families inside a sector (DICTO, 14 Dec 2026)

In each sector the network is the cut cube grid: unit cubes `cube n` (`n ∈ ℤ³`), each cut by the plane
`x₀ + x₁ + x₂ = n₀ + n₁ + n₂ + 3/2` into the heptahedron `piece true n` (below) and its window `piece false n` (above).
**Theorem** (`pair`): if the union of a finite set `S` of at least two pieces is convex, then for every cube, `S` holds its
heptahedron iff it holds its window; so the union is a union of whole cubes (`union_eq`). (A convex union of unit cubes is a
box; affine maps keep convexity, so in every sector of every parent the convex unions are the piece and parallelepipeds of cells.)

With Claude (Anthropic).
-/

namespace DictoHeptahedra.Families

abbrev P3 := Fin 3 → ℝ

def sig (x : P3) : ℝ := x 0 + x 1 + x 2
def nsum (n : Fin 3 → ℤ) : ℝ := n 0 + n 1 + n 2
def cube (n : Fin 3 → ℤ) : Set P3 := {x | ∀ i, (n i : ℝ) ≤ x i ∧ x i ≤ n i + 1}
def piece : Bool → (Fin 3 → ℤ) → Set P3
  | true, n => {x | x ∈ cube n ∧ sig x ≤ nsum n + 3 / 2}
  | false, n => {x | x ∈ cube n ∧ nsum n + 3 / 2 ≤ sig x}
def K (S : Finset (Bool × (Fin 3 → ℤ))) : Set P3 := ⋃ p ∈ S, piece p.1 p.2

lemma piece_sub_cube (b : Bool) (n : Fin 3 → ℤ) : piece b n ⊆ cube n := by
  cases b <;> exact fun x hx => hx.1

lemma mem_K {S : Finset (Bool × (Fin 3 → ℤ))} {x : P3} : x ∈ K S ↔ ∃ p ∈ S, x ∈ piece p.1 p.2 := by
  simp [K]

lemma sub_K {S : Finset (Bool × (Fin 3 → ℤ))} {p : Bool × (Fin 3 → ℤ)} (hp : p ∈ S) : piece p.1 p.2 ⊆ K S :=
  fun x hx => mem_K.2 ⟨p, hp, hx⟩

/-- A point strictly inside a cube lies in no other cube. -/
lemma eq_of_strict {n m : Fin 3 → ℤ} {x : P3} (hx : ∀ i, (n i : ℝ) < x i ∧ x i < n i + 1) (hm : x ∈ cube m) :
    m = n := by
  funext i
  obtain ⟨a, b⟩ := hx i; obtain ⟨c, d⟩ := hm i
  have h1 : (m i : ℝ) < ((n i + 1 : ℤ) : ℝ) := by push_cast; linarith
  have h2 : (n i : ℝ) < ((m i + 1 : ℤ) : ℝ) := by push_cast; linarith
  have h1' : m i < n i + 1 := by exact_mod_cast h1
  have h2' : n i < m i + 1 := by exact_mod_cast h2
  omega

/-- A short step from `q` towards `x` stays in a convex union. -/
lemma push {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) {q x : P3} (hq : q ∈ K S) (hx : x ∈ K S) :
    ∃ δ : ℝ, 0 < δ ∧ (∀ i, |δ * (x i - q i)| ≤ 1 / 8) ∧ q + δ • (x - q) ∈ K S := by
  set M : ℝ := 1 + |x 0 - q 0| + |x 1 - q 1| + |x 2 - q 2| with hM
  have hM1 : 1 ≤ M := by have := abs_nonneg (x 0 - q 0); have := abs_nonneg (x 1 - q 1); have := abs_nonneg (x 2 - q 2); linarith
  refine ⟨1 / (8 * M), by positivity, ?_, ?_⟩
  · intro i
    have hi : |x i - q i| ≤ M := by
      have := abs_nonneg (x 0 - q 0); have := abs_nonneg (x 1 - q 1); have := abs_nonneg (x 2 - q 2)
      fin_cases i <;> simp <;> linarith
    rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 1 / (8 * M))]
    rw [div_mul_eq_mul_div, one_mul, div_le_div_iff₀ (by positivity) (by norm_num)]
    nlinarith
  · apply hK.add_smul_sub_mem hq hx
    constructor
    · positivity
    · rw [div_le_one (by positivity)]; linarith

/-- If every short step from `q` towards `x` lands strictly inside cube `m` and can only lie in its piece `b`, then `S` holds
that piece. -/
lemma forced {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) {q x : P3} (hq : q ∈ K S) (hx : x ∈ K S)
    {m : Fin 3 → ℤ} {b : Bool}
    (hstrict : ∀ δ : ℝ, 0 < δ → (∀ i, |δ * (x i - q i)| ≤ 1 / 8) →
      (∀ i, (m i : ℝ) < q i + δ * (x i - q i) ∧ q i + δ * (x i - q i) < m i + 1) ∧
      ∀ b', q + δ • (x - q) ∈ piece b' m → b' = b) :
    (b, m) ∈ S := by
  obtain ⟨δ, hδ, hb, hz⟩ := push hK hq hx
  obtain ⟨hs, hside⟩ := hstrict δ hδ hb
  obtain ⟨p, hp, hzp⟩ := mem_K.1 hz
  have hs' : ∀ i, (m i : ℝ) < (q + δ • (x - q)) i ∧ (q + δ • (x - q)) i < m i + 1 := by
    intro i; simpa using hs i
  have h2 : p.2 = m := eq_of_strict hs' (piece_sub_cube _ _ hzp)
  have h1 : p.1 = b := hside p.1 (h2 ▸ hzp)
  have : p = (b, m) := Prod.ext h1 h2
  exact this ▸ hp

lemma abs_le' {a : ℝ} (h : |a| ≤ 1 / 8) : -(1 / 8) ≤ a ∧ a ≤ 1 / 8 := abs_le.1 h

/-- The main step: a convex union of at least two pieces holding a heptahedron holds its window. -/
theorem H_imp_W {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) (h2 : 2 ≤ S.card) {n : Fin 3 → ℤ}
    (hH : (true, n) ∈ S) : (false, n) ∈ S := by
  by_contra hW
  set c : ℝ := nsum n + 3 / 2
  -- (ii) the hexagon is on the boundary: everything lies below its plane
  set q : P3 := ![n 0 + 1 / 2, n 1 + 1 / 2, n 2 + 1 / 2]
  have hqH : q ∈ piece true n := by
    refine ⟨fun i => ?_, ?_⟩
    · fin_cases i <;> simp [q] <;> first | (constructor <;> linarith) | linarith | norm_num
    · simp [q, sig, nsum]; linarith
  have hq : q ∈ K S := sub_K hH hqH
  have hbound : ∀ x ∈ K S, sig x ≤ c := by
    intro x hx
    by_contra hgt; push Not at hgt
    apply hW
    refine forced hK hq hx (fun δ hδ hb => ⟨fun i => ?_, fun b' hb' => ?_⟩)
    · have := abs_le' (hb i); fin_cases i <;> simp [q] at this ⊢ <;> first | (constructor <;> linarith) | linarith | norm_num
    · cases b'
      · rfl
      · exfalso
        have h := hb'.2
        have e : sig (q + δ • (x - q)) = c + δ * (sig x - c) := by
          simp only [sig, q, c, nsum, Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]; simp; ring
        have hgt' : c < sig x := by simpa [sig] using hgt
        have hc : c = nsum n + 3 / 2 := rfl
        rw [e] at h; nlinarith [mul_pos hδ (sub_pos.2 hgt')]
  -- (iii) beyond the three triangles: the heptahedra of the cubes above would cross the plane
  have up : ∀ (i : Fin 3), ∀ x ∈ K S, x i ≤ n i + 1 := by
    intro i x hx
    by_contra hgt; push Not at hgt
    -- the point on the triangle face, and the cube beyond it
    set q' : P3 := fun j => if j = i then (n j : ℝ) + 1 else n j + 1 / 5
    set m : Fin 3 → ℤ := fun j => if j = i then n j + 1 else n j
    have hq'H : q' ∈ piece true n := by
      refine ⟨fun j => ?_, ?_⟩
      · by_cases hj : j = i <;> simp [q', hj] <;> norm_num
      · simp only [sig, nsum, q']; fin_cases i <;> simp <;> linarith
    have hin : (true, m) ∈ S := by
      refine forced hK (sub_K hH hq'H) hx (fun δ hδ hb => ⟨fun j => ?_, fun b' hb' => ?_⟩)
      · have := abs_le' (hb j)
        by_cases hj : j = i
        · subst hj; simp [q', m] at this ⊢; push_cast
          constructor
          · nlinarith [mul_pos hδ (by linarith : (0 : ℝ) < x j - (n j + 1))]
          · linarith
        · simp [q', m, hj] at this ⊢; constructor <;> linarith
      · cases b'
        · exfalso
          have h := hb'.2
          have hs : ∀ j, |δ * (x j - q' j)| ≤ 1 / 8 := hb
          have a0 := abs_le' (hs 0); have a1 := abs_le' (hs 1); have a2 := abs_le' (hs 2)
          simp only [sig, nsum, m, q', Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul] at h a0 a1 a2
          fin_cases i <;> simp at h a0 a1 a2 <;> push_cast at h <;> linarith
        · rfl
    -- the witness: the centre of that cube's hexagon lies above the plane
    have hw : (![m 0 + 1 / 2, m 1 + 1 / 2, m 2 + 1 / 2] : P3) ∈ piece true m := by
      refine ⟨fun j => ?_, ?_⟩
      · fin_cases j <;> simp <;> first | (constructor <;> linarith) | linarith | norm_num
      · simp [sig, nsum]; linarith
    have := hbound _ (sub_K hin hw)
    simp only [sig, c, nsum, m] at this
    fin_cases i <;> simp at this <;> push_cast at this <;> linarith
  -- (iv) beyond the three pentagons: the windows of the cubes below would cross the plane
  have down : ∀ (i : Fin 3), ∀ x ∈ K S, (n i : ℝ) ≤ x i := by
    intro i x hx
    by_contra hlt; push Not at hlt
    set q' : P3 := fun j => if j = i then (n j : ℝ) else n j + 1 / 2
    set m : Fin 3 → ℤ := fun j => if j = i then n j - 1 else n j
    have hq'H : q' ∈ piece true n := by
      refine ⟨fun j => ?_, ?_⟩
      · by_cases hj : j = i <;> simp [q', hj] <;> norm_num
      · simp only [sig, nsum, q']; fin_cases i <;> simp <;> linarith
    have hin : (false, m) ∈ S := by
      refine forced hK (sub_K hH hq'H) hx (fun δ hδ hb => ⟨fun j => ?_, fun b' hb' => ?_⟩)
      · have := abs_le' (hb j)
        by_cases hj : j = i
        · subst hj; simp [q', m] at this ⊢; push_cast
          constructor
          · linarith
          · nlinarith [mul_pos hδ (by linarith : (0 : ℝ) < n j - x j)]
        · simp [q', m, hj] at this ⊢; constructor <;> linarith
      · cases b'
        · rfl
        · exfalso
          have h := hb'.2
          have hs : ∀ j, |δ * (x j - q' j)| ≤ 1 / 8 := hb
          have a0 := abs_le' (hs 0); have a1 := abs_le' (hs 1); have a2 := abs_le' (hs 2)
          simp only [sig, nsum, m, q', Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul] at h a0 a1 a2
          fin_cases i <;> simp at h a0 a1 a2 <;> push_cast at h <;> linarith
    have hw : (![m 0 + 9 / 10, m 1 + 9 / 10, m 2 + 9 / 10] : P3) ∈ piece false m := by
      refine ⟨fun j => ?_, ?_⟩
      · fin_cases j <;> simp <;> first | (constructor <;> linarith) | linarith | norm_num
      · simp [sig, nsum]; linarith
    have := hbound _ (sub_K hin hw)
    simp only [sig, c, nsum, m] at this
    fin_cases i <;> simp at this <;> push_cast at this <;> linarith
  -- (v) so the union is the heptahedron alone, against two pieces
  obtain ⟨p, hp, hne⟩ := Finset.exists_mem_ne (by omega : 1 < S.card) (true, n)
  set w : P3 := fun j => if p.1 then (p.2 j : ℝ) + 1 / 5 else p.2 j + 4 / 5
  have hwp : w ∈ piece p.1 p.2 := by
    rcases p with ⟨b, m⟩
    cases b
    · refine ⟨fun j => ?_, ?_⟩
      · simp [w]; first | (constructor <;> linarith) | linarith | norm_num
      · simp [w, sig, nsum]; first | linarith | norm_num | (push_cast; linarith)
    · refine ⟨fun j => ?_, ?_⟩
      · simp [w]; first | (constructor <;> linarith) | linarith | norm_num
      · simp [w, sig, nsum]; first | linarith | norm_num | (push_cast; linarith)
  have hwK := sub_K hp hwp
  have hcube : w ∈ cube n := fun j => ⟨down j w hwK, up j w hwK⟩
  have hstr : ∀ j, (p.2 j : ℝ) < w j ∧ w j < p.2 j + 1 := by
    intro j; cases h : p.1 <;> simp [w, h] <;> first | (constructor <;> linarith) | linarith | norm_num
  have hn : n = p.2 := eq_of_strict hstr hcube
  rcases p with ⟨b, m⟩
  simp only at hn hstr hwp hne
  subst hn
  cases b
  · have := hbound w hwK
    simp [w, sig, c, nsum] at this; linarith
  · exact hne rfl

/-- The point reflection `x ↦ -x` maps the cut grid to itself, swapping heptahedra and windows. -/
def refl (p : Bool × (Fin 3 → ℤ)) : Bool × (Fin 3 → ℤ) := (!p.1, fun i => -p.2 i - 1)

lemma refl_refl (p : Bool × (Fin 3 → ℤ)) : refl (refl p) = p := by
  rcases p with ⟨b, n⟩; simp only [refl, Bool.not_not, Prod.mk.injEq, true_and]; funext i; ring

lemma refl_inj : Function.Injective refl := fun p q h => by rw [← refl_refl p, h, refl_refl]

lemma mem_piece_neg (b : Bool) (n : Fin 3 → ℤ) (x : P3) :
    -x ∈ piece (!b) (fun i => -n i - 1) ↔ x ∈ piece b n := by
  have hc : (-x ∈ cube (fun i => -n i - 1)) ↔ x ∈ cube n := by
    simp only [cube, Set.mem_setOf_eq, Pi.neg_apply]
    refine forall_congr' (fun i => ?_); push_cast
    constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith
  have hs : sig (-x) = -sig x := by simp [sig]; ring
  have hn : nsum (fun i => -n i - 1) = -nsum n - 3 := by simp [nsum]; ring
  cases b
  · simp only [piece, Bool.not_false, Set.mem_setOf_eq, hc, hs, hn]
    constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨h1, by linarith⟩
  · simp only [piece, Bool.not_true, Set.mem_setOf_eq, hc, hs, hn]
    constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨h1, by linarith⟩

lemma mem_K_image {S : Finset (Bool × (Fin 3 → ℤ))} (y : P3) : y ∈ K (S.image refl) ↔ -y ∈ K S := by
  simp only [mem_K, Finset.mem_image]
  constructor
  · rintro ⟨p, ⟨q, hq, rfl⟩, hy⟩
    refine ⟨q, hq, ?_⟩
    have := (mem_piece_neg (refl q).1 (refl q).2 y).2 hy
    rcases q with ⟨b, n⟩; simpa [refl, refl_refl] using this
  · rintro ⟨q, hq, hy⟩
    refine ⟨refl q, ⟨q, hq, rfl⟩, ?_⟩
    have := (mem_piece_neg q.1 q.2 (-y)).2 hy
    simpa [refl] using this

/-- The mirror step, by the point reflection of the grid. -/
theorem W_imp_H {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) (h2 : 2 ≤ S.card) {n : Fin 3 → ℤ}
    (hW : (false, n) ∈ S) : (true, n) ∈ S := by
  have hK' : Convex ℝ (K (S.image refl)) := by
    have : K (S.image refl) = -(K S) := by ext y; simp [mem_K_image]
    rw [this]; exact hK.neg
  have h2' : 2 ≤ (S.image refl).card := by rw [Finset.card_image_of_injective _ refl_inj]; exact h2
  have hin : (true, fun i => -n i - 1) ∈ S.image refl := Finset.mem_image.2 ⟨(false, n), hW, rfl⟩
  have := H_imp_W hK' h2' hin
  obtain ⟨q, hq, hqe⟩ := Finset.mem_image.1 this
  have : q = (true, n) := by
    have := congrArg refl hqe; rw [refl_refl] at this; rw [this]
    simp only [refl, Bool.not_false, Prod.mk.injEq, true_and]; funext i; ring
  exact this ▸ hq

lemma cube_eq (n : Fin 3 → ℤ) : cube n = piece true n ∪ piece false n := by
  ext x; simp only [piece, Set.mem_union, Set.mem_setOf_eq]
  constructor
  · intro h; rcases le_total (sig x) (nsum n + 3 / 2) with h' | h'
    · exact Or.inl ⟨h, h'⟩
    · exact Or.inr ⟨h, h'⟩
  · rintro (h | h) <;> exact h.1

theorem pair {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) (h2 : 2 ≤ S.card) (n : Fin 3 → ℤ) :
    (true, n) ∈ S ↔ (false, n) ∈ S :=
  ⟨H_imp_W hK h2, W_imp_H hK h2⟩

/-- So a convex union of at least two pieces is a union of whole cubes. -/
theorem union_eq {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) (h2 : 2 ≤ S.card) :
    K S = ⋃ n ∈ {n | (true, n) ∈ S}, cube n := by
  ext x; simp only [mem_K, Set.mem_iUnion, Set.mem_setOf_eq, exists_prop]
  constructor
  · rintro ⟨⟨b, n⟩, hp, hx⟩
    refine ⟨n, ?_, piece_sub_cube b n hx⟩
    cases b
    · exact (pair hK h2 n).2 hp
    · exact hp
  · rintro ⟨n, hn, hx⟩
    rw [cube_eq] at hx
    rcases hx with hx | hx
    · exact ⟨(true, n), hn, hx⟩
    · exact ⟨(false, n), (pair hK h2 n).1 hn, hx⟩

end DictoHeptahedra.Families
