import DodAngles.PropS
import DodAngles.WallMain
/-! Negative controls for Theorems 4(a), 4(b) and Proposition 5: every `example` below must be REJECTED. -/
open HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

-- W1. The emptiness certificate of the pair (0, 7) used for the non-empty pair (0, 12).
example : certOK (cone 0) (cone 12) (decC [[0, 0, 0, 0, 0, 0, 0, 1, 0], [1, 0, 0, 0, 0, 0, 0, 1, 0], [2, 0, 0, 0, 0, 0, 0, 2, 0]]) = true := by decide +kernel
-- W2. The witness of the pair (0, 12) used for the empty pair (0, 7).
example : witOK (cone 0) (cone 7) (508, 509, 42) (724405, 1348442, 1610564) = true := by decide +kernel
-- W3. The mirror segment left out: the certificate of one half of cone 4 used for the whole cone against cone 34.
example : certOK (cone 4) (cone 34) (decC [[0, 0, 0, 1, 0, 0, 1, 1559, 479], [0, 0, 0, 1, 0, 1, 0, 159, 919], [0, 0, 0, 1, 1, 0, 0, 595, 735], [1, 0, 0, 1, 1, 0, 0, 232, 147], [2, 0, 0, 1, 1, 0, 0, 468, 144], [0, 0, 0, 2, 0, 0, 0, 1559, 240], [0, 0, 1, 0, 0, 0, 1, 559, 2139], [0, 0, 1, 0, 0, 1, 0, 1719, 1399], [0, 0, 1, 0, 1, 0, 0, 959, 1619], [0, 0, 1, 1, 0, 0, 0, 1199, 1739], [0, 0, 2, 0, 0, 0, 0, 1199, 1739], [0, 1, 0, 0, 0, 0, 1, 223, 855], [1, 1, 0, 0, 0, 0, 1, 111, 427], [0, 1, 0, 0, 0, 1, 0, 687, 559], [1, 1, 0, 0, 0, 1, 0, 343, 279], [0, 1, 0, 0, 1, 0, 0, 383, 647], [1, 1, 0, 0, 1, 0, 0, 191, 323], [0, 1, 0, 1, 0, 0, 0, 425, 575], [1, 1, 0, 1, 0, 0, 0, 119, 173], [2, 1, 0, 1, 0, 0, 0, 234, 35], [0, 1, 1, 0, 0, 0, 0, 3819, 115], [1, 1, 1, 0, 0, 0, 0, 239, 347], [0, 2, 0, 0, 0, 0, 0, 1335, 232], [1, 2, 0, 0, 0, 0, 0, 667, 116]]) = true := by decide +kernel
-- W4. An (S) combination of the pair (0, 7) used for (0, 12), where (S) fails.
example : sOK (cone 0) (cone 12) 0 (-450) = true := by decide +kernel
-- W5. A Stiemke vector of the pair (0, 12) used for (0, 7), where (S) holds.
example : stOK (cone 0) (cone 7) [5, 5, 5, 5, 13, 11, 5, 5, 5] = true := by decide +kernel
-- W6. One window too many.
example : nonEmptyW.length = 157 := by decide +kernel
-- W7. One wall position too few.
example : nonEmptyWall.length = 215 := by decide +kernel
-- W8. The pair (0, 12) claimed linear.
example : isLin (cone 0) (cone 12) = true := by decide +kernel
