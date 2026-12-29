# MacBook Air (Mac14,2, M2), macOS 27.3.1, built-in 60 Hz display, 2026-12-29

100 switches per run, 400 ms apart, so 50 in each direction. On battery power.

## Round 1, `fix` is `patches/delay.patch`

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

## Round 2, `fix` is `patches/fix.patch`

| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |
|---|---|---|---|---|
| base-swap-none | 2839 | 100 | red->blue black x1 18.6 | 1.28 / 3.66 |
| base-swap-set | 2836 | 100 | none | 1.77 / 2.63 |
| base-toggle-none | 2840 | 100 | green->red black x1 30.3; red->green black x50 16.5 | 0.90 / 4.28 |
| base-toggle-set | 2840 | 100 | red->green black x48 16.6 | 1.42 / 2.41 |
| fix-swap-none | 2839 | 100 | red->blue black x1 19.6 | 1.30 / 4.14 |
| fix-swap-set | 2839 | 100 | none | 1.77 / 4.54 |
| fix-toggle-none | 2839 | 100 | green->red black x1 30.5 | 0.63 / 4.35 |
| fix-toggle-set | 2838 | 100 | none | 1.19 / 2.39 |
