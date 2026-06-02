NR == 1 {
  next
}

{
  uid = $7
  total[uid]++
  illegal[uid] += ($9 + 0)
}

END {
  THRESHOLD = 0.05
  flagged = 0
  n_users = 0

  for (uid in total) {
    n_users++
    rate[uid] = illegal[uid] / total[uid]
    if (rate[uid] >= THRESHOLD) flagged++
  }

  print "user_id\ttotal_events\tillegal_events\tillegal_rate\tflagged" \
    > "out/top_behavior_signals.tsv"

  for (uid in total) {
    flag = (rate[uid] >= THRESHOLD) ? "YES" : "NO"
    printf "%s\t%d\t%d\t%.6f\t%s\n",
      uid, total[uid], illegal[uid], rate[uid], flag \
      >> "out/top_behavior_signals.tsv"
  }

  pct = (flagged / n_users) * 100
  print ""                                   >> "out/top_behavior_signals.tsv"
  print "## SUMMARY"                         >> "out/top_behavior_signals.tsv"
  printf "total_users\t%d\n", n_users        >> "out/top_behavior_signals.tsv"
  printf "flagged_users\t%d\n", flagged      >> "out/top_behavior_signals.tsv"
  printf "pct_flagged\t%.2f%%\n", pct        >> "out/top_behavior_signals.tsv"
}