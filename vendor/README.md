Vendored from https://github.com/1-Bart-1/symawe-casadi PR #8, commit 0dd8d1e1cac75ce9162a8501d0d264c007365c1d (src/, pyproject.toml, scripts/kernel_mwe/).

Changed since: `src/symawe_casadi/codegen.py` and `compiled.py` compile only the kernels a model or wing uses (`kernel_number` adds them to the library as they are asked for), not every registered kernel, and the compiles use only the cores the process may run on. The chain's cold build drops from 7.7 s to 0.9 s on one core, with the same steps and tip.
