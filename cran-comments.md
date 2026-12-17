## First CRAN submission

ParlAT 0.2.0 is the first submission of this package to CRAN. Earlier
versions were released on GitHub. ParlAT retrieves and organizes data
from the Austrian Parliament.

## R CMD check results

On Ubuntu 26.04 with R 4.6.2, `R CMD check --as-cran` reported
0 errors, 0 warnings and 1 NOTE. The only NOTE was “New submission”
during the incoming feasibility check.

Before the README and user agent updates, GitHub Actions reported
`Status: OK` for all five package checks on
R 4.6.2 (Windows, macOS and Ubuntu), R 4.5.3 (Ubuntu) and R-devel
(r91103, Ubuntu). Each passed 1,635 expectations with 14 skips.

Both vignettes built offline. The PDF and HTML manuals passed, as did
the extended examples with `--run-donttest`.

## Method references

ParlAT retrieves and organizes parliamentary records. The optional
argument analysis workflow is described in the consultation vignette,
which links to the [worked example](https://werk.statt.codes/posts/2026-09-17-Prosecutor-Submission/)
that informed the workflow. The user selects the language model.

## External services and data

Default tests use recorded and synthetic responses. Vignettes build
offline. The installed COPYRIGHTS file describes the source data,
attribution and changes made to the fixtures and charts.

The two optional argument analysis functions use ellmer to call a
user-selected language model. Their examples are marked with `\dontrun{}`
because they require provider credentials and may incur charges.
