# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–2.4. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 5.1 | 5.9 | 3.7 | 6.3 | 4.1 |
| 20 | 120 | 12.6 | 19.1 | 22.8 | 11.6 | 22.9 | 12.2 |
| 80 | 480 | 47.3 | 74.7 | 93.2 | 35.3 | 91.5 | 36 |
| 320 | 1,920 | 184.8 | 300 | 432.3 | 142.8 | 401.2 | 139.6 |
| 1280 | 7,680 | 774.2 | 1234 | timeout | timeout | 2142 | 584 |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1591 | 970 | 1591 | 978 |
| 20 | 120 | 888 | 888 | 1035 | 960 | 1035 | 974 |
| 80 | 480 | 887 | 887 | 999 | 1283 | 999 | 1283 |
| 320 | 1,920 | 631 | 631 | 629 | 1216 | 629 | 1216 |
| 1280 | 7,680 | 590 | 590 | timeout | timeout | 564 | 1335 |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00723 | 0.00939 | 0.00359 | 0.01 | 0.00401 |
| 20 | 120 | 0.0112 | 0.017 | 0.0236 | 0.0111 | 0.0237 | 0.0119 |
| 80 | 480 | 0.042 | 0.0663 | 0.0931 | 0.0453 | 0.0914 | 0.0462 |
| 320 | 1,920 | 0.117 | 0.189 | 0.272 | 0.174 | 0.252 | 0.17 |
| 1280 | 7,680 | 0.457 | 0.728 | timeout | timeout | 1.21 | 0.78 |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.73 | 5.52 | 3.23 | 4.07 | 3.57 |
| 20 | 120 | 7.66 | 0.726 | 3.62 | 2.83 | 4.12 | 3.58 |
| 80 | 480 | 7.66 | 0.779 | 10.7 | 5.57 | 4.18 | 3.63 |
| 320 | 1,920 | 7.74 | 0.934 | 90.3 | 21.6 | 4.37 | 3.74 |
| 1280 | 7,680 | 8.21 | 1.47 | >1800 (timeout) | >1800 (timeout) | 5.4 | 4.39 |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.2 | 2.92 | 1.44 | 1.46 | 1.46 |
| 20 | 120 | 7.64 | 0.51 | 1.75 | 1.74 | 1.54 | 1.54 |
| 80 | 480 | 7.62 | 0.514 | 2.84 | 2.96 | 1.49 | 1.49 |
| 320 | 1,920 | 7.63 | 0.533 | 8.29 | 8.14 | 1.47 | 1.53 |
| 1280 | 7,680 | 7.75 | 0.532 | timeout | timeout | 1.53 | 1.46 |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF | CasADi from Julia, Rodas5P | CasADi from Julia, FBDF |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.529 | 2.6 | 1.79 | 2.61 | 2.11 |
| 20 | 120 | 0.011 | 0.216 | 1.87 | 1.09 | 2.58 | 2.04 |
| 80 | 480 | 0.042 | 0.265 | 7.85 | 2.61 | 2.69 | 2.14 |
| 320 | 1,920 | 0.117 | 0.401 | 82 | 13.4 | 2.9 | 2.21 |
| 1280 | 7,680 | 0.458 | 0.941 | timeout | timeout | 3.87 | 2.93 |
