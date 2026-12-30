import Mathlib
/-!
# T1 tie (30 Dec 2026): two lemmas of the division-completeness proof, in Lean

Study `2026-12-28-goldberg-division-atlas`, README sections "Division completeness (Fable, 29 Dec)" and
"T1 TIE: DIVISION COMPLETENESS (30 Dec)".

* **Lemma 1 (cuts are central planes)**, `central_separation`: two convex parts with non-empty, disjoint interiors that
  both contain the centre `c` lie on the two sides of a hyperplane through `c`. With `centre_mem_part` (an isometry
  fixing `c` carries a part containing `c` to a part containing `c`) this gives: in a division of a parent into parts that
  are images of one another under symmetries fixing the centre, any two parts are separated by a plane through the centre.
  Separation itself: Mathlib's geometric Hahn-Banach theorem (`geometric_hahn_banach_open_open`).
* **The cover argument**, `part_eq_parent_inter_cone`, `parts_are_parent_cut_by_cones`: if a convex parent is the union
  of countably many closed convex parts with non-empty, pairwise disjoint interiors, all containing `c`, then every part
  is the parent cut by the cone `{x | f i j x ≤ f i j c, j ≠ i}` at `c` (Baire's theorem for the step `⊇`).
* **Lemma 2 (Euler count)**, `euler_orbit_count`: for a tiling of the sphere by `|K| / |S|` tiles permuted transitively
  by a group `K` with tile stabiliser `S`, with vertex orbits of degree `d_i` and vertex stabiliser order `s_i`, Euler's
  `V - E + F = 2` is equivalent to `∑ (d_i / 2 - 1) / s_i = 1 / |S| - 2 / |K|`.
* **Corollary (one free orbit)**, `one_free_orbit`: if every vertex has degree at least 3, every orbit is either on a
  rotation axis (kind 0), on a mirror with stabiliser of order 2 (kind 1), or free with trivial stabiliser (kind 2), and a
  mirror orbit of odd degree forces a reflection into the tile stabiliser (`2 ∣ |S|`), then there is at most one orbit
  that is not on a rotation axis, and it is free of degree 3 with `|S| = 1` (F1), on a mirror of degree 4 with `|S| = 1`
  (F2), or on a mirror of degree 3 with `|S| = 2` (F3).

The geometric inputs of Lemma 2 (the counts `V = ∑ |K| / s_i`, `2 E = ∑ d_i |K| / s_i`, `F = |K| / |S|`) and the parity
fact are proved in the README; here they are hypotheses. Orbifold counting: W. Thurston, J. H. Conway. With Claude
(Anthropic).
-/

namespace GoldbergRevisited.T1

open Set

section Separation

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **Lemma 1.** Two convex sets with non-empty, disjoint interiors that both contain `c` are separated by a hyperplane
through `c`: a non-zero continuous linear functional `f` with `f ≤ f c` on `A` and `f c ≤ f` on `B`. -/
theorem central_separation {A B : Set E} (c : E) (hA : Convex ℝ A) (hB : Convex ℝ B)
    (hAi : (interior A).Nonempty) (hBi : (interior B).Nonempty) (hdisj : Disjoint (interior A) (interior B))
    (hcA : c ∈ A) (hcB : c ∈ B) :
    ∃ f : E →L[ℝ] ℝ, f ≠ 0 ∧ (∀ x ∈ A, f x ≤ f c) ∧ (∀ y ∈ B, f c ≤ f y) := by
  obtain ⟨f, u, hfA, hfB⟩ :=
    geometric_hahn_banach_open_open hA.interior isOpen_interior hB.interior isOpen_interior hdisj
  have hA' : ∀ x ∈ A, f x ≤ u := by
    intro x hx
    have hcl : closure (interior A) ⊆ {z | f z ≤ u} :=
      closure_minimal (fun z hz => (hfA z hz).le) (isClosed_le f.continuous continuous_const)
    rw [hA.closure_interior_eq_closure_of_nonempty_interior hAi] at hcl
    exact hcl (subset_closure hx)
  have hB' : ∀ y ∈ B, u ≤ f y := by
    intro y hy
    have hcl : closure (interior B) ⊆ {z | u ≤ f z} :=
      closure_minimal (fun z hz => (hfB z hz).le) (isClosed_le continuous_const f.continuous)
    rw [hB.closure_interior_eq_closure_of_nonempty_interior hBi] at hcl
    exact hcl (subset_closure hy)
  have hu : f c = u := le_antisymm (hA' c hcA) (hB' c hcB)
  refine ⟨f, ?_, fun x hx => hu ▸ hA' x hx, fun y hy => hu ▸ hB' y hy⟩
  intro h0
  obtain ⟨a, ha⟩ := hAi
  obtain ⟨b, hb⟩ := hBi
  have h1 := hfA a ha
  have h2 := hfB b hb
  simp [h0] at h1 h2
  linarith

/-- an isometry fixing the centre carries a part that contains the centre to a part that contains it -/
theorem centre_mem_part {A : Set E} (c : E) (g : E ≃ᵃⁱ[ℝ] E) (hg : g c = c) (hcA : c ∈ A) : c ∈ g '' A :=
  ⟨c, hcA, hg⟩

/-- **Lemma 1, for divisions by symmetries.** If the parts `g i '' A` of a division are images of one convex part `A`
under isometries fixing the centre `c ∈ A`, and two of them have non-empty, disjoint interiors, they are separated by a
hyperplane through `c`. -/
theorem parts_separated_by_central_plane {ι : Type*} {A : Set E} (c : E) (g : ι → E ≃ᵃⁱ[ℝ] E)
    (hg : ∀ i, g i c = c) (hA : Convex ℝ A) (hcA : c ∈ A) (i j : ι)
    (hi : (interior (g i '' A)).Nonempty) (hj : (interior (g j '' A)).Nonempty)
    (hdisj : Disjoint (interior (g i '' A)) (interior (g j '' A))) :
    ∃ f : E →L[ℝ] ℝ, f ≠ 0 ∧ (∀ x ∈ g i '' A, f x ≤ f c) ∧ (∀ y ∈ g j '' A, f c ≤ f y) := by
  have hc : ∀ k, Convex ℝ (g k '' A) := fun k => by
    exact Convex.affine_image (g k).toAffineEquiv.toAffineMap hA
  exact central_separation c (hc i) (hc j) hi hj hdisj (centre_mem_part c (g i) (hg i) hcA)
    (centre_mem_part c (g j) (hg j) hcA)


/-- **Lemma 1, strict form.** As `central_separation`, and moreover `f c < f` on the interior of `B`. -/
theorem central_separation_strict {A B : Set E} (c : E) (hA : Convex ℝ A) (hB : Convex ℝ B)
    (hAi : (interior A).Nonempty) (hBi : (interior B).Nonempty) (hdisj : Disjoint (interior A) (interior B))
    (hcA : c ∈ A) (hcB : c ∈ B) :
    ∃ f : E →L[ℝ] ℝ, f ≠ 0 ∧ (∀ x ∈ A, f x ≤ f c) ∧ (∀ y ∈ interior B, f c < f y) := by
  obtain ⟨f, u, hfA, hfB⟩ :=
    geometric_hahn_banach_open_open hA.interior isOpen_interior hB.interior isOpen_interior hdisj
  have hA' : ∀ x ∈ A, f x ≤ u := by
    intro x hx
    have hcl : closure (interior A) ⊆ {z | f z ≤ u} :=
      closure_minimal (fun z hz => (hfA z hz).le) (isClosed_le f.continuous continuous_const)
    rw [hA.closure_interior_eq_closure_of_nonempty_interior hAi] at hcl
    exact hcl (subset_closure hx)
  have hB' : ∀ y ∈ B, u ≤ f y := by
    intro y hy
    have hcl : closure (interior B) ⊆ {z | u ≤ f z} :=
      closure_minimal (fun z hz => (hfB z hz).le) (isClosed_le continuous_const f.continuous)
    rw [hB.closure_interior_eq_closure_of_nonempty_interior hBi] at hcl
    exact hcl (subset_closure hy)
  have hu : f c = u := le_antisymm (hA' c hcA) (hB' c hcB)
  refine ⟨f, ?_, fun x hx => hu ▸ hA' x hx, fun y hy => hu ▸ hfB y hy⟩
  intro h0
  obtain ⟨a, ha⟩ := hAi
  obtain ⟨b, hb⟩ := hBi
  have h1 := hfA a ha
  have h2 := hfB b hb
  simp [h0] at h1 h2
  linarith

/-- **The cover argument.** Let a convex parent `P` be the union of closed parts `A j` (countably many) with non-empty,
pairwise disjoint interiors, and let functionals `f i j` (`i ≠ j`) satisfy `f i j ≤ f i j c` on `A i` and
`f i j c < f i j` on the interior of `A j`. Then every part is the parent cut by the cone at `c`:
`A i = P ∩ {x | f i j x ≤ f i j c for every j ≠ i}`. Proof: `⊆` is the hypothesis. For `⊇`, the set `K` on the right is
convex and contains `A i`, so it is the closure of its interior; a point of the interior of `K` outside the closed set `A i`
has an open neighbourhood `V` in `K` missing `A i`; `V` lies in the union of the closed parts, so by Baire's theorem it meets
the interior of some `A j`, `j ≠ i`, where `f i j > f i j c`, against `V ⊆ K`. -/
theorem part_eq_parent_inter_cone [CompleteSpace E] {ι : Type*} [Countable ι] (P : Set E) (A : ι → Set E) (c : E)
    (f : ι → ι → E →L[ℝ] ℝ) (hP : P = ⋃ j, A j) (hPc : Convex ℝ P) (hcl : ∀ j, IsClosed (A j))
    (hint : ∀ j, (interior (A j)).Nonempty)
    (hle : ∀ i j, i ≠ j → ∀ x ∈ A i, f i j x ≤ f i j c)
    (hlt : ∀ i j, i ≠ j → ∀ y ∈ interior (A j), f i j c < f i j y) (i : ι) :
    A i = P ∩ {x | ∀ j, j ≠ i → f i j x ≤ f i j c} := by
  set K := P ∩ {x | ∀ j, j ≠ i → f i j x ≤ f i j c} with hK
  have hsub : A i ⊆ K := fun x hx => ⟨hP ▸ Set.mem_iUnion.2 ⟨i, hx⟩, fun j hj => hle i j (Ne.symm hj) x hx⟩
  refine le_antisymm hsub ?_
  have hKc : Convex ℝ K := by
    refine hPc.inter ?_
    intro x hx y hy a b ha hb hab j hj
    have h1 := mul_le_mul_of_nonneg_left (hx j hj) ha
    have h2 := mul_le_mul_of_nonneg_left (hy j hj) hb
    have h3 : (f i j) c = a * (f i j) c + b * (f i j) c := by rw [← add_mul, hab, one_mul]
    simp only [map_add, map_smul, smul_eq_mul]
    linarith
  have hKi : (interior K).Nonempty := (hint i).mono (interior_mono hsub)
  have hint_sub : interior K ⊆ A i := by
    intro y hy
    by_contra hyA
    set V := interior K ∩ (A i)ᶜ
    have hVo : IsOpen V := isOpen_interior.inter (hcl i).isOpen_compl
    let g : Option ι → Set E := fun o => match o with | none => Vᶜ | some j => A j
    have hgc : ∀ o, IsClosed (g o) := by
      intro o; cases o with
      | none => exact hVo.isClosed_compl
      | some j => exact hcl j
    have hgU : ⋃ o, g o = Set.univ := by
      refine Set.eq_univ_of_forall fun x => ?_
      by_cases hx : x ∈ V
      · have hxK : x ∈ K := interior_subset hx.1
        have hxP : x ∈ P := hxK.1
        rw [hP] at hxP
        obtain ⟨j, hj⟩ := Set.mem_iUnion.1 hxP
        exact Set.mem_iUnion.2 ⟨some j, hj⟩
      · exact Set.mem_iUnion.2 ⟨none, hx⟩
    have hd := dense_iUnion_interior_of_closed hgc hgU
    obtain ⟨z, hzV, hz⟩ := hd.inter_open_nonempty V hVo ⟨y, hy, hyA⟩
    obtain ⟨o, ho⟩ := Set.mem_iUnion.1 hz
    cases o with
    | none => exact (interior_subset ho : z ∈ Vᶜ) hzV
    | some j =>
      have hzj : z ∈ interior (A j) := ho
      by_cases hji : j = i
      · subst hji; exact hzV.2 (interior_subset hzj)
      · have h1 := hlt i j (Ne.symm hji) z hzj
        have h2 := (interior_subset hzV.1 : z ∈ K).2 j hji
        linarith
  calc K ⊆ closure K := subset_closure
    _ = closure (interior K) := (hKc.closure_interior_eq_closure_of_nonempty_interior hKi).symm
    _ ⊆ A i := closure_minimal hint_sub (hcl i)

/-- **Lemma 1, complete.** If a convex parent is the union of countably many closed convex parts with non-empty, pairwise
disjoint interiors, all containing the centre `c` (for instance images of one part under isometries fixing `c`, see
`centre_mem_part`), then there are non-zero functionals `f i j` such that every part is the parent cut by the cone
`{x | f i j x ≤ f i j c, j ≠ i}` at `c`: a convex cone at the centre, polyhedral when there are finitely many parts. -/
theorem parts_are_parent_cut_by_cones [CompleteSpace E] {ι : Type*} [Countable ι] (P : Set E) (A : ι → Set E) (c : E)
    (hP : P = ⋃ j, A j) (hPc : Convex ℝ P) (hA : ∀ j, Convex ℝ (A j)) (hcl : ∀ j, IsClosed (A j))
    (hint : ∀ j, (interior (A j)).Nonempty)
    (hdisj : Pairwise fun i j => Disjoint (interior (A i)) (interior (A j))) (hc : ∀ j, c ∈ A j) :
    ∃ f : ι → ι → E →L[ℝ] ℝ, (∀ i j, i ≠ j → f i j ≠ 0) ∧
      ∀ i, A i = P ∩ {x | ∀ j, j ≠ i → f i j x ≤ f i j c} := by
  classical
  have h : ∀ i j, i ≠ j → ∃ f : E →L[ℝ] ℝ, f ≠ 0 ∧ (∀ x ∈ A i, f x ≤ f c) ∧ (∀ y ∈ interior (A j), f c < f y) :=
    fun i j hij => central_separation_strict c (hA i) (hA j) (hint i) (hint j) (hdisj hij) (hc i) (hc j)
  choose F hF0 hFle hFlt using h
  let f : ι → ι → E →L[ℝ] ℝ := fun i j => if hij : i = j then 0 else F i j hij
  have hf : ∀ i j (hij : i ≠ j), f i j = F i j hij := fun i j hij => by simp [f, hij]
  refine ⟨f, fun i j hij => by rw [hf i j hij]; exact hF0 i j hij, fun i => ?_⟩
  exact part_eq_parent_inter_cone P A c f hP hPc hcl hint
    (fun i j hij x hx => by rw [hf i j hij]; exact hFle i j hij x hx)
    (fun i j hij y hy => by rw [hf i j hij]; exact hFlt i j hij y hy) i

end Separation

section Euler

/-- the identity behind Lemma 2, for any list of vertex orbits `(d, s)` -/
theorem orbit_sum_identity (K : ℚ) (orb : List (ℚ × ℚ)) (hs : ∀ o ∈ orb, o.2 ≠ 0) :
    K * (orb.map (fun o => (o.1 / 2 - 1) / o.2)).sum =
      (orb.map (fun o => o.1 * K / o.2)).sum / 2 - (orb.map (fun o => K / o.2)).sum := by
  induction orb with
  | nil => simp
  | cons o t ih =>
    have ho : o.2 ≠ 0 := hs o (by simp)
    have ht : ∀ o ∈ t, o.2 ≠ 0 := fun x hx => hs x (by simp [hx])
    simp only [List.map_cons, List.sum_cons]
    rw [mul_add, ih ht]
    field_simp
    ring

/-- **Lemma 2 (Euler count).** `V - E + F = 2` with `V = ∑ |K| / s_i`, `2E = ∑ d_i |K| / s_i`, `F = |K| / |S|` gives
`∑ (d_i / 2 - 1) / s_i = 1 / |S| - 2 / |K|`. -/
theorem euler_orbit_count (K S : ℚ) (hK : K ≠ 0) (hS : S ≠ 0) (orb : List (ℚ × ℚ)) (hs : ∀ o ∈ orb, o.2 ≠ 0)
    (V E F : ℚ) (hV : V = (orb.map (fun o => K / o.2)).sum) (hE : 2 * E = (orb.map (fun o => o.1 * K / o.2)).sum)
    (hF : F = K / S) (heul : V - E + F = 2) :
    (orb.map (fun o => (o.1 / 2 - 1) / o.2)).sum = 1 / S - 2 / K := by
  have h := orbit_sum_identity K orb hs
  rw [← hV, ← hE] at h
  have h2 : K * (orb.map (fun o => (o.1 / 2 - 1) / o.2)).sum = K * (1 / S - 2 / K) := by
    rw [h]; field_simp; rw [hF] at heul; field_simp at heul; linarith
  exact mul_left_cancel₀ hK h2

/-- a vertex orbit: degree `d`, stabiliser order `s`, kind `0` (on a rotation axis), `1` (on a mirror only), `2` (free) -/
structure Orb where
  d : ℕ
  s : ℕ
  kind : ℕ

/-- the Euler term of an orbit -/
def Orb.term (o : Orb) : ℚ := ((o.d : ℚ) / 2 - 1) / o.s

/-- **Corollary of Lemma 2 (one free orbit, three kinds).** -/
theorem one_free_orbit (K S : ℕ) (hK : 0 < K) (hS : 0 < S) (orb : List Orb)
    (hd : ∀ o ∈ orb, 3 ≤ o.d) (hs : ∀ o ∈ orb, 0 < o.s)
    (hkind : ∀ o ∈ orb, o.kind = 0 ∨ (o.kind = 1 ∧ o.s = 2) ∨ (o.kind = 2 ∧ o.s = 1))
    (hpar : ∀ o ∈ orb, o.kind = 1 → o.d % 2 = 1 → 2 ∣ S)
    (heq : (orb.map Orb.term).sum = 1 / (S : ℚ) - 2 / K) :
    (orb.filter (fun o => o.kind ≠ 0)).length ≤ 1 ∧
      ∀ o ∈ orb, o.kind ≠ 0 →
        (o.kind = 2 ∧ o.d = 3 ∧ S = 1) ∨ (o.kind = 1 ∧ o.d = 4 ∧ S = 1) ∨ (o.kind = 1 ∧ o.d = 3 ∧ S = 2) := by
  have hnn : ∀ o ∈ orb, 0 ≤ o.term := by
    intro o ho
    have h3 : (3 : ℚ) ≤ o.d := by exact_mod_cast hd o ho
    have hs0 : (0 : ℚ) < o.s := by exact_mod_cast hs o ho
    unfold Orb.term; apply div_nonneg _ hs0.le; linarith
  have hnnm : ∀ x ∈ orb.map Orb.term, 0 ≤ x := by
    intro x hx; obtain ⟨o, ho, rfl⟩ := List.mem_map.1 hx; exact hnn o ho
  have hKq : (0 : ℚ) < K := by exact_mod_cast hK
  have hSq : (1 : ℚ) ≤ S := by exact_mod_cast hS
  have hK2 : 0 < 2 / (K : ℚ) := by positivity
  have htot : (orb.map Orb.term).sum < 1 / (S : ℚ) := by rw [heq]; linarith
  have hS1 : 1 / (S : ℚ) ≤ 1 := by rw [div_le_one (by linarith)]; exact hSq
  -- bounds for one orbit that is not on an axis
  have hlow : ∀ o ∈ orb, o.kind ≠ 0 → (1 / 4 : ℚ) ≤ o.term ∧ (S = 1 → (1 / 2 : ℚ) ≤ o.term) := by
    intro o ho hk
    have h3 : (3 : ℚ) ≤ o.d := by exact_mod_cast hd o ho
    rcases hkind o ho with h | ⟨h1, h2⟩ | ⟨h1, h2⟩
    · exact absurd h hk
    · unfold Orb.term; rw [h2]; push_cast
      refine ⟨by linarith, fun hS1 => ?_⟩
      have hev : o.d % 2 = 0 := by
        rcases Nat.mod_two_eq_zero_or_one o.d with h | h
        · exact h
        · have := hpar o ho h1 h; rw [hS1] at this; exact absurd this (by norm_num)
      have h4 : 4 ≤ o.d := by have := hd o ho; omega
      have : (4 : ℚ) ≤ o.d := by exact_mod_cast h4
      linarith
    · unfold Orb.term; rw [h2]; push_cast; rw [div_one]; exact ⟨by linarith, fun _ => by linarith⟩
  have hS2 : 2 ≤ S → 1 / (S : ℚ) ≤ 1 / 2 := by
    intro h; have : (2 : ℚ) ≤ S := by exact_mod_cast h
    exact one_div_le_one_div_of_le (by norm_num) this
  constructor
  · by_contra hlen
    push Not at hlen
    obtain ⟨a, b, rest, hab⟩ : ∃ a b rest, orb.filter (fun o => o.kind ≠ 0) = a :: b :: rest := by
      cases hl : orb.filter (fun o => o.kind ≠ 0) with
      | nil => rw [hl] at hlen; simp at hlen
      | cons a t =>
        cases t with
        | nil => rw [hl] at hlen; simp at hlen
        | cons b rest => exact ⟨a, b, rest, rfl⟩
    have hsub : ((orb.filter (fun o => o.kind ≠ 0)).map Orb.term).Sublist (orb.map Orb.term) :=
      (List.filter_sublist).map _
    have hmemA : a ∈ orb.filter (fun o => o.kind ≠ 0) := by rw [hab]; simp
    have hmemB : b ∈ orb.filter (fun o => o.kind ≠ 0) := by rw [hab]; simp
    simp only [List.mem_filter, decide_eq_true_eq] at hmemA hmemB
    have hrest : 0 ≤ (rest.map Orb.term).sum := by
      apply List.sum_nonneg; intro x hx; obtain ⟨o, ho, rfl⟩ := List.mem_map.1 hx
      have : o ∈ orb.filter (fun o => o.kind ≠ 0) := by rw [hab]; simp [ho]
      exact hnn o (List.mem_filter.1 this).1
    have hsum : a.term + b.term ≤ (orb.map Orb.term).sum := by
      have hs' := hsub.sum_le_sum hnnm
      rw [hab] at hs'; simp only [List.map_cons, List.sum_cons] at hs'; linarith
    rcases Nat.lt_or_ge S 2 with h | h
    · have hS1' : S = 1 := by omega
      have := (hlow a hmemA.1 hmemA.2).2 hS1'
      have := (hlow b hmemB.1 hmemB.2).2 hS1'
      rw [hS1'] at htot; push_cast at htot; linarith
    · have := (hlow a hmemA.1 hmemA.2).1
      have := (hlow b hmemB.1 hmemB.2).1
      have := hS2 h; linarith
  · intro o ho hk
    have hone : o.term ≤ (orb.map Orb.term).sum := List.single_le_sum hnnm _ (List.mem_map_of_mem ho)
    have h3 : (3 : ℚ) ≤ o.d := by exact_mod_cast hd o ho
    rcases hkind o ho with h | ⟨h1, h2⟩ | ⟨h1, h2⟩
    · exact absurd h hk
    · -- on a mirror: term = d/4 - 1/2
      have ht : o.term = (o.d : ℚ) / 4 - 1 / 2 := by unfold Orb.term; rw [h2]; push_cast; ring
      have hd6 : o.d < 6 := by
        by_contra hc; push Not at hc
        have : (6 : ℚ) ≤ o.d := by exact_mod_cast hc
        linarith
      rcases Nat.mod_two_eq_zero_or_one o.d with hp | hp
      · have h4 : o.d = 4 := by have := hd o ho; omega
        right; left; refine ⟨h1, h4, ?_⟩
        by_contra hS'
        have : 2 ≤ S := by omega
        have := hS2 this; rw [ht, h4] at hone; push_cast at hone; linarith
      · have h2S := hpar o ho h1 hp
        have hS2' : 2 ≤ S := by obtain ⟨m, hm⟩ := h2S; omega
        have hle := hS2 hS2'
        have h3' : o.d = 3 := by
          by_contra hc
          have : o.d = 5 := by have := hd o ho; omega
          rw [ht, this] at hone; push_cast at hone; linarith
        right; right; refine ⟨h1, h3', ?_⟩
        -- 1/4 < 1/S and 2 ∣ S give S = 2
        rw [ht, h3'] at hone; push_cast at hone
        have hlt : (1 : ℚ) / 4 < 1 / S := by linarith
        have hS4 : S < 4 := by
          by_contra hc; push Not at hc
          have : (4 : ℚ) ≤ S := by exact_mod_cast hc
          have := one_div_le_one_div_of_le (by norm_num : (0 : ℚ) < 4) this; linarith
        obtain ⟨m, hm⟩ := h2S; omega
    · -- free: term = d/2 - 1
      have ht : o.term = (o.d : ℚ) / 2 - 1 := by unfold Orb.term; rw [h2]; push_cast; ring
      have hd4 : o.d = 3 := by
        by_contra hc
        have : 4 ≤ o.d := by have := hd o ho; omega
        have : (4 : ℚ) ≤ o.d := by exact_mod_cast this
        linarith
      left; refine ⟨h1, hd4, ?_⟩
      by_contra hS'
      have := hS2 (by omega); rw [ht, hd4] at hone; push_cast at hone; linarith


/-- **Control (the parity hypothesis is needed).** Two mirror orbits of degree 3 with `|S| = 1`, `|K| = 4` satisfy every
other hypothesis of `one_free_orbit` and the Euler identity, yet there are two orbits off the axes. (Geometrically they
cannot occur: a mirror vertex of odd degree puts a reflection into the tile stabiliser.) -/
theorem parity_hypothesis_needed : ∃ orb : List Orb, (∀ o ∈ orb, 3 ≤ o.d) ∧ (∀ o ∈ orb, 0 < o.s) ∧
    (∀ o ∈ orb, o.kind = 0 ∨ (o.kind = 1 ∧ o.s = 2) ∨ (o.kind = 2 ∧ o.s = 1)) ∧
    (orb.map Orb.term).sum = 1 / ((1 : ℕ) : ℚ) - 2 / ((4 : ℕ) : ℚ) ∧
    1 < (orb.filter (fun o => o.kind ≠ 0)).length := by
  refine ⟨[⟨3, 2, 1⟩, ⟨3, 2, 1⟩], ?_, ?_, ?_, ?_, ?_⟩
  · simp
  · simp
  · simp
  · simp [Orb.term]; norm_num
  · decide

end Euler

end GoldbergRevisited.T1

#print axioms GoldbergRevisited.T1.central_separation
#print axioms GoldbergRevisited.T1.parts_separated_by_central_plane
#print axioms GoldbergRevisited.T1.euler_orbit_count
#print axioms GoldbergRevisited.T1.one_free_orbit
#print axioms GoldbergRevisited.T1.parity_hypothesis_needed
#print axioms GoldbergRevisited.T1.central_separation_strict
#print axioms GoldbergRevisited.T1.part_eq_parent_inter_cone
#print axioms GoldbergRevisited.T1.parts_are_parent_cut_by_cones
