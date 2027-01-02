import DodAngles.GDLow2

/-! # Children of a linear position -/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles.GDec

/-- A linear position. -/
structure LinP where
  H : Tet
  C : Tet
  D : Tet
  isB : Bool
  sin : Bool
  sout : Bool
  hH : H ∈ halfG
  hD : D ∈ fullG
  hHC : ∀ a b c : ℕ, lin3n H (b, a, c) = lin3n C (a, b, c)
  hid : ∀ t, AnDef.W t → lin3n D (pm sout (mp isB t)) = GoldenA.zvMulZP (0, 3) (lin3n C (pm sin t))

/-- The triples counted by `A(n)` (or `B(n)`). -/
def Afin (isB : Bool) (n : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (AnDef.box n).filter (fun t => AnDef.W t ∧ AnDef.pres n t ∧ AnDef.pres n (pp isB t))

noncomputable def LinP.child (P : LinP) (n : ℕ) (t : ℕ × ℕ × ℕ) : Tet × ℕ × ℕ × ℕ := (P.H, sw01 (rep n (pm P.sin t)))
noncomputable def LinP.wit (P : LinP) (n : ℕ) (t : ℕ × ℕ × ℕ) : Tet × ℕ × ℕ × ℕ :=
  (P.D, rep n (pm P.sout (pp P.isB t)))

lemma zv_smul_ne {k : ℕ} (hk : 0 < k) {v : ZV} (hv : v ≠ zvZero) : zvZsmul k v ≠ zvZero := by
  intro h
  apply hv
  obtain ⟨⟨a, b⟩, ⟨c, d⟩, ⟨e, f⟩⟩ := v
  simp only [zvZsmul, zpZsmul, zvZero, Prod.mk.injEq, mul_eq_zero, Nat.cast_eq_zero] at h ⊢
  omega

lemma ne_of_kmul {T : Tet} {k : ℕ} {t : ℕ × ℕ × ℕ} (h : lin3n T (kmul k t) ≠ zvZero) : lin3n T t ≠ zvZero := by
  intro h0; apply h; rw [lin_kmul, h0]; simp [zvZsmul, zpZsmul, zvZero]

lemma IT_ne {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (h : x ∈ IT n) : lin3n x.1 x.2 ≠ zvZero := covL_ne (IT_covL h)

lemma pos_pm (b : Bool) {t : ℕ × ℕ × ℕ} (h1 : 1 ≤ t.1) (h2 : 1 ≤ t.2.1) (h3 : 1 ≤ t.2.2) :
    1 ≤ (pm b t).1 ∧ 1 ≤ (pm b t).2.1 ∧ 1 ≤ (pm b t).2.2 := by
  cases b
  · exact ⟨h1, h2, h3⟩
  · exact ⟨h1, h3, h2⟩

theorem LinP.facts (P : LinP) {n : ℕ} (hn : 1 ≤ n) {t : ℕ × ℕ × ℕ} (ht : t ∈ Afin P.isB n) :
    P.child n t ∈ halfG.toFinset ×ˢ (posNC n \ mirNC n) ∧ P.wit n t ∈ fullG.toFinset ×ˢ posNC n ∧
      keyI (P.child n t) = keyI (P.wit n t) := by
  obtain ⟨-, hw, hpt, hpp⟩ := mem_filter.mp ht
  have hw' := hw
  obtain ⟨w1, w3, wcb, wg⟩ := hw'
  -- the source
  obtain ⟨s1, s2, s3⟩ := pos_pm P.sin w1 (by omega : 1 ≤ t.2.1) w3
  have sg : Nat.gcd (pm P.sin t).1 (Nat.gcd (pm P.sin t).2.1 (pm P.sin t).2.2) = 1 := by rw [gcd3_pm]; exact wg
  obtain ⟨k, hk, hr, hmem⟩ := rep_spec (exists_mul hn s1 s2 s3 sg ((pres_pm _ _ _).mpr hpt))
  -- the partner
  obtain ⟨hme, hg, p1, p2, p3, pg⟩ := prim_facts (mp P.isB t) (mp_pos _ t hw).1 (mp_pos _ t hw).2.1
    (mp_pos _ t hw).2.2
  rw [← pp_eq _ t hw] at hme p1 p2 p3 pg
  obtain ⟨q1, q2, q3⟩ := pos_pm P.sout p1 p2 p3
  have qg : Nat.gcd (pm P.sout (pp P.isB t)).1 (Nat.gcd (pm P.sout (pp P.isB t)).2.1 (pm P.sout (pp P.isB t)).2.2) = 1 := by
    rw [gcd3_pm]; exact pg
  obtain ⟨k', hk', hr', hmem'⟩ := rep_spec (exists_mul hn q1 q2 q3 qg ((pres_pm _ _ _).mpr hpp))
  have hc : P.child n t ∈ halfG.toFinset ×ˢ (posNC n \ mirNC n) := by
    refine mem_product.mpr ⟨List.mem_toFinset.mpr P.hH, mem_sdiff.mpr ⟨posNC_sw01 hmem, fun hm => ?_⟩⟩
    have hm2 := (mem_filter.mp hm).2
    simp only [LinP.child] at hm2
    rw [hr] at hm2
    simp only [sw01, kmul] at hm2
    have := Nat.eq_of_mul_eq_mul_left hk hm2
    cases h : P.sin <;> simp only [h, pm, sw23, Bool.false_eq_true, if_false, if_true] at this <;> omega
  have hwit : P.wit n t ∈ fullG.toFinset ×ˢ posNC n := by
    rw [LinP.wit, mem_product]
    exact ⟨List.mem_toFinset.mpr P.hD, hmem'⟩
  refine ⟨hc, hwit, ?_⟩
  have hcI : P.child n t ∈ IT n := by unfold IT; exact mem_union_right _ hc
  have hwI : P.wit n t ∈ IT n := by unfold IT; exact mem_union_left _ hwit
  have nc := IT_ne hcI
  have nw := IT_ne hwI
  simp only [LinP.child, LinP.wit] at nc nw
  -- the key of the child
  have ec : lin3n P.H (sw01 (rep n (pm P.sin t))) = lin3n P.C (kmul k (pm P.sin t)) := by
    rw [hr]; exact P.hHC _ _ _
  rw [ec] at nc
  have kc : keyI (P.child n t) = dirKey (lin3n P.C (pm P.sin t)) := by
    simp only [keyI, LinP.child]; rw [ec, key_kmul _ hk _ nc]
  -- the key of the witness
  rw [hr'] at nw
  have kw : keyI (P.wit n t) = dirKey (lin3n P.D (pm P.sout (pp P.isB t))) := by
    simp only [keyI, LinP.wit]; rw [hr', key_kmul _ hk' _ nw]
  have nD := ne_of_kmul nw
  have eD : lin3n P.D (pm P.sout (mp P.isB t)) = lin3n P.D (kmul (cont (mp P.isB t)) (pm P.sout (pp P.isB t))) := by
    conv_lhs => rw [hme]
    rw [pm_kmul]
  have nD' : lin3n P.D (kmul (cont (mp P.isB t)) (pm P.sout (pp P.isB t))) ≠ zvZero := by
    rw [lin_kmul]; exact zv_smul_ne hg nD
  have k1 := key_kmul _ hg _ nD'
  rw [← eD, P.hid t hw] at k1
  rw [kc, kw, ← k1]
  exact (key_golden (d := 3) (v := lin3n P.C (pm P.sin t)) (by norm_num) (by norm_num) (ne_of_kmul nc)).symm

lemma pm_inj (b : Bool) {t t' : ℕ × ℕ × ℕ} (h : pm b t = pm b t') : t = t' := by
  obtain ⟨x, y, z⟩ := t
  obtain ⟨x', y', z'⟩ := t'
  cases b <;> simp only [pm, sw23, Prod.mk.injEq, Bool.false_eq_true, if_false, if_true] at h ⊢ <;> tauto

lemma rep_src {n : ℕ} (hn : 1 ≤ n) {isB : Bool} (b : Bool) {t : ℕ × ℕ × ℕ} (ht : t ∈ Afin isB n) :
    ∃ k, 0 < k ∧ rep n (pm b t) = kmul k (pm b t) ∧ Nat.gcd (pm b t).1 (Nat.gcd (pm b t).2.1 (pm b t).2.2) = 1 := by
  obtain ⟨-, hw, hpt, -⟩ := mem_filter.mp ht
  obtain ⟨w1, w3, wcb, wg⟩ := hw
  obtain ⟨s1, s2, s3⟩ := pos_pm b w1 (by omega : 1 ≤ t.2.1) w3
  have sg : Nat.gcd (pm b t).1 (Nat.gcd (pm b t).2.1 (pm b t).2.2) = 1 := by rw [gcd3_pm]; exact wg
  obtain ⟨k, hk, hr, -⟩ := rep_spec (exists_mul hn s1 s2 s3 sg ((pres_pm _ _ _).mpr hpt))
  exact ⟨k, hk, hr, sg⟩

theorem LinP.inj (P : LinP) {n : ℕ} (hn : 1 ≤ n) : Set.InjOn (P.child n) (Afin P.isB n) := by
  intro t ht t' ht' h
  simp only [LinP.child, Prod.mk.injEq] at h
  have h2 : rep n (pm P.sin t) = rep n (pm P.sin t') := by
    have := congrArg sw01 h.2
    simpa [sw01] using this
  obtain ⟨k, hk, hr, hg⟩ := rep_src hn P.sin ht
  obtain ⟨k', hk', hr', hg'⟩ := rep_src hn P.sin ht'
  rw [hr, hr'] at h2
  exact pm_inj _ (kmul_inj hk hg hg' h2)


lemma Acnt_eq (n : ℕ) : AnDef.Acnt n = (Afin false n).card := by
  unfold AnDef.Acnt Afin
  rw [Finset.sum_boole]
  simp [pp]

lemma Bcnt_eq (n : ℕ) : BnDef.Bcnt n = (Afin true n).card := by
  unfold BnDef.Bcnt Afin
  rw [Finset.sum_boole]
  simp [pp]

/-- The half-cone listing of a cone exchanges its first two corners. -/
lemma swapH_lin (C : Tet) (a b c : ℕ) : lin3n (C.2.1, C.1, C.2.2) (b, a, c) = lin3n C (a, b, c) := by
  simp only [lin3n, lin, zvAdd, zvZsmul, zpAdd, zpZsmul]
  refine Prod.ext (Prod.ext ?_ ?_) (Prod.ext (Prod.ext ?_ ?_) (Prod.ext ?_ ?_)) <;> simp only <;> ring

end DodAngles.GDec
