#!/usr/bin/env python3

import sys


def read_histogram(path: str) -> dict[str, float]:
    hist: dict[str, float] = {}

    with open(path, "r", encoding="utf-8") as f:
        for line_num, raw in enumerate(f, start=1):
            line = raw.strip()
            if not line:
                continue

            parts = line.split()
            if len(parts) < 2:
                raise ValueError(f"{path}: line {line_num} does not have 2 columns")

            key = parts[0]

            try:
                value = float(parts[1])
            except ValueError as exc:
                raise ValueError(
                    f"{path}: line {line_num} has non-numeric count: {parts[1]}"
                ) from exc

            hist[key] = value

    return hist


def normalize(hist: dict[str, float]) -> dict[str, float]:
    total = sum(hist.values())
    if total == 0:
        return {k: 0.0 for k in hist}
    return {k: v / total for k, v in hist.items()}


def manhattan_distance(hist1: dict[str, float], hist2: dict[str, float]) -> float:
    keys = set(hist1.keys()) | set(hist2.keys())
    return sum(abs(hist1.get(k, 0.0) - hist2.get(k, 0.0)) for k in keys)


def main() -> None:
    if len(sys.argv) != 3:
        print("Usage: python3 manhattan_distance_calculator.py hist1.txt hist2.txt")
        sys.exit(1)

    file1 = sys.argv[1]
    file2 = sys.argv[2]

    hist1 = normalize(read_histogram(file1))
    hist2 = normalize(read_histogram(file2))

    distance = manhattan_distance(hist1, hist2)
    print(distance)


if __name__ == "__main__":
    main()