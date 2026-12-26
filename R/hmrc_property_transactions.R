#' Download monthly UK property transaction counts
#'
#' Downloads and tidies the HMRC Monthly Property Transactions bulletin,
#' which counts residential and non-residential property transactions
#' (SDLT returns, LBTT in Scotland, LTT in Wales) for England, Scotland,
#' Wales, Northern Ireland, and the UK total. Data runs from April 2005
#' to the most recent completed month. Transactions of GBP 40,000 or more are
#' counted, in the month they were completed.
#'
#' @param type Character. One of `"all"` (default), `"residential"`, or
#'   `"non_residential"`.
#' @param nation Character vector or `NULL` (default = all nations).
#'   Valid values: `"uk"`, `"england"`, `"scotland"`, `"wales"`,
#'   `"northern_ireland"`.
#' @param start Character `"YYYY-MM"` or a `Date` object.
#' @param end Character `"YYYY-MM"` or a `Date` object.
#' @param cache Logical. Use cached file if available (default `TRUE`).
#' @param adjusted Logical. If `TRUE`, return the seasonally adjusted figures,
#'   which are HMRC's headline ones. HMRC publishes them for the UK only.
#'   The default, `FALSE`, returns unadjusted figures for the UK and each
#'   nation: these rise and fall with the time of year, so compare a month
#'   with the same month a year earlier.
#'
#' @return An `hmrc_tbl` with columns `date`, `nation`, `type`,
#'   `transactions`, and `provisional` (logical, `TRUE` for months HMRC
#'   flags as provisional).
#'
#' @source
#' <https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above>
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' try({
#'   mpt <- hmrc_property_transactions(type = "residential", nation = "england",
#'                                     start = "2025-01")
#'   head(mpt)
#' })
#' options(op)
#' }
#'
#' @family data fetchers
#' @export
hmrc_property_transactions <- function(type     = c("all", "residential", "non_residential"),
                                       nation   = NULL,
                                       start    = NULL,
                                       end      = NULL,
                                       cache    = TRUE,
                                       adjusted = FALSE) {

  type <- match.arg(type)
  if (!is.logical(adjusted) || length(adjusted) != 1L || is.na(adjusted)) {
    cli::cli_abort("{.arg adjusted} must be {.code TRUE} or {.code FALSE}.")
  }

  months <- check_months(start, end)

  valid_nations <- c("uk", "england", "scotland", "wales", "northern_ireland")
  if (!is.null(nation)) {
    bad <- setdiff(tolower(nation), valid_nations)
    if (length(bad) > 0) {
      cli::cli_abort(c(
        "Unknown nation{?s}: {.val {bad}}",
        "i" = "Valid values: {.val {valid_nations}}"
      ))
    }
    nation <- tolower(nation)
    if (adjusted && !all(nation == "uk")) {
      cli::cli_abort("HMRC publishes seasonally adjusted figures for the UK only.")
    }
  }

  slug <- "monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above"
  loc  <- resolve_govuk_attachment(slug, "MPT_Tab")
  path <- download_cached(loc$attachment_url, cache = cache)

  cli::cli_progress_step("Parsing data")
  out <- parse_mpt_table(path, if (adjusted) MPT_ADJUSTED_COLS else MPT_NATION_COLS)

  if (type != "all") {
    out <- out[out$type == type, ]
  }
  if (!is.null(nation)) {
    out <- out[out$nation %in% nation, ]
  }

  out <- filter_dates(out, months)
  rownames(out) <- NULL

  cli::cli_progress_done()

  new_hmrc_tbl(
    out,
    dataset          = "property_transactions_monthly",
    hmrc_publication = "Monthly UK property transactions",
    source_url       = loc$page_url,
    attachment_url   = loc$attachment_url,
    slug             = slug,
    cell_methods     = "counts",
    frequency        = "monthly",
    published_at     = loc$public_updated_at
  )
}

# -- Internal parser -----------------------------------------------------------

MPT_SHEET_MAP <- c(
  residential     = "Residential_monthly",
  non_residential = "Non-residential_monthly"
)

# Exact matches, so "UK (seasonally adjusted)" is not mistaken for "UK".
MPT_NATION_COLS <- c(
  england          = "^england$",
  scotland         = "^scotland$",
  wales            = "^wales$",
  northern_ireland = "^northern ireland$",
  uk               = "^uk$"
)

MPT_ADJUSTED_COLS <- c(uk = "^uk \\(seasonally adjusted\\)$")

parse_mpt_table <- function(path, cols = MPT_NATION_COLS) {
  pub <- "Monthly property transactions"
  results <- list()

  for (type_key in names(MPT_SHEET_MAP)) {
    raw <- read_sheet_raw(path, MPT_SHEET_MAP[[type_key]], pub)
    blk <- read_monthly_block(raw, pub)
    idx <- match_columns(blk$header, cols, pub)

    for (nation_key in names(cols)) {
      results[[length(results) + 1L]] <- data.frame(
        date         = blk$dates,
        nation       = nation_key,
        type         = type_key,
        transactions = parse_num(raw[[idx[[nation_key]]]][blk$rows]),
        provisional  = blk$provisional,
        stringsAsFactors = FALSE
      )
    }
  }

  out <- do.call(rbind, results)
  out <- out[order(out$type, out$nation, out$date), ]
  rownames(out) <- NULL
  out
}
