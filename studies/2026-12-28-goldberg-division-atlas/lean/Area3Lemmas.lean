import GoldbergRevisited.P7Halves
/-!
# Area 3 (29 Dec 2026): the lemmas behind the connections of the Goldberg concordance

Every "1/k of" connection of the concordance is one of three statements about a space-filler `Q`:

* `fillsSpace_centralHalf` (**central-half lemma**): if `Q` fills space and is symmetric in a point `c` (`z ∈ Q → 2c - z ∈ Q`),
  every half of `Q` by a plane through `c` fills space. One line from `fillsSpace_half` (Part III) with the point reflection.
* `fillsSpace_orbitCone` (**orbit-cone lemma**): if `Q` fills space, and isometries `τ 0, …, τ n` fixing the origin map `Q`
  onto itself and permute the points `u 0, …, u n` with `τ j (u 0) = u j`, then the part of `Q` in the cone
  `{z | ⟨u k, z⟩ ≤ ⟨u 0, z⟩ for every k}` (the points nearer to `u 0` than to any other `u k`) fills space. The cones of the
  `u j` cover space, and two of them lie on the two sides of the plane `⟨u k - u j, z⟩ = 0`. Thirds, quarters, sixths and
  24ths about an axis or a corner of the parent are all of this form (`fillsSpace_inter_of_cover` of Part III with the cover
  and the disjointness proved once).
* `isTiling_union` (**union lemma**): if the tiles of a tiling by `P` are grouped (`e : κ × Fin m ≃ ι`) into clusters
  `h a '' K`, `K = ⋃ j, τ j '' P` convex, then the clusters tile. `fillsSpace_cellUnion`: the case of a lattice tiling whose
  fundamental cluster is convex.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set MeasureTheory

/-! ## The central-half lemma -/

/-- **central-half lemma**: a space-filler symmetric in the point `c` is halved into space-fillers by every plane through `c` -/
theorem fillsSpace_centralHalf {Q : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q) (hQv : Convex ℝ Q) (c : Space)
    (hsym : ∀ z ∈ Q, c + c - z ∈ Q) {n : Space} (hn : n ≠ 0) :
    FillsSpace (Q ∩ {z | inner ℝ n z ≤ inner ℝ n c}) := by
  have hap : ∀ z, AffineIsometryEquiv.pointReflection ℝ c z = c + c - z := fun z => by
    rw [AffineIsometryEquiv.pointReflection_apply, vsub_eq_sub, vadd_eq_add]; abel
  have hinv : ∀ z, AffineIsometryEquiv.pointReflection ℝ c (AffineIsometryEquiv.pointReflection ℝ c z) = z := fun z => by
    rw [hap, hap]; abel
  refine fillsSpace_half hQ hQc hQv (AffineIsometryEquiv.pointReflection ℝ c) (image_eq_of_invol hinv ?_) hinv hn
    (inner ℝ n c) ?_
  · rintro _ ⟨z, hz, rfl⟩; rw [hap]; exact hsym z hz
  · intro z; rw [hap, inner_sub_right, inner_add_right]; ring

/-- the central-half lemma for a centre at the origin -/
theorem fillsSpace_centralHalf0 {Q : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q) (hQv : Convex ℝ Q)
    (hsym : ∀ z ∈ Q, -z ∈ Q) {n : Space} (hn : n ≠ 0) : FillsSpace (Q ∩ {z | inner ℝ n z ≤ 0}) := by
  have h := fillsSpace_centralHalf hQ hQc hQv 0 (fun z hz => by simpa using hsym z hz) hn
  simpa using h

/-! ## Isometries fixing the origin -/

theorem inner_isoR0 (A : Fin 3 → Fin 3 → ℝ) (h : OrthoR A) (x y : Space) :
    inner ℝ (isoR A h 0 x) (isoR A h 0 y) = inner ℝ x y := by
  rw [isoR_apply, isoR_apply, zero_add, zero_add]
  exact (⟨matL A, fun z => norm_matL h z⟩ : Space →ₗᵢ[ℝ] Space).inner_map_map x y

/-- an isometry that maps `Q` into itself and has an inverse that does so maps `Q` onto itself -/
theorem image_eq_of_inv {τ ρ : Space ≃ᵃⁱ[ℝ] Space} {Q : Set Space} (hτ : τ '' Q ⊆ Q) (hρ : ρ '' Q ⊆ Q)
    (h : ∀ z, τ (ρ z) = z) : τ '' Q = Q :=
  hτ.antisymm fun z hz => ⟨ρ z, hρ ⟨z, hz, rfl⟩, h z⟩

/-! ## The orbit-cone lemma -/

/-- the cone of the points at least as near to `u 0` as to every `u k` (for `u k` of equal length) -/
def orbitCone {n : ℕ} (u : Fin (n + 1) → Space) : Set Space := {z | ∀ k, inner ℝ (u k) z ≤ inner ℝ (u 0) z}

theorem orbitCone_eq {n : ℕ} (u : Fin (n + 1) → Space) :
    orbitCone u = ⋂ k, {z | inner ℝ (u k - u 0) z ≤ 0} := by
  ext z
  rw [mem_iInter]
  change (∀ k, inner ℝ (u k) z ≤ inner ℝ (u 0) z) ↔ ∀ k, inner ℝ (u k - u 0) z ≤ 0
  refine forall_congr' fun k => ?_
  rw [inner_sub_left]; constructor <;> intro h <;> linarith

theorem isClosed_orbitCone {n : ℕ} (u : Fin (n + 1) → Space) : IsClosed (orbitCone u) := by
  rw [orbitCone_eq]; exact isClosed_iInter fun k => isClosed_halfSpace _ _

theorem convex_orbitCone {n : ℕ} (u : Fin (n + 1) → Space) : Convex ℝ (orbitCone u) := by
  rw [orbitCone_eq]; exact convex_iInter fun k => convex_halfSpace _ _

/-- **orbit-cone lemma**: the part of a space-filler `Q` nearest to `u 0` among the points `u j = τ j (u 0)`, for isometries
`τ j` fixing the origin that map `Q` onto itself and the set of the `u j` into itself, fills space -/
theorem fillsSpace_orbitCone {n : ℕ} {Q : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q) (hQv : Convex ℝ Q)
    (u : Fin (n + 1) → Space) (hu : Function.Injective u) (τ : Fin (n + 1) → Space ≃ᵃⁱ[ℝ] Space)
    (hin : ∀ j x y, inner ℝ (τ j x) (τ j y) = inner ℝ x y) (hτQ : ∀ j, τ j '' Q = Q)
    (hτ0 : ∀ j, τ j (u 0) = u j) (hperm : ∀ j k, ∃ m, τ j (u k) = u m) : FillsSpace (Q ∩ orbitCone u) := by
  -- each `τ j` maps the finite set of the `u k` into itself and is injective, so it maps it onto itself
  have hsurj : ∀ j k, ∃ m, τ j (u m) = u k := by
    intro j
    choose f hf using hperm j
    have finj : Function.Injective f := fun a b hab => hu ((τ j).injective (by rw [hf a, hf b, hab]))
    intro k
    obtain ⟨m, rfl⟩ := Finite.injective_iff_surjective.mp finj k
    exact ⟨m, hf m⟩
  -- the image of the cone of `u 0` under `τ j` lies in the cone of `u j`
  have himg : ∀ j, ∀ x ∈ orbitCone u, ∀ k, inner ℝ (u k) (τ j x) ≤ inner ℝ (u j) (τ j x) := by
    intro j x hx k
    obtain ⟨m, hm⟩ := hsurj j k
    calc inner ℝ (u k) (τ j x) = inner ℝ (u m) x := by rw [← hm, hin]
      _ ≤ inner ℝ (u 0) x := hx m
      _ = inner ℝ (u j) (τ j x) := by rw [← hτ0 j, hin]
  refine fillsSpace_inter_of_cover hQ hQc hQv (isClosed_orbitCone u) (convex_orbitCone u) τ
    (fun j => (hτQ j).subset) ?_ ?_
  · intro z hz
    obtain ⟨j, hj⟩ := Finite.exists_max (fun k => inner ℝ (u k) z)
    have hz' : z ∈ τ j '' Q := by rw [hτQ j]; exact hz
    obtain ⟨x, hx, rfl⟩ := hz'
    refine ⟨j, x, ⟨hx, fun k => ?_⟩, rfl⟩
    obtain ⟨m, hm⟩ := hperm j k
    calc inner ℝ (u k) x = inner ℝ (u m) (τ j x) := by rw [← hm, hin]
      _ ≤ inner ℝ (u j) (τ j x) := hj m
      _ = inner ℝ (u 0) x := by rw [← hτ0 j, hin]
  · intro j k hjk
    refine disjoint_interior_of_sides (N := u k - u j) (sub_ne_zero.mpr fun h => hjk (hu h).symm) (c := 0) ?_ ?_
    · rintro _ ⟨x, hx, rfl⟩; rw [inner_sub_left]; linarith [himg j x hx k]
    · rintro _ ⟨x, hx, rfl⟩; rw [inner_sub_left]; linarith [himg k x hx j]

/-! ## The union lemma -/

/-- **union lemma**: if the tiles `g i '' P` of a tiling are grouped, by a bijection `e : κ × Fin m → ι`, into the clusters
`h a '' K` with `K = ⋃ j, τ j '' P` (`g (e (a, j)) = h a ∘ τ j`) and `K` is convex, the clusters tile space -/
theorem isTiling_union {ι κ : Type} {m : ℕ} {P K : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space} (hP : IsTiling P g)
    (τ : Fin m → Space ≃ᵃⁱ[ℝ] Space) (h : κ → Space ≃ᵃⁱ[ℝ] Space) (e : κ × Fin m → ι) (he : Function.Bijective e)
    (hg : ∀ a j z, g (e (a, j)) z = h a (τ j z)) (hK : K = ⋃ j, τ j '' P) (hKv : Convex ℝ K) : IsTiling K h := by
  obtain ⟨⟨hPc, hPv, hPi⟩, hι, hcov, hdis, hfin⟩ := hP
  have himg : ∀ a j, g (e (a, j)) '' P = h a '' (τ j '' P) := fun a j => by
    rw [image_image]; exact image_congr fun z _ => hg a j z
  have hsubK : ∀ a j, g (e (a, j)) '' P ⊆ h a '' K := fun a j => by
    rw [himg, hK]; exact image_mono (subset_iUnion (fun j => τ j '' P) j)
  have hKu : ∀ a, h a '' K = ⋃ j, g (e (a, j)) '' P := fun a => by
    rw [hK, image_iUnion]; exact iUnion_congr fun j => (himg a j).symm
  -- an index exists
  obtain ⟨i0, -⟩ := mem_iUnion.mp (hcov.symm ▸ mem_univ (0 : Space))
  obtain ⟨⟨a0, j0⟩, -⟩ := he.2 i0
  refine ⟨⟨?_, hKv, ?_⟩, ?_, ?_, ?_, ?_⟩
  · rw [hK]; exact isCompact_iUnion fun j => hPc.image (τ j).continuous
  · have h1 : (interior (τ j0 '' P)).Nonempty := by rw [interior_isometry_image]; exact hPi.image _
    exact h1.mono (interior_mono (hK ▸ subset_iUnion (fun j => τ j '' P) j0))
  · exact Function.Injective.countable (f := fun a : κ => e (a, j0))
      (fun a b hab => (Prod.mk.inj (he.1 hab)).1)
  · rw [eq_univ_iff_forall]; intro z
    obtain ⟨i, hi⟩ := mem_iUnion.mp (hcov.symm ▸ mem_univ z)
    obtain ⟨⟨a, j⟩, rfl⟩ := he.2 i
    exact mem_iUnion.mpr ⟨a, hsubK a j hi⟩
  · intro a b hab
    rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
    apply interior_eq_empty_of_null
    rw [hKu a, hKu b]
    refine measure_mono_null (t := ⋃ j, ⋃ k, g (e (a, j)) '' P ∩ g (e (b, k)) '' P) ?_ ?_
    · rintro z ⟨hz1, hz2⟩
      obtain ⟨j, hj⟩ := mem_iUnion.mp hz1
      obtain ⟨k, hk⟩ := mem_iUnion.mp hz2
      exact mem_iUnion.mpr ⟨j, mem_iUnion.mpr ⟨k, hj, hk⟩⟩
    · refine measure_iUnion_null fun j => measure_iUnion_null fun k => ?_
      have hne : e (a, j) ≠ e (b, k) := fun hh => hab (Prod.mk.inj (he.1 hh)).1
      refine volume_eq_zero_of_interior_eq_empty
        ((hPv.affine_image (g (e (a, j))).toAffineEquiv.toAffineMap).inter
          (hPv.affine_image (g (e (b, k))).toAffineEquiv.toAffineMap))
        ((hPc.image (g (e (a, j))).continuous).isClosed.inter (hPc.image (g (e (b, k))).continuous).isClosed) ?_
      rw [interior_inter]; exact Set.disjoint_iff_inter_eq_empty.mp (hdis hne)
  · intro B hB
    refine (((hfin B hB).preimage he.1.injOn).image Prod.fst).subset ?_
    rintro a ⟨z, hz, hzB⟩
    rw [hKu a] at hz
    obtain ⟨j, hj⟩ := mem_iUnion.mp hz
    exact ⟨(a, j), ⟨z, hj, hzB⟩, rfl⟩

/-- the union lemma for a lattice tiling: if the fundamental cluster `⋃ k, g k '' P` is convex, it fills space -/
theorem fillsSpace_cellUnion {m : ℕ} {P : Set Space} (g : Fin m → Space ≃ᵃⁱ[ℝ] Space) (b : Fin 3 → Space)
    (hP : IsTiling P (fun p : Fin m × (Fin 3 → ℤ) => (g p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR b p.2))))
    (hKv : Convex ℝ (⋃ k, g k '' P)) : FillsSpace (⋃ k, g k '' P) :=
  ⟨Fin 3 → ℤ, fun x => AffineIsometryEquiv.constVAdd ℝ Space (latR b x),
    isTiling_union hP g _ Prod.swap Prod.swap_bijective (fun _ _ _ => rfl) rfl hKv⟩

#print axioms fillsSpace_centralHalf
#print axioms fillsSpace_centralHalf0
#print axioms fillsSpace_orbitCone
#print axioms isTiling_union
#print axioms fillsSpace_cellUnion
end GoldbergRevisited
