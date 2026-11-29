# Get Participation Data from Austrian Parliament

This function retrieves participation data from the Austrian
Parliament's API based on various filter criteria. For the pertaining
website by the Austrian Parliament see
[here](https://www.parlament.gv.at/beteiligen/stellung-nehmen/?FP_143SNFLAG=J).  
Once a legislative initiative, citizens' initiative, or petition has
been submitted to Parliament, pertaining statements expressing the
author's opinion regarding the pending issue can be submitted. This
allows the author to express his/her opinion and participate in the
parliamentary process. For ministerial drafts, statements can be
submitted during the pre-parliamentary process. Furthermore, statements
of other authors can be supported.

## Usage

``` r
get_participation(
  topic = NULL,
  legis_period = NULL,
  active = NULL,
  item = NULL,
  initiative_type = NULL,
  statement_type = NULL
)
```

## Arguments

- topic:

  (*Themen*) Character vector. Optional. Specifies the topic(s) of
  interest. See details for valid values.

- legis_period:

  (*Gesetzgebungsperiode*) Character vector. Optional. Specifies the
  legislative period(s).

- active:

  (*Aktuelle Beteiligung*) Character. Optional. If "J", only includes
  current participations.

- item:

  (*Gegenstand*) Character vector. Optional. Specifies the type of
  review. See details for valid values.

- initiative_type:

  (*Art der Gesetzesinitiative*) Optional character vector. Only if
  item="RGES" (Gesetzesinitiativen/Legislative Initiatives). Specifies
  the type of legislative initiative. See details for valid values.

- statement_type:

  (*Art der Stellungnahme*) Optional character vector. Only if item="SN"
  (Stellungnahmen/Statements). Specifies the type of statement. See
  details for valid values.

## Value

A tibble containing the participation data with the following columns:

- `legis_period`: Legislative period

- `date`: Date of the participation item (Date class)

- `active`: Indicates if current participation is possible

- `item_id`: Item identifier

- `item_code`: Item type code

- `item`: Description of the item type

- `title`: Title of the participation item

- `type_doc`: Document type

- `topic`: Topic(s) associated with the item

- `item_url`: URL to the item on the Parliament website

- `statements`: Number of statements submitted

- `support`: Number of supporters

- `ministry`: Responsible ministry

Returns a zero-row tibble with the documented columns if no results are
found.

## Details

This function sends a request to the Austrian Parliament's API to
retrieve participation data based on the provided filter criteria. It
performs input validation for each parameter and constructs the API
request accordingly.

**Valid values for `topic`:**

- "Arbeit" (Labor)

- "Außenpolitik" (Foreign Policy)

- "Bildung" (Education)

- "Budget und Finanzen" (Budget and Finance)

- "Europäische Union" (European Union)

- "Familie und Generationen" (Family and Generations)

- "Frauen und Gleichbehandlung" (Women and Equal Treatment)

- "Gesundheit und Ernährung" (Health and Nutrition)

- "Information und Medien" (Information and Media)

- "Inneres und Recht" (Interior and Justice)

- "Innovation, Technologie und Forschung" (Innovation, Technology and
  Research)

- "Klima, Umwelt und Energie" (Climate, Environment and Energy)

- "Kultur" (Culture)

- "Land- und Forstwirtschaft" (Agriculture and Forestry)

- "Landesverteidigung" (National Defense)

- "Parlament und Demokratie" (Parliament and Democracy)

- "Soziales" (Social Affairs)

- "Sport" (Sports)

- "Verkehr und Infrastruktur" (Transport and Infrastructure)

- "Wirtschaft" (Economy)

Setting `topic = NULL` returns values for all topics listed above.

**Valid values for `item`:**

- "RGES" (Gesetzesinitiativen / Legislative Initiatives)

- "ME" (Ministerialentwürfe / Ministerial Drafts)

- "BI" (Bürgerinitiativen / Citizens' Initiatives)

- "PET" (Petitionen / Petitions)

- "SN" (Stellungnahmen / Statements) Setting `item = NULL` returns
  values for all review types listed above.

**Valid values for `initiative_type`** (Only if item=="RGES"):

- "A" (Gesetzesanträge von Abgeordneten / Legislative Motions by
  Members)

- "BUA" (Gesetzesanträge von Ausschüssen / Legislative Motions by
  Committees)

- "RV" (Regierungsvorlagen / Government Bills)

Setting `initiative_type = NULL` returns values for all initiative types
listed above.

**Valid values for `statement_type`** (Only if item=="SN"):

- "SNME" (Stellungnahme Ministerialentwurf / Statement on Ministerial
  Draft)

- "SN" (Stellungnahme Gesetzesinitiative / Statement on Legislative
  Initiative)

- "SPET" (Stellungnahme zur Petition / Statement on Petition)

- "SPET-BR" (Stellungnahme zur Petition Bundesrat / Statement on
  Petition Federal Council)

- "SBI" (Stellungnahme Bürgerinitiative / Statement on Citizens'
  Initiative)

Setting `statement_type = NULL` returns values for all statement types
listed above.

## Examples

``` r
# \donttest{
# Get participation data for the topic "Bildung"
result <- get_participation(topic = "Bildung")
dplyr::glimpse(result)
#> Rows: 15,773
#> Columns: 11
#> $ legis_period <chr> "XXVIII", "XXVIII", "XXVIII", "XXVIII", "XXVIII", "XXVIII…
#> $ date         <date> 2026-10-23, 2026-10-07, 2026-02-16, 2026-11-03, 2026-10-…
#> $ active       <chr> "N", "N", "J", "N", "N", "N", "N", "J", "J", "J", "N", "N…
#> $ item_id      <chr> "152/ME", "140/ME", "32/BI", "22/SN-140/ME", "20/SN-143/M…
#> $ item_code    <chr> "ME", "ME", "BI", "SNME", "SNME", "SNME", "SNME", "BI", "…
#> $ item         <chr> "Ministerialentwurf", "Ministerialentwurf", "Bürgerinitia…
#> $ title        <chr> "Integrationspflichten-Gesetz (152/ME)", "Schulorganisati…
#> $ topic        <chr> "[\"Arbeit\",\"Bildung\",\"Inneres und Recht\"]", "[\"Bil…
#> $ item_url     <chr> "/gegenstand/XXVIII/ME/152", "/gegenstand/XXVIII/ME/140",…
#> $ statements   <chr> "54", "31", "61", "0", "0", "0", "0", "0", "0", "0", "0",…
#> $ ministry     <chr> "BMEIF", "BMB", NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, "…

# Get participation data for multiple topics and legislative periods
result <- get_participation(
  topic = c("Arbeit", "Soziales"),
  legis_period = c("27", "26"),
  item = "RGES"
)
dplyr::glimpse(result)
#> Rows: 467
#> Columns: 11
#> $ legis_period <chr> "XXVII", "XXVII", "XXVII", "XXVII", "XXVII", "XXVII", "XX…
#> $ date         <date> 2021-03-18, 2021-02-22, 2021-06-10, 2020-09-21, 2021-05-…
#> $ active       <chr> "N", "N", "N", "N", "N", "N", "N", "N", "N", "N", "N", "N…
#> $ item_id      <chr> "737 d.B.", "674 d.B.", "890 d.B.", "371 d.B.", "814 d.B.…
#> $ item_code    <chr> "I", "I", "I", "I", "I", "I", "I", "I", "I", "A", "A", "A…
#> $ item         <chr> "Gesetzesinitiative", "Gesetzesinitiative", "Gesetzesinit…
#> $ title        <chr> "Allgemeines Sozialversicherungsgesetz, Änderung (737 d.B…
#> $ topic        <chr> "[\"Soziales\"]", "[\"Gesundheit und Ernährung\",\"Sozial…
#> $ item_url     <chr> "/gegenstand/XXVII/I/737", "/gegenstand/XXVII/I/674", "/g…
#> $ statements   <chr> "0", "0", "0", "0", "0", "0", "0", "0", "1", "3", "0", "0…
#> $ ministry     <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…

# Get participation data on all ministerial drafts for legislative periods 26 and 27
result <- get_participation(
  legis_period = c(26, 27),
  item = "ME"
)
dplyr::glimpse(result)
#> Rows: 516
#> Columns: 11
#> $ legis_period <chr> "XXVII", "XXVII", "XXVII", "XXVII", "XXVII", "XXVII", "XX…
#> $ date         <date> 2022-05-31, 2022-05-06, 2020-03-04, 2020-06-09, 2022-02-…
#> $ active       <chr> "N", "N", "N", "N", "N", "N", "N", "N", "N", "N", "N", "N…
#> $ item_id      <chr> "206/ME", "201/ME", "16/ME", "27/ME", "182/ME", "36/ME", …
#> $ item_code    <chr> "ME", "ME", "ME", "ME", "ME", "ME", "ME", "ME", "ME", "ME…
#> $ item         <chr> "Ministerialentwurf", "Ministerialentwurf", "Ministeriale…
#> $ title        <chr> "Pflegeausbildungs-Zweckzuschussgesetz – PAusbZG (206/ME)…
#> $ topic        <chr> "[\"Arbeit\",\"Gesundheit und Ernährung\",\"Inneres und R…
#> $ item_url     <chr> "/gegenstand/XXVII/ME/206", "/gegenstand/XXVII/ME/201", "…
#> $ statements   <chr> "39", "12", "11", "24", "35", "20", "264", "89", "12", "1…
#> $ ministry     <chr> "BMSGPK", "BMDW", "BMBWF", "BMSGPK", "BMA", "BMAFJ", "BMI…

# Get all ministerial drafts (Ministervorlagen) from legislative period 28
# and their number of submitted statements
get_participation(item = "ME", legis_period = 28) |>
  dplyr::select(
    legis_period, date, item_id, item, title, statements
  )
#> # A tibble: 165 × 6
#>    legis_period date       item_id item               title           statements
#>    <chr>        <date>     <chr>   <chr>              <chr>           <chr>     
#>  1 XXVIII       2026-09-21 137/ME  Ministerialentwurf Klimagesetz – … 408       
#>  2 XXVIII       2026-09-21 138/ME  Ministerialentwurf Umweltverträgl… 126       
#>  3 XXVIII       2026-07-27 132/ME  Ministerialentwurf Audiovisuelle … 244       
#>  4 XXVIII       2026-10-23 150/ME  Ministerialentwurf Sozialhilfe-Gr… 73        
#>  5 XXVIII       2026-10-07 141/ME  Ministerialentwurf Zivildienstges… 88        
#>  6 XXVIII       2026-10-23 152/ME  Ministerialentwurf Integrationspf… 54        
#>  7 XXVIII       2026-10-30 157/ME  Ministerialentwurf Einkommensteue… 52        
#>  8 XXVIII       2026-10-07 142/ME  Ministerialentwurf Wehrdienstrefo… 49        
#>  9 XXVIII       2026-11-19 165/ME  Ministerialentwurf Erneuerbaren-A… 39        
#> 10 XXVIII       2026-11-04 158/ME  Ministerialentwurf Apothekengeset… 38        
#> # ℹ 155 more rows

# Get statements submitted on ministerial drafts
result <- get_participation(
  item = "SN",
  statement_type = "SNME"
)
dplyr::glimpse(result)
#> Rows: 100,000
#> Columns: 11
#> $ legis_period <chr> "XXVIII", "XXVIII", "XXVIII", "XXVIII", "XXVIII", "XXVIII…
#> $ date         <date> 2026-10-14, 2025-10-18, 2026-10-27, 2026-10-29, 2026-10-…
#> $ active       <chr> "N", "N", "N", "N", "N", "N", "N", "N", "N", "N", "N", "N…
#> $ item_id      <chr> "193/SN-137/ME", "319/SN-44/ME", "269/SN-137/ME", "331/SN…
#> $ item_code    <chr> "SNME", "SNME", "SNME", "SNME", "SNME", "SNME", "SNME", "…
#> $ item         <chr> "Stellungnahme", "Stellungnahme", "Stellungnahme", "Stell…
#> $ title        <chr> "Klimagesetz – KliG (193/SN-137/ME)", "Bundesgesetz zur S…
#> $ topic        <chr> "[\"Klima, Umwelt und Energie\",\"Wirtschaft\"]", NA, "[\…
#> $ item_url     <chr> "/gegenstand/XXVIII/SNME/6454", "/gegenstand/XXVIII/SNME/…
#> $ statements   <chr> "0", "0", "0", "0", "0", "0", "0", "0", "0", "0", "0", "0…
#> $ ministry     <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…

# Get participation data on legislative initiatives with specific initiative type
result <- get_participation(
  item = "RGES",
  initiative_type = "RV"
)
dplyr::glimpse(result)
#> Rows: 7,835
#> Columns: 11
#> $ legis_period <chr> "XXVIII", "XXVIII", "XXVIII", "XXVIII", "XXVIII", "XXVIII…
#> $ date         <date> 2026-11-18, 2026-11-11, 2026-11-18, 2026-11-17, 2026-11-…
#> $ active       <chr> "J", "J", "J", "J", "J", "J", "J", "J", "N", "J", "N", "N…
#> $ item_id      <chr> "734 d.B.", "711 d.B.", "737 d.B.", "723 d.B.", "721 d.B.…
#> $ item_code    <chr> "I", "I", "I", "I", "I", "I", "I", "I", "I", "I", "I", "I…
#> $ item         <chr> "Gesetzesinitiative", "Gesetzesinitiative", "Gesetzesinit…
#> $ title        <chr> "Sozialhilfe-Grundsatzgesetz, Sozialhilfe-Statistikgesetz…
#> $ topic        <chr> "[\"Innovation, Technologie und Forschung\",\"Soziales\"]…
#> $ item_url     <chr> "/gegenstand/XXVIII/I/734", "/gegenstand/XXVIII/I/711", "…
#> $ statements   <chr> "3", "3", "2", "2", "2", "1", "1", "1", "1", "1", "0", "0…
#> $ ministry     <chr> "BMASGPK", "BMJ", "BKA", "BMF", "BMJ", "BMWET", "BMJ", "B…
# }
```
