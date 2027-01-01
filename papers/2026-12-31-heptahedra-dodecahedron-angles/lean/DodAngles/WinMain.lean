module

public import DodAngles.WinD0
public import DodAngles.WinD1
public import DodAngles.WinD2
public import DodAngles.WinD3
public import DodAngles.WinD4
public import DodAngles.WinD5
public import DodAngles.WinD6
public import DodAngles.WinD7
public import DodAngles.WinD8
public import DodAngles.WinD9
public import DodAngles.WinD10
public import DodAngles.WinD11
public import DodAngles.WinD12
public import DodAngles.WinD13
public import DodAngles.WinD14
public import DodAngles.WinD15
public import DodAngles.WinD16
public import DodAngles.WinD17
public import DodAngles.WinD18
public import DodAngles.WinD19
public import DodAngles.WinD20
public import DodAngles.WinD21
public import DodAngles.WinD22
public import DodAngles.WinNE

@[expose] public section

/-!
# Theorem 4(a) of the paper: exactly 156 of the 2256 ordered pairs of middle cones have a non-empty window

`win j i` (module `WinCert`): a ray strictly inside middle cone `j`, in no mirror plane, lies in the class of a ray
strictly inside middle cone `i`. The mirror classes are left out, as in Theorem 2, where they are counted apart
(`M(n)`); with them, the 12 ordered pairs of cones that share a mirror segment `β = γ` would also count.

* `windows`: for every ordered pair `(j, i)` of different middle cones, `win j i ↔ (j, i) ∈ nonEmptyW`;
* `nonEmptyW_length`, `nonEmptyW_nodup`: 156 different pairs; `midPairs_length`: 2256 ordered pairs in all;
* `windows_disjoint`: if `(i1, i2)` has an empty window, no ray of a cone `j` (in no mirror plane) shares its class
  with rays strictly inside both `i1` and `i2` (used for the two linear partners of one cone, module `PropS`).

The data (`WinD0` to `WinD22`, in the order of `midPairs`): for the non-empty windows, exact witnesses; for the empty
ones, Positivstellensatz certificates of degree 0 (1584 pairs), 1 (480), 2 (24), and, for the 12 pairs of cones with
one mirror segment, of degree 2 on the two halves of the first cone; all checked by the kernel (`decide +kernel`).

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

/-- The 2256 ordered pairs of different middle cones (indices of `PB`). -/
def midPairs : List (ℕ × ℕ) := midI.flatMap (fun j => (midI.filter (fun i => i != j)).map (fun i => (j, i)))

lemma midPairs_length : midPairs.length = 2256 := by decide +kernel

lemma mem_midPairs {j i : ℕ} (hj : j ∈ midI) (hi : i ∈ midI) (hji : j ≠ i) : (j, i) ∈ midPairs := by
  simp only [midPairs, List.mem_flatMap, List.mem_map, List.mem_filter, bne_iff_ne, ne_eq, Prod.mk.injEq]
  exact ⟨j, hj, i, ⟨hi, fun h => hji h.symm⟩, rfl, rfl⟩

def allD : List (ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)) :=
  WinD0D ++ WinD1D ++ WinD2D ++ WinD3D ++ WinD4D ++ WinD5D ++ WinD6D ++ WinD7D ++
  WinD8D ++ WinD9D ++ WinD10D ++ WinD11D ++ WinD12D ++ WinD13D ++ WinD14D ++ WinD15D ++
  WinD16D ++ WinD17D ++ WinD18D ++ WinD19D ++ WinD20D ++ WinD21D ++ WinD22D

lemma allD_ok : allD.all entOK = true := by
  simp only [allD, List.all_append, WinD0D_ok, WinD1D_ok, WinD2D_ok, WinD3D_ok, WinD4D_ok, WinD5D_ok, WinD6D_ok, WinD7D_ok, WinD8D_ok, WinD9D_ok, WinD10D_ok, WinD11D_ok, WinD12D_ok, WinD13D_ok, WinD14D_ok, WinD15D_ok, WinD16D_ok, WinD17D_ok, WinD18D_ok, WinD19D_ok, WinD20D_ok, WinD21D_ok, WinD22D_ok, Bool.and_self]

lemma allD_keys : allD.map (fun x => (x.1, x.2.1)) = midPairs := by decide +kernel

lemma nonEmptyW_eq : (allD.filter (fun x => x.2.2.1 == 0)).map (fun x => (x.1, x.2.1)) = nonEmptyW := by
  decide +kernel

lemma nonEmptyW_length : nonEmptyW.length = 156 := by decide +kernel

lemma nonEmptyW_nodup : nonEmptyW.Nodup := by decide +kernel

lemma nonEmptyW_sub {p : ℕ × ℕ} (h : p ∈ nonEmptyW) : p ∈ midPairs := by
  rw [← nonEmptyW_eq] at h
  rw [← allD_keys]
  obtain ⟨x, hx, rfl⟩ := List.mem_map.mp h
  exact List.mem_map.mpr ⟨x, (List.mem_filter.mp hx).1, rfl⟩

/-- **Theorem 4(a)**, windows: for every ordered pair of different middle cones, the window is non-empty exactly for the
156 listed pairs. -/
theorem windows {j i : ℕ} (hj : j ∈ midI) (hi : i ∈ midI) (hji : j ≠ i) : win j i ↔ (j, i) ∈ nonEmptyW := by
  have hp := mem_midPairs hj hi hji
  rw [← allD_keys] at hp
  obtain ⟨x, hx, hxe⟩ := List.mem_map.mp hp
  simp only [Prod.mk.injEq] at hxe
  obtain ⟨rfl, rfl⟩ := hxe
  have hok := List.all_eq_true.mp allD_ok x hx
  by_cases h0 : x.2.2.1 = 0
  · have hm : (x.1, x.2.1) ∈ nonEmptyW := by
      rw [← nonEmptyW_eq]
      exact List.mem_map.mpr ⟨x, List.mem_filter.mpr ⟨hx, by simp [h0]⟩, rfl⟩
    exact ⟨fun _ => hm, fun _ => entOK_win hok h0⟩
  · refine ⟨fun hw => absurd hw (entOK_not_win hok h0), fun hm => ?_⟩
    rw [← nonEmptyW_eq] at hm
    obtain ⟨y, hy, hye⟩ := List.mem_map.mp hm
    obtain ⟨hy1, hy2⟩ := List.mem_filter.mp hy
    have hw := entOK_win (List.all_eq_true.mp allD_ok y hy1) (by simpa using hy2)
    simp only [Prod.mk.injEq] at hye
    rw [hye.1, hye.2] at hw
    exact absurd hw (entOK_not_win hok h0)

/-- Rays in one class: a point in a mirror plane makes every point of its class lie in it. -/
lemma mirror_of_sd {X Y : ZV} (h : sameDir X Y) (hY : inMirror Y) : inMirror X := by
  obtain ⟨b, hb, hc⟩ := hY
  obtain ⟨t, ht, e1, e2, e3⟩ := par_of_sd h
  refine ⟨b, hb, ?_⟩
  rw [zv_eq_zero_iff] at hc ⊢
  obtain ⟨c1, c2, c3⟩ := hc
  simp only [zvCross, ev_sub, ev_mul] at c1 c2 c3 ⊢
  simp only [e1, e2, e3] at c1 c2 c3
  refine ⟨?_, ?_, ?_⟩
  · have : t * (ev X.2.1 * ev b.2.2 - ev X.2.2 * ev b.2.1) = 0 := by linear_combination c1
    exact (mul_eq_zero.mp this).resolve_left ht.ne'
  · have : t * (ev X.2.2 * ev b.1 - ev X.1 * ev b.2.2) = 0 := by linear_combination c2
    exact (mul_eq_zero.mp this).resolve_left ht.ne'
  · have : t * (ev X.1 * ev b.2.1 - ev X.2.1 * ev b.1) = 0 := by linear_combination c3
    exact (mul_eq_zero.mp this).resolve_left ht.ne'

/-- If the window of `(i1, i2)` is empty, no ray of a cone `j` in no mirror plane shares its class with rays strictly
inside both `i1` and `i2`. -/
theorem windows_disjoint {j i1 i2 : ℕ} (hi1 : i1 ∈ midI) (hi2 : i2 ∈ midI) (h12 : i1 ≠ i2)
    (hne : (i1, i2) ∉ nonEmptyW) {t u v : ℕ × ℕ × ℕ} (hm : ¬ inMirror (lin3n (cone j) t)) (hu : pos3 u)
    (hv : pos3 v) (h1 : sameDir (lin3n (cone j) t) (lin3n (cone i1) u))
    (h2 : sameDir (lin3n (cone j) t) (lin3n (cone i2) v)) : False := by
  have hmu : ¬ inMirror (lin3n (cone i1) u) := fun hmu => hm (mirror_of_sd h1 hmu)
  exact hne ((windows hi1 hi2 h12).mp ⟨u, v, hu, hv, hmu, sd_trans (sd_symm h1) h2⟩)

end DodAngles
