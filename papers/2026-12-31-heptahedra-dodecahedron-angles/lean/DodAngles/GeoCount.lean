import DodAngles.GeoPD1
import DodAngles.GeoPD2
import DodAngles.GeoPD3
import DodAngles.GeoPD4
import DodAngles.Thm141Eps

/-! The link counts of a carrying pair as finsets, the uniqueness of the partner ray, and the two hypotheses of
`Thm142.small_Icount` that come from Theorem 14.1 (`card_rays_eps`, instances `a` and `b`). -/

namespace DodAngles.Cusp

open HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles ZPhi QuadraticAlgebra Finset

def lev3 (t : ℕ × ℕ × ℕ) : ℕ := t.1 + t.2.1 + t.2.2

def box3 (s : ℕ) : Finset (ℕ × ℕ × ℕ) := Icc 1 s ×ˢ Icc 1 s ×ˢ Icc 1 s

/-- A link of the cones `Tj`, `Ti` at levels `(s, s′)`. -/
def IsLink (Tj Ti : Tet) (s s' : ℕ) (p : (ℕ × ℕ × ℕ) × (ℕ × ℕ × ℕ)) : Prop :=
  pos3 p.1 ∧ pos3 p.2 ∧ Prim p.1 ∧ Prim p.2 ∧ lev3 p.1 = s ∧ lev3 p.2 = s' ∧
    sameDir (lin3n Tj p.1) (lin3n Ti p.2)

open Classical in
noncomputable def links (Tj Ti : Tet) (s s' : ℕ) : Finset ((ℕ × ℕ × ℕ) × (ℕ × ℕ × ℕ)) :=
  (box3 s ×ˢ box3 s').filter (IsLink Tj Ti s s')

noncomputable def lk (Tj Ti : Tet) (s s' : ℕ) : ℕ := (links Tj Ti s s').card

lemma mem_box3 {t : ℕ × ℕ × ℕ} {s : ℕ} (ht : pos3 t) (hs : lev3 t = s) : t ∈ box3 s := by
  obtain ⟨h1, h2, h3⟩ := ht
  unfold lev3 at hs
  simp only [box3, mem_product, mem_Icc]
  omega

lemma mem_links {Tj Ti : Tet} {s s' : ℕ} {p} : p ∈ links Tj Ti s s' ↔ IsLink Tj Ti s s' p := by
  classical
  unfold links
  rw [mem_filter]
  exact ⟨fun h => h.2, fun h => ⟨mem_product.mpr ⟨mem_box3 h.1 h.2.2.2.2.1, mem_box3 h.2.1 h.2.2.2.2.2.1⟩, h⟩⟩

/-- Two primitive positive triples with `n u = m u′`, `n, m ≠ 0`, are equal. -/
lemma same_ray {n m : ℤ} (hn : n ≠ 0) (hm : m ≠ 0) {u u' : ℕ × ℕ × ℕ} (hu : Prim u) (hu' : Prim u')
    (hpu : pos3 u) (hpu' : pos3 u') (h0 : n * u.1 = m * u'.1) (h1 : n * u.2.1 = m * u'.2.1)
    (h2 : n * u.2.2 = m * u'.2.2) : u = u' := by
  obtain ⟨l, e0, e1, e2⟩ := prim_mult (y0 := (u.1 : ℤ)) (y1 := u.2.1) (y2 := u.2.2) hn hu' h0 h1 h2
  obtain ⟨l', f0, f1, f2⟩ := prim_mult (y0 := (u'.1 : ℤ)) (y1 := u'.2.1) (y2 := u'.2.2) hm hu
    h0.symm h1.symm h2.symm
  obtain ⟨p1, p2, p3⟩ := hpu
  obtain ⟨q1, q2, q3⟩ := hpu'
  have hu1 : (1 : ℤ) ≤ u.1 := by exact_mod_cast p1
  have hq1 : (1 : ℤ) ≤ u'.1 := by exact_mod_cast q1
  have hll : l * l' = 1 := by
    have : (u.1 : ℤ) = (l * l') * u.1 := by
      calc (u.1 : ℤ) = l * u'.1 := e0
        _ = l * (l' * u.1) := by rw [f0]
        _ = (l * l') * u.1 := by ring
    have h' : ((l * l') - 1) * (u.1 : ℤ) = 0 := by linear_combination -this
    have := (mul_eq_zero.mp h').resolve_right (by omega)
    linarith
  have hl : l = 1 := by
    rcases Int.eq_one_or_neg_one_of_mul_eq_one hll with h | h
    · exact h
    · exfalso; rw [h] at e0; linarith
  rw [hl, one_mul] at e0 e1 e2
  obtain ⟨a, b, c⟩ := u
  obtain ⟨a', b', c'⟩ := u'
  simp only at e0 e1 e2 ⊢
  rw [Prod.mk.injEq, Prod.mk.injEq]
  exact ⟨by exact_mod_cast e0, by exact_mod_cast e1, by exact_mod_cast e2⟩

/-- **Uniqueness of the partner**: two positive primitive rays of one cone in one class are equal. -/
lemma partner_unique {W : C3} (hmW : ∀ t : ℕ × ℕ × ℕ, pos3 t → dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (mP W) ≠ 0)
    {T : Tet} (hT : corners T = W) {u u' : ℕ × ℕ × ℕ} (hpu : pos3 u) (hpu' : pos3 u') (hu : Prim u)
    (hu' : Prim u') (h : sameDir (lin3n T u) (lin3n T u')) : u = u' := by
  subst hT
  have hc := hmW u hpu
  have hc' := hmW u' hpu'
  have hT1 := TC_cone T u
  have hT2 := TC_cone T u'
  have hcr := cross_of_sameDir h
  have hR0 : zv3 (lin3n T u') ≠ (0, 0, 0) := by
    intro h0
    rw [h0, TC_zero] at hT2
    simp only [smul3, Prod.mk.injEq] at hT2
    exact mul_ne_zero hc' (by exact_mod_cast (by have := hpu'.1; omega : u'.1 ≠ 0)) hT2.1.symm
  obtain ⟨μ, ν, hν, hνμ⟩ := prop_of_cross hcr hR0
  have hμ : μ ≠ 0 := by
    intro hμ0
    rw [hμ0] at hνμ
    have hP0 : zv3 (lin3n T u) = (0, 0, 0) := by
      generalize zv3 (lin3n T u) = P at hνμ
      obtain ⟨p1, p2, p3⟩ := P
      simp only [smul3, zero_mul, Prod.mk.injEq] at hνμ
      obtain ⟨e1, e2, e3⟩ := hνμ
      simp only [Prod.mk.injEq]
      exact ⟨(mul_eq_zero.mp e1).resolve_left hν, (mul_eq_zero.mp e2).resolve_left hν,
        (mul_eq_zero.mp e3).resolve_left hν⟩
    rw [hP0, TC_zero] at hT1
    simp only [smul3, Prod.mk.injEq] at hT1
    exact mul_ne_zero hc (by exact_mod_cast (by have := hpu.1; omega : u.1 ≠ 0)) hT1.1.symm
  have key : smul3 (QuadraticAlgebra.norm ν) (TC (corners T) (zv3 (lin3n T u))) =
      smul3 (QuadraticAlgebra.norm μ) (TC (corners T) (zv3 (lin3n T u'))) := by
    rw [← TC_smul, hνμ, TC_smul]
  rw [hT1, hT2] at key
  simp only [smul3, Prod.mk.injEq] at key
  obtain ⟨k0, k1, k2⟩ := key
  have hNν : QuadraticAlgebra.norm ν ≠ 0 := fun h => hν (ZPhi.norm_eq_zero_iff.mp h)
  have hNμ : QuadraticAlgebra.norm μ ≠ 0 := fun h => hμ (ZPhi.norm_eq_zero_iff.mp h)
  exact same_ray (mul_ne_zero hNν hc) (mul_ne_zero hNμ hc') hu hu' hpu hpu'
    (by linear_combination k0) (by linear_combination k1) (by linear_combination k2)

/-- **`h1`**: Theorem 14.1 for the links, by the level of the first ray. -/
theorem lk_le_first {d : PairData} {Wj Wi : C3} {Dj Di : ℤ} (G : PairGeo d Wj Wi Dj Di) (hd : d.Cert)
    {Tj Ti : Tet} (hj : corners Tj = Wj) (hi : corners Ti = Wi) {ε : ℝ} (hε : 0 < ε) :
    ∃ C : ℝ, ∀ s s' : ℕ, 1 ≤ s → (lk Tj Ti s s' : ℝ) ≤ C * (s : ℝ) ^ (1 + ε) := by
  obtain ⟨C, hC⟩ := PairData.card_rays_eps d hd hε
  refine ⟨C, fun s s' hs => ?_⟩
  have hinj : Set.InjOn Prod.fst (links Tj Ti s s' : Set ((ℕ × ℕ × ℕ) × (ℕ × ℕ × ℕ))) := by
    intro p hp q hq hpq
    have hp' := mem_links.mp hp
    have hq' := mem_links.mp hq
    have hq7 : sameDir (lin3n Tj p.1) (lin3n Ti q.2) := by rw [hpq]; exact hq'.2.2.2.2.2.2
    have h2 : p.2 = q.2 := partner_unique G.hmi hi hp'.2.1 hq'.2.1 hp'.2.2.2.1 hq'.2.2.2.1
      (sd_trans (sd_symm hp'.2.2.2.2.2.2) hq7)
    exact Prod.ext hpq h2
  have hcard : lk Tj Ti s s' = ((links Tj Ti s s').image Prod.fst).card := (card_image_of_injOn hinj).symm
  rw [hcard]
  apply hC s s' hs
  intro t ht
  obtain ⟨p, hp, rfl⟩ := mem_image.mp ht
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := mem_links.mp hp
  obtain ⟨A, A', hc, hA, hA', o1, o2, l1, l2, r, -⟩ := link_ray G hj hi h1 h2 h3 h4 h7
  refine ⟨A, A', hc, hA, hA', o1, o2, ?_, ?_, r⟩
  · rw [← h5]; exact l1
  · rw [← h6]; exact l2

lemma lk_swap (Tj Ti : Tet) (s s' : ℕ) : lk Tj Ti s s' = lk Ti Tj s' s := by
  unfold lk
  rw [← card_image_of_injective _ Prod.swap_injective]
  congr 1
  ext p
  rw [mem_image, mem_links]
  constructor
  · rintro ⟨q, hq, rfl⟩
    obtain ⟨a, b, c, d, e, f, g⟩ := mem_links.mp hq
    exact ⟨b, a, d, c, f, e, sd_symm g⟩
  · rintro ⟨a, b, c, d, e, f, g⟩
    exact ⟨p.swap, mem_links.mpr ⟨b, a, d, c, f, e, sd_symm g⟩, Prod.swap_swap p⟩

/-- **`h1′`**: Theorem 14.1 for the links, by the level of the second ray (instance `b`). -/
theorem lk_le_second {d' : PairData} {Wj Wi : C3} {Dj Di : ℤ} (G' : PairGeo d' Wi Wj Di Dj) (hd' : d'.Cert)
    {Tj Ti : Tet} (hj : corners Tj = Wj) (hi : corners Ti = Wi) {ε : ℝ} (hε : 0 < ε) :
    ∃ C : ℝ, ∀ s s' : ℕ, 1 ≤ s' → (lk Tj Ti s s' : ℝ) ≤ C * (s' : ℝ) ^ (1 + ε) := by
  obtain ⟨C, hC⟩ := lk_le_first G' hd' hi hj hε
  exact ⟨C, fun s s' hs' => by rw [lk_swap]; exact hC s' s hs'⟩

end DodAngles.Cusp
