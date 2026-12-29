# MacBook Air (Mac14,2, M2), macOS 27.3.1, built-in 60 Hz display, 2026-12-29

100 switches per run, 400 ms apart, so 50 in each direction. One round, on battery power.
The unpatched runs came first, right after the build, while Spotlight was still indexing.

| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |
|---|---|---|---|---|
| base-swap-none | 2839 | 100 | red->blue black x1 15.2 | 1.16 / 2.57 |
| base-swap-set | 2839 | 100 | none | 1.76 / 3.20 |
| base-toggle-none | 2837 | 100 | green->red black x1 32.4; red->green black x49 16.7 | 0.89 / 2.54 |
| base-toggle-set | 2839 | 100 | red->green black x50 16.5 | 1.39 / 3.54 |
| fix-swap-none | 2839 | 100 | red->blue black x1 18.8 | 1.29 / 2.62 |
| fix-swap-set | 2839 | 100 | none | 1.77 / 2.80 |
| fix-toggle-none | 2839 | 100 | green->red black x1 32.9 | 0.55 / 3.20 |
| fix-toggle-set | 2838 | 100 | none | 1.20 / 3.57 |
| transaction-swap-none | 2838 | 100 | none | 1.72 / 4.61 |
| transaction-swap-set | 2839 | 100 | none | 2.24 / 5.03 |
| transaction-toggle-none | 2839 | 100 | green->red black x1 31.6; red->green black x50 16.7 | 1.31 / 4.89 |
| transaction-toggle-set | 2839 | 100 | red->green black x29 16.8 | 1.86 / 5.69 |

Every black frame on entering a web view (green->red, red->blue) is at the first switch, when that view is shown for the first time.
The transaction build is no worse than the unpatched one here, unlike on the Mac Studio, but does not remove the flash either.
