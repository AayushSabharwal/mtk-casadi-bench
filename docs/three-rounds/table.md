# Results

3 round(s); medians over rounds, and their smallest and largest value in the min–max column next to each variant where there is more than one. Machine load average at the start of a run: 0.1–1.6. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 3.9 | 3.7 … 4 | 3.1 | 3 … 3.1 | 2.1 | 2.1 … 2.1 | 2.3 | 2.3 … 2.3 | 2.1 | 2.1 … 2.1 |
| 20 | 120 | 12.6 | 12.4 … 12.8 | 11.1 | 11 … 11.2 | 4.8 | 4.7 … 4.8 | 5.1 | 5.1 … 5.2 | 4.6 | 4.6 … 4.6 |
| 80 | 480 | 46.3 | 46.2 … 46.3 | 42.8 | 42.6 … 43.8 | 12.2 | 12.2 … 12.3 | 13.2 | 13.1 … 13.2 | 12.7 | 12.7 … 12.7 |
| 320 | 1,920 | 187.4 | 187.4 … 188.5 | 172.6 | 172.2 … 175.1 | 46.9 | 46.8 … 47 | 51.5 | 51.5 … 51.7 | 51.6 | 51.4 … 51.7 |
| 1280 | 7,680 | 775.8 | 769.5 … 781.6 | 716.1 | 705.2 … 725.6 | 200.8 | 200.5 … 200.8 | 225.4 | 225.4 … 226.4 | 231.7 | 231.2 … 233.5 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 … 1418 | 1418 | 1418 … 1418 | 984 | 984 … 984 | 984 | 984 … 984 | 980 | 980 … 980 |
| 20 | 120 | 888 | 888 … 888 | 888 | 888 … 888 | 960 | 960 … 960 | 960 | 960 … 960 | 980 | 980 … 980 |
| 80 | 480 | 887 | 887 … 887 | 887 | 887 … 887 | 1296 | 1296 … 1296 | 1296 | 1296 … 1296 | 1256 | 1256 … 1256 |
| 320 | 1,920 | 631 | 631 … 631 | 631 | 631 … 631 | 1219 | 1219 … 1219 | 1219 | 1219 … 1219 | 1218 | 1218 … 1218 |
| 1280 | 7,680 | 590 | 590 … 590 | 590 | 590 … 590 | 1345 | 1345 … 1345 | 1338 | 1338 … 1338 | 1400 | 1400 … 1400 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00553 | 0.00525 … 0.00567 | 0.0044 | 0.00425 … 0.0044 | 0.00207 | 0.00207 … 0.00207 | 0.00226 | 0.00226 … 0.00226 | 0.00206 | 0.00206 … 0.00206 |
| 20 | 120 | 0.0112 | 0.011 … 0.0114 | 0.00986 | 0.00977 … 0.00995 | 0.00461 | 0.00451 … 0.00461 | 0.0049 | 0.0049 … 0.00499 | 0.00451 | 0.00451 … 0.00451 |
| 80 | 480 | 0.0411 | 0.041 … 0.0411 | 0.038 | 0.0378 … 0.0389 | 0.0158 | 0.0158 … 0.0159 | 0.0171 | 0.017 … 0.0171 | 0.016 | 0.016 … 0.016 |
| 320 | 1,920 | 0.118 | 0.118 … 0.119 | 0.109 | 0.109 … 0.11 | 0.0572 | 0.057 … 0.0573 | 0.0628 | 0.0628 … 0.063 | 0.0628 | 0.0626 … 0.063 |
| 1280 | 7,680 | 0.458 | 0.454 … 0.461 | 0.422 | 0.416 … 0.428 | 0.27 | 0.27 … 0.27 | 0.302 | 0.302 … 0.303 | 0.324 | 0.324 … 0.327 |

### Compile cost [s] (build + first solve; with an empty kernel or code cache)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.64 | 7.62 … 7.67 | 1.98 | 1.97 … 1.98 | 2.89 | 2.88 … 2.9 | 4.42 | 4.41 … 4.56 | 4.86 | 4.77 … 4.95 |
| 20 | 120 | 7.65 |  | 1.97 |  | 2.9 |  | 4.43 | 4.43 … 4.48 | 5.04 |  |
| 80 | 480 | 7.67 |  | 2.01 |  | 2.91 |  | 4.47 | 4.46 … 4.5 | 5.88 |  |
| 320 | 1,920 | 7.73 |  | 2.08 |  | 2.92 |  | 4.52 | 4.49 … 4.52 | 10.1 |  |
| 1280 | 7,680 | 8.16 |  | 2.4 |  | 3.14 |  | 4.73 | 4.71 … 4.74 | 46.2 |  |

### – of which build [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.64 | 7.61 … 7.66 | 1.15 | 1.15 … 1.15 | 0.915 | 0.91 … 0.92 | 1.45 | 1.45 … 1.55 | 2.42 | 2.41 … 2.42 |
| 20 | 120 | 7.64 |  | 1.14 |  | 0.92 |  | 1.47 | 1.47 … 1.53 | 2.63 |  |
| 80 | 480 | 7.63 |  | 1.14 |  | 0.92 |  | 1.49 | 1.49 … 1.55 | 2.87 |  |
| 320 | 1,920 | 7.61 |  | 1.15 |  | 0.94 |  | 1.46 | 1.45 … 1.52 | 4.47 |  |
| 1280 | 7,680 | 7.7 |  | 1.15 |  | 0.95 |  | 1.46 | 1.46 … 1.53 | 11.8 |  |

### – of which first solve [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.006 … 0.006 | 0.83 | 0.828 … 0.832 | 1.98 | 1.97 … 1.98 | 2.97 | 2.96 … 3.01 | 2.44 | 2.36 … 2.53 |
| 20 | 120 | 0.012 |  | 0.834 |  | 1.98 |  | 2.96 | 2.95 … 2.96 | 2.41 |  |
| 80 | 480 | 0.041 |  | 0.864 |  | 1.99 |  | 2.97 | 2.95 … 2.98 | 3.01 |  |
| 320 | 1,920 | 0.119 |  | 0.938 |  | 1.98 |  | 3.04 | 3 … 3.06 | 5.62 |  |
| 1280 | 7,680 | 0.462 |  | 1.25 |  | 2.19 |  | 3.27 | 3.18 … 3.28 | 34.4 |  |
