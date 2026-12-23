<img src="Logo/Summa_logo.svg" align="right" width="88" alt="Summa logo: a matrix and its diagonal, the repeated index of a trace, in the tint">

# Summa

Einstein summation for the Wolfram Language: the syntax of `numpy.einsum`, indices repeated at will, optimal
contraction orders, tensor-network diagrams.

```mathematica
βs = Range[0.2, 0.8, 0.005];
bond = Table[Exp[β {{1, -1}, {-1, 1}}], {β, βs}];     (* two neighbouring Ising spins *)
torus[L_] := Flatten[Table[{{β, s[x, y], s[Mod[x + 1, L], y]}, {β, s[x, y], s[x, Mod[y + 1, L]]}},
    {x, 0, L - 1}, {y, 0, L - 1}], 2];
Z[L_] := Einsum[torus[L] -> {β}, Sequence @@ ConstantArray[bond, 2 L^2]];

heat[L_] := Transpose[{1/βs[[2 ;; -2]], βs[[2 ;; -2]]^2 Differences[Log[Z[L]], 2]/(0.005 L)^2}];
ListLinePlot[heat /@ {6, 5, 4, 3}, AxesLabel -> {"T/J", "C/N"},
  GridLines -> {{{2/Log[1 + Sqrt[2]], Dashed}}, None}]
```

<img src="Documentation/readme_ising.svg" width="760" alt="The specific heat per spin of the Ising model against the
temperature, for tori of 3 by 3 to 6 by 6 spins: the peak grows with the size and moves towards the critical temperature of
the infinite lattice, a dashed line at 2.27">

The specific heat of the Ising model on a torus, exact, for 3×3 to 6×6 spins (from light to dark), and the critical
temperature of the infinite lattice (dashed). The partition function is one einsum: a spin is an index of the four bonds
around it, the temperature an index of all seventy-two, and the sum over the $2^{36}$ configurations is exact.

You write a contraction as on paper, by the indices of every factor, `"ij,jk->ik"`, and Summa works out how to compute it:
the cheapest order of the pairwise contractions and the kernel of each, BLAS or vectorised, with no transposes, reshapes
or intermediate arrays by hand. An index may appear in any number of tensors (diagonals, traces, hyperedges, batch
indices), and the network can be drawn as it is computed.

The [website](https://n4sd4q.github.io/Summa/) shows the package on one page. The
[showcase](https://n4sd4q.github.io/Summa/Showcase/Summa_Showcase.pdf) goes from the syntax to tensor networks and the
[manual](https://n4sd4q.github.io/Summa/Documentation/Summa_Manual.pdf) describes every function (both PDF); the
[guided tour](Examples.wl) is a notebook, the [wiki](https://github.com/n4sd4q/Summa/wiki) has the recipes, and one line
[installs it](#installation).

<a href="https://n4sd4q.github.io/Summa/Media/demo.mp4"><img src="Media/demo_preview.webp" width="760" alt="Preview of the
demo video: indices as on paper, an index in any number of tensors, a Kubo formula as one einsum, a tensor network and the
order of its contractions, a matrix-product state of forty spins, the Ising model on a torus"></a>

## What it does

- The syntax of numpy: `"ij,jk->ik"`, with implicit output, ellipsis and broadcasting, and Unicode labels; or lists of
  labels of any kind, to write a network in code.
- Indices repeated at will: diagonals, traces and sums, and an index shared by three or more tensors (hyperedges, batch
  indices) in a single call.
- The cheapest order: the pairwise contractions are ordered to minimise the flops, by an exact search up to eight tensors
  and greedily beyond; `EinsumPath` gives the order and its cost.
- Fast kernels: each contraction runs on BLAS `Dot`, on batched kernels or on broadcasting, with as few transposes as
  possible. Plans are cached, and `EinsumFunction` precompiles an einsum for fixed shapes.
- The network, drawn: `EinsumDiagram` draws bonds, open legs, traces, hyperedges and the order of the contractions,
  `EinsumTree` the contraction tree with the cost of every step.
- Any entries: machine numbers, exact and symbolic entries, complex numbers, `SparseArray`.

The results are tested against `numpy.einsum`, the optimal orders against an exhaustive search.

<details>
<summary>Everything it does, with the names of the functions</summary>

- `Einsum[spec, t1, t2, ...]`, with `spec` a numpy string (`"ij,jk->ik"`, `"...ij,...jk->...ik"`) or a rule of lists of
  labels (`{{i, j}, {j, k}} -> {i, k}`); options `"Path"` (`Automatic`, `"Optimal"`, `"Greedy"`, `"Sequential"` or a list of
  pairs), `"BatchMethod"` (`Automatic`, `"Dot"`, `"Vectorized"`), `"Cache"`
- `EinsumPath[spec, t1, ...]` or `EinsumPath[spec, {dims1, ...}]`: the order of the contractions, its flops, the naive flops,
  the speed-up and the largest intermediate
- `EinsumFunction[spec, {dims1, ...}]`: a precompiled einsum for fixed shapes, with the properties `"Path"`, `"Flops"`,
  `"Speedup"`, `"Diagram"`, `"Tree"`, ...
- `EinsumDiagram[spec]`, `EinsumDiagram[spec, t1, ...]`: the tensor network; options `"ShowPath"`, `"Steps"`, `"Layout"`,
  `"TensorNames"`, `"Highlight"`, `"ShowDimensions"`
- `EinsumTree[spec, t1, ...]`: the contraction tree, with the indices and the flops of every intermediate
- `EinsumClearCache[]`; `$SummaVersion`, `SummaUpdateCheck[]`, `$SummaUpdateCheck`

</details>

## A first example

One session, from a trace to a tensor network:

```mathematica
Needs["Summa`"]
```

A repeated index is summed. The trace of a matrix, and its square:

```mathematica
m = {{a, b}, {c, d}};
{Einsum["ii", m], Einsum["ij,jk->ik", m, m]}
```

```math
\left\{a+d,\left(
\begin{array}{cc}
 a^2+b c & a b+b d \\
 a c+c d & b c+d^2 \\
\end{array}
\right)\right\}
```

An index may appear in any number of tensors. Here `i` is shared by three vectors, $\sum_i x_iy_iz_i$:

```mathematica
Einsum["i,i,i->", {a, b}, {c, d}, {e, f}]
```

$$a c e+b d f$$

and in `"ai,bi,ci->abc"` by three matrices, the reconstruction of a tensor from its canonical decomposition.
`EinsumDiagram` draws such an index as a hyperedge:

```mathematica
EinsumDiagram["ai,bi,ci->abc"]
```

<img src="Documentation/readme_hyperedge.svg" width="360" alt="The tensor network of ai,bi,ci->abc: three tensors A, B, C, each
with an open leg a, b, c, joined by the hyperedge i, drawn as a purple dot">

A formula keeps its indices. In the optical conductivity of a two-band chain,
$\sigma(\omega)=\frac{i}{N}\sum_k\sum_{nm}J_{nm}(k)J_{mn}(k)F_{nm}(k,\omega)$, the momentum and the two bands appear in
three tensors each: one einsum, with no loop and no intermediate array.

```mathematica
(* the Rice-Mele chain at half filling *)
h[k_] := (1 + 0.6 Cos[k]) PauliMatrix[1] + 0.6 Sin[k] PauliMatrix[2] + 0.4 PauliMatrix[3];
ks = Most[Subdivide[-Pi, Pi, 400]]; ws = Subdivide[0.5, 4., 350];
{e, u} = Transpose[Eigensystem /@ (h /@ ks)];
current = MapThread[Conjugate[#1] . (D[h[q], q] /. q -> #2) . Transpose[#1] &, {u, ks}];
f = UnitStep[-e];
weight = Table[If[n == m, 0, With[{gap = e[[q, m]] - e[[q, n]]},
    (f[[q, n]] - f[[q, m]])/gap/(w - gap + 0.05 I)]], {q, 400}, {n, 2}, {m, 2}, {w, ws}];
sigma = I/400 Einsum["knm,kmn,knmw->w", current, current, weight];
ListLinePlot[Transpose[{ws, Re[sigma]}], AxesLabel -> {"ω", "Re σ"}]
```

<img src="Documentation/readme_kubo.svg" width="680" alt="The real part of the optical conductivity of the Rice-Mele chain against
the frequency: two peaks at the edges of the interband transitions, near 1.2 and 3.3">

A tensor network is a string. This is the contraction that DMRG repeats at every step, the effective Hamiltonian applied to
the tensor $A$ of a site: $L$ and $R$ are the rest of the chain, $W$ the matrix-product operator.

```mathematica
heff = "awc,asb,wstv,bvd->ctd";
EinsumDiagram[heff, "TensorNames" -> {"L", "A", "W", "R"},
  "Layout" -> {{0, 0}, {1.4, 1.2}, {1.4, 0}, {2.8, 0}}]
```

<img src="Documentation/readme_dmrg.svg" width="540" alt="The tensor network of the effective Hamiltonian of DMRG: the tensors L, W
and R in a row, joined to A by the bonds a and b and the physical index s, with the open legs c, t and d">

Summa finds the cheapest order, whichever way the string is written: with bonds of dimension 64 it is that of the textbooks,
first $L$ and $A$, then $W$, then $R$.

```mathematica
EinsumTree[heff, {{64, 5, 64}, {64, 2, 64}, {5, 2, 2, 5}, {64, 5, 64}},
  "TensorNames" -> {"L", "A", "W", "R"}]
```

<img src="Documentation/readme_tree.svg" width="600" alt="The contraction tree of the effective Hamiltonian: L with A, then W, then R,
with the cost of each step">

The order decides what can be computed at all. The norm of a matrix-product state of forty spins, from left to right, first
builds the $2^{40}$ amplitudes of the state; in the order that Summa finds, the cost grows with the length of the chain:

```mathematica
n = 40; dim[k_] := Min[2^Min[k, n - k], 64];     (* the bonds, of dimension 64 at most *)
row[l_] := Table[{l[k - 1], p[k], l[k]}, {k, n}];
norm = Join[row[a], row[b]] -> {};
shapes = Join[#, #] &[Table[{dim[k - 1], 2, dim[k]}, {k, n}]];
EinsumPath[norm, shapes, "Path" -> #]["Flops"] & /@ {"Sequential", Automatic}
```

$$\\{5.58552\times 10^{14},3.24076\times 10^7\\}$$

The [guided tour](Examples.wl) goes through the syntax, repeated indices, orders and kernels step by step, and the
[wiki](https://github.com/n4sd4q/Summa/wiki) has the recipes. ``?Summa`*`` lists the functions and `?Name` explains each one.

## Installation

Install the paclet of the latest [release](https://github.com/n4sd4q/Summa/releases) once:

```mathematica
PacletInstall["https://github.com/n4sd4q/Summa/releases/download/v1.0.0/Summa-1.0.0.paclet"]
```

and load it in every session:

```mathematica
Needs["Summa`"]
```

There are no dependencies; the package needs Mathematica 12.1 or later. The guided tour, a notebook to run cell by cell,
comes with the paclet:

```mathematica
NotebookOpen[PacletObject["Summa"]["AssetLocation", "Examples"]]
```

In a notebook the package looks for a newer release on GitHub once a day; `$SummaUpdateCheck = False` before `Needs` turns
this off ([`SECURITY.md`](SECURITY.md) says more). Other ways to install, and updating: the wiki's
[Installation](https://github.com/n4sd4q/Summa/wiki/Installation) page.

## Documentation

| Document | Contents |
|---|---|
| [Website](https://n4sd4q.github.io/Summa/) | the package on one page: examples, the notation, installation, the documents |
| [Guided tour](Examples.wl) | a notebook to run cell by cell, from a trace to tensor networks (`Summa/Examples.nb` in the paclet) |
| [Guides](https://n4sd4q.github.io/Summa/guides/) | the syntax, repeated indices, orders and costs, speed, the diagrams; a FAQ (also as a [wiki](https://github.com/n4sd4q/Summa/wiki)) |
| [Showcase](https://n4sd4q.github.io/Summa/Showcase/Summa_Showcase.pdf) (PDF) | the package step by step, from the syntax to tensor networks, with the cost of every order |
| [Manual](https://n4sd4q.github.io/Summa/Documentation/Summa_Manual.pdf) (PDF) | every function, option and message, the conventions and the limits |
| [Functions](https://n4sd4q.github.io/Summa/guides/functions.html) | what each function does, by task and in groups, with an example and a search |
| [Changelog](CHANGELOG.md) | what changed in each version |

Every output printed in the documents is computed by the code shown before it.

## Checks

The tests (`wolfram -script Tests/RunTests.wls`, 738 tests) compare `Einsum` with `numpy.einsum` on 213 contractions
computed in exact integer arithmetic: 63 chosen to cover every kernel, each with the optimal, the greedy and the written
order and with both methods for batches, and 150 random ones. Another 21 are compared with the sum written out, in machine
precision, real and complex, and on 40 networks the cost of the optimal order equals the lowest one found by an exhaustive
search of all the orders.
`sh Development/check_docs.sh` runs the code of the showcase, the manual, the guided tour, the README and the wiki again,
in fresh kernels, and compares it with what they print.

## Related software

[`numpy.einsum`](https://numpy.org/doc/stable/reference/generated/numpy.einsum.html) defines the syntax, and
[opt_einsum](https://github.com/dgasmith/opt_einsum) the search for the contraction order, which
[cotengra](https://github.com/jcmgray/cotengra) extends to large networks (all in Python). In Julia,
[TensorOperations.jl](https://github.com/QuantumKitHub/TensorOperations.jl) contracts indices that appear once or twice.
In Mathematica, the paclet [Wolfram/TensorNetworks](https://resources.wolframcloud.com/PacletRepository/resources/Wolfram/TensorNetworks/)
(14.3 or later) reads the same strings and searches for the order of a network; `TensorContract` sums over slots given by
their positions, and does the job when every index joins two tensors; `ResourceFunction["EinsteinSummation"]` takes names,
for pairs of indices.

## Citing

If you use Summa in published work, please cite it as described in [`CITATION.cff`](CITATION.cff).

## License

Released under the [GNU General Public License, version 3 or later](LICENSE), with two additional terms
([`NOTICE`](NOTICE)): the attribution to the author must be kept, and modified versions must say that they are modified,
by whom and when. Author: Nazzareno Africani (SISSA).