BEGIN {
  OFS = "\t"
}

NR == 1 {
  next
}

{
  total[$7]++
  if ($9 + 0 == 1.0) illegal[$7]++
}

END {
  printf "user_id\tillegal_events\ttotal_events\tillegal_rate\n" > "out/user_illegal_rate.tsv"

  for (user in total) {
    bad = (user in illegal ? illegal[user] : 0)
    rate = bad / total[user]
    printf "%s\t%d\t%d\t%.6f\n", user, bad, total[user], rate >> "out/user_illegal_rate.tsv"

    if (rate >= 0.05) bucket = "HI"
    else if (rate >= 0.01) bucket = "MID"
    else if (rate > 0) bucket = "LO"
    else bucket = "ZERO"

    count[bucket]++
    total_users++
  }

  hi = count["HI"] + 0
  mid = count["MID"] + 0
  lo = count["LO"] + 0
  zero = count["ZERO"] + 0

  max_bucket = "HI"
  max_count = hi

  if (mid > max_count) { max_bucket = "MID"; max_count = mid }
  if (lo > max_count) { max_bucket = "LO"; max_count = lo }
  if (zero > max_count) { max_bucket = "ZERO"; max_count = zero }

  hi_pct = (total_users > 0 ? 100 * hi / total_users : 0)

  printf "bucket\tuser_count\n" > "out/illegal_rate_buckets.tsv"
  printf "HI\t%d\n", hi >> "out/illegal_rate_buckets.tsv"
  printf "MID\t%d\n", mid >> "out/illegal_rate_buckets.tsv"
  printf "LO\t%d\n", lo >> "out/illegal_rate_buckets.tsv"
  printf "ZERO\t%d\n", zero >> "out/illegal_rate_buckets.tsv"
  printf "\nSUMMARY\nbucket_with_most_users = %s\npct_users_in_HI = %.2f%%\n", max_bucket, hi_pct >> "out/illegal_rate_buckets.tsv"
}