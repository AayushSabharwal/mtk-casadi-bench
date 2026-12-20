# Results

3 round(s); medians over rounds, and their smallest and largest value in the min–max column next to each variant where there is more than one. Machine load average at the start of a run: 0.2–1.6. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | min–max | Julia kernel (ForwardDiff + KLU) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, Rodas5P | min–max | CasADi from Julia, FBDF | min–max | CasADi from Julia, Rodas5P, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 12.6 | 12.5 … 12.6 | 19.2 | 19 … 19.6 | 11 | 10.9 … 11.3 | 8.9 | 8.8 … 8.9 | 4.8 | 4.8 … 4.8 | 20.1 | 20 … 20.2 | 9.5 | 9.5 … 9.5 | 10.4 | 10.3 … 10.4 | 5.1 | 5.1 … 5.1 | 8.8 | 8.8 … 8.9 | 4.6 | 4.6 … 4.7 |
| 80 | 480 | 46.1 | 45.6 … 46.3 | 74.2 | 73.8 … 75.1 | 43.1 | 42.2 … 44.5 | 24.1 | 24.1 … 24.3 | 12.3 | 12.3 … 12.3 | 78 | 77.7 … 79.5 | 26.5 | 26.3 … 26.6 | 39.2 | 39.1 … 39.3 | 13.3 | 13.2 … 13.3 | 25.4 | 25.4 … 25.5 | 12.7 | 12.7 … 12.8 |
| 320 | 1,920 | 187 | 185.7 … 188 | 296 | 294.5 … 299.5 | 173.1 | 168.9 … 174 | 96.6 | 96.3 … 96.9 | 47.5 | 47.4 … 47.7 | 314.7 | 312.3 … 318.5 | 101.4 | 101.3 … 102.3 | 155.1 | 154.6 … 155.3 | 51.7 | 51.7 … 51.9 | 104.7 | 104.5 … 104.8 | 51.9 | 51.3 … 51.9 |
| 1280 | 7,680 | 767.4 | 766 … 777 | 1217 | 1211 … 1227 | 709 | 708.9 … 710.3 | 408 | 403.1 … 409.5 | 202.3 | 201 … 203.2 | 1332 | 1311 … 1336 | 445 | 440.9 … 445.2 | 646.6 | 645.6 … 650.4 | 228.9 | 227.2 … 229.6 | 445.1 | 441.6 … 447.9 | 241.7 | 241.1 … 243.8 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | min–max | Julia kernel (ForwardDiff + KLU) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, Rodas5P | min–max | CasADi from Julia, FBDF | min–max | CasADi from Julia, Rodas5P, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 888 | 888 … 888 | 888 | 888 … 888 | 888 | 888 … 888 | 960 | 960 … 960 | 960 | 960 … 960 | 1035 | 1035 … 1035 | 973 | 973 … 973 | 1035 | 1035 … 1035 | 960 | 960 … 960 | 972 | 972 … 972 | 980 | 980 … 980 |
| 80 | 480 | 887 | 887 … 887 | 887 | 887 … 887 | 887 | 887 … 887 | 1283 | 1283 … 1283 | 1296 | 1296 … 1296 | 999 | 999 … 999 | 1283 | 1283 … 1283 | 999 | 999 … 999 | 1296 | 1296 … 1296 | 1284 | 1284 … 1284 | 1255 | 1255 … 1255 |
| 320 | 1,920 | 631 | 631 … 631 | 631 | 631 … 631 | 631 | 631 … 631 | 1216 | 1216 … 1216 | 1219 | 1219 … 1219 | 629 | 629 … 629 | 1216 | 1216 … 1216 | 629 | 629 … 629 | 1219 | 1219 … 1219 | 1236 | 1236 … 1236 | 1218 | 1218 … 1218 |
| 1280 | 7,680 | 590 | 590 … 590 | 590 | 590 … 590 | 590 | 590 … 590 | 1359 | 1359 … 1359 | 1345 | 1345 … 1345 | 564 | 564 … 564 | 1335 | 1335 … 1335 | 564 | 564 … 564 | 1338 | 1338 … 1338 | 1333 | 1333 … 1333 | 1320 | 1320 … 1320 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | min–max | Julia kernel (ForwardDiff + KLU) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, Rodas5P | min–max | CasADi from Julia, FBDF | min–max | CasADi from Julia, Rodas5P, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 0.0112 | 0.0111 … 0.0112 | 0.017 | 0.0169 … 0.0174 | 0.00977 | 0.00968 … 0.01 | 0.00854 | 0.00845 … 0.00854 | 0.00461 | 0.00461 … 0.00461 | 0.0208 | 0.0207 … 0.0209 | 0.00924 | 0.00924 … 0.00924 | 0.0108 | 0.0107 … 0.0108 | 0.0049 | 0.0049 … 0.0049 | 0.00855 | 0.00855 … 0.00865 | 0.00451 | 0.00451 … 0.00461 |
| 80 | 480 | 0.0409 | 0.0404 … 0.0411 | 0.0658 | 0.0655 … 0.0666 | 0.0382 | 0.0374 … 0.0395 | 0.0309 | 0.0309 … 0.0312 | 0.0159 | 0.0159 … 0.0159 | 0.0779 | 0.0776 … 0.0794 | 0.034 | 0.0337 … 0.0341 | 0.0392 | 0.0391 … 0.0393 | 0.0172 | 0.0171 … 0.0172 | 0.0326 | 0.0326 … 0.0327 | 0.0159 | 0.0159 … 0.0161 |
| 320 | 1,920 | 0.118 | 0.117 … 0.119 | 0.187 | 0.186 … 0.189 | 0.109 | 0.107 … 0.11 | 0.117 | 0.117 … 0.118 | 0.0579 | 0.0578 … 0.0581 | 0.198 | 0.196 … 0.2 | 0.123 | 0.123 … 0.124 | 0.0976 | 0.0972 … 0.0977 | 0.063 | 0.063 … 0.0633 | 0.129 | 0.129 … 0.13 | 0.0632 | 0.0625 … 0.0632 |
| 1280 | 7,680 | 0.453 | 0.452 … 0.458 | 0.718 | 0.714 … 0.724 | 0.418 | 0.418 … 0.419 | 0.554 | 0.548 … 0.557 | 0.272 | 0.27 … 0.273 | 0.752 | 0.74 … 0.753 | 0.594 | 0.589 … 0.594 | 0.365 | 0.364 … 0.367 | 0.306 | 0.304 … 0.307 | 0.593 | 0.589 … 0.597 | 0.319 | 0.318 … 0.322 |

### Compile cost [s] (build + first solve; with an empty kernel or code cache)

| N | states | CasADi (C kernels) | min–max | Julia kernel (ForwardDiff + KLU) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, Rodas5P | min–max | CasADi from Julia, FBDF | min–max | CasADi from Julia, Rodas5P, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 7.73 | 7.67 … 7.8 | 1.7 | 1.7 … 1.71 | 1.98 | 1.97 … 1.99 | 2.5 | 2.5 … 2.5 | 2.89 | 2.89 … 2.89 | 4.12 | 4.09 … 4.26 | 3.58 | 3.56 … 3.59 | 5.04 | 4.99 … 5.04 | 4.46 | 4.45 … 4.47 | 4.59 | 4.59 … 4.6 | 5.06 | 5.05 … 5.06 |
| 80 | 480 | 7.86 |  | 1.75 |  | 2.01 |  | 2.55 |  | 2.89 |  | 4.27 | 4.16 … 4.27 | 3.62 | 3.62 … 3.62 | 5.06 | 5.05 … 5.1 | 4.5 | 4.49 … 4.51 | 5.38 |  | 5.83 |  |
| 320 | 1,920 | 7.74 |  | 1.88 |  | 2.07 |  | 2.6 |  | 2.97 |  | 4.26 | 4.25 … 4.28 | 3.67 | 3.66 … 3.68 | 5.11 | 5.06 … 5.13 | 4.56 | 4.54 … 4.61 | 9.05 |  | 9.38 |  |
| 1280 | 7,680 | 8.19 |  | 2.42 |  | 2.4 |  | 3.06 |  | 3.18 |  | 4.85 | 4.82 … 4.85 | 4.13 | 4.13 … 4.19 | 5.39 | 5.33 … 5.39 | 4.71 | 4.71 … 4.76 | 47.4 |  | 48.2 |  |

### – of which build [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel (ForwardDiff + KLU) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, Rodas5P | min–max | CasADi from Julia, FBDF | min–max | CasADi from Julia, Rodas5P, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 7.72 | 7.66 … 7.79 | 1.16 | 1.16 … 1.16 | 1.13 | 1.13 … 1.14 | 0.95 | 0.95 … 0.95 | 0.95 | 0.95 … 0.95 | 1.53 | 1.48 … 1.55 | 1.47 | 1.47 … 1.54 | 1.47 | 1.47 … 1.54 | 1.48 | 1.47 … 1.48 | 2.59 | 2.59 … 2.6 | 2.6 | 2.6 … 2.61 |
| 80 | 480 | 7.82 |  | 1.16 |  | 1.13 |  | 0.96 |  | 0.95 |  | 1.5 | 1.49 … 1.53 | 1.5 | 1.5 … 1.56 | 1.51 | 1.5 … 1.57 | 1.49 | 1.49 … 1.55 | 2.98 |  | 2.99 |  |
| 320 | 1,920 | 7.62 |  | 1.15 |  | 1.13 |  | 0.94 |  | 0.95 |  | 1.47 | 1.46 … 1.52 | 1.52 | 1.46 … 1.53 | 1.53 | 1.46 … 1.53 | 1.53 | 1.48 … 1.55 | 4.47 |  | 4.45 |  |
| 1280 | 7,680 | 7.73 |  | 1.18 |  | 1.15 |  | 0.98 |  | 0.98 |  | 1.47 | 1.47 … 1.53 | 1.53 | 1.47 … 1.53 | 1.5 | 1.47 … 1.53 | 1.53 | 1.47 … 1.53 | 11.8 |  | 11.9 |  |

### – of which first solve [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel (ForwardDiff + KLU) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, Rodas5P | min–max | CasADi from Julia, FBDF | min–max | CasADi from Julia, Rodas5P, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 0.011 | 0.011 … 0.011 | 0.543 | 0.543 … 0.543 | 0.85 | 0.845 … 0.855 | 1.55 | 1.55 … 1.55 | 1.94 | 1.94 … 1.94 | 2.64 | 2.56 … 2.71 | 2.09 | 2.05 … 2.11 | 3.52 | 3.5 … 3.57 | 2.98 | 2.98 … 2.99 | 2 | 2 … 2 | 2.45 | 2.45 … 2.45 |
| 80 | 480 | 0.041 |  | 0.588 |  | 0.882 |  | 1.59 |  | 1.94 |  | 2.74 | 2.67 … 2.77 | 2.12 | 2.06 … 2.12 | 3.55 | 3.53 … 3.55 | 3 | 2.96 … 3.01 | 2.4 |  | 2.84 |  |
| 320 | 1,920 | 0.119 |  | 0.731 |  | 0.941 |  | 1.66 |  | 2.02 |  | 2.8 | 2.73 … 2.81 | 2.15 | 2.15 … 2.2 | 3.6 | 3.58 … 3.6 | 3.06 | 3.01 … 3.08 | 4.58 |  | 4.93 |  |
| 1280 | 7,680 | 0.454 |  | 1.25 |  | 1.25 |  | 2.08 |  | 2.2 |  | 3.38 | 3.29 … 3.38 | 2.6 | 2.6 … 2.72 | 3.86 | 3.86 … 3.89 | 3.18 | 3.18 … 3.29 | 35.7 |  | 36.2 |  |

### Build + first solve with a warm cache [s] (from round 3 on: the cache holds the code for the same N)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20 | 120 | 0.017 | 0.709 | 0.787 | 0.97 | 1.09 | 4.26 (no cache) | 3.58 (no cache) | 5.04 (no cache) | 4.46 (no cache) | 1.93 | 2.08 |
| 80 | 480 | 0.05 | 0.753 | 0.79 | 0.96 | 1.1 | 4.27 (no cache) | 3.62 (no cache) | 5.06 (no cache) | 4.51 (no cache) | 2.41 | 2.57 |
| 320 | 1,920 | 0.141 | 0.889 | 0.876 | 1.04 | 1.19 | 4.28 (no cache) | 3.66 (no cache) | 5.13 (no cache) | 4.56 (no cache) | 4.72 | 4.79 |
| 1280 | 7,680 | 0.547 | 1.43 | 1.21 | 1.53 | 1.39 | 4.85 (no cache) | 4.19 (no cache) | 5.39 (no cache) | 4.76 (no cache) | 17.7 | 17.7 |
