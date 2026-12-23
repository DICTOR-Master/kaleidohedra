import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
set_option maxHeartbeats 4000000
-- control: the same proof cannot give "not 28" (it must fail)
theorem c1 (y : Yantra) (h : y.Huet ∧ y.Kulaichev ∧ y.Admissible) : y.sandhis ≠ 28 := by
  obtain ⟨x, hx, rfl⟩ := inboxK y h
  rcases sandhis_ge x (lo1 dataK.c dataK.r) (hi1 dataK.c dataK.r) (env1_bounds _ _ x hx) LK (by decide +kernel) (by decide +kernel)
    (by decide +kernel) with h1 | h1
  · have : LK.length = 28 := rfl
    omega
  · omega
