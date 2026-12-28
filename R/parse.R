# Reading HMRC's spreadsheets. Sheets, header rows and columns are found by
# their labels. If a label is missing or fits twice, reading stops: a guess
# could return the wrong figures.

stop_layout <- function(title, what, found = NULL) {
  cli::cli_abort(c(
    "{title}: could not find {what}.",
    if (length(found)) c("x" = "Found: {toString(found)}"),
    "i" = "HMRC has probably changed the file. Look for a new version of this package, or report it at {.url {ISSUES}}."
  ), class = c("hmrc_error_schema", "hmrc_error"), call = NULL)
}

# A pattern as a person would write it, for messages
in_words <- function(pattern) gsub("[\\\\^$]", "", gsub("[.][?]?", " ", pattern))

is_xlsx <- function(path) tolower(tools::file_ext(path)) == "xlsx"

# A file that cannot be opened at all
readable <- function(expr, path) {
  tryCatch(expr, error = function(e) {
    cli::cli_abort(c(
      "The spreadsheet from HMRC could not be read.",
      "x" = "{conditionMessage(e)}",
      "i" = "File: {.file {path}}",
      "i" = "Run {.code hmrc_clear_cache()} and try again. If that does not help, please report it at {.url {ISSUES}}."
    ), class = c("hmrc_error_schema", "hmrc_error"), call = NULL)
  })
}

sheet_names <- function(path) {
  readable(if (is_xlsx(path)) readxl::excel_sheets(path) else readODS::list_ods_sheets(path), path)
}

#' Read a sheet, or part of it, as text with no header
#' @noRd
read_sheet <- function(path, sheet, range = NULL) {
  force(sheet)  # so that a sheet that is missing is not reported as a file that cannot be read
  x <- readable(if (is_xlsx(path)) {
    readxl::read_excel(path, sheet, range = range, col_names = FALSE,
                       col_types = "text", .name_repair = "minimal")
  } else {
    readODS::read_ods(path, sheet, range = range, col_names = FALSE, col_types = NA,
                      as_tibble = FALSE, .name_repair = "minimal")
  }, path)
  x <- lapply(as.list(x), as.character)
  names(x) <- paste0("X", seq_along(x))
  as.data.frame(x, stringsAsFactors = FALSE)
}

#' The one sheet whose name fits
#' @noRd
find_sheet <- function(path, pattern, title) {
  sheets <- sheet_names(path)
  hit <- grep(pattern, sheets, ignore.case = TRUE, value = TRUE)
  if (length(hit) != 1L) stop_layout(title, paste0("the sheet \"", in_words(pattern), "\""), sheets)
  hit
}

#' Lower case, with no notes in brackets and no spare spaces
#' @noRd
tidy_label <- function(x) {
  x <- gsub("\\[[^]]*\\]", " ", as.character(x))
  x <- trimws(gsub("[[:space:]\u00a0]+", " ", x))
  x[is.na(x)] <- ""
  tolower(x)
}

#' Column numbers by header text
#' @param header The header cells.
#' @param patterns Named regular expressions, matched to `tidy_label(header)`.
#' @return Column numbers with the names of `patterns`.
#' @noRd
find_columns <- function(header, patterns, title) {
  h <- tidy_label(header)
  hits <- lapply(patterns, function(p) grep(p, h))
  bad <- names(hits)[lengths(hits) != 1L]
  if (length(bad)) {
    stop_layout(title, paste0("one column for ", paste0("\"", bad, "\"", collapse = ", ")),
                h[nzchar(h)])
  }
  unlist(hits)
}

#' Turn HMRC's cells into numbers
#'
#' `[X]` and other marks in square brackets are `NA`, and so are values such as
#' `<0.1`. A mark after a number is dropped. Anything else
#' that is not a number, and an empty cell, is `NA` with a warning.
#' @noRd
parse_number <- function(x, title) {
  raw <- trimws(as.character(x))
  raw[is.na(raw)] <- ""
  out <- gsub("[,\u00a3%[:space:]\u00a0]", "", raw)
  out <- sub("([0-9])(\\[[^]]*\\])+$", "\\1", out)
  known <- grepl("^\\[.*\\]$|^<[0-9.]+$", out)
  out <- suppressWarnings(as.numeric(out))
  odd <- unique(raw[is.na(out) & !known])
  if (length(odd)) {
    odd[!nzchar(odd)] <- "(empty)"
    cli::cli_warn(c("{title}: some cells are not numbers and are returned as {.val {NA}}: {.val {odd}}.",
                    "i" = "Please report this at {.url {ISSUES}}."), call = NULL)
  }
  out
}

# HMRC stores some percentages as shares (0.179) and some as text ("17.9%").
# Every table read here has a rate above 1 per cent, so if none is, they are
# shares.
to_percent <- function(x) {
  if (all(is.na(x)) || max(abs(x), na.rm = TRUE) > 1) x else round(x * 100, 10)
}

# Drop what follows a date: "[provisional]", "(projection)", "*"
drop_note <- function(x) {
  sub("([0-9])[[:space:]\u00a0]*([[(*]|provisional|revised).*$", "\\1",
      trimws(as.character(x)), ignore.case = TRUE)
}

#' "January 2025" to the first of the month, in any language setting
#' @noRd
parse_month <- function(x) {
  x <- drop_note(x)
  m <- regmatches(x, regexec("^([A-Za-z]{3,})[. ]+([0-9]{4})$", x))
  as.Date(vapply(m, function(p) {
    i <- if (length(p)) which(startsWith(tolower(month.name), tolower(p[2])))
    if (length(i) == 1L) sprintf("%s-%02d-01", p[3], i) else NA_character_
  }, ""))
}

#' "2024 to 2025", "2024-2025", "2024/25" and "2024-25" to "2024-25"
#' @noRd
parse_tax_year <- function(x) {
  x <- drop_note(x)
  m <- regmatches(x, regexec("^([0-9]{4}) ?(to|-|/) ?([0-9]{2}|[0-9]{4})$", x))
  vapply(m, function(p) {
    if (!length(p)) return(NA_character_)
    year <- sprintf("%s-%02d", p[2], (as.integer(p[2]) + 1L) %% 100L)
    end <- as.integer(p[2]) + 1L
    if (as.integer(p[4]) %in% c(end, if (nchar(p[4]) == 2L) end %% 100L)) year else NA_character_
  }, "")
}

#' Find the monthly table in a sheet
#'
#' Its rows start with a month, and its header is the nearest row above with
#' text in two or more columns.
#' @return A list: `header`, `rows`, `dates` and `provisional`.
#' @noRd
read_months <- function(raw, title) {
  labels <- trimws(raw[[1L]])
  dates <- parse_month(labels)
  rows <- which(!is.na(dates))
  if (!length(rows)) {
    stop_layout(title, "a table with a row for each month",
                utils::head(labels[!is.na(labels)], 8L))
  }
  if (anyDuplicated(dates[rows])) {
    stop_layout(title, "one row for each month",
                format(unique(dates[rows][duplicated(dates[rows])]), "%Y-%m"))
  }

  cells <- as.matrix(raw[-1L])
  filled <- !is.na(cells) & nzchar(cells)
  texts <- rowSums(filled & is.na(suppressWarnings(as.numeric(cells))))
  header <- max(which(seq_along(labels) < rows[1L] & texts >= 2L), 0L)
  if (!header) stop_layout(title, "the header of the monthly table")

  # Say so if a month is missing, or a row has figures but no readable month
  want <- seq(min(dates[rows]), max(dates[rows]), by = "month")
  gone <- format(want[!want %in% dates], "%Y-%m")
  odd <- labels[seq_along(labels) > header & is.na(dates) & rowSums(filled) >= 2L]
  if (length(gone) || length(odd)) {
    cli::cli_warn(c("{title}: some months could not be read.",
                    if (length(gone)) c("x" = "No row for {gone}."),
                    if (length(odd)) c("x" = "Rows left out: {.val {odd}}."),
                    "i" = "Please report this at {.url {ISSUES}}."), call = NULL)
  }
  list(header = unlist(raw[header, ], use.names = FALSE), rows = rows, dates = dates[rows],
       provisional = grepl("provisional", labels[rows], ignore.case = TRUE))
}
