#' The tax gap
#'
#' HMRC's estimates of the difference between the tax that should be paid and the
#' tax that is, for each tax year since 2005-06, by tax and type of taxpayer. A new
#' edition comes out each June.
#'
#' **These are estimates, and they change.** Each edition revises the whole series,
#' so do not compare figures from two editions. HMRC says about two thirds of the
#' gap in 2023-24 and 2024-25 is projected, and that the Corporation Tax gap for small
#' businesses may be too low before 2019-20, so that it may not be comparable with
#' later years.
#'
#' **Totals are rows too.** Their `component` starts with "Total". Leave them out
#' before you add up or rank components, but keep `"Total VAT"` and
#' `"Total avoidance"`: HMRC gives no parts for these two. The rest then adds up to
#' `"Total tax gap"`, to within GBP 0.3bn of rounding.
#'
#' **Missing values.** `gap_pct` is `NA` for avoidance and the hidden economy, which
#' HMRC gives in pounds only. `gap_gbp_bn` is `NA` where HMRC writes `<0.1`.
#'
#' @param tax One or more of `"VAT"`, `"Excise duty"`,
#'   `"Income Tax, NICs, Capital Gains Tax"`, `"Corporation Tax"`, `"Other taxes"` and
#'   `"Total tax gap"`, or `NULL` for all of them.
#' @param tax_year One or more tax years, such as `"2024-25"`, or `"latest"`, or
#'   `NULL` for all of them.
#' @param cache `TRUE` uses the saved file if HMRC has not published a newer one.
#'   `FALSE` downloads it again. See [hmrc_clear_cache()].
#'
#' @return A data frame with one row for each component and tax year:
#'   \describe{
#'     \item{tax_year}{Such as `"2024-25"`, April to April}
#'     \item{tax}{Group of taxes, as in the `tax` argument}
#'     \item{type}{Part of the group, such as `"Self Assessment"` or
#'       `"Tobacco duty"`}
#'     \item{component}{Type of taxpayer or duty, such as `"Small businesses"`
#'       or `"Cigarette duty"`}
#'     \item{gap_pct}{The gap as a per cent of the tax that should be paid}
#'     \item{gap_gbp_bn}{The gap in GBP billion, not adjusted for inflation}
#'   }
#'   `attr(x, "source")` holds the address of the file and the date HMRC published
#'   it.
#'
#' @source HMRC, [Measuring tax gaps
#'   tables](https://www.gov.uk/government/statistics/measuring-tax-gaps-tables),
#'   Tables 1.1 and 1.2 in the 2026 edition. Open Government Licence v3.0.
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' try({
#'   x <- hmrc_tax_gap("Total tax gap")
#'   tail(x)
#' })
#' options(op)
#' }
#' @export
hmrc_tax_gap <- function(tax = NULL, tax_year = NULL, cache = TRUE) {
  if (!is.null(tax) && (!is.character(tax) || !length(tax) || anyNA(tax))) {
    cli::cli_abort(c("{.arg tax} must be text such as {.val VAT}, or {.code NULL} for all.",
                     "x" = "Got {shown(tax)}."), call = NULL)
  }
  years <- check_tax_years(tax_year, latest = TRUE)
  file <- fetch_publication("tax-gap", cache)
  out <- read_tax_gap(file$path)
  if (!is.null(tax)) out <- out[out$tax %in% check_choice(tax, unique(out$tax), "tax"), ]
  new_hmrc_tbl(filter_tax_years(out, years), file$source)
}

# HMRC renumbers these tables between editions, but keeps their titles
TAX_GAP_TITLES <- c(gap_pct = "percentage tax gap by type of tax",
                    gap_gbp_bn = "tax gap \\(in \u00a3 billion\\) by type of tax")

read_tax_gap <- function(path) {
  title <- "HMRC Measuring tax gaps"
  sheets <- list()
  for (s in sheet_names(path)) {
    top <- read_sheet(path, s, range = "A1:A1")
    hit <- vapply(TAX_GAP_TITLES, function(p) {
      nrow(top) > 0L && grepl(paste0("^(table [0-9.]+:? )?", p, "$"), tidy_label(top[1L, 1L]))
    }, NA)
    sheets[names(which(hit))] <- s
    if (length(sheets) == 2L) break
  }
  gone <- setdiff(names(TAX_GAP_TITLES), names(sheets))
  if (length(gone)) {
    stop_layout(title, paste0("the table called \"", in_words(TAX_GAP_TITLES[gone[1L]]), "\""))
  }
  gbp <- read_tax_gap_table(path, sheets$gap_gbp_bn, title)
  pct <- read_tax_gap_table(path, sheets$gap_pct, title)

  # The table in pounds ends with two rows that are not gaps
  gbp <- gbp[!grepl("theoretical tax liability|percentage tax gap", gbp$tax, ignore.case = TRUE), ]

  # The table in pounds has every row that the other has, and a few more
  id <- function(x) paste(x$tax, x$type, x$component, x$tax_year, sep = " | ")
  odd <- c(setdiff(id(pct), id(gbp)), id(gbp)[duplicated(id(gbp))], id(pct)[duplicated(id(pct))])
  if (length(odd)) {
    stop_layout(title, "the same rows in the percentage and GBP tables", utils::head(odd, 3L))
  }
  out <- data.frame(gbp[c("tax_year", "tax", "type", "component")],
                    gap_pct = to_percent(pct$value)[match(id(gbp), id(pct))],
                    gap_gbp_bn = gbp$value, stringsAsFactors = FALSE)
  # In HMRC's order, with the years of each row together
  row <- paste(out$tax, out$type, out$component, sep = " | ")
  out[order(match(row, row), out$tax_year, method = "radix"), ]
}

# A table with one column for each year, as one row for each year
read_tax_gap_table <- function(path, sheet, title) {
  raw <- read_sheet(path, sheet)
  first <- trimws(raw[[1L]])
  header <- grep("^tax$", tidy_label(first))
  if (length(header) != 1L) stop_layout(title, paste("the header row of", sheet))
  labels <- unlist(raw[header, ], use.names = FALSE)
  columns <- find_columns(labels, c(tax = "^tax$", type = "^type$",
                                     component = "^component$"), title)
  years <- parse_tax_year(tidy_label(labels))
  if (all(is.na(years)) || anyDuplicated(years[!is.na(years)])) {
    stop_layout(title, paste("one column for each year in", sheet), labels[!is.na(labels)])
  }
  # The table ends at the first empty row
  below <- first[-seq_len(header)]
  rows <- header + seq_len(match(TRUE, is.na(below) | !nzchar(below), length(below) + 1L) - 1L)
  if (!length(rows)) stop_layout(title, paste("any rows in", sheet))

  do.call(rbind, lapply(which(!is.na(years)), function(j) {
    data.frame(lapply(columns, function(k) trimws(raw[[k]][rows])), tax_year = years[j],
               value = parse_number(raw[[j]][rows], title), stringsAsFactors = FALSE)
  }))
}
