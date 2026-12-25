Short answers to the usual questions. Every block on this page runs after

```mathematica
Needs["Summa`"]
```

## Which function do I need?

| To... | use |
|---|---|
| contract tensors | `Einsum` |
| see the order of the contractions and its cost, before computing | `EinsumPath` |
| contract many times with the same shapes | `EinsumFunction` |
| differentiate with respect to a tensor | `EinsumGradient` |
| shortest paths, ground-state energies of classical models | `Einsum` with `"Operations" -> {Min, Plus}` |
| draw the network | `EinsumDiagram` |
| draw the order, with the cost of every step | `EinsumTree` |
| free the memory of the plans | `EinsumClearCache` |

## How does Summa differ from numpy.einsum?

The strings and their rules are the same: the implicit result, the ellipsis, broadcasting. The arrays are the same too,
with their indices in the same order (Mathematica, like numpy by default, stores the last index fastest). The
differences:

- a path counts positions from 1: numpy's `[(1, 2), (0, 1)]` is `{{2, 3}, {1, 2}}`;
- Summa always chooses the order (numpy only with `optimize`);
- the labels can be any character, or any expression in the list syntax;
- numpy's `einsum_path` counts a multiplication and an addition for a step that sums an index, Summa one operation: the
  flops of numpy can be up to twice those of Summa for the same order;
- there is no `out`, `dtype` or `casting`; the entries can be exact or symbolic.

## Can an index appear twice in the result?

Yes: the result is put on a diagonal. (In numpy it is an error.)

```mathematica
Einsum["i->ii", {a, b}]
```

```math
\left(
\begin{array}{cc}
 a & 0 \\
 0 & b \\
\end{array}
\right)
```

## What do the error messages mean?

A wrong einsum prints one message, and gives `$Failed`; two messages are only warnings, and the result is computed:

| Message | For example | Meaning |
|---|---|---|
| `Einsum::spec` | `"ij,jk->>ik"` | the einsum cannot be read: two arrows, or `.`, `-`, `>` as indices |
| `Einsum::nargs` | `Einsum["ij,jk->ik", m]` | the number of tensors is not that of the string |
| `Einsum::rank` | `"ijk,jk->ik"` with two matrices | a tensor does not have as many indices as its subscript |
| `Einsum::ellrank` | `"...ijk->..."` with a matrix | a tensor has fewer indices than its subscript outside the ellipsis |
| `Einsum::ell` | `"...i...->"` | two ellipses in one subscript |
| `Einsum::ellout` | `"...i->i"` with a matrix | the ellipsis stands for indices, so the result must have `...` |
| `Einsum::dim` | `"ij,jk->ik"` with a 2×2 and a 3×3 matrix | an index has two dimensions, and neither is 1 |
| `Einsum::group` | `"ij->(i...)j"` | the parentheses of the result must enclose indices, not the ellipsis |
| `Einsum::operations` | `"Operations" -> Min` | the operations are a pair, such as `{Min, Plus}` |
| `Einsum::outnf` | `"ij->iz"` | an index of the result that no tensor has |
| `Einsum::path` | `"Path" -> {{1, 2}}` for three tensors | a path that does not contract everything, or an unknown method |
| `Einsum::array` | `{{1, 2}, {3}}` | a tensor that is not a rectangular array |
| `Einsum::mismatch` | an `EinsumFunction` made for 2×2 matrices, given 2×3 ones | the tensors do not have the shapes it was made for |
| `Einsum::optbig` | `"Path" -> "Optimal"` for fifteen tensors | the exact search stops at fourteen tensors: the greedy one is used, and the result computed |
| `Einsum::optx` | the option `"Foo" -> 1` | an unknown option: it is dropped, and the result computed |
| `EinsumGradient::position` | `EinsumGradient["ij,jk->ik", 3, a, b]` | there is no tensor in the position given |
| `SummaUpdateCheck::latest` | `SummaUpdateCheck[]` without a connection | the latest release cannot be read from GitHub |

## Can the entries be exact, symbolic, complex or sparse?

Yes. Exact and symbolic entries give exact results ([The syntax](Syntax.md)). Complex numbers are multiplied as they are,
with no conjugation: write `Conjugate` where the formula has it.

```mathematica
Einsum["i,i->", Conjugate[{1 + I, 2}], {1 + I, 2}]
```

$$6$$

A `SparseArray` stays sparse in the steps that are products of matrices; the other kernels make it dense.

```mathematica
s = SparseArray[{{1, 1} -> 1., {1000, 1000} -> 2.}, {1000, 1000}];
{Head[Einsum["ij,jk->ik", s, s]], Einsum["ii->", s]}
```

```text
{SparseArray, 3.}
```

## Why does `Einsum["ba", m]` transpose `m`?

Without the arrow, the result has its indices in alphabetical order, `"ab"`, as in numpy. `"ba->ba"` keeps the order.

## When should I use EinsumFunction?

When the same einsum is computed many times with the same shapes, in a loop over small tensors, where the time spent
outside the arithmetic matters: `Einsum` already keeps its plans in a cache, and `EinsumFunction` also skips the lookup
and the options. It also keeps the order, its cost and its drawings at hand (`ef["Properties"]`). See
[Speed](Speed.md#einsumfunction-in-loops).

## Why not TensorContract or EinsteinSummation?

Because of the indices repeated more than twice, and of the names. When every index joins two tensors, `TensorContract` does
the job: write the product as `Inactive[TensorProduct][...]` and `Activate` the whole, so that it does not build
the outer product; you give the positions of the slots, and the order of the tensors is yours to choose. An index in three
tensors is another matter: `TensorContract` can sum over three slots and more
(`TensorContract[TensorProduct[x, y, z], {{1, 2, 3}}]` is $\sum_i x_iy_iz_i$), but in every form it builds the whole outer
product first: for `"ai,bi,ci->abc"` with three 40×8 matrices, 262 MB for a result of half a megabyte.
And it cannot keep a shared index in the result, as a batch index. The resource function `EinsteinSummation` refuses an index
that appears three times (`{{i}, {i}, {i}} -> {}`) and a batch index kept in the result
(`{{k, a, b}, {k, b, c}} -> {k, a, c}`). See [Repeated indices](Repeated-Indices.md#without-summa).

## How large can a network be?

Any number of tensors: the exact search of the order goes up to eight tensors by default and fourteen on request;
beyond, the order is the cheaper of a greedy one and of the one in which the tensors are written. The limit is the memory of the largest tensor built on the way, the result included, which `EinsumPath` gives before
computing (`"LargestIntermediate"`, in entries). See [Orders and costs](Orders-and-Costs.md#large-networks).

## How do I cite Summa?

As described in [`CITATION.cff`](https://github.com/n4sd4q/Summa/blob/main/CITATION.cff); GitHub's "Cite this
repository" button gives the BibTeX.

## Where do I report a problem?

Problems, questions and suggestions are welcome as [issues](https://github.com/n4sd4q/Summa/issues), with `$SummaVersion`,
`$Version` and a short input that shows the problem.
