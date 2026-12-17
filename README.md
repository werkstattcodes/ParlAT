
<!-- README.md is generated from README.Rmd. Please edit that file -->

# ParlAT: Accessing Open Data of the Austrian Parliament

<!-- badges: start -->

[![Project Status: WIP – Initial development is in progress, but there
has not yet been a stable, usable release suitable for the
public.](https://www.repostatus.org/badges/latest/wip.svg)](https://www.repostatus.org/#wip)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html)
[![R-CMD-check](https://github.com/werkstattcodes/ParlAT/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/werkstattcodes/ParlAT/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/werkstattcodes/ParlAT/graph/badge.svg)](https://app.codecov.io/gh/werkstattcodes/ParlAT)
<!-- badges: end -->

ParlAT gives R users access to open data from the Austrian Parliament.
Use it to find legislative proposals, committee reports, parliamentary
meetings, and information about MPs and their mandates. See the “Get
started” guide for examples and the function reference for available
filters.

ParlAT is **under development**. Updates may break existing code. Please
[report bugs on
GitHub](https://github.com/werkstattcodes/ParlAT/issues). Neither ParlAT
nor its author is affiliated with the Austrian Parliament.

## Installation

Install the default branch or the development version with
[pak](https://pak.r-lib.org/).

``` r
pak::pak("werkstattcodes/ParlAT")
pak::pak("werkstattcodes/ParlAT@dev-0.2.0")
```

Once ParlAT is available on CRAN, you can install it with:

``` r
install.packages("ParlAT")
```

## Open data from the Austrian Parliament

ParlAT queries the same API that powers Parliament’s search interface.
Check Parliament’s [dataset descriptions and licensing
terms](https://www.parlament.gv.at/recherchieren/open-data/daten-und-lizenz/index.html)
before reusing the data. Terms vary by dataset and field.

The test fixtures and vignette charts use open data from the Austrian
Parliament (Parlamentsdirektion) under [CC BY
4.0](https://creativecommons.org/licenses/by/4.0/). ParlAT samples and
edits responses, substitutes synthetic examples and aggregates data for
charts. See `system.file("COPYRIGHTS", package = "ParlAT")` for the data
sources and changes.

### Datasets and functions

The table maps Parliament datasets to example calls. See the [function
reference](https://werkstattcodes.github.io/ParlAT/reference/index.html)
for additional filters.

| Dataset | ParlAT Function |
|----|----|
| Anträge (Motions) | `get_items(item="ANTR")` |
| Ausschussberichte (Committee reports) | `get_items(item="AUB")` |
| Beschlüsse (Decisions) | `get_items(item="BNR")` |
| Gesetzesanträge des Bundesrates (Legislative Proposals of the Federal Council) | `get_items(item="GABR")` |
| Regierungsvorlagen (Government Bills) | `get_items(item="RV")` |
| Aktuelle Beteiligungen (Current calls for public participation) | `get_participation(active="J")` |
| Bürgerinitiativen (Citizen Initiatives) | `get_items(item="BI")` |
| Petitionen (Petitions) | `get_items(item="PET")` |
| Stenographische Protokolle (Meeting transcripts) | `get_transcripts()` |
| Plenarsitzungen (Plenary meetings) | `get_plenary_meetings(institution="NR", legis_period=27)` |
| Parlamentarier seit 1918 (MPs since 1918) | `get_mps()` |
| Aktuelle Abg. z NR (Current members of the National Council) | `get_mps_current(institution="NR")` |
| Aktuelle Abg. z BR (Current members of the Federal Council) | `get_mps_current(institution="BR")` |
| Parlamentskorrespondenz (Parliamentary correspondence) | not yet implemented |
| Termine (Events) | `get_events()` |
| Ausschüsse (Committees) | `get_committees(institution="NR", legis_period=27)` |
| Ausschussmitgliedschaften (Committee membership) | `get_mps_details(pad_intern=145, detail_type="committees")` |
| Schriftliche Anfragen NR (Written questions in the National Council) | `get_items(item="J_JPR_M", institution="NR")` |
| Schriftliche Anfragen BR (Written questions in the Federal Council) | `get_items(item="J_JPR_M", institution="BR", type_doc="JMIN-BR")` |
| Stellungnahmen des EU-Hauptausschusses (Statements of the EU Main Committee) | `get_items(item="EU", type_eu_submission="S", institution="NR")` |
| Mitteilungen des EU-Unterausschusses (Communications of the EU Subcommittee) | `get_items(item="EU", type_eu_submission="MTEU", institution="NR")` |
| Stellungnahmen des Ständigen Unterausschusses des Hauptausschusses (Statements of the Permanent Subcommittee of the Main Committee) | not yet implemented |
| Begründete Stellungnahmen des EU-Ausschusses (Reasoned Opinions of the EU Committee) | `get_items(item="EU", type_eu_submission="SBPL-BR", institution="BR")` |
| Mitteilungen des EU-Ausschusses BR (Communications of the EU Committee - Federal Council) | `get_items(item="EU", type_eu_submission="MT-BR", institution="BR")` |
| Stellungnahmen des EU-Ausschusses BR (Statements of the EU Committee Federal Council) | `get_items(item="EU", type_eu_submission="S-BR", institution="BR")` |

<!--  -->
