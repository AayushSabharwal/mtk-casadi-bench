# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–2.4. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 5.1 | 3.6 | 5.2 | 3.1 | 5.4 | 3.4 | 3.1 | 2.4 | 2.9 | 2.1 | 3.2 | 2.2 |
| 20 | 120 | 12.6 | 19.1 | 13.6 | 19.4 | 8.7 | 19.8 | 9.5 | 10.6 | 5.4 | 10.3 | 4.7 | 8.9 | 4.9 |
| 80 | 480 | 47.3 | 74.7 | 55 | 81.1 | 25.2 | 78.1 | 26.2 | 40.4 | 14.6 | 42.7 | 13.5 | 25.6 | 14.2 |
| 320 | 1,920 | 184.8 | 300 | 213.6 | 332.5 | 104.2 | 314.5 | 101.7 | 160.7 | 56.7 | 180.5 | 56.5 | 104.3 | 58.4 |
| 640 | 3,840 | – | – | – | – | 220.5 | – | – | – | – | – | – | 222.8 | 126.9 |
| 1280 | 7,680 | 774.2 | 1234 | 906 | timeout | timeout | 1318 | 443.2 | 670.7 | 254.4 | – | – | 438.9 | 258.4 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1418 | 1591 | 970 | 1591 | 978 | 1591 | 984 | 1591 | 984 | 956 | 980 |
| 20 | 120 | 888 | 888 | 888 | 1035 | 960 | 1035 | 973 | 1035 | 960 | 1035 | 960 | 972 | 980 |
| 80 | 480 | 887 | 887 | 887 | 999 | 1283 | 999 | 1283 | 999 | 1296 | 999 | 1296 | 1284 | 1255 |
| 320 | 1,920 | 631 | 631 | 631 | 629 | 1216 | 629 | 1216 | 629 | 1219 | 629 | 1219 | 1236 | 1218 |
| 640 | 3,840 | – | – | – | – | 1407 | – | – | – | – | – | – | 1437 | 1409 |
| 1280 | 7,680 | 590 | 590 | 590 | timeout | timeout | 564 | 1335 | 564 | 1335 | – | – | 1402 | 1397 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00723 | 0.00511 | 0.00827 | 0.00301 | 0.00859 | 0.00332 | 0.00493 | 0.00236 | 0.00461 | 0.00207 | 0.00306 | 0.00216 |
| 20 | 120 | 0.0112 | 0.017 | 0.0121 | 0.0201 | 0.00835 | 0.0205 | 0.00924 | 0.011 | 0.00518 | 0.0107 | 0.00451 | 0.00865 | 0.0048 |
| 80 | 480 | 0.042 | 0.0663 | 0.0488 | 0.081 | 0.0323 | 0.078 | 0.0336 | 0.0404 | 0.0189 | 0.0427 | 0.0175 | 0.0329 | 0.0178 |
| 320 | 1,920 | 0.117 | 0.189 | 0.135 | 0.209 | 0.127 | 0.198 | 0.124 | 0.101 | 0.0691 | 0.114 | 0.0689 | 0.129 | 0.0711 |
| 640 | 3,840 | – | – | – | – | 0.31 | – | – | – | – | – | – | 0.32 | 0.179 |
| 1280 | 7,680 | 0.457 | 0.728 | 0.535 | timeout | timeout | 0.744 | 0.592 | 0.378 | 0.34 | – | – | 0.615 | 0.361 |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.73 | 1.19 | 2.6 | 2.16 | 4.15 | 3.56 | 5 | 4.44 | 2.99 | 3.38 | 1.88 | 2.74 |
| 20 | 120 | 7.66 | 0.726 | 0.814 | 2.76 | 2.61 | 4.08 | 3.57 | 5.01 | 4.44 | 2.9 | 2.86 | 1.97 | 2.13 |
| 80 | 480 | 7.66 | 0.779 | 0.833 | 5.72 | 5.25 | 4.18 | 3.63 | 5 | 4.5 | 5.77 | 5.45 | 2.47 | 2.56 |
| 320 | 1,920 | 7.74 | 0.934 | 0.929 | 23.9 | 20.9 | 4.27 | 3.69 | 5.05 | 4.52 | 22.1 | 21.1 | 4.75 | 4.93 |
| 640 | 3,840 | – | – | – | – | 56.2 | – | – | – | – | – | – | 8.51 | 8.47 |
| 1280 | 7,680 | 8.21 | 1.47 | 1.33 | >1800 (timeout) | >1800 (timeout) | 4.82 | 4.18 | 5.32 | 5.01 | – | – | 17.2 | 17.1 |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.2 | 0.505 | 1.42 | 1.43 | 1.53 | 1.52 | 1.53 | 1.52 | 1.5 | 1.51 | 1.08 | 1.2 |
| 20 | 120 | 7.64 | 0.51 | 0.492 | 1.74 | 1.73 | 1.47 | 1.47 | 1.54 | 1.47 | 1.77 | 1.77 | 1.15 | 1.28 |
| 80 | 480 | 7.62 | 0.514 | 0.48 | 2.82 | 2.92 | 1.56 | 1.5 | 1.49 | 1.57 | 2.92 | 2.91 | 1.64 | 1.61 |
| 320 | 1,920 | 7.63 | 0.533 | 0.487 | 8.1 | 8.03 | 1.53 | 1.53 | 1.47 | 1.47 | 8.19 | 8.18 | 3.08 | 3.14 |
| 640 | 3,840 | – | – | – | – | 16.1 | – | – | – | – | – | – | 5.64 | 5.61 |
| 1280 | 7,680 | 7.75 | 0.532 | 0.499 | timeout | timeout | 1.53 | 1.46 | 1.47 | 1.64 | – | – | 10.4 | 10.3 |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.529 | 0.688 | 1.18 | 0.73 | 2.62 | 2.04 | 3.47 | 2.92 | 1.49 | 1.87 | 0.8 | 1.54 |
| 20 | 120 | 0.011 | 0.216 | 0.322 | 1.02 | 0.88 | 2.61 | 2.1 | 3.47 | 2.97 | 1.13 | 1.09 | 0.82 | 0.85 |
| 80 | 480 | 0.042 | 0.265 | 0.353 | 2.9 | 2.33 | 2.62 | 2.13 | 3.51 | 2.93 | 2.85 | 2.54 | 0.83 | 0.95 |
| 320 | 1,920 | 0.117 | 0.401 | 0.442 | 15.8 | 12.9 | 2.74 | 2.16 | 3.58 | 3.05 | 13.9 | 12.9 | 1.67 | 1.79 |
| 640 | 3,840 | – | – | – | – | 40.1 | – | – | – | – | – | – | 2.87 | 2.86 |
| 1280 | 7,680 | 0.458 | 0.941 | 0.832 | timeout | timeout | 3.29 | 2.72 | 3.85 | 3.37 | – | – | 6.74 | 6.82 |
