BEGIN {
  OFS = "\t"
}

NR == 1 { next }

{
  state = tolower($4)
  count[state]++
  total++
}

END {
  out_file = "out/state_distribution.tsv"

  print "state", "count", "percentage" > out_file

  for (state in count) {
    pct = (total > 0) ? count[state] / total : 0
    printf "%s\t%d\t%.6f\n", state, count[state], pct >> out_file
  }

  print "" >> out_file
  print "## SUMMARY" >> out_file
  printf "total_events\t%d\n", total >> out_file

  pct_sum = 0
  for (state in count) {
    pct_sum += count[state] / total
  }
  printf "percentage_sum\t%.6f\n", pct_sum >> out_file
}