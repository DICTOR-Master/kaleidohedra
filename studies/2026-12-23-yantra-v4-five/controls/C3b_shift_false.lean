import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
-- companion of C3 (it must succeed): the shifted Krawczyk check is decided false, not merely stuck
example : ¬ KCheck FeK SeK { dataK with c := fun i => if i = 4 then dataK.c i + 1 / 10 ^ 25 else dataK.c i } := by
  decide +kernel
