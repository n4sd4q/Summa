mpsSpec = "xpa,aqb,brc,csy,xpA,AqB,BrC,Csy->";
mpsDims = ConstantArray[{64, 2, 64}, 8];
EinsumPath[mpsSpec, mpsDims][[{"Contractions", "Flops", "NaiveFlops", "Speedup",
   "LargestIntermediate"}]]