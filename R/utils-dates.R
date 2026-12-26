# utils-dates.R: shared date filtering helpers

#' Check start and end
#' @param start,end Character "YYYY-MM", Date, or NULL.
#' @return A list with `start` and `end`, each the first of the month or NULL.
#' @noRd
check_months <- function(start = NULL, end = NULL) {
  out <- list(start = parse_month_arg(start, "start"), end = parse_month_arg(end, "end"))
  if (!is.null(out$start) && !is.null(out$end) && out$start > out$end) {
    cli::cli_abort("{.arg start} ({format(out$start, '%Y-%m')}) is later than {.arg end} ({format(out$end, '%Y-%m')}).",
                   call = NULL)
  }
  out
}

#' Parse a month argument to a Date (first of that month)
#' @noRd
parse_month_arg <- function(x, arg_name) {
  if (is.null(x)) return(NULL)
  if (length(x) == 1L && !is.na(x)) {
    if (inherits(x, "Date")) return(as.Date(format(x, "%Y-%m-01")))
    if (is.character(x) && grepl("^[0-9]{4}-(0[1-9]|1[0-2])$", x)) {
      return(as.Date(paste0(x, "-01")))
    }
  }
  cli::cli_abort(c(
    "{.arg {arg_name}} must be one month: a {.cls Date} or text like {.val 2024-04}.",
    "x" = "Got: {.val {x}}"
  ), call = NULL)
}

#' Filter a data frame by start/end month
#'
#' @param df Data frame with a `date` column holding firsts of months.
#' @param months From `check_months()`.
#' @return Filtered data frame, with a warning if the months are outside it.
#' @noRd
filter_dates <- function(df, months) {
  keep <- rep(TRUE, nrow(df))
  if (!is.null(months$start)) keep <- keep & df$date >= months$start
  if (!is.null(months$end))   keep <- keep & df$date <= months$end
  if (nrow(df) && !any(keep)) {
    span <- format(range(df$date), "%Y-%m")
    cli::cli_warn("No data for those months. The table runs from {span[1]} to {span[2]}.")
  }
  df[keep, , drop = FALSE]
}

#' Keep the tax years asked for, with a warning for any that are not there
#' @noRd
filter_tax_years <- function(df, tax_year) {
  if (is.null(tax_year)) return(df)
  bad <- setdiff(tax_year, df$tax_year)
  if (length(bad) > 0) {
    cli::cli_warn(c(
      "Tax year{?s} not found: {.val {bad}}",
      "i" = "Available years: {.val {sort(unique(df$tax_year))}}"
    ))
  }
  df[df$tax_year %in% tax_year, , drop = FALSE]
}
