# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–1.7. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 5 | 3.2 | 3.2 | 2.1 | 5.2 | 3.1 | 5.4 | 3.4 | 3.1 | 2.3 | 3 | 2 | 3.3 | 2.1 |
| 20 | 120 | 12.6 | 19.1 | 11.7 | 9 | 4.8 | 19.4 | 8.7 | 19.8 | 9.5 | 10.3 | 5.1 | 10.3 | 4.4 | 8.7 | 4.6 |
| 80 | 480 | 47.3 | 74.3 | 43.9 | 24.4 | 12.3 | 81.1 | 25.2 | 78.1 | 26.2 | 39.4 | 13.3 | 42.6 | 12.3 | 25.5 | 12.8 |
| 320 | 1,920 | 184.8 | 299.8 | 176.9 | 97 | 47.2 | 332.5 | 104.2 | 314.5 | 101.7 | 156.1 | 52.4 | 179.3 | 52.2 | 103.7 | 52.5 |
| 640 | 3,840 | – | 605.7 | 371.2 | 203.9 | 104.9 | – | 220.5 | – | – | – | – | – | – | 223.4 | 115.9 |
| 1280 | 7,680 | 774.2 | 1233 | 711.4 | 407 | 202.5 | timeout | timeout | 1318 | 443.2 | 646.5 | 230.3 | – | – | 439.3 | 233.9 |
| 2560 | 15,360 | 1590 | 2526 | 1439 | 789.9 | 423.3 | – | – | – | – | – | 458.7 | – | – | 902.6 | 495.3 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1418 | 978 | 984 | 1591 | 970 | 1591 | 978 | 1591 | 984 | 1591 | 984 | 956 | 980 |
| 20 | 120 | 888 | 888 | 888 | 960 | 960 | 1035 | 960 | 1035 | 973 | 1035 | 960 | 1035 | 960 | 972 | 980 |
| 80 | 480 | 887 | 887 | 887 | 1283 | 1296 | 999 | 1283 | 999 | 1283 | 999 | 1296 | 999 | 1296 | 1284 | 1256 |
| 320 | 1,920 | 631 | 631 | 631 | 1216 | 1219 | 629 | 1216 | 629 | 1216 | 629 | 1219 | 629 | 1219 | 1236 | 1218 |
| 640 | 3,840 | – | 642 | 642 | 1404 | 1461 | – | 1407 | – | – | – | – | – | – | 1437 | 1374 |
| 1280 | 7,680 | 590 | 590 | 590 | 1359 | 1345 | timeout | timeout | 564 | 1335 | 564 | 1338 | – | – | 1402 | 1400 |
| 2560 | 15,360 | 536 | 536 | 536 | 1352 | 1309 | – | – | – | – | – | 1353 | – | – | 1278 | 1273 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00709 | 0.00454 | 0.00313 | 0.00207 | 0.00827 | 0.00301 | 0.00859 | 0.00332 | 0.00493 | 0.00226 | 0.00477 | 0.00197 | 0.00315 | 0.00206 |
| 20 | 120 | 0.0112 | 0.017 | 0.0104 | 0.00864 | 0.00461 | 0.0201 | 0.00835 | 0.0205 | 0.00924 | 0.0107 | 0.0049 | 0.0107 | 0.00422 | 0.00846 | 0.00451 |
| 80 | 480 | 0.042 | 0.0659 | 0.0389 | 0.0313 | 0.0159 | 0.081 | 0.0323 | 0.078 | 0.0336 | 0.0394 | 0.0172 | 0.0426 | 0.0159 | 0.0327 | 0.0161 |
| 320 | 1,920 | 0.117 | 0.189 | 0.112 | 0.118 | 0.0575 | 0.209 | 0.127 | 0.198 | 0.124 | 0.0982 | 0.0639 | 0.113 | 0.0636 | 0.128 | 0.0639 |
| 640 | 3,840 | – | 0.389 | 0.238 | 0.286 | 0.153 | – | 0.31 | – | – | – | – | – | – | 0.321 | 0.159 |
| 1280 | 7,680 | 0.457 | 0.727 | 0.42 | 0.553 | 0.272 | timeout | timeout | 0.744 | 0.592 | 0.365 | 0.308 | – | – | 0.616 | 0.327 |
| 2560 | 15,360 | 0.852 | 1.35 | 0.771 | 1.07 | 0.554 | – | – | – | – | – | 0.621 | – | – | 1.15 | 0.631 |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.73 | 2.01 | 2.46 | 2.9 | 2.6 | 2.16 | 4.15 | 3.56 | 5.06 | 4.47 | 5.98 | 5.66 | 4.44 | 4.86 |
| 20 | 120 | 7.66 | 1.71 | 1.98 | 2.47 | 2.9 | 2.76 | 2.61 | 4.08 | 3.57 | 5.02 | 4.49 | 7.08 | 6.66 | 4.58 | 4.98 |
| 80 | 480 | 7.66 | 1.74 | 2.01 | 2.5 | 2.92 | 5.72 | 5.25 | 4.18 | 3.63 | 5.07 | 4.49 | 14.1 | 13.4 | 5.35 | 5.81 |
| 320 | 1,920 | 7.74 | 1.86 | 2.08 | 2.63 | 2.93 | 23.9 | 20.9 | 4.27 | 3.69 | 5.06 | 4.51 | 90.5 | 86.4 | 9.55 | 10 |
| 640 | 3,840 | – | 2.09 | 2.21 | 2.8 | 3.03 | – | 56.2 | – | – | – | – | – | – | 15.7 | 15.8 |
| 1280 | 7,680 | 8.21 | 2.43 | 2.42 | 3.05 | 3.17 | >1800 (timeout) | >1800 (timeout) | 4.82 | 4.18 | 5.41 | 4.78 | – | – | 47.4 | 49.3 |
| 2560 | 15,360 | 8.93 | 3.07 | 2.85 | 3.62 | 3.56 | – | – | – | – | – | 5.23 | – | – | 200 | 212 |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.2 | 1.16 | 0.92 | 0.91 | 1.42 | 1.43 | 1.53 | 1.52 | 1.55 | 1.52 | 3.05 | 3.15 | 2.39 | 2.53 |
| 20 | 120 | 7.64 | 1.18 | 1.14 | 0.92 | 0.92 | 1.74 | 1.73 | 1.47 | 1.47 | 1.47 | 1.48 | 3.44 | 3.43 | 2.6 | 2.6 |
| 80 | 480 | 7.62 | 1.17 | 1.14 | 0.93 | 0.92 | 2.82 | 2.92 | 1.56 | 1.5 | 1.5 | 1.49 | 4.62 | 4.63 | 2.94 | 2.82 |
| 320 | 1,920 | 7.63 | 1.17 | 1.14 | 0.95 | 0.92 | 8.1 | 8.03 | 1.53 | 1.53 | 1.46 | 1.46 | 10.1 | 10.1 | 4.49 | 4.44 |
| 640 | 3,840 | – | 1.18 | 1.14 | 0.95 | 0.95 | – | 16.1 | – | – | – | – | – | – | 7.01 | 6.62 |
| 1280 | 7,680 | 7.75 | 1.19 | 1.16 | 0.96 | 0.95 | timeout | timeout | 1.53 | 1.46 | 1.54 | 1.47 | – | – | 11.8 | 11.7 |
| 2560 | 15,360 | 8.08 | 1.22 | 1.19 | 0.99 | 1.01 | – | – | – | – | – | 1.48 | – | – | 23.8 | 23.1 |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | Julia kernel, FBDF | Julia kernel, FBDF, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.53 | 0.85 | 1.54 | 1.99 | 1.18 | 0.73 | 2.62 | 2.04 | 3.51 | 2.95 | 2.93 | 2.51 | 2.05 | 2.33 |
| 20 | 120 | 0.011 | 0.526 | 0.84 | 1.55 | 1.98 | 1.02 | 0.88 | 2.61 | 2.1 | 3.55 | 3.01 | 3.64 | 3.23 | 1.98 | 2.38 |
| 80 | 480 | 0.042 | 0.57 | 0.868 | 1.57 | 2 | 2.9 | 2.33 | 2.62 | 2.13 | 3.57 | 3 | 9.49 | 8.8 | 2.41 | 2.99 |
| 320 | 1,920 | 0.117 | 0.692 | 0.939 | 1.68 | 2.01 | 15.8 | 12.9 | 2.74 | 2.16 | 3.6 | 3.05 | 80.4 | 76.3 | 5.06 | 5.59 |
| 640 | 3,840 | – | 0.914 | 1.07 | 1.85 | 2.08 | – | 40.1 | – | – | – | – | – | – | 8.68 | 9.15 |
| 1280 | 7,680 | 0.458 | 1.24 | 1.26 | 2.09 | 2.22 | timeout | timeout | 3.29 | 2.72 | 3.87 | 3.31 | – | – | 35.6 | 37.6 |
| 2560 | 15,360 | 0.854 | 1.85 | 1.66 | 2.63 | 2.55 | – | – | – | – | – | 3.75 | – | – | 176 | 188 |
