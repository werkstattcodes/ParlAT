# Package-level redactor for httptest2
#
# This function is automatically called by httptest2 whenever the package is
# loaded (during tests, vignette building, and fixture recording). It shortens
# the URL paths used for fixture file storage to keep paths under the 100-byte
# portable limit required by CRAN.
#
# URL patterns are shortened for both capture and playback:
#   www.parlament.gv.at/Filter/api/filter/data/ -> api/data/
#   www.parlament.gv.at/Filter/api/json/        -> api/json/
#   www.parlament.gv.at/person/                  -> api/person/

function(response) {
  # Only rewrite the fixture key. Keep links inside detail JSON intact.
  response$url <- sub(
    "^https://www[.]parlament[.]gv[.]at/gegenstand/",
    "https://api/item/",
    response$url
  )
  response |>
    gsub_response(
      "www.parlament.gv.at/Filter/api/filter/data/",
      "api/data/",
      fixed = TRUE
    ) |>
    gsub_response(
      "www.parlament.gv.at/Filter/api/json/",
      "api/json/",
      fixed = TRUE
    ) |>
    gsub_response("www.parlament.gv.at/person/", "api/person/", fixed = TRUE)
}
