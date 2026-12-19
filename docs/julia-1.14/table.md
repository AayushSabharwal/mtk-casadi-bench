# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–2.4. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 5.1 | 4.6 | 5.2 | 3.1 | 5.4 | 3.4 | 4.1 | 2.6 | 4 | 2.3 | 3.2 | 2.4 |
| 20 | 120 | 12.6 | 19.1 | 17.7 | 19.4 | 8.7 | 19.8 | 9.5 | 13.9 | 6 | 14.5 | 5.5 | 8.9 | 5.7 |
| 80 | 480 | 47.3 | 74.7 | 70.1 | 81.1 | 25.2 | 78.1 | 26.2 | 53.9 | 15.5 | 59.6 | 14.8 | 25.6 | 15.6 |
| 320 | 1,920 | 184.8 | 300 | 280.9 | 332.5 | 104.2 | 314.5 | 101.7 | 215.6 | 58.9 | 245.7 | 60 | 104.3 | 61.2 |
| 640 | 3,840 | – | – | – | – | 220.5 | – | – | – | – | – | – | 222.8 | 131.3 |
| 1280 | 7,680 | 774.2 | 1234 | 1158 | timeout | timeout | 1318 | 443.2 | 891.8 | 261.1 | – | – | 438.9 | 269.8 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1418 | 1591 | 970 | 1591 | 978 | 1591 | 984 | 1591 | 984 | 956 | 980 |
| 20 | 120 | 888 | 888 | 888 | 1035 | 960 | 1035 | 973 | 1035 | 959 | 1035 | 960 | 972 | 980 |
| 80 | 480 | 887 | 887 | 887 | 999 | 1283 | 999 | 1283 | 999 | 1296 | 999 | 1296 | 1284 | 1256 |
| 320 | 1,920 | 631 | 631 | 631 | 629 | 1216 | 629 | 1216 | 629 | 1270 | 629 | 1270 | 1236 | 1218 |
| 640 | 3,840 | – | – | – | – | 1407 | – | – | – | – | – | – | 1437 | 1374 |
| 1280 | 7,680 | 590 | 590 | 590 | timeout | timeout | 564 | 1335 | 564 | 1338 | – | – | 1402 | 1360 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00723 | 0.00652 | 0.00827 | 0.00301 | 0.00859 | 0.00332 | 0.00652 | 0.00256 | 0.00636 | 0.00226 | 0.00306 | 0.00235 |
| 20 | 120 | 0.0112 | 0.017 | 0.0157 | 0.0201 | 0.00835 | 0.0205 | 0.00924 | 0.0144 | 0.00575 | 0.015 | 0.00528 | 0.00865 | 0.00559 |
| 80 | 480 | 0.042 | 0.0663 | 0.0622 | 0.081 | 0.0323 | 0.078 | 0.0336 | 0.0538 | 0.0201 | 0.0595 | 0.0192 | 0.0329 | 0.0196 |
| 320 | 1,920 | 0.117 | 0.189 | 0.177 | 0.209 | 0.127 | 0.198 | 0.124 | 0.136 | 0.0748 | 0.155 | 0.0762 | 0.129 | 0.0745 |
| 640 | 3,840 | – | – | – | – | 0.31 | – | – | – | – | – | – | 0.32 | 0.18 |
| 1280 | 7,680 | 0.457 | 0.728 | 0.683 | timeout | timeout | 0.744 | 0.592 | 0.503 | 0.349 | – | – | 0.615 | 0.367 |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.73 | 1.01 | 2.6 | 2.16 | 4.15 | 3.56 | 6.02 | 5.42 | 2.59 | 2.59 | 1.88 | 2.29 |
| 20 | 120 | 7.66 | 0.726 | 1.03 | 2.76 | 2.61 | 4.08 | 3.57 | 6 | 5.49 | 3.14 | 3.07 | 1.97 | 2.34 |
| 80 | 480 | 7.66 | 0.779 | 1.06 | 5.72 | 5.25 | 4.18 | 3.63 | 6.05 | 5.5 | 5.82 | 5.75 | 2.47 | 2.79 |
| 320 | 1,920 | 7.74 | 0.934 | 1.18 | 23.9 | 20.9 | 4.27 | 3.69 | 6.12 | 5.55 | 22.8 | 21 | 4.75 | 5.12 |
| 640 | 3,840 | – | – | – | – | 56.2 | – | – | – | – | – | – | 8.51 | 9.11 |
| 1280 | 7,680 | 8.21 | 1.47 | 1.71 | >1800 (timeout) | >1800 (timeout) | 4.82 | 4.18 | 6.45 | 5.87 | – | – | 17.2 | 17.7 |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.2 | 0.489 | 1.42 | 1.43 | 1.53 | 1.52 | 1.53 | 1.46 | 1.51 | 1.53 | 1.08 | 1.08 |
| 20 | 120 | 7.64 | 0.51 | 0.492 | 1.74 | 1.73 | 1.47 | 1.47 | 1.48 | 1.49 | 1.81 | 1.78 | 1.15 | 1.15 |
| 80 | 480 | 7.62 | 0.514 | 0.483 | 2.82 | 2.92 | 1.56 | 1.5 | 1.5 | 1.5 | 2.89 | 2.92 | 1.64 | 1.63 |
| 320 | 1,920 | 7.63 | 0.533 | 0.484 | 8.1 | 8.03 | 1.53 | 1.53 | 1.48 | 1.54 | 8.13 | 8.12 | 3.08 | 3.11 |
| 640 | 3,840 | – | – | – | – | 16.1 | – | – | – | – | – | – | 5.64 | 5.61 |
| 1280 | 7,680 | 7.75 | 0.532 | 0.501 | timeout | timeout | 1.53 | 1.46 | 1.48 | 1.56 | – | – | 10.4 | 10.9 |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | Julia kernel, block LU | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU | MTK, Rodas5P, block LU | MTK, FBDF, block LU | MTK, FBDF, finite-difference Jacobian | MTK, FBDF, finite-difference Jacobian, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.529 | 0.522 | 1.18 | 0.73 | 2.62 | 2.04 | 4.49 | 3.96 | 1.08 | 1.06 | 0.8 | 1.21 |
| 20 | 120 | 0.011 | 0.216 | 0.542 | 1.02 | 0.88 | 2.61 | 2.1 | 4.52 | 4 | 1.33 | 1.29 | 0.82 | 1.19 |
| 80 | 480 | 0.042 | 0.265 | 0.58 | 2.9 | 2.33 | 2.62 | 2.13 | 4.55 | 4 | 2.93 | 2.83 | 0.83 | 1.16 |
| 320 | 1,920 | 0.117 | 0.401 | 0.7 | 15.8 | 12.9 | 2.74 | 2.16 | 4.64 | 4.01 | 14.7 | 12.9 | 1.67 | 2.01 |
| 640 | 3,840 | – | – | – | – | 40.1 | – | – | – | – | – | – | 2.87 | 3.5 |
| 1280 | 7,680 | 0.458 | 0.941 | 1.21 | timeout | timeout | 3.29 | 2.72 | 4.97 | 4.31 | – | – | 6.74 | 6.79 |
