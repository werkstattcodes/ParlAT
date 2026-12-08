# Known issues and findings

A running log of what we have learned about the Austrian Parliament data and
about the package's own rough edges. This folder is excluded from the package
build (`.Rbuildignore`), so the file lives in the repository only.

**What belongs here**

- Quirks of the source data (odd page formats, inconsistent dates, empty
  fields) that we accept rather than fix.
- Known limitations of package functions.
- Testing, check and local-environment pitfalls worth remembering.

**What belongs in a GitHub issue instead:** anything that needs a code change.
Open the issue and link it from the entry here.

**Status values**

- `open`: should be fixed; links the issue if one exists.
- `accepted`: a limitation we live with; no fix planned.
- `verify`: may already be resolved; check and update.
- `fixed`: resolved; note the commit. Prune fixed entries after a release.

**Adding an entry:** copy the template below, put it in the matching section,
and keep the newest entries at the top of each section.

```markdown
### <function or area>: <short symptom>

- Found: YYYY-MM-DD, <how: live tests, R CMD check, user report, ...>
- Status: open | accepted | verify | fixed (<issue #, commit>)
- Example: <call, URL or file>
- Details: <what happens, why, workaround>
```

---

## Source data quirks

### `get_committees()`: members missing for old Word-exported subcommittee pages

- Found: 2026-12-08, live test run (`test-get_committees.R:855`, multi-period
  integration test; only runs with `PARLAT_LIVE_API=true`).
- Status: open (no issue yet).
- Example:
  - <https://www.parlament.gv.at/dokument/XXIII/A-USA/3/00235/MIT_00235.html>
  - <https://www.parlament.gv.at/dokument/XXIV/A-USA/3/00314/MITUA_00314.html>
- Details: Both pages are online (HTTP 200) but are Word-exported HTML
  (`MsoNormal` styles) from the XXIII/XXIV periods. The member parser in
  `R/get_committees.R` does not recognise this layout and warns
  "Could not extract committee members from ...". The `members` value is empty
  for these documents; the call itself succeeds.

### `get_legis_periods()`: overlapping boundary dates for GP5 to GP14

- Found: 2026-07, issue #25.
- Status: open (#25).
- Example: `get_mps(institution = "NR", date = "08.11.1949")` returns MPs from
  both GP5 and GP6 (330 instead of 165).
- Details: For GP5 to GP14, `date_end` of one period equals `date_start` of the
  next. From GP15 on there is a one-day gap. Workaround: query
  `date_start + 1` for the incoming period.

### `get_participation()`: results silently capped at 100,000 rows

- Found: 2026-09, issue #41.
- Status: open (#41).
- Example: `get_participation(item = "SN")` returns exactly 100,000 rows while
  more exist.
- Details: Needs a warning when the cap is hit (and possibly a progress bar).

### README dataset examples: some calls fail or return zero rows

- Found: 2026-09, 0.1.0 release readiness review
  (`plans/parlat-0.1.0-release-readiness.md`).
- Status: verify (not rechecked since 0.1.0).
- Details: At the time, six README calls were not executable as written and
  five returned zero rows (`item = "BNR"` and the `MTEU`, `SBPL-BR`, `MT-BR`,
  `S-BR` EU-submission variants). These need replacement examples with known
  results rather than extra filters.

## Package limitations

### `aux_clean_person_name()`: CamelCase removal can damage names like McGrath

- Found: 2026-09, 0.1.0 release readiness review.
- Status: accepted for 0.1.0; revisit later.
- Details: The broad CamelCase-removal expression risks splitting names such
  as `McDonald` or `McGrath`.

### `get_inquiries_and_responses()`: unexported and not on current conventions

- Found: 2026-07, `review-improvements` branch (`REVIEW-CHANGES.md`).
- Status: open (no issue yet).
- Details: Still not exported. It received the header and debug clean-up but
  not the zero-row-tibble convention for empty results.

### HTTP requests without retries

- Found: 2026-08, issue #36.
- Status: verify (#36).
- Details: The issue reports that no request used `httr2::req_retry()`. Since
  commit `6e24c71` ("Harden HTTP layer: req_retry everywhere") every file that
  calls `req_perform()` also uses `req_retry()`. Confirm each request path is
  covered, then close #36.

## Testing and R CMD check

### Mocked test run still makes live downloads

- Found: 2026-12-08, full mocked run (`devtools::test()`).
- Status: open (no issue yet).
- Example: `test-url-outputs` prints "Downloading 149 PDFs" in mocked mode.
- Details: Mocked runs should only read fixtures. These tests fail or slow
  down when the Parliament site is unreachable, and would make network calls
  on CRAN.

### Weekly live API workflow failures

- Found: 2026-11-13, automated issue #44 (failed again later).
- Status: verify (#44).
- Details: A local live run on 2026-12-08 on `dev-0.2.0` passed
  (1,675 passed, 0 failed, 1 skipped). Check the workflow logs to see whether
  the failures were transient or tied to `master`, then close or re-record
  fixtures.

### Test runs rewrite consultation snapshot files with whitespace only

- Found: 2026-11, consultation-arguments work; again 2026-12-08.
- Status: open (no issue yet).
- Example: `tests/testthat/_snaps/get_consultation_submissions.md` and the
  other three consultation snapshot files.
- Details: After a local test run the files differ only by a trailing blank
  line and LF/CRLF line endings. Restore them with
  `git restore tests/testthat/_snaps/` before committing. A
  `.gitattributes` rule (`*.md text eol=lf` for `_snaps`) would likely stop it.

### R CMD check NOTE: non-portable fixture paths (over 100 bytes)

- Found: 2026-07, issue #43.
- Status: open (#43).
- Example:
  `tests/testthat/fixtures/get_item_details/www.parlament.gv.at/gegenstand/XXVII/GAST/2-85d67d.json`
- Details: GET-based detail fixtures mirror the full URL path. Fix: extend
  `inst/httptest2/redact.R` to shorten detail-page URLs, then re-record the
  `get_item_details` and `get_plenary_meeting_details` targets.

### R CMD check NOTE: README codecov badge URL redirects

- Found: 2026-12-08, `R CMD check --as-cran` (CRAN incoming feasibility).
- Status: open (no issue yet).
- Details: `https://codecov.io/gh/werkstattcodes/ParlAT` moved to
  `https://app.codecov.io/gh/werkstattcodes/ParlAT`. Update the badge link in
  `README.Rmd` and re-knit `README.md`.

## Local environment (Windows)

### `R CMD build` fails on long `.git` paths

- Found: 2026-11, consultation-arguments work.
- Status: accepted (workaround).
- Details: Building directly from the OneDrive working copy fails while copying
  deep `.git` paths. Build from a clean export instead:
  `git archive HEAD | tar -x -C <staging>/ParlAT`, remove the staged
  `.Rprofile` (it activates renv), then run `R CMD build` and `R CMD check`
  on the staged copy.

### Pandoc not on PATH for `Rscript`

- Found: 2026-07, `review-improvements` branch.
- Status: accepted (workaround).
- Details: Vignette builds need Pandoc. Add Quarto's bundled copy to `PATH`:
  `<Quarto install>/bin/tools` (contains `pandoc.exe`).

### Default `C.UTF-8` locale is invalid on Windows

- Found: 2026-11, consultation-arguments work.
- Status: accepted (workaround).
- Details: Set `LANG` and `LC_ALL` to `English_United States.utf8` for R
  checks.
