import DodAngles.GDCls1

/-! # GoldenDecomp, upper bound, G2 (part): the converse of the linear and plane children

* `LinP.hidZ`, `PlaneP.hidZ`: the golden and plane identities for all integer triples (from three, resp. two, points);
* `pos_of_sd`: an integer triple proportional to a positive listed triple, in the same direction, is positive;
* **`lin_conv`**: a listed triple of the half cone `H` of a linear position in the class of a listed triple of its
  full cone `D` has a child (a triple counted by `A(n)` or `B(n)`) in the same class;
* **`plane_conv`**: a listed triple of the cone `D` of a plane position in the class of a listed axis vector of its
  axis cone has a plane child in the same class.

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

def castT (t : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ := ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ))

lemma lin_cast (T : Tet) (t : ℕ × ℕ × ℕ) : lin3n T t = linz T (castT t).1 (castT t).2.1 (castT t).2.2 := rfl

def Mz (isB : Bool) (x : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ :=
  if isB then (4 * x.1 + 10 * x.2.2, x.1 + 3 * x.2.1 - 2 * x.2.2, 3 * x.2.1 - 3 * x.2.2)
  else (3 * x.1 + 10 * x.2.2, 3 * x.2.1 - 3 * x.2.2, 3 * x.2.1 - 2 * x.2.2)

def pmz (b : Bool) (x : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ := if b then (x.1, x.2.2, x.2.1) else x

lemma pm_cast (b : Bool) (t : ℕ × ℕ × ℕ) : castT (pm b t) = pmz b (castT t) := by cases b <;> rfl

lemma pm_pm (b : Bool) (t : ℕ × ℕ × ℕ) : pm b (pm b t) = t := by cases b <;> rfl

lemma mp_cast (isB : Bool) (t : ℕ × ℕ × ℕ) (hw : AnDef.W t) : castT (mp isB t) = Mz isB (castT t) := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨h1, h3, hcb, -⟩ := hw
  simp only at h1 h3 hcb
  cases isB
  · simp only [castT, mp, Construction.mapA, Mz, Bool.false_eq_true, if_false, Prod.mk.injEq]
    refine ⟨by push_cast; ring, ?_, ?_⟩
    · push_cast [Nat.cast_sub (by omega : 3 * c ≤ 3 * b)]; ring
    · push_cast [Nat.cast_sub (by omega : 2 * c ≤ 3 * b)]; ring
  · simp only [castT, mp, mapB, Mz, if_true, Prod.mk.injEq]
    refine ⟨by push_cast; ring, ?_, ?_⟩
    · push_cast [Nat.cast_sub (by omega : 2 * c ≤ a + 3 * b)]; ring
    · push_cast [Nat.cast_sub (by omega : 3 * c ≤ 3 * b)]; ring

/-- A linear function of `x` is fixed by its values at `(1,2,1), (2,2,1), (1,3,1)`. -/
lemma linz_three (T : Tet) (x : ℤ × ℤ × ℤ) :
    linz T x.1 x.2.1 x.2.2 = zvAdd (zvAdd (zvZsmul (-x.1 - x.2.1 + 4 * x.2.2) (linz T 1 2 1))
      (zvZsmul (x.1 - x.2.2) (linz T 2 2 1))) (zvZsmul (x.2.1 - 2 * x.2.2) (linz T 1 3 1)) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨x1, x2, x3⟩ := x
  simp only [linz, zvAdd, zvZsmul, zpAdd, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

/-- The image Tet of a linear map followed by `linz`. -/
def imT (T : Tet) (f : ℤ × ℤ × ℤ → ℤ × ℤ × ℤ) : Tet :=
  (linz T (f (1, 0, 0)).1 (f (1, 0, 0)).2.1 (f (1, 0, 0)).2.2,
   linz T (f (0, 1, 0)).1 (f (0, 1, 0)).2.1 (f (0, 1, 0)).2.2,
   linz T (f (0, 0, 1)).1 (f (0, 0, 1)).2.1 (f (0, 0, 1)).2.2)

lemma linz_imT_M (T : Tet) (b isB : Bool) (x : ℤ × ℤ × ℤ) :
    linz T (pmz b (Mz isB x)).1 (pmz b (Mz isB x)).2.1 (pmz b (Mz isB x)).2.2 =
      linz (imT T (fun y => pmz b (Mz isB y))) x.1 x.2.1 x.2.2 := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨x1, x2, x3⟩ := x
  cases b <;> cases isB <;>
    simp only [imT, pmz, Mz, linz, zvAdd, zvZsmul, zpAdd, zpZsmul, Bool.false_eq_true, if_true, if_false,
      Prod.mk.injEq] <;> refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma linz_imT_G (T : Tet) (b : Bool) (x : ℤ × ℤ × ℤ) :
    GoldenA.zvMulZP (0, 3) (linz T (pmz b x).1 (pmz b x).2.1 (pmz b x).2.2) =
      linz (GoldenA.zvMulZP (0, 3) (imT T (pmz b)).1, GoldenA.zvMulZP (0, 3) (imT T (pmz b)).2.1,
        GoldenA.zvMulZP (0, 3) (imT T (pmz b)).2.2) x.1 x.2.1 x.2.2 := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨x1, x2, x3⟩ := x
  cases b <;>
    simp only [imT, pmz, GoldenA.zvMulZP, linz, zvAdd, zvZsmul, zpAdd, zpZsmul, zpMul, Bool.false_eq_true, if_true,
      if_false, Prod.mk.injEq] <;> refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

/-- **The golden identity for all integer triples.** -/
theorem LinP.hidZ (P : LinP) (x : ℤ × ℤ × ℤ) :
    linz P.D (pmz P.sout (Mz P.isB x)).1 (pmz P.sout (Mz P.isB x)).2.1 (pmz P.sout (Mz P.isB x)).2.2 =
      GoldenA.zvMulZP (0, 3) (linz P.C (pmz P.sin x).1 (pmz P.sin x).2.1 (pmz P.sin x).2.2) := by
  rw [linz_imT_M, linz_imT_G]
  have pt : ∀ w : ℕ × ℕ × ℕ, AnDef.W w →
      linz (imT P.D (fun y => pmz P.sout (Mz P.isB y))) (castT w).1 (castT w).2.1 (castT w).2.2 =
      linz (GoldenA.zvMulZP (0, 3) (imT P.C (pmz P.sin)).1, GoldenA.zvMulZP (0, 3) (imT P.C (pmz P.sin)).2.1,
        GoldenA.zvMulZP (0, 3) (imT P.C (pmz P.sin)).2.2) (castT w).1 (castT w).2.1 (castT w).2.2 := by
    intro w hw
    rw [← linz_imT_M, ← linz_imT_G, ← mp_cast _ _ hw, ← pm_cast, ← pm_cast, ← lin_cast, ← lin_cast]
    exact P.hid w hw
  have w1 := pt (1, 2, 1) ⟨le_refl _, le_refl _, by norm_num, by norm_num⟩
  have w2 := pt (2, 2, 1) ⟨by norm_num, le_refl _, by norm_num, by norm_num⟩
  have w3 := pt (1, 3, 1) ⟨le_refl _, le_refl _, by norm_num, by norm_num⟩
  simp only [castT, Nat.cast_ofNat, Nat.cast_one] at w1 w2 w3
  rw [linz_three _ x, linz_three (GoldenA.zvMulZP (0, 3) (imT P.C (pmz P.sin)).1, _, _) x, w1, w2, w3]

lemma linz_smul (T : Tet) (k : ℤ) (x y w : ℤ) : zvZsmul k (linz T x y w) = linz T (k * x) (k * y) (k * w) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  simp only [linz, zvAdd, zvZsmul, zpAdd, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

/-- **Positivity.** An integer triple proportional to a positive listed triple, with its point in the same direction,
has positive entries. -/
theorem pos_of_sd {D : Tet} {u : ℕ × ℕ × ℕ} (h1 : 1 ≤ u.1) (h2 : 1 ≤ u.2.1) (h3 : 1 ≤ u.2.2) {z : ℤ × ℤ × ℤ}
    (hc : crossZ u z = (0, 0, 0)) (hne : lin3n D u ≠ zvZero) (hs : sameDir (lin3n D u) (linz D z.1 z.2.1 z.2.2)) :
    0 < z.1 ∧ 0 < z.2.1 ∧ 0 < z.2.2 := by
  obtain ⟨t, ht, e1, e2, e3⟩ := (sameDir_iff_par hne).mp hs
  obtain ⟨u1, u2, u3⟩ := u
  obtain ⟨z1, z2, z3⟩ := z
  simp only [crossZ, Prod.mk.injEq] at hc
  simp only at h1 h2 h3 e1 e2 e3 ⊢
  obtain ⟨c1, c2, c3⟩ := hc
  have hid : zvZsmul (u1 : ℤ) (linz D z1 z2 z3) = zvZsmul z1 (lin3n D (u1, u2, u3)) := by
    rw [linz_smul, lin_cast, linz_smul]
    simp only [castT]
    congr 1 <;> [ring; (linear_combination c3); (linear_combination -c2)]
  have hev := congrArg (fun V : ZV => (ev V.1, ev V.2.1, ev V.2.2)) hid
  simp only [zvZsmul, ev_zsmul, Prod.mk.injEq] at hev
  obtain ⟨f1, f2, f3⟩ := hev
  rw [e1] at f1
  rw [e2] at f2
  rw [e3] at f3
  have hz1 : (z1 : ℝ) = u1 * t := by
    by_contra hz
    have hz' : (u1 : ℝ) * t - z1 ≠ 0 := fun h => hz (by linarith)
    apply hne
    rw [zv_eq_zero_iff]
    refine ⟨?_, ?_, ?_⟩
    · have : ((u1 : ℝ) * t - z1) * ev (lin3n D (u1, u2, u3)).1 = 0 := by linear_combination f1
      exact (mul_eq_zero.mp this).resolve_left hz'
    · have : ((u1 : ℝ) * t - z1) * ev (lin3n D (u1, u2, u3)).2.1 = 0 := by linear_combination f2
      exact (mul_eq_zero.mp this).resolve_left hz'
    · have : ((u1 : ℝ) * t - z1) * ev (lin3n D (u1, u2, u3)).2.2 = 0 := by linear_combination f3
      exact (mul_eq_zero.mp this).resolve_left hz'
  have hu1 : (1 : ℝ) ≤ u1 := by exact_mod_cast h1
  have p1 : (0 : ℝ) < z1 := by rw [hz1]; positivity
  have p1' : 0 < z1 := by exact_mod_cast p1
  have hu1' : (1 : ℤ) ≤ u1 := by exact_mod_cast h1
  have hu2' : (1 : ℤ) ≤ u2 := by exact_mod_cast h2
  have hu3' : (1 : ℤ) ≤ u3 := by exact_mod_cast h3
  refine ⟨p1', ?_, ?_⟩
  · have : (u1 : ℤ) * z2 = z1 * u2 := by linear_combination c3
    nlinarith
  · have : (u1 : ℤ) * z3 = z1 * u3 := by linear_combination -c2
    nlinarith

/-! ## Primitive triples -/

lemma pres_prim {n : ℕ} (hn : 1 ≤ n) {t : ℕ × ℕ × ℕ} (ht : t ∈ posNC n) : AnDef.pres n (prim t) := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨h1, h2, h3, hnc⟩ := mem_posNC_mk.mp ht
  obtain ⟨he, hc, -, -, -, hg⟩ := prim_facts (a, b, c) h1 h2 h3
  generalize prim (a, b, c) = P at he hg ⊢
  obtain ⟨p1, p2, p3⟩ := P
  simp only at hg
  have hm : (cont (a, b, c) * p1, cont (a, b, c) * p2, cont (a, b, c) * p3) ∈ wcoef n := by
    rw [wcoef_iff]; simp only [kmul, Prod.mk.injEq] at he; rw [← he.1, ← he.2.1, ← he.2.2]; exact hnc
  exact (AnDef.pres_iff n p1 p2 p3).mpr ((presence hn hg).mp ⟨_, hc, hm⟩)

lemma lev_kmul_eq {a b : ℕ × ℕ × ℕ} (hc : crossN a b = (0, 0, 0)) : kmul (lev b) a = kmul (lev a) b := by
  obtain ⟨a1, a2, a3⟩ := a
  obtain ⟨b1, b2, b3⟩ := b
  simp only [crossN, Prod.mk.injEq] at hc
  obtain ⟨c1, c2, c3⟩ := hc
  simp only [kmul, lev, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_⟩ <;> zify <;> [linear_combination c3 - c2; linear_combination -c3 + c1;
    linear_combination c2 - c1]

lemma prim_eq_of_cross {a b : ℕ × ℕ × ℕ} (ha1 : 1 ≤ a.1) (ha2 : 1 ≤ a.2.1) (ha3 : 1 ≤ a.2.2) (hb1 : 1 ≤ b.1)
    (hb2 : 1 ≤ b.2.1) (hb3 : 1 ≤ b.2.2) (hc : crossN a b = (0, 0, 0)) : prim a = prim b := by
  obtain ⟨ea, ca, -, -, -, ga⟩ := prim_facts a ha1 ha2 ha3
  obtain ⟨eb, cb, -, -, -, gb⟩ := prim_facts b hb1 hb2 hb3
  have h0 := lev_kmul_eq hc
  have h : kmul (lev b) (kmul (cont a) (prim a)) = kmul (lev a) (kmul (cont b) (prim b)) := by
    rw [← ea, ← eb]; exact h0
  have k1 : ∀ x y : ℕ, ∀ t : ℕ × ℕ × ℕ, kmul x (kmul y t) = kmul (x * y) t := by
    intro x y t; simp only [kmul]; ring_nf
  rw [k1, k1] at h
  refine kmul_inj ?_ ga gb h
  have : 0 < lev b := by unfold lev; omega
  exact Nat.mul_pos this ca

lemma prim_pm (b : Bool) (t : ℕ × ℕ × ℕ) : prim (pm b t) = pm b (prim t) := by
  have hc : cont (pm b t) = cont t := gcd3_pm b t
  cases b
  · rfl
  · simp only [prim, hc]; rfl

lemma prim_of_gcd {t : ℕ × ℕ × ℕ} (h : Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1) : prim t = t := by
  have : cont t = 1 := h
  simp only [prim, this, Nat.div_one]

lemma posNC_le {n : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ posNC n) : t.1 + t.2.1 + t.2.2 ≤ 2 * n + 4 := by
  have := pos_lev ht
  simp only [mem_Icc, lev] at this
  omega

lemma prim_le (t : ℕ × ℕ × ℕ) : (prim t).1 ≤ t.1 ∧ (prim t).2.1 ≤ t.2.1 ∧ (prim t).2.2 ≤ t.2.2 :=
  ⟨Nat.div_le_self _ _, Nat.div_le_self _ _, Nat.div_le_self _ _⟩

/-! ## The linear converse -/

lemma mulG_ne {X : ZV} (hX : X ≠ zvZero) : GoldenA.zvMulZP (0, 3) X ≠ zvZero := by
  obtain ⟨⟨a, b⟩, ⟨c, d⟩, ⟨e, f⟩⟩ := X
  simp only [GoldenA.zvMulZP, zpMul, zvZero, Prod.mk.injEq, ne_eq] at hX ⊢
  omega

lemma hHC_sw (P : LinP) (r : ℕ × ℕ × ℕ) : lin3n P.H (sw01 r) = lin3n P.C r := by
  obtain ⟨a, b, c⟩ := r
  exact P.hHC a b c

/-- **The linear converse.** -/
theorem lin_conv (P : LinP) {n : ℕ} (hn : 1 ≤ n) {t u : ℕ × ℕ × ℕ} (ht : (P.H, t) ∈ IT n) (hu : (P.D, u) ∈ IT n)
    (hk : keyI (P.H, t) = keyI (P.D, u)) : ∃ t0 ∈ Afin P.isB n, keyI (P.child n t0) = keyI (P.H, t) := by
  have htp : t ∈ posNC n := (IT_mem ht).2
  have hup : u ∈ posNC n := (IT_mem hu).2
  obtain ⟨u1, u2, u3, -⟩ := mem_posNC_mk.mp (show (u.1, u.2.1, u.2.2) ∈ posNC n from hup)
  have hs : sw01 t ∈ posNC n := posNC_sw01 htp
  obtain ⟨s1, s2, s3, -⟩ := mem_posNC_mk.mp (show ((sw01 t).1, (sw01 t).2.1, (sw01 t).2.2) ∈ posNC n from hs)
  obtain ⟨es, cs, q1, q2, q3, gs⟩ := prim_facts (sw01 t) s1 s2 s3
  have hHt : lin3n P.H t = lin3n P.C (sw01 t) := P.hHC t.2.1 t.1 t.2.2
  have et0 := IT_edot ht
  have et : edot (eVec P.H) t ≠ 0 := et0
  have eu0 := IT_edot hu
  have eu : edot (eVec P.D) u ≠ 0 := eu0
  have hne_t : lin3n P.H t ≠ zvZero := lin_ne et
  have hne_u : lin3n P.D u ≠ zvZero := lin_ne eu
  set X := lin3n P.C (prim (sw01 t)) with hXdef
  have hCs : lin3n P.C (sw01 t) = zvZsmul (cont (sw01 t)) X := by
    conv_lhs => rw [es]
    exact lin_kmul _ _ _
  have hX : X ≠ zvZero := by
    intro h0; apply hne_t; rw [hHt, hCs, h0]; simp [zvZsmul, zpZsmul, zvZero]
  have keyX : dirKey (lin3n P.C (sw01 t)) = dirKey X := by
    conv_lhs => rw [es]
    exact key_kmul P.C cs _ (by rw [← es, ← hHt]; exact hne_t)
  set t0 := pm P.sin (prim (sw01 t)) with ht0
  have hpt0 : pm P.sin t0 = prim (sw01 t) := pm_pm _ _
  have hZ := P.hidZ (castT t0)
  rw [← pm_cast, hpt0, ← lin_cast] at hZ
  set z := pmz P.sout (Mz P.isB (castT t0)) with hz
  have hVne : linz P.D z.1 z.2.1 z.2.2 ≠ zvZero := by rw [hZ]; exact mulG_ne hX
  have keyV : dirKey (linz P.D z.1 z.2.1 z.2.2) = dirKey X := key_golden (by norm_num) hZ hX
  have hsd : sameDir (lin3n P.D u) (linz P.D z.1 z.2.1 z.2.2) := by
    refine (dirKey_eq_iff hne_u hVne).mp ?_
    rw [keyV, ← keyX, ← hHt]
    exact hk.symm
  have hcz := fiber eu z hsd.1
  obtain ⟨z1, z2, z3⟩ := pos_of_sd u1 u2 u3 hcz hne_u hsd
  -- the window
  obtain ⟨r1, r2, r3⟩ := pos_pm P.sin q1 q2 q3
  have hg0 : Nat.gcd t0.1 (Nat.gcd t0.2.1 t0.2.2) = 1 := by rw [ht0, gcd3_pm]; exact gs
  have hlt : t0.2.2 < t0.2.1 := by
    rw [hz] at z1 z2 z3
    cases hso : P.sout <;> cases hib : P.isB <;> simp only [hso, hib, pmz, Mz, castT, Bool.false_eq_true,
      if_true, if_false] at z1 z2 z3 <;> omega
  have hW : AnDef.W t0 := ⟨r1, r3, hlt, hg0⟩
  -- presence of the source
  have hpres : AnDef.pres n t0 := (pres_pm _ _ _).mpr (pres_prim hn hs)
  -- presence of the partner
  have hmp := mp_cast P.isB t0 hW
  obtain ⟨m1, m2, m3⟩ := mp_pos P.isB t0 hW
  obtain ⟨n1, n2, n3⟩ := pos_pm P.sout m1 m2 m3
  have hcm : crossN u (pm P.sout (mp P.isB t0)) = (0, 0, 0) := by
    apply crossN_of_Z
    have : castT (pm P.sout (mp P.isB t0)) = z := by rw [pm_cast, hmp]
    simpa [castT] using (show crossZ u (castT (pm P.sout (mp P.isB t0))) = (0, 0, 0) by rw [this]; exact hcz)
  have hpu := prim_eq_of_cross u1 u2 u3 n1 n2 n3 hcm
  rw [prim_pm] at hpu
  have hpp : AnDef.pres n (pp P.isB t0) := by
    rw [pp_eq _ _ hW, ← pres_pm P.sout, ← hpu]
    exact pres_prim hn hup
  -- the box
  have hsl := posNC_le hs
  obtain ⟨l1, l2, l3⟩ := prim_le (sw01 t)
  have hbox : t0 ∈ AnDef.box n := by
    simp only [AnDef.box, mem_product, mem_range]
    rw [ht0]
    cases P.sin <;> simp only [pm, sw23, Bool.false_eq_true, if_true, if_false] <;> omega
  refine ⟨t0, mem_filter.mpr ⟨hbox, hW, hpres, hpp⟩, ?_⟩
  -- the key
  obtain ⟨k, hk0, hr, hrm⟩ := rep_spec (exists_mul hn q1 q2 q3 gs (pres_prim hn hs))
  have hkX : lin3n P.C (kmul k (prim (sw01 t))) ≠ zvZero := by
    rw [lin_kmul]; exact zv_smul_ne hk0 hX
  show dirKey (lin3n P.H (sw01 (rep n (pm P.sin t0)))) = dirKey (lin3n P.H t)
  rw [hpt0, hr, hHC_sw, key_kmul P.C hk0 _ hkX, ← hXdef, ← keyX, ← hHt]

/-! ## The plane converse -/

lemma linz_plane (T : Tet) (b : Bool) (x y : ℤ) :
    linz T (pmz b (x, y, x + 3 * y)).1 (pmz b (x, y, x + 3 * y)).2.1 (pmz b (x, y, x + 3 * y)).2.2 =
      zvAdd (zvZsmul x (linz T (pmz b (1, 0, 1)).1 (pmz b (1, 0, 1)).2.1 (pmz b (1, 0, 1)).2.2))
        (zvZsmul y (linz T (pmz b (0, 1, 3)).1 (pmz b (0, 1, 3)).2.1 (pmz b (0, 1, 3)).2.2)) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  cases b <;> simp only [pmz, linz, zvAdd, zvZsmul, zpAdd, zpZsmul, Bool.false_eq_true, if_true, if_false,
    Prod.mk.injEq] <;> refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma combz_lin (g : ZV × ZV) (x y : ℤ) :
    combz g (3 * x + 5 * y) y = zvAdd (zvZsmul x (combz g 3 0)) (zvZsmul y (combz g 5 1)) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩⟩ := g
  simp only [combz, zvAdd, zvZsmul, zpAdd, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

/-- **The plane identity for all integer pairs.** -/
theorem PlaneP.hidZ (Q : PlaneP) (x y : ℤ) :
    linz Q.D (pmz Q.sw (x, y, x + 3 * y)).1 (pmz Q.sw (x, y, x + 3 * y)).2.1 (pmz Q.sw (x, y, x + 3 * y)).2.2 =
      combz Q.g (3 * x + 5 * y) y := by
  have h1 := Q.hid 1 0
  have h2 := Q.hid 0 1
  rw [lin_cast, pm_cast, comb_combz] at h1 h2
  simp only [castT, Nat.cast_ofNat, Nat.cast_one, Nat.cast_zero, Nat.cast_add, Nat.cast_mul] at h1 h2
  norm_num at h1 h2
  rw [linz_plane, combz_lin, h1, h2]

lemma coprime_prop_eq {x y p q : ℕ} (hxy : Nat.Coprime x y) (hpq : Nat.Coprime p q) (h : x * q = y * p) :
    x = p ∧ y = q := by
  have d1 : x ∣ p := by
    have h1 : x ∣ y * p := Dvd.intro q h
    first | exact hxy.dvd_of_dvd_mul_left h1 | exact hxy.dvd_of_dvd_mul_right h1
  have d2 : p ∣ x := by
    have h2 : p ∣ x * q := Dvd.intro y (by rw [h]; ring)
    first | exact hpq.dvd_of_dvd_mul_right h2 | exact hpq.dvd_of_dvd_mul_left h2
  have e := Nat.dvd_antisymm d1 d2
  subst e
  rcases Nat.eq_zero_or_pos x with hx | hx
  · subst hx
    simp only [Nat.coprime_zero_left] at hxy hpq
    exact ⟨rfl, hxy.trans hpq.symm⟩
  · exact ⟨rfl, (Nat.eq_of_mul_eq_mul_left hx (by rw [mul_comm x y, ← h])).symm⟩

/-- **The plane converse.** -/
theorem plane_conv (Q : PlaneP) {n : ℕ} (hn : 1 ≤ n) {u : ℕ × ℕ × ℕ} (hu : (Q.D, u) ∈ IT n) {pq : ℕ × ℕ}
    (hpq : pq ∈ sector (2 * n + 3) (presO n)) (hk : keyI (Q.D, u) = dirKey (comb Q.g pq)) :
    ∃ ab ∈ Lfin n, keyI (Q.child n ab) = keyI (Q.D, u) := by
  obtain ⟨p, q⟩ := pq
  obtain ⟨-, -, p1, q1, cpq, -⟩ := (mem_sector_iff _ _ p q).mp hpq
  have hup : u ∈ posNC n := (IT_mem hu).2
  obtain ⟨u1, u2, u3, -⟩ := mem_posNC_mk.mp (show (u.1, u.2.1, u.2.2) ∈ posNC n from hup)
  have eu0 := IT_edot hu
  have eu : edot (eVec Q.D) u ≠ 0 := eu0
  have hne_u : lin3n Q.D u ≠ zvZero := lin_ne eu
  have hax : comb Q.g (p, q) ∈ axL n := by
    unfold axL
    exact List.mem_flatMap.mpr ⟨Q.g, Q.hg, List.mem_map.mpr ⟨_, Finset.mem_toList.mpr hpq, rfl⟩⟩
  have nax := covL_ne (axL_covL hax)
  set z : ℤ × ℤ × ℤ := pmz Q.sw ((p : ℤ) - 5 * q, 3 * q, ((p : ℤ) - 5 * q) + 3 * (3 * q)) with hz
  have hZ : linz Q.D z.1 z.2.1 z.2.2 = zvZsmul (3 : ℕ) (comb Q.g (p, q)) := by
    rw [hz, Q.hidZ, ← comb_smul, comb_combz]
    congr 1 <;> push_cast <;> ring
  have hVne : linz Q.D z.1 z.2.1 z.2.2 ≠ zvZero := by
    rw [hZ]; intro h0; exact zv_smul_ne (by norm_num) nax h0
  have keyV : dirKey (linz Q.D z.1 z.2.1 z.2.2) = dirKey (comb Q.g (p, q)) := by
    rw [hZ, GoldenCov.dirKey_smul _ nax _ (by norm_num)]
  have hsd : sameDir (lin3n Q.D u) (linz Q.D z.1 z.2.1 z.2.2) := by
    refine (dirKey_eq_iff hne_u hVne).mp ?_
    rw [keyV]; exact hk
  have hcz := fiber eu z hsd.1
  obtain ⟨z1, z2, z3⟩ := pos_of_sd u1 u2 u3 hcz hne_u hsd
  have hp5 : 5 * q < p := by
    rw [hz] at z1 z2 z3
    cases hs : Q.sw <;> simp only [hs, pmz, Bool.false_eq_true, if_true, if_false] at z1 z2 z3 <;> omega
  set w0 : ℕ × ℕ × ℕ := (p - 5 * q, 3 * q, p + 4 * q) with hw0
  have hcw : castT (pm Q.sw w0) = z := by
    rw [pm_cast, hz]
    congr 1
    simp only [castT, hw0, Prod.mk.injEq]
    refine ⟨?_, by push_cast; ring, ?_⟩ <;> push_cast [Nat.cast_sub (by omega : 5 * q ≤ p)] <;> ring
  have hcu : crossN u (pm Q.sw w0) = (0, 0, 0) := by
    apply crossN_of_Z
    simpa [castT] using (show crossZ u (castT (pm Q.sw w0)) = (0, 0, 0) by rw [hcw]; exact hcz)
  obtain ⟨w1, w2, w3⟩ := pos_pm Q.sw (t := w0) (by simp only [hw0]; omega) (by simp only [hw0]; omega)
    (by simp only [hw0]; omega)
  have hpu := prim_eq_of_cross u1 u2 u3 w1 w2 w3 hcu
  rw [prim_pm] at hpu
  -- the primitive plane triple
  obtain ⟨-, cw, r1, r2, r3, rg⟩ := prim_facts w0 (by simp only [hw0]; omega) (by simp only [hw0]; omega)
    (by simp only [hw0]; omega)
  obtain ⟨m1, m2, m3⟩ := cont_mul_prim w0
  set R := prim w0 with hR
  obtain ⟨a, b, c⟩ := R
  simp only [hw0] at m1 m2 m3 r1 r2 r3 rg
  have hc3 : c = a + 3 * b := by
    apply Nat.eq_of_mul_eq_mul_left cw
    rw [m3, mul_add, m1, mul_left_comm, m2]; omega
  subst hc3
  have cab : Nat.Coprime a b := by
    apply Nat.dvd_one.mp
    rw [← rg]
    exact Nat.dvd_gcd (Nat.gcd_dvd_left a b) (Nat.dvd_gcd (Nat.gcd_dvd_right a b)
      (Nat.dvd_add (Nat.gcd_dvd_left a b) (Dvd.dvd.mul_left (Nat.gcd_dvd_right a b) 3)))
  have hP : prim u = pm Q.sw (ptri (a, b)) := hpu
  -- apair
  have hprop : (3 * a + 5 * b) * q = b * p := by
    apply Nat.eq_of_mul_eq_mul_left (Nat.mul_pos cw (by norm_num : 0 < 3))
    have e1 : cont w0 * (3 * a + 5 * b) = 3 * p := by
      have : cont w0 * (3 * a + 5 * b) = 3 * (cont w0 * a) + 5 * (cont w0 * b) := by ring
      rw [this, m1, m2]; omega
    calc cont w0 * 3 * ((3 * a + 5 * b) * q) = 3 * q * (cont w0 * (3 * a + 5 * b)) := by ring
      _ = cont w0 * b * (3 * p) := by rw [e1, m2]
      _ = cont w0 * 3 * (b * p) := by ring
  have hap : apair (a, b) = (p, q) := by
    set h := Nat.gcd (3 * a + 5 * b) b with hh
    have hpos : 0 < h := Nat.gcd_pos_of_pos_right _ (by omega)
    have cop := Nat.coprime_div_gcd_div_gcd (m := 3 * a + 5 * b) (n := b) hpos
    have e := coprime_prop_eq cop cpq (by
      apply Nat.eq_of_mul_eq_mul_left hpos
      rw [← mul_assoc, ← mul_assoc, Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _),
        Nat.mul_div_cancel' (Nat.gcd_dvd_right _ _), hprop])
    show ((3 * a + 5 * b) / h, b / h) = (p, q)
    rw [e.1, e.2]
  -- bounds
  have hsl := posNC_le hup
  obtain ⟨l1, l2, l3⟩ := prim_le u
  rw [hP] at l1 l2 l3
  have hab : (a, b) ∈ Lfin n := by
    refine mem_filter.mpr ⟨?_, r1, r2, cab, ?_, ?_⟩
    · simp only [mem_product, mem_range]
      cases hs : Q.sw <;> simp only [hs, pm, sw23, ptri, Bool.false_eq_true, if_true, if_false] at l1 l2 l3 <;>
        omega
    · rw [← pres_pm Q.sw, ← hP]; exact pres_prim hn hup
    · rw [hap]; exact hpq
  refine ⟨(a, b), hab, ?_⟩
  -- the key
  obtain ⟨e0, c0, s1, s2, s3, g0⟩ := prim_facts u u1 u2 u3
  obtain ⟨k, hk0, hr, hrm⟩ := rep_spec (exists_mul hn s1 s2 s3 g0 (pres_prim hn hup))
  have hcI : (Q.D, rep n (prim u)) ∈ IT n := by
    unfold IT; exact mem_union_left _ (mem_product.mpr ⟨List.mem_toFinset.mpr Q.hD, hrm⟩)
  have nc := IT_ne hcI
  simp only at nc
  rw [hr] at nc
  show dirKey (lin3n Q.D (rep n (pm Q.sw (ptri (a, b))))) = dirKey (lin3n Q.D u)
  rw [← hP, hr, key_kmul Q.D hk0 _ nc]
  conv_rhs => rw [e0]
  rw [key_kmul Q.D c0 _ (by rw [← e0]; exact hne_u)]

end DodAngles.GDec
