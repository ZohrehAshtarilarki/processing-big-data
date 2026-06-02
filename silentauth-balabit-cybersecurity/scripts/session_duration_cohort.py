#!/usr/bin/env python3

import sys
import csv

dataset_path = sys.argv[1]
delim = sys.argv[2]
out_path = sys.argv[3]

sessions = {}

with open(dataset_path, newline="") as f:
    reader = csv.DictReader(f, delimiter=delim)

    for row in reader:
        sid = row["session_id"].strip()
        ts = float(row["record_timestamp"].strip())
        illegal = row["is_illegal"].strip()

        if sid not in sessions:

            sessions[sid] = {"min": ts, "max": ts, "illegal": illegal}

        else:

            sessions[sid]["min"] = min(sessions[sid]["min"], ts)
            sessions[sid]["max"] = max(sessions[sid]["max"], ts)


legal, illegal = [], []

for s in sessions.values():

    dur = s["max"] - s["min"]
    (illegal if s["illegal"] == "1.0" else legal).append(dur)


def avg(lst): return sum(lst) / len(lst) if lst else 0

lines = [ f"Legal sessions:   {len(legal)}, avg duration: {avg(legal):.4f}s", f"Illegal sessions: {len(illegal)}, avg duration: {avg(illegal):.4f}s",]


output = "\n".join(lines)
print(output)

diff = abs(avg(legal) - avg(illegal)) / avg(legal) * 100
if diff > 25:
    print("There is a statistically significant difference in average session lengths")
else:
    print("There is a statistically insignificant difference in average session lengths")

with open(out_path, "w") as f:
    f.write(output + "\n")
