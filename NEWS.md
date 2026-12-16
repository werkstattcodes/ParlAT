# ParlAT (development version)

- `get_committees(details_type = "members")` now retrieves members and
  officers from historical inquiry committee lists in legislative periods
  XXIII and XXIV.

- `get_mps_details()` and `get_names()` now report connection and server
  errors during person lookups instead of treating them as unknown IDs.

- `get_participation()` warns when a query reaches the API limit of 100,000
  rows and results may be incomplete (#41).

- `get_submission_arguments()` identifies quoted pro/contra arguments within
  submissions using an optional ellmer model. `group_submission_arguments()`
  groups those arguments into shared topics with a user-defined maximum and
  returns total and direction-specific occurrence and submission frequencies.
  Direction counts cover the sides requested at extraction. Both functions
  count submissions with status `"analyzed"` in `metadata$n_analyzed`.
  Failed submissions include a short reason when using `on_error = "continue"`.

- `get_consultation_submissions()` gains `include_text = TRUE` to retrieve
  inline submission text, original HTML and absolute document links. This
  adds a detail request for each distinct published submission URL.

- New `get_consultation_submissions(item_url)` retrieves references to all
  consultation submissions (Stellungnahmen) for one ministerial draft or bill.
  It returns a flat tibble with submission and parent references, dates,
  published authors, full links and numeric support counts. All result pages
  are fetched; non-public submissions retain missing authors and links.

- Top-level Parliament URL columns now return full URLs. URLs inside nested
  tables and lists retain their previous format. Existing column names are unchanged;
  remove manual `https://www.parlament.gv.at` prefixes from downstream code.
  Detail functions continue accepting both relative paths and full URLs.
  `get_events()` now extracts livestream URLs and retains the documented
  secondary `link2` column. Missing or blank URL values in top-level columns
  are returned as `NA_character_`.

- `get_items()` preserves commas in topic names and other list-column values
  and returns `eurovoc` as a list-column of character vectors (#49, #50).

- `get_participation()` renames `statements` to `submissions_n` to clarify
  that the column counts consultation submissions (Stellungnahmen), rather
  than containing their text. It returns numeric values, including for empty
  results. Update code using `statements` or the earlier development name
  `statements_n`.

# ParlAT 0.1.1

## Bug fixes

- `get_events()` now orders events by descending date and ascending link
  within each date, preventing row-order differences between API calls for
  events on the same day (#45).

- `get_items()` and `get_events()` no longer treat a lone `date_end` as a start
  date. Previously, `get_items(date_end = "29-11-2022")` returned items *from*
  29 November 2022 onwards instead of up to that date (likewise for
  `get_events()`). An open bound is now sent to the API as `"null"`, as
  `get_transcripts()` already did. Calls that supply both `date_start` and
  `date_end`, or only `date_start`, return the same results as before (#46).

- `get_plenary_meeting_details(details_on = "timeline")` now returns one row
  per statement in `statements`, with `protocol_ref` (e.g. `"RN/6"`) and
  `protocol_url` filled in. The API delivers the protocol cell as a one-row
  data frame; it was coerced column by column, which multiplied every
  statement into about seven rows and left `protocol_url` as `NA` (#47).

# ParlAT 0.1.0

## New features

- `get_party_colors()` provides a reusable plotting palette for Austrian
  parties and parliamentary groups, including common aliases and historical
  ÖVP colors.

## Breaking changes

- All exported `get_*()` functions now return a **zero-row tibble with their
  documented columns** instead of `NULL` (or `invisible(NULL)`) when the API
  finds no results, accompanied by an informative message. Code that checked
  `is.null(result)` should check `nrow(result) == 0` instead.
- `get_persons()`, `get_names()`, `get_plenary_meetings()`, and the
  `get_mps_details()` modes now return tibbles instead of plain data frames.
- `get_mps()` no longer returns a grouped tibble.
- All user-facing errors, warnings, and messages are now signaled by the
  `cli` package. Message wording may differ slightly.

## Bug fixes

- `get_committees()`: zero-row results now retain the exact default or
  `details_type = "members"` schema, including typed dates and the `members`
  list-column where requested. Member details now return one row per committee,
  combine the PDF and HTML membership links, ignore illustrated member lists,
  and select National Council, Federal Council, Hauptausschuss, and special
  committee layouts defensively. Unsupported layouts warn and yield an empty
  member tibble instead of a fabricated failure row. Exact citations accept
  both `"1/SA-BU"` and canonical `"SA-BU/1"` order. Echo output now reports
  the number of rows actually returned, including zero after citation
  filtering.
- `get_events()`: leaving the legislative period and dates unset now returns
  events across all available dates, including a completely unfiltered call.
  The echoed Parliament website URL derives its date and availability filters
  from the returned rows so it reproduces the API results instead of applying
  the website's current-events defaults. Austrian civil-date boundaries are
  serialized consistently across operating systems. Non-empty results now
  return a tibble, matching the documented class and the empty-result path.
- `get_items()`: combining `person` with `institution` now resolves the person
  across all institutional categories and applies the institution filter only
  to the returned items. `institution` accepts both `"NR"`/`"BR"` and the full
  German names `"Nationalrat"`/`"Bundesrat"`. When `legis_period = NULL`, the
  echoed Parliament website URL now explicitly selects all available periods
  so it reproduces the package results instead of defaulting to the current
  period. The historical period codes `"PN"` and `"KN"` can now be selected
  explicitly. An unmatched person returns a typed zero-row result instead of
  sending an unfiltered item request.
- `get_mandates()`: all empty-result paths now return the complete documented
  schema, including party and substitute columns. Non-empty results use the
  same column order and types when optional upstream fields are absent.
- `get_mps()`: empty date-filtered searches now retain the `date` column as a
  `Date`, matching non-empty results.
- `get_mps()`: removed ~160 lines of unreachable dead code after an early
  `return()`.
- `get_mps_current()`: no longer errors when a search returns no members
  (previously `NULL` was piped into `mutate()`). Empty National Council and
  Federal Council searches now retain the expected columns and types for each chamber.
- `get_mps_details(detail_type = "activities")`: the `institution` filter
  silently matched nothing, and the `institution` column leaked the raw
  German names `"Nationalrat"`/`"Bundesrat"` instead of the documented
  `"NR"`/`"BR"`. The upstream API changed its `gremium` vocabulary from
  short codes to full names. Both directions now speak the new vocabulary,
  so the filter works again and the column values are as documented. Code
  that worked around this by matching `"Nationalrat"` should match `"NR"`.
- `get_mps_details(detail_type = "committees")`: no longer errors for MPs
  with multiple name variants.
- `get_names()`: no longer returns a bare `NA` when the person-detail fetch
  fails, which could break its own vectorized path. Empty results and people
  without previous-name records now retain the complete documented schema.
- `get_participation()`: an internal check previously failed when a search
  found no matches. The function now returns a typed zero-row tibble.
- `get_persons()`: empty searches with `mandates = TRUE`, and matching people
  without mandates, now retain the complete typed `mandates_*` schema.
- `get_plenary_meetings()`: when `legis_period = NULL`, the echoed Parliament
  website URL now explicitly selects every available period instead of
  defaulting to the current period.
- `get_transcripts()`: the row-limit error message incorrectly said the limit
  was 10,000 (the actual limit is 100,000); a misplaced `sprintf()` argument
  in the PDF-export error message was fixed. All-period searches now echo a
  website URL that explicitly selects every available period instead of
  defaulting to the current period.

## Enhancements

- `aux_check_pad_intern_exists()` now uses `httr2::req_retry()` for its
  preliminary person-page check, allowing at most three total attempts for
  responses that allow a retry before an identifier is treated as unavailable.
- `echo = TRUE` no longer prints the raw JSON request body; it prints the
  URL to the corresponding search results on the Parliament website and the
  number of results. The URL carries the same filter information in a
  directly usable form, with reserved characters in query values safely
  encoded.
- All Parliament HTTP requests now use the ParlAT package user agent and
  allow at most three total attempts for responses that allow a retry
  (`httr2::req_retry(max_tries = 3)`).
- Outdated browser cookies and session IDs, Chrome/Edge client hints,
  Fetch Metadata headers, and browser user-agent strings were removed from
  requests.
- Person-detail JSON fetches (`get_mandates()`, `get_names()`,
  `get_committees()` details) now go through `httr2`, so they are covered by
  the `httptest2` mock layer in tests.
- `get_pad_intern()` now removes academic titles from name searches before
  looking up matching Parliament person identifiers. Previously academic titles
  could cause searches to fail.

## Documentation

- Reference pages gained Examples sections, and the `get_party_colors()`
  examples now render the actual color swatches.
- Fixed the styling of drop-down menus in the website navigation bar.

## Internal changes

- New shared internal helpers (`R/utils-shared.R`) replace duplicated
  rename-map and echo/URL-reconstruction blocks across the package.
- Debug `print()` calls, commented `browser()` calls, no-op `req_verbose()`
  blocks, and two large dead functions were removed.
- New unit tests for `get_names()`, `get_mps_current()`, the detail-page
  JSON helpers, and the pure auxiliary converters.
- `T`/`F` abbreviations expanded; superseded `purrr::map_dfr()` replaced.
- Live tests skip count-sensitive assertions while the Parliament search
  index is degraded (`skip_if_api_index_degraded()`), and row-count
  assertions tolerate ±10% drift in live mode (`expect_row_count()`), so
  upstream outages no longer look like package regressions. Adds
  `tools/check_api_index.sh` for a manual health check and a daily workflow
  that monitors index health.
- Non-standard-evaluation pronouns declared via `globalVariables()`, resolving
  the related code analysis notes from `R CMD check`.

# ParlAT 0.0.6

## Bug fixes

- Fixed errors in detail-page parsing caused by upstream changes on the
  Austrian Parliament website.

# ParlAT 0.0.5

- `get_item_details()` now accepts `votes = TRUE` by default and returns vote
  information from National Council item pages in a `votes` list-column. Set
  `votes = FALSE` to omit vote extraction.
- `get_item_details()` now returns the raw item and document type codes as
  `item_type` and `type_doc`.
- `get_item_details()` now returns the human-readable document type as
  `type_doc_long` instead of `type`.
- `get_item_details()` now returns the legislative period as `legis_period`
  instead of `gp_code`.

# ParlAT 0.0.4

## Bug fixes

- `get_items()`: Restored fallback mappings for legacy and renamed Parliament
  API export columns (`his_url`, `personen`, `fraktionen`, `themen`, `sw`,
  `gp_code`, `nrbr`), ensuring live queries return stable `item_url`, topic,
  keyword, person, parliamentary group, and institution columns (#27).
- `get_plenary_meeting_details()`: Fixed handling of sparse plenary meetings
  that are missing speakers, decisions, or timeline data.
- Live API testing: Updated the scheduled workflow against
  `master`, and relaxed the duplicate-row assertion for `get_items()` to
  reflect non-deterministic upstream duplicates.

## Documentation

- `get_mps()`: Documented inclusive date boundary edge case.

# ParlAT 0.0.3

## Breaking changes

- `get_plenary_sessions()` has been renamed to `get_plenary_meetings()` to align
  with the Austrian Parliament API terminology.
- `get_plenary_sessions_details()` has been renamed to
  `get_plenary_meeting_details()`.

## New functions

- `get_item_details()`: Retrieve detailed information for parliamentary items,
  including speech/debate data extraction and stage-level metadata.
- `get_plenary_meeting_details()`: Retrieve detailed data for individual plenary
  meetings, with support for both URL-based and parameter-based input.

## Enhancements

- `get_items()`: Significant performance improvements and better handling of
  compact vs. sparse API export rows. Added CLI progress messages for
  long-running requests.
- `get_mps()`: New `date` column in output when date parameter is provided.
  Improved documentation for `gender` and `mandate_detail` fields.
- `get_mandates()`: Enforced mutual exclusivity of `name` and `pad_intern`
  parameters with clearer documentation.

## Internal changes

- Removed `tidyselect` from dependencies.
- Removed `R/sysdata.rda`.
- R CMD check compliance: replaced `T`/`F` with `TRUE`/`FALSE`, converted
  `\dontrun{}` to `\donttest{}`, fixed non-ASCII string literals.
- Expanded test coverage for new and existing functions.
- Added `inst/WORDLIST` for spell checking and `CONTRIBUTING.md`.

# ParlAT 0.0.2

- Minor improvements to input checks and error handling in several data retrieval functions.
- Progress messages during longer requests are now shown with `cli`, for more consistent feedback.
- Tests were significantly expanded and cleaned up to improve package reliability.

# ParlAT 0.0.1

- Initial release of the ParlAT package providing wrappers around the Austrian Parliament Open Data API, including helpers to retrieve committees, events, mandates, members of parliament, plenary meetings, transcripts, and related datasets.
- Added convenience utilities to harmonize names, expand legislative period identifiers, and query participation or item-specific datasets with consistent parameter handling.
- Published introductory documentation and reference listings to guide users through available endpoints and usage patterns.
