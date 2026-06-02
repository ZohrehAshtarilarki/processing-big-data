#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

INPUT="$1"

if [[ ! -f "$INPUT" ]]; then
  echo "Error: file not found: $INPUT"
  exit 1
fi

mkdir -p out logs

chmod -R g+rX "$INPUT" 2>/dev/null || true

echo "Starting PA4 pipeline..." | tee -a logs/run.log

# Task 1 - SED: normalize to tab-delimited

echo "Task 1: Clean and normalize (SED)" | tee -a logs/run.log

sed -E '
  s/\r//g
  s/^[[:space:]]+//
  s/[[:space:]]+$//
  s/[[:space:]]{2,}/ /g
  s/"//g
  s/,/\t/g
' "$INPUT" > out/cleaned_dataset.tsv

# before/after sample
echo "=== BEFORE ===" > out/sed_before_after_sample.txt
head -6 "$INPUT" | tail -5 >> out/sed_before_after_sample.txt
echo "" >> out/sed_before_after_sample.txt
echo "=== AFTER ===" >> out/sed_before_after_sample.txt
head -6 out/cleaned_dataset.tsv | tail -5 >> out/sed_before_after_sample.txt

echo "Task 1 done" | tee -a logs/run.log

# Task 2 - Quality filters

echo "Task 2: quality filters..." | tee -a logs/run.log

awk -F'\t' -f "$SCRIPT_DIR/task2_quality_filters.awk" out/cleaned_dataset.tsv \
  > out/filtered_mouse_data.tsv

# small sample for inspection
head -6 out/filtered_mouse_data.tsv > out/filtered_mouse_data_sample.tsv

echo "Task 2 done" | tee -a logs/run.log

# Task 3a - Ratios, buckets, and per-entity summaries

echo "Task 3a: ratios, buckets, and per-entity summaries..." | tee -a logs/run.log

awk -F'\t' -f "$SCRIPT_DIR/task3a_illegal_rate_buckets.awk" out/filtered_mouse_data.tsv

echo "Task 3a done" | tee -a logs/run.log

# Task 3b - Behavioral signal discovery

echo "Task 3b: computing illegal rates..." | tee -a logs/run.log

awk -F'\t' -f "$SCRIPT_DIR/task3b_behavior_signals.awk" out/filtered_mouse_data.tsv

# sort data rows by illegal_rate descending, keep header and summary intact
head -1 out/top_behavior_signals.tsv > out/top_behavior_signals_sorted.tsv
grep -v '^$' out/top_behavior_signals.tsv \
  | grep -v '^#' \
  | tail -n +2 \
  | sort -t$'\t' -k4,4 -rn >> out/top_behavior_signals_sorted.tsv
echo "" >> out/top_behavior_signals_sorted.tsv
tail -5 out/top_behavior_signals.tsv >> out/top_behavior_signals_sorted.tsv
mv out/top_behavior_signals_sorted.tsv out/top_behavior_signals.tsv

echo "Task 3b done" | tee -a logs/run.log

# Task 4 - Button Hold Duration Analysis

echo "Task 4: Button hold duration analysis..." | tee -a logs/run.log

awk -F'\t' -f "$SCRIPT_DIR/task4_hold_duration.awk" out/filtered_mouse_data.tsv

echo "Task 4 done" | tee -a logs/run.log

# Task 5 - Mouse State Distribution

echo "Task 5: Mouse state distribution..." | tee -a logs/run.log

awk -F'\t' -f "$SCRIPT_DIR/task5_state_distribution.awk" out/filtered_mouse_data.tsv

# sort by count descending, keep header + summary
head -1 out/state_distribution.tsv > out/state_distribution_sorted.tsv
grep -v '^$' out/state_distribution.tsv \
  | grep -v '^#' \
  | tail -n +2 \
  | sort -t$'\t' -k2,2nr >> out/state_distribution_sorted.tsv
echo "" >> out/state_distribution_sorted.tsv
grep '^##\|^total_events\|^percentage_sum' out/state_distribution.tsv \
  >> out/state_distribution_sorted.tsv
mv out/state_distribution_sorted.tsv out/state_distribution.tsv

echo "Task 5 done" | tee -a logs/run.log

echo "PA4 complete. Outputs in out/" | tee -a logs/run.log