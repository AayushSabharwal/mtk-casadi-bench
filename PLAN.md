# Plan: MTK vs CasADi MWE

## What the PR gives us
PR 8 (`symawe-casadi`) reports a V3 kite step of 8.6-12.6 ms (Python, compiled C kernels) against
26.8-36.2 ms for SymbolicAWEModels.jl (MTK). Build time is 0.2 s against 23 s, and 1.7-5.6 s against
280-13,000 s at 22,000 states. It already ships a small MWE in `scripts/kernel_mwe/`: a chain of
point masses with the same system, solver (Rodas5P) and tolerance (1e-6) on both sides.
- `chain.py`: CasADi, compiled to C, with its own sparse block LU.
- `chain.jl`: hand-written kernel with ForwardDiff, KLU and its own Rodas5P. **It does not use MTK.**

So the MWE compares CasADi/C with a hand-written Julia kernel. It does not yet compare against MTK,
which is what the README title says. That is the gap this repo fills.

## Goal
One chain model in three implementations, with the same physics, initial state, solver and tolerance:

| id | implementation |
|---|---|
| `casadi` | `chain.py` from the PR, unchanged |
| `julia_kernel` | `chain.jl` from the PR, unchanged (the Julia best case) |
| `mtk_rodas5p` | new: ModelingToolkit, `mtkcompile`d, sparse Jacobian, Rodas5P from OrdinaryDiffEq |
| `mtk_fbdf` | the same compiled MTK model, solved with FBDF |

## Metrics (measured separately, never summed)
1. **Build time:** symbolic model to a callable. For MTK this means the first `ODEProblem`, including
   `mtkcompile` and codegen. For CasADi it means building the network and compiling the C.
2. **First-call latency:** the first `fly`, which includes JIT or compile.
3. **Steady-state step cost:** the minimum of 20 repeats divided by the step count, in us per step.
   This is the PR's own definition.
4. **Per-call costs:** the RHS and the Jacobian, each in us per call.
5. **Correctness:** the tip position at t = 5 s agrees across all three to about 1e-6, and the step
   count is reported next to it.

## Sweep
- Number of masses N = 5, 20, 80, 320, 1280. The chain is sparse (banded) and the PR's claim is about
  scaling, so a single size would hide where the cost sits.
- The step counts will differ if the solvers differ. Rodas5P with the same tableau and tolerance
  should give about the same count, so a mismatch is itself a result.

## Fairness rules
- One thread on both sides, same machine, interleaved rounds (A, B, C, A, B, C), and `uptime` load
  recorded. The PR admits load of 23-225 on 20 cores, so only within-round ratios count.
- MTK is configured the way a user would: `mtkcompile`, `jac=true, sparse=true`, then
  `Rodas5P(linsolve = KLUFactorization())`. Document the settings in the output. Report a second row
  without the sparse Jacobian if it matters.
- Exclude package load time. Report it once, on its own.
- Pin versions in `Project.toml`/`Manifest.toml`, and print `versioninfo()` and `pip freeze`.

## Files
```
README.md            goal, how to run, results table
PLAN.md              this file
mtk/Project.toml
mtk/chain_mtk.jl     new: the MTK chain, same output format as chain.jl
vendor/              chain.py and chain.jl copied from the PR (pin the commit hash in a comment)
bin/run_julia        repo script (skill: create-repo-script)
bin/bench.py         run all four variants for each N, interleaved, write output/results/results.csv
scripts/table.py     CSV to markdown table + plot
test/runtests.jl     tip position agrees within tolerance for N = 5 (a short run)
```

## Steps
1. Copy `chain.py`, `chain.jl` and the `symawe_casadi` package version they need, and pin the PR commit.
2. Get both running as they are and reproduce the PR's us-per-step for N = 20.
3. Write `chain_mtk.jl`: use `@variables`/`@parameters` and a link function mapped over N, then
   `mtkcompile`, `ODEProblem` with sparse Jacobian, and the same initial state and 5 s duration.
4. Check that the tip positions agree. Fix any physics mismatch first, such as the anchor, the
   sign of damping and the gravity vector. Do not benchmark until they match.
   Done (`mtk/chain_mtk.jl`). The tip agrees only at tight tolerance: at 1e-9, N = 5 gives
   (3.591907477, -2.601779719) for `chain.jl` and (3.59190748, -2.601779716) for MTK Rodas5P. At the
   benchmark tolerance of 1e-6 the solvers' error norms differ, so tips differ by about 1e-4 and the
   step counts differ too (N = 20: 888 reference, 1035 MTK Rodas5P, 959 MTK FBDF). So compare
   per-step cost together with total time per flight, not per-step cost alone.
5. Write the benchmark driver, which times build, first call and steady state.
6. Run the sweep, produce the table and plot, and write the README summary.

## Open questions
- ~~MTK version~~: decided, the latest released ModelingToolkit (11.48.0 in the General registry on
  2026-12-19). `mtk/Project.toml` gets `ModelingToolkit = "11.48"`, and the Manifest records the exact
  version. This may differ from the version SymbolicAWEModels.jl pins, so the README should say so.
- ~~Solvers on MTK~~: decided, run both Rodas5P (same as the PR's MWE) and FBDF (what
  SymbolicAWEModels.jl uses). Report them as separate rows `mtk_rodas5p` and `mtk_fbdf`, with step
  counts, since FBDF takes many more steps than Rodas5P (29,034 against 5,033 in the PR's V3 flight).
- ~~Sweep cap~~: decided. N stops at 1280 (7,680 states), well short of the PR's 22,000 states. Each MTK
  build gets a 30 min wall-clock limit. If a build hits it, record `>1800 s` as a lower bound, skip that
  variant for all larger N, and carry on with `casadi` and `julia_kernel`. A cap at N = 1280 can be
  raised later if the MTK builds finish quickly.

## Not in scope
The VSM, the full V3 kite, and any claim about SymbolicAWEModels.jl features.
