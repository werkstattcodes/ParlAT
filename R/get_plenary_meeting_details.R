#' @title Get Details of a Plenary Meeting
#'
#' @description
#' Retrieves detailed information about a specific plenary meeting from the
#' Austrian Parliament website. The function scrapes the embedded JavaScript
#' data from the meeting's detail page.
#'
#' Supply either `url` **or** the combination of `institution`,
#' `legis_period`, and `meeting_number` — not both.
#'
#' @param url Character or NULL. URL of the plenary meeting page on
#'   `parlament.gv.at`. Can be an absolute URL (with or without a
#'   `?selectedStage=` query parameter) or a relative path. The
#'   `selectedStage` parameter is ignored when fetching data — both
#'   `selectedStage=100` and `selectedStage=110` return the same embedded
#'   dataset. Mutually exclusive with `institution`, `legis_period`, and
#'   `meeting_number`.
#' @param institution Character or NULL. Parliamentary chamber: `"NR"`
#'   (Nationalrat) or `"BR"` (Bundesrat). Mutually exclusive with `url`.
#' @param legis_period Character, numeric, or NULL. Legislative period.
#'   Accepts numeric (`28`), Arabic character (`"28"`), or Roman numeral
#'   (`"XXVIII"`) formats. Mutually exclusive with `url`.
#' @param meeting_number Character, numeric, or NULL. Meeting number within
#'   the legislative period (e.g. `50` or `"50"`). Mutually exclusive with
#'   `url`.
#' @param details_on Character or NULL. Specifies which part of the meeting
#'   data to return. If `NULL` (default), returns a 1-row tibble with meeting
#'   metadata. Use `"speakers"` to return a multi-row tibble with one row per
#'   speech, including timing information. Use `"decisions"` to return a
#'   multi-row tibble with one row per agenda item (TOP). Use `"timeline"` to
#'   return a multi-row tibble with one row per Sitzungsverlauf event.
#' @param echo Logical. If `TRUE`, prints the URL being fetched and the number
#'   of rows returned. Default is `FALSE`.
#'
#' @return A tibble. The structure depends on `details_on`. For short
#'   constitutive sessions (e.g. committee-election meetings) that had no
#'   debates, the `"speakers"`, `"decisions"`, and `"timeline"` modes may
#'   return a 0-row tibble with the documented columns.
#'
#' If `details_on = NULL` (default):
#' - `meeting_url` (character): The URL used to fetch the data.
#' - `meeting_title` (character): Full title of the meeting.
#' - `meeting_citation` (character): Citation reference (e.g. `"50/NRSITZ"`).
#' - `legis_period` (character): Legislative period code (e.g. `"XXVIII"`).
#' - `meeting_type` (character): Meeting type label (e.g. `"Plenarsitzung"`).
#' - `meeting_type_short` (character): Short type code (e.g. `"NRSITZ"`).
#' - `meeting_nr` (integer): Meeting number within the legislative period.
#' - `date` (Date): Date of the meeting.
#' - `state` (character): Completion state (e.g. `"fertig"`).
#' - `start_time` (POSIXct): Start time of the meeting.
#' - `end_time` (POSIXct): End time of the meeting.
#'
#' If `details_on = "speakers"`:
#' - `meeting_url` (character): The URL used to fetch the data.
#' - `meeting_title` (character): Full title of the meeting.
#' - `meeting_citation` (character): Citation reference (e.g. `"50/NRSITZ"`).
#' - `legis_period` (character): Legislative period code (e.g. `"XXVIII"`).
#' - `meeting_type` (character): Meeting type label (e.g. `"Plenarsitzung"`).
#' - `debate_id` (integer): Internal debate identifier.
#' - `debate_type` (character): Debate type code (`"AS"`, `"ND"`, `"DA"`, `"SU"`).
#' - `debate_typetext` (character): Human-readable debate type label.
#' - `debate_text` (character): Full debate heading text.
#' - `debate_starttime` (character): Debate start time (ISO 8601 or time string).
#' - `debate_endtime` (character): Debate end time (time string).
#' - `debate_limit` (integer): Default per-speech time limit in minutes.
#' - `debate_state` (character): Debate completion state.
#' - `speech_nr` (integer): Sequential speech number within the debate.
#' - `speech_state` (character): Speech completion state.
#' - `speaker_name` (character): Speaker name with party abbreviation.
#' - `pad_intern` (integer): Internal person identifier.
#' - `wm_type` (character): Speech type abbreviation (`"wm"`, `"un"`, `"sr"`, etc.).
#' - `start_time` (character): Speech start time (HH:MM).
#' - `duration` (character): Actual speech duration (MM:SS).
#' - `speech_limit` (integer): Individual speech time limit in minutes.
#'
#' If `details_on = "decisions"`:
#' - `meeting_url` (character): The URL used to fetch the data.
#' - `meeting_title` (character): Full title of the meeting.
#' - `meeting_citation` (character): Citation reference (e.g. `"59/NRSITZ"`).
#' - `legis_period` (character): Legislative period code (e.g. `"XXVIII"`).
#' - `meeting_type` (character): Meeting type label (e.g. `"Plenarsitzung"`).
#' - `resolution_top` (character): Agenda item label (e.g. `"TOP 1"`).
#' - `resolution_title` (character): Agenda item title.
#' - `resolution_url` (character): Full URL to the main document.
#' - `resolution_citation` (character): Citation of the main document (e.g. `"319 d.B."`).
#'
#' If `details_on = "timeline"`:
#' - `meeting_url` (character): The URL used to fetch the data.
#' - `meeting_title` (character): Full title of the meeting.
#' - `meeting_citation` (character): Citation reference (e.g. `"59/NRSITZ"`).
#' - `legis_period` (character): Legislative period code (e.g. `"XXVIII"`).
#' - `meeting_type` (character): Meeting type label (e.g. `"Plenarsitzung"`).
#' - `stage_date` (character): Date of the event (`"DD.MM.YYYY"`), or `NA` for
#'   agenda-item rows. The Schriftführer row (no text) is excluded.
#' - `agenda_item` (character): Agenda item label (e.g. `"TOP 1"`) for TOP rows,
#'   or `NA` for dated rows.
#' - `stage_text` (character): Plain-text description of the event (HTML stripped).
#' - `statements` (list): For "Wortmeldungen in der Debatte" rows, a nested tibble
#'   with one row per speaker: `speaker_name` (character), `speaker_url` (character),
#'   `wm_type` (character, e.g. `"Pro"`, `"Contra"`), `protocol_ref` (character,
#'   e.g. `"RN/4"`), `protocol_url` (character). `NULL` for all other rows.
#' - `stage_fsth_url` (character): URL to the stenographic protocol reference, or `NA`.
#' - `stage_fsth_title` (character): Title of the stenographic protocol reference, or `NA`.
#'
#' @seealso
#' * [get_plenary_meetings()] for retrieving meeting URLs.
#'
#' @examples
#' \donttest{
#' # Via URL — meeting metadata (default)
#' result <- get_plenary_meeting_details(
#'   url = "https://www.parlament.gv.at/gegenstand/XXVIII/NRSITZ/50?selectedStage=100"
#' )
#' dplyr::glimpse(result)
#'
#' # Via structured arguments — numeric legis_period
#' result <- get_plenary_meeting_details(
#'   institution = "NR", legis_period = 28, meeting_number = 50
#' )
#' dplyr::glimpse(result)
#'
#' # Via structured arguments — Roman numeral legis_period, speakers mode
#' result <- get_plenary_meeting_details(
#'   institution = "NR", legis_period = "XXVIII", meeting_number = 50,
#'   details_on = "speakers", echo = TRUE
#' )
#' dplyr::glimpse(result)
#'
#' # Via URL — speaker list with timing information
#' result <- get_plenary_meeting_details(
#'   url = "https://www.parlament.gv.at/gegenstand/XXVIII/NRSITZ/50",
#'   details_on = "speakers"
#' )
#' dplyr::glimpse(result)
#' }
#'
#' @details
#' Top-level URL columns contain full URLs. URL values inside nested tables
#' and lists retain their previous format. Relative
#' Parliament paths are resolved against `https://www.parlament.gv.at/`;
#' existing absolute URLs (including external links) are preserved. Missing or
#' blank URLs in top-level columns are returned as `NA_character_`.
#'
#' @export
get_plenary_meeting_details <- function(
    url            = NULL,
    institution    = NULL,
    legis_period   = NULL,
    meeting_number = NULL,
    details_on     = NULL,
    echo           = FALSE
) {
    # VALIDATE INPUTS
    url_provided   <- !is.null(url)
    parts_provided <- !is.null(institution) || !is.null(legis_period) || !is.null(meeting_number)

    if (url_provided && parts_provided) {
        cli::cli_abort(
            "Provide either {.arg url} OR the combination of {.arg institution}, \\
             {.arg legis_period}, and {.arg meeting_number} -- not both."
        )
    }
    if (!url_provided && !parts_provided) {
        cli::cli_abort(
            "Supply either {.arg url} or all three of {.arg institution}, \\
             {.arg legis_period}, and {.arg meeting_number}."
        )
    }
    if (!url_provided && parts_provided) {
        if (is.null(institution) || is.null(legis_period) || is.null(meeting_number)) {
            cli::cli_abort(
                "{.arg institution}, {.arg legis_period}, and {.arg meeting_number} \\
                 must all be supplied together."
            )
        }
    }

    checkmate::assert_choice(details_on, choices = c("speakers", "decisions", "timeline"), null.ok = TRUE)
    checkmate::assert_flag(echo)

    # BUILD URL FROM PARTS or NORMALISE PROVIDED URL
    prefix <- "https://www.parlament.gv.at/"

    if (!url_provided) {
        checkmate::assert_choice(institution, choices = c("NR", "BR"))
        institution_code <- switch(institution, NR = "NRSITZ", BR = "BRSITZ")

        checkmate::assert_scalar(meeting_number)
        meeting_number_str <- as.character(meeting_number)
        path_prefix <- if (identical(institution, "BR")) {
            "BR"
        } else {
            aux_convert_legis_periods(as.character(legis_period), output = "roman")
        }

        url <- stringr::str_c(
            prefix, "gegenstand/",
            path_prefix, "/", institution_code, "/", meeting_number_str
        )
    } else {
        checkmate::assert_string(url)
        url <- .parlat_absolute_url(url)
    }

    if (isTRUE(echo)) {
        details_label <- if (is.null(details_on)) "NULL (meeting metadata)" else details_on
        cli::cli_inform("Fetching URL: {url}")
        cli::cli_inform("details_on: {details_label}")
    }

    # jsonlite simplifies the heterogeneous content array into a single
    # data frame with all keys merged across the 3 content items.
    # Row 1 = meeting metadata, row 2 = session info + debates, row 3 = progress.
    content <- .parlat_fetch_detail_json_text(url) |>
        .parlat_parse_detail_json() |>
        (\(x) x$data$content)()

    # RETURN DATA
    if (is.null(details_on)) {
        # MEETING METADATA — 1-row tibble
        # Scalar columns come from row 1; session info is a nested df (row 2).
        df_res <- tibble::tibble(
            meeting_url      = url,
            meeting_title    = content$title[1],
            meeting_citation = content$zitation[1],
            legis_period     = content$gp_code[1],
            meeting_type       = content$type[1],
            meeting_type_short = content$ityp[1],
            meeting_nr         = content$inr[1],
            date               = as.Date(
                stringr::str_extract(content$einlangen[1], "^[0-9-]+")
            ),
            state      = content$info$state[2],
            start_time = lubridate::ymd_hms(content$info$starttime[2]),
            end_time   = lubridate::ymd_hms(content$info$endtime[2])
        )
    } else if (details_on == "speakers") {
        # SPEAKERS — one row per speech across all debates.
        # past_debates is a list-column; element [[2]] is the data frame.
        # For sparse meetings (e.g. short constitutive sessions),
        # past_debates may be absent from the content entirely.
        past_debates <- if ("past_debates" %in% names(content)) {
            content$past_debates[[2]]
        } else {
            NULL
        }

        if (is.null(past_debates) || !is.data.frame(past_debates) || nrow(past_debates) == 0) {
            df_res <- tibble::tibble(
                meeting_url      = url,
                meeting_title    = content$title[1],
                meeting_citation = content$zitation[1],
                legis_period     = content$gp_code[1],
                meeting_type     = content$type[1],
                debate_id        = integer(0),
                debate_type      = character(0),
                debate_typetext  = character(0),
                debate_text      = character(0),
                debate_starttime = character(0),
                debate_endtime   = character(0),
                debate_limit     = integer(0),
                debate_state     = character(0),
                speech_nr        = integer(0),
                speech_state     = character(0),
                speaker_name     = character(0),
                pad_intern       = integer(0),
                wm_type          = character(0),
                start_time       = character(0),
                duration         = character(0),
                speech_limit     = integer(0)
            )
        } else {
        df_res <- purrr::map(
            seq_len(nrow(past_debates)),
            function(i) {
                # speeches is a list-column of character matrices (Nx10)
                speeches <- past_debates$speeches[[i]]

                if (!is.matrix(speeches) || nrow(speeches) == 0) {
                    return(NULL)
                }

                purrr::map(
                    seq_len(nrow(speeches)),
                    function(j) {
                        row <- speeches[j, ]
                        tibble::tibble(
                            debate_id        = past_debates$id[i],
                            debate_type      = past_debates$type[i],
                            debate_typetext  = stringr::str_trim(past_debates$typetext[i]),
                            debate_text      = past_debates$text[i],
                            debate_starttime = past_debates$starttime[i],
                            debate_endtime   = past_debates$endtime[i],
                            debate_limit     = past_debates$limit[i],
                            debate_state     = past_debates$state[i],
                            speech_nr    = as.integer(row[1]),
                            speech_state = row[2],
                            speaker_name = row[3],
                            pad_intern   = as.integer(row[4]),
                            wm_type      = row[6],
                            start_time   = row[7],
                            duration     = row[8],
                            speech_limit = as.integer(row[9])
                        )
                    }
                ) |>
                    purrr::list_rbind()
            }
        ) |>
            purrr::compact() |>
            purrr::list_rbind() |>
            dplyr::mutate(
                meeting_url      = url,
                meeting_title    = content$title[1],
                meeting_citation = content$zitation[1],
                legis_period     = content$gp_code[1],
                meeting_type     = content$type[1],
                .before          = 1
            )
        }
    } else if (details_on == "decisions") {
        # DECISIONS — one row per agenda item (TOP).
        # resolutions is a list-column in row 1 of the merged content data frame.
        # For sparse meetings, resolutions may be absent entirely.
        resolutions <- if ("resolutions" %in% names(content)) {
            content$resolutions[[1]]
        } else {
            NULL
        }

        if (is.null(resolutions) || !is.data.frame(resolutions) || nrow(resolutions) == 0) {
            df_res <- tibble::tibble(
                meeting_url         = character(0),
                meeting_title       = character(0),
                meeting_citation    = character(0),
                legis_period        = character(0),
                meeting_type        = character(0),
                resolution_top      = character(0),
                resolution_title    = character(0),
                resolution_url      = character(0),
                resolution_citation = character(0)
            )
        } else {
            df_res <- tibble::tibble(
                resolution_top      = resolutions$top,
                resolution_title    = resolutions$text,
                resolution_url      = resolutions$url,
                resolution_citation = resolutions$zitation
            ) |>
                dplyr::mutate(
                    meeting_url      = url,
                    meeting_title    = content$title[1],
                    meeting_citation = content$zitation[1],
                    legis_period     = content$gp_code[1],
                    meeting_type     = content$type[1],
                    .before          = 1
                )
        }
    } else if (details_on == "timeline") {
        # TIMELINE — one row per Sitzungsverlauf event.
        # stages is a list-column in row 1 of the merged content data frame.
        # Items without a text field (e.g. the Schriftführer names row) are
        # dropped via filter; fsth is a list-column that is NA for most rows.
        stages <- content$stages[[1]]

        df_res <- tibble::tibble(
            stage_date       = stages$date,
            stage_text       = stringr::str_remove_all(stages$text, "<[^>]+>"),
            statements       = if (!"reden" %in% names(stages)) {
                vector("list", nrow(stages))
            } else {
                purrr::map(seq_len(nrow(stages)), function(i) {
                    # stages$reden is a nested data frame (jsonlite simplification):
                    # 3 cols (rendertype, data, mapped) × N rows.
                    # Rows without reden have NA in rendertype.
                    reden_col <- stages[["reden"]]
                    if (!is.data.frame(reden_col) ||
                        is.na(reden_col[["rendertype"]][[i]])) return(NULL)
                    rows <- reden_col[["data"]][["rows"]][[i]]
                    if (is.null(rows) || length(rows) == 0) return(NULL)
                    if (is.matrix(rows)) {
                        purrr::map(seq_len(nrow(rows)), function(j) {
                            s3 <- rows[j, 3]
                            tibble::tibble(
                                speaker_name = stringr::str_remove_all(rows[j, 1], "<[^>]+>"),
                                speaker_url  = stringr::str_extract(rows[j, 1], "href=\"([^\"]+)\"", group = 1),
                                wm_type      = rows[j, 2],
                                protocol_ref = stringr::str_remove_all(s3, "<[^>]+>"),
                                protocol_url = stringr::str_extract(s3, "href=\"([^\"]+)\"", group = 1)
                            )
                        }) |> purrr::list_rbind()
                    } else {
                        purrr::map(rows, function(row) {
                            protocol <- .parlat_timeline_protocol(row[[3]])
                            tibble::tibble(
                                speaker_name = stringr::str_remove_all(as.character(row[[1]]), "<[^>]+>"),
                                speaker_url  = stringr::str_extract(as.character(row[[1]]), "href=\"([^\"]+)\"", group = 1),
                                wm_type      = as.character(row[[2]]),
                                protocol_ref = protocol$ref,
                                protocol_url = protocol$url
                            )
                        }) |> purrr::list_rbind()
                    }
                })
            },
            stage_fsth_url   = if (!"fsth" %in% names(stages)) {
                rep(NA_character_, nrow(stages))
            } else {
                purrr::map_chr(stages$fsth, function(f) {
                    if (is.data.frame(f) && nrow(f) > 0) f$url[1] else NA_character_
                })
            },
            stage_fsth_title = if (!"fsth" %in% names(stages)) {
                rep(NA_character_, nrow(stages))
            } else {
                purrr::map_chr(stages$fsth, function(f) {
                    if (is.data.frame(f) && nrow(f) > 0) f$title[1] else NA_character_
                })
            }
        ) |>
            dplyr::filter(!is.na(.data$stage_text)) |>
            dplyr::mutate(
                agenda_item = dplyr::if_else(
                    stringr::str_starts(.data$stage_date, "TOP"),
                    .data$stage_date,
                    NA_character_
                ),
                stage_date  = dplyr::if_else(
                    stringr::str_starts(.data$stage_date, "TOP"),
                    NA_character_,
                    .data$stage_date
                ),
                .after = "stage_date"
            ) |>
            dplyr::mutate(
                meeting_url      = url,
                meeting_title    = content$title[1],
                meeting_citation = content$zitation[1],
                legis_period     = content$gp_code[1],
                meeting_type     = content$type[1],
                .before          = 1
            )
    }

    if (isTRUE(echo)) {
        cli::cli_inform("Returning {nrow(df_res)} row(s).")
    }

    .parlat_url_columns(
        df_res, c("meeting_url", "resolution_url", "stage_fsth_url"), url
    )
}

#' Extract the protocol reference of a timeline statement
#'
#' In the "Wortmeldungen in der Debatte" rows, the third cell ("Protokoll") is
#' parsed by jsonlite into a one-row data frame. Current periods have the
#' columns `text` (the margin number, e.g. `"RN/6"`), `url` and `title`; older
#' periods have no `text`, and `title` holds the page reference (e.g.
#' `"Seite 32 des Stenographischen Protokolls ..."`). Coercing that data frame
#' with `as.character()` produced one value per column, which multiplied each
#' statement into several rows and left `protocol_url` empty. Older string
#' cells containing an HTML link are still supported.
#'
#' @param x The third cell of a statement row.
#' @return A list with `ref` and `url` (character scalars, possibly `NA`).
#' @noRd
.parlat_timeline_protocol <- function(x) {
    empty <- list(ref = NA_character_, url = NA_character_)

    if (is.data.frame(x)) {
        if (nrow(x) == 0) {
            return(empty)
        }
        first_value <- function(col) {
            if (col %in% names(x)) as.character(x[[col]][[1]]) else NA_character_
        }
        # Older periods have no `text` column; their `title` holds the page
        # reference ("Seite 32 des Stenographischen Protokolls ...").
        ref <- dplyr::coalesce(first_value("text"), first_value("title"))
        return(list(ref = ref, url = first_value("url")))
    }

    if (is.character(x) && length(x) == 1 && !is.na(x)) {
        return(list(
            ref = stringr::str_remove_all(x, "<[^>]+>"),
            url = stringr::str_extract(x, "href=\"([^\"]+)\"", group = 1)
        ))
    }

    empty
}
