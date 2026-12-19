# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–1.9. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 5 | 3.1 | 5.2 | 3.1 | 5.4 | 3.4 | 3.1 | 2.4 | 2.9 | 2.1 | 3.3 | 2.2 |
| 20 | 120 | 12.6 | 19.1 | 11.4 | 19.4 | 8.7 | 19.8 | 9.5 | 10.6 | 5.4 | 10.3 | 4.7 | 8.7 | 4.9 |
| 80 | 480 | 47.3 | 74.3 | 43.3 | 81.1 | 25.2 | 78.1 | 26.2 | 40.4 | 14.6 | 42.7 | 13.5 | 25.5 | 14.2 |
| 320 | 1,920 | 184.8 | 299.8 | 177.6 | 332.5 | 104.2 | 314.5 | 101.7 | 160.7 | 56.7 | 180.5 | 56.5 | 103.7 | 58.2 |
| 640 | 3,840 | – | 605.7 | 366.5 | – | 220.5 | – | – | – | – | – | – | 223.4 | 126.2 |
| 1280 | 7,680 | 774.2 | 1233 | 741.4 | timeout | timeout | 1318 | 443.2 | 670.7 | 254.4 | – | – | 439.3 | 258.7 |
| 2560 | 15,360 | 1590 | 2526 | 1475 | – | – | – | – | – | 515.6 | – | – | 902.6 | 532.8 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1418 | 1591 | 970 | 1591 | 978 | 1591 | 984 | 1591 | 984 | 956 | 980 |
| 20 | 120 | 888 | 888 | 888 | 1035 | 960 | 1035 | 973 | 1035 | 960 | 1035 | 960 | 972 | 980 |
| 80 | 480 | 887 | 887 | 887 | 999 | 1283 | 999 | 1283 | 999 | 1296 | 999 | 1296 | 1284 | 1255 |
| 320 | 1,920 | 631 | 631 | 631 | 629 | 1216 | 629 | 1216 | 629 | 1219 | 629 | 1219 | 1236 | 1218 |
| 640 | 3,840 | – | 642 | 642 | – | 1407 | – | – | – | – | – | – | 1437 | 1409 |
| 1280 | 7,680 | 590 | 590 | 590 | timeout | timeout | 564 | 1335 | 564 | 1335 | – | – | 1402 | 1397 |
| 2560 | 15,360 | 536 | 536 | 536 | – | – | – | – | – | 1322 | – | – | 1278 | 1276 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00709 | 0.0044 | 0.00827 | 0.00301 | 0.00859 | 0.00332 | 0.00493 | 0.00236 | 0.00461 | 0.00207 | 0.00315 | 0.00216 |
| 20 | 120 | 0.0112 | 0.017 | 0.0101 | 0.0201 | 0.00835 | 0.0205 | 0.00924 | 0.011 | 0.00518 | 0.0107 | 0.00451 | 0.00846 | 0.0048 |
| 80 | 480 | 0.042 | 0.0659 | 0.0384 | 0.081 | 0.0323 | 0.078 | 0.0336 | 0.0404 | 0.0189 | 0.0427 | 0.0175 | 0.0327 | 0.0178 |
| 320 | 1,920 | 0.117 | 0.189 | 0.112 | 0.209 | 0.127 | 0.198 | 0.124 | 0.101 | 0.0691 | 0.114 | 0.0689 | 0.128 | 0.0709 |
| 640 | 3,840 | – | 0.389 | 0.235 | – | 0.31 | – | – | – | – | – | – | 0.321 | 0.178 |
| 1280 | 7,680 | 0.457 | 0.727 | 0.437 | timeout | timeout | 0.744 | 0.592 | 0.378 | 0.34 | – | – | 0.616 | 0.361 |
| 2560 | 15,360 | 0.852 | 1.35 | 0.791 | – | – | – | – | – | 0.682 | – | – | 1.15 | 0.68 |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.73 | 1.96 | 2.6 | 2.16 | 4.15 | 3.56 | 5 | 4.44 | 2.99 | 3.38 | 4.44 | 4.85 |
| 20 | 120 | 7.66 | 1.71 | 1.95 | 2.76 | 2.61 | 4.08 | 3.57 | 5.01 | 4.44 | 2.9 | 2.86 | 4.58 | 4.86 |
| 80 | 480 | 7.66 | 1.74 | 2.02 | 5.72 | 5.25 | 4.18 | 3.63 | 5 | 4.5 | 5.77 | 5.45 | 5.35 | 5.8 |
| 320 | 1,920 | 7.74 | 1.86 | 2.06 | 23.9 | 20.9 | 4.27 | 3.69 | 5.05 | 4.52 | 22.1 | 21.1 | 9.55 | 9.91 |
| 640 | 3,840 | – | 2.09 | 2.18 | – | 56.2 | – | – | – | – | – | – | 15.7 | 16.2 |
| 1280 | 7,680 | 8.21 | 2.43 | 2.39 | >1800 (timeout) | >1800 (timeout) | 4.82 | 4.18 | 5.32 | 5.01 | – | – | 47.4 | 46.8 |
| 2560 | 15,360 | 8.93 | 3.07 | 2.8 | – | – | – | – | – | 5.2 | – | – | 200 | 200 |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.2 | 1.15 | 1.42 | 1.43 | 1.53 | 1.52 | 1.53 | 1.52 | 1.5 | 1.51 | 2.39 | 2.38 |
| 20 | 120 | 7.64 | 1.18 | 1.14 | 1.74 | 1.73 | 1.47 | 1.47 | 1.54 | 1.47 | 1.77 | 1.77 | 2.6 | 2.47 |
| 80 | 480 | 7.62 | 1.17 | 1.16 | 2.82 | 2.92 | 1.56 | 1.5 | 1.49 | 1.57 | 2.92 | 2.91 | 2.94 | 2.82 |
| 320 | 1,920 | 7.63 | 1.17 | 1.14 | 8.1 | 8.03 | 1.53 | 1.53 | 1.47 | 1.47 | 8.19 | 8.18 | 4.49 | 4.52 |
| 640 | 3,840 | – | 1.18 | 1.15 | – | 16.1 | – | – | – | – | – | – | 7.01 | 6.89 |
| 1280 | 7,680 | 7.75 | 1.19 | 1.15 | timeout | timeout | 1.53 | 1.46 | 1.47 | 1.64 | – | – | 11.8 | 11.8 |
| 2560 | 15,360 | 8.08 | 1.22 | 1.19 | – | – | – | – | – | 1.5 | – | – | 23.8 | 22.3 |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.53 | 0.807 | 1.18 | 0.73 | 2.62 | 2.04 | 3.47 | 2.92 | 1.49 | 1.87 | 2.05 | 2.47 |
| 20 | 120 | 0.011 | 0.526 | 0.811 | 1.02 | 0.88 | 2.61 | 2.1 | 3.47 | 2.97 | 1.13 | 1.09 | 1.98 | 2.39 |
| 80 | 480 | 0.042 | 0.57 | 0.854 | 2.9 | 2.33 | 2.62 | 2.13 | 3.51 | 2.93 | 2.85 | 2.54 | 2.41 | 2.98 |
| 320 | 1,920 | 0.117 | 0.692 | 0.914 | 15.8 | 12.9 | 2.74 | 2.16 | 3.58 | 3.05 | 13.9 | 12.9 | 5.06 | 5.39 |
| 640 | 3,840 | – | 0.914 | 1.04 | – | 40.1 | – | – | – | – | – | – | 8.68 | 9.29 |
| 1280 | 7,680 | 0.458 | 1.24 | 1.24 | timeout | timeout | 3.29 | 2.72 | 3.85 | 3.37 | – | – | 35.6 | 35 |
| 2560 | 15,360 | 0.854 | 1.85 | 1.61 | – | – | – | – | – | 3.7 | – | – | 176 | 178 |
