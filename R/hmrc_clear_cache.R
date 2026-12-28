#' Delete saved files
#'
#' The files that this package downloads are saved in
#' `tools::R_user_dir("hmrc", "cache")`, so that each edition is downloaded only
#' once. This deletes them.
#'
#' To save files elsewhere, use `options(hmrc.cache_dir = "path")`. In that folder
#' only files that this package saved are deleted.
#'
#' @param max_age_days Delete only files saved more than this many days ago. `NULL`
#'   deletes them all.
#'
#' @return The number of files deleted, invisibly.
#'
#' @examples
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' hmrc_clear_cache(max_age_days = 30)
#' hmrc_clear_cache()
#' options(op)
#' @export
hmrc_clear_cache <- function(max_age_days = NULL) {
  if (!is.null(max_age_days) &&
      (!is.numeric(max_age_days) || length(max_age_days) != 1L || is.na(max_age_days) ||
       max_age_days < 0)) {
    cli::cli_abort(c("{.arg max_age_days} must be a number of days, 0 or more, or {.code NULL}.",
                     "x" = "Got {shown(max_age_days)}."), call = NULL)
  }
  files <- saved_files(cache_dir())
  if (!is.null(max_age_days)) {
    age <- as.numeric(difftime(Sys.time(), file.mtime(files), units = "days"))
    files <- files[age > max_age_days]
  }
  deleted <- sum(file.remove(files))
  cli::cli_inform("Deleted {deleted} saved file{?s}.")
  invisible(deleted)
}

# The default folder is the package's own. A folder that the user chose may hold
# their work too, so there only names that this package gives to files count,
# including names from earlier versions.
saved_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  own <- tools::R_user_dir("hmrc", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) return(files)
  keys <- paste(names(PUBLICATIONS), collapse = "|")
  mine <- paste0("^((", keys, ")_)?[0-9a-f]{24}_.+[.](ods|xlsx)$|",
                 "^download-[0-9a-f]+[.](ods|xlsx)$|",
                 "^[0-9]{10}_[0-9]{4}[.](ods|xlsx)$|^government_uploads_.+[.](ods|xlsx)$")
  files[grepl(mine, basename(files), ignore.case = TRUE)]
}
