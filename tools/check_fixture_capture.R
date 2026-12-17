# Exercise recording without making a network request or touching the checkout.
check_fixture_capture <- function() {
  sandbox <- tempfile("parlat-check-")
  on.exit(unlink(sandbox, recursive = TRUE))
  tools_dir <- file.path(sandbox, "tools")
  dir.create(tools_dir, recursive = TRUE)
  stopifnot(file.copy("tools/sanitize_fixtures.py", tools_dir))
  source("tools/capture_fixtures.R", local = TRUE)

  key <- "api/item/XXVIII/SNME/2458-85d67d"
  fixture <- paste0("tests/testthat/fixtures/sn_text/", key, ".json")
  target <- file.path(sandbox, fixture)
  dir.create(dirname(target), recursive = TRUE)
  writeLines("{}", target)
  response <- httr2::response(
    url = "https://api/item/XXVIII/SNME/2458",
    headers = list("content-type" = "application/json"),
    body = charToRaw('{"content":{"statement":"PRIVATE"}}')
  )

  paths <- httptest2::.mockPaths()
  stage <- capture_fixtures("sn_text", {
    stage <- httptest2::.mockPaths()[1]
    httptest2::save_response(response, key)
    raw <- readLines(file.path(stage, paste0(key, ".json")))
    stopifnot(any(grepl("PRIVATE", raw)))
    stage
  })
  stopifnot(
    !dir.exists(stage), identical(paths, httptest2::.mockPaths()),
    identical(readLines(fixture), readLines(target))
  )

  unknown <- try(capture_fixtures("sn_text", {
    httptest2::save_response(response, "api/item/unknown")
  }), silent = TRUE)
  stopifnot(
    inherits(unknown, "try-error"),
    !file.exists(file.path(sandbox, "tests/testthat/fixtures/sn_text/api/item/unknown.json"))
  )
  failed <- try(capture_fixtures("sn_text", {
    stage <- httptest2::.mockPaths()[1]
    stop("Simulated request failure")
  }), silent = TRUE)
  stopifnot(
    inherits(failed, "try-error"), !dir.exists(stage),
    identical(paths, httptest2::.mockPaths())
  )
}

check_fixture_capture()
