# Results

3 round(s); medians over rounds, and their smallest and largest value in the min–max column next to each variant where there is more than one. Machine load average at the start of a run: 0.2–3.5. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that hit a cap: on its build and first solve (COMPILE_TIMEOUT) or in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max | Array kernel in MTK wrapper, DNordsieckBDF, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 3.8 | 3.8 … 4.2 | 3.2 | 3.1 … 3.3 | 2.1 | 2.1 … 2.2 | 2.3 | 2.3 … 2.3 | 2.1 | 2.1 … 2.1 | 3.139 | 3.107 … 3.219 |
| 20 | 120 | 12.7 | 12.3 … 12.8 | 11 | 10.9 … 11.1 | 4.8 | 4.8 … 4.8 | 5.1 | 5 … 5.1 | 4.6 | 4.6 … 4.7 | 5.244 | 5.199 … 5.309 |
| 80 | 480 | 46.4 | 45.6 … 46.6 | 42.1 | 41.9 … 42.4 | 12.4 | 12.3 … 12.4 | 13.2 | 13.2 … 13.3 | 12.8 | 12.7 … 12.9 | 12.56 | 12.41 … 12.57 |
| 320 | 1,920 | 187.9 | 185.3 … 188.3 | 170.5 | 169.9 … 171.1 | 47.3 | 47.2 … 47.4 | 51.5 | 51.4 … 51.6 | 51.8 | 51.8 … 52.3 | 37.01 | 36.3 … 37.02 |
| 1280 | 7,680 | 775.1 | 765.3 … 777.5 | 723.2 | 705 … 766.7 | 201.7 | 200.1 … 202.5 | 225.8 | 225.7 … 226 | timeout |  | 160.3 | 157.7 … 160.6 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max | Array kernel in MTK wrapper, DNordsieckBDF, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 … 1418 | 1418 | 1418 … 1418 | 984 | 984 … 984 | 984 | 984 … 984 | 980 | 980 … 980 | 984 | 984 … 984 |
| 20 | 120 | 888 | 888 … 888 | 888 | 888 … 888 | 960 | 960 … 960 | 960 | 960 … 960 | 980 | 980 … 980 | 1069 | 1069 … 1069 |
| 80 | 480 | 887 | 887 … 887 | 887 | 887 … 887 | 1296 | 1296 … 1296 | 1296 | 1296 … 1296 | 1255 | 1255 … 1255 | 1479 | 1479 … 1479 |
| 320 | 1,920 | 631 | 631 … 631 | 631 | 631 … 631 | 1219 | 1219 … 1219 | 1219 | 1219 … 1219 | 1218 | 1218 … 1218 | 1626 | 1626 … 1626 |
| 1280 | 7,680 | 590 | 590 … 590 | 590 | 590 … 590 | 1345 | 1345 … 1345 | 1338 | 1338 … 1338 | timeout |  | 1624 | 1624 … 1624 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max | Array kernel in MTK wrapper, DNordsieckBDF, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00539 | 0.00539 … 0.00596 | 0.00454 | 0.0044 … 0.00468 | 0.00207 | 0.00207 … 0.00216 | 0.00226 | 0.00226 … 0.00226 | 0.00206 | 0.00206 … 0.00206 | 0.00309 | 0.00306 … 0.00317 |
| 20 | 120 | 0.0113 | 0.0109 … 0.0114 | 0.00977 | 0.00968 … 0.00986 | 0.00461 | 0.00461 … 0.00461 | 0.0049 | 0.0048 … 0.0049 | 0.00451 | 0.00451 … 0.00461 | 0.00561 | 0.00556 … 0.00568 |
| 80 | 480 | 0.0412 | 0.0404 … 0.0413 | 0.0373 | 0.0372 … 0.0376 | 0.0161 | 0.0159 … 0.0161 | 0.0171 | 0.0171 … 0.0172 | 0.0161 | 0.0159 … 0.0162 | 0.0186 | 0.0184 … 0.0186 |
| 320 | 1,920 | 0.119 | 0.117 … 0.119 | 0.108 | 0.107 … 0.108 | 0.0577 | 0.0575 … 0.0578 | 0.0628 | 0.0627 … 0.0629 | 0.0631 | 0.0631 … 0.0637 | 0.0602 | 0.059 … 0.0602 |
| 1280 | 7,680 | 0.457 | 0.452 … 0.459 | 0.427 | 0.416 … 0.452 | 0.271 | 0.269 … 0.272 | 0.302 | 0.302 … 0.302 | timeout |  | 0.26 | 0.256 … 0.261 |

### Compile cost [s] (build + first solve; with an empty kernel or code cache)

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max | Array kernel in MTK wrapper, DNordsieckBDF, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.901 | 0.899 … 0.903 | 1.97 | 1.95 … 2 | 2.88 | 2.85 … 2.9 | 4.5 | 4.45 … 4.54 | 5.17 | 5.17 … 5.17 | 2.81 | 2.8 … 2.82 |
| 20 | 120 | 0.907 |  | 1.96 |  | 2.87 |  | 4.44 | 4.4 … 4.48 | 5.25 |  | 2.81 |  |
| 80 | 480 | 0.941 |  | 1.99 |  | 2.92 |  | 4.51 | 4.5 … 4.54 | 6.02 |  | 2.83 |  |
| 320 | 1,920 | 1.03 |  | 2.07 |  | 2.96 |  | 4.53 | 4.53 … 4.57 | 9.66 |  | 3 |  |
| 1280 | 7,680 | 1.43 |  | 2.42 |  | 3.18 |  | 4.81 | 4.73 … 4.81 | >30 (timeout) |  | 3.59 |  |

### – of which build [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max | Array kernel in MTK wrapper, DNordsieckBDF, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.895 | 0.893 … 0.898 | 1.13 | 1.11 … 1.14 | 0.94 | 0.93 … 0.95 | 1.51 | 1.45 … 1.54 | 2.67 | 2.67 … 2.67 | 0.594 | 0.587 … 0.601 |
| 20 | 120 | 0.896 |  | 1.12 |  | 0.94 |  | 1.47 | 1.46 … 1.47 | 2.82 |  | 0.6 |  |
| 80 | 480 | 0.899 |  | 1.12 |  | 0.94 |  | 1.55 | 1.51 … 1.56 | 3.19 |  | 0.606 |  |
| 320 | 1,920 | 0.912 |  | 1.13 |  | 0.95 |  | 1.52 | 1.52 … 1.54 | 4.67 |  | 0.64 |  |
| 1280 | 7,680 | 0.972 |  | 1.15 |  | 0.98 |  | 1.53 | 1.47 … 1.53 | timeout |  | 0.784 |  |

### – of which first solve [s]

| N | states | CasADi (C kernels) | min–max | Julia kernel, block LU | min–max | Julia kernel, FBDF, block LU | min–max | CasADi from Julia, FBDF, block LU | min–max | MTK, FBDF, finite-difference Jacobian, block LU | min–max | Array kernel in MTK wrapper, DNordsieckBDF, block LU | min–max |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.0055 | 0.005 … 0.006 | 0.845 | 0.835 … 0.856 | 1.94 | 1.92 … 1.95 | 3 | 2.99 … 3 | 2.5 | 2.5 … 2.5 | 2.22 | 2.2 … 2.23 |
| 20 | 120 | 0.011 |  | 0.842 |  | 1.93 |  | 2.98 | 2.93 … 3.01 | 2.43 |  | 2.21 |  |
| 80 | 480 | 0.042 |  | 0.871 |  | 1.98 |  | 2.95 | 2.95 … 3.03 | 2.83 |  | 2.22 |  |
| 320 | 1,920 | 0.119 |  | 0.942 |  | 2.01 |  | 3.01 | 3.01 … 3.03 | 4.99 |  | 2.36 |  |
| 1280 | 7,680 | 0.46 |  | 1.26 |  | 2.2 |  | 3.28 | 3.26 … 3.28 | timeout |  | 2.81 |  |

### Build + first solve with a warm cache [s] (from round 3 on: the cache holds the code for the same N)

| N | states | CasADi (C kernels) | Julia kernel, block LU | Julia kernel, FBDF, block LU | CasADi from Julia, FBDF, block LU | MTK, FBDF, finite-difference Jacobian, block LU | Array kernel in MTK wrapper, DNordsieckBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.01 | 0.767 | 1.08 | 4.45 (no cache) | 2.04 | 0.993 |
| 20 | 120 | 0.016 | 0.776 | 1.08 | 4.48 (no cache) | 2.14 | 0.941 |
| 80 | 480 | 0.049 | 0.803 | 1.1 | 4.54 (no cache) | 2.58 | 0.993 |
| 320 | 1,920 | 0.141 | 0.877 | 1.17 | 4.53 (no cache) | 4.87 | 1.13 |
| 1280 | 7,680 | 0.541 | 1.22 | 1.41 | 4.81 (no cache) | timeout | 1.62 |
