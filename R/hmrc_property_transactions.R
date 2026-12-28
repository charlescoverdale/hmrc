#' Monthly property sales in the UK
#'
#' The number of property transactions completed each month, residential and
#' non-residential, for the UK and each nation since April 2005. HMRC counts the
#' tax returns that buyers send: Stamp Duty Land Tax in England and Northern
#' Ireland, and its counterparts in Scotland and Wales.
#'
#' Sales of GBP 40,000 or more are counted, in the month they were completed.
#' HMRC says that is on average two to four months after an offer is made. Numbers
#' are rounded to the nearest 10.
#'
#' **Provisional months.** The latest month is an estimate, made before all returns
#' are in, and HMRC says figures settle after about three months. `provisional`
#' marks the months that HMRC marks.
#'
#' **Seasonal adjustment.** Sales rise in summer and fall in winter. By default
#' the figures are not adjusted for this, so compare a month with the same month a
#' year before. `adjusted = TRUE` gives HMRC's headline figures, which are adjusted.
#' HMRC publishes those for the UK only.
#'
#' **Comparisons over time.** Since 1 March 2019 buyers in England and Northern
#' Ireland have had 14 days to send the return, not 30. HMRC says that their figures
#' from before and after that date are not directly comparable.
#'
#' @param type `"all"` for both types, `"residential"` or `"non_residential"`.
#' @param nation One or more of `"uk"`, `"england"`, `"scotland"`, `"wales"` and
#'   `"northern_ireland"`, or `NULL` for all of them.
#' @param start,end First and last month: text like `"2024-04"`, or a `Date`.
#'   `NULL` means the start or end of the table.
#' @param cache `TRUE` uses the saved file if HMRC has not published a newer one.
#'   `FALSE` downloads it again. See [hmrc_clear_cache()].
#' @param adjusted `TRUE` for the seasonally adjusted figures for the UK.
#'
#' @return A data frame with one row for each month, nation and type:
#'   \describe{
#'     \item{date}{First day of the month (`Date`)}
#'     \item{nation}{As in the `nation` argument}
#'     \item{type}{`"residential"` or `"non_residential"`}
#'     \item{transactions}{Number of transactions}
#'     \item{provisional}{`TRUE` if HMRC marks the month as provisional}
#'   }
#'   `attr(x, "source")` holds the address of the file and the date HMRC published
#'   it.
#'
#' @source HMRC, [monthly property transactions completed in the UK with value of
#'   GBP 40,000 or
#'   above](https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above).
#'   Open Government Licence v3.0.
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' try({
#'   x <- hmrc_property_transactions("residential", nation = "scotland", start = "2025-01")
#'   head(x)
#' })
#' options(op)
#' }
#' @export
hmrc_property_transactions <- function(type = "all", nation = NULL, start = NULL, end = NULL,
                                       cache = TRUE, adjusted = FALSE) {
  type <- check_choice(type, c("all", names(PROPERTY_SHEETS)), "type", several = FALSE)
  if (!is.null(nation)) nation <- check_choice(nation, names(PROPERTY_NATIONS), "nation")
  check_flag(adjusted, "adjusted")
  if (adjusted && !all(nation == "uk")) {
    cli::cli_abort("HMRC publishes seasonally adjusted figures for the UK only. Leave out {.arg nation}, or use {.val uk}.",
                   call = NULL)
  }
  months <- check_months(start, end)

  file <- fetch_publication("property", cache)
  out <- read_property(file$path, if (adjusted) PROPERTY_ADJUSTED else PROPERTY_NATIONS)
  if (type != "all") out <- out[out$type == type, ]
  if (!is.null(nation)) out <- out[out$nation %in% nation, ]
  new_hmrc_tbl(filter_months(out, months), file$source)
}

PROPERTY_SHEETS <- c(residential = "^residential.monthly$",
                     non_residential = "^non.?residential.monthly$")

# Matched to the whole label, so "UK (seasonally adjusted)" is not taken for "UK"
PROPERTY_NATIONS <- c(england = "^england$", scotland = "^scotland$", wales = "^wales$",
                      northern_ireland = "^northern ireland$", uk = "^uk$")
PROPERTY_ADJUSTED <- c(uk = "^uk \\(seasonally adjusted\\)$")

read_property <- function(path, nations) {
  title <- "HMRC property transactions"
  out <- lapply(names(PROPERTY_SHEETS), function(type) {
    raw <- read_sheet(path, find_sheet(path, PROPERTY_SHEETS[[type]], title))
    months <- read_months(raw, title)
    columns <- find_columns(months$header, nations, title)
    do.call(rbind, lapply(names(columns), function(nation) {
      data.frame(date = months$dates, nation = nation, type = type,
                 transactions = parse_number(raw[[columns[[nation]]]][months$rows], title),
                 provisional = months$provisional, stringsAsFactors = FALSE)
    }))
  })
  out <- do.call(rbind, out)
  out[order(out$type, out$nation, out$date, method = "radix"), ]
}
