# Used only in a checkout, by both recording entry points. Keep raw responses
# outside the project, including when a request or the sanitizer fails.
capture_fixtures <- function(group, expr) {
  sanitizer <- file.path(tools_dir, "sanitize_fixtures.py")
  if (!nzchar(Sys.which("python3")) || !file.exists(sanitizer)) {
    stop("Fixture recording requires Python 3 and tools/sanitize_fixtures.py.")
  }
  if (!grepl("^[a-z_]+$", group)) stop("Invalid fixture group.")
  staging <- tempfile("parlat-capture-")
  destination <- file.path(staging, group)
  if (!dir.create(destination, recursive = TRUE)) stop("Cannot stage fixtures.")
  on.exit(unlink(staging, recursive = TRUE), add = TRUE)

  record <- function() {
    old_paths <- options(httptest2.mock.paths = destination)
    on.exit(options(old_paths))
    httptest2::start_capturing()
    on.exit(httptest2::stop_capturing(), add = TRUE, after = FALSE)
    force(expr)
  }
  result <- record()
  status <- system2("python3", c(shQuote(sanitizer), "--capture", shQuote(staging)))
  if (status != 0L) stop("Fixture screening failed. Review the recording policy.")
  result
}
