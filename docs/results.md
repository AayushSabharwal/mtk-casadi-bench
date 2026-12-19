# Results

1 round(s); medians over rounds. Machine load average at the start of a run: 0.1–1.7. One core and one thread per run, tolerance 1e-6.

N is the number of point masses in the chain (6N states). A timeout is a run that took longer than the cap in total, so it has no steady-state numbers.

### Time per step [µs] (steady state, minimum of 20 repeats)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF |
|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 4 | 4.9 | 5.9 | 3.8 |
| 20 | 120 | 12.6 | 19.5 | 22.9 | 11.8 |
| 80 | 480 | 47.3 | 75.9 | 92.9 | 34.8 |
| 320 | 1,920 | 184.8 | 300.9 | 429 | 141.8 |
| 1280 | 7,680 | 774.2 | 1228 | timeout | timeout |

### Steps in the 5 s flight

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF |
|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 1418 | 1418 | 1591 | 970 |
| 20 | 120 | 888 | 888 | 1035 | 959 |
| 80 | 480 | 887 | 887 | 999 | 1282 |
| 320 | 1,920 | 631 | 631 | 629 | 1216 |
| 1280 | 7,680 | 590 | 590 | timeout | timeout |

### Flight time [s] (steps × time per step; the integration cost of one 5 s flight)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF |
|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.00567 | 0.00695 | 0.00939 | 0.00369 |
| 20 | 120 | 0.0112 | 0.0173 | 0.0237 | 0.0113 |
| 80 | 480 | 0.042 | 0.0673 | 0.0928 | 0.0446 |
| 320 | 1,920 | 0.117 | 0.19 | 0.27 | 0.172 |
| 1280 | 7,680 | 0.457 | 0.725 | timeout | timeout |

### Compile cost [s] (build + first solve; casadi with an empty kernel cache)

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF |
|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 2.35 | 14 | 13.3 |
| 20 | 120 | 7.66 | 2.33 | 15.9 | 15.2 |
| 80 | 480 | 7.66 | 2.38 | 29.8 | 28.3 |
| 320 | 1,920 | 7.74 | 2.51 | 165 | 158 |
| 1280 | 7,680 | 8.21 | 3.08 | >1800 (timeout) | >1800 (timeout) |

### – of which build [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF |
|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 7.76 | 1.47 | 10.1 | 9.97 |
| 20 | 120 | 7.64 | 1.46 | 10.2 | 10.3 |
| 80 | 480 | 7.62 | 1.46 | 11.6 | 11.6 |
| 320 | 1,920 | 7.63 | 1.47 | 17.6 | 17.8 |
| 1280 | 7,680 | 7.75 | 1.52 | timeout | timeout |

### – of which first solve [s]

| N | states | CasADi (C kernels) | Julia kernel (ForwardDiff + KLU) | MTK, Rodas5P | MTK, FBDF |
|---:|---:|---:|---:|---:|---:|
| 5 | 30 | 0.006 | 0.874 | 3.87 | 3.31 |
| 20 | 120 | 0.011 | 0.867 | 5.66 | 4.9 |
| 80 | 480 | 0.042 | 0.92 | 18.3 | 16.7 |
| 320 | 1,920 | 0.117 | 1.04 | 147 | 141 |
| 1280 | 7,680 | 0.458 | 1.56 | timeout | timeout |
