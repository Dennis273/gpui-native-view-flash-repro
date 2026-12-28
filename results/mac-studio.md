# Mac Studio, macOS 27.0, 60 Hz external display, 2026-12-29

100 switches per run, 400 ms apart, so 50 in each direction. The machine had other GPU load.

| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |
|---|---|---|---|---|
| base-swap-none | 2936 | 100 | red->blue black x1 21.2 | 0.61 / 11.41 |
| base-swap-set | 2909 | 100 | none | 0.82 / 11.33 |
| base-toggle-none | 2922 | 100 | green->red black x1 31.1; red->green black x11 11.8 | 0.48 / 3.34 |
| base-toggle-set | 2921 | 100 | red->green black x14 13.6 | 0.69 / 3.53 |
| fix-swap-none | 2934 | 100 | red->blue black x1 41.5 | 0.64 / 11.61 |
| fix-swap-set | 2949 | 100 | none | 0.81 / 13.37 |
| fix-toggle-none | 2971 | 100 | green->red black x1 19.1 | 0.49 / 2.58 |
| fix-toggle-set | 2952 | 100 | none | 0.67 / 4.03 |
| transaction-swap-none | 2943 | 100 | red->blue black x1 15.1 | 0.86 / 18.31 |
| transaction-swap-set | 2948 | 100 | none | 1.05 / 17.59 |
| transaction-toggle-none | 2970 | 100 | green->red black x1 36.4; red->green black x30 12.6 | 0.81 / 27.87 |
| transaction-toggle-set | 2944 | 100 | red->green black x35 12.1 | 0.98 / 29.83 |

Every black frame on entering a web view (green->red, red->blue) is at the first switch, when that view is shown for the first time.
