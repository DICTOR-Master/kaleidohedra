import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
-- control: the four extra crossings removed from Kulaichev's list still claimed to give 28 (it must fail)
example : (LK.filter (fun p => p.1 ≠ 10 ∧ p.1 ≠ 11)).length = 28 := by decide
