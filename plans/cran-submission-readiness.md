# ParlAT first CRAN submission

**17 December 2026 — final submission review pending.** The updated
0.2.0 archive passed local checks. The cross-platform and full live API
results predate the user agent change. See section 3.

The baseline was [e5bf9ca](https://github.com/werkstattcodes/ParlAT/commit/e5bf9ca)
on `dev-0.2.0`. Results below include subsequent local fixes tested on
Ubuntu with R 4.6.2. The first CRAN release candidate is `0.2.0`.

This is the single readiness checklist and known-issues log. Record new
findings with the date, reproduction, status and a link to the relevant
GitHub issue when available. Mark completed work with the verifying commit
and check result. The [CRAN policy](https://cran.r-project.org/web/packages/policies.html)
governs submission. [Posit's CRAN Extra Checks v1.1](https://github.com/posit-dev/skills/blob/main/r-lib/r-cran-extrachecks/SKILL.md)
also informed the editorial and reviewer recommendations below.

## 1. Verified changes

| Check | Baseline | 0.2.0 release candidate |
| --- | --- | --- |
| Default suite offline | 15 failed expectations and 7 errors | 1,635 passed, 14 skipped, no failures or warnings |
| Source build offline | Failed at the first current-MP request | Both vignettes built, all three charts embedded |
| Standard gzip archive | 13,297,854 bytes | 4,905,704 bytes, below CRAN's preferred 10 MB |
| Archive paths over 100 bytes | 12 files and one directory | None |
| URL checker | One redirect | All 17 URLs passed |
| Online `R CMD check --as-cran` | 0 errors, 0 warnings, 4 NOTEs | 0 errors, 0 warnings, 1 NOTE |

On 17 December, the local `R CMD check --as-cran` for the updated
`0.2.0` archive on Ubuntu 26.04 with R 4.6.2 passed 1,615 expectations in
135 seconds without warnings or failures. The suite skipped 20 tests
under CRAN conditions and one requiring live API echo output. The only
NOTE was “New submission” during incoming feasibility. The earlier
version and licence messages have cleared. Extended examples passed in
41 seconds. Both manuals, the vignette rebuilds, the fixture screening
checks and `pkgdown::check_pkgdown()` passed. The installed introductory
vignette contains all three charts. Some lines in the 69-page PDF manual
extend into the margin, but no extracted text ran off the page.

- [x] **Offline tests.** Validation now uses synthetic responses for events
  and items, and recorded legislative periods for MP queries. The previous
  run fetched 23,665 events three times. Keep integration requests behind
  `PARLAT_LIVE_API=true` or recording mode.
- [x] **Person lookup.** [The HEAD helper](../R/aux_check_legis_period.R)
  distinguishes a missing page (404) from a failed request. The public
  wrappers propagate outages. MP detail type, item and period validation
  precede the lookup. Tests cover 404, 500 and connection failures.
- [x] **Vignette.** [ParlAT.Rmd](../vignettes/ParlAT.Rmd) displays the
  runnable code and three graphs saved from the 16 December online build.
  Set `PARLAT_LIVE_API=true` when rendering to run the examples against
  Parliament again. Update the three saved PNGs and retrieval date together
  when refreshing the published graphs. Reference links now use public URLs.
- [x] **Fixture portability and size.** The [redactor](../inst/httptest2/redact.R)
  shortens detail URLs for capture and playback without replacing links
  in JSON. The initial move preserved all 21 responses byte for byte.
  [#43](https://github.com/werkstattcodes/ParlAT/issues/43) remains open
  pending integration. The source archive omits eight unused event responses
  and one live-only MP response. Ten obsolete HTML pages have since been
  removed from the checkout. The source archive also substitutes smaller
  samples for five item responses as described in section 2. Recheck the exclusions after
  recording new fixtures.
- [x] **Package and README.** Corrected title case, rewrote DESCRIPTION,
  updated the development installation command and added future CRAN
  instructions. Fixed the Codecov target, missing References anchor and
  incomplete example calls in [README.Rmd](../README.Rmd). Regenerated
  the README and Rd files. `pkgdown::check_pkgdown()` passed.
- [x] **Examples.** All 20 exports have Rd value and example sections.
  Both argument-analysis examples now define synthetic input. Keep the
  provider calls guarded because they require credentials and can incur
  charges. The events example now queries one month of plenary meetings.

## 2. Prepare the release candidate

- [x] **Reduce redistribution risks (17 December).** Replaced consultation
  lists, submission text and attachments, participation, person search,
  Federal Assembly and guest examples with synthetic records. Retained
  names and mandate data needed for MP tests. Removed profile contact and
  media fields, embedded consultation data, search subjects and written
  question titles in meeting and activity results. Removed the obsolete
  HTML responses and a tracked vignette cache with 77,208 question records.
  See [COPYRIGHTS](../inst/COPYRIGHTS) for attribution and modifications.
  Both offline suites passed 1,635 expectations with 14 skips and no warnings
  or failures. The source archive contained 454 fixtures.
- [x] **Review question metadata and chart (17 December).** Parliament's
  [written-question terms](https://www.parlament.gv.at/recherchieren/open-data/daten-und-lizenz/datensatz-schriftliche-anfragen-nr/index.html)
  cover the retained National Council metadata under CC BY 4.0 and exclude
  titles, summaries, documents and full texts. The
  [dataset catalogue](https://www.parlament.gv.at/recherchieren/open-data/daten-und-lizenz/index.html)
  lists no equivalent licence for oral questions. Keep the attributed
  vignette chart because it shows only counts by party and legislative
  period. We assess this as low risk and will proceed with submission
  on that basis. Revisit the assessment if the chart starts showing
  individual records. Earlier Git history and published archives remain
  outside this cleanup.
- **When refreshing fixtures**, both recording modes use a temporary
  directory and [screen the results](../tools/sanitize_fixtures.py) with
  Python 3 (standard library only). New request paths and changed filter
  columns require review. Check the dataset terms and extend the policy
  before adding a new example. Run `python3 tools/sanitize_fixtures.py --check`
  and regenerate item samples after manual changes. The automated checks
  cover known fields and cannot determine the rights to new content.
- [x] **Confirm ownership and licensing (17 December).** Roland Schmidt
  confirmed sole copyright ownership of the package code. `Authors@R`
  lists him as author, maintainer and copyright holder. DESCRIPTION now
  declares `GPL-3` directly. Removed the redundant one-line `LICENSE` and
  retained the full licence in `LICENSE.md` and data attribution in
  `inst/COPYRIGHTS`.
- [x] **Prepare version 0.2.0 (17 December).** DESCRIPTION and NEWS agree.
  NEWS highlights changes to URLs, `eurovoc` and `submissions_n`. The
  4,906,008-byte source archive built offline with both vignettes and
  passed metadata and spelling checks. The draft
  [CRAN comments](../cran-comments.md) identify this as the first submission
  and are excluded from the archive.
- [x] **Review runtime.** On 16 December, the online extended examples
  passed in 49 seconds at `9b83101`, down from 130 seconds in the previous
  full check (62% less elapsed time). The PDF export downloaded one
  transcript into `tempdir()`. The slowest remaining topics were
  `get_party_colors()` (11.79 s, including a live MP query and plots) and
  `get_items()` (8.89 s, multiple searches). Live response times vary.

  | Help topic | Previous check | New check | Change |
  | --- | ---: | ---: | --- |
  | `get_mps_current()` | 26.58 s | 0.78 s | `85c3dcf` reuses chamber data in the vignette |
  | `get_consultation_submissions()` | 25.51 s | 0.97 s | `986ca9b` uses one published submission with text and an attachment |
  | `get_participation()` | 23.59 s | 1.07 s | `6f26483` reuses one education draft search |
  | `get_transcripts()` | 0.61 s | 1.00 s | `9b83101` enables the 9 November 2017 PDF example |

  The previous statement search hit the 100,000-row API limit. The revised
  consultation vignette returned 3,293 statements in a separate live run
  with topic and period filters. The standalone transcript check verified
  a 59-page PDF.
- [x] **Party colors and item searches.** On 16 December, standalone runs
  of the regenerated help examples took 1.04 seconds for `get_party_colors()`
  and 2.53 seconds for `get_items()`. These changes came after the 49-second
  full check above. The party plots in the help now work offline. The
  vignette reuses its 1 January 2025 snapshot for the membership chart
  (183 members across five parties). All five additional item searches
  in the vignette returned results in a live run.
- [x] **Reduce archive size.** On 16 December the source archive shrank
  from 9,526,695 to 5,550,202 bytes (42%). The checkout uses all five
  full-length `get_items()` recordings. The archive uses 33–109 rows per
  recording for six tests of filters and output structure. Sampling preserved
  all tests, exact-count recordings and MP data. Separate offline
  runs of `testthat::test_local()` in the checkout and extracted archive
  each passed 1,635 expectations with 14 skips and no warnings or failures.
  The per-test traces differed only in the five recording paths.
  [The sampling script](../tools/sample_item_fixtures.R) keeps the original
  headers, row order and at least one example of every document type,
  status, chamber and parliamentary group combination in each response.
  Run `Rscript --vanilla tools/sample_item_fixtures.R` after manual updates.
  The recording helper does this automatically when refreshing `get_items()`.
  The Ubuntu R-release workflow checks for stale samples and runs the
  full offline suite from the checkout in addition to the package check.
- [x] **Proofread.** On 16 December, `spelling::spell_check_package()`
  found no spelling errors in the extracted source archive, including both
  vignettes. The repository scan flagged 18 terms only in the excluded
  `REVIEW-CHANGES.md`. Removed 27 obsolete or incorrect entries from
  `inst/WORDLIST` and added 16 names, German words and technical terms.
  Both vignettes built offline and `pkgdown::check_pkgdown()` passed.
  The government bills chart was regenerated with the corrected subtitle
  using 2,593 bills from legislative periods 20 through 27.

## 3. Verify and submit

Run from a clean checkout with the declared dependencies installed. Keep
fixture recording and live mode off for the default tests. Repeat the build
and tests with the network disabled, then enable networking for incoming
checks and URL validation.

```sh
set -e
unset PARLAT_LIVE_API PARLAT_RECORD_FIXTURES
Rscript --vanilla -e 'devtools::test(stop_on_failure = TRUE)'
Rscript --vanilla -e 'urlchecker::url_check()'
Rscript --vanilla -e 'pkgdown::check_pkgdown()'
R CMD build .
version=$(Rscript --vanilla -e 'cat(read.dcf("DESCRIPTION")[1, "Version"])')
archive="ParlAT_${version}.tar.gz"
wc -c "$archive"
tar -tzf "$archive" | LC_ALL=C awk 'length($0) > 100'
R CMD check --as-cran "$archive"
```

- [x] **HTML manual validation.** On 17 December, [HTML Tidy](https://www.html-tidy.org/)
  5.8.0 found no issues in the 22 help topics at `97ad4f7`. The full local
  check reported `checking HTML version of manual ... OK`. Tidy was
  installed in a temporary directory for this run. Ensure `tidy -v` works
  in the release environment before repeating the check.
- [x] [GitHub Actions run 121](https://github.com/werkstattcodes/ParlAT/actions/runs/49933371438)
  passed all five jobs at `97ad4f7` on 17 December. R 4.6.2 passed on
  Ubuntu, Windows and macOS. Ubuntu also passed on R 4.5.3 and R-devel
  r91103. Each package check reported `Status: OK`. The additional Ubuntu
  R-release step verified the five samples and ran the full recordings
  with 1,635 expectations passed and 14 skipped. The workflow skips manual
  validation, which is covered by the local check.
- [x] **Release candidate checks (17 December).** All five jobs in
  [GitHub Actions](https://github.com/werkstattcodes/ParlAT/actions/runs/49957489844)
  passed at `a7d71e9`. Each package check reported `Status: OK` with
  1,635 expectations passed, 14 skips and no errors, warnings or NOTEs.
  The test suite took 83 seconds on Windows, 79 on macOS and 82 on Ubuntu
  with R 4.6.2. On Ubuntu it took 64 seconds with R 4.5.3 and 80 seconds
  with R-devel r91103. The additional Ubuntu R-release run with full
  fixtures also passed 1,635 expectations with 14 skips.
- [x] **Review local results.** Both manuals, installed vignettes and
  extended examples passed review. The draft `cran-comments.md` records
  the platform results and explains the sole local NOTE.
- [x] **Live API integration (17 December).** At `b060e6c`, the full suite
  with `PARLAT_LIVE_API=true` and recording disabled passed 1,705
  expectations in 459 seconds with no failures or warnings. The only skip
  was the duplicate-row assertion for the `get_items()` education search
  across multiple periods. The live test verified a nonempty data frame.
  The offline suite checks uniqueness because live results can vary.
- [x] **Package name (17 December).** A case-insensitive search for
  `ParlAT` found no match in the current CRAN index, the CRAN archive
  or Bioconductor 3.24 and 3.25 software, annotation, experiment and
  workflow indexes. Recheck if submission is delayed.
- [x] **Posit follow-up (17 December).** The README now identifies ParlAT
  as active. All 21 request sites use the package website in a shared
  user agent. The live index probe returned 2,529 items. The submission
  comments point to the consultation vignette and its worked example.
- [ ] Repeat the CI matrix and full live suite after the user agent change.
  Update the platform results in `cran-comments.md` before submission.
- [x] **Tested archive.** `ParlAT_0.2.0.tar.gz` lists Roland Schmidt
  as maintainer and GPL-3 as the licence. Its SHA-256 digest is
  `b28042ac604b0b7646dafeef9776eda1ce2644819dbfb30f975d38aa7ee1c367`.
- [ ] Confirm that the maintainer can receive CRAN mail at the address
  in DESCRIPTION and approves release under the reviewed terms.
- [ ] Upload the tested tarball via the
  [CRAN submission form](https://cran.r-project.org/submit.html), confirm
  by email and retain reviewer correspondence. After acceptance, tag the
  released commit, publish the GitHub release and refresh pkgdown.

## 4. Known issues and release follow-up

The following items need separate triage. An open GitHub issue alone does
not determine CRAN readiness. Issue states were reviewed on 16 December 2026.

| Status | Evidence and next step |
| --- | --- |
| Fixed on this branch | [#49](https://github.com/werkstattcodes/ParlAT/issues/49) and [#50](https://github.com/werkstattcodes/ParlAT/issues/50) remain open on GitHub. Commit `e5bf9ca` preserves embedded commas and parses EuroVoc arrays. The [regression test](../tests/testthat/test-get_items.R#L538) passed. Confirm the fix reaches the release branch before closing. |
| Verify retries | [#36](https://github.com/werkstattcodes/ParlAT/issues/36) predates `6e24c71`. Request builders now use retries, including the shared request for subsequent plenary pages. Simulate a transient 5xx and an exhausted retry budget before closing. |
| Fixed locally, 16 December | [XXVIII/BI/24](https://www.parlament.gv.at/gegenstand/XXVIII/BI/24) gained 15 speeches after the fixture was recorded. This caused the only failure in the earlier full live run. [The updated test](../tests/testthat/test-get_item_details.R#L318) keeps the missing-column assertion for the original fixture and checks the structure of live speeches when present. The focused rerun passed 96 mocked and 99 live expectations without warnings or skips. [#44](https://github.com/werkstattcodes/ParlAT/issues/44) tracks the separate scheduled run on `master`. |
| Warning added locally, 16 December | [#41](https://github.com/werkstattcodes/ParlAT/issues/41) reports truncated results for `get_participation(item = "SN")`. Mocked tests verified no warning at 99,999 rows and a warning at 100,000 with all returned rows preserved. The function does not fetch additional rows automatically. The progress bar requested in the issue remains open. |
| Open date issues | [#25](https://github.com/werkstattcodes/ParlAT/issues/25) covers overlapping GP5–14 boundaries. `get_mps(institution = "NR", date = "08.11.1949")` can return 330 MPs across two periods. Query the next day for the incoming period. [#32](https://github.com/werkstattcodes/ParlAT/issues/32) requests ISO dates. The documented format remains DD.MM.YYYY. |
| Fixed locally, 16 December | Five Word-generated inquiry committee lists in [XXIII](https://www.parlament.gv.at/dokument/XXIII/A-USA/3/00235/MIT_00235.html) and [XXIV](https://www.parlament.gv.at/dokument/XXIV/A-USA/3/00314/MITUA_00314.html) used legacy person links and a separate officer table. The parser recovered 83 memberships and 39 officer roles across those lists. All 56 distinct profile IDs resolved. Replaying all 101 available membership documents for XX–XXVIII preserved the other 96 results exactly. The live committee suite passed 212 expectations without warnings. The full mocked suite passed 1,632 with 14 skips. |
| Verify README coverage | On 16 December the unbounded README calls returned 8,563 rows for `BNR`, 28 for `MTEU`, 75 for `MT-BR` and 18 for `S-BR`. Only `SBPL-BR` returned zero. Check the dataset mapping against `SB-BR` before changing it. These counts are observations, not test expectations. |
| Deferred | The title-removal heuristic in `aux_clean_person_name()` can damage McDonald and McGrath. Add regression cases before changing it. Keep the experimental inquiry/response helper internal pending header and empty-result review. |

### Check environment and historical decisions

- The transcript export test in [test-url-outputs.R](../tests/testthat/test-url-outputs.R#L177)
  replaces the PDF downloader locally. Its “Downloading 149 PDFs” message
  counts attempted exports. The test passed with networking
  disabled. Keep the mock in place.
- Use a clean export for reproducible checks. On Windows this also avoids
  deep OneDrive and Git paths. Exclude the development `.Rprofile` from
  staging if it activates an unavailable renv library. On 16 December the
  clean export tried to download renv during installation for the vignette
  build. Setting `R_PROFILE_USER=/dev/null` and
  `RENV_CONFIG_AUTOLOADER_ENABLED=FALSE` allowed the offline build to pass.
  Use a working UTF-8 locale and add Quarto's bundled Pandoc to PATH
  when necessary.
- Inspect consultation snapshot diffs after tests. Line endings and final
  blank lines have changed on Windows. Do not mix incidental snapshot
  rewrites into release commits.
- The [0.1.0 GitHub release](https://github.com/werkstattcodes/ParlAT/releases/tag/v0.1.0)
  resolved earlier empty-schema, committee parsing, retry, event tibble and
  echo-URL issues. Preserve typed zero-row results and list-columns when
  reducing fixtures. Historical decisions remain in Git at `e5bf9ca`.
