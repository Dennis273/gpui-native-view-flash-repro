# GitHub-hosted macos-26 runner (virtual display), three runs

Runs 1 and 2 measured what is now `patches/delay.patch`. Run 3 measured `patches/fix.patch`.

In runs 1 and 2, the patched build shows black frames of about 300 ms when *entering* a web view here.
The unpatched build does not, and a Mac Studio does not show it either. The cause is unknown.

## Run 1

| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |
|---|---|---|---|---|
| base-swap-none | 99 | 66 | red->blue black x1 3783.3 | 0.73 / 4.94 |
| base-swap-set | 106 | 100 | none | 1.07 / 11.86 |
| base-toggle-none | 93 | 59 | green->green black x1 400.0; green->red black x1 33.3; red->red black x5 433.3 | 0.58 / 8.71 |
| base-toggle-set | 108 | 98 | green->green black x1 28.5 | 0.91 / 3.34 |
| fix-swap-none | 92 | 44 | red->blue black x1 33.3 | 0.85 / 7.29 |
| fix-swap-set | 106 | 100 | none | 0.99 / 5.02 |
| fix-toggle-none | 131 | 84 | green->green black x1 200.0; green->red black x11 283.3 | 0.51 / 23.32 |
| fix-toggle-set | 152 | 100 | green->red black x36 275.0 | 0.87 / 9.34 |
| transaction-swap-none | 54 | 3 | none | 1.29 / 5.40 |
| transaction-swap-set | 54 | 3 | none | 1.24 / 7.94 |
| transaction-toggle-none | 56 | 3 | green->red black x1 3983.3 | 1.10 / 4.23 |
| transaction-toggle-set | 55 | 3 | none | 1.40 / 4.01 |

## Run 2

| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |
|---|---|---|---|---|
| base-swap-none | 98 | 78 | red->red black x1 333.3 | 0.66 / 21.85 |
| base-swap-set | 108 | 100 | none | 0.94 / 13.47 |
| base-toggle-none | 104 | 62 | green->green black x6 475.0; red->red black x3 416.7 | 0.62 / 6.62 |
| base-toggle-set | 108 | 94 | red->red black x2 433.3 | 0.84 / 4.32 |
| fix-swap-none | 96 | 70 | red->blue black x1 66.7 | 0.68 / 7.64 |
| fix-swap-set | 105 | 100 | none | 0.92 / 8.06 |
| fix-toggle-none | 128 | 90 | green->red black x11 283.3 | 0.51 / 6.09 |
| fix-toggle-set | 153 | 100 | green->red black x29 316.7 | 0.81 / 2.40 |
| transaction-swap-none | 57 | 1 | none | 0.93 / 56.78 |
| transaction-swap-set | 54 | 2 | none | 1.16 / 7.33 |
| transaction-toggle-none | 55 | 2 | green->red black x1 3800.0 | 0.85 / 3.87 |
| transaction-toggle-set | 55 | 4 | none | 1.13 / 4.65 |

## Run 3, `patches/fix.patch`

| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |
|---|---|---|---|---|
| base-swap-none | 94 | 63 | red->red black x1 216.7 | 0.66 / 11.21 |
| base-swap-set | 105 | 98 | none | 1.13 / 3.18 |
| base-toggle-none | 103 | 62 | green->green black x3 466.7; red->red black x3 450.0 | 0.61 / 11.67 |
| base-toggle-set | 108 | 96 | red->red black x2 391.7 | 0.97 / 10.09 |
| fix-swap-none | 88 | 54 | red->blue black x1 50.0 | 0.78 / 7.10 |
| fix-swap-set | 105 | 100 | none | 1.21 / 4.50 |
| fix-toggle-none | 142 | 76 | green->red black x1 183.3 | 0.58 / 13.60 |
| fix-toggle-set | 155 | 98 | green->green black x1 79.0 | 0.81 / 2.62 |
| transaction-swap-none | 55 | 3 | none | 1.37 / 27.37 |
| transaction-swap-set | 55 | 4 | none | 1.70 / 14.05 |
| transaction-toggle-none | 58 | 2 | green->red black x1 3983.3 | 1.13 / 6.11 |
| transaction-toggle-set | 55 | 4 | none | 1.48 / 21.53 |
