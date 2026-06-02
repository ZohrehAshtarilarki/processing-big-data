#!/usr/bin/env bash

set -euo pipefail

DATA="/mnt/scratch/CS131_jelenag/amazon_reviews_full.tsv"

OUTDIR="out"
mkdir -p "$OUTDIR"

if [ ! -f "$DATA" ]; then
  echo "ERROR: Dataset not found at $DATA" >&2
  exit 1
fi

# -------------------------------------------------
# Task 1: Column selection and header handling
# -------------------------------------------------
awk -F'\t' 'BEGIN { OFS="\t" }
NR==1 {
  print "review_id","product_id","product_category","star_rating","helpful_votes","total_votes"
  next
}
NR<=1000 {
  print $3,$4,$7,$8,$9,$10
}' "$DATA" > "$OUTDIR/task1.tsv"

# -------------------------------------------------
# Task 2: Basic filtering
# verified_purchase == "Y"
# trimmed review_body length >= 30
# -------------------------------------------------
awk -F'\t' 'BEGIN { OFS="\t" }
NR==1 {
  print "review_id","product_id","product_category","star_rating","helpful_votes","total_votes"
  next
}
{
  body = $14
  gsub(/^ +| +$/, "", body)
  if ($12 == "Y" && length(body) >= 30) {
    print $3,$4,$7,$8,$9,$10
  }
}' "$DATA" > "$OUTDIR/task2.tsv"

# -------------------------------------------------
# Task 3: Helpfulness ratio bands
# -------------------------------------------------
{
  printf "band\tcount\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 {
    helpful_votes = $9 + 0
    total_votes = $10 + 0

    if (total_votes == 0) {
      band = "NA"
    } else {
      ratio = helpful_votes / total_votes

      if (ratio >= 0.8) {
        band = "HI"
      } else if (ratio >= 0.5) {
        band = "MID"
      } else if (ratio >= 0.1) {
        band = "LO"
      } else {
        band = "ZERO"
      }
    }

    count[band]++
  }
  END {
    for (band in count) {
      print band, count[band]
    }
  }
  ' "$DATA" | sort -t $'\t' -k2,2nr
} > "$OUTDIR/task3.tsv"

# -------------------------------------------------
# Task 4: Per-product rating summary
# min volume: 50
# -------------------------------------------------
{
  printf "product_id\tcount\tavg_star_rating\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 {
    product_id = $4
    star_rating = $8 + 0

    sum_rating[product_id] += star_rating
    count[product_id]++
  }
  END {
    for (product_id in count) {
      if (count[product_id] >= 50) {
        avg_star_rating = sum_rating[product_id] / count[product_id]
        printf "%s\t%d\t%.2f\n", product_id, count[product_id], avg_star_rating
      }
    }
  }
  ' "$DATA" | sort -t $'\t' -k3,3nr -k2,2nr
} > "$OUTDIR/task4.tsv"

# -------------------------------------------------
# Task 5: Category x star distribution
# verified purchases only
# -------------------------------------------------
{
  printf "product_category\tstar_1\tstar_2\tstar_3\tstar_4\tstar_5\ttotal\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 && $12=="Y" {
    category = $7
    star = $8 + 0

    total[category]++

    if (star == 1) {
      count1[category]++
    } else if (star == 2) {
      count2[category]++
    } else if (star == 3) {
      count3[category]++
    } else if (star == 4) {
      count4[category]++
    } else if (star == 5) {
      count5[category]++
    }
  }
  END {
    for (category in total) {
      print category,
            count1[category] + 0,
            count2[category] + 0,
            count3[category] + 0,
            count4[category] + 0,
            count5[category] + 0,
            total[category]
    }
  }
  ' "$DATA" | sort -t $'\t' -k7,7nr
} > "$OUTDIR/task5.tsv"

# -------------------------------------------------
# Task 6: Monthly review volume and average rating
# -------------------------------------------------
{
  printf "month\tcount\tavg_star_rating\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 {
    month = substr($15, 1, 7)
    star_rating = $8 + 0

    count[month]++
    sum_rating[month] += star_rating
  }
  END {
    for (month in count) {
      avg_star_rating = sum_rating[month] / count[month]
      printf "%s\t%d\t%.2f\n", month, count[month], avg_star_rating
    }
  }
  ' "$DATA" | sort -t $'\t' -k1,1
} > "$OUTDIR/task6.tsv"

# -------------------------------------------------
# Task 7: Keyword signal
# -------------------------------------------------
{
  printf "keyword\tcount\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 && $12=="Y" {
    body = tolower($14)

    if (index(body, "broken") > 0) {
      count["broken"]++
    } else if (index(body, "defect") > 0) {
      count["defect"]++
    } else if (index(body, "return") > 0) {
      count["return"]++
    } else if (index(body, "refund") > 0) {
      count["refund"]++
    }
  }
  END {
    for (keyword in count) {
      print keyword, count[keyword]
    }
  }
  ' "$DATA" | sort -t $'\t' -k2,2nr
} > "$OUTDIR/task7.tsv"

# -------------------------------------------------
# Task 8: Power users
# group by customer_id + review_date
# keep count >= 5
# sorted by count desc, then by date
# -------------------------------------------------
{
  printf "customer_id\tdate\tcount\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 {
    key = $2 "|" $15
    count[key]++
  }
  END {
    for (key in count) {
      if (count[key] >= 5) {
        split(key, parts, "|")
        print parts[1], parts[2], count[key]
      }
    }
  }
  ' "$DATA" | sort -t $'\t' -k3,3nr -k2,2
} > "$OUTDIR/task8.tsv"

# -------------------------------------------------
# Task 9: Category verified-purchase share
# pct_verified = verified / total * 100
# sorted by pct_verified desc, then count_all desc
# -------------------------------------------------
{
  printf "product_category\tcount_all\tpct_verified\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 {
    category = $7
    count_all[category]++

    if ($12=="Y") {
      count_verified[category]++
    }
  }
  END {
    for (category in count_all) {
      pct_verified = ((count_verified[category] + 0) / count_all[category]) * 100
      printf "%s\t%d\t%.1f\n", category, count_all[category], pct_verified
    }
  }
  ' "$DATA" | sort -t $'\t' -k3,3nr -k2,2nr
} > "$OUTDIR/task9.tsv"

# -------------------------------------------------
# Task 10: Top-N products by helpfulness lift
# among reviews with total_votes > 0:
# avg_ratio = sum(helpful/total) / count_with_votes
# require count_all >= 100
# sorted by avg_helpfulness_ratio desc, then count_all desc
# -------------------------------------------------
{
  printf "product_id\tcount_all\tavg_helpfulness_ratio\n"
  awk -F'\t' '
  BEGIN { OFS="\t" }
  NR>1 {
    product_id = $4
    helpful_votes = $9 + 0
    total_votes = $10 + 0

    count_all[product_id]++

    if (total_votes > 0) {
      ratio_sum[product_id] += helpful_votes / total_votes
      ratio_count[product_id]++
    }
  }
  END {
    for (product_id in count_all) {
      if (count_all[product_id] >= 100 && ratio_count[product_id] > 0) {
        avg_helpfulness_ratio = ratio_sum[product_id] / ratio_count[product_id]
        printf "%s\t%d\t%.2f\n", product_id, count_all[product_id], avg_helpfulness_ratio
      }
    }
  }
  ' "$DATA" | sort -t $'\t' -k3,3nr -k2,2nr
} > "$OUTDIR/task10.tsv"

printf "Done. Generated files:\n"
ls -1 "$OUTDIR"

