# Saddle form with the pre-stretch: saddle_from_yaml.jl against SymbolicAWEModels.jl

The YAML mode of [saddle/saddle_from_yaml.jl](../../saddle/saddle_from_yaml.jl) (CasADi from
Julia) and SymbolicAWEModels.jl's `examples/saddle_form.jl` fly the same model, with
`prestretch: true`: the saddle form of `saddle_gridsize<g>.yaml`, the rest length of each spring
0.98 times its length at the start. Both use the spring law of SymbolicAWEModels.jl before PR #556
(unit stiffness and damping divided by the current length), with the drag and mass of the springs
and `world_frame_damping` per unit mass. Both use the settings of `settings.yaml`: FBDF, tolerance
0.01, `sample_freq` 20 Hz, a stop at every sample, 100 steps (5 s).

## Setup

- SymbolicAWEModels.jl at `origin/main` 3ff3f243 (v0.20.0), in its own project, timed with
  [saddle/sam_saddle_bench.jl](../../saddle/sam_saddle_bench.jl): no GLMakie, no replay. The
  build and the flight are called through `invokelatest`, so their type inference is timed with
  them. One process for g = 3, 4 and 5 in turn, so the cost of compiling SymbolicAWEModels.jl's
  pipeline in a new process falls on g = 3.
- `saddle_from_yaml.jl`: one process per grid size, `casadi_jl` project, FBDF, KLU.
- Julia 1.13.5, one run of each, not pinned to a core, 2026-12-22. The build times of
  SymbolicAWEModels.jl were measured again the same day, after a fix of the script: it had
  inferred most of the first build before starting the clock (74.8 instead of 117.0 s at g = 3
  without the model cache, 35.0 instead of 75.1 s with it).
- SymbolicAWEModels.jl has a PrecompileTools workload, which its `LocalPreferences.toml.default`
  switches off (`precompile_workload = false`). It was off for all runs, except where a table says
  "workload on". Those runs, and a repeat of the runs without it, are from later the same day, on
  02e173bd, whose `src/` is that of 3ff3f243.
- Both read copies of the mesh files with `prestretch: false` changed to `true`; the meshes and
  `settings.yaml` of [saddle/data/](../../saddle/data/) and of SymbolicAWEModels.jl's
  `data/saddle_form/` are the same apart from that line.

## Results

Both take 100 steps with 0 rejected for every g. At g = 4 node 5 ends at
[1.728879, 1.728879, 2.325285] m in both (`saddle_from_yaml.jl`: [1.728879116, 1.728879116,
2.325284634]). With the spring law of PR #556 (divided by the rest length, branch
`fix-555-spring-rest-length` at abecd600) SymbolicAWEModels.jl gives [1.72884, 1.72884, 2.32534] m,
5e-5 m away, with the same 100 steps and the same flight time (1.42 ms).

**Flight of 5 s:**

| g | states | SymbolicAWEModels.jl (best of 5) | saddle_from_yaml.jl | ratio |
|---:|---:|---:|---:|---:|
| 3 | 30 | 0.60 ms | 0.22 ms | 2.7 |
| 4 | 78 | 1.43 ms | 0.41 ms | 3.5 |
| 5 | 150 | 3.05 ms | 0.71 ms | 4.3 |

The time of `saddle_from_yaml.jl` is 100 steps times its time per step, the best of REPEATS
flights.

**Build and first flight** [s]. The build of SymbolicAWEModels.jl is everything from
`Settings("system.yaml")` to `init!`; that of `saddle_from_yaml.jl` the mesh, the CasADi
functions and the problem:

| | SymbolicAWEModels.jl, no model cache | SymbolicAWEModels.jl, model cache present | saddle_from_yaml.jl |
|---|---:|---:|---:|
| `using` | 8.7 | 8.9 | |
| g = 3 | 117.0 + 2.5 | 75.1 + 2.2 | 3.1 + 2.7 |
| g = 4 | 13.7 + 1.2 | 9.8 + 1.2 | 3.1 + 2.6 |
| g = 5 | 18.4 + 1.2 | 13.1 + 1.2 | 3.1 + 2.7 |
| wall time of the process | 168 (g = 3, 4, 5) | 115 (g = 3, 4, 5) | 13.3 to 13.5 (each g) |

- In SymbolicAWEModels.jl, 87 to 100 % of each first build and first flight is compile time.
- A later build in the same process takes SymbolicAWEModels.jl 0.06, 0.09 and 0.22 s (g = 3, 4,
  5), with the model loaded from its cache.
- With the model cache present but the precompile workload off, SymbolicAWEModels.jl still needs
  75 s at g = 3 in a new process: most of its cost is compiling its pipeline once per process, and
  each further mesh size adds 10 to 13 s. The workload removes most of the first part, see the next
  section. Where this time goes is in
  [SymbolicAWEModels.jl#562](https://github.com/OpenSourceAWE/SymbolicAWEModels.jl/issues/562).
- The build of `saddle_from_yaml.jl` includes CasADi's C code generation and compile, and does not
  grow from g = 3 to 5.
- The flight of SymbolicAWEModels.jl grows faster with g than that of the CasADi kernel with KLU,
  so the ratio grows from 2.7 to 4.3.
- Not counted: precompiling SymbolicAWEModels.jl after a change of its source (23 s here, 3 min 39 s
  with the workload on).

## With the precompile workload

The same runs of SymbolicAWEModels.jl on Julia 1.13.5 with `precompile_workload = true` in its
`LocalPreferences.toml`. The workload builds, initialises and steps small kite models, not the
saddle form.

**Build and first flight** [s]:

| | no model cache, workload off | no model cache, workload on | model cache, workload off | model cache, workload on (two runs) |
|---|---:|---:|---:|---:|
| `using` | 8.8 | 10.0 | 8.7 | 9.9, 9.9 |
| g = 3 | 113.3 + 2.5 | 18.5 + 1.2 | 73.3 + 2.5 | 13.8 + 1.1, 13.6 + 1.5 |
| g = 4 | 13.7 + 1.1 | 14.1 + 1.1 | 9.7 + 1.2 | 9.8 + 1.1, 9.9 + 1.1 |
| g = 5 | 18.2 + 1.2 | 18.0 + 1.1 | 13.0 + 1.2 | 12.7 + 1.1, 12.6 + 1.2 |
| wall time of the process | 163 | 68 | 112 | 52, 53 |

- The first build in a process falls from 73 to 14 s with the model cache, and from 113 to 18 s
  without it.
- The later mesh sizes gain nothing: each new model still costs 10 to 14 s with the model cache,
  nearly all of it compile time. The next section shows where it goes.
- The price is the precompilation, 3 min 39 s after a change of the source, and a package image of
  369 instead of 9 MB.
- The flights take the same time, with the same steps and final positions.

### Where the time of a further model goes

The g = 4 build and first flight after g = 3 in the same process, with the workload on and the
model cache present. The inference times are from `@snoop_inference` (SnoopCompileCore 3.1.3), the
full compile times (inference and code generation) from a separate run with
`--trace-compile-timing`. "Generated function" means that a `RuntimeGeneratedFunction` appears in
the signature.

| signature depends on | inference, build | full compile, build | full compile, first flight |
|---|---:|---:|---:|
| model size only | 4.35 s | 6.6 s | 0.03 s |
| generated function (with or without size) | 0.82 s | 3.8 s | 1.1 s |
| neither | 0.22 s | 0.07 s | 0.25 s |
| total | 5.4 s | 10.5 s | 1.4 s |

- Most of the time goes to the model size, not to the solver. Only one type parameter of
  `SymbolicAWEModel` changes from g = 3 to g = 4: `SysState{13, 1, 0, 0, 0, 0, 0, 16, 0, Float64}`
  becomes `SysState{25, 1, 0, 0, 0, 0, 0, 36, 0, Float64}`. `init!` is compiled again for it, which
  alone takes 5.7 s.
- About 1.8 s of the 5.4 s of inference is code of the `KernelBackend`, although the model runs on
  the `MonolithBackend`.
- Making the solver independent of the generated function (`SciMLBase.AutoSpecialize`) could save at
  most about 4.9 s, probably less: part of that code also depends on the model size. Tested on Julia
  1.14, it saves almost nothing, see [AutoSpecialize](#autospecialize) below.
- A first fix is tested on Julia 1.14, see
  [the size out of the type](#the-size-out-of-the-type) below.

## SymbolicAWEModels.jl on Julia 1.14

The same runs of SymbolicAWEModels.jl (`origin/main` 3ff3f243) on Julia 1.14.0-rc1 (juliaup
channel `1.14+opt`), with and without its on-disk cache of compiled code (`JULIA_OBJCACHE_PATH`;
"code cache" below), on the same day and machine. `saddle_from_yaml.jl` stays on Julia 1.13.5:
CasADiNative.jl does not support 1.14 yet. One process per column, for g = 3, 4 and 5 in turn. The
precompile workload was off in all columns; for 1.14 with the workload on see the next section.

Julia 1.14 keeps a code cache in `~/.julia/cache` by default; only `JULIA_OBJCACHE=0` switches it
off. The runs of the columns "no cache" and "model cache" did not record whether it was off, so they
may have used a partly filled one: their first flights at g = 5 take 0.1 to 0.2 s, against 0.7 s with
the cache switched off (next section).

**Build and first flight** [s]:

| | 1.13.5, no model cache | 1.13.5, model cache | 1.14, no cache | 1.14, model cache | 1.14, code cache | 1.14, both caches |
|---|---:|---:|---:|---:|---:|---:|
| `using` | 8.7 | 8.9 | 4.3 | 4.4 | 2.6 | 2.6 |
| g = 3 | 117.0 + 2.5 | 75.1 + 2.2 | 74.1 + 1.2 | 49.6 + 1.3 | 33.0 + 0.3 | 24.6 + 0.3 |
| g = 4 | 13.7 + 1.2 | 9.8 + 1.2 | 8.9 + 0.7 | 7.3 + 0.8 | 3.7 + 0.1 | 2.8 + 0.1 |
| g = 5 | 18.4 + 1.2 | 13.1 + 1.2 | 11.2 + 0.2 | 8.8 + 0.1 | 6.1 + 0.1 | 3.5 + 0.1 |
| wall time of the process | 168 | 115 | 103 | 75 | 48 | 36 |

- Without its code cache, Julia 1.14 is 1.5 to 1.6 times faster than 1.13.5 here (103 against 168 s
  without the model cache, 75 against 115 s with it), and loads the package in half the time.
- The code cache halves the process again: 36 s with both caches, 48 s with the code cache alone.
  A further mesh size then costs 3 to 6 s instead of 10 to 18 s (1.13.5). The code cache held 17
  to 29 MB.
- With both caches, the first model still takes 24.6 s, nearly all of it compile time. That is
  still twice the 13 s per process of `saddle_from_yaml.jl` on 1.13.5, which includes its C
  compile.
- The flights are the same as on 1.13.5: 0.56 to 0.59 ms (g = 3), 1.33 to 1.44 ms (g = 4) and
  2.95 ms (g = 5), with the same steps and final positions.

### The size out of the type

The branch
[`sysstate-out-of-type-params`](https://github.com/OpenSourceAWE/SymbolicAWEModels.jl/tree/sysstate-out-of-type-params)
of SymbolicAWEModels.jl (c838037d) removes the type of the `SysState`, and with it the model size,
from the type parameters of `SymbolicAWEModel`. The loops over the columns of the `SysState` take it
as an argument of its own instead. It is compared with its parent 02e173bd, whose `src/` is that of
`origin/main` 3ff3f243 ("`main`" in the table). Julia 1.14.0-rc1 (`1.14+opt`), precompile workload on,
code cache off (`JULIA_OBJCACHE=0`) except for "both caches". The columns "model cache" are the mean of
two runs, the others one run.

**Build and first flight** [s]:

| | no caches, `main` | no caches, branch | model cache, `main` | model cache, branch | both caches, `main` | both caches, branch |
|---|---:|---:|---:|---:|---:|---:|
| `using` | 4.7 | 4.7 | 4.7 | 4.6 | 3.0 | 3.0 |
| g = 3 | 11.9 + 1.0 | 11.8 + 1.0 | 9.4 + 0.8 | 9.2 + 0.8 | 4.9 + 0.2 | 4.9 + 0.2 |
| g = 4 | 8.9 + 0.8 | 3.8 + 0.7 | 6.5 + 0.7 | 2.9 + 0.8 | 2.5 + 0.1 | 0.9 + 0.3 |
| g = 5 | 13.9 + 0.7 | 8.5 + 0.7 | 10.3 + 0.7 | 6.3 + 0.7 | 3.8 + 0.1 | 1.9 + 0.1 |
| wall time of the process | 43.9 | 33.3 | 35.1 | 27.1 | 16.5 | 12.8 |

- A further model builds in 2.9 instead of 6.5 s (g = 4) and 6.3 instead of 10.3 s (g = 5) with the
  model cache, and in 0.9 and 1.9 s with both caches.
- The first model of a process gains nothing. Why the workload does not cover more of it is not known.
- The flights are 4 to 5 % slower: 0.62 instead of 0.59 ms (g = 3), 1.40 instead of 1.34 ms (g = 4)
  and 3.09 instead of 2.94 ms (g = 5), means of the two runs with the model cache, with the same steps
  and final positions.
- Of 157 checks in 7 test files, 5 fail, all in
  `test_getter_allocations.jl`, which passes on `main`: the state copy allocates 368 B per call
  (`MonolithBackend`) or 1168 B (`KernelBackend`) instead of 0, and `sync_params!` 32 B instead of 0
  (`KernelBackend`). The rest of the test suite was not run. A later commit fixes these, see
  [the state copy without allocations](#the-state-copy-without-allocations) below.
- With the workload on, precompiling the package takes about 2 min on 1.14, on both.

### AutoSpecialize

The same branch with `ODEProblem{true, SciMLBase.AutoSpecialize}` instead of `FullSpecialize` in
`build_prob!`, so that the solver is compiled once for all models. Julia 1.14.0-rc1 (`1.14+opt`),
precompile workload on, code cache off (`JULIA_OBJCACHE=0`) except for "both caches". The two versions
ran alternately; all columns are the mean of two runs.

**Build and first flight** [s]:

| | model cache, `FullSpecialize` | model cache, `AutoSpecialize` | both caches, `FullSpecialize` | both caches, `AutoSpecialize` |
|---|---:|---:|---:|---:|
| `using` | 4.6 | 4.7 | 3.4 | 3.2 |
| g = 3 | 9.5 + 0.8 | 9.8 + 0.4 | 5.2 + 0.2 | 5.1 + 0.1 |
| g = 4 | 3.1 + 0.7 | 3.2 + 0.0 | 0.9 + 0.3 | 1.4 + 0.0 |
| g = 5 | 5.7 + 0.7 | 6.6 + 0.0 | 2.0 + 0.1 | 3.0 + 0.0 |
| wall time of the process | 27.1 | 26.2 | 13.5 | 14.2 |

- `AutoSpecialize` does what it should: g = 3 and g = 4 have the same integrator type, without a
  generated function in it, also with ModelingToolkit's parameter object and `FBDF`. The first
  flight of a further model takes a few milliseconds instead of 0.7 s.
- The builds get longer by about as much, so little is gained: a process takes 26.2 instead of 27.1
  s with the model cache, and 14.2 instead of 13.5 s with both caches.
- The flights are 1 to 8 % slower, with the same steps and final positions.
- In 8 test files, 276 of 281 checks pass; the 5 that fail are those of `test_getter_allocations.jl`
  that also fail without `AutoSpecialize`.
- About 3 s of compile are left for g = 4. Of these, 1.1 s are `update_run_state!`, which calls the
  generated getter of the state. About 1 s is missing in the output of `--trace-compile-timing`; it
  is probably the generated right-hand side, compiled inside the function wrapper, but that is not
  confirmed. This code is new for each model, so the workload cannot cover it.
- The change is not kept: the branch still uses `FullSpecialize`.

### KernelBackend

All runs above use the default `MonolithBackend`, which generates one function for the whole model. The
`KernelBackend` of SymbolicAWEModels.jl generates one kernel per component type. Both on the branch
`sysstate-out-of-type-params` (c838037d), Julia 1.14.0-rc1 (`1.14+opt`), precompile workload on, code
cache off (`JULIA_OBJCACHE=0`) except for "both caches". The two backends ran alternately; "no caches"
is one run, the other columns are the mean of two.

**Build and first flight** [s]:

| | no caches, Monolith | no caches, Kernel | model cache, Monolith | model cache, Kernel | both caches, Monolith | both caches, Kernel |
|---|---:|---:|---:|---:|---:|---:|
| `using` | 4.7 | 4.7 | 5.2 | 4.8 | 3.1 | 3.0 |
| g = 3 | 12.2 + 0.81 | 10.9 + 0.03 | 10.5 + 0.83 | 8.7 + 0.62 | 4.9 + 0.24 | 4.6 + 0.12 |
| g = 4 | 3.9 + 0.68 | 1.9 + 0.01 | 3.4 + 0.73 | 1.2 + 0.35 | 1.1 + 0.14 | 0.2 + 0.04 |
| g = 5 | 8.1 + 0.70 | 2.2 + 0.01 | 5.8 + 0.70 | 1.2 + 0.29 | 2.2 + 0.14 | 0.3 + 0.04 |
| wall time of the process | 33.6 | 21.6 | 28.9 | 18.6 | 13.3 | 9.7 |

- A further model is much cheaper with the `KernelBackend`: about 1.5 s for build and first flight
  instead of 4 to 6.5 s with the model cache, and about 0.3 s instead of 1.2 to 2.3 s with both
  caches. It hardly grows from g = 4 to 5, since the kernels are compiled per component type and not
  per model.
- The first model of a process gains less: its build still takes 8.7 s with the model cache and 4.6
  s with both caches.

**Flight of 5 s**, the mean over four processes of the best of five flights:

| g | states | Monolith | Kernel | Kernel / Monolith |
|---:|---:|---:|---:|---:|
| 3 | 30 | 0.63 ms | 0.81 ms | 1.28 |
| 4 | 78 | 1.40 ms | 1.51 ms | 1.08 |
| 5 | 150 | 3.01 ms | 2.52 ms | 0.84 |

- Both backends take the same 100 steps to the same final positions. The flights compare the
  defaults of the backends, not the generated code alone: the `KernelBackend` uses an analytical,
  sparse Jacobian with KLU, the `MonolithBackend` a dense one by finite differences.
- At this commit, 3 of the 5 failing checks of `test_getter_allocations.jl` are for the
  `KernelBackend`; a later commit fixes them, see the next section.

**With and without the change of the branch.** The `KernelBackend` on 02e173bd, whose `src/` is that of
`origin/main` 3ff3f243 ("`main`" in the table), and on the branch, run alternately with the same setup.
"No caches" is one run, the other columns are the mean of two. Build and first flight [s]:

| | no caches, `main` | no caches, branch | model cache, `main` | model cache, branch | both caches, `main` | both caches, branch |
|---|---:|---:|---:|---:|---:|---:|
| `using` | 4.6 | 4.6 | 4.7 | 4.7 | 3.1 | 3.2 |
| g = 3 | 10.5 + 0.03 | 10.4 + 0.03 | 8.5 + 0.54 | 8.3 + 0.52 | 4.9 + 0.10 | 4.7 + 0.15 |
| g = 4 | 6.0 + 0.03 | 1.8 + 0.01 | 5.0 + 0.30 | 1.1 + 0.29 | 2.2 + 0.06 | 0.3 + 0.04 |
| g = 5 | 5.8 + 0.03 | 2.0 + 0.01 | 5.1 + 0.33 | 1.1 + 0.30 | 2.2 + 0.05 | 0.4 + 0.05 |
| wall time of the process | 29.0 | 20.7 | 25.9 | 17.7 | 13.9 | 10.0 |

- The `KernelBackend` needs the change to be fast: with the model cache, build and first flight of a
  further model take 5.4 s without it and 1.4 s with it, and 2.3 and about 0.4 s with both caches.
- The first model of a process does not gain from the change: about 9 s with the model cache either way.
- The flights are 3 to 5 % slower with the change: 0.83 instead of 0.78 ms (g = 3), 1.50 instead of
  1.46 ms (g = 4) and 2.51 instead of 2.44 ms (g = 5), the mean over four processes of the best of
  five, with the same steps and final positions.

### The state copy without allocations

The next change on the branch `sysstate-out-of-type-params` (601b69e8) removes the allocations. The
type of the `SysState` is not known from the type of the model any more, so passing it on is a dynamic
dispatch, and that copies each immutable argument to the heap. `InplaceGetter`, `KernelStateGetter` and
`ReaderGroup` are now mutable structs with `const` fields, which are on the heap already, and the getter
of the `MonolithBackend` dispatches once per call instead of once per quantity. All 10 checks of
`test_getter_allocations.jl` pass. The rest of the test suite was not run on this commit.

02e173bd ("`main`"), c838037d ("first commit") and 601b69e8 ("without allocations"), run alternately.
Julia 1.14.0-rc1 (`1.14+opt`), precompile workload on, model cache present, code cache off
(`JULIA_OBJCACHE=0`), CPU in performance mode; the mean of three runs.

**Build and first flight** [s]:

| | Monolith, `main` | Monolith, first commit | Monolith, without allocations | Kernel, `main` | Kernel, first commit | Kernel, without allocations |
|---|---:|---:|---:|---:|---:|---:|
| g = 3 | 9.2 + 0.8 | 9.5 + 0.8 | 9.4 + 0.8 | 8.6 + 0.6 | 8.4 + 0.5 | 8.0 + 0.5 |
| g = 4 | 6.7 + 0.7 | 2.9 + 0.7 | 3.0 + 0.7 | 4.8 + 0.3 | 1.1 + 0.3 | 0.7 + 0.3 |
| g = 5 | 9.9 + 0.7 | 6.2 + 0.7 | 6.6 + 0.7 | 5.0 + 0.3 | 1.1 + 0.3 | 0.8 + 0.3 |
| wall time of the process | 34.4 | 27.1 | 27.6 | 25.8 | 17.9 | 16.6 |

**Flight of 5 s** [ms], the mean over three processes of the best of five flights:

| g | Monolith, `main` | Monolith, first commit | Monolith, without allocations | Kernel, `main` | Kernel, first commit | Kernel, without allocations |
|---:|---:|---:|---:|---:|---:|---:|
| 3 | 0.62 | 0.62 | 0.60 | 0.77 | 0.82 | 0.78 |
| 4 | 1.37 | 1.39 | 1.43 | 1.48 | 1.51 | 1.46 |
| 5 | 2.95 | 2.99 | 3.03 | 2.46 | 2.53 | 2.51 |

- `KernelBackend`: a further model now takes about 1.0 s for build and first flight, instead of 1.4 s
  with the first commit and 5.2 s on `main`.
- `MonolithBackend`: the builds of g = 4 and 5 take 0.2 to 0.3 s longer than with the first commit, and
  the flights do not get faster.
- Compared with `main`, the flights at g = 5 are 2 to 3 % slower with both backends, in every run. At
  g = 3 and 4 the differences are about as large as the scatter between the runs. The steps and final
  positions are the same.
- A model file serialized with the first commit does not load any more. There is a warning, the model is
  rebuilt and its file overwritten.

**After a clean-up of the branch.** The next commit (00779c33) passes the `SysState` to every reader of
the run's values, instead of keeping a second method for it. It is compared with `main` (9aa80613, with
the same `src/` as 02e173bd), run alternately with the same setup; the mean of three runs. Build and
first flight [s]:

| | Monolith, `main` | Monolith, branch | Kernel, `main` | Kernel, branch |
|---|---:|---:|---:|---:|
| g = 3 | 9.1 + 0.8 | 9.2 + 0.8 | 8.3 + 0.6 | 7.8 + 0.5 |
| g = 4 | 6.6 + 0.7 | 3.1 + 0.7 | 4.9 + 0.3 | 0.7 + 0.3 |
| g = 5 | 9.8 + 0.7 | 5.3 + 0.7 | 4.9 + 0.3 | 0.8 + 0.3 |
| wall time of the process | 34.1 | 26.2 | 25.2 | 16.4 |

**Flight of 5 s** [ms], the mean over three processes of the best of five flights:

| g | Monolith, `main` | Monolith, branch | Kernel, `main` | Kernel, branch |
|---:|---:|---:|---:|---:|
| 3 | 0.59 | 0.59 | 0.76 | 0.76 |
| 4 | 1.37 | 1.36 | 1.46 | 1.44 |
| 5 | 2.97 | 2.99 | 2.46 | 2.44 |

- The flights are no longer slower than on `main`: they differ by less than 2 %, within the scatter
  between the runs. The steps and final positions are the same.
- The gain of the builds stays, for g = 4 and 5 with both backends.
- All 269 checks in 8 test files pass, those of `test_getter_allocations.jl` included. The whole test
  suite was not run.

**The alternative: `SysState` without sizes.** A version of KiteUtils whose `SysState` has plain
`Vector` columns, so that its type is the same for all models, was tested with 02e173bd and two small
edits in SymbolicAWEModels.jl. It gives about the same gain: a process takes 27.0 s with the
`MonolithBackend` and 17.3 s with the `KernelBackend`, against 26.3 and 17.5 s with the first commit in
the same session (mean of two runs). It would be a breaking change of KiteUtils. It is not pursued, and
the tests of SymbolicAWEModels.jl were not completed with it.

## Reproduce

```bash
S=$(mktemp -d)
SAM=../SymbolicAWEModels.jl   # a checkout at origin/main, before PR #556
mkdir -p $S/sam $S/yaml
cp $SAM/data/saddle_form/{system,settings}.yaml $S/sam/
for g in 3 4 5; do
    sed 's/^  prestretch: false/  prestretch: true/' $SAM/data/saddle_form/saddle_gridsize$g.yaml > $S/sam/saddle_gridsize$g.yaml
    sed 's/^  prestretch: false/  prestretch: true/' saddle/data/saddle_gridsize$g.yaml > $S/yaml/saddle_gridsize$g.yaml
done
julia +1.13 --project=$SAM saddle/sam_saddle_bench.jl $S/sam 3 4 5   # no model cache
julia +1.13 --project=$SAM saddle/sam_saddle_bench.jl $S/sam 3 4 5   # model cache present
# Julia 1.14 (SymbolicAWEModels.jl instantiated for it), each with a fresh copy of $S/sam for no
# model cache, and an empty or filled directory as code cache:
JULIA_OBJCACHE_PATH=$(mktemp -d) julia +1.14+opt --project=$SAM saddle/sam_saddle_bench.jl $S/sam 3 4 5
JULIA_OBJCACHE=0 julia +1.14+opt --project=$SAM saddle/sam_saddle_bench.jl $S/sam 3 4 5   # no code cache
# KernelBackend: call SymbolicAWEModels.default_backend!(KernelBackend()) before `main` in the script
for g in 3 4 5; do
    julia +1.13 --project=casadi_jl saddle/saddle_from_yaml.jl $S/yaml/saddle_gridsize$g.yaml fbdf
done
```
