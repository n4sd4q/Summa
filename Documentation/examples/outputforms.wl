{Einsum["i->ii", {a, b}],
 Einsum["ij,kl->(ik)(jl)", {{a, b}, {c, d}}, {{0, 1}, {1, 0}}]}