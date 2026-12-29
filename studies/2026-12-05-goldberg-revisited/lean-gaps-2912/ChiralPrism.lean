module

public import GoldbergRevisited.ChiralMulti

@[expose] public section

/-!
# Chirality of the triangular prisms 5-I: the complete achiral set (paper #129)

The piece 5-I is the general triangular prism, with base `0, b, c` and lateral edge `d`
(`b = (b₁, 0, 0)`, `c = (c₁, c₂, 0)`, `d = (d₁, d₂, d₃)`, `b₁ c₂ d₃ ≠ 0`): five parameters up to similarity.
An isometry of the prism onto itself is affine and permutes the corners; because the lateral edges are equal vectors,
only 12 of the 720 corner maps come from affine maps (`prism_maps`, decided in the kernel), 6 of them reversing
the orientation.  Each of these 6 keeps the distances only on one of four sets:

* the right prisms, `d₁ = d₂ = 0` (the three maps that exchange the two triangles);
* the triangle isosceles with apex `0` and `d` in its mirror plane: `|c| = |b|`, `d · (b − c) = 0`;
* apex `b`: `|c − b| = |b|`, `d · c = 0`;
* apex `c`: `|c − b| = |c|`, `d · b = 0`.

`goldberg5I_chiral`: off these four sets every prism is chiral.  `goldberg5I_achiral_right`, `_apex0`, `_apexB`,
`_apexC`: on each of them the prism is achiral.  `goldberg5I_achiral_iff`: the complete achiral set.  No box
certificate is needed: the conditions are linear in the Gram matrix of `b, c, d`.
-/

namespace GoldbergRevisited

open Set

namespace Multi

/-- an isometry mapping the piece onto itself permutes its corners -/
theorem perm_of_iso {n : ℕ} (A : Space ≃L[ℝ] Space) (c : Fin n → Space)
    (hext : ∀ i, ∃ f : Space → ℝ, IsLinearMap ℝ f ∧ ∀ j, j ≠ i → f (c j) < f (c i))
    (σ : Space ≃ᵃⁱ[ℝ] Space) (hσ : σ '' (A '' convexHull ℝ (range c)) = A '' convexHull ℝ (range c)) :
    ∃ π : Fin n → Fin n, Function.Injective π ∧ ∀ i, σ (A (c i)) = A (c (π i)) := by
  set S := range c with hS
  set P := A '' convexHull ℝ S with hP
  have hEP : P.extremePoints ℝ = A '' (convexHull ℝ S).extremePoints ℝ := (image_extremePoints A _).symm
  have hcorner : ∀ i, A (c i) ∈ P.extremePoints ℝ := by
    intro i
    rw [hEP]
    obtain ⟨f, hf, hfi⟩ := hext i
    refine mem_image_of_mem _ (extreme_of_lin (finite_range _) ⟨i, rfl⟩ f hf ?_)
    rintro y ⟨j, rfl⟩ hji
    exact hfi j fun e => hji (by rw [e])
  have hmap : ∀ i, ∃ j, σ (A (c i)) = A (c j) := by
    intro i
    have h1 := extreme_map σ hσ (hcorner i)
    rw [hEP] at h1
    obtain ⟨y, hy, hyx⟩ := h1
    obtain ⟨j, rfl⟩ := extremePoints_convexHull_subset hy
    exact ⟨j, hyx.symm⟩
  choose π hπ using hmap
  have hcinj : Function.Injective c := by
    intro i j hij
    by_contra hne
    obtain ⟨f, -, hfi⟩ := hext i
    have := hfi j (Ne.symm hne)
    rw [hij] at this
    exact lt_irrefl _ this
  refine ⟨π, fun i j hij => ?_, hπ⟩
  have : σ (A (c i)) = σ (A (c j)) := by rw [hπ, hπ, hij]
  exact hcinj (A.injective (σ.injective this))

/-! ## The prism in lattice coordinates -/

/-- the corners of the unit prism -/
def uz : Fin 6 → Fin 3 → ℕ := ![![0, 0, 0], ![1, 0, 0], ![0, 1, 0], ![0, 0, 1], ![1, 0, 1], ![0, 1, 1]]

/-- the corners of the unit prism, as points -/
noncomputable def up (i : Fin 6) : Space := !₂[(uz i 0 : ℝ), (uz i 1 : ℝ), (uz i 2 : ℝ)]

/-- functionals with a strict maximum at each corner of the unit prism -/
def uw : Fin 6 → Fin 3 → ℤ := ![![-1, -1, -1], ![1, 0, -1], ![0, 1, -1], ![-1, -1, 1], ![1, 0, 1], ![0, 1, 1]]

theorem up_ext : ∀ i, ∃ f : Space → ℝ, IsLinearMap ℝ f ∧ ∀ j, j ≠ i → f (up j) < f (up i) := by
  intro i
  refine ⟨fun x => (uw i 0 : ℝ) * x 0 + (uw i 1 : ℝ) * x 1 + (uw i 2 : ℝ) * x 2,
    ⟨fun x y => by simp only [PiLp.add_apply]; ring, fun a x => by simp only [PiLp.smul_apply, smul_eq_mul]; ring⟩,
    fun j hj => ?_⟩
  fin_cases i <;> fin_cases j <;> first | exact absurd rfl hj | simp [up, uz, uw]

/-- the twelve corner maps of the prism that come from affine maps -/
def autos : List (Fin 6 × Fin 6 × Fin 6 × Fin 6 × Fin 6 × Fin 6) :=
  [(0, 1, 2, 3, 4, 5), (0, 2, 1, 3, 5, 4), (1, 0, 2, 4, 3, 5), (1, 2, 0, 4, 5, 3), (2, 0, 1, 5, 3, 4), (2, 1, 0, 5, 4, 3), (3, 4, 5, 0, 1, 2), (3, 5, 4, 0, 2, 1), (4, 3, 5, 1, 0, 2), (4, 5, 3, 1, 2, 0), (5, 3, 4, 2, 0, 1), (5, 4, 3, 2, 1, 0)]

set_option synthInstance.maxHeartbeats 400000 in
set_option synthInstance.maxSize 4096 in
/-- a corner map that keeps the two relations `u₄ + u₀ = u₁ + u₃`, `u₅ + u₀ = u₂ + u₃` and is injective is one of
the twelve -/
theorem prism_maps : ∀ p0 p1 p2 p3 p4 p5 : Fin 6, (∀ k, uz p4 k + uz p0 k = uz p1 k + uz p3 k) →
    (∀ k, uz p5 k + uz p0 k = uz p2 k + uz p3 k) → [p0, p1, p2, p3, p4, p5].Nodup →
    (p0, p1, p2, p3, p4, p5) ∈ autos := by decide +kernel

/-! ## The frame of the prism -/

/-- the frame map with columns `b, c, d` -/
noncomputable def prLin (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) : Space →ₗ[ℝ] Space := colMap !₂[b₁, 0, 0] !₂[c₁, c₂, 0] !₂[d₁, d₂, d₃]

theorem det_prLin (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) : LinearMap.det (prLin b₁ c₁ c₂ d₁ d₂ d₃) = b₁ * c₂ * d₃ := by
  rw [prLin, det_colMap]; simp [rdet]; ring

noncomputable def prL (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (h : b₁ * c₂ * d₃ ≠ 0) : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero (prLin b₁ c₁ c₂ d₁ d₂ d₃) (by rw [det_prLin]; exact h)).toContinuousLinearEquiv

theorem prL_apply (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (h : b₁ * c₂ * d₃ ≠ 0) (z : Space) : prL b₁ c₁ c₂ d₁ d₂ d₃ h z = prLin b₁ c₁ c₂ d₁ d₂ d₃ z := rfl

/-- the corners of 5-I, as in the statement -/
noncomputable def c5I (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) : Fin 6 → Space :=
  ![!₂[0, 0, 0], !₂[b₁, 0, 0], !₂[c₁, c₂, 0], !₂[d₁, d₂, d₃], !₂[b₁ + d₁, d₂, d₃], !₂[c₁ + d₁, c₂ + d₂, d₃]]

theorem g5I_hull (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) : goldberg5I b₁ c₁ c₂ d₁ d₂ d₃ = convexHull ℝ (range (c5I b₁ c₁ c₂ d₁ d₂ d₃)) := by
  rw [range_six]; rfl

theorem c5I_eq (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (i : Fin 6) : c5I b₁ c₁ c₂ d₁ d₂ d₃ i = prLin b₁ c₁ c₂ d₁ d₂ d₃ (up i) := by
  fin_cases i <;> ext k <;> fin_cases k <;> simp [c5I, up, uz, prLin, colMap_apply]

/-- the squared distances of the corners -/
theorem nsq5I (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (i j : Fin 6) : ‖c5I b₁ c₁ c₂ d₁ d₂ d₃ i - c5I b₁ c₁ c₂ d₁ d₂ d₃ j‖ ^ 2 =
    (((uz i 0 : ℝ) - uz j 0) * b₁ + ((uz i 1 : ℝ) - uz j 1) * c₁ + ((uz i 2 : ℝ) - uz j 2) * d₁) ^ 2 +
    (((uz i 1 : ℝ) - uz j 1) * c₂ + ((uz i 2 : ℝ) - uz j 2) * d₂) ^ 2 + (((uz i 2 : ℝ) - uz j 2) * d₃) ^ 2 := by
  rw [norm_sq_space]
  fin_cases i <;> fin_cases j <;> simp [c5I, uz] <;> ring

/-! ## Chirality off the four sets -/

/-- **every triangular prism 5-I off the four achiral sets is chiral** -/
theorem goldberg5I_chiral (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (hb : b₁ ≠ 0) (hc : c₂ ≠ 0) (hd : d₃ ≠ 0)
    (h0 : ¬ (d₁ = 0 ∧ d₂ = 0)) (hA : ¬ (c₁ ^ 2 + c₂ ^ 2 = b₁ ^ 2 ∧ b₁ * d₁ = c₁ * d₁ + c₂ * d₂))
    (hB : ¬ (c₁ ^ 2 + c₂ ^ 2 = 2 * b₁ * c₁ ∧ c₁ * d₁ + c₂ * d₂ = 0)) (hC : ¬ (2 * c₁ = b₁ ∧ d₁ = 0)) :
    ¬ Achiral (goldberg5I b₁ c₁ c₂ d₁ d₂ d₃) := by
  rintro ⟨σ, hdet, hσ⟩
  have hF : b₁ * c₂ * d₃ ≠ 0 := mul_ne_zero (mul_ne_zero hb hc) hd
  have hq : ∀ i, c5I b₁ c₁ c₂ d₁ d₂ d₃ i = prL b₁ c₁ c₂ d₁ d₂ d₃ hF (up i) := fun i => c5I_eq b₁ c₁ c₂ d₁ d₂ d₃ i
  rw [g5I_hull, hull_frame' (prL b₁ c₁ c₂ d₁ d₂ d₃ hF) _ up hq] at hσ
  obtain ⟨π, hinj, hπ⟩ := perm_of_iso (prL b₁ c₁ c₂ d₁ d₂ d₃ hF) up up_ext σ hσ
  set q := c5I b₁ c₁ c₂ d₁ d₂ d₃ with hqdef
  have hπ' : ∀ i, σ (q i) = q (π i) := fun i => by rw [hq, hq]; exact hπ i
  set L := (σ.linearIsometryEquiv.toLinearEquiv : Space →ₗ[ℝ] Space) with hLdef
  have hL : ∀ x y : Space, σ x - σ y = L (x - y) := by
    intro x y
    have := σ.map_vsub x y
    simpa [L, vsub_eq_sub] using this.symm
  have hd' : ∀ i j, ‖q (π i) - q (π j)‖ ^ 2 = ‖q i - q j‖ ^ 2 := by
    intro i j; rw [← hπ' i, ← hπ' j, ← dist_eq_norm, ← dist_eq_norm, σ.dist_map]
  -- the relations among the corners are kept
  have hrel : ∀ i0 i1 i3 i4 : Fin 6, up i4 + up i0 = up i1 + up i3 →
      up (π i4) + up (π i0) = up (π i1) + up (π i3) := by
    intro i0 i1 i3 i4 h
    have hq4 : q i4 + q i0 = q i3 + q i1 := by rw [hq, hq, hq, hq, ← map_add, ← map_add, h, add_comm]
    have h1 : q i4 - q i1 = q i3 - q i0 := sub_eq_sub_iff_add_eq_add.mpr hq4
    have h2 : q (π i4) - q (π i1) = q (π i3) - q (π i0) := by
      have a1 := hL (q i4) (q i1)
      have a2 := hL (q i3) (q i0)
      rw [hπ', hπ'] at a1 a2
      rw [a1, a2, h1]
    have h3 : q (π i4) + q (π i0) = q (π i3) + q (π i1) := sub_eq_sub_iff_add_eq_add.mp h2
    apply (prL b₁ c₁ c₂ d₁ d₂ d₃ hF).injective
    rw [map_add, map_add, ← hq, ← hq, ← hq, ← hq, h3, add_comm]
  have r1 : up 4 + up 0 = up 1 + up 3 := by ext k; fin_cases k <;> simp [up, uz]
  have r2 : up 5 + up 0 = up 2 + up 3 := by ext k; fin_cases k <;> simp [up, uz]
  have E1 : ∀ k, uz (π 4) k + uz (π 0) k = uz (π 1) k + uz (π 3) k := by
    have h := hrel 0 1 3 4 r1
    have h0 := congrArg (fun v : Space => v 0) h
    have h1 := congrArg (fun v : Space => v 1) h
    have h2 := congrArg (fun v : Space => v 2) h
    simp only [up, PiLp.add_apply] at h0 h1 h2
    simp at h0 h1 h2
    intro k; fin_cases k
    · exact_mod_cast h0
    · exact_mod_cast h1
    · exact_mod_cast h2
  have E2 : ∀ k, uz (π 5) k + uz (π 0) k = uz (π 2) k + uz (π 3) k := by
    have h := hrel 0 2 3 5 r2
    have h0 := congrArg (fun v : Space => v 0) h
    have h1 := congrArg (fun v : Space => v 1) h
    have h2 := congrArg (fun v : Space => v 2) h
    simp only [up, PiLp.add_apply] at h0 h1 h2
    simp at h0 h1 h2
    intro k; fin_cases k
    · exact_mod_cast h0
    · exact_mod_cast h1
    · exact_mod_cast h2
  have hnd : [π 0, π 1, π 2, π 3, π 4, π 5].Nodup := by
    have := List.nodup_ofFn.mpr hinj
    simpa [List.ofFn_succ] using this
  have hm := prism_maps _ _ _ _ _ _ E1 E2 hnd
  -- the orientation
  have hor : rdet (up (π 1) - up (π 0)) (up (π 2) - up (π 0)) (up (π 3) - up (π 0)) = -1 := by
    have hv : ∀ k, prLin b₁ c₁ c₂ d₁ d₂ d₃ (up (π k) - up (π 0)) = L (prLin b₁ c₁ c₂ d₁ d₂ d₃ (up k - up 0)) := by
      intro k
      rw [map_sub, map_sub, ← hL]
      exact congrArg₂ (· - ·) (hπ k).symm (hπ 0).symm
    have e1 := rdet_map (prLin b₁ c₁ c₂ d₁ d₂ d₃) (up (π 1) - up (π 0)) (up (π 2) - up (π 0)) (up (π 3) - up (π 0))
    rw [hv 1, hv 2, hv 3, rdet_map, rdet_map, det_prLin] at e1
    have hdL : LinearMap.det L = -1 := hdet
    have r0 : rdet (up 1 - up 0) (up 2 - up 0) (up 3 - up 0) = 1 := by simp [rdet, up, uz]
    rw [hdL, r0] at e1
    exact mul_left_cancel₀ hF (by linarith)
  simp only [autos, List.mem_cons, Prod.mk.injEq, List.mem_nil_iff, or_false] at hm
  rcases hm with ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩ | ⟨e0, e1, e2, e3, e4, e5⟩
  · rw [e0, e1, e2, e3] at hor; norm_num [rdet, up, uz] at hor
  · have h01 := hd' 0 1; rw [e0, e1] at h01; simp only [hqdef, nsq5I] at h01; norm_num [uz] at h01
    have h02 := hd' 0 2; rw [e0, e2] at h02; simp only [hqdef, nsq5I] at h02; norm_num [uz] at h02
    have h04 := hd' 0 4; rw [e0, e4] at h04; simp only [hqdef, nsq5I] at h04; norm_num [uz] at h04
    have h05 := hd' 0 5; rw [e0, e5] at h05; simp only [hqdef, nsq5I] at h05; norm_num [uz] at h05
    have h12 := hd' 1 2; rw [e1, e2] at h12; simp only [hqdef, nsq5I] at h12; norm_num [uz] at h12
    have h13 := hd' 1 3; rw [e1, e3] at h13; simp only [hqdef, nsq5I] at h13; norm_num [uz] at h13
    have h14 := hd' 1 4; rw [e1, e4] at h14; simp only [hqdef, nsq5I] at h14; norm_num [uz] at h14
    have h15 := hd' 1 5; rw [e1, e5] at h15; simp only [hqdef, nsq5I] at h15; norm_num [uz] at h15
    have h23 := hd' 2 3; rw [e2, e3] at h23; simp only [hqdef, nsq5I] at h23; norm_num [uz] at h23
    have h24 := hd' 2 4; rw [e2, e4] at h24; simp only [hqdef, nsq5I] at h24; norm_num [uz] at h24
    have h25 := hd' 2 5; rw [e2, e5] at h25; simp only [hqdef, nsq5I] at h25; norm_num [uz] at h25
    have h34 := hd' 3 4; rw [e3, e4] at h34; simp only [hqdef, nsq5I] at h34; norm_num [uz] at h34
    have h35 := hd' 3 5; rw [e3, e5] at h35; simp only [hqdef, nsq5I] at h35; norm_num [uz] at h35
    have h45 := hd' 4 5; rw [e4, e5] at h45; simp only [hqdef, nsq5I] at h45; norm_num [uz] at h45
    exact hA ⟨by linarith, by linarith⟩
  · have h01 := hd' 0 1; rw [e0, e1] at h01; simp only [hqdef, nsq5I] at h01; norm_num [uz] at h01
    have h02 := hd' 0 2; rw [e0, e2] at h02; simp only [hqdef, nsq5I] at h02; norm_num [uz] at h02
    have h03 := hd' 0 3; rw [e0, e3] at h03; simp only [hqdef, nsq5I] at h03; norm_num [uz] at h03
    have h04 := hd' 0 4; rw [e0, e4] at h04; simp only [hqdef, nsq5I] at h04; norm_num [uz] at h04
    have h05 := hd' 0 5; rw [e0, e5] at h05; simp only [hqdef, nsq5I] at h05; norm_num [uz] at h05
    have h12 := hd' 1 2; rw [e1, e2] at h12; simp only [hqdef, nsq5I] at h12; norm_num [uz] at h12
    have h13 := hd' 1 3; rw [e1, e3] at h13; simp only [hqdef, nsq5I] at h13; norm_num [uz] at h13
    have h14 := hd' 1 4; rw [e1, e4] at h14; simp only [hqdef, nsq5I] at h14; norm_num [uz] at h14
    have h15 := hd' 1 5; rw [e1, e5] at h15; simp only [hqdef, nsq5I] at h15; norm_num [uz] at h15
    have h23 := hd' 2 3; rw [e2, e3] at h23; simp only [hqdef, nsq5I] at h23; norm_num [uz] at h23
    have h24 := hd' 2 4; rw [e2, e4] at h24; simp only [hqdef, nsq5I] at h24; norm_num [uz] at h24
    have h34 := hd' 3 4; rw [e3, e4] at h34; simp only [hqdef, nsq5I] at h34; norm_num [uz] at h34
    have h35 := hd' 3 5; rw [e3, e5] at h35; simp only [hqdef, nsq5I] at h35; norm_num [uz] at h35
    have h45 := hd' 4 5; rw [e4, e5] at h45; simp only [hqdef, nsq5I] at h45; norm_num [uz] at h45
    have t1 : b₁ * (b₁ - 2 * c₁) = 0 := by linarith
    have t2 : b₁ * d₁ = 0 := by linarith
    exact hC ⟨by rcases mul_eq_zero.mp t1 with h | h; exacts [absurd h hb, by linarith], (mul_eq_zero.mp t2).resolve_left hb⟩
  · rw [e0, e1, e2, e3] at hor; norm_num [rdet, up, uz] at hor
  · rw [e0, e1, e2, e3] at hor; norm_num [rdet, up, uz] at hor
  · have h01 := hd' 0 1; rw [e0, e1] at h01; simp only [hqdef, nsq5I] at h01; norm_num [uz] at h01
    have h02 := hd' 0 2; rw [e0, e2] at h02; simp only [hqdef, nsq5I] at h02; norm_num [uz] at h02
    have h03 := hd' 0 3; rw [e0, e3] at h03; simp only [hqdef, nsq5I] at h03; norm_num [uz] at h03
    have h04 := hd' 0 4; rw [e0, e4] at h04; simp only [hqdef, nsq5I] at h04; norm_num [uz] at h04
    have h05 := hd' 0 5; rw [e0, e5] at h05; simp only [hqdef, nsq5I] at h05; norm_num [uz] at h05
    have h12 := hd' 1 2; rw [e1, e2] at h12; simp only [hqdef, nsq5I] at h12; norm_num [uz] at h12
    have h13 := hd' 1 3; rw [e1, e3] at h13; simp only [hqdef, nsq5I] at h13; norm_num [uz] at h13
    have h15 := hd' 1 5; rw [e1, e5] at h15; simp only [hqdef, nsq5I] at h15; norm_num [uz] at h15
    have h23 := hd' 2 3; rw [e2, e3] at h23; simp only [hqdef, nsq5I] at h23; norm_num [uz] at h23
    have h24 := hd' 2 4; rw [e2, e4] at h24; simp only [hqdef, nsq5I] at h24; norm_num [uz] at h24
    have h25 := hd' 2 5; rw [e2, e5] at h25; simp only [hqdef, nsq5I] at h25; norm_num [uz] at h25
    have h34 := hd' 3 4; rw [e3, e4] at h34; simp only [hqdef, nsq5I] at h34; norm_num [uz] at h34
    have h35 := hd' 3 5; rw [e3, e5] at h35; simp only [hqdef, nsq5I] at h35; norm_num [uz] at h35
    have h45 := hd' 4 5; rw [e4, e5] at h45; simp only [hqdef, nsq5I] at h45; norm_num [uz] at h45
    exact hB ⟨by linarith, by linarith⟩
  · have h01 := hd' 0 1; rw [e0, e1] at h01; simp only [hqdef, nsq5I] at h01; norm_num [uz] at h01
    have h02 := hd' 0 2; rw [e0, e2] at h02; simp only [hqdef, nsq5I] at h02; norm_num [uz] at h02
    have h03 := hd' 0 3; rw [e0, e3] at h03; simp only [hqdef, nsq5I] at h03; norm_num [uz] at h03
    have h04 := hd' 0 4; rw [e0, e4] at h04; simp only [hqdef, nsq5I] at h04; norm_num [uz] at h04
    have h05 := hd' 0 5; rw [e0, e5] at h05; simp only [hqdef, nsq5I] at h05; norm_num [uz] at h05
    have h12 := hd' 1 2; rw [e1, e2] at h12; simp only [hqdef, nsq5I] at h12; norm_num [uz] at h12
    have h13 := hd' 1 3; rw [e1, e3] at h13; simp only [hqdef, nsq5I] at h13; norm_num [uz] at h13
    have h14 := hd' 1 4; rw [e1, e4] at h14; simp only [hqdef, nsq5I] at h14; norm_num [uz] at h14
    have h15 := hd' 1 5; rw [e1, e5] at h15; simp only [hqdef, nsq5I] at h15; norm_num [uz] at h15
    have h23 := hd' 2 3; rw [e2, e3] at h23; simp only [hqdef, nsq5I] at h23; norm_num [uz] at h23
    have h24 := hd' 2 4; rw [e2, e4] at h24; simp only [hqdef, nsq5I] at h24; norm_num [uz] at h24
    have h25 := hd' 2 5; rw [e2, e5] at h25; simp only [hqdef, nsq5I] at h25; norm_num [uz] at h25
    have h34 := hd' 3 4; rw [e3, e4] at h34; simp only [hqdef, nsq5I] at h34; norm_num [uz] at h34
    have h35 := hd' 3 5; rw [e3, e5] at h35; simp only [hqdef, nsq5I] at h35; norm_num [uz] at h35
    have h45 := hd' 4 5; rw [e4, e5] at h45; simp only [hqdef, nsq5I] at h45; norm_num [uz] at h45
    have t1 : b₁ * d₁ = 0 := by linarith
    have hd1 : d₁ = 0 := (mul_eq_zero.mp t1).resolve_left hb
    have t2 : c₁ * d₁ + c₂ * d₂ = 0 := by linarith
    have t3 : c₂ * d₂ = 0 := by rw [hd1] at t2; linarith
    exact h0 ⟨hd1, (mul_eq_zero.mp t3).resolve_left hc⟩
  · rw [e0, e1, e2, e3] at hor; norm_num [rdet, up, uz] at hor
  · rw [e0, e1, e2, e3] at hor; norm_num [rdet, up, uz] at hor
  · have h01 := hd' 0 1; rw [e0, e1] at h01; simp only [hqdef, nsq5I] at h01; norm_num [uz] at h01
    have h02 := hd' 0 2; rw [e0, e2] at h02; simp only [hqdef, nsq5I] at h02; norm_num [uz] at h02
    have h03 := hd' 0 3; rw [e0, e3] at h03; simp only [hqdef, nsq5I] at h03; norm_num [uz] at h03
    have h04 := hd' 0 4; rw [e0, e4] at h04; simp only [hqdef, nsq5I] at h04; norm_num [uz] at h04
    have h05 := hd' 0 5; rw [e0, e5] at h05; simp only [hqdef, nsq5I] at h05; norm_num [uz] at h05
    have h12 := hd' 1 2; rw [e1, e2] at h12; simp only [hqdef, nsq5I] at h12; norm_num [uz] at h12
    have h13 := hd' 1 3; rw [e1, e3] at h13; simp only [hqdef, nsq5I] at h13; norm_num [uz] at h13
    have h14 := hd' 1 4; rw [e1, e4] at h14; simp only [hqdef, nsq5I] at h14; norm_num [uz] at h14
    have h15 := hd' 1 5; rw [e1, e5] at h15; simp only [hqdef, nsq5I] at h15; norm_num [uz] at h15
    have h23 := hd' 2 3; rw [e2, e3] at h23; simp only [hqdef, nsq5I] at h23; norm_num [uz] at h23
    have h24 := hd' 2 4; rw [e2, e4] at h24; simp only [hqdef, nsq5I] at h24; norm_num [uz] at h24
    have h25 := hd' 2 5; rw [e2, e5] at h25; simp only [hqdef, nsq5I] at h25; norm_num [uz] at h25
    have h34 := hd' 3 4; rw [e3, e4] at h34; simp only [hqdef, nsq5I] at h34; norm_num [uz] at h34
    have h35 := hd' 3 5; rw [e3, e5] at h35; simp only [hqdef, nsq5I] at h35; norm_num [uz] at h35
    have h45 := hd' 4 5; rw [e4, e5] at h45; simp only [hqdef, nsq5I] at h45; norm_num [uz] at h45
    have t1 : b₁ * d₁ = 0 := by linarith
    have hd1 : d₁ = 0 := (mul_eq_zero.mp t1).resolve_left hb
    have t2 : c₁ * d₁ + c₂ * d₂ = 0 := by linarith
    have t3 : c₂ * d₂ = 0 := by rw [hd1] at t2; linarith
    exact h0 ⟨hd1, (mul_eq_zero.mp t3).resolve_left hc⟩
  · have h01 := hd' 0 1; rw [e0, e1] at h01; simp only [hqdef, nsq5I] at h01; norm_num [uz] at h01
    have h02 := hd' 0 2; rw [e0, e2] at h02; simp only [hqdef, nsq5I] at h02; norm_num [uz] at h02
    have h03 := hd' 0 3; rw [e0, e3] at h03; simp only [hqdef, nsq5I] at h03; norm_num [uz] at h03
    have h04 := hd' 0 4; rw [e0, e4] at h04; simp only [hqdef, nsq5I] at h04; norm_num [uz] at h04
    have h05 := hd' 0 5; rw [e0, e5] at h05; simp only [hqdef, nsq5I] at h05; norm_num [uz] at h05
    have h12 := hd' 1 2; rw [e1, e2] at h12; simp only [hqdef, nsq5I] at h12; norm_num [uz] at h12
    have h13 := hd' 1 3; rw [e1, e3] at h13; simp only [hqdef, nsq5I] at h13; norm_num [uz] at h13
    have h14 := hd' 1 4; rw [e1, e4] at h14; simp only [hqdef, nsq5I] at h14; norm_num [uz] at h14
    have h15 := hd' 1 5; rw [e1, e5] at h15; simp only [hqdef, nsq5I] at h15; norm_num [uz] at h15
    have h23 := hd' 2 3; rw [e2, e3] at h23; simp only [hqdef, nsq5I] at h23; norm_num [uz] at h23
    have h24 := hd' 2 4; rw [e2, e4] at h24; simp only [hqdef, nsq5I] at h24; norm_num [uz] at h24
    have h25 := hd' 2 5; rw [e2, e5] at h25; simp only [hqdef, nsq5I] at h25; norm_num [uz] at h25
    have h34 := hd' 3 4; rw [e3, e4] at h34; simp only [hqdef, nsq5I] at h34; norm_num [uz] at h34
    have h35 := hd' 3 5; rw [e3, e5] at h35; simp only [hqdef, nsq5I] at h35; norm_num [uz] at h35
    have h45 := hd' 4 5; rw [e4, e5] at h45; simp only [hqdef, nsq5I] at h45; norm_num [uz] at h45
    have t1 : b₁ * d₁ = 0 := by linarith
    have hd1 : d₁ = 0 := (mul_eq_zero.mp t1).resolve_left hb
    have t2 : c₁ * d₁ + c₂ * d₂ = 0 := by linarith
    have t3 : c₂ * d₂ = 0 := by rw [hd1] at t2; linarith
    exact h0 ⟨hd1, (mul_eq_zero.mp t3).resolve_left hc⟩
  · rw [e0, e1, e2, e3] at hor; norm_num [rdet, up, uz] at hor

/-! ## Achirality on the four sets -/

/-- the matrix of the reflection of the plane in the line through `0` perpendicular to `(n₁, n₂)`, with `z` kept -/
noncomputable def mirN (n₁ n₂ : ℝ) : Fin 3 → Fin 3 → ℝ :=
  ![![1 - 2 * n₁ ^ 2 / (n₁ ^ 2 + n₂ ^ 2), -(2 * n₁ * n₂ / (n₁ ^ 2 + n₂ ^ 2)), 0],
    ![-(2 * n₁ * n₂ / (n₁ ^ 2 + n₂ ^ 2)), 1 - 2 * n₂ ^ 2 / (n₁ ^ 2 + n₂ ^ 2), 0], ![0, 0, 1]]

theorem mirN_ortho (n₁ n₂ : ℝ) (hN : n₁ ^ 2 + n₂ ^ 2 ≠ 0) : OrthoR (mirN n₁ n₂) := by
  simp only [OrthoR, mirN]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp <;> field_simp <;> ring

theorem idet_mirN (n₁ n₂ : ℝ) (hN : n₁ ^ 2 + n₂ ^ 2 ≠ 0) (t : Space) :
    idet (isoR (mirN n₁ n₂) (mirN_ortho n₁ n₂ hN) t) = -1 := by
  rw [idet_isoR]; simp [rdet, mirN]; field_simp; ring

/-- the reflection in the vertical plane through `(p₁, p₂, 0)` with normal `(n₁, n₂, 0)` -/
noncomputable def refN (n₁ n₂ : ℝ) (hN : n₁ ^ 2 + n₂ ^ 2 ≠ 0) (p₁ p₂ : ℝ) : Space ≃ᵃⁱ[ℝ] Space :=
  isoR (mirN n₁ n₂) (mirN_ortho n₁ n₂ hN)
    !₂[2 * (n₁ * p₁ + n₂ * p₂) * n₁ / (n₁ ^ 2 + n₂ ^ 2), 2 * (n₁ * p₁ + n₂ * p₂) * n₂ / (n₁ ^ 2 + n₂ ^ 2), 0]

theorem mirN_pt (n₁ n₂ : ℝ) (hN : n₁ ^ 2 + n₂ ^ 2 ≠ 0) (p₁ p₂ x y z x' y' : ℝ)
    (h1 : (n₁ ^ 2 + n₂ ^ 2) * (x - x') = 2 * n₁ * (n₁ * (x - p₁) + n₂ * (y - p₂)))
    (h2 : (n₁ ^ 2 + n₂ ^ 2) * (y - y') = 2 * n₂ * (n₁ * (x - p₁) + n₂ * (y - p₂))) :
    refN n₁ n₂ hN p₁ p₂ !₂[x, y, z] = !₂[x', y', z] := by
  ext j; fin_cases j <;> simp [refN, isoR_coord, mirN] <;> field_simp <;> linarith

/-- **the right prisms are achiral** -/
theorem goldberg5I_achiral_right (b₁ c₁ c₂ d₃ : ℝ) : Achiral (goldberg5I b₁ c₁ c₂ 0 0 d₃) := by
  refine ⟨isoR mirZ mirZ_ortho !₂[0, 0, d₃], idet_mirZ _, ?_⟩
  set σ := isoR mirZ mirZ_ortho !₂[0, 0, d₃]
  have e : ∀ x y z : ℝ, σ !₂[x, y, z] = !₂[x, y, d₃ - z] := by
    intro x y z; ext j; fin_cases j <;> simp [σ, isoR_coord, mirZ]; ring
  rw [goldberg5I, image_hull]
  congr 1
  simp only [image_insert_eq, image_singleton, e, add_zero, sub_zero, sub_self]
  ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto

/-- **isosceles with apex `0`, lateral edge in the mirror plane: achiral** -/
theorem goldberg5I_achiral_apex0 (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (hc : c₂ ≠ 0) (hI : c₁ ^ 2 + c₂ ^ 2 = b₁ ^ 2)
    (hD : b₁ * d₁ = c₁ * d₁ + c₂ * d₂) : Achiral (goldberg5I b₁ c₁ c₂ d₁ d₂ d₃) := by
  have hN : (b₁ - c₁) ^ 2 + (-c₂) ^ 2 ≠ 0 := by
    have : 0 < c₂ ^ 2 := by positivity
    nlinarith [sq_nonneg (b₁ - c₁)]
  refine ⟨refN (b₁ - c₁) (-c₂) hN 0 0, idet_mirN _ _ hN _, ?_⟩
  set σ := refN (b₁ - c₁) (-c₂) hN 0 0
  have e0 : σ !₂[0, 0, 0] = !₂[0, 0, 0] :=
    mirN_pt (b₁ - c₁) (-c₂) hN (0) (0) (0) (0) (0) (0) (0)
      (by linear_combination (0) * hI + (0) * hD) (by linear_combination (0) * hI + (0) * hD)
  have e1 : σ !₂[b₁, 0, 0] = !₂[c₁, c₂, 0] :=
    mirN_pt (b₁ - c₁) (-c₂) hN (0) (0) (b₁) (0) (0) (c₁) (c₂)
      (by linear_combination (b₁ - c₁) * hI + (0) * hD) (by linear_combination (-c₂) * hI + (0) * hD)
  have e2 : σ !₂[c₁, c₂, 0] = !₂[b₁, 0, 0] :=
    mirN_pt (b₁ - c₁) (-c₂) hN (0) (0) (c₁) (c₂) (0) (b₁) (0)
      (by linear_combination (b₁ - c₁) * hI + (0) * hD) (by linear_combination (-c₂) * hI + (0) * hD)
  have e3 : σ !₂[d₁, d₂, d₃] = !₂[d₁, d₂, d₃] :=
    mirN_pt (b₁ - c₁) (-c₂) hN (0) (0) (d₁) (d₂) (d₃) (d₁) (d₂)
      (by linear_combination (0) * hI + (-2*b₁ + 2*c₁) * hD) (by linear_combination (0) * hI + (2*c₂) * hD)
  have e4 : σ !₂[b₁ + d₁, d₂, d₃] = !₂[c₁ + d₁, c₂ + d₂, d₃] :=
    mirN_pt (b₁ - c₁) (-c₂) hN (0) (0) (b₁ + d₁) (d₂) (d₃) (c₁ + d₁) (c₂ + d₂)
      (by linear_combination (b₁ - c₁) * hI + (-2*b₁ + 2*c₁) * hD) (by linear_combination (-c₂) * hI + (2*c₂) * hD)
  have e5 : σ !₂[c₁ + d₁, c₂ + d₂, d₃] = !₂[b₁ + d₁, d₂, d₃] :=
    mirN_pt (b₁ - c₁) (-c₂) hN (0) (0) (c₁ + d₁) (c₂ + d₂) (d₃) (b₁ + d₁) (d₂)
      (by linear_combination (b₁ - c₁) * hI + (-2*b₁ + 2*c₁) * hD) (by linear_combination (-c₂) * hI + (2*c₂) * hD)
  rw [goldberg5I, image_hull]
  congr 1
  simp only [image_insert_eq, image_singleton, e0, e1, e2, e3, e4, e5]
  ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto

/-- **isosceles with apex `b`, lateral edge in the mirror plane: achiral** -/
theorem goldberg5I_achiral_apexB (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (hc : c₂ ≠ 0) (hI : c₁ ^ 2 + c₂ ^ 2 = 2 * b₁ * c₁)
    (hD : c₁ * d₁ + c₂ * d₂ = 0) : Achiral (goldberg5I b₁ c₁ c₂ d₁ d₂ d₃) := by
  have hN : c₁ ^ 2 + c₂ ^ 2 ≠ 0 := by
    have : 0 < c₂ ^ 2 := by positivity
    nlinarith [sq_nonneg c₁]
  refine ⟨refN c₁ c₂ hN b₁ 0, idet_mirN _ _ hN _, ?_⟩
  set σ := refN c₁ c₂ hN b₁ 0
  have e0 : σ !₂[0, 0, 0] = !₂[c₁, c₂, 0] :=
    mirN_pt (c₁) (c₂) hN (b₁) (0) (0) (0) (0) (c₁) (c₂)
      (by linear_combination (-c₁) * hI + (0) * hD) (by linear_combination (-c₂) * hI + (0) * hD)
  have e1 : σ !₂[b₁, 0, 0] = !₂[b₁, 0, 0] :=
    mirN_pt (c₁) (c₂) hN (b₁) (0) (b₁) (0) (0) (b₁) (0)
      (by linear_combination (0) * hI + (0) * hD) (by linear_combination (0) * hI + (0) * hD)
  have e2 : σ !₂[c₁, c₂, 0] = !₂[0, 0, 0] :=
    mirN_pt (c₁) (c₂) hN (b₁) (0) (c₁) (c₂) (0) (0) (0)
      (by linear_combination (-c₁) * hI + (0) * hD) (by linear_combination (-c₂) * hI + (0) * hD)
  have e3 : σ !₂[d₁, d₂, d₃] = !₂[c₁ + d₁, c₂ + d₂, d₃] :=
    mirN_pt (c₁) (c₂) hN (b₁) (0) (d₁) (d₂) (d₃) (c₁ + d₁) (c₂ + d₂)
      (by linear_combination (-c₁) * hI + (-2*c₁) * hD) (by linear_combination (-c₂) * hI + (-2*c₂) * hD)
  have e4 : σ !₂[b₁ + d₁, d₂, d₃] = !₂[b₁ + d₁, d₂, d₃] :=
    mirN_pt (c₁) (c₂) hN (b₁) (0) (b₁ + d₁) (d₂) (d₃) (b₁ + d₁) (d₂)
      (by linear_combination (0) * hI + (-2*c₁) * hD) (by linear_combination (0) * hI + (-2*c₂) * hD)
  have e5 : σ !₂[c₁ + d₁, c₂ + d₂, d₃] = !₂[d₁, d₂, d₃] :=
    mirN_pt (c₁) (c₂) hN (b₁) (0) (c₁ + d₁) (c₂ + d₂) (d₃) (d₁) (d₂)
      (by linear_combination (-c₁) * hI + (-2*c₁) * hD) (by linear_combination (-c₂) * hI + (-2*c₂) * hD)
  rw [goldberg5I, image_hull]
  congr 1
  simp only [image_insert_eq, image_singleton, e0, e1, e2, e3, e4, e5]
  ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto

/-- **isosceles with apex `c`, lateral edge in the mirror plane: achiral** -/
theorem goldberg5I_achiral_apexC (c₁ c₂ d₂ d₃ : ℝ) : Achiral (goldberg5I (2 * c₁) c₁ c₂ 0 d₂ d₃) := by
  refine ⟨isoR mirX mirX_ortho !₂[2 * c₁, 0, 0], idet_mirX _, ?_⟩
  set σ := isoR mirX mirX_ortho !₂[2 * c₁, 0, 0]
  have e : ∀ x y z : ℝ, σ !₂[x, y, z] = !₂[2 * c₁ - x, y, z] := by
    intro x y z; ext j; fin_cases j <;> simp [σ, isoR_coord, mirX]; ring
  rw [goldberg5I, image_hull]
  congr 1
  simp only [image_insert_eq, image_singleton, e, add_zero, sub_zero, sub_self]
  have t : 2 * c₁ - c₁ = c₁ := by ring
  rw [t]
  ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto

/-- **the complete achiral set of 5-I** -/
theorem goldberg5I_achiral_iff (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (hb : b₁ ≠ 0) (hc : c₂ ≠ 0) (hd : d₃ ≠ 0) :
    Achiral (goldberg5I b₁ c₁ c₂ d₁ d₂ d₃) ↔ (d₁ = 0 ∧ d₂ = 0) ∨ (c₁ ^ 2 + c₂ ^ 2 = b₁ ^ 2 ∧ b₁ * d₁ = c₁ * d₁ + c₂ * d₂) ∨
      (c₁ ^ 2 + c₂ ^ 2 = 2 * b₁ * c₁ ∧ c₁ * d₁ + c₂ * d₂ = 0) ∨ (2 * c₁ = b₁ ∧ d₁ = 0) := by
  constructor
  · intro h
    by_contra hn
    exact goldberg5I_chiral b₁ c₁ c₂ d₁ d₂ d₃ hb hc hd (fun e => hn (Or.inl e)) (fun e => hn (Or.inr (Or.inl e)))
      (fun e => hn (Or.inr (Or.inr (Or.inl e)))) (fun e => hn (Or.inr (Or.inr (Or.inr e)))) h
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩ | ⟨h1, h2⟩ | ⟨h1, h2⟩)
    · subst h1 h2; exact goldberg5I_achiral_right _ _ _ _
    · exact goldberg5I_achiral_apex0 b₁ c₁ c₂ d₁ d₂ d₃ hc h1 h2
    · exact goldberg5I_achiral_apexB b₁ c₁ c₂ d₁ d₂ d₃ hc h1 h2
    · subst h1 h2; exact goldberg5I_achiral_apexC _ _ _ _

end Multi

end GoldbergRevisited
