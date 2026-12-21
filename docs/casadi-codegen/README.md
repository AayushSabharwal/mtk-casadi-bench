# How symawe-casadi compiles its kernels

`vendor/symawe-casadi/src/symawe_casadi/codegen.py` turns the package's CasADi kernels into one
native shared library. It is vendored from PR #8 of
[1-Bart-1/symawe-casadi](https://github.com/1-Bart-1/symawe-casadi/pull/8) (author `1-Bort-1`),
and changed here to compile only the kernels a model uses (see `vendor/README.md`).

## What codegen.py does

1. **Emit C.** For each kernel, `kernel_source` builds two CasADi `Function`s: `values` (the
   outputs) and `jacobian` (the Jacobian's nonzeros, after `ca.cse`). `c_function` does not use
   `ca.CodeGenerator`. It walks each function's instruction list (`n_instructions`,
   `instruction_id`, `instruction_input`, `instruction_output`) and writes the C itself: every
   operation maps to a C expression through the `EXPRESSIONS` table, onto registers `w0, w1, …`.
   Constants are written as hex floats, so they are bit-exact. The body sits in a
   `#pragma omp simd` loop over `LANES` instances, stored lane by lane, so one call evaluates
   `LANES` elements at once.
2. **Register kernels.** `kernel_number(name)` appends a kernel to `IN_USE` the first time a
   model asks for it. Kernels keep their numbers when later ones are added, so models compiled
   earlier stay valid. Only the kernels in use are compiled. The package registers 26 kernels
   in `kernels.py` (22 `@kernel` decorators and 4 `atmosphere_<law>` kernels, one per wind
   profile law); upstream compiled all 26 for every model.
3. **Build.** `kernel_table` writes a `KERNELS[]` table of function pointers (values and
   Jacobian of each kernel). `build` compiles each kernel, the table and `driver.c` to its own
   object file in parallel (`ThreadPoolExecutor` over the cores the process may run on), with
   `-O3 -march=native -fopenmp-simd -DLANES=…` and `-ffast-math` for the kernels only. It links
   them into one `library.so`, writes that under a temporary name and renames it into place, so a
   concurrent build never sees a half-written file.
4. **Cache.** `library_of` keys the library by a SHA-256 hash of the package's source files, the
   source of kernels from outside the package, the kernel names, the CPU flags from
   `/proc/cpuinfo` and the CasADi version. The library is stored as
   `~/.cache/symawe_casadi/<16 hex digits>.so` (under `XDG_CACHE_HOME` if set), built only when
   missing, and loaded with `ctypes.CDLL`.

The `.c` and `.o` files live in a temporary directory and are deleted after linking; only the
`.so` stays. There is one `.so` per *set* of kernels, not one per kernel: a different set gives a
new library that compiles all its kernels again. Because of `-march=native` and the CPU flags in
the key, a cached library only runs on the machine that built it.

The Julia CasADi variants (`casadi_jl/chain_julia_casadi.jl`, `saddle/saddle_casadi.jl`) do not
use this cache. They put all functions into one C file with `ca.CodeGenerator`, compile it with
one `cc` call into a fresh `mktempdir()`, and so compile again on every run.

## How it differs from the usual CasADi workflow

The outline is standard CasADi: build expressions symbolically, take the Jacobian and common
subexpressions in CasADi, generate C, compile it to a shared library and load it at run time.
Usually the loading is done with `ca.external` or the `jit=True` option rather than `ctypes`.

What is not typical:

- **Its own C emitter.** CasADi's code generator writes its standard C API
  (`f(arg, res, iw, w, mem)` with `_work` and sparsity functions), as the Julia variants use.
  `codegen.py` reads the low-level instruction list instead; the API exists, but is rarely used
  this way.
- **SIMD batching over lanes.** CasADi generates one evaluation per call; for batches it offers
  `f.map(N, "serial" | "openmp" | "thread")`, which spreads calls over loops or threads, not over
  SIMD lanes.
- **Parallel compilation of many translation units and a content-hashed cache.** CasADi's JIT
  compiles one function per call and does not keep a cache across runs.
- **A kernel table and a C driver.** `driver.c`, not CasADi, evaluates the kernels, assembles the
  model and its sparse Jacobian, and integrates. CasADi serves only as the symbolic front end and
  automatic differentiation engine.

## Which problems it suits

The design is "symbolic once per element type, numeric in batches over many elements", like a
finite-element code whose element kernels come from automatic differentiation.

Good fit:

- **Many repeated elements of the same type**: tether or chain segments, springs of a mesh such
  as the saddle, bridle lines, panels of the vortex step method. Each kernel runs over `LANES`
  instances in one SIMD loop.
- **Few kernel types, large N**: build time depends on the number of kernel types, not on the
  size of the model. A chain of 10 or 1000 segments uses the same library, with no recompile when
  N changes; generating code for the whole model with `ca.CodeGenerator` grows with N.
- **Stiff implicit integration that needs the Jacobian every step**: small per-element Jacobians
  from automatic differentiation, assembled into a sparse or block structure that suits a block
  LU or KLU.
- **Many runs of the same structure**: parameter sweeps, design studies, benchmarks. After the
  first build the cache makes start-up fast.
- **A fixed machine**: `-march=native` and SIMD give the best speed on the build host.

Poor fit:

- **Mostly unique equations**: with few repeated instances there is nothing to batch, and the
  lanes are wasted.
- **Small or one-off models**: the build and cache machinery costs more than it saves; plain
  `ca.CodeGenerator` or `jit` is simpler.
- **Needing CasADi's own run-time features**: NLP solvers such as IPOPT, `map`, sparsity-aware
  generated code, Hessians or higher derivatives, `Function.save`. The emitter handles only the
  operations in `EXPRESSIONS`.
- **Portable or bit-reproducible results**: `-ffast-math` and `-march=native` make results depend
  on the machine and compiler, and a cached library cannot be moved to another machine.
- **Strongly coupled, dense systems**: assembling from per-element blocks gains little when
  everything couples to everything.
