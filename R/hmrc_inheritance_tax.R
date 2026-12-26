#' Download HMRC Inheritance Tax liabilities by estate band
#'
#' Downloads and tidies HMRC Table 12.1a of the Inheritance Tax Liabilities
#' Statistics: numbers of estates, tax due, average tax, and average
#' effective tax rate, broken down by net-estate band, for the latest
#' published year of death. Published annually in July, about two years
#' after the end of the year of death because estates take time to settle.
#'
#' @param cache Logical. Use cached file if available (default `TRUE`).
#'
#' @return An `hmrc_tbl` (long format) with columns:
#'   \describe{
#'     \item{tax_year}{Character. Year of death, e.g. `"2022-23"`.}
#'     \item{estate_band_lower_gbp}{Numeric. Lower limit of the net-estate
#'       band in pounds.}
#'     \item{estate_band}{Character. Plain-English label, e.g.
#'       `"GBP 0-100k"`, `"Total"`.}
#'     \item{measure}{Character. One of `"number_not_taxed"`,
#'       `"number_taxed"`, `"tax_due_gbp_m"`, `"avg_tax_gbp"`,
#'       `"effective_rate_pct"` (in per cent).}
#'     \item{value}{Numeric. Value, with `[z]` (no tax due to NRB) and
#'       `[c]` (disclosure suppression) returned as `NA`.}
#'   }
#'
#' @details
#' The table covers estates reported to HMRC. Since January 2022 many estates
#' that owe no tax need not be reported, so `number_not_taxed` is not a count
#' of all untaxed estates, and is not comparable with years before 2021-22.
#'
#' @source
#' <https://www.gov.uk/government/statistics/inheritance-tax-liabilities-statistics>
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' try({
#'   iht <- hmrc_inheritance_tax()
#'   iht[iht$estate_band == "Total", ]
#' })
#' options(op)
#' }
#'
#' @family data fetchers
#' @export
hmrc_inheritance_tax <- function(cache = TRUE) {

  slug <- "inheritance-tax-liabilities-statistics"
  loc  <- resolve_govuk_attachment(slug, "^table_12_1(_[a-z]+)?\\.ods$")
  path <- download_cached(loc$attachment_url, cache = cache)

  cli::cli_progress_step("Parsing data")
  out <- parse_iht_12_1a(path)
  rownames(out) <- NULL

  cli::cli_progress_done()

  new_hmrc_tbl(
    out,
    dataset          = "inheritance_tax_annual",
    hmrc_publication = "Inheritance Tax liabilities statistics (Table 12.1a)",
    source_url       = loc$page_url,
    attachment_url   = loc$attachment_url,
    slug             = slug,
    cell_methods     = "liabilities",
    frequency        = "annual",
    published_at     = loc$public_updated_at
  )
}

# -- Internal parser -----------------------------------------------------------
#
# IHT 12_1a layout (annual cross-section, about two years after year of death):
#   Sheet "12_1a"
#   Header row, e.g. "Net estate (lower limits) [Note 1]" |
#           "2023 to 2024 number not taxed" | "2023 to 2024 number taxed" |
#           "2023 to 2024 tax due (GBP million) [Note 2]" |
#           "2023 to 2024 average tax (GBP)" |
#           "2023 to 2024 average effective tax rate of taxpaying estates"
#   The effective rate is stored as a proportion and returned in per cent.
#   Row 6+ = data: net-estate lower-limit GBP (0, 100000, ..., 10000000) +
#                  totals row "Total estates notified".
# Suppressed cells: "[z]" = no tax (estate below NRB), "[c]" = disclosure.

IHT_MEASURE_PATTERNS <- c(
  number_not_taxed   = "number not taxed",
  number_taxed       = "number taxed",
  tax_due_gbp_m      = "tax due",
  avg_tax_gbp        = "average tax",
  effective_rate_pct = "average effective tax rate"
)

parse_iht_12_1a <- function(path) {
  raw <- read_sheet_raw(path, "12_1a", "Inheritance Tax statistics")

  # Find header row: cell A* contains "Net estate (lower limits)"
  hdr_row <- NA_integer_
  for (i in seq_len(nrow(raw))) {
    cell <- trimws(as.character(raw[i, 1]))
    if (grepl("^Net estate", cell, ignore.case = TRUE)) {
      hdr_row <- i
      break
    }
  }
  if (is.na(hdr_row)) {
    abort_schema("Inheritance Tax statistics", "the Table 12.1a header row")
  }

  header_row <- as.character(unlist(raw[hdr_row, ]))

  # Extract tax_year from any of the value-column headers
  tax_year <- NA_character_
  for (h in header_row[-1L]) {
    if (is.na(h)) next
    m <- regmatches(h, regexpr("\\d{4}\\s+to\\s+\\d{4}", h))
    if (length(m) == 1L && nzchar(m)) {
      yrs <- regmatches(m, gregexpr("\\d{4}", m))[[1]]
      tax_year <- paste0(yrs[1], "-", substr(yrs[2], 3, 4))
      break
    }
  }
  if (is.na(tax_year)) {
    abort_schema("Inheritance Tax statistics", "the year of death in the Table 12.1a header row")
  }

  # Map each value column to a measure key by header pattern
  col_measure <- rep(NA_character_, length(header_row))
  for (j in seq_along(header_row)) {
    h <- tolower(header_row[j] %||% "")
    for (key in names(IHT_MEASURE_PATTERNS)) {
      if (grepl(IHT_MEASURE_PATTERNS[[key]], h)) {
        col_measure[j] <- key
        break
      }
    }
  }

  data_rows <- raw[(hdr_row + 1L):nrow(raw), ]
  band_raw  <- trimws(as.character(data_rows[[1]]))

  total_idx <- grep("^Total estates", band_raw, ignore.case = TRUE)
  numeric_idx <- grep("^[0-9]", band_raw)
  keep_idx <- sort(unique(c(numeric_idx, total_idx)))
  if (length(keep_idx) == 0) {
    abort_schema("Inheritance Tax statistics", "any data rows in Table 12.1a")
  }
  data_rows <- data_rows[keep_idx, ]
  band_raw  <- band_raw[keep_idx]

  is_total <- grepl("^Total", band_raw, ignore.case = TRUE)
  # The total row has no lower limit
  estate_band_lower_gbp <- rep(NA_real_, length(band_raw))
  estate_band_lower_gbp[!is_total] <- parse_num(band_raw[!is_total])

  # Each band runs up to the next lower limit in HMRC's table
  limits <- sort(unique(estate_band_lower_gbp[!is_total]))
  upper  <- limits[match(estate_band_lower_gbp, limits) + 1L]
  estate_band <- ifelse(is_total, "Total", band_label(estate_band_lower_gbp, upper))

  results <- list()
  for (j in seq_along(col_measure)) {
    if (is.na(col_measure[j])) next
    if (j > ncol(data_rows)) next
    value <- parse_num(data_rows[[j]])
    if (col_measure[j] == "effective_rate_pct") value <- as_percent(value)
    results[[length(results) + 1L]] <- data.frame(
      tax_year              = tax_year,
      estate_band_lower_gbp = estate_band_lower_gbp,
      estate_band           = estate_band,
      measure               = col_measure[j],
      value                 = value,
      stringsAsFactors      = FALSE
    )
  }

  missing <- setdiff(names(IHT_MEASURE_PATTERNS), col_measure)
  if (length(missing) || anyDuplicated(col_measure[!is.na(col_measure)])) {
    abort_schema("Inheritance Tax statistics", "one column for each measure in Table 12.1a",
                 found = paste(header_row[!is.na(header_row)], collapse = " | "))
  }

  out <- do.call(rbind, results)
  ord <- order(
    is.na(out$estate_band_lower_gbp),
    out$estate_band_lower_gbp,
    out$measure
  )
  out <- out[ord, ]
  rownames(out) <- NULL
  out
}

#' Label for an estate band, such as "GBP 100k-200k" or "GBP 10m+"
#' @noRd
band_label <- function(lower, upper) {
  short <- function(x) {
    ifelse(x >= 1e6, paste0(format(x / 1e6, trim = TRUE, drop0trailing = TRUE), "m"),
           ifelse(x > 0, paste0(format(x / 1e3, trim = TRUE, drop0trailing = TRUE), "k"), "0"))
  }
  vapply(seq_along(lower), function(i) {
    if (is.na(lower[i])) return(NA_character_)
    if (is.na(upper[i])) return(paste0("GBP ", short(lower[i]), "+"))
    paste0("GBP ", short(lower[i]), "-", short(upper[i]))
  }, character(1))
}
