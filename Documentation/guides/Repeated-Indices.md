In numpy and in Summa an index can appear any number of times: twice in one tensor (a diagonal, a trace), once (a sum),
in two tensors (a bond), or in three tensors and more (a hyperedge, a batch index). Every block on this page runs
after

```mathematica
Needs["Summa`"]
```

## Within one tensor: diagonals and traces

An index repeated in one tensor takes its diagonal; summed, the trace:

```mathematica
m = {{a, b}, {c, d}};
{Einsum["ii->i", m], Einsum["ii->", m]}
```

$$\\{\\{a,d\\},a+d\\}$$

At any rank, and in any number of its levels: the diagonal of a tensor of rank three, and the trace over its first two
indices:

```mathematica
t = Array[x, {2, 2, 2}];
Einsum["iii->i", t]
```

```text
{x[1, 1, 1], x[2, 2, 2]}
```

```mathematica
Einsum["iij->j", t]
```

```text
{x[1, 1, 1] + x[2, 2, 1], x[1, 1, 2] + x[2, 2, 2]}
```

The state $\sqrt p\thinspace |1,1\rangle+\sqrt{1-p}\thinspace |2,2\rangle$ of two parts, of dimensions 2 and 3, has a 6×6 density matrix.
`ArrayReshape` gives it the four indices of the two parts, and an index repeated is the partial trace over the second:

```mathematica
ψ = {Sqrt[p], 0, 0, 0, Sqrt[1 - p], 0};
ρ = Einsum["i,j->ij", ψ, ψ];
Einsum["abcb->ac", ArrayReshape[ρ, {2, 3, 2, 3}]]
```

```text
{{p, 0}, {0, 1 - p}}
```

## Sums

An index in one tensor only, and not in the result, is summed: the sums of the rows, of the columns, of everything.

```mathematica
{Einsum["ij->i", m], Einsum["ij->j", m], Einsum["ij->", m]}
```

$$\\{\\{a+b,c+d\\},\\{a+c,b+d\\},a+b+c+d\\}$$

## In two tensors

An index in two tensors is summed if it does not reach the result, and kept otherwise: the scalar product of two
matrices, and the scalar products of their rows.

```mathematica
n = {{p, q}, {r, s}};
{Einsum["ij,ij->", m, n], Einsum["ij,ij->i", m, n]}
```

$$\\{a p+b q+c r+d s,\\{a p+b q,c r+d s\\}\\}$$

## In three tensors and more

An index can be shared by any number of tensors, here three vectors, $\sum_i x_iy_iz_i$:

```mathematica
Einsum["i,i,i->", {a, b}, {c, d}, {e, f}]
```

$$a c e+b d f$$

and, kept in the result, their product element by element:

```mathematica
Einsum["i,i,i->i", {a, b}, {c, d}, {e, f}]
```

$$\\{a c e,b d f\\}$$

In a drawing of the network such an index is a hyperedge, a dot joined to all the tensors that share it
([Diagrams](Diagrams.md#how-indices-are-drawn)).

## Batch indices

An index in two tensors and in the result is a batch index: one contraction for each of its values. A thousand products
of 3×3 matrices:

```mathematica
SeedRandom[1]; {x1, x2} = RandomReal[1, {2, 1000, 3, 3}];
Einsum["bij,bjk->bik", x1, x2] == MapThread[Dot, {x1, x2}]
```

```text
True
```

and a quadratic form for every row of a matrix, $\sum_{ij}r_{bi}g_{ij}r_{bj}$:

```mathematica
SeedRandom[2]; {rows, g} = {RandomReal[1, {1000, 3}], RandomReal[1, {3, 3}]};
Einsum["bi,ij,bj->b", rows, g, rows] == (# . g . # & /@ rows)
```

```text
True
```

## The CP decomposition

A tensor of rank three in its canonical (CP) decomposition, $T_{abc}=\sum_i U_{ai}V_{bi}W_{ci}$, is one einsum, in which
`i` joins three matrices:

```mathematica
SeedRandom[3]; {u, v, w} = RandomReal[1, {3, 4, 2}];
Einsum["ai,bi,ci->abc", u, v, w] == Table[Sum[u[[a, i]] v[[b, i]] w[[c, i]], {i, 2}], {a, 4}, {b, 4}, {c, 4}]
```

```text
True
```

```mathematica
EinsumDiagram["ai,bi,ci->abc"]
```

<p align="center"><img src="images/cp_hyperedge.png" width="518" alt="The network of ai,bi,ci->abc: three tensors A, B, C, each with an open leg a, b, c, joined by the hyperedge i, drawn as a purple dot"></p>

`EinsumPath` shows how it is computed, for matrices of 40×8:

```mathematica
EinsumPath["ai,bi,ci->abc", {{40, 8}, {40, 8}, {40, 8}}]["Contractions"] // Column
```

```text
ai,ci->iac
iac,bi->bac
```

First `u` and `w` are joined for every value of `i` (a product batched over `i`, which `v` still needs), then the
product with `v` sums `i`, and a transpose puts the result in the order `abc`: the hyperedge is a batch index in the
first step, a summed index in the last.

## Without Summa

`TensorContract` can sum over three slots and more, on the outer product of the tensors:

```mathematica
{Einsum["i,i,i->", {a, b}, {c, d}, {e, f}], TensorContract[TensorProduct[{a, b}, {c, d}, {e, f}], {{1, 2, 3}}]}
```

$$\\{a c e+b d f,a c e+b d f\\}$$

but it builds the whole outer product first: for `"ai,bi,ci->abc"` with three 40×8 matrices that is
$40\cdot8\cdot40\cdot8\cdot40\cdot8\approx3.3\cdot10^7$ numbers, 262 MB. (For indices in pairs
`Activate[TensorContract[Inactive[TensorProduct][...], ...]]` avoids it.) It cannot keep a shared index in the result, as a
batch index. The resource function `EinsteinSummation` refuses an index that appears three times (`{{i}, {i}, {i}} -> {}`) and a batch index kept in the
result (`{{k, a, b}, {k, b, c}} -> {k, a, c}`).

## An index twice in the result, and groups of indices

An index written twice in the result puts it on a diagonal, `"i->ii"`; with a batch index, `"ki->kii"` gives a diagonal matrix for every
`k`. Parentheses in the result join some indices into one: this is the Kronecker product, whose rows are the pairs `(ik)`:

```mathematica
Einsum["ij,kl->(ik)(jl)", {{a, b}, {c, d}}, {{0, 1}, {1, 0}}]
```

```math
\left(
\begin{array}{cccc}
 0 & a & 0 & b \\
 a & 0 & b & 0 \\
 0 & c & 0 & d \\
 c & 0 & d & 0 \\
\end{array}
\right)
```

The groups save the `ArrayReshape` at the end of a calculation: a transfer matrix, the stiffness matrix of a finite element, the unfolding of
a tensor. They are read in the strings, not in the lists of labels.