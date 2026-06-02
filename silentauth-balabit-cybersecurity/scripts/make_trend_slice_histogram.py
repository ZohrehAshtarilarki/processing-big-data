#!/usr/bin/env python3

import csv
import sys

NUM_BARS = 20


def main() -> None:
    if len(sys.argv) != 6:
        print(
            "Usage: python3 make_trend_slice_histogram.py <dataset_path> <delim> <label:0|1> <bin_size> <output_path>",
            file=sys.stderr,
        )
        sys.exit(1)

    dataset_path = sys.argv[1]
    delim = sys.argv[2]
    target_label = sys.argv[3]
    bin_size = float(sys.argv[4])
    output_path = sys.argv[5]

    if target_label not in {"0", "1"}:
        print("label must be 0 or 1", file=sys.stderr)
        sys.exit(2)

    if bin_size <= 0:
        print("bin_size must be positive", file=sys.stderr)
        sys.exit(3)

    min_rt: dict[str, float] = {}

    with open(dataset_path, "r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f, delimiter=delim)
        required = {"record_timestamp", "session_id", "is_illegal"}
        missing = required - set(reader.fieldnames or [])
        if missing:
            raise ValueError(f"Missing required columns: {sorted(missing)}")

        for row in reader:
            label_raw = row["is_illegal"].strip()
            if label_raw not in {target_label, f"{target_label}.0"}:
                continue

            sid = row["session_id"]
            try:
                rt = float(row["record_timestamp"])
            except (TypeError, ValueError):
                continue

            if sid not in min_rt or rt < min_rt[sid]:
                min_rt[sid] = rt

    counts = [0] * NUM_BARS

    with open(dataset_path, "r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f, delimiter=delim)

        for row in reader:
            label_raw = row["is_illegal"].strip()
            if label_raw not in {target_label, f"{target_label}.0"}:
                continue

            sid = row["session_id"]
            if sid not in min_rt:
                continue

            try:
                rt = float(row["record_timestamp"])
            except (TypeError, ValueError):
                continue

            elapsed = rt - min_rt[sid]
            if elapsed < 0:
                continue

            idx = int(elapsed / bin_size)
            if idx >= NUM_BARS:
                idx = NUM_BARS - 1

            counts[idx] += 1

    with open(output_path, "w", encoding="utf-8", newline="") as out:
        for i in range(NUM_BARS):
            start = i * bin_size
            end = (i + 1) * bin_size
            out.write(f"{start:.2f}-{end:.2f}\t{counts[i]}\n")

    print(f"Wrote {output_path}")


if __name__ == "__main__":
    main()