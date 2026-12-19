# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–1.7. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 4.9 | 5.1 | 3.3 | 5.4 | 3.4 | 3.1 | 2.3 |
| 20 | 120 | 12.6 | 19.5 | 19.8 | 9.1 | 19.8 | 9.5 | 10.3 | 5.1 |
| 80 | 480 | 47.3 | 75.9 | 79.9 | 25.6 | 78.1 | 26.2 | 39.4 | 13.3 |
| 320 | 1,920 | 184.8 | 300.9 | 335.2 | 102.3 | 314.5 | 101.7 | 156.1 | 52.4 |
| 1280 | 7,680 | 774.2 | 1228 | timeout | timeout | 1318 | 443.2 | 646.5 | 230.3 |
| 2560 | 15,360 | 1590 | – | – | – | – | – | – | 458.7 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1591 | 970 | 1591 | 978 | 1591 | 984 |
| 20 | 120 | 888 | 888 | 1035 | 960 | 1035 | 973 | 1035 | 960 |
| 80 | 480 | 887 | 887 | 999 | 1283 | 999 | 1283 | 999 | 1296 |
| 320 | 1,920 | 631 | 631 | 629 | 1216 | 629 | 1216 | 629 | 1219 |
| 1280 | 7,680 | 590 | 590 | timeout | timeout | 564 | 1335 | 564 | 1338 |
| 2560 | 15,360 | 536 | – | – | – | – | – | – | 1353 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00695 | 0.00811 | 0.0032 | 0.00859 | 0.00332 | 0.00493 | 0.00226 |
| 20 | 120 | 0.0112 | 0.0173 | 0.0205 | 0.00874 | 0.0205 | 0.00924 | 0.0107 | 0.0049 |
| 80 | 480 | 0.042 | 0.0673 | 0.0798 | 0.0328 | 0.078 | 0.0336 | 0.0394 | 0.0172 |
| 320 | 1,920 | 0.117 | 0.19 | 0.211 | 0.124 | 0.198 | 0.124 | 0.0982 | 0.0639 |
| 1280 | 7,680 | 0.457 | 0.725 | timeout | timeout | 0.744 | 0.592 | 0.365 | 0.308 |
| 2560 | 15,360 | 0.852 | – | – | – | – | – | – | 0.621 |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 2.35 | 13.6 | 13.1 | 4.15 | 3.56 | 5.06 | 4.47 |
| 20 | 120 | 7.66 | 2.33 | 15.7 | 15 | 4.08 | 3.57 | 5.02 | 4.49 |
| 80 | 480 | 7.66 | 2.38 | 29.6 | 28.1 | 4.18 | 3.63 | 5.07 | 4.49 |
| 320 | 1,920 | 7.74 | 2.51 | 164 | 158 | 4.27 | 3.69 | 5.06 | 4.51 |
| 1280 | 7,680 | 8.21 | 3.08 | >1800 (timeout) | >1800 (timeout) | 4.82 | 4.18 | 5.41 | 4.78 |
| 2560 | 15,360 | 8.93 | – | – | – | – | – | – | 5.23 |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.47 | 9.97 | 9.92 | 1.53 | 1.52 | 1.55 | 1.52 |
| 20 | 120 | 7.64 | 1.46 | 10.3 | 10.3 | 1.47 | 1.47 | 1.47 | 1.48 |
| 80 | 480 | 7.62 | 1.46 | 11.6 | 11.6 | 1.56 | 1.5 | 1.5 | 1.49 |
| 320 | 1,920 | 7.63 | 1.47 | 17.3 | 17.4 | 1.53 | 1.53 | 1.46 | 1.46 |
| 1280 | 7,680 | 7.75 | 1.52 | timeout | timeout | 1.53 | 1.46 | 1.54 | 1.47 |
| 2560 | 15,360 | 8.08 | – | – | – | – | – | – | 1.48 |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF | CasADi from Julia, Rodas5P, block LU | CasADi from Julia, FBDF, block LU |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.874 | 3.64 | 3.13 | 2.62 | 2.04 | 3.51 | 2.95 |
| 20 | 120 | 0.011 | 0.867 | 5.39 | 4.77 | 2.61 | 2.1 | 3.55 | 3.01 |
| 80 | 480 | 0.042 | 0.92 | 18 | 16.5 | 2.62 | 2.13 | 3.57 | 3 |
| 320 | 1,920 | 0.117 | 1.04 | 147 | 140 | 2.74 | 2.16 | 3.6 | 3.05 |
| 1280 | 7,680 | 0.458 | 1.56 | timeout | timeout | 3.29 | 2.72 | 3.87 | 3.31 |
| 2560 | 15,360 | 0.854 | – | – | – | – | – | – | 3.75 |
