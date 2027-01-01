/-
The heptahedra of the deltahedra: a criterion for "the angle sum is not a rational multiple of π", and the edge data
of a solid all of whose faces are triangles (1 January 2027).

* `Place`: a real algebraic number `y` with a monic integer polynomial `m`, no integer relation of smaller degree, a
  purely imaginary number `ρ` with `ρ² = −D(y)`, and a place above 3: a field in which 3 = 0, with a root `γ` of `m`
  and a root `ι` of `X² = −D(γ)`. `Red z f`: `z = A(y) + ρ B(y)` and `f = A(γ) + ι B(γ)` for integer polynomials
  `A`, `B`. `Red` respects products and is single-valued (`Place.red_unique`): it is the residue map of the place.
* `Place.not_ratPi`: **the criterion.** If `M^k · e^{iS}` has a non-zero residue and 3 divides `M`, `k > 0`, then `S`
  is not a rational multiple of π. (If `S` were one, a power of `e^{iS}` would be 1, and a power of the residue would
  be the residue of a power of 3, which is 0.)
* `Place.red_zero_of_ratPi`: the control. For an angle sum that is a rational multiple of π every residue of
  `M^k · e^{iS}` is 0, so the criterion proves nothing for it.
* `isEdgeData_of_triangles`: the corner-face table of a solid with triangular faces gives the Dehn Canon's `IsEdgeData`:
  a point on a face is a weighted mean of the three corners of that face, with weights read from the three neighbouring
  faces.
* `dehnSet_equal_edges`: with edges of one length `ℓ` the Dehn invariant is `ℓ ⊗ S`, `S` the sum of the dihedral angles.

This is the paper's second proof of Proposition 5 (2 cos 2S is not an algebraic integer, its leading coefficient being a
power of 3) in the form of one place above 3. Uses DICTO's Dehn Canon (DICTOR-Master/dehn-canon-lean,
PALOMAR-2026-11-20-000003), vendored in `DehnCanon/`. With Claude (Anthropic).
-/
import DehnCanon.Dehn5Edges
import DehnCanon.Dehn5Fuji
import Mathlib.FieldTheory.IsAlgClosed.AlgebraicClosure

open scoped RealInnerProductSpace
open Polynomial Module DehnCanon.Library

namespace DeltaHepta

/-! ### The criterion -/

/-- A real algebraic number `y`, an imaginary root `ρ` of `X² = −D(y)`, and a place above 3 (see the header). -/
structure Place (m D : ℤ[X]) (y : ℝ) (ρ : ℂ) {F : Type} [Field F] (γ ι : F) : Prop where
  monic : m.Monic
  root : aeval y m = 0
  indep : ∀ R : ℤ[X], R.degree < m.degree → aeval y R = 0 → R = 0
  re : ρ.re = 0
  im : ρ.im ≠ 0
  sq : ρ ^ 2 = -((aeval y D : ℝ) : ℂ)
  root' : aeval γ m = 0
  sq' : ι ^ 2 = -aeval γ D
  three : (3 : F) = 0

/-- `z` lies in ℤ[y, ρ] and `f` is its residue. -/
def Red (y : ℝ) (ρ : ℂ) {F : Type} [Field F] (γ ι : F) (z : ℂ) (f : F) : Prop :=
  ∃ A B : ℤ[X], z = ((aeval y A : ℝ) : ℂ) + ρ * ((aeval y B : ℝ) : ℂ) ∧ f = aeval γ A + ι * aeval γ B

namespace Place

variable {m D : ℤ[X]} {y : ℝ} {ρ : ℂ} {F : Type} [Field F] {γ ι : F}

/-- An integer polynomial that vanishes at `y` vanishes at `γ`. -/
lemma aeval_zero (h : Place m D y ρ γ ι) {A : ℤ[X]} (hA : aeval y A = 0) : aeval γ A = 0 := by
  have e := modByMonic_add_div A m
  have hR : A %ₘ m = 0 := by
    refine h.indep _ (degree_modByMonic_lt A h.monic) ?_
    have := congrArg (aeval y) e
    rw [map_add, map_mul, h.root, zero_mul, add_zero, hA] at this
    exact this
  rw [hR, zero_add] at e
  rw [← e, map_mul, h.root', zero_mul]

/-- The residue is single-valued. -/
theorem red_unique (h : Place m D y ρ γ ι) {z : ℂ} {f f' : F} (hf : Red y ρ γ ι z f) (hf' : Red y ρ γ ι z f') :
    f = f' := by
  obtain ⟨A, B, e, rfl⟩ := hf
  obtain ⟨A', B', e', rfl⟩ := hf'
  rw [e] at e'
  have hi := congrArg Complex.im e'
  have hr := congrArg Complex.re e'
  simp only [Complex.add_im, Complex.add_re, Complex.mul_im, Complex.mul_re, Complex.ofReal_im, Complex.ofReal_re,
    h.re, mul_zero, zero_mul, zero_add, sub_zero, add_zero] at hi hr
  have hB : aeval y (B - B') = 0 := by rw [map_sub, mul_left_cancel₀ h.im hi, sub_self]
  have hA : aeval y (A - A') = 0 := by rw [map_sub, hr, sub_self]
  have kA := h.aeval_zero hA
  have kB := h.aeval_zero hB
  rw [map_sub, sub_eq_zero] at kA kB
  rw [kA, kB]

theorem red_mul (h : Place m D y ρ γ ι) {z w : ℂ} {f g : F} (hz : Red y ρ γ ι z f) (hw : Red y ρ γ ι w g) :
    Red y ρ γ ι (z * w) (f * g) := by
  obtain ⟨A, B, rfl, rfl⟩ := hz
  obtain ⟨A', B', rfl, rfl⟩ := hw
  refine ⟨A * A' - D * (B * B'), A * B' + B * A', ?_, ?_⟩
  · simp only [map_sub, map_add, map_mul]; push_cast
    linear_combination ((aeval y B : ℝ) : ℂ) * ((aeval y B' : ℝ) : ℂ) * h.sq
  · simp only [map_sub, map_add, map_mul]
    linear_combination (aeval γ B) * (aeval γ B') * h.sq'

theorem red_int (n : ℤ) : Red y ρ γ ι (n : ℂ) (n : F) := ⟨C n, 0, by simp, by simp⟩

theorem red_pow (h : Place m D y ρ γ ι) {z : ℂ} {f : F} (hz : Red y ρ γ ι z f) : ∀ k : ℕ, Red y ρ γ ι (z ^ k) (f ^ k)
  | 0 => by simpa using red_int (y := y) (ρ := ρ) (γ := γ) (ι := ι) 1
  | k + 1 => by rw [pow_succ, pow_succ]; exact h.red_mul (h.red_pow hz k) hz

/-- **The control.** If `S` is a rational multiple of π, 3 divides `M` and `k > 0`, every residue of `M^k · e^{iS}`
is 0. -/
theorem red_zero_of_ratPi (h : Place m D y ρ γ ι) {M : ℤ} (hM : (3 : ℤ) ∣ M) {k : ℕ} (hk : k ≠ 0) {S : ℝ} {f : F}
    (hS : S ∈ ratPi) (hf : Red y ρ γ ι ((M : ℂ) ^ k * Complex.exp (S * Complex.I)) f) : f = 0 := by
  obtain ⟨r, hr⟩ := (mem_ratPi_iff _).1 hS
  have hd : (r.den : ℝ) ≠ 0 := by exact_mod_cast r.den_nz
  have hr' : (r : ℝ) * r.den = r.num := by exact_mod_cast Rat.mul_den_eq_num r
  have h1 : Complex.exp (S * Complex.I) ^ (2 * r.den) = 1 := by
    rw [← Complex.exp_nat_mul, Complex.exp_eq_one_iff]
    refine ⟨r.num, ?_⟩
    have : ((2 * r.den : ℕ) : ℝ) * S = r.num * (2 * Real.pi) := by
      push_cast; linear_combination 2 * (r.den : ℝ) * hr + 2 * Real.pi * hr'
    have := congrArg (fun t : ℝ => (t : ℂ)) this
    push_cast at this ⊢
    linear_combination Complex.I * this
  have h2 := h.red_pow hf (2 * r.den)
  rw [mul_pow, h1, mul_one, ← pow_mul] at h2
  have h3 := h.red_pow (red_int (y := y) (ρ := ρ) (γ := γ) (ι := ι) M) (k * (2 * r.den))
  have h4 := h.red_unique h2 h3
  have hM0 : (M : F) = 0 := by
    obtain ⟨c, rfl⟩ := hM; push_cast; rw [h.three, zero_mul]
  have hne : k * (2 * r.den) ≠ 0 := by have := r.den_nz; positivity
  rw [hM0, zero_pow hne] at h4
  exact pow_eq_zero_iff (by have := r.den_nz; positivity) |>.1 h4

/-- **The criterion.** If 3 divides `M`, `k > 0` and `M^k · e^{iS}` has a residue that is not 0, then `S` is not a
rational multiple of π. -/
theorem not_ratPi (h : Place m D y ρ γ ι) {M : ℤ} (hM : (3 : ℤ) ∣ M) {k : ℕ} (hk : k ≠ 0) {S : ℝ} {f : F}
    (hf : Red y ρ γ ι ((M : ℂ) ^ k * Complex.exp (S * Complex.I)) f) (hne : f ≠ 0) : S ∉ ratPi :=
  fun hS => hne (h.red_zero_of_ratPi hM hk hS hf)

end Place

/-- `M e^{iθ}` for `θ = arccos c`, with the sine given: `M cos θ = A(y)`, `M i sin θ = ρ B(y)`. -/
lemma red_arccos {y : ℝ} {ρ : ℂ} {F : Type} [Field F] {γ ι : F} (M : ℤ) {c s t : ℝ} (hs : 0 ≤ s)
    (hcs : c ^ 2 + s ^ 2 = 1) (hρ : ρ = t * Complex.I) (A B : ℤ[X]) (hA : (M : ℝ) * c = aeval y A)
    (hB : (M : ℝ) * s = t * aeval y B) :
    Red y ρ γ ι ((M : ℂ) * Complex.exp (Real.arccos c * Complex.I)) (aeval γ A + ι * aeval γ B) := by
  refine ⟨A, B, ?_, rfl⟩
  have h1 : -1 ≤ c := by nlinarith [sq_nonneg s]
  have h2 : c ≤ 1 := by nlinarith [sq_nonneg s]
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Real.cos_arccos h1 h2, Real.sin_arccos,
    show 1 - c ^ 2 = s ^ 2 by linarith, Real.sqrt_sq hs, hρ]
  have hA' := congrArg (fun t : ℝ => (t : ℂ)) hA
  have hB' := congrArg (fun t : ℝ => (t : ℂ)) hB
  push_cast at hA' hB'
  linear_combination hA' + Complex.I * hB'

/-! ### Solids with triangular faces -/

section triangles

variable {nf nc ne : ℕ} {n : Fin nf → R3} {b : Fin nf → ℝ} {p : Fin nc → R3}

/-- A point of the solid on the face `i` is a weighted mean of the three corners of this face; the face `a s` passes
through the two corners other than `q s`. -/
lemma face_mean {i : Fin nf} {q : Fin 3 → Fin nc} {a : Fin 3 → Fin nf} (h0 : n i ≠ 0)
    (hi : ∀ s, ⟪n i, p (q s)⟫ = b i) (ht : ∀ s t, t ≠ s → ⟪n (a s), p (q t)⟫ = b (a s))
    (hl : ∀ s, ⟪n (a s), p (q s)⟫ < b (a s)) {x : R3} (hx : x ∈ sol n b) (hxi : ⟪n i, x⟫ = b i) :
    ∃ w : Fin 3 → ℝ, (∀ s, 0 ≤ w s) ∧ w 0 + w 1 + w 2 = 1 ∧ x = w 0 • p (q 0) + w 1 • p (q 1) + w 2 • p (q 2) := by
  have hfin : finrank ℝ (ℝ ∙ n i)ᗮ = 2 := by
    have : Fact (finrank ℝ R3 = 2 + 1) := ⟨by simp [R3]⟩
    exact Submodule.finrank_orthogonal_span_singleton h0
  have mem : ∀ v : R3, ⟪n i, v⟫ = 0 → v ∈ (ℝ ∙ n i)ᗮ := fun v hv => Submodule.mem_orthogonal_singleton_iff_inner_right.2 hv
  let V : Fin 2 → (ℝ ∙ n i)ᗮ := ![⟨p (q 1) - p (q 0), mem _ (by rw [inner_sub_right, hi, hi, sub_self])⟩,
    ⟨p (q 2) - p (q 0), mem _ (by rw [inner_sub_right, hi, hi, sub_self])⟩]
  have hV : LinearIndependent ℝ V := by
    rw [LinearIndependent.pair_iff]
    intro s t hst
    have e : s • (p (q 1) - p (q 0)) + t • (p (q 2) - p (q 0)) = 0 := congrArg Subtype.val hst
    have k1 := congrArg (fun v => ⟪n (a 1), v⟫) e
    have k2 := congrArg (fun v => ⟪n (a 2), v⟫) e
    simp only [inner_add_right, inner_smul_right, inner_sub_right, inner_zero_right] at k1 k2
    rw [ht 1 0 (by decide), ht 1 2 (by decide), sub_self, mul_zero, add_zero] at k1
    rw [ht 2 0 (by decide), ht 2 1 (by decide), sub_self, mul_zero, zero_add] at k2
    exact ⟨(mul_eq_zero.1 k1).resolve_right (sub_neg.2 (hl 1)).ne, (mul_eq_zero.1 k2).resolve_right (sub_neg.2 (hl 2)).ne⟩
  have hspan := hV.span_eq_top_of_card_eq_finrank (by rw [hfin]; rfl)
  have hxm : (⟨x - p (q 0), mem _ (by rw [inner_sub_right, hxi, hi, sub_self])⟩ : (ℝ ∙ n i)ᗮ) ∈
      Submodule.span ℝ (Set.range V) := hspan ▸ Submodule.mem_top
  have hr : Set.range V ⊆ {V 0, V 1} := by
    rintro _ ⟨i, rfl⟩
    fin_cases i
    · exact Or.inl rfl
    · exact Or.inr rfl
  replace hxm := Submodule.span_mono hr hxm
  rw [Submodule.mem_span_pair] at hxm
  obtain ⟨α, β, e⟩ := hxm
  have e : α • (p (q 1) - p (q 0)) + β • (p (q 2) - p (q 0)) = x - p (q 0) := congrArg Subtype.val e
  have k0 := congrArg (fun v => ⟪n (a 0), v⟫) e
  have k1 := congrArg (fun v => ⟪n (a 1), v⟫) e
  have k2 := congrArg (fun v => ⟪n (a 2), v⟫) e
  simp only [inner_add_right, inner_smul_right, inner_sub_right] at k0 k1 k2
  rw [ht 0 1 (by decide), ht 0 2 (by decide)] at k0
  rw [ht 1 0 (by decide), ht 1 2 (by decide)] at k1
  rw [ht 2 0 (by decide), ht 2 1 (by decide)] at k2
  have l0 := hl 0; have l1 := hl 1; have l2 := hl 2
  have x0 := hx (a 0); have x1 := hx (a 1); have x2 := hx (a 2)
  refine ⟨![1 - α - β, α, β], ?_, by show 1 - α - β + α + β = 1; ring, ?_⟩
  · intro s
    fin_cases s
    · show 0 ≤ 1 - α - β; by_contra hc; push Not at hc; nlinarith [mul_pos (neg_pos.2 hc) (sub_pos.2 l0)]
    · show 0 ≤ α; by_contra hc; push Not at hc; nlinarith [mul_pos (neg_pos.2 hc) (sub_pos.2 l1)]
    · show 0 ≤ β; by_contra hc; push Not at hc; nlinarith [mul_pos (neg_pos.2 hc) (sub_pos.2 l2)]
  · show x = (1 - α - β) • p (q 0) + α • p (q 1) + β • p (q 2)
    rw [← sub_eq_zero]; rw [← sub_eq_zero] at e; rw [← neg_eq_zero, ← e]; module

/-- **The edge data of a bounded solid with triangular faces, from its corner-face table `Z`.** `q i` are the three
corners of the face `i`, `a i s` the neighbour of `i` across the side opposite the corner `q i s`, `T k` three faces
through the corner `k`; `fi`, `fj`, `vk`, `vl` the faces and corners of the edges. All hypotheses but the first three
are statements about finite tables. -/
theorem isEdgeData_of_triangles (Z : Fin nf → Fin nc → Bool) (q : Fin nf → Fin 3 → Fin nc) (a : Fin nf → Fin 3 → Fin nf)
    (T : Fin nc → Fin 3 → Fin nf) (fi fj : Fin ne → Fin nf) (vk vl : Fin ne → Fin nc)
    (hb : Bornology.IsBounded (sol n b)) (ht : ∀ i k, Z i k = true → ⟪n i, p k⟫ = b i)
    (hl : ∀ i k, Z i k = false → ⟪n i, p k⟫ < b i)
    (hq : ∀ i s, Z i (q i s) = true) (ha : ∀ i s t, Z (a i s) (q i t) = !decide (t = s))
    (hm : ∀ i, ∃ k, Z i k = false)
    (hT : ∀ k, T k 0 ≠ T k 1 ∧ T k 0 ≠ T k 2 ∧ T k 1 ≠ T k 2 ∧ ∀ s, Z (T k s) k = true)
    (hlt : ∀ e, fi e < fj e) (hinj : ∀ e e', fi e = fi e' → fj e = fj e' → e = e')
    (he : ∀ e, Z (fi e) (vk e) = true ∧ Z (fi e) (vl e) = true ∧ Z (fj e) (vk e) = true ∧ Z (fj e) (vl e) = true)
    (ho : ∀ e m, m ≠ fi e → m ≠ fj e → Z m (vk e) = false ∨ Z m (vl e) = false)
    (hc : ∀ i j, i ≠ j → (∃ s, ∀ t, t ≠ s → Z j (q i t) = false) ∨
      (∃ s, Z j (q i s) = false ∧ ∃ e, ((i = fi e ∧ j = fj e) ∨ (i = fj e ∧ j = fi e)) ∧
        ((q i (s + 1) = vk e ∧ q i (s + 2) = vl e) ∨ (q i (s + 1) = vl e ∧ q i (s + 2) = vk e)))) :
    IsEdgeData n b p fi fj vk vl where
  bounded := hb
  corner_mem := fun k m => by
    cases h : Z m k
    · exact (hl m k h).le
    · exact (ht m k h).le
  corner_three := fun k => by
    obtain ⟨h1, h2, h3, h4⟩ := hT k
    exact ⟨_, _, _, h1, h2, h3, ht _ _ (h4 0), ht _ _ (h4 1), ht _ _ (h4 2)⟩
  faces_ne := fun e => (hlt e).ne
  faces_inj := fun e e' h => by
    rcases Set.pair_eq_pair_iff.1 h with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · exact hinj e e' h1 h2
    · have k := hlt e
      rw [h1, h2] at k
      exact absurd k (lt_asymm (hlt e'))
  tight := fun e => by
    obtain ⟨t1, t2, t3, t4⟩ := he e
    exact ⟨ht _ _ t1, ht _ _ t2, ht _ _ t3, ht _ _ t4⟩
  other := fun e m h1 h2 => (ho e m h1 h2).imp (hl _ _) (hl _ _)
  cover := fun x hx i j hij hi hj => by
    have hat : ∀ s t, t ≠ s → ⟪n (a i s), p (q i t)⟫ = b (a i s) := fun s t hts =>
      ht _ _ (by rw [ha]; simp [hts])
    have hal : ∀ s, ⟪n (a i s), p (q i s)⟫ < b (a i s) := fun s => hl _ _ (by rw [ha]; simp)
    have h0 : n i ≠ 0 := by
      intro h0
      obtain ⟨k, hk⟩ := hm i
      have h1 := hl i k hk
      have h2 := ht i _ (hq i 0)
      rw [h0, inner_zero_left] at h1 h2
      exact absurd h2 h1.ne
    obtain ⟨w, hw, hw1, hxw⟩ := face_mean h0 (fun s => ht _ _ (hq i s)) hat hal hx hi
    have hle : ∀ k, 0 ≤ b j - ⟪n j, p k⟫ := fun k => by
      cases h : Z j k
      · exact (sub_pos.2 (hl j k h)).le
      · exact (sub_eq_zero.2 (ht j k h).symm).ge
    have hsum : w 0 * (b j - ⟪n j, p (q i 0)⟫) + w 1 * (b j - ⟪n j, p (q i 1)⟫) + w 2 * (b j - ⟪n j, p (q i 2)⟫) = 0 := by
      rw [hxw] at hj
      simp only [inner_add_right, inner_smul_right] at hj
      linear_combination b j * hw1 - hj
    have g : ∀ s, 0 ≤ w s * (b j - ⟪n j, p (q i s)⟫) := fun s => mul_nonneg (hw s) (hle _)
    have hz : ∀ s, Z j (q i s) = false → w s = 0 := by
      intro s h
      have h1 : w s * (b j - ⟪n j, p (q i s)⟫) = 0 := by
        have g0 := g 0; have g1 := g 1; have g2 := g 2
        fin_cases s
        · show w 0 * (b j - ⟪n j, p (q i 0)⟫) = 0; linarith
        · show w 1 * (b j - ⟪n j, p (q i 1)⟫) = 0; linarith
        · show w 2 * (b j - ⟪n j, p (q i 2)⟫) = 0; linarith
      exact (mul_eq_zero.1 h1).resolve_right (sub_pos.2 (hl j _ h)).ne'
    have hw0 := hw 0; have hw1' := hw 1; have hw2 := hw 2
    rcases hc i j hij with ⟨s, h⟩ | ⟨s, h, e, hf, hv⟩
    · refine Or.inr ⟨q i s, ?_⟩
      fin_cases s
      · have z1 := hz 1 (h 1 (by decide)); have z2 := hz 2 (h 2 (by decide))
        have z0 : w 0 = 1 := by linarith
        show x = p (q i 0); rw [hxw, z0, z1, z2]; module
      · have z1 := hz 0 (h 0 (by decide)); have z2 := hz 2 (h 2 (by decide))
        have z0 : w 1 = 1 := by linarith
        show x = p (q i 1); rw [hxw, z0, z1, z2]; module
      · have z1 := hz 0 (h 0 (by decide)); have z2 := hz 1 (h 1 (by decide))
        have z0 : w 2 = 1 := by linarith
        show x = p (q i 2); rw [hxw, z0, z1, z2]; module
    · refine Or.inl ⟨e, ?_, ?_⟩
      · rcases hf with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · rfl
        · exact Set.pair_comm _ _
      · have hzs := hz s h
        have key : x ∈ segment ℝ (p (q i (s + 1))) (p (q i (s + 2))) := by
          refine ⟨w (s + 1), w (s + 2), hw _, hw _, ?_, ?_⟩
          · fin_cases s
            · change w 0 = 0 at hzs; show w 1 + w 2 = 1; linarith
            · change w 1 = 0 at hzs; show w 2 + w 0 = 1; linarith
            · change w 2 = 0 at hzs; show w 0 + w 1 = 1; linarith
          · fin_cases s
            · change w 0 = 0 at hzs; show w 1 • p (q i 1) + w 2 • p (q i 2) = x; rw [hxw, hzs]; module
            · change w 1 = 0 at hzs; show w 2 • p (q i 2) + w 0 • p (q i 0) = x; rw [hxw, hzs]; module
            · change w 2 = 0 at hzs; show w 0 • p (q i 0) + w 1 • p (q i 1) = x; rw [hxw, hzs]; module
        rcases hv with ⟨h1, h2⟩ | ⟨h1, h2⟩
        · rw [← h1, ← h2]; exact key
        · rw [← h1, ← h2, segment_symm]; exact key

/-- **The Dehn invariant of a solid with edges of one length** `ℓ` and face normals of one length: `ℓ ⊗ S`, with `S` the
sum of the dihedral angles `arccos (c e)` over the edges. -/
theorem dehnSet_equal_edges [Nonempty (Fin nf)] {fi fj : Fin ne → Fin nf} {vk vl : Fin ne → Fin nc} (h : IsEdgeData n b p fi fj vk vl)
    {ℓ M : ℝ} {c : Fin ne → ℝ} (hM : 0 < M) (hd : ∀ e, dist (p (vk e)) (p (vl e)) = ℓ) (hN : ∀ f, ⟪n f, n f⟫ = M)
    (hg : ∀ e, ⟪n (fi e), n (fj e)⟫ = -(M * c e)) (hc : ∀ e, c e ^ 2 < 1) :
    dehnSet (sol n b) = edgeTerm ℓ (∑ e, Real.arccos (c e)) := by
  have hadd : edgeTerm ℓ (∑ e, Real.arccos (c e)) = ∑ e, edgeTerm ℓ (Real.arccos (c e)) :=
    map_sum (AddMonoidHom.mk' (edgeTerm ℓ) (edgeTerm_angle_add ℓ)) _ _
  rw [h.dehnSet_eq, hadd]
  refine Finset.sum_congr rfl fun e _ => ?_
  have hne : M * M ≠ (M * c e) ^ 2 := by
    intro h0
    have h1 : M ^ 2 * (1 - c e ^ 2) = 0 := by linear_combination h0
    rcases mul_eq_zero.1 h1 with h2 | h2
    · exact (pow_pos hM 2).ne' h2
    · linarith [hc e]
  rw [hd, theta_pair_of_gram n rfl hM (hN _) (hN _) (hg e) hne, Real.sqrt_mul_self hM.le,
    mul_div_cancel_left₀ _ hM.ne']
  rfl

end triangles

end DeltaHepta
