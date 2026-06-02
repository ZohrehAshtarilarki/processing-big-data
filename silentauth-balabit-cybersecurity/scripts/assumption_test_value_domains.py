import sys
from collections import Counter

# command line arguments
data_file = sys.argv[1]
delim = sys.argv[2]
out_file = sys.argv[3]

button_counts = Counter()
state_counts = Counter()

rows_scanned = 0
short_rows = 0

# open the single dataset file
with open(data_file, "r", errors="replace") as f:

    # skip header
    header = f.readline()

    for line in f:
        # split using comma delimiter
        parts = line.strip().split(delim)

        # validate row length
        if len(parts) < 7:
            short_rows += 1
            continue

        button = parts[2]
        state = parts[3]

        button_counts[button] += 1
        state_counts[state] += 1
        rows_scanned += 1

# write results
with open(out_file, "w") as out:

    out.write("Assumption Test: Value Domains\n")
    out.write("Dataset scope: labeled_global_testing_data.csv\n\n")

    out.write(f"Rows scanned: {rows_scanned}\n")
    out.write(f"Malformed rows skipped: {short_rows}\n\n")

    out.write(f"Distinct button values: {len(button_counts)}\n")
    out.write("Button frequencies:\n")

    for value, count in button_counts.most_common():
        out.write(f"{count}\t{value}\n")

    out.write("\n")

    out.write(f"Distinct state values: {len(state_counts)}\n")
    out.write("State frequencies:\n")

    for value, count in state_counts.most_common():
        out.write(f"{count}\t{value}\n")

