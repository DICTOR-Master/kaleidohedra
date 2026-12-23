import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
-- control: the crossing of t4's right leg with t5's base (sides 10, 12), a sandhi of Kulaichev's yantra, is not certified
-- on the box of the DICTO Yantra (it must fail)
example : PairOK (lo1 dataD.c dataD.r) (hi1 dataD.c dataD.r) 10 12 := by decide +kernel
