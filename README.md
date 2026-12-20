# Benchmarking MTK against CasADi for kite modelling

## Input

https://github.com/1-Bart-1/symawe-casadi/pull/8

## Goal

Create a small MWE that highlights the performance difference (or at least one aspect of it).

The PR compares a CasADi model compiled to C against SymbolicAWEModels.jl on a kite model. Its own
small example, a chain of point masses, compares CasADi against a hand-written Julia kernel and not
against ModelingToolkit (MTK). This repo adds the MTK version of that chain, so that all three can be
compared on the same system.

## The test problem

A chain of N point masses hangs from a fixed anchor and is released level. Spring k joins mass k-1 to
mass k, so there are N springs and 6N states. Every mass is 0.1 kg and every spring has rest length 1 m,
stiffness 1e4 N/m and damping 50 Ns/m. The chain is flown for 5 s with absolute and relative tolerance
1e-6, starting with a step of 1e-4 s. Each mass only interacts with its neighbours, so the Jacobian is
sparse and banded.

| variant | what it is |
|---|---|
| `casadi` | the PR's `chain.py`, unchanged: CasADi compiled to C, with the PR's own Rodas5P and block LU |
| `julia_kernel` | the PR's `chain.jl`, unchanged: a hand-written kernel, ForwardDiff, KLU and the same Rodas5P |
| `julia_kernel_block` | the same, with the block LU in place of KLU and the states read without bounds checks (`bin/bench.py` changes a copy; see [Block LU](#block-lu)) |
| `julia_kernel_fbdf`, `julia_kernel_fbdf_block` | `julia_kernel/chain_julia_kernel.jl`: the same kernel, Jacobian and state reading, with FBDF from OrdinaryDiffEq in place of its own Rodas5P, with KLU or the block LU (see [Julia kernel with FBDF](#julia-kernel-with-fbdf)) |
| `mtk_rodas5p` | `mtk/chain_mtk.jl`: ModelingToolkit 11.48.0, `mtkcompile`, sparse analytic Jacobian, Rodas5P and KLU from OrdinaryDiffEq |
| `mtk_fbdf` | the same MTK model solved with FBDF (the solver SymbolicAWEModels.jl uses) and KLU |
| `casadi_jl_rodas5p`, `casadi_jl_fbdf` | `casadi_jl/chain_julia_casadi.jl`: the link kernel of `chain.py` in CasADi's native Julia bindings ([CasADiNative.jl](https://github.com/casadi/CasADiNative.jl) 0.2.0, CasADi 3.8.2, no Python), mapped over the links and compiled to C; Rodas5P or FBDF and KLU from OrdinaryDiffEq, as for MTK. Julia 1.13.5 (see [CasADi from Julia](#casadi-from-julia)) |
| `casadi_jl_rodas5p_block`, `casadi_jl_fbdf_block` | the same, with a block LU written in Julia in place of KLU (see [Block LU](#block-lu)) |
| `mtk_rodas5p_block`, `mtk_fbdf_block` | the MTK model with the same block LU in place of KLU |
| `mtk_fbdf_fd` | the MTK model without a generated Jacobian (`jac = false`): FBDF computes it by sparse finite differences on MTK's sparsity pattern, with KLU (see [MTK without a generated Jacobian](#mtk-without-a-generated-jacobian)) |
| `mtk_fbdf_fd_block` | the same, with the block LU in place of KLU |

All runs use one core and one thread, and each run is a separate process.

## Results

The five variants of the plot were run in three rounds, interleaved, N = 5 to 1280 masses
(`bin/bench --fresh`, the default sweep). The plot and the two tables below show the medians of the
three; the full tables, with the smallest and largest of the three rounds next to each median, are
in [docs/three-rounds/table.md](docs/three-rounds/table.md). The rows for N = 2560 and the sections
further down (Block LU, Julia kernel with FBDF, Julia 1.14, MTK without a generated Jacobian, ...)
are from earlier sweeps of one round each, N = 5 to 1280 and 2560 for these five variants
([docs/results.md](docs/results.md) on Julia 1.13.5, [docs/julia-1.14/](docs/julia-1.14/table.md),
and [docs/plot.png](docs/plot.png) up to N = 2560); their flight times for the same variant and N
differ from the medians by 0–3 %, and by 5 % for the Julia kernel with the block LU at N = 20.

![Time per step, flight time and compile cost against N](docs/three-rounds/plot.png)

The plot shows five variants: the PR's CasADi, the Julia kernel with the block LU (on Julia 1.14,
see [Block LU](#block-lu)), the same kernel with FBDF and the block LU (on Julia 1.14, see
[Julia kernel with FBDF](#julia-kernel-with-fbdf)), CasADi from Julia with FBDF and the block LU (on Julia 1.13.5, see
[CasADi from Julia](#casadi-from-julia)), and MTK with FBDF without a generated Jacobian and
with the block LU (`mtk_fbdf_fd_block` on Julia 1.14, the fastest MTK variant, and with
`mtk_fbdf_fd` the only ones that run at every N, see
[MTK without a generated Jacobian](#mtk-without-a-generated-jacobian)). All variants are in the
tables of [docs/julia-1.14/](docs/julia-1.14/table.md). The tables below have the same five
variants and the same numbers as the plot, so they mix Julia versions the same way: the Julia kernel and
MTK are from Julia 1.14, the rest from Julia 1.13.5. The MTK variants with a generated Jacobian
(Rodas5P and FBDF), CasADi from Julia with KLU and the other block-LU variants are in
[docs/julia-1.14/](docs/julia-1.14/table.md) and in [Block LU](#block-lu), as is the Julia kernel with
KLU; MTK without a generated Jacobian with KLU is in
[MTK without a generated Jacobian](#mtk-without-a-generated-jacobian).

All variants that use OrdinaryDiffEq (MTK and CasADi from Julia) run with a workaround for
[LinearSolve.jl#1596](https://github.com/SciML/LinearSolve.jl/issues/1596) (see
[LinearSolve workaround](#linearsolve-workaround)). All their runs were repeated with it,
except MTK at N = 1280: those runs hit the 30 minute cap while compiling, which the workaround does
not change, so their timeout rows are from the earlier sweep. MTK with FBDF at N = 1280 was run once
more on Julia 1.14 with the workaround, and it still timed out.

Julia 1.14 keeps the machine code it compiles in a cache on disk, shared by all sessions
(`~/.julia/cache/v1.14/objcache-lmdb1`), so a run that repeats an earlier one loads its code
instead of compiling it. `bin/bench.py` treats it as CasADi's kernel cache: round 1 runs with an
empty cache, the later rounds share one per variant (`output/results/cache/julia/<variant>`), the
`cache` column says which, and the compile tables count the runs with an empty cache only, so the
compile costs are those of a first run. In the three-round sweep that is round 1, and round 2 at
N = 5. The earlier one-round sweeps switched the cache off (`JULIA_OBJCACHE=0`, which still does). The Julia kernel and MTK without
a generated Jacobian were re-run that way for all N, and MTK with the generated Jacobian and the
block LU for N = 5 to 320; the MTK runs with the generated Jacobian and KLU on Julia 1.14 were not,
so their compile costs are with the cache on (see [Julia 1.14](#julia-114)).

**Flight time** (steps × time per step, in seconds, for one 5 s flight):

| N | states | CasADi [s] | Julia kernel, block LU [s] | Julia kernel, FBDF, block LU [s] | CasADi from Julia, FBDF, block LU [s] | MTK, FBDF, no generated Jacobian, block LU [s] |
|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 0.0112 | 0.00986 | 0.00461 | 0.00490 | 0.00451 |
| 80 | 480 | 0.0411 | 0.0380 | 0.0158 | 0.0171 | 0.0160 |
| 320 | 1,920 | 0.118 | 0.109 | 0.0572 | 0.0628 | 0.0628 |
| 1280 | 7,680 | 0.458 | 0.422 | 0.270 | 0.302 | 0.324 |
| 2560 (one round) | 15,360 | 0.852 | 0.771 | 0.554 | 0.621 | 0.631 |

From N = 20 on, the three rounds of each flight time lie within 3.2 % of each other, and within
1 % for most (see [Caveats](#caveats)).

**Compile cost** (build + first solve, in seconds; with an empty kernel or code cache):

| N | CasADi [s] | Julia kernel, block LU [s] | Julia kernel, FBDF, block LU [s] | CasADi from Julia, FBDF, block LU [s] | MTK, FBDF, no generated Jacobian, block LU [s] |
|---:|---:|---:|---:|---:|---:|
| 20 | 7.7 | 2.0 | 2.9 | 4.4 | 5.0 |
| 80 | 7.7 | 2.0 | 2.9 | 4.5 | 5.9 |
| 320 | 7.7 | 2.1 | 2.9 | 4.5 | 10.1 |
| 1280 | 8.2 | 2.4 | 3.1 | 4.7 | 46.2 |
| 2560 (one round) | 8.9 | 2.8 | 3.6 | 5.2 | 212 |

What the compile cost includes: every run is a new process, so it is not a warm Julia session
(and Revise plays no part). The clock starts after the packages are loaded. **Build** is the setup
of the model and the solver: for MTK `mtkcompile` and `ODEProblem`, for CasADi building the
kernels and compiling them to C. **First solve** is the first 5 s flight, which compiles the
solver and model code that this problem needs and that the packages' precompiled images do not
hold. Not included are starting Julia or Python (about 0.1 s and 0.01 s) and loading the
packages (`using` and `import`), which add, measured the same way on one core:

| | MTK | CasADi from Julia | Julia kernel | Julia kernel with FBDF | CasADi (Python) |
|---|---:|---:|---:|---:|---:|
| start and load the packages [s] | 2.5 | 2.7 | 0.6 | 0.8 | 0.1 |

In a session that has already solved the model once, a second solve compiles nothing. After
changing N, the Julia kernel compiles nothing either, since N is only a value at run time, while
MTK generates and compiles new code for the new model.

### What it shows

- **The Julia kernel with FBDF and the block LU is the fastest from N = 320 on.** The PR's kernel,
  given to OrdinaryDiffEq's FBDF in place of its own Rodas5P, has a flight time 2.1 times lower
  than the PR's CasADi at N = 320, 1.7 times at N = 1280 and 1.5 times at N = 2560 (0.554 against
  0.852 s), and 8–11 % lower than CasADi from Julia with the same solver from N = 80 on, more than
  the spread of the rounds. It compiles in 3–4 s.
  See [Julia kernel with FBDF](#julia-kernel-with-fbdf).
- **With a block LU, the OrdinaryDiffEq solvers are the fastest.** FBDF with the block LU in place
  of KLU has the lowest flight time at every N, with CasADi from Julia and with MTK without a
  generated Jacobian alike: 2.3–2.5 times lower than the PR's CasADi at N = 20, 1.9 times at N = 320,
  1.4–1.5 times at N = 1280 and 1.35–1.37 times at N = 2560 (0.621 and 0.631 against 0.852 s). FBDF takes
  more steps than the PR's Rodas5P (1353 against 536 at N = 2560), but each costs less than a third
  as much (459 against 1590 µs). See [Block LU](#block-lu).
- **The model code is not where most of the time goes.** With the same solver and linear algebra,
  MTK's generated right-hand side and CasADi's compiled kernels cost the same per step (51.6 against
  51.5 µs at N = 320 with FBDF and the block LU; the flight times are equal too, 0.0628 s, with
  overlapping rounds). The Julia kernel's right-hand side is cheaper, which makes its step about
  9 % cheaper (46.9 µs). The larger differences come from the
  integrator and the linear algebra around them.
- **The Julia kernel, with two changes, beats the PR's CasADi with the same algorithm.** Both run
  the same Rodas5P and take the same steps. The PR's `chain.jl` with KLU is about 1.6 times slower
  than the PR's CasADi at every N. With the block LU and without bounds checks when the right-hand
  side reads the states, it is 7–12 % faster from N = 20 on (0.109 against 0.118 s at N = 320, 0.771 against 0.852 s
  at N = 2560). See [Block LU](#block-lu).
- **With KLU, the OrdinaryDiffEq solvers are level with or slower than the PR's CasADi:** MTK with
  FBDF 0.124 against 0.117 s at N = 320, CasADi from Julia with FBDF 0.592 against 0.457 s at
  N = 1280. Part of that was LinearSolve dropping the stored zeros of the matrix, which cost
  22–39 % per step and is switched off here (see [LinearSolve workaround](#linearsolve-workaround)).
  With KLU, FBDF is faster than Rodas5P on MTK (by 1.7 times at N = 320): its steps are cheaper
  (102 against 335 µs) though it takes more of them (1216 against 629).
- **Compile cost is the largest difference, and it is MTK's.** CasADi costs 8–9 s at every N,
  CasADi from Julia 4–5 s and the Julia kernel 2–3 s, all nearly flat in N. MTK grows faster than
  N. With the generated Jacobian it took 16 s at N = 20 and 164 s at N = 320 on Julia 1.13.5, and
  more than the 30 minute cap at N = 1280, nearly all of it compiling the Jacobian in the first
  solve; reported as [ModelingToolkit.jl#5581](https://github.com/SciML/ModelingToolkit.jl/issues/5581).
  Without it, with finite differences, MTK runs at every N, but compiles in 10 s at N = 320, 46 s
  at N = 1280 and 200 s at N = 2560 (Julia 1.14), more than CasADi from N = 320 on (see
  [MTK without a generated Jacobian](#mtk-without-a-generated-jacobian)).
- **Julia 1.14 caches compiled code on disk.** A run that repeats an earlier one loads its code
  and compiles several times faster (MTK without a generated Jacobian, with the block LU, at
  N = 1280: 17 s in rounds 2 and 3 against 46 s in round 1). All compile costs here are with an
  empty cache or the cache off, except those of the Julia 1.14 MTK runs with the generated Jacobian
  and KLU (see [Julia 1.14](#julia-114)).
- **Missing numbers:** MTK with the generated Jacobian has no steady-state numbers at N = 1280 and
  above, because those runs timed out while compiling.

### LinearSolve workaround

About 44 % of the stored entries of the solvers' matrix `W = I/(γh) - J` are exactly zero: the
couplings to the y direction, since the chain moves in the x-z plane. LinearSolve 5.21.1 drops
stored zeros by default (`NonstructuralZeros.Auto`), and redoes the KLU symbolic analysis each time
one of them turns nonzero, 330 times in one Rodas5P flight at N = 1280. OrdinaryDiffEq gives no way
to set this option, so `mtk/chain_mtk.jl` and `casadi_jl/chain_julia_casadi.jl` switch it off on
the solver's linear cache after `init` (`LINSOLVE_REDUCTION=auto` keeps the default). The step
counts and solutions are unchanged. Reported upstream:
[LinearSolve.jl#1596](https://github.com/SciML/LinearSolve.jl/issues/1596), with the MTK numbers
in [a comment](https://github.com/SciML/LinearSolve.jl/issues/1596#issuecomment-7871394890).

| time per step [µs] | LinearSolve default | workaround |
|---|---:|---:|
| MTK, Rodas5P, N = 320 | 429 | 335 |
| MTK, FBDF, N = 320 | 142 | 102 |
| CasADi from Julia, Rodas5P, N = 1280 | 2142 | 1318 |
| CasADi from Julia, FBDF, N = 1280 | 584 | 443 |

### CasADi from Julia

`casadi_jl/chain_julia_casadi.jl` writes the same link kernel as `chain.py` with CasADi's native
Julia bindings, without Python. CasADi maps it over the links and generates C for the right-hand
side and the kernel Jacobians, and Julia integrates the result with the same OrdinaryDiffEq solvers
and KLU as the MTK variants. So it has CasADi's model building, but MTK's solver. One round on
Julia 1.13.5 (CasADiNative.jl does not support 1.14 yet), same settings. Its flight times and
compile costs are in the main tables above; the full tables are in
[docs/results.md](docs/results.md).

- **Same steps as MTK:** with Rodas5P the step counts and tips are the same as MTK's at every N
  where MTK finished (for example 629 steps at N = 320). With FBDF they are the same at N = 80 and
  320 and differ by about 1 % at N = 5 and 20 (973 against 960 steps at N = 20).
- **Steady state is level with MTK** (102 against 102 µs per step with FBDF at N = 320, 315
  against 335 with Rodas5P), because most of each step is spent in the solver and KLU, not in the
  model. With KLU it is slower than the PR's CasADi variant, which has its own Rodas5P and block
  LU: 0.59 against 0.46 s of flight time at N = 1280 with FBDF. With the block LU it is faster.
- **Slower with KLU, faster with the right solver and the two fixes.** Both evaluate the same
  CasADi C kernels, so the difference is the integrator and the linear algebra around them. With
  the LinearSolve workaround, the block LU and FBDF, CasADi from Julia has a lower flight time than
  the PR's CasADi at every N: 0.302 against 0.458 s at N = 1280, 0.063 against 0.118 s at
  N = 320 (see [Block LU](#block-lu)). With KLU it is slower: with Rodas5P at N = 1280 they take
  about the same number of steps (564 against 590), but a step costs 1318 against 774 µs. A profile
  of that case puts about 70 % of a step in the linear solve: the KLU solves (40 %; Rodas5P solves 8
  times per step), the refactorization (21 %) and KLU's pivot-growth and scaling checks (about 12 %).
  The CasADi kernels take about 19 %. The PR's `factorization.py` plans the LU once on the pattern,
  as small dense blocks in one array, and `driver.c` factors `I/(γh) - J` by dense block products
  alone, with no pivoting or search, and runs Rodas5P in C without allocating per step. Without the
  [LinearSolve workaround](#linearsolve-workaround) the gap was larger (2142 µs per step), with about
  half of the time in LinearSolve's handling of the stored zeros. With a [block LU](#block-lu) in
  place of KLU the Rodas5P step costs 647 µs, less than in the PR's driver, so with Rodas5P it
  is faster too (0.365 against 0.457 s).
- **Compile cost stays flat:** 4–5 s from N = 20 to N = 1280, of which about 1.5 s is the build
  (CasADi plus the C compiler) and the rest the first solve. MTK on Julia 1.14 is cheaper only at
  N = 20 (2.6 against 3.6 s with FBDF). At N = 1280, where MTK took more than
  30 minutes, it gives the first numbers for the OrdinaryDiffEq solvers.
- **The kernel has to be mapped.** Writing the whole chain as one flat expression instead gives C
  code that grows with N: 2.9 MB and 32 s of compiling at N = 320.

### Block LU

The `*_block` variants replace KLU with a block LU: the factorization in `common/block_factors.jl`
(about 110 lines), wrapped as a LinearSolve algorithm in `common/block_lu.jl` for the MTK and
CasADi-from-Julia scripts, and called directly from the Julia kernel's own Rodas5P in
`julia_kernel_block`. Each point's 6 states form a node, and each link only couples neighbouring
points, so the solvers' matrix is block tridiagonal with dense 6 × 6 blocks. Which stored entry
goes into which block is planned once. Each new matrix is then factored by block Gaussian
elimination along the chain (StaticArrays blocks, one 6 × 6 inverse and three block products per
point), without pivoting between nodes, as the PR's `driver.c` does. Each 6 × 6 block is inverted
by its 3 × 3 blocks, also without pivoting: the positions' block is a multiple of the identity.
The solves reuse the factors until the solver passes a new matrix. They are bound by the chain of
6 × 6 products from node to node, each waiting for the one before, not by the number of
operations. So the factorization also stores each inverse times the block to the next node, which
leaves one product per node on that chain in the back substitution, not two, and each product adds
up the block's columns in a tree, 4 operations deep instead of 6. This makes a solve 25 % faster
(16 against 21 µs at N = 1280) and the FBDF step 8–10 % faster, for every block-LU variant. The MTK script reads where
`mtkcompile` put each point's states, so the block LU needs no change to the model. One round;
CasADi from Julia on Julia 1.13.5, MTK and the Julia kernel on Julia 1.14, with KLU on the same
version. MTK at N = 1280 was not run with the generated Jacobian (it times out while compiling).

Flight time [s], with KLU → with the block LU:

| | N = 20 | N = 80 | N = 320 | N = 1280 |
|---|---:|---:|---:|---:|
| CasADi from Julia, Rodas5P | 0.0205 → 0.0107 | 0.078 → 0.0394 | 0.198 → 0.0982 | 0.744 → 0.365 |
| CasADi from Julia, FBDF | 0.00924 → 0.00490 | 0.0336 → 0.0172 | 0.124 → 0.0639 | 0.592 → 0.308 |
| MTK, Rodas5P | 0.0201 → 0.0107 | 0.0810 → 0.0426 | 0.209 → 0.113 | timeout |
| MTK, FBDF | 0.00835 → 0.00422 | 0.0323 → 0.0159 | 0.127 → 0.0636 | timeout |
| MTK, FBDF, no generated Jacobian | 0.00846 → 0.00451 | 0.0327 → 0.0161 | 0.128 → 0.0639 | 0.616 → 0.327 |
| Julia kernel (its own Rodas5P), see below | 0.0170 → 0.0104 | 0.0659 → 0.0389 | 0.189 → 0.112 | 0.727 → 0.420 |
| Julia kernel, FBDF, see [Julia kernel with FBDF](#julia-kernel-with-fbdf) | 0.00864 → 0.00461 | 0.0313 → 0.0159 | 0.118 → 0.0575 | 0.553 → 0.272 |
| CasADi (PR), for comparison | 0.0112 | 0.042 | 0.117 | 0.457 |

- **Rodas5P:** the same steps and tips as with KLU. With CasADi from Julia a step costs 2.0 times
  less (647 against 1318 µs at N = 1280), less than in the PR's driver (774 µs), so the flight
  time is 0.365 against 0.457 s. The first version of the block LU inverted each 6 × 6 block with
  StaticArrays' `inv`, which pivots (about 200 ns); by its 3 × 3 blocks it takes 25 ns, which cut
  the Rodas5P step from 892 to 671 µs, and the faster solves to 647 µs.
- **FBDF:** a step costs 1.9 times less (230 against 443 µs at N = 1280; 254 µs before the faster
  solves). FBDF factors only when
  it updates its matrix, so it gains less from the faster inverse. It takes slightly different
  steps at small N with the block LU (960 against 973 at N = 20), because its Newton iterations
  see different rounding. Its flight time is the lowest of all variants at every N, together with
  MTK with the block LU: 1.5 times lower than the PR's CasADi at N = 1280 and 1.8 times at N = 320.
- **MTK gains as much.** With the block LU, MTK takes the same steps as CasADi from Julia, and a
  step costs about the same: 52.2 against 52.4 µs with FBDF and 179 against 156 µs with Rodas5P at
  N = 320, down from 104 and 333 µs with KLU. So with this solver too the model is not where the
  time goes. MTK's compile cost does not change (86–90 s at N = 320 on Julia 1.14 with its code
  cache off, against 87 s for FBDF with KLU), since it is in compiling the first solve, not in the
  linear solver.
- **Compile cost** of CasADi from Julia is 4.5–5.4 s with the block LU from N = 5 to 1280, against
  3.6–4.8 s with KLU, of which 1.5 s is the build. It stays flat in N.
- **Only for chains.** The block LU relies on the block tridiagonal structure of this test problem
  and on diagonal blocks that dominate, so it needs no pivoting. The PR's planner handles any
  network of nodes. A kite model with a bridle would need that general plan.
- **The Julia kernel, with two changes, is faster than the PR's CasADi.** `julia_kernel_block`
  takes the same steps and reaches the same tips as the PR's `chain.jl`, at 711 against 1233 µs
  per step at N = 1280 (0.420 against 0.727 s of flight time), and 177 against 300 µs at N = 320;
  the PR's CasADi takes 774 and 185 µs. Two changes, made by `bin/bench.py` in a copy, and the
  faster solves of the block LU (741 → 711 µs):
  - **The block LU** in place of KLU: 1234 → 906 µs at N = 1280. The kernel calls KLU directly,
    without LinearSolve, so it never had the cost of the reduction.
  - **No bounds checks when the right-hand side reads the states:** 906 → 741 µs. `point` reads a
    point's three states with an `SVector` of indices, `x[index(i, offset)]`, and that indexing
    keeps its bounds checks even under `@inbounds`; they cost 2/3 of each right-hand side (32
    against 11 µs at N = 1280, 7 per Rodas5P step). Reading the three states one by one
    (`SVector(x[j + 1], x[j + 2], x[j + 3])`), with `@propagate_inbounds` on `point` and
    `inputs` and `@inbounds` on the loop over the links in `rate!`, removes them. `@inbounds`
    alone, or `@inline`, changes nothing. JET's `report_opt` finds no runtime dispatch in the
    per-step functions, with or without the change.

  Most of a step at N = 1280 is now the ForwardDiff Jacobian (about 230 µs, called once per
  step), the 8 solves (170 µs before the faster solves, about 30 µs less since) and the block
  factorization (146 µs).
- **Reported upstream** as a comparison on
  [LinearSolve.jl#1596](https://github.com/SciML/LinearSolve.jl/issues/1596), in
  [a comment](https://github.com/SciML/LinearSolve.jl/issues/1596#issuecomment-7872003301) with
  the µs per step for KLU, KLU without the reduction, and the block LU, and
  [a follow-up](https://github.com/SciML/LinearSolve.jl/issues/1596#issuecomment-7872407461) with
  the numbers for the faster 6 × 6 inverse.

### Julia kernel with FBDF

`julia_kernel/chain_julia_kernel.jl` takes the kernel of the PR's `chain.jl` unchanged (`link`, its
ForwardDiff Jacobian, the wiring and the planning of the sparse pattern), with the states read
without bounds checks as in `julia_kernel_block`, and passes the right-hand side and the Jacobian
to OrdinaryDiffEq through an `ODEFunction` (`jac`, `jac_prototype`), as
`casadi_jl/chain_julia_casadi.jl` does with CasADi's kernels. Its own environment (`julia_kernel/`)
has the same versions as `mtk/`. `julia_kernel_fbdf_block` uses FBDF and the block LU,
`julia_kernel_fbdf` FBDF and KLU (with the [LinearSolve workaround](#linearsolve-workaround)); the
script also takes `rodas5p` and `rodas5p_block`. Julia 1.14, one round, code cache off.

| N | Julia kernel, FBDF, block LU: steps, µs per step, flight time [s] | CasADi from Julia, FBDF, block LU | CasADi (PR) |
|---:|---|---|---|
| 20 | 960, 4.8, 0.00461 | 960, 5.1, 0.00490 | 888, 12.6, 0.0112 |
| 320 | 1219, 47.2, 0.0575 | 1219, 52.4, 0.0639 | 631, 185, 0.117 |
| 1280 | 1345, 203, 0.272 | 1338, 230, 0.308 | 590, 774, 0.457 |
| 2560 | 1309, 423, 0.554 | 1353, 459, 0.621 | 536, 1590, 0.852 |

- **The lowest flight time from N = 320 on.** At N = 80 MTK with FBDF, the generated Jacobian and
  the block LU is level with it (0.0159 s), and at N = 20 MTK's FBDF variants with the block LU
  are slightly faster (0.00422 and 0.00451 against 0.00461 s, one round, not significant).
- **The same steps as CasADi from Julia and MTK** up to N = 320; at larger N they differ by a few
  percent through rounding.
- **With KLU it is level with the PR's CasADi at N = 320 and slower above** (0.118 against 0.117 s
  at N = 320, 0.553 against 0.457 s at N = 1280, 1.07 against 0.852 s at N = 2560), but faster
  than CasADi from Julia and MTK with KLU (97 against 102 and 104 µs per step at N = 320, 407
  against 443 µs for CasADi from Julia at N = 1280). The block LU makes its step 1.9–2.1 times
  cheaper (407 → 203 µs at N = 1280, 790 → 423 µs at N = 2560).
- **A step costs 6–12 % less than with CasADi from Julia,** from the right-hand side: 11 against
  16 µs at N = 1280, called 3.6 times per step. (The two run on different Julia versions, 1.14 and
  1.13.5.) The ForwardDiff Jacobian costs 224 µs at N = 1280, but FBDF computes only 23 of them in
  a flight and factors 53 times, so a step is mostly the right-hand side, the solves and the
  integrator's own vector operations. With OrdinaryDiffEq's Rodas5P, which needs the Jacobian every
  step, a step costs 760 µs (one run at N = 1280, not in the sweep), about as much as with the
  kernel's own Rodas5P (711 µs).
- **Compile cost 2.9–3.6 s**, flat in N: about 1 s more than with its own Rodas5P, for compiling
  OrdinaryDiffEq's FBDF for this problem, and 1.5 s less than CasADi from Julia, which also
  generates and compiles C. Loading the packages takes 0.8 s, against 0.6 s.
- **No longer self-contained:** it needs OrdinaryDiffEqBDF and LinearSolve, and the block LU of
  `common/`. The script is 125 lines, against 192 for `chain.jl` with its own Rodas5P.

### Multithreading

`julia_kernel_threaded/chain_julia_kernel_threaded.jl` is `julia_kernel/chain_julia_kernel.jl`
with two parts of a step spread over threads:

- **The right-hand side,** switched on by `THREADED_RHS=1`: two Polyester `@batch` loops
  (`minbatch = 32`), the first writing each link's pull into a buffer, the second setting each
  point's rates from its own two links (gravity − pull_i + pull_i+1), so no two threads write the
  same entry.
- **The block LU,** with the solvers `fbdf_pblock` and `rodas5p_pblock`:
  `common/parallel_block_lu.jl` cuts the chain into P segments (one per thread) at P − 1 separator
  nodes, as in the SPIKE algorithm. Each segment couples only to the separators at its two ends,
  so the segments are factored, and later solved, at the same time. The separators then form a
  block tridiagonal system of P − 1 nodes (their Schur complement), solved serially, and each
  segment's solution is corrected for its separators' values, again in parallel. Each segment
  also computes its two spikes (the columns of its inverse times its couplings to the
  separators), so this does about twice the arithmetic of the serial block LU. It agrees with
  `A \ b` to 4e-16 for N = 1 to 101 and P = 1 to 7.

The Jacobian and the integrator's own vector operations stay serial: FBDF has no option to
thread them. Adding Polyester to `julia_kernel/` would move SciMLBase, NonlinearSolve and a few
other packages to newer versions, so the script has its own environment
(`julia_kernel_threaded/`); the serial and threaded runs below all use it, which is why the
serial numbers differ from the table above. AMD Ryzen 7 7840U (a laptop), the serial runs pinned
to one core, the threaded runs to four physical cores.

The block LU on its own (a block tridiagonal matrix of the chain's shape, best of 30, µs):

| N | factor, serial | factor, 4 threads | solve, serial | solve, 4 threads |
|---:|---:|---:|---:|---:|
| 320 | 59.2 | 32.5 | 4.0 | 2.7 |
| 1280 | 232 | 131 | 16.5 | 7.8 |
| 2560 | 466 | 261 | 33.7 | 15.2 |

A flight with FBDF, three rounds, interleaved (median of the three; spread under 5 %):

| N | right-hand side | block LU | right-hand side [µs] | steps | µs per step | flight time [s] |
|---:|---|---|---:|---:|---:|---:|
| 320 | serial | serial | 3.2 | 1219 | 55.3 | 0.0674 |
| 320 | 4 threads | serial | 1.7 | 1219 | 56.4 | 0.0688 |
| 320 | 4 threads | 4 threads | 1.7 | 1219 | 56.0 | 0.0683 |
| 1280 | serial | serial | 12.7 | 1345 | 235 | 0.316 |
| 1280 | 4 threads | serial | 5.9 | 1361 | 227 | 0.309 |
| 1280 | 4 threads | 4 threads | 6.0 | 1342 | 212 | 0.284 |
| 2560 | serial | serial | 25.0 | 1309 | 498 | 0.652 |
| 2560 | 4 threads | serial | 11.5 | 1353 | 466 | 0.631 |
| 2560 | 4 threads | 4 threads | 11.5 | 1353 | 403 | 0.545 |

Where the time of one flight goes (one flight each, with timers around each part, so the totals
are a little higher; ms):

| N | threads | right-hand side | Jacobian | factor | solve | rest | flight |
|---:|---|---:|---:|---:|---:|---:|---:|
| 1280 | serial | 65 | 8 | 12 | 87 | 151 | 323 |
| 1280 | 4, both | 42 | 6 | 8 | 44 | 198 | 299 |
| 2560 | serial | 133 | 14 | 27 | 176 | 325 | 674 |
| 2560 | 4, both | 63 | 13 | 16 | 78 | 389 | 559 |

- **The parts on threads get 1.8–2.2 times faster on 4 threads** (the right-hand side 2.1–2.2,
  the factorization 1.8, the solve 2.1–2.2), not 4: the segments' spikes double the work of the
  block LU, and the right-hand side is short (6–12 µs a call) next to the cost of waking the
  threads.
- **A flight is 10 % faster at N = 1280 and 16 % at N = 2560, and not faster at N = 320.** The
  right-hand side alone gives 2–3 %; the parallel block LU adds the rest.
- **The integrator's own work is now the largest part, and it grows with threads** (151 → 198 ms
  at N = 1280, 325 → 389 ms at N = 2560). It is serial, and FBDF cannot be told to thread it.
  Why it grows was not measured; likely causes are the vectors moving between the cores' caches,
  and a lower clock with four cores busy on a laptop CPU.
- **The step count changes** (1345 → 1361 → 1342 at N = 1280, 1309 → 1353 at N = 2560): the sums
  are taken in a different order, and the rounding changes the step size control. At N = 320 the
  steps are the same and the tip agrees to 1e-7.
- **Not used in the comparison:** the other variants (CasADi, MTK, the PR's kernel) run on one
  thread. The parallel block LU would work the same with MTK or CasADi's right-hand side, through
  LinearSolve, but those environments do not have Polyester.

### Julia 1.14

The Julia variants were run again on Julia 1.14.0-beta2 (the `1.14+opt` juliaup channel), one round,
same settings, with the manifests still pinned to the 1.13.5 resolution. CasADi was not re-run: its
rows in the 1.14 tables and plot are copied from the 1.13.5 sweep, and so are the CasADi-from-Julia
rows. At N = 1280, MTK with FBDF was run again with the LinearSolve workaround and still hit the
30 minute cap; the Rodas5P timeout is from the earlier 1.14 sweep. MTK with FBDF was also run at
N = 640. These MTK runs with the generated Jacobian had Julia 1.14's code cache on (see
[Results](#results)), so a run at an N that had been run before loaded part of its code; the
Julia kernel and MTK without a generated Jacobian were re-run with the cache off, at N = 5 to 2560,
and MTK with the generated Jacobian and the block LU at N = 5 to 320.
Tables and plot: [docs/julia-1.14/](docs/julia-1.14/table.md).

Compile cost (build + first solve, in seconds):

| N | Julia kernel 1.13 [s] | 1.14 [s] | MTK Rodas5P 1.13 [s] | 1.14, cache on [s] | MTK FBDF 1.13 [s] | 1.14, cache on [s] | MTK FBDF, no generated Jacobian, 1.14 [s] | the same, block LU, 1.14 [s] |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 2.3 | 1.7 | 15.7 | 2.8 | 15.0 | 2.6 | 4.6 | 5.0 |
| 80 | 2.4 | 1.7 | 29.6 | 5.7 | 28.1 | 5.3 | 5.4 | 5.8 |
| 320 | 2.5 | 1.9 | 164 | 23.9 | 158 | 20.9 | 9.6 | 10.0 |
| 640 | – | 2.1 | – | – | – | 56.2 | 15.7 | 15.8 |
| 1280 | 3.1 | 2.4 | > 1800 | > 1800 | > 1800 | > 1800 | 47.4 | 49.3 |
| 2560 | – | 3.1 | – | – | – | – | 200 | 212 |

- **Most of MTK's drop in compile cost is the cache.** With the cache on, MTK with the generated
  Jacobian compiled in 23.9 s (Rodas5P) and 20.9 s (FBDF) at N = 320, 7 times less than on Julia
  1.13.5. With the cache off, one FBDF run at N = 320 took 87 s, 1.8 times less than the 158 s on
  Julia 1.13.5, and the block-LU runs 86 s (Rodas5P) and 90 s (FBDF). At N = 1280 both MTK solvers hit the 30 minute cap.
- **The earlier 1.14 sweep gave 90 s for Rodas5P at N = 320**, and later runs about 21 s: the first
  run at an N compiles, the later ones load from the cache.
- **The Julia kernel compiles slightly faster than on Julia 1.13.5** (1.7–3.1 s against 2.3–3.1 s).
  With the cache on it was 0.7–1.5 s.
- **Steady state is unchanged** (for example 104 µs per step for FBDF and 333 µs for Rodas5P at
  N = 320, against 102 and 335 µs), and the step counts are the same.
- One round only.

### Where MTK's compile time goes

The first calls of MTK's generated right-hand side and Jacobian were timed on their own, each N in
a new process, before the first FBDF solve (Julia 1.14, `mtkcompile` and
`ODEProblem(...; jac = true, sparse = true)` as in `mtk/chain_mtk.jl`), with Julia 1.14's code
cache on: N = 80, 320 and 640 had been run before, so their times may be partly loaded from it.
The sizes are those of the generated code as text.

| N | nonzeros of J | RHS code | Jacobian code | first RHS call [s] | first Jacobian call [s] | rest of the first solve [s] |
|---:|---:|---:|---:|---:|---:|---:|
| 20 | 1,164 | 0.17 MB | 1.7 MB | 0.08 | 0.25 | 0.8 |
| 80 | 4,764 | 0.72 MB | 7.0 MB | 0.6 | 1.5 | 0.9 |
| 160 | 9,564 | 1.4 MB | 14 MB | 1.4 | 17.3 | 1.2 |
| 320 | 19,164 | 2.9 MB | 29 MB | 3.2 | 11.1 | 1.0 |
| 640 | 38,364 | 6.0 MB | 58 MB | 6.3 | 35.7 | 1.3 |

- **The Jacobian is the cost.** Its generated code is about 1,500 characters per nonzero, ten
  times the size of the right-hand side at every N (572,000 lines at N = 640). Compiling it takes
  most of the first solve; the rest of the solver compiles in about 1 s at every N. Without it,
  see [MTK without a generated Jacobian](#mtk-without-a-generated-jacobian).
- **The code grows linearly with N, its compile time faster**, and not smoothly: 17 s at N = 160,
  run there for the first time, but 11 s at N = 320, which had been run before. Once compiled, both functions are fast (16 and 99 µs at N = 640).
- **The first run at an N is the slow one: Julia 1.14's code cache.** One MTK FBDF run at N = 640
  took 337 s for its first solve; three later runs took 39–41 s. Without a generated Jacobian, the
  first run at N = 2560 took 182 s and the next two 25 and 20 s, and at N = 2000, run there for
  the first time, 64 s and then 15 s. The first run compiles and stores the code in the cache, the
  later ones load it; with `JULIA_OBJCACHE=0` every run compiles (176–178 s at N = 2560).
- **Not a memory-layout problem.** Per step, MTK costs the same as CasADi from Julia with its own
  state layout (52.2 µs on Julia 1.14 against 52.4 µs on Julia 1.13.5 at N = 320 with FBDF and the
  block LU), so the generated code runs
  well; only compiling it is slow.

### MTK without a generated Jacobian

With `jac = false` (and still `sparse = true`, so MTK passes the sparsity pattern), MTK generates
only the right-hand side, and the solver has to compute the Jacobian itself. Julia 1.14, FBDF, KLU
with the LinearSolve workaround, one round each; the first two rows with Julia 1.14's code cache on,
the last two with it off:

| N = 640 / N = 1280 | build [s] | first solve [s] | µs per step | flight time [s] |
|---|---:|---:|---:|---:|
| generated Jacobian (`jac = true`) | 16.1 / – | 40.1 / > 1800 in total | 221 / – | 0.31 / timeout |
| ForwardDiff, sparse with colouring | 5.5 / 10.2 | 42.8 / 206 | 233 / 456 | 0.32 / 0.61 |
| finite differences (`mtk_fbdf_fd`) | 7.0 / 11.8 | 8.7 / 35.6 | 223 / 439 | 0.32 / 0.62 |
| finite differences, block LU (`mtk_fbdf_fd_block`) | 6.6 / 11.7 | 9.2 / 37.6 | 116 / 234 | 0.16 / 0.33 |

- **Compiling the generated code for dual numbers costs as much as the generated Jacobian.**
  ForwardDiff calls the right-hand side with dual numbers, so its 6 MB of generated code (at
  N = 640) is compiled a second time, for those. With finite differences it is only compiled for
  `Float64`: MTK compiles in 47 s in total at N = 1280 with the cache off, where it took more than
  30 minutes with the generated Jacobian. It still grows faster than N: 10 s at N = 320, 200 s at
  N = 2560, most of it in the first solve (176 s), so compiling the generated right-hand side
  alone becomes the cost. `mtk_fbdf_fd` was run for all N (see the compile table in
  [Julia 1.14](#julia-114) and [docs/julia-1.14/](docs/julia-1.14/table.md)).
- **The steady state hardly changes.** FBDF needs only 20–60 Jacobians per flight, so the way they
  are computed hardly matters: 439 µs per step at N = 1280 (0.615 s of flight time), against
  443 µs for CasADi from Julia with KLU and 774 µs for the PR's CasADi. The tips agree with the
  other variants to about 1e-6, the tolerance.
- **With the block LU, MTK is faster than the PR's CasADi at every N.** In place of KLU, it costs
  234 µs per step at N = 1280 (0.327 s of flight time, against 0.457 s for the PR's CasADi), and
  compiles in 49.3 s, about the same as with KLU (47.4 s). Only CasADi from Julia with FBDF and the
  block LU is faster (0.308 s). At N = 2560 the two are close (0.631 and 0.621 s, against 0.852 s).
- **The colouring works.** Each finite-difference Jacobian costs about 19 calls of the
  right-hand side (18 colours plus the base point), at N = 20 as at N = 80, counted with a
  wrapper around the right-hand side. The solver statistics claim 6N + 1 calls per Jacobian
  (181,769 in a flight at N = 1280): OrdinaryDiffEq counts them from `f.sparsity`, which MTK
  leaves at `nothing`, not from the pattern given to `AutoSparse`. So the statistics are wrong;
  the calls are not made. Rodas5P with finite differences was not run: it fails at the first step
  with a `PreparationMismatchError` in the time gradient.

### Code size

Lines of code (without blank and comment lines, counted with `tokei`; docstrings count as code)
of the five variants in the plot. The chain scripts also hold the timing and output of the
benchmark.

| | CasADi | Julia kernel, block LU | Julia kernel, FBDF, block LU | CasADi from Julia, FBDF, block LU | MTK, FBDF, no generated Jacobian, block LU |
|---|---:|---:|---:|---:|---:|
| chain script | 54 | 192 | 125 | 155 | 78 |
| block LU (`common/`) | – | 88 | 107 | 107 | 107 |
| **written for the chain** | **54** | **280** | **232** | **262** | **185** |
| the PR's package it runs through | 1,702 | – | – | – | – |
| code generated at run time | C for one link, fixed size | none | none | C for one link, fixed size | the right-hand side for every link, about 9 KB per mass |

- **The Julia kernel is self-contained.** Its 192 lines include its own Rodas5P and the planning
  of the sparse Jacobian; it only uses ForwardDiff, KLU and StaticArrays. The block LU and the
  change that reads the states without bounds checks are applied by `bin/bench.py` to a copy.
- **The PR's CasADi keeps the script shortest** by putting the work in its package: the parts the
  chain runs through are 1,114 lines of Python (`kernels.py`, `network.py`, `simulate.py`,
  `compiled.py`, `codegen.py`, `elimination.py`, `factorization.py`) and 588 lines of C
  (`driver.c`: its Rodas5P and block LU). Not counted are `components.py` and `vortex.py`, which
  `kernels.py` imports for the kite. Its compiled kernel library is 414 KB, the same at every N.
- **The Julia kernel with FBDF, CasADi from Julia and MTK take their integrators from OrdinaryDiffEq** and their linear solver
  from LinearSolve, with the block LU plugged in as a LinearSolve algorithm.
- **CasADi from Julia uses none of the PR's package.** It loads CasADi through CasADiNative.jl,
  without Python, and does in its 155 lines what the package does for `chain.py`: it writes the
  link kernel as a CasADi function, maps it over the links, generates and compiles the C code,
  and adds the link Jacobians into the sparse Jacobian through index arrays planned once.
- **MTK needs the least code written, but it is the only variant whose generated code grows with
  N:** 0.17 MB at N = 20, 2.9 MB at N = 320 and 6.0 MB at N = 640 for the right-hand side (see
  [Where MTK's compile time goes](#where-mtks-compile-time-goes)). That is why its compile cost
  grows to 212 s at N = 2560, while the other four compile a fixed amount of code.

### Caveats

- **Three rounds for the main results, one for the rest.** The five variants of the plot ran in
  three interleaved rounds (load average 0.1–1.6 on a 32-thread machine). Each time per step is
  already the minimum of 20 repeats within a run; between the rounds the flight times differ by
  at most 3.2 % from N = 20 on, and by under 1 % for most variant and N (8 % for CasADi at N = 5,
  a 5 ms flight). So differences of a few percent are real, and ties are ties: CasADi from Julia
  and MTK, both with FBDF and the block LU, have the same flight time at N = 320 (0.0628 s, rounds
  0.0628–0.0630 and 0.0626–0.0630 s). The other variants, and N = 2560, are from one round each,
  with no estimate of their noise; ratios close to 1 there are not significant.
- **Step counts differ.** At tolerance 1e-6 OrdinaryDiffEq and the PR's solver choose different
  steps, so the tips only agree to about 1e-4 (they agree to about 1e-8 at tolerance 1e-9). This is why
  flight time is reported next to the time per step.
- **Cold compile only.** Every run starts a new process, so every run pays the full compile cost,
  not counting Julia's startup and package loading (see the note under the compile table).
  CasADi caches its compiled kernels on disk, and a warm run builds in 5 ms; Julia 1.14 caches
  compiled code on disk too. The driver records both (the `cache` column), and the compile tables
  count the cold runs only: round 1 of the three-round sweep, and the earlier one-round sweeps, which
  had Julia's cache off, except in the 1.14 MTK runs with the generated Jacobian and KLU, which were
  made before the driver turned it off. A user of MTK could cache the compiled
  model too. That was not done here, so the MTK numbers are an upper bound for such a user.
- **MTK as configured here.** The MTK settings are the ones a user would write by default
  (`mtkcompile`, `jac = true, sparse = true`, KLU), not a tuned configuration. The MTK version
  (11.48.0, the latest release at the time) may differ from the one SymbolicAWEModels.jl uses.
- **A chain, not a kite.** The PR's headline numbers are for a V3 kite with a vortex-step model. This
  chain only tests the integration core (the right-hand side, the Jacobian and the sparse
  factorization). It says nothing about the wing model or about SymbolicAWEModels.jl's features.

## Running it

```bash
python3 -m venv .venv
.venv/bin/pip install -e vendor/symawe-casadi matplotlib
julia --project=mtk -e 'using Pkg; Pkg.instantiate()'
julia --project=vendor/symawe-casadi/scripts/kernel_mwe -e 'using Pkg; Pkg.instantiate()'
julia +1.13 --project=casadi_jl -e 'using Pkg; Pkg.instantiate()'   # CasADiNative.jl: Julia 1.10–1.13 only
julia --project=julia_kernel -e 'using Pkg; Pkg.instantiate()'

bin/bench --help               # options and settings
ROUNDS=1 bin/bench --fresh     # the five variants of the plot (output/results/results.csv), with live progress
ROUNDS=1 VARIANTS="julia_kernel mtk_rodas5p mtk_fbdf" bin/bench   # add the KLU ones with a generated Jacobian
ROUNDS=1 VARIANTS="casadi_jl_rodas5p casadi_jl_fbdf casadi_jl_rodas5p_block" bin/bench   # the other casadi_jl variants
ROUNDS=1 N="5 20 80 320" VARIANTS="mtk_rodas5p_block mtk_fbdf_block" bin/bench   # the MTK block-LU ones
ROUNDS=1 N="5 20 80 320 640 1280" VARIANTS="mtk_fbdf_fd" bin/bench   # MTK without a generated Jacobian, KLU
.venv/bin/python scripts/table.py   # output/results/table.md and output/results/plot.png
```

A C compiler is needed for CasADi. The sweep writes one row per run to `output/results/results.csv` as it
goes. Each MTK run is capped at 30 minutes (`MTK_TIMEOUT`), the others at an hour (`TIMEOUT`); a
variant that hits its cap is skipped at the larger N. The progress shows two lines per run, one when it starts and one with its
result, each with the run count and the elapsed time:

```
[1/2 0:00:00] round 1 N=5     casadi_jl_rodas5p running ...
[1/2 0:00:07] round 1 N=5     casadi_jl_rodas5p ok           6.4 us/step  build    1.54 s  first    2.58 s  load 0.2
```

The default sweep runs the five variants of the plot: `casadi`, `julia_kernel_block`,
`julia_kernel_fbdf_block`, `casadi_jl_fbdf_block` and `mtk_fbdf_fd_block`. The Julia variants run on
`julia +1.14+opt`, except the `casadi_jl_*` ones, which need Julia 1.13 and run on `julia +1.13`
(`JULIA_CHANNEL` and `CASADI_JL_CHANNEL` change them). Without
`--fresh`, the rows of later sweeps are appended to the existing `output/results/results.csv`. `scripts/table.py`
shows every variant that is in the CSV, so it then gives all fifteen side by side. The plot shows
five of them (set in `ALL_VARIANTS` in `scripts/table.py`); the others are in the tables only.

Each variant can also be run on its own, for example
`julia --project=mtk mtk/chain_mtk.jl 20 fbdf` (or `fbdf_fd`, `fbdf_block`) or
`julia +1.13 --project=casadi_jl casadi_jl/chain_julia_casadi.jl 20 fbdf` (or `fbdf_block`; set
`TOL=1e-9` for a tighter tolerance, and `LINSOLVE_REDUCTION=auto` for LinearSolve's default handling of stored zeros,
without the [workaround](#linearsolve-workaround)). The MTK variants run with the default `julia`;
set `JULIAUP_CHANNEL=1.13` to run them on Julia 1.13.

The multithreaded variants are not in the sweep; the
[measurements](#multithreading) were run by hand:

```bash
julia --project=julia_kernel_threaded -e 'using Pkg; Pkg.instantiate()'
THREADED_RHS=0 taskset -c 2 julia -t 1 --project=julia_kernel_threaded \
    julia_kernel_threaded/chain_julia_kernel_threaded.jl 1280 fbdf_block         # serial
THREADED_RHS=1 taskset -c 2,4,6,8 julia -t 4 --project=julia_kernel_threaded \
    julia_kernel_threaded/chain_julia_kernel_threaded.jl 1280 fbdf_block         # 4 threads, right-hand side
THREADED_RHS=1 taskset -c 2,4,6,8 julia -t 4 --project=julia_kernel_threaded \
    julia_kernel_threaded/chain_julia_kernel_threaded.jl 1280 fbdf_pblock        # and the block LU
```

## Layout

```
PLAN.md                          the plan this repo followed
mtk/chain_mtk.jl                 the MTK chain (Project.toml and Manifest.toml pin the versions)
casadi_jl/chain_julia_casadi.jl  the chain with CasADi's native Julia bindings (Julia 1.13)
julia_kernel/chain_julia_kernel.jl  the PR's Julia kernel with OrdinaryDiffEq's solvers
julia_kernel_threaded/chain_julia_kernel_threaded.jl  the same, with a multithreaded right-hand side and block LU
common/block_factors.jl          the block LU: the factorization and the solves
common/block_lu.jl               the block LU as a LinearSolve algorithm, used by the three scripts
common/parallel_block_lu.jl      the multithreaded (partitioned) block LU, for LinearSolve; needs Polyester
vendor/symawe-casadi/            files from the PR, unchanged (see vendor/README.md for the commit)
bin/bench, bin/bench.py          the sweep: interleaved runs, one subprocess each
scripts/table.py                 results.csv to table and plot (only the variants in the CSV)
docs/                            the plot, tables and results.csv of the sweeps reported above
output/                          sweep output (not in git): results/ and older runs in results.old-*/
```

Tested with Julia 1.13.5 (the Julia variants also on 1.14.0-beta2), CasADi 3.8.2, CasADiNative.jl
0.2.0 and Python 3.14.
