<p align="center">
  <img src="Logo/Summa_logo.svg" width="120" alt="Summa logo: the long s of a sum, with an index at each end">
</p>

<h1 align="center">Summa</h1>

<p align="center">
  <b>Einstein summation for the Wolfram Language</b><br>
  the syntax of numpy.einsum, an index in any number of tensors, the order of the contractions chosen for you, tensor-network diagrams
</p>

<p align="center">
  <a href="https://github.com/n4sd4q/Summa/releases/latest"><img src="https://img.shields.io/github/v/release/n4sd4q/Summa?label=release&color=8E3032" alt="latest release"></a>
  <img src="https://img.shields.io/badge/Mathematica-12.1%2B-8E3032" alt="Mathematica 12.1 or later">
  <a href="Tests/RunTests.txt"><img src="https://img.shields.io/badge/tests-755%20passed-2E7D32" alt="755 tests passed"></a>
  <img src="https://img.shields.io/badge/license-GPL--3.0--or--later-8E3032" alt="GNU GPL v3 or later">
</p>

<p align="center">
  <a href="#installation"><b>Installation</b></a>&nbsp;·
  <a href="https://n4sd4q.github.io/Summa/"><b>Website</b></a>&nbsp;·
  <a href="https://n4sd4q.github.io/Summa/guides/"><b>Guides</b></a>&nbsp;·
  <a href="https://n4sd4q.github.io/Summa/guides/functions.html"><b>Functions</b></a>&nbsp;·
  <a href="https://n4sd4q.github.io/Summa/Documentation/Summa_Manual.pdf"><b>Manual</b></a>&nbsp;·
  <a href="https://n4sd4q.github.io/Summa/Showcase/Summa_Showcase.pdf"><b>Showcase</b></a>&nbsp;·
  <a href="Examples.wl"><b>Guided&nbsp;tour</b></a>
</p>

Summa contracts tensors with the syntax of `numpy.einsum`: the indices of every factor and those of the result, `"ij,jk->ik"`. It chooses the order of the
pairwise contractions and computes each of them with BLAS or with vectorised products, without transposes, reshapes or intermediate arrays by hand. The entries can be
machine numbers, exact numbers or symbols, an index may appear in any number of tensors, and the network can be drawn.

<!-- with: {A, B, R, c, r, d} = RandomReal[1, #] & /@ {{2, 3}, {3, 4}, {3, 3}, {3, 3, 3, 3}, {9, 2}, {9, 2, 3}}; -->
```mathematica
Einsum["ij,jk->ik", A, B]                         (* a product of matrices *)
Einsum["ia,jb,kc,ld,abcd->ijkl", R, R, R, R, c]   (* a tensor in rotated axes *)
Einsum["nk,nki,nkj->kij", r, d, d]                (* a covariance for each k *)
```

Here `A`, `B`, `R`, `c`, `r`, `d` are arrays that you already have; a session that runs from its first line is in [A first example](#a-first-example). The strings are
those of Python, and can be copied from there. The three sums are

$$\sum_{j}A_{ij}B_{jk}\thinspace,\qquad\sum_{abcd}R_{ia}R_{jb}R_{kc}R_{ld}\thinspace c_{abcd}\thinspace,\qquad\sum_{n}r_{nk}\thinspace d_{nki}\thinspace d_{nkj}\thinspace.$$

## Installation

Mathematica 12.1 or later is needed, and nothing else. Install the paclet of the latest [release](https://github.com/n4sd4q/Summa/releases) once:

```mathematica
PacletInstall["https://github.com/n4sd4q/Summa/releases/download/v1.1.2/Summa-1.1.2.paclet"]
```

and load it in every session:

```mathematica
Needs["Summa`"]
```

The guided tour, a notebook to run cell by cell, comes with the paclet:

```mathematica
NotebookOpen[PacletObject["Summa"]["AssetLocation", "Examples"]]
```

In a notebook the package looks for a newer release on GitHub once a day; `$SummaUpdateCheck = False` before `Needs` turns this off
([`SECURITY.md`](SECURITY.md) says more). Other ways to install, and updating: the guide on [Installation](https://n4sd4q.github.io/Summa/guides/installation.html).

## Documentation

| Document | Contents |
|---|---|
| [Guided tour](Examples.wl) | where to start: a notebook to run cell by cell, in the paclet or [to download](https://n4sd4q.github.io/Summa/Summa/Examples.nb) |
| [Guides](https://n4sd4q.github.io/Summa/guides/) | one subject each: the syntax, repeated indices, orders and costs, speed, the diagrams, examples from physics, exact networks, data and engineering; a FAQ (also as a [wiki](https://github.com/n4sd4q/Summa/wiki)) |
| [Manual](https://n4sd4q.github.io/Summa/Documentation/Summa_Manual.pdf) (PDF) | every function, option and message, the conventions and the limits |
| [Functions](https://n4sd4q.github.io/Summa/guides/functions.html) | the list of the functions, by task, with a search |
| [Showcase](https://n4sd4q.github.io/Summa/Showcase/Summa_Showcase.pdf) (PDF) | the package step by step, from the syntax to tensor networks |
| [Website](https://n4sd4q.github.io/Summa/) | the package on one page, with more examples |
| [Changelog](CHANGELOG.md) | what changed in each version |

## What it does

- **The syntax of numpy.** `"ij,jk->ik"`, with implicit output, ellipsis and broadcasting, and Unicode labels; or lists of labels of any kind, to write a network in code.
- **An index in any number of tensors.** Diagonals, traces and sums, batch indices and hyperedges, in a single call.
- **The order of the contractions.** Up to eight tensors (fourteen on request) an exact search finds the cheapest order; beyond, Summa takes the cheaper of a greedy order
  and the order in which the tensors are written. `EinsumPath` gives the order and its cost.
- **BLAS and vectorised products**, with as few transposes as possible. Plans are cached, and `EinsumFunction` prepares an einsum for fixed shapes.
- **Drawings.** `EinsumDiagram` draws the tensor network, `EinsumTree` the contraction tree with the cost of every step.
- **Entries of any kind.** Machine numbers, exact and symbolic entries, complex numbers, `SparseArray`.
- **Gradients and other operations.** `EinsumGradient` gives the derivative with respect to a tensor; with `"Operations" -> {Min, Plus}` the same network gives
  the lengths of shortest paths and the ground-state energies of classical models.

<details>
<summary>The functions, with their arguments and options</summary>

- `Einsum[spec, t1, t2, ...]`, with `spec` a numpy string (`"ij,jk->ik"`, `"...ij,...jk->...ik"`) or a rule of lists of
  labels (`{{i, j}, {j, k}} -> {i, k}`); options `"Path"` (`Automatic`, `"Optimal"`, `"Greedy"`, `"Sequential"` or a list of
  pairs), `"BatchMethod"` (`Automatic`, `"Dot"`, `"Vectorized"`), `"Cache"`, `"Operations"` (`{Plus, Times}`; `{Min, Plus}` for shortest paths and ground states)
- `EinsumPath[spec, t1, ...]` or `EinsumPath[spec, {dims1, ...}]`: the order of the contractions, its flops, the naive flops,
  the speed-up and the largest intermediate
- `EinsumFunction[spec, {dims1, ...}]`: a precompiled einsum for fixed shapes, with the properties `"Path"`, `"Flops"`,
  `"Speedup"`, `"Diagram"`, `"Tree"`, ...
- `EinsumGradient[spec, k, t1, ...]`: the derivative of an einsum with respect to its `k`-th tensor
- `EinsumDiagram[spec]`, `EinsumDiagram[spec, t1, ...]`: the tensor network; options `"ShowPath"`, `"Steps"`, `"Layout"`,
  `"TensorNames"`, `"Highlight"`, `"ShowDimensions"`
- `EinsumTree[spec, t1, ...]`: the contraction tree, with the indices and the flops of every intermediate
- `EinsumClearCache[]`; `$SummaVersion`, `SummaUpdateCheck[]`, `$SummaUpdateCheck`

</details>

Summa is made for contractions of moderate size. It does not run on graphics cards; for
simulations with tensor networks there are [ITensor](https://itensor.org/) and [TeNPy](https://tenpy.readthedocs.io/), for large
networks [quimb](https://quimb.readthedocs.io/) and [cotengra](https://github.com/jcmgray/cotengra).

## A first example

One session, from a trace to a tensor network:

```mathematica
Needs["Summa`"]
```

**Repeated indices.** A repeated index is summed. The trace of a matrix, and its square:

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

**An index in any number of tensors.** Here `i` is shared by three vectors, $\sum_i x_iy_iz_i$:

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

**Exact entries.** The entries can be exact, or symbols. The AKLT state of a chain of spins 1 is a matrix-product state, and the eigenvalues of its
transfer matrix give the correlation length, $1/\log 3$:

```mathematica
aklt = {Sqrt[2/3] {{0, 1}, {0, 0}}, -1/Sqrt[3] {{1, 0}, {0, -1}}, -Sqrt[2/3] {{0, 0}, {1, 0}}};
Eigenvalues[ArrayReshape[Einsum["sac,sbd->abcd", aklt, aklt], {4, 4}]]
```

$$\left\\{1,-\frac{1}{3},-\frac{1}{3},-\frac{1}{3}\right\\}$$

**A tensor network.** A string also describes a network, which `EinsumDiagram` draws. This one is the contraction that DMRG repeats at every step, the effective
Hamiltonian applied to the tensor *A* of a site: *L* and *R* are the rest of the chain, *W* is the matrix-product operator.

```mathematica
EinsumDiagram["awc,asb,wstv,bvd->ctd", "TensorNames" -> {"L", "A", "W", "R"},
  "Layout" -> {{0, 0}, {1.4, 1.2}, {1.4, 0}, {2.8, 0}}]
```

<img src="Documentation/readme_dmrg.svg" width="540" alt="The tensor network of the effective Hamiltonian of DMRG: the tensors L, W
and R in a row, joined to A by the bonds a and b and the physical index s, with the open legs c, t and d">

**The order.** The order of the contractions does not change the result, only the cost. For this network Summa finds that
of the textbooks, whichever way the string is written: first $L$ and $A$, then $W$, then $R$.

```mathematica
EinsumTree["awc,asb,wstv,bvd->ctd", {{64, 5, 64}, {64, 2, 64}, {5, 2, 2, 5}, {64, 5, 64}},
  "TensorNames" -> {"L", "A", "W", "R"}]
```

<img src="Documentation/readme_tree.svg" width="600" alt="The contraction tree of the effective Hamiltonian: L with A, then W, then R,
with the cost of each step">

The norm of a matrix-product state of forty spins (a tensor train, in numerical analysis) is written here in the simplest
way, first all the tensors of the state and then those of its conjugate. Contracted in this order it would go through the
$2^{40}$ amplitudes of the state; in the order that Summa finds, close in cost to the usual one, site by
site along the chain, the cost grows only linearly with the length:

```mathematica
n = 40; dim[k_] := Min[2^Min[k, n - k], 64];     (* the bonds, of dimension 64 at most *)
row[l_] := Table[{l[k - 1], p[k], l[k]}, {k, n}];
norm = Join[row[a], row[b]] -> {};
shapes = Join[#, #] &[Table[{dim[k - 1], 2, dim[k]}, {k, n}]];
EinsumPath[norm, shapes, "Path" -> #]["Flops"] & /@ {"Sequential", Automatic}
```

$$\\{5.58552\times 10^{14},3.24076\times 10^7\\}$$

**More examples**, with their complete inputs, are on the website: [the optical conductivity of graphene](https://n4sd4q.github.io/Summa/#the-optical-conductivity-of-graphene), [Old Faithful: a mixture of two Gaussians](https://n4sd4q.github.io/Summa/#old-faithful-a-mixture-of-two-gaussians), [rotation of an elastic tensor](https://n4sd4q.github.io/Summa/#rotation-of-an-elastic-tensor), [the four-index transformation](https://n4sd4q.github.io/Summa/#the-four-index-transformation), [the chest clinic: inference in a Bayesian network](https://n4sd4q.github.io/Summa/#the-chest-clinic-inference-in-a-bayesian-network), [the Ising model by tensor renormalisation](https://n4sd4q.github.io/Summa/#the-ising-model-by-tensor-renormalisation), [the Kretschmann scalar of a static metric](https://n4sd4q.github.io/Summa/#the-kretschmann-scalar-of-a-static-metric) and [the Kekulé structures of C₆₀](https://n4sd4q.github.io/Summa/#the-kekule-structures-of-c60). A Kubo formula is worked out in the guide with the
[examples from physics](https://n4sd4q.github.io/Summa/guides/physics-examples.html).

## Checks

`Einsum` is compared with `numpy.einsum` on 213 contractions in exact integer arithmetic, with every order and every method,
and on 40 networks the cost of the optimal order equals the lowest one found by an exhaustive search of all the orders
(`wolfram -script Tests/RunTests.wls`).
`sh Development/check_docs.sh` runs the code of the showcase, the manual, the guided tour, the README and the guides again,
in fresh kernels, and compares it with what they print.

## Related software

[`numpy.einsum`](https://numpy.org/doc/stable/reference/generated/numpy.einsum.html) defines the syntax, and
[opt_einsum](https://github.com/dgasmith/opt_einsum) the search for the contraction order, which
[cotengra](https://github.com/jcmgray/cotengra) extends to large networks (all in Python). In Julia,
[OMEinsum.jl](https://github.com/under-Peter/OMEinsum.jl) evaluates einsums with an index in any number of tensors, and
[TensorOperations.jl](https://github.com/QuantumKitHub/TensorOperations.jl) contracts indices that appear once or twice.
In Mathematica, the paclet [Wolfram/TensorNetworks](https://resources.wolframcloud.com/PacletRepository/resources/Wolfram/TensorNetworks/)
(14.3 or later) reads the same strings and searches for the order of a network; `TensorContract` sums over slots given by
their positions, and does the job when every index joins two tensors; `ResourceFunction["EinsteinSummation"]` takes names,
for pairs of indices.

## Questions and problems

Start with the [FAQ](https://n4sd4q.github.io/Summa/guides/faq.html). Problems, questions and suggestions are welcome as
[issues](https://github.com/n4sd4q/Summa/issues), with `$SummaVersion`, `$Version` and a short input that shows the problem.

## Citing

If you use Summa in published work, please cite it as described in [`CITATION.cff`](CITATION.cff). The BibTeX entry is on the
[website](https://n4sd4q.github.io/Summa/#how-to-cite).

## License

Released under the [GNU General Public License, version 3 or later](LICENSE), with two additional terms
([`NOTICE`](NOTICE)): the attribution to the author must be kept, and modified versions must say that they are modified,
by whom and when. Author: Nazzareno Africani (SISSA).