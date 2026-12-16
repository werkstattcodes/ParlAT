
<!-- README.md is generated from README.Rmd. Please edit that file -->

# ParlAT: Accessing Open Data of the Austrian Parliament

<!-- badges: start -->

[![Project Status: WIP – Initial development is in progress, but there
has not yet been a stable, usable release suitable for the
public..](https://www.repostatus.org/badges/latest/wip.svg)](https://www.repostatus.org/#wip)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html)
[![R-CMD-check](https://github.com/werkstattcodes/ParlAT/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/werkstattcodes/ParlAT/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/werkstattcodes/ParlAT/graph/badge.svg)](https://app.codecov.io/gh/werkstattcodes/ParlAT)
<!-- badges: end -->

The ParlAT package seeks to provide an easy way for R users to access
the Open Data offered by the Austrian Parliament. By leveraging the
Parliament’s API, it allows users to retrieve data on a wide range of
issues such as legislative proposals, committee reports, details on MPs
and their mandates, or parliamentary meetings. The package is designed
to provide a consistent interface for accessing different datasets. For
an introductory overview and some examples, please see the “Get started”
section. For details, consult the functions’ documentation under
“References”.

Please note that the package is **in a development stage**. So until it
has reached a mature state, upcoming changes may break existing code. If
you encounter any bug etc., you are welcome to file a pertaining issue
at the package’s
<a href="https://github.com/werkstattcodes/ParlAT/issues"
target="_blank">github repo</a>.

Also note that neither the package nor its author is affiliated to the
Austrian Parliament.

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

## The Open Data Offer of the Austrian Parliament

The Open Data offer of the Austrian Parliament comprises <a
href="https://www.parlament.gv.at/recherchieren/open-data/daten-und-lizenz/index.html"
target="_blank">25 datasets</a> which are made available - with some
exceptions - under a CC BY 4.0 license. These datasets are accessible
via the search interface of the Austrian Parliament website as well as
by directly querying the Parliament’s API. ParlAT seeks to facilitate
accessing the latter.

Mirroring the structure of the API, some of ParlAT’s functions cover
more than one dataset. Other functions are specific to a single dataset.
In addition, ParlAT offers several additional utility functions which
either render the raw output provided by Parliament’s API more amenable
for further processing or return results which are likely to be of
interest for the user but are not directly returned by the API (see
[references](https://werkstattcodes.github.io/ParlAT/reference/index.html)
for details).

### Datasets and pertaining functions by ParlAT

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
| Aktuelle Beiligungen (Current calls for public participation) | `get_participation(active="J")` |
| Bürgerinitiativen (Citizen Initiatives) | `get_items(item="BI")` |
| Petitionen (Petitions) | `get_items(item="PET")` |
| Stenographisches Protokolle (Meeting transcripts) | `get_transcripts()` |
| Plenarsitzungen (Plenary meetings) | `get_plenary_meetings(institution="NR", legis_period=27)` |
| Parlamentarier seit 1918 (MPs since 1918) | `get_mps()` |
| Aktuelle Abg. z NR (Current members of National Council) | `get_mps_current(institution="NR")` |
| Aktuelle Abg. z BR (Current members of Federal Council) | `get_mps_current(institution="BR")` |
| Parlamentskorrespondenz (Corrspondance) | not yet implemented |
| Termine (Events) | `get_events()` |
| Ausschüsse (Committees) | `get_committees(institution="NR", legis_period=27)` |
| Ausschussmitgliedschaften (Committee membership) | `get_mps_details(pad_intern=145, detail_type="committees")` |
| Schriftliche Anfragen NR (Written questions National Council) | `get_items(item="J_JPR_M", institution="NR")` |
| Schriftliche Anfragen BR (Written questions Federal Council) | `get_items(item="J_JPR_M", institution="BR", type_doc="JMIN-BR")` |
| Stellungnahmen im EU-Hauptausschusses (Statements of the EU Main Committee) | `get_items(item="EU", type_eu_submission="S", institution="NR")` |
| Mitteilungen des EU-Unterausschusses (Communications of the EU Subcommittee) | `get_items(item="EU", type_eu_submission="MTEU", institution="NR")` |
| Stellungnahmen des Ständigen Unterausschusses des Hauptausschusses (Statements of the Permanent Subcommittee of the Main Committee) | not yet implemented |
| Begründete Stellungnahmen des EU-Ausschusses (Reasoned Opinions of the EU Committee) | `get_items(item="EU", type_eu_submission="SBPL-BR", institution="BR")` |
| Mitteilungen des EU-Ausschusses BR (Communications of the EU Committee - Federal Council) | `get_items(item="EU", type_eu_submission="MT-BR", institution="BR")` |
| Stellungnahmen des EU-Ausschusses BR (Statements of the EU Committee Federal Council) | `get_items(item="EU", type_eu_submission="S-BR", institution="BR")` |

<!--  -->
