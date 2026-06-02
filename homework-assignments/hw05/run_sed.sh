#!/usr/bin/env bash
set -euo pipefail

# HW05: sed pipelines and text cleaning (TSV)
# Purpose: Extract, clean, and tokenize Amazon product reviews.

# === Edit these ===
INPUT_TSV="/mnt/scratch/CS131_jelenag/amazon_reviews_full.tsv"

echo "HW05: starting…"

echo "[0/4] Choose a product..."
# From the dataset, we select the product that appears most frequently in the
# reviews. We skip the header row, extract the product_id column, count how
# many reviews each product has, and select the product with the highest count.
# The selected product_id is saved to product_id.txt.

tail -n +2 "$INPUT_TSV" \
  | cut -f4 \
  | sort \
  | uniq -c \
  | sort -n \
  | tail -n 1 \
  | sed -E 's/^[[:space:]]*[0-9]+[[:space:]]+//' \
  > product_id.txt

# Read the selected product_id into a variable
PRODUCT_ID=$(< product_id.txt)
echo "Selected Product ID: ${PRODUCT_ID}"

echo "[1/4] Extract review_body for product_id=${PRODUCT_ID} …"
# We extract the review_body field for the selected product. First we skip
# the header row, then keep only the product_id and review_body columns.
# We filter rows matching the chosen product_id and keep only the review text.
# The extracted reviews are written to review_body_raw.txt.

tail -n +2 "$INPUT_TSV" \
  | cut -f4,14 \
  | grep "^${PRODUCT_ID}[[:space:]]" \
  | cut -f2 \
  > review_body_raw.txt

echo "[2/4] Clean review text with sed (HTML→punct→stopwords→whitespace)…"
# Strip HTML tags, including self-closing (e.g., <br />):
# Remove punctuation: eg. commas, dots, semicolons
# Remove whole-word stopwords (case-insensitive): and or if in it the a an
# Normalize whitespace: trim leading/trailing; collapse internal runs to a single space:
sed -E '
s/<[^>]*>//g;
s/[[:punct:]]/ /g;
s/(^| )(and|or|if|in|it|the|a|an)( |$)/ /Ig;
s/[[:space:]]+/ /g;
s/^ //; s/ $//
' review_body_raw.txt > review_body_clean.txt

echo "[3/4] Tokenize and count → tokens_top.tsv…"
# Tokenize review_body_clean.txt to one token per line by splitting on non-alphanumerics
# Count and sort; Reformat uniq -c output to tsv (token<TAB>count) tokens_top.tsv
sed -E 's/[^[:alnum:]]+/\n/g' review_body_clean.txt \
  | sed '/^$/d' \
  | sort \
  | uniq -c \
  | sort -nr \
  | sed -E 's/^[[:space:]]*([0-9]+)[[:space:]]+(.+)$/\2\t\1/' \
  > tokens_top.tsv

echo "Done. Outputs:"
echo " - product_id.txt"
echo " - review_body_raw.txt"
echo " - review_body_clean.txt"
echo " - tokens_top.tsv"

