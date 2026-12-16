# Run from the repository root with Rscript --vanilla tools/sample_item_fixtures.R.
# Keep the original headers, row order and values. These searches test filters
# and column structure. Never sample responses used for exact result counts.
sample_item_fixtures <- function() {
  root <- "tests/testthat/fixtures"
  source_dir <- file.path(root, "get_items", "api", "data")
  sample_dir <- file.path(root, "get_items_sample", "api", "data")
  rule <- grep(paste0("^", source_dir, "/"), readLines(".Rbuildignore"),
               fixed = TRUE, value = TRUE)
  stopifnot(length(rule) == 1L)
  files <- list.files(source_dir, full.names = TRUE)
  files <- grep(rule, files, value = TRUE)
  stopifnot(length(files) == 5L)
  dir.create(sample_dir, recursive = TRUE, showWarnings = FALSE)

  for (file in files) {
    response <- jsonlite::read_json(file)
    rows <- response$rows
    stopifnot(response$pages == 1L, response$count == length(rows))
    labels <- vapply(response$header, function(field) field$label, character(1))
    # Sample across the response, plus the first occurrence of each
    # document type, status, chamber and parliamentary group combination.
    keep <- round(seq(1, length(rows), length.out = 25L))
    for (label in c("DOKTYP", "Status", "NRBR", "Fraktionen")) {
      field <- response$header[[match(label, labels)]]$rnr
      values <- vapply(rows, function(row) {
        if (is.null(row[[field]])) NA_character_ else row[[field]]
      }, character(1))
      keep <- c(keep, which(!duplicated(values)))
    }
    response$rows <- rows[sort(unique(keep))]
    response$count <- length(response$rows)
    jsonlite::write_json(response, file.path(sample_dir, basename(file)),
                         auto_unbox = TRUE, null = "null", digits = NA, pretty = TRUE)
    message(basename(file), ": ", length(rows), " -> ", response$count)
  }
}

sample_item_fixtures()
