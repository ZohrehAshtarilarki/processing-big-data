#!/usr/bin/env bash
set -euo pipefail
# CS 131 Project, Sprint 3
# Entry script to generate the Evidence Pack used in the Decision Brief.
#
# Usage:
# ./scripts/run_sprint3.sh <DATASET_PATH> <DELIM>
#
# Example:
# ./scripts/run_sprint3.sh /mnt/scratch/CS131_jelenag/projects/team01_sec3/datasets/mouse_dynamics_challenge/global_datasets/labeled_global_testing_data.csv ,
#
# Outputs:
# out/evidence/ (evidence artifacts referenced by the Decision Brief)
# out/run_sprint3.log
# out/errors.log
if [[ $# -lt 2 ]]; then
echo "Usage: $0 <DATASET_PATH> <DELIM>" >&2
exit 1
fi
DATASET_PATH="$1"
DELIM="$2"
OUT_DIR="out"
EVID_DIR="${OUT_DIR}/evidence"
LOG="${OUT_DIR}/run_sprint3.log"
ERR="${OUT_DIR}/errors.log"
mkdir -p "${EVID_DIR}"
: > "${LOG}"
: > "${ERR}"
exec > >(tee -a "${LOG}") 2> >(tee -a "${ERR}" >&2)

echo "Generating legal_trend_slice_histogram.txt"
python3 scripts/make_trend_slice_histogram.py \
"${DATASET_PATH}" "${DELIM}" 0 50 \
"${EVID_DIR}/legal_trend_slice_histogram.txt"
echo

echo "Generating illegal_trend_slice_histogram.txt"
python3 scripts/make_trend_slice_histogram.py \
"${DATASET_PATH}" "${DELIM}" 1 50 \
"${EVID_DIR}/illegal_trend_slice_histogram.txt"
echo

echo "Computing trend_manhattan_distance.txt (Evidence A1)"
TREND_DISTANCE="$(python3 scripts/manhattan_distance_calculator.py \
"${EVID_DIR}/legal_trend_slice_histogram.txt" \
"${EVID_DIR}/illegal_trend_slice_histogram.txt")"

echo "${TREND_DISTANCE}" > "${EVID_DIR}/trend_manhattan_distance.txt"
echo "Trend Manhattan distance: ${TREND_DISTANCE}"

if (( $(echo "$TREND_DISTANCE > 1" | bc -l) )) 2>/dev/null; then
echo "This metric has significant distribution divergence"
else
echo "This metric does not have significant distribution divergence"
fi

echo "Wrote out/evidence/trend_manhattan_distance.txt"
echo

echo "Generating legal_mouse_button_histogram.txt"
tail -n +2 "${DATASET_PATH}" \
| grep "${DELIM}0.0$" \
| cut -d"${DELIM}" -f3 \
| sort \
| uniq -c \
| sort -nr \
| awk '{print $2 "\t" $1}' \
> "${EVID_DIR}/legal_mouse_button_histogram.txt"
echo "Wrote out/evidence/legal_mouse_button_histogram.txt"
echo

echo "Generating illegal_mouse_button_histogram.txt"
tail -n +2 "${DATASET_PATH}" \
| grep "${DELIM}1.0$" \
| cut -d"${DELIM}" -f3 \
| sort \
| uniq -c \
| sort -nr \
| awk '{print $2 "\t" $1}' \
> "${EVID_DIR}/illegal_mouse_button_histogram.txt"
echo "Wrote out/evidence/illegal_mouse_button_histogram.txt"
echo

echo "Computing button_manhattan_distance.txt (Evidence A2.a)"
BUTTON_DISTANCE="$(python3 scripts/manhattan_distance_calculator.py \
"${EVID_DIR}/legal_mouse_button_histogram.txt" \
"${EVID_DIR}/illegal_mouse_button_histogram.txt")"

echo "${BUTTON_DISTANCE}" > "${EVID_DIR}/button_manhattan_distance.txt"
echo "Button Manhattan distance: ${BUTTON_DISTANCE}"

if (( $(echo "$BUTTON_DISTANCE > 1" | bc -l) )) 2>/dev/null; then
echo "This metric has significant distribution divergence"
else
echo "This metric does not have significant distribution divergence"
fi

echo "Wrote out/evidence/button_manhattan_distance.txt"
echo 

echo "Generating legal_mouse_state_histogram.txt"
tail -n +2 "${DATASET_PATH}" \
| grep "${DELIM}0.0$" \
| cut -d"${DELIM}" -f4 \
| sort \
| uniq -c \
| sort -nr \
| awk '{print $2 "\t" $1}' \
> "${EVID_DIR}/legal_mouse_state_histogram.txt"
echo "Wrote out/evidence/legal_mouse_state_histogram.txt"
echo

echo "Generating illegal_mouse_state_histogram.txt"
tail -n +2 "${DATASET_PATH}" \
| grep "${DELIM}1.0$" \
| cut -d"${DELIM}" -f4 \
| sort \
| uniq -c \
| sort -nr \
| awk '{print $2 "\t" $1}' \
> "${EVID_DIR}/illegal_mouse_state_histogram.txt"
echo "Wrote out/evidence/illegal_mouse_state_histogram.txt"
echo

echo "Computing state_manhattan_distance.txt (Evidence A2.b)"
STATE_DISTANCE="$(python3 scripts/manhattan_distance_calculator.py \
"${EVID_DIR}/legal_mouse_state_histogram.txt" \
"${EVID_DIR}/illegal_mouse_state_histogram.txt")"

echo "${STATE_DISTANCE}" > "${EVID_DIR}/state_manhattan_distance.txt"
echo "State Manhattan distance: ${STATE_DISTANCE}"

if (( $(echo "$STATE_DISTANCE > 1" | bc -l) )) 2>/dev/null; then
echo "This metric has significant distribution divergence"
else
echo "This metric does not have significant distribution divergence"
fi

echo "Wrote out/evidence/state_manhattan_distance.txt"
echo

echo "Generating Session Duration Cohort (Evidence A3)"

python3 scripts/session_duration_cohort.py \
    "${DATASET_PATH}" "${DELIM}" \
    "${EVID_DIR}/session_duration_cohort.txt"
echo "Wrote out/evidence/session_duration_cohort.txt"
echo

echo "Generating trust_check_report.txt"
python3 scripts/trust_check.py \
"${DATASET_PATH}" "${DELIM}" \
"${EVID_DIR}/trust_check_report.txt"
echo

echo "Generating assumption_test_value_domains.txt"

python3 scripts/assumption_test_value_domains.py \
"${DATASET_PATH}" "${DELIM}" \
"${EVID_DIR}/assumption_test_value_domains.txt"
echo "Wrote out/evidence/assumption_test_value_domains.txt"


