#!/bin/bash
# run_project2.sh
# Usage: bash -x run_project2.sh <your_team_name> <dataset_file> &> project2.log 
# Generates sample, frequency tables, Top-N, and logs into out/

TEAM_NAME=$1
DATASET_FILE=$2

OUT=out
BASE="/mnt/scratch/CS131_jelenag/projects/${TEAM_NAME}"

GLOBAL_DATASET="${BASE}/datasets/mouse_dynamics_challenge/global_datasets/${DATASET_FILE}"
SAMPLE_FILE="${BASE}/data/samples/sample_1k.csv"
OUT="${BASE}/silentauth-balabit-cybersecurity/out"

mkdir -p "$OUT" "${BASE}/data/samples"

# 1) Create 1k sample with header
echo "Creating 1k sample with header..."
( head -n 1 "$GLOBAL_DATASET" && tail -n +2 "$GLOBAL_DATASET" | shuf -n 1000 ) > "$SAMPLE_FILE"
echo "Sample written to: $SAMPLE_FILE"

# 2) Case-insensitive and Inverse Match

echo "Running grep -i (case-insensitive) search..."
grep -i "move" "$SAMPLE_FILE" > "$OUT/grep_case_insensitive.txt"
echo "outputs to $OUT/grep_case_insensitive.txt"

echo "Running grep -v (inverse match) search..."
grep -v "NoButton" "$SAMPLE_FILE" > "$OUT/grep_inverse_match.txt"
echo "outputs to $OUT/grep_inverse_match.txt"

# 3. Skinny Table	
echo "Creating Skinny Table from sample data"
tail -n +2 "$SAMPLE_FILE" | cut -d',' -f7,4,5  | sort -u|tee "$OUT/skinny_table.csv"
echo "outputs to out/skinnytable.csv"

# 4. Top 10 users by Event Count
echo "Creating Top 10 users by Event Count from sample data"
tail -n +2 "${SAMPLE_FILE}" | cut -d"," -f7 |sort| uniq -c| sort -nr|head -n10| tee "$OUT/top_10_users.txt"
echo "outputs to out/top_10_users.txt"

# 5. Frequency of button
echo "Creating Frequency of button from sample data"
tail -n +2 "${SAMPLE_FILE}" | cut -f3 -d"," | sort| uniq -c | sort -nr | tee "$OUT/freq_button.txt"
echo "outputs to out/freq_button.txt"

# 6. Frequency of state
echo "Creating Frequency of state from sample data"
tail -n +2 "${SAMPLE_FILE}" | cut -f4 -d"," | sort| uniq -c | sort -nr | tee "$OUT/freq_state.txt"
echo "outputs to out/freq_state.txt"

