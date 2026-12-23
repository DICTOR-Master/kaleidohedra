import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
-- control: the Krawczyk check with the centre of b4 moved by 1e-25 (outside the box of half-width 1e-30) (it must fail)
example : KCheck FeK SeK { dataK with c := fun i => if i = 4 then dataK.c i + 1 / 10 ^ 25 else dataK.c i } := by
  decide +kernel
