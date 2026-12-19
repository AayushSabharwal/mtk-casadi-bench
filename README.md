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
| `mtk_rodas5p` | `mtk/chain_mtk.jl`: ModelingToolkit 11.48.0, `mtkcompile`, sparse analytic Jacobian, Rodas5P and KLU from OrdinaryDiffEq |
| `mtk_fbdf` | the same MTK model solved with FBDF (the solver SymbolicAWEModels.jl uses) and KLU |
| `casadi_jl_rodas5p`, `casadi_jl_fbdf` | `casadi_jl/chain_julia_casadi.jl`: the link kernel of `chain.py` in CasADi's native Julia bindings ([CasADiNative.jl](https://github.com/casadi/CasADiNative.jl) 0.2.0, CasADi 3.8.2, no Python), mapped over the links and compiled to C; Rodas5P or FBDF and KLU from OrdinaryDiffEq, as for MTK. Julia 1.13.5 (see [CasADi from Julia](#casadi-from-julia)) |

All runs use one core and one thread, and each run is a separate process.

## Results

One round, N = 5 to 1280 masses. The full tables are in [docs/results.md](docs/results.md).

![Time per step, flight time and compile cost against N](docs/plot.png)

The plot shows the Julia variants on Julia 1.14.0-beta2 (see [Julia 1.14](#julia-114)), except
the two CasADi-from-Julia variants, which run on Julia 1.13.5 only (see
[CasADi from Julia](#casadi-from-julia)). The tables below are all from Julia 1.13.5.

**Flight time** (steps × time per step, in seconds, for one 5 s flight):

| N | states | CasADi | Julia kernel | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 0.0112 | 0.0173 | 0.0237 | 0.0113 | 0.0237 | 0.0119 |
| 80 | 480 | 0.042 | 0.0673 | 0.0928 | 0.0446 | 0.0914 | 0.0462 |
| 320 | 1,920 | 0.117 | 0.190 | 0.270 | 0.172 | 0.252 | 0.170 |
| 1280 | 7,680 | 0.457 | 0.725 | timeout | timeout | 1.21 | 0.780 |

**Compile cost** (build + first solve, in seconds; CasADi with an empty kernel cache):

| N | CasADi | Julia kernel | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|
| 20 | 7.7 | 2.3 | 15.9 | 15.2 | 4.1 | 3.6 |
| 80 | 7.7 | 2.4 | 29.8 | 28.3 | 4.2 | 3.6 |
| 320 | 7.7 | 2.5 | 165 | 158 | 4.4 | 3.7 |
| 1280 | 8.2 | 3.1 | > 1800 (timeout) | > 1800 (timeout) | 5.4 | 4.4 |

### What it shows

- **Steady state:** CasADi has the lowest flight time from N = 80 upwards, and is level with MTK
  using FBDF at N = 20. It is about 1.6 times faster than the hand-written Julia kernel at every N,
  with the same step count. Against MTK with Rodas5P it is about 2.3 times faster at N = 320.
  Against MTK with FBDF it is only 1.06 times faster at N = 80 and 1.5 times faster at N = 320.
- **FBDF against Rodas5P on MTK:** FBDF is cheaper per step (142 against 429 µs at N = 320), but takes
  more steps from N = 80 upwards (1216 against 629 at N = 320). On total flight time it is still the
  faster of the two MTK solvers at every N, by a factor of 1.6 at N = 320.
- **Compile cost is the largest difference.** CasADi costs about 8 s whatever N is, and the Julia
  kernel 2–3 s. For MTK it grows with N: 15 s at N = 20, 165 s at N = 320, and at N = 1280 both
  solvers took more than the 30 minute cap. Nearly all of the growth is in the first solve (147 s of
  the 165 s at N = 320), not in `mtkcompile`.
  This was reported upstream: [ModelingToolkit.jl#5581](https://github.com/SciML/ModelingToolkit.jl/issues/5581).
- **Missing number:** there is no MTK steady-state cost at N = 1280, because those runs timed out.

### CasADi from Julia

`casadi_jl/chain_julia_casadi.jl` writes the same link kernel as `chain.py` with CasADi's native
Julia bindings, without Python. CasADi maps it over the links and generates C for the right-hand
side and the kernel Jacobians, and Julia integrates the result with the same OrdinaryDiffEq solvers
and KLU as the MTK variants. So it has CasADi's model building, but MTK's solver. One round on
Julia 1.13.5 (CasADiNative.jl does not support 1.14 yet), same settings; the full tables are in
[docs/julia-1.14/table.md](docs/julia-1.14/table.md).

| N | flight time [s], Rodas5P | FBDF | MTK, FBDF (1.14) | CasADi | compile [s], Rodas5P | FBDF | MTK, FBDF (1.14) | CasADi |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 0.0237 | 0.0119 | 0.0111 | 0.0112 | 4.1 | 3.6 | 2.8 | 7.7 |
| 80 | 0.0914 | 0.0462 | 0.0453 | 0.042 | 4.2 | 3.6 | 5.6 | 7.7 |
| 320 | 0.252 | 0.170 | 0.174 | 0.117 | 4.4 | 3.7 | 21.6 | 7.7 |
| 1280 | 1.21 | 0.780 | timeout | 0.457 | 5.4 | 4.4 | > 1800 | 8.2 |

- **Same steps as MTK:** with Rodas5P the step counts and tips are the same as MTK's at every N
  where MTK finished (for example 629 steps at N = 320). With FBDF they are the same at N = 80 and
  320 and differ by about 1 % at N = 5 and 20 (974 against 960 steps at N = 20).
- **Steady state is about level with MTK** (140 against 143 µs per step with FBDF at N = 320, 401
  against 432 with Rodas5P), because most of each step is spent in the solver and KLU, not in the
  model. It stays slower than the PR's CasADi variant, which has its own Rodas5P and block LU:
  0.78 against 0.46 s of flight time at N = 1280 with FBDF.
- **Why it is slower than the PR's CasADi:** both evaluate the same CasADi C kernels, so the
  difference is the integrator and the linear algebra around them. With Rodas5P at N = 1280 they take
  about the same number of steps (564 against 590), but a step costs 2142 against 774 µs. The PR's
  `factorization.py` plans the LU once on the pattern, as small dense blocks in one array, and
  `driver.c` factors `I/(γh) - J` by dense block products alone, with no pivoting or search. KLU is
  a general sparse LU that works entry by entry. In the PR, Rodas5P, the Jacobian assembly and the
  solves all run in C, without allocating per step. Here Julia adds the kernel Jacobians into a
  `SparseMatrixCSC`, and OrdinaryDiffEq's general Rodas5P does more work per stage. FBDF is cheaper
  per step (584 µs) but takes 1335 steps. This split is read from the code, not profiled.
- **Compile cost stays flat:** 4–5 s from N = 20 to N = 1280, of which about 1.5 s is the build
  (CasADi plus the C compiler) and the rest the first solve. MTK on Julia 1.14 is cheaper only at
  N = 20 (2.8 against 3.6 s with FBDF). At N = 1280, where MTK took more than
  30 minutes, it gives the first numbers for the OrdinaryDiffEq solvers.
- **The kernel has to be mapped.** Writing the whole chain as one flat expression instead gives C
  code that grows with N: 2.9 MB and 32 s of compiling at N = 320.

### Julia 1.14

The Julia variants were run again on Julia 1.14.0-beta2 (the `1.14+opt` juliaup channel), one round,
same settings, with the manifests still pinned to the 1.13.5 resolution. CasADi was not re-run: its
rows in the 1.14 tables and plot are copied from the 1.13.5 sweep.
Tables and plot: [docs/julia-1.14/](docs/julia-1.14/table.md).

Compile cost (build + first solve, in seconds):

| N | Julia kernel 1.13 | 1.14 | MTK Rodas5P 1.13 | 1.14 | MTK FBDF 1.13 | 1.14 |
|---:|---:|---:|---:|---:|---:|---:|
| 20 | 2.3 | 0.7 | 15.9 | 3.6 | 15.2 | 2.8 |
| 80 | 2.4 | 0.8 | 29.8 | 10.7 | 28.3 | 5.6 |
| 320 | 2.5 | 0.9 | 165 | 90 | 158 | 21.6 |
| 1280 | 3.1 | 1.5 | > 1800 | > 1800 | > 1800 | > 1800 |

- **MTK compile cost drops a lot, but still grows steeply with N.** At N = 320 FBDF is 7 times
  cheaper (158 s to 21.6 s) and Rodas5P 1.8 times (165 s to 90 s). Rodas5P is still much slower than
  FBDF. At N = 1280 both MTK solvers still hit the 30 minute cap.
- **The Julia kernel's compile cost is about 2–3 times lower** (under 1.5 s at every N).
- **Steady state is unchanged** (for example 143 µs per step for FBDF and 432 µs for Rodas5P at
  N = 320, against 142 and 429 µs), and the step counts are the same.
- One round only; the load average during the 1.14 sweep was 1.1–2.4 against 0.1–1.7 before.

### Caveats

- **One round only.** There is no estimate of the noise. The load average during the sweep was
  0.1–1.7 on a 32-thread machine. Ratios close to 1 (such as FBDF against CasADi at N = 20 and 80)
  are not significant.
- **Step counts differ.** At tolerance 1e-6 OrdinaryDiffEq and the PR's solver choose different
  steps, so the tips only agree to about 1e-4 (they agree to about 1e-8 at tolerance 1e-9). This is why
  flight time is reported next to the time per step.
- **Cold compile only.** Every run starts a new process, so every run pays the full compile cost.
  CasADi caches its compiled kernels on disk, and a warm run builds in 5 ms. The driver records both
  (the `cache` column), but this sweep has the cold case only. A user of MTK could cache the compiled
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

bin/bench --help               # options and settings
ROUNDS=1 bin/bench --fresh     # the sweep (results/results.csv), with live progress
ROUNDS=1 VARIANTS="casadi_jl_rodas5p casadi_jl_fbdf" bin/bench   # add the casadi_jl variants
.venv/bin/python scripts/table.py   # results/table.md and results/plot.png
```

A C compiler is needed for CasADi. The sweep writes one row per run to `results/results.csv` as it
goes, and takes a long time at the largest N because of the 30 minute cap on each MTK run
(`MTK_TIMEOUT`). The progress shows two lines per run, one when it starts and one with its
result, each with the run count and the elapsed time:

```
[1/2 0:00:00] round 1 N=5     casadi_jl_rodas5p running ...
[1/2 0:00:07] round 1 N=5     casadi_jl_rodas5p ok           6.4 us/step  build    1.54 s  first    2.58 s  load 0.2
```

The `casadi_jl_*` variants are not in the default sweep, because they need Julia 1.13. Without
`--fresh`, their rows are appended to the existing `results/results.csv`. `scripts/table.py`
shows every variant that is in the CSV, so it then gives all six side by side.

Each variant can also be run on its own, for example
`julia --project=mtk mtk/chain_mtk.jl 20 fbdf` or
`julia +1.13 --project=casadi_jl casadi_jl/chain_julia_casadi.jl 20 fbdf` (set `TOL=1e-9` for a
tighter tolerance).

## Layout

```
PLAN.md                          the plan this repo followed
mtk/chain_mtk.jl                 the MTK chain (Project.toml and Manifest.toml pin the versions)
casadi_jl/chain_julia_casadi.jl  the chain with CasADi's native Julia bindings (Julia 1.13)
vendor/symawe-casadi/            files from the PR, unchanged (see vendor/README.md for the commit)
bin/bench, bin/bench.py          the sweep: interleaved runs, one subprocess each
scripts/table.py                 results.csv to table and plot (only the variants in the CSV)
docs/                            the plot and tables of the sweep reported above
```

Tested with Julia 1.13.5 (the Julia variants also on 1.14.0-beta2), CasADi 3.8.2, CasADiNative.jl
0.2.0 and Python 3.14.
