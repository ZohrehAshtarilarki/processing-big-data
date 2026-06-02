BEGIN {
  OFS = "\t"
}

NR == 1 { next }

{
  session = $8
  ts = $2 + 0
  state = $4
  illegal_flag = $9 + 0

  session_illegal[session] = illegal_flag

  if (state == "Pressed") {
    pressed_ts[session] = ts
    has_press[session] = 1
  }
  else if (state == "Released") {
    if (has_press[session]) {
      dur = ts - pressed_ts[session]

      if (dur > 0) {
        hold_sum[session] += dur
        hold_count[session]++
      }

      delete pressed_ts[session]
      delete has_press[session]
    }
  }
}

END {
  out_file = "out/button_hold_duration.tsv"

  print "session_id", "avg_hold_duration", "hold_pair_count", "is_illegal" > out_file

  legal_sum = legal_n = 0
  illegal_sum = illegal_n = 0

  for (session in session_illegal) {
    if (hold_count[session] > 0) {
      avg = hold_sum[session] / hold_count[session]
    } else {
      avg = "NA"
    }

    print session, avg, hold_count[session] + 0, session_illegal[session] >> out_file

    if (hold_count[session] > 0) {
      if (session_illegal[session] == 1) {
        illegal_sum += avg
        illegal_n++
      } else {
        legal_sum += avg
        legal_n++
      }
    }
  }

  print "" >> out_file
  print "## COMPARISON" >> out_file

  if (legal_n > 0) {
    printf "legal_avg_hold\t%.6f\n", legal_sum / legal_n >> out_file
  } else {
    print "legal_avg_hold\tNA" >> out_file
  }

  if (illegal_n > 0) {
    printf "illegal_avg_hold\t%.6f\n", illegal_sum / illegal_n >> out_file
  } else {
    print "illegal_avg_hold\tNA" >> out_file
  }

  printf "legal_sessions_with_pairs\t%d\n", legal_n >> out_file
  printf "illegal_sessions_with_pairs\t%d\n", illegal_n >> out_file
}