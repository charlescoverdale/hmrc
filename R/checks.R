# Checks on what the user types, and filters by month and tax year.

# How to show a value in an error message, whatever it is
shown <- function(x) {
  if (is.null(x)) return("NULL")
  if (!is.atomic(x)) return(paste0("an object of class ", class(x)[1L]))
  if (!length(x)) return("nothing")
  x <- if (is.character(x)) ifelse(is.na(x), "NA", paste0("\"", x, "\"")) else format(x, trim = TRUE)
  toString(utils::head(x, 5L))
}

check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort(c("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.",
                     "x" = "Got {shown(x)}."), call = NULL)
  }
}

#' Match text to a list of choices, ignoring capitals
#' @return The choices as they are spelled in `choices`.
#' @noRd
check_choice <- function(x, choices, arg, several = TRUE) {
  ok <- is.character(x) && length(x) > 0L && (several || length(x) == 1L)
  i <- if (ok) match(tolower(trimws(x)), tolower(choices)) else NA
  if (anyNA(i)) {
    how <- if (several) "one or more of" else "one of"
    bad <- if (ok) x[is.na(i)] else x
    cli::cli_abort(c("{.arg {arg}} must be {how} {.val {choices}}.",
                     "x" = "Got {shown(bad)}."), call = NULL)
  }
  choices[i]
}

#' Check start and end
#' @return A list with `start` and `end`, each the first of a month or NULL.
#' @noRd
check_months <- function(start, end) {
  out <- list(start = check_month(start, "start"), end = check_month(end, "end"))
  if (!is.null(out$start) && !is.null(out$end) && out$start > out$end) {
    cli::cli_abort("{.arg start} ({format(out$start, '%Y-%m')}) is later than {.arg end} ({format(out$end, '%Y-%m')}).",
                   call = NULL)
  }
  out
}

check_month <- function(x, arg) {
  if (is.null(x)) return(NULL)
  if (length(x) == 1L && inherits(x, "Date") && is.finite(x)) {
    return(as.Date(format(x, "%Y-%m-01")))
  }
  if (length(x) == 1L && is.character(x) && grepl("^[0-9]{4}-(0[1-9]|1[0-2])$", x)) {
    return(as.Date(paste0(x, "-01")))
  }
  cli::cli_abort(c("{.arg {arg}} must be one month: text like {.val 2024-04}, or a {.cls Date}.",
                   "x" = "Got {shown(x)}."), call = NULL)
}

#' Check tax years, and write them as "2024-25"
#' @noRd
check_tax_years <- function(x, latest = FALSE) {
  if (is.null(x)) return(NULL)
  years <- if (is.character(x)) parse_tax_year(x) else NA
  if (latest && is.character(x)) years[x %in% "latest"] <- "latest"
  if (!length(years) || anyNA(years)) {
    bad <- if (is.character(x)) x[is.na(years)] else x
    also <- if (latest) ", or {.val latest}" else ""
    cli::cli_abort(c(paste0("{.arg tax_year} must be tax years like {.val 2024-25}", also, "."),
                     "x" = "Got {shown(bad)}."), call = NULL)
  }
  years
}

# Keep the months asked for, and warn if the table does not have all of them
filter_months <- function(x, months) {
  keep <- rep(TRUE, nrow(x))
  if (!is.null(months$start)) keep <- keep & x$date >= months$start
  if (!is.null(months$end)) keep <- keep & x$date <= months$end
  span <- range(x$date)
  short <- isTRUE(months$start < span[1L]) || isTRUE(months$end > span[2L])
  span <- format(span, "%Y-%m")
  if (!any(keep)) {
    cli::cli_warn("There are no figures for those months. HMRC's table runs from {span[1]} to {span[2]}.",
                  call = NULL)
  } else if (short) {
    cli::cli_warn(c("HMRC's table does not have all of those months. It runs from {span[1]} to {span[2]}.",
                    "i" = "A total of these figures is not for the whole period you asked for."), call = NULL)
  }
  x[keep, , drop = FALSE]
}

# Keep the tax years asked for, and warn about any that the table does not have
filter_tax_years <- function(x, years) {
  if (is.null(years)) return(x)
  years[years == "latest"] <- max(x$tax_year)
  have <- sort(unique(x$tax_year))
  absent <- setdiff(years, have)
  if (length(absent)) {
    cli::cli_warn(c("There are no figures for {.val {absent}}.",
                    "i" = "HMRC's table has {.val {have}}."), call = NULL)
  }
  x[x$tax_year %in% years, , drop = FALSE]
}
