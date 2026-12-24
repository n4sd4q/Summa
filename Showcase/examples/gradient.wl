{ta, tb, tc} = Array[#, {2, 2}] & /@ {a, b, c};
MatrixForm[gradient = EinsumGradient["ij,jk,ki->", 2, ta, tb, tc]]