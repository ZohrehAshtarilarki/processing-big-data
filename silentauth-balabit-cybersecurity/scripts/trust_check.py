#!/usr/bin/env python3

import csv
import sys


def parse_float(value: str):
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def main() -> None:
    if len(sys.argv) != 4:
        print(
            "Usage: python3 trust_check.py <dataset_path> <delim> <output_path>",
            file=sys.stderr,
        )
        sys.exit(1)

    dataset_path = sys.argv[1]
    delim = sys.argv[2]
    output_path = sys.argv[3]

    cols = ["x", "y", "record_timestamp", "client_timestamp"]
    stats = {col: {"null": 0, "negative": 0} for col in cols}

    total_rows = 0

    with open(dataset_path, "r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f, delimiter=delim)
        missing = set(cols) - set(reader.fieldnames or [])
        if missing:
            raise ValueError(f"Missing required columns: {sorted(missing)}")

        for row in reader:
            total_rows += 1

            for col in cols:
                raw = row[col]

                if raw is None or raw.strip() == "":
                    stats[col]["null"] += 1
                    continue

                val = parse_float(raw)
                if val is None:
                    stats[col]["null"] += 1
                elif val < 0:
                    stats[col]["negative"] += 1

    with open(output_path, "w", encoding="utf-8", newline="") as out:
        out.write("check\tnon-null_and_non-negative\n")
        out.write(f"total_rows\t{total_rows}\n")

        for col in cols:
            out.write(f"{col}_null\t{stats[col]['null']}\n")
            out.write(f"{col}_negative\t{stats[col]['negative']}\n")

    print(f"Wrote {output_path}")


if __name__ == "__main__":
    main()