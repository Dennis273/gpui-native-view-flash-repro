"""Summarizes results/<build>-<scenario>-<background>/ into a Markdown table."""
import csv, pathlib, statistics, sys

COLORS = ["red", "green", "blue", "black", "white", "other"]
root = pathlib.Path(sys.argv[1])
if not root.is_dir():
    sys.exit("no results")
print("| run | frames | switches seen | flashes by direction (color, count, median ms) | draw ms on switch (median / max) |")
print("|---|---|---|---|---|")
for run in sorted(p for p in root.iterdir() if p.is_dir()):
    rows = list(csv.DictReader(open(run / "frames.csv")))
    last, pending, switches, flashes = None, [], 0, {}
    for row in rows:
        stable = next((c for c in COLORS[:3] if float(row[c]) > 0.98), None)
        if stable is None:
            pending.append(row)
            continue
        if last is not None:
            switches += stable != last
            if pending:
                color = max(COLORS, key=lambda c: max(float(r[c]) for r in pending))
                key = (f"{last}->{stable}", color)
                flashes.setdefault(key, []).append(float(row["ms"]) - float(pending[0]["ms"]))
        last, pending = stable, []
    log = (run / "app.log").read_text(errors="replace").splitlines()
    draws = [int(l.split("us=")[1]) / 1000 for l in log if l.startswith("draw changed=true")]
    cost = f"{statistics.median(draws):.2f} / {max(draws):.2f}" if draws else "-"
    text = "; ".join(f"{d} {c} x{len(v)} {statistics.median(v):.1f}" for (d, c), v in sorted(flashes.items())) or "none"
    print(f"| {run.name} | {len(rows)} | {switches} | {text} | {cost} |")
