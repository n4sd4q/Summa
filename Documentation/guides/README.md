# Guides

> These pages are easier to read on the [website](https://n4sd4q.github.io/Summa/guides/), with a search, the manual and the list of the functions.

Practical guides, one subject each, and a FAQ for Summa, a Wolfram Language package for Einstein summation with the syntax of
`numpy.einsum`. You give the indices of every factor, `"ij,jk->ik"`; Summa chooses the order of the pairwise contractions and the kernel of each (BLAS, batched
or broadcasting products), with no transposes, reshapes or intermediate arrays by hand. An index may appear in any
number of tensors, and the network can be drawn as it is computed. To start, open the
[guided tour](https://n4sd4q.github.io/Summa/Summa/Examples.nb), a notebook to run cell by cell; the
[manual](https://n4sd4q.github.io/Summa/manual/) has every function, with its options and messages.

## Pages

- Start
  - [Installation](Installation.md): installing, loading, updating, and what to do when loading fails
  - [The syntax](Syntax.md): the strings of numpy, the implicit output, transposes, ellipsis and broadcasting, scalars,
    Unicode, labels of any kind
  - [FAQ](FAQ.md): short answers to the usual questions
- Recipes
  - [Repeated indices](Repeated-Indices.md): diagonals, traces and sums; an index in three or more tensors: hyperedges,
    batch indices, the CP decomposition
  - [Orders and costs](Orders-and-Costs.md): the order of the contractions and its cost, choosing it, the contraction tree,
    large networks
  - [Speed](Speed.md): the kernels, packed arrays, the plan cache, `EinsumFunction` in loops, benchmarks
  - [Diagrams](Diagrams.md): the tensor network drawn, its options, and the order of the contractions
  - [Physics examples](Physics-Examples.md): the Kubo formula of a two-band chain as one einsum, a trace at every k, the
    norm of a matrix-product state
  - [Exact networks](Exact-Networks.md): dimer coverings, colourings and the Potts model, square ice, the Jones polynomial, the enumerators of a quantum code, the 9j symbol
  - [Data and engineering](Data-and-Engineering.md): Gaussian mixtures, Bayesian networks, finite elements, polycrystals, shortest paths, the factors of a tensor, a molecule
- Reference
  - [How it works](How-It-Works.md): parsing, the preprocessing of each tensor, the search of the order, the kernels,
    execution and the cache

The code on these pages is run, and gives what is shown after it: a formula as `TeXForm` writes it, or a result as a
terminal prints it; the pictures are drawn by the code before them.
