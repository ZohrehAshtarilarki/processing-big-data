BEGIN {
  OFS = "\t"
}

NR == 1 {
  $1 = $1
  print
  next
}

($5 > 0 && $6 > 0 && $7 != "" && $8 != "") {
  $1 = $1
  print
}