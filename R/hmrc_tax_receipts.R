#' Monthly tax receipts
#'
#' What HMRC collected each month from every tax and duty it runs, from the
#' table behind its monthly bulletin.
#'
#' Figures are cash: money counted in the month HMRC received it, not the month
#' the tax was due or the income was earned. They are not adjusted for inflation
#' or for the time of year. HMRC publishes a new edition each month, about three
#' weeks after the month ends, and earlier months can change. The latest
#' tax year stays provisional until HMRC's annual accounts are out the summer
#' after it ends.
#'
#' **Period.** The table covers about ten years, and its start moves. It was April
#' 2016 in early 2026, and April 2017 by December 2026. Older editions are in the
#' [National Archives](https://webarchive.nationalarchives.gov.uk/). For totals by
#' tax year from 2006-07, see the sheet "Receipts_Annually" in HMRC's file, whose
#' address is in `attr(x, "source")`. You get a warning if you ask for months that
#' the table does not have.
#'
#' **Forecasts.** The Office for Budget Responsibility forecasts receipts in the year
#' the tax is due (accrued), so its figures for past years differ from these: GBP
#' 117bn of VAT in 2020-21, against GBP 102bn here, as businesses could pay
#' VAT late that year.
#'
#' **Do not add up the rows of a month.** `total_receipts` and `total_paid_over`
#' are totals. `nics_employer`, `nics_employee` and `nics_self_employed` are parts
#' of `nics_total`, which also has some smaller classes. From April 2026 the parts can
#' add up to more than the total in a month.
#'
#' **Missing values.** HMRC marks a month `[X]`, returned as `NA`, when the tax was
#' not in force, or when the figure could show what one taxpayer paid. Some taxes,
#' such as the Bank Levy, therefore have figures for a few months of the year only.
#'
#' **Comparisons over time.** HMRC advises caution when comparing Income Tax,
#' National Insurance and VAT from April 2026 with earlier years, because it now
#' lines them up with its accounts each month. It also says that the split between
#' wine and cider duties from April 2023 is under review (as of December 2026).
#' Stamp Duty Land Tax and Landfill Tax leave out Scotland, and Wales from April
#' 2018, because those countries now have their own taxes.
#'
#' **Not returned.** HMRC's split of Income Tax into PAYE and Self Assessment,
#' its figure for offshore Corporation Tax, and the Swiss Capital Tax, which brought
#' in GBP 51m in March 2018 and next to nothing since.
#'
#' If HMRC adds a tax to the table, it is returned with a message, under a name
#' made from its label. If a tax has gone from the table, there is a warning, or an
#' error if you asked for it by name.
#'
#' @param tax One or more names from [hmrc_list_tax_heads()], such as `"vat"`, or
#'   `NULL` for all of them.
#' @param start,end First and last month: text like `"2024-04"`, or a `Date`.
#'   `NULL` means the start or end of the table.
#' @param cache `TRUE` uses the saved file if HMRC has not published a newer one.
#'   `FALSE` downloads it again. See [hmrc_clear_cache()].
#'
#' @return A data frame with one row for each tax and month:
#'   \describe{
#'     \item{date}{First day of the month (`Date`)}
#'     \item{tax_head}{Name of the tax, as in [hmrc_list_tax_heads()]}
#'     \item{description}{Its name in words}
#'     \item{receipts_gbp_m}{Receipts in GBP million. Repayments larger than
#'       receipts give a negative number}
#'   }
#'   `attr(x, "source")` holds the address of the file and the date HMRC published
#'   it.
#'
#' @source HMRC, [tax receipts and National Insurance contributions for the
#'   UK](https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk).
#'   Open Government Licence v3.0.
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' try({
#'   x <- hmrc_tax_receipts(c("income_tax", "vat"), start = "2025-04")
#'   head(x)
#' })
#' options(op)
#' }
#' @export
hmrc_tax_receipts <- function(tax = NULL, start = NULL, end = NULL, cache = TRUE) {
  if (!is.null(tax) && (!is.character(tax) || !length(tax) || anyNA(tax))) {
    cli::cli_abort(c("{.arg tax} must be names from {.code hmrc_list_tax_heads()}, or {.code NULL} for all.",
                     "x" = "Got {shown(tax)}."), call = NULL)
  }
  months <- check_months(start, end)
  file <- fetch_publication("receipts", cache)
  out <- read_receipts(file$path)

  have <- unique(out$tax_head)
  new <- setdiff(have, TAX_HEADS$tax_head)
  if (is.null(tax)) {
    gone <- setdiff(TAX_HEADS$tax_head[!is.na(TAX_HEADS$available_from)], have)
    if (length(gone)) {
      cli::cli_warn(c("HMRC's table no longer has a column for {.val {gone}}.",
                      if (length(new)) c("i" = "It has new ones: {.val {new}}.")), call = NULL)
    }
  } else {
    tax <- tolower(trimws(tax))
    bad <- setdiff(tax, have)
    if (length(bad)) {
      cli::cli_abort(c("{.arg tax} must be names from {.code hmrc_list_tax_heads()}, or {.code NULL} for all.",
                       "x" = "Not in HMRC's current table: {.val {bad}}.",
                       if (length(new)) c("i" = "New in the table: {.val {new}}.")), call = NULL)
    }
    out <- out[out$tax_head %in% tax, ]
    new <- intersect(new, tax)
  }
  if (length(new)) {
    cli::cli_inform("New in HMRC's table, and not yet in {.code hmrc_list_tax_heads()}: {.val {new}}.")
  }
  new_hmrc_tbl(filter_months(out, months), file$source)
}

read_receipts <- function(path) {
  title <- "HMRC tax receipts"
  raw <- read_sheet(path, find_sheet(path, "^receipts.?monthly$", title))
  months <- read_months(raw, title)

  label <- tidy_label(months$header)
  use <- which(seq_along(label) > 1L & nzchar(label) & !grepl("included within", label) &
                 label != "swiss capital tax")
  i <- match(label_key(label[use]), label_key(TAX_HEADS$label))
  key <- ifelse(is.na(i), gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", label[use])),
                TAX_HEADS$tax_head[i])
  text <- ifelse(is.na(i), trimws(months$header[use]), TAX_HEADS$description[i])
  if (anyDuplicated(key)) {
    stop_layout(title, "one column for each tax", unique(key[duplicated(key)]))
  }

  out <- do.call(rbind, lapply(seq_along(use), function(j) {
    data.frame(date = months$dates, tax_head = key[j], description = text[j],
               receipts_gbp_m = parse_number(raw[[use[j]]][months$rows], title),
               stringsAsFactors = FALSE)
  }))
  out[order(out$tax_head, out$date, method = "radix"), ]
}

# Compares labels without punctuation or plurals: "Wines Duties" is "Wine Duty"
label_key <- function(x) {
  x <- gsub("[^a-z0-9 ]", "", tolower(x))
  gsub("(ies|y|s)\\b", "", x)
}
