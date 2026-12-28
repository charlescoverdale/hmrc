#' Income Tax by income range
#'
#' How many people pay Income Tax, what their income is and how much tax they owe,
#' by range of income, from HMRC's Table 2.5. A new edition comes out each summer.
#'
#' The first year in the table is measured, from the Survey of Personal Incomes,
#' a sample of HMRC's records. The later years are HMRC's projections from that
#' survey. `estimate` says which is which. The July 2026 edition covers 2023-24 to
#' 2026-27, and only 2023-24 is measured.
#'
#' These are liabilities: the tax due on a year's income, whenever it is paid. They
#' will not match the cash in [hmrc_tax_receipts()]. Only people who pay Income Tax
#' are counted, and income is their total income before tax. HMRC rounds the
#' figures, so the ranges may not add up exactly to `"All Ranges"`.
#'
#' @param tax_year One or more tax years, such as `"2023-24"`, or `NULL` for all in
#'   the table.
#' @param cache `TRUE` uses the saved file if HMRC has not published a newer one.
#'   `FALSE` downloads it again. See [hmrc_clear_cache()].
#'
#' @return A data frame with one row for each tax year and income range:
#'   \describe{
#'     \item{tax_year}{Such as `"2023-24"`, April to April}
#'     \item{income_range}{Lower limit of the range in pounds, as text.
#'       `"2000000+"` is the top range and `"All Ranges"` the total}
#'     \item{income_lower_gbp}{The lower limit as a number, `NA` for the total}
#'     \item{taxpayers_thousands}{People who pay Income Tax, in thousands}
#'     \item{total_income_gbp_m}{Their total income, GBP million}
#'     \item{tax_liability_gbp_m}{Income Tax due, GBP million}
#'     \item{average_rate_pct}{Income Tax as a per cent of total income}
#'     \item{average_tax_gbp}{Average Income Tax for each taxpayer, in pounds}
#'     \item{estimate}{`"outturn"` if measured, `"projection"` if projected}
#'   }
#'   `attr(x, "source")` holds the address of the file and the date HMRC published
#'   it.
#'
#' @source HMRC, [Table 2.5 Income Tax liabilities by income
#'   range](https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range).
#'   Open Government Licence v3.0.
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' try({
#'   x <- hmrc_income_tax_stats()
#'   x[x$income_range == "All Ranges", ]
#' })
#' options(op)
#' }
#' @export
hmrc_income_tax_stats <- function(tax_year = NULL, cache = TRUE) {
  years <- check_tax_years(tax_year)
  file <- fetch_publication("income-tax", cache)
  new_hmrc_tbl(filter_tax_years(read_income_tax(file$path), years), file$source)
}

INCOME_TAX_COLUMNS <- c(
  range               = "^range of total income",
  taxpayers_thousands = "^total number of income tax payers",
  total_income_gbp_m  = "^total income$",
  tax_liability_gbp_m = "^total income tax liability",
  average_rate_pct    = "^average rate of income tax",
  average_tax_gbp     = "^average amount of income tax"
)

read_income_tax <- function(path) {
  title <- "HMRC Table 2.5"
  sheets <- sheet_names(path)
  data_sheets <- grep("liabilit.*[0-9]{4}-[0-9]{2}$", sheets, ignore.case = TRUE, value = TRUE)
  if (!length(data_sheets)) stop_layout(title, "a sheet for each tax year", sheets)

  out <- do.call(rbind, lapply(data_sheets, function(sheet) {
    raw <- read_sheet(path, sheet)
    first <- trimws(raw[[1L]])
    year <- parse_tax_year(sub("^.*([0-9]{4}-[0-9]{2})$", "\\1", sheet))
    header <- grep(INCOME_TAX_COLUMNS[["range"]], tidy_label(first))
    if (is.na(year) || length(header) != 1L) stop_layout(title, paste("the table in sheet", sheet))
    # The heading must agree with the name of the sheet
    span <- regmatches(first[1L], regexpr("[0-9]{4} to [0-9]{4}", first[1L]))
    if (!identical(parse_tax_year(span), year)) {
      stop_layout(title, paste("the heading for", year), first[1L])
    }
    columns <- find_columns(unlist(raw[header, ]), INCOME_TAX_COLUMNS, title)

    range <- gsub("[\u00a3,[:space:]]", "", first)
    total <- tidy_label(first) == "all ranges"
    rows <- which(seq_along(first) > header & (grepl("^[0-9]+[+]?$", range) | total))
    if (sum(total[rows]) != 1L || length(rows) < 3L || anyDuplicated(range[rows])) {
      stop_layout(title, paste("the income ranges in sheet", sheet), first[rows])
    }
    figures <- lapply(columns[-1L], function(j) parse_number(raw[[j]][rows], title))
    figures$average_rate_pct <- to_percent(figures$average_rate_pct)
    lower <- rep(NA_real_, length(rows))
    lower[!total[rows]] <- as.numeric(sub("+", "", range[rows][!total[rows]], fixed = TRUE))
    data.frame(tax_year = year,
               income_range = ifelse(total[rows], "All Ranges", range[rows]),
               income_lower_gbp = lower, figures, stringsAsFactors = FALSE)
  }))
  measured <- out$tax_year <= measured_year(path, sheets, title)
  out$estimate <- as.character(ifelse(measured, "outturn", "projection"))
  out
}

# The cover sheet names the year of the survey: "Source: Survey of Personal
# Incomes 2023 to 2024". Later years are projections.
measured_year <- function(path, sheets, title) {
  cover <- if ("Contents" %in% sheets) unlist(read_sheet(path, "Contents"))
  span <- "([0-9]{4} to [0-9]{4})"
  text <- grep(paste0("^source:.*survey of personal incomes ", span), trimws(cover),
               ignore.case = TRUE, value = TRUE)
  year <- unique(parse_tax_year(sub(paste0("^.*?", span, ".*$"), "\\1", text, perl = TRUE)))
  if (length(year) != 1L || is.na(year)) {
    cli::cli_warn(c("{title}: could not tell which years are projections, so {.field estimate} is {.val {NA}}.",
                    "i" = "The first year is normally the only one that is measured. Please report this at {.url {ISSUES}}."),
                  call = NULL)
    return(NA_character_)
  }
  year
}
