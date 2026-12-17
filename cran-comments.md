## First CRAN submission

ParlAT 0.2.0 is the first submission of this package to CRAN. Earlier
versions were released on GitHub. ParlAT retrieves and organizes data
from the Austrian Parliament.

## Checks

The 0.2.0 source package and both vignettes built offline on Ubuntu
with R 4.6.2.

For the earlier development build (0.1.1.9000, commit 97ad4f7),
R CMD check --as-cran on Ubuntu with R 4.6.2 reported 0 errors,
0 warnings and 1 NOTE. The incoming
feasibility NOTE identified a new submission, the development version
and a redundant licence file. Version 0.2.0 declares GPL-3 directly and
removes that file.

The development build also passed checks on Windows and macOS with
R 4.6.2 and on Ubuntu with R 4.5.3, R 4.6.2 and R-devel (r91103).

## External services and data

Default tests use recorded and synthetic responses. Vignettes build
offline. The installed COPYRIGHTS file describes the source data,
attribution and changes made to the fixtures and charts.

The two optional argument analysis functions use ellmer to call a
user-selected language model. Their examples are marked with `\dontrun{}`
because they require provider credentials and may incur charges.
