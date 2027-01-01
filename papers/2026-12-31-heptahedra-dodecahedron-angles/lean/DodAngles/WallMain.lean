module

public import DodAngles.WallD0
public import DodAngles.WallD1
public import DodAngles.WallD2
public import DodAngles.WallD3
public import DodAngles.WallD4
public import DodAngles.WallD5
public import DodAngles.WallD6
public import DodAngles.WallD7
public import DodAngles.WallD8
public import DodAngles.WallD9
public import DodAngles.WallD10
public import DodAngles.WallD11
public import DodAngles.WallD12
public import DodAngles.WallD13
public import DodAngles.WallD14
public import DodAngles.WallD15
public import DodAngles.WallD16
public import DodAngles.WallD17
public import DodAngles.WallD18
public import DodAngles.WallD19
public import DodAngles.WallD20
public import DodAngles.WallD21
public import DodAngles.WallD22
public import DodAngles.WallD23
public import DodAngles.WallD24
public import DodAngles.WallD25
public import DodAngles.WallD26
public import DodAngles.WallD27
public import DodAngles.WallD28
public import DodAngles.WallD29
public import DodAngles.WallD30
public import DodAngles.WallD31
public import DodAngles.WallD32
public import DodAngles.WallD33
public import DodAngles.WallD34
public import DodAngles.WallD35
public import DodAngles.WallD36
public import DodAngles.WallD37
public import DodAngles.WallD38
public import DodAngles.WallD39
public import DodAngles.WallD40
public import DodAngles.WallD41
public import DodAngles.WallD42
public import DodAngles.WallD43
public import DodAngles.WallD44
public import DodAngles.WallD45
public import DodAngles.WallD46
public import DodAngles.WallD47
public import DodAngles.WallD48
public import DodAngles.WallD49
public import DodAngles.WallD50
public import DodAngles.WallD51
public import DodAngles.WallNE
public import DodAngles.WinMain

@[expose] public section

/-!
# Theorem 4(b) of the paper: exactly 216 of the 6768 positions (middle cone, wall, middle cone) carry a coincidence

`wwin j w i` (module `WallCert`): a ray of the open wall `w` of middle cone `j`, in no mirror plane, lies in the class
of a ray strictly inside middle cone `i`.

* `walls`: for every position, `wwin j w i ↔ (j, w, i) ∈ nonEmptyWall`;
* `nonEmptyWall_length`, `nonEmptyWall_nodup`: 216 different positions; `wallPos_length`: 6768 positions in all.

The data (`WallD0` to `WallD51`, in the order of `wallPos`): 216 witnesses; 6516 Positivstellensatz certificates (5040
of degree 0, 1284 of degree 1, 192 of degree 2); 12 positions decided on the two halves of the wall on either side of
its mirror ray; 24 positions on walls that lie in a mirror plane. All checked by the kernel.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

/-- The 6768 positions (middle cone `j`, wall `w` of `j`, middle cone `i ≠ j`). -/
def wallPos : List (ℕ × ℕ × ℕ) :=
  midI.flatMap (fun j => [0, 1, 2].flatMap (fun w => (midI.filter (fun i => i != j)).map (fun i => (j, w, i))))

lemma wallPos_length : wallPos.length = 6768 := by decide +kernel

lemma mem_wallPos {j w i : ℕ} (hj : j ∈ midI) (hw : w < 3) (hi : i ∈ midI) (hji : j ≠ i) : (j, w, i) ∈ wallPos := by
  simp only [wallPos, List.mem_flatMap, List.mem_map, List.mem_filter, bne_iff_ne, ne_eq, Prod.mk.injEq,
    List.mem_cons, List.not_mem_nil, or_false]
  exact ⟨j, hj, w, by omega, i, ⟨hi, fun h => hji h.symm⟩, rfl, rfl, rfl⟩

def allW : List (ℕ × ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)) :=
  WallD0D ++ WallD1D ++ WallD2D ++ WallD3D ++ WallD4D ++ WallD5D ++ WallD6D ++ WallD7D ++
  WallD8D ++ WallD9D ++ WallD10D ++ WallD11D ++ WallD12D ++ WallD13D ++ WallD14D ++ WallD15D ++
  WallD16D ++ WallD17D ++ WallD18D ++ WallD19D ++ WallD20D ++ WallD21D ++ WallD22D ++ WallD23D ++
  WallD24D ++ WallD25D ++ WallD26D ++ WallD27D ++ WallD28D ++ WallD29D ++ WallD30D ++ WallD31D ++
  WallD32D ++ WallD33D ++ WallD34D ++ WallD35D ++ WallD36D ++ WallD37D ++ WallD38D ++ WallD39D ++
  WallD40D ++ WallD41D ++ WallD42D ++ WallD43D ++ WallD44D ++ WallD45D ++ WallD46D ++ WallD47D ++
  WallD48D ++ WallD49D ++ WallD50D ++ WallD51D 

lemma allW_ok : allW.all wentOK = true := by
  simp only [allW, List.all_append, WallD0D_ok, WallD1D_ok, WallD2D_ok, WallD3D_ok, WallD4D_ok, WallD5D_ok, WallD6D_ok, WallD7D_ok, WallD8D_ok, WallD9D_ok, WallD10D_ok, WallD11D_ok, WallD12D_ok, WallD13D_ok, WallD14D_ok, WallD15D_ok, WallD16D_ok, WallD17D_ok, WallD18D_ok, WallD19D_ok, WallD20D_ok, WallD21D_ok, WallD22D_ok, WallD23D_ok, WallD24D_ok, WallD25D_ok, WallD26D_ok, WallD27D_ok, WallD28D_ok, WallD29D_ok, WallD30D_ok, WallD31D_ok, WallD32D_ok, WallD33D_ok, WallD34D_ok, WallD35D_ok, WallD36D_ok, WallD37D_ok, WallD38D_ok, WallD39D_ok, WallD40D_ok, WallD41D_ok, WallD42D_ok, WallD43D_ok, WallD44D_ok, WallD45D_ok, WallD46D_ok, WallD47D_ok, WallD48D_ok, WallD49D_ok, WallD50D_ok, WallD51D_ok, Bool.and_self]

lemma allW_keys : allW.map (fun x => (x.1, x.2.1, x.2.2.1)) = wallPos := by decide +kernel

lemma nonEmptyWall_eq : (allW.filter (fun x => x.2.2.2.1 == 0)).map (fun x => (x.1, x.2.1, x.2.2.1)) = nonEmptyWall := by
  decide +kernel

lemma nonEmptyWall_length : nonEmptyWall.length = 216 := by decide +kernel

lemma nonEmptyWall_nodup : nonEmptyWall.Nodup := by decide +kernel

/-- **Theorem 4(b).** For every position (middle cone `j`, wall `w` of `j`, middle cone `i ≠ j`), a ray of the open
wall in no mirror plane shares its class with a ray strictly inside cone `i` exactly at the 216 listed positions. -/
theorem walls {j w i : ℕ} (hj : j ∈ midI) (hw : w < 3) (hi : i ∈ midI) (hji : j ≠ i) :
    wwin j w i ↔ (j, w, i) ∈ nonEmptyWall := by
  have hp := mem_wallPos hj hw hi hji
  rw [← allW_keys] at hp
  obtain ⟨x, hx, hxe⟩ := List.mem_map.mp hp
  simp only [Prod.mk.injEq] at hxe
  obtain ⟨rfl, rfl, rfl⟩ := hxe
  have hok := List.all_eq_true.mp allW_ok x hx
  by_cases h0 : x.2.2.2.1 = 0
  · have hm : (x.1, x.2.1, x.2.2.1) ∈ nonEmptyWall := by
      rw [← nonEmptyWall_eq]
      exact List.mem_map.mpr ⟨x, List.mem_filter.mpr ⟨hx, by simp [h0]⟩, rfl⟩
    exact ⟨fun _ => hm, fun _ => wentOK_win hok h0⟩
  · refine ⟨fun hw' => absurd hw' (wentOK_not_win hok h0), fun hm => ?_⟩
    rw [← nonEmptyWall_eq] at hm
    obtain ⟨y, hy, hye⟩ := List.mem_map.mp hm
    obtain ⟨hy1, hy2⟩ := List.mem_filter.mp hy
    have hw' := wentOK_win (List.all_eq_true.mp allW_ok y hy1) (by simpa using hy2)
    simp only [Prod.mk.injEq] at hye
    rw [hye.1, hye.2.1, hye.2.2] at hw'
    exact absurd hw' (wentOK_not_win hok h0)

end DodAngles
