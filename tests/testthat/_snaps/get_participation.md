# get_participation warns at the API limit and keeps all rows

    Code
      result <- get_participation(item = "SN")
    Condition
      Warning:
      The API limit of 100,000 rows was reached. Results may be incomplete.
      i Narrow your filters or request one legislative period at a time.
    Code
      nrow(result)
    Output
      [1] 100000
