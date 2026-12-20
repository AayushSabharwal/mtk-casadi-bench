# Results

3 round(s); medians over rounds, and their smallest and largest value in the min–max column next to each variant where there is more than one. Machine load average at the start of a run: 0.1–1.9. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 3.8 | 3.7 … 3.8 | 3.1 | 3 … 3.1 | 2.1 | 2.1 … 2.1 | 2.3 | 2.3 … 2.3 | 2.1 | 2.1 … 2.1 |
| 20 | 120 | 12.4 | 12.3 … 12.5 | 10.9 | 10.9 … 11.4 | 4.7 | 4.7 … 4.8 | 5.1 | 5.1 … 5.1 | 4.7 | 4.6 … 4.7 |
| 80 | 480 | 46.6 | 46.4 … 46.9 | 42.7 | 42 … 49.9 | 12.2 | 12.2 … 12.4 | 13.2 | 13.2 … 13.3 | 12.7 | 12.6 … 12.7 |
| 320 | 1,920 | 185 | 183.6 … 188.8 | 171 | 170.6 … 176.8 | 47 | 47 … 47.1 | 51.5 | 50.8 … 51.8 | 51.5 | 51.4 … 51.5 |
| 1280 | 7,680 | 772.8 | 772.1 … 774.6 | 709.6 | 703.3 … 732.2 | 201.3 | 200.3 … 201.5 | 226.3 | 226.2 … 227.2 | 242.3 | 238.6 … 242.6 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 … 1418 | 1418 | 1418 … 1418 | 984 | 984 … 984 | 984 | 984 … 984 | 980 | 980 … 980 |
| 20 | 120 | 888 | 888 … 888 | 888 | 888 … 888 | 960 | 960 … 960 | 960 | 960 … 960 | 980 | 980 … 980 |
| 80 | 480 | 887 | 887 … 887 | 887 | 887 … 887 | 1296 | 1296 … 1296 | 1296 | 1296 … 1296 | 1255 | 1255 … 1255 |
| 320 | 1,920 | 631 | 631 … 631 | 631 | 631 … 631 | 1219 | 1219 … 1219 | 1219 | 1219 … 1219 | 1218 | 1218 … 1218 |
| 1280 | 7,680 | 590 | 590 … 590 | 590 | 590 … 590 | 1345 | 1345 … 1345 | 1338 | 1338 … 1338 | 1320 | 1320 … 1320 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00539 | 0.00525 … 0.00539 | 0.0044 | 0.00425 … 0.0044 | 0.00207 | 0.00207 … 0.00207 | 0.00226 | 0.00226 … 0.00226 | 0.00206 | 0.00206 … 0.00206 |
| 20 | 120 | 0.011 | 0.0109 … 0.0111 | 0.00968 | 0.00968 … 0.0101 | 0.00451 | 0.00451 … 0.00461 | 0.0049 | 0.0049 … 0.0049 | 0.00461 | 0.00451 … 0.00461 |
| 80 | 480 | 0.0413 | 0.0412 … 0.0416 | 0.0379 | 0.0373 … 0.0443 | 0.0158 | 0.0158 … 0.0161 | 0.0171 | 0.0171 … 0.0172 | 0.0159 | 0.0158 … 0.0159 |
| 320 | 1,920 | 0.117 | 0.116 … 0.119 | 0.108 | 0.108 … 0.112 | 0.0573 | 0.0573 … 0.0574 | 0.0628 | 0.0619 … 0.0631 | 0.0627 | 0.0626 … 0.0627 |
| 1280 | 7,680 | 0.456 | 0.456 … 0.457 | 0.419 | 0.415 … 0.432 | 0.271 | 0.269 … 0.271 | 0.303 | 0.303 … 0.304 | 0.32 | 0.315 … 0.32 |

### Compile cost [s] (build + first solve; with an empty kernel or code cache)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.69 | 7.68 … 7.71 | 1.97 | 1.97 … 1.98 | 2.87 | 2.86 … 2.88 | 4.46 | 4.43 … 4.48 | 4.91 | 4.88 … 4.94 |
| 20 | 120 | 7.7 |  | 1.98 |  | 2.87 |  | 4.43 | 4.42 … 4.48 | 5.01 |  |
| 80 | 480 | 7.78 |  | 2.01 |  | 2.89 |  | 4.48 | 4.47 … 4.5 | 5.8 |  |
| 320 | 1,920 | 7.74 |  | 2.07 |  | 2.96 |  | 4.51 | 4.5 … 4.53 | 9.41 |  |
| 1280 | 7,680 | 8.15 |  | 2.42 |  | 3.17 |  | 4.75 | 4.7 … 4.77 | 46.7 |  |

### – of which build [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.69 | 7.67 … 7.7 | 1.13 | 1.12 … 1.13 | 0.945 | 0.94 … 0.95 | 1.52 | 1.45 … 1.52 | 2.51 | 2.51 … 2.51 |
| 20 | 120 | 7.68 |  | 1.14 |  | 0.94 |  | 1.47 | 1.46 … 1.53 | 2.57 |  |
| 80 | 480 | 7.74 |  | 1.13 |  | 0.95 |  | 1.49 | 1.48 … 1.49 | 2.96 |  |
| 320 | 1,920 | 7.63 |  | 1.13 |  | 0.95 |  | 1.46 | 1.46 … 1.47 | 4.45 |  |
| 1280 | 7,680 | 7.69 |  | 1.16 |  | 0.98 |  | 1.47 | 1.46 … 1.53 | 11.8 |  |

### – of which first solve [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.005 | 0.005 … 0.005 | 0.844 | 0.841 … 0.847 | 1.92 | 1.92 … 1.93 | 2.96 | 2.94 … 2.98 | 2.4 | 2.37 … 2.43 |
| 20 | 120 | 0.011 |  | 0.84 |  | 1.93 |  | 2.96 | 2.95 … 2.96 | 2.44 |  |
| 80 | 480 | 0.041 |  | 0.877 |  | 1.94 |  | 3 | 2.98 … 3.01 | 2.84 |  |
| 320 | 1,920 | 0.116 |  | 0.94 |  | 2.01 |  | 3.05 | 3.04 … 3.06 | 4.96 |  |
| 1280 | 7,680 | 0.457 |  | 1.26 |  | 2.19 |  | 3.29 | 3.17 … 3.3 | 34.9 |  |

### Build + first solve with a warm cache [s] (from round 3 on: the cache holds the code for the same N)

| N | states | CasADi (C kernels) | Julia kernel, block LU | Julia kernel, FBDF, block LU | CasADi from Julia, FBDF, block LU | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.01 | 0.763 | 1.08 | 4.46 (no cache) | 1.99 |
| 20 | 120 | 0.017 | 0.763 | 1.08 | 4.43 (no cache) | 2.06 |
| 80 | 480 | 0.05 | 0.794 | 1.09 | 4.5 (no cache) | 2.46 |
| 320 | 1,920 | 0.143 | 0.874 | 1.17 | 4.51 (no cache) | 4.72 |
| 1280 | 7,680 | 0.544 | 1.2 | 1.39 | 4.75 (no cache) | 17.6 |
