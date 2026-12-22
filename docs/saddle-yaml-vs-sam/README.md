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
  [saddle/sam_saddle_bench.jl](../../saddle/sam_saddle_bench.jl): no GLMakie, no replay. One
  process for g = 3, 4 and 5 in turn, so the cost of compiling SymbolicAWEModels.jl's pipeline
  in a new process falls on g = 3.
- `saddle_from_yaml.jl`: one process per grid size, `casadi_jl` project, FBDF, KLU.
- Julia 1.13.5, one run of each, not pinned to a core, 2026-12-22.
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

**Build and first flight** [s]:

| | SymbolicAWEModels.jl, no model cache | SymbolicAWEModels.jl, model cache present | saddle_from_yaml.jl |
|---|---:|---:|---:|
| `using` | 8.8 | 8.8 | |
| g = 3 | 74.8 + 1.9 | 35.0 + 2.1 | 3.1 + 2.7 |
| g = 4 | 13.6 + 1.2 | 9.7 + 1.1 | 3.1 + 2.6 |
| g = 5 | 18.2 + 1.2 | 13.2 + 1.2 | 3.1 + 2.7 |
| wall time of the process | 163 (g = 3, 4, 5) | 112 (g = 3, 4, 5) | 13.3 to 13.5 (each g) |

- A later build in the same process takes SymbolicAWEModels.jl 0.06, 0.10 and 0.24 s (g = 3, 4,
  5), with the model loaded from its cache.
- With the model cache present, SymbolicAWEModels.jl still needs 35 s at g = 3 in a new process:
  most of its cost is compiling its pipeline once per process, and each model adds a few seconds.
- The build of `saddle_from_yaml.jl` includes CasADi's C code generation and compile, and does not
  grow from g = 3 to 5.
- The flight of SymbolicAWEModels.jl grows faster with g than that of the CasADi kernel with KLU,
  so the ratio grows from 2.7 to 4.3.
- Not counted: precompiling SymbolicAWEModels.jl after a change of its source (23 s here).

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
for g in 3 4 5; do
    julia +1.13 --project=casadi_jl saddle/saddle_from_yaml.jl $S/yaml/saddle_gridsize$g.yaml fbdf
done
```
