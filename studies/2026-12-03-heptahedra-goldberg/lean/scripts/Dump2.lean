import DictoHeptahedra.IsoDefs
import DictoHeptahedra.GCOps
open DictoHeptahedraProof
def T80 : PG := PG.chamfer dodPG
def T320 : PG := PG.chamfer T80
def T240 : PG := PG.chamfer tiPG
def T960 : PG := PG.chamfer T240
def T180 : PG := PG.leapfrog tiPG
def T540 : PG := PG.leapfrog T180
def showPG (name : String) (G : PG) : IO Unit :=
  IO.println ("PG_" ++ name ++ " " ++ toString G.n ++ " ; " ++ toString G.nb ++ " ; " ++ toString G.faces)
#eval showPG "20" dodPG
#eval showPG "60" tiPG
#eval showPG "80" T80
#eval showPG "320" T320
#eval showPG "240" T240
#eval showPG "960" T960
#eval showPG "180" T180
#eval showPG "540" T540
#eval IO.println ("GP_I0 " ++ toString ((List.range 20).map dodPoly.nbrs))
#eval IO.println ("GP_I1 " ++ toString ((List.range 80).map dodPoly.chNbrs))
#eval IO.println ("GP_D0 " ++ toString ((List.range 60).map tiPoly.nbrs))
#eval IO.println ("GP_D1 " ++ toString ((List.range 240).map tiPoly.chNbrs))
#eval IO.println ("NET_I0 " ++ toString ((List.range 20).map (nbrIdxs icoData 20 0 (by decide))))
#eval IO.println ("NET_I1 " ++ toString ((List.range 80).map (nbrIdxs icoData 20 1 (by decide))))
#eval IO.println ("NET_I2 " ++ toString ((List.range 180).map (nbrIdxs icoData 20 2 (by decide))))
#eval IO.println ("NET_I3 " ++ toString ((List.range 320).map (nbrIdxs icoData 20 3 (by decide))))
#eval IO.println ("NET_D0 " ++ toString ((List.range 60).map (nbrIdxs dodData 60 0 (by decide))))
#eval IO.println ("NET_D1 " ++ toString ((List.range 240).map (nbrIdxs dodData 60 1 (by decide))))
#eval IO.println ("NET_D2 " ++ toString ((List.range 540).map (nbrIdxs dodData 60 2 (by decide))))
#eval IO.println ("NET_D3 " ++ toString ((List.range 960).map (nbrIdxs dodData 60 3 (by decide))))
