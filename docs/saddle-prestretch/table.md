# Results

1 round(s); medians over rounds, and their smallest and largest value in the min–max column next to each variant where there is more than one. Machine load average at the start of a run: 0.8–1.4. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that hit a cap: on its build and first solve (COMPILE_TIMEOUT) or in total, so it has no steady-state numbers.

## Saddle form

g is the grid size of the saddle form (saddle/): g × g corner nodes and (g - 1)² centres, the boundary corners fixed; 6 states per free node. KLU for all, on the whole matrix or on its Schur complement (saddle/schur_klu.jl).

### Time per step [µs] (saddle)

| g | states | kernel, FBDF | kernel, FBDF, Schur complement | CasADi from Julia, FBDF | CasADi from Julia, FBDF, Schur complement | MTK, FBDF, finite-difference Jacobian | kernel, Rodas5P | kernel, Rodas5P, Schur complement | CasADi from Julia, Rodas5P | CasADi from Julia, Rodas5P, Schur complement | MTK, Rodas5P, finite-difference Jacobian |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 4 | 78 | 4.3 | 3.9 | 5.1 | 4.5 | 5.1 | 20.3 | 17.7 | 20.1 | 17 | 26.2 |
| 10 | 870 | 67.7 | 54.5 | 73.4 | 61.6 | 81.5 | 385 | 281.3 | 382.1 | 281.6 | 506.6 |
| 20 | 4,110 | 635.4 | 514.3 | 655.1 | 592.9 | timeout | 3668 | 2703 | 3687 | 2845 | timeout |
| 40 | 17,790 | 9041 | 6641 | 9391 | 7762 | – | 4.352e+04 | 2.607e+04 | 4.389e+04 | 3.033e+04 | – |

### Steps in the 5 s flight (saddle)

| g | states | kernel, FBDF | kernel, FBDF, Schur complement | CasADi from Julia, FBDF | CasADi from Julia, FBDF, Schur complement | MTK, FBDF, finite-difference Jacobian | kernel, Rodas5P | kernel, Rodas5P, Schur complement | CasADi from Julia, Rodas5P | CasADi from Julia, Rodas5P, Schur complement | MTK, Rodas5P, finite-difference Jacobian |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 4 | 78 | 106 | 106 | 106 | 106 | 106 | 33 | 33 | 33 | 33 | 33 |
| 10 | 870 | 123 | 123 | 123 | 123 | 123 | 44 | 44 | 44 | 44 | 44 |
| 20 | 4,110 | 131 | 131 | 131 | 131 | timeout | 49 | 49 | 49 | 49 | timeout |
| 40 | 17,790 | 128 | 128 | 128 | 128 | – | 56 | 56 | 56 | 56 | – |

### Flight time [s] (saddle)

| g | states | kernel, FBDF | kernel, FBDF, Schur complement | CasADi from Julia, FBDF | CasADi from Julia, FBDF, Schur complement | MTK, FBDF, finite-difference Jacobian | kernel, Rodas5P | kernel, Rodas5P, Schur complement | CasADi from Julia, Rodas5P | CasADi from Julia, Rodas5P, Schur complement | MTK, Rodas5P, finite-difference Jacobian |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 4 | 78 | 0.000456 | 0.000413 | 0.000541 | 0.000477 | 0.000541 | 0.00067 | 0.000584 | 0.000663 | 0.000561 | 0.000865 |
| 10 | 870 | 0.00833 | 0.0067 | 0.00903 | 0.00758 | 0.01 | 0.0169 | 0.0124 | 0.0168 | 0.0124 | 0.0223 |
| 20 | 4,110 | 0.0832 | 0.0674 | 0.0858 | 0.0777 | timeout | 0.18 | 0.132 | 0.181 | 0.139 | timeout |
| 40 | 17,790 | 1.16 | 0.85 | 1.2 | 0.993 | – | 2.44 | 1.46 | 2.46 | 1.7 | – |

### Compile cost [s] (saddle; build + first solve, with an empty code cache)

| g | states | kernel, FBDF | kernel, FBDF, Schur complement | CasADi from Julia, FBDF | CasADi from Julia, FBDF, Schur complement | MTK, FBDF, finite-difference Jacobian | kernel, Rodas5P | kernel, Rodas5P, Schur complement | CasADi from Julia, Rodas5P | CasADi from Julia, Rodas5P, Schur complement | MTK, Rodas5P, finite-difference Jacobian |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 4 | 78 | 2.87 | 3.22 | 4.36 | 4.91 | 5.2 | 3.14 | 3.47 | 4.82 | 5.42 | 5.43 |
| 10 | 870 | 2.87 | 3.16 | 4.35 | 4.94 | 8.76 | 3.17 | 3.48 | 4.85 | 5.46 | 9.16 |
| 20 | 4,110 | 2.94 | 3.26 | 4.43 | 5.06 | >30 (timeout) | 3.33 | 3.69 | 5.07 | 5.63 | >30 (timeout) |
| 40 | 17,790 | 4.18 | 4.22 | 5.66 | 6.29 | – | 5.89 | 5.14 | 7.5 | 7.54 | – |
