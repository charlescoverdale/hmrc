# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(hmrc.cache_dir = ) may
# also hold the user's work, so there only files with the names this package
# gives them count.
.hmrc_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("hmrc", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- paste0(
    "^([0-9a-f]{24}_.+|[0-9]{10}_[0-9]{4}\\.[A-Za-z0-9]+|",
    "government_uploads_.+|",
    "download-[0-9a-f]+(\\.[A-Za-z0-9]+)?)$"
  )
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.hmrc_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.hmrc_cache_files(dir))))
}

#' Clear the local HMRC data cache
#'
#' Deletes locally cached data files downloaded by the package. By default
#' all cached files are removed; pass `max_age_days` to remove only files
#' older than that.
#'
#' In a folder set with `options(hmrc.cache_dir = )`, only files that hmrc
#' downloaded are deleted. Anything else there is left alone.
#'
#' @param max_age_days Numeric or `NULL`. If `NULL` (default), every cached
#'   file is removed. If a number, only files modified more than that many
#'   days ago are removed.
#'
#' @return Invisibly returns the number of files deleted.
#'
#' @examples
#' \donttest{
#' op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
#' hmrc_clear_cache(max_age_days = 30)
#' hmrc_clear_cache()
#' options(op)
#' }
#'
#' @family infrastructure
#' @export
hmrc_clear_cache <- function(max_age_days = NULL) {
  if (!is.null(max_age_days)) {
    if (!is.numeric(max_age_days) || length(max_age_days) != 1L || max_age_days < 0) {
      cli::cli_abort("{.arg max_age_days} must be a non-negative number.")
    }
  }

  cache_dir <- hmrc_cache_dir()

  if (!dir.exists(cache_dir)) {
    cli::cli_inform("No cache directory found, so there is nothing to clear.")
    return(invisible(0L))
  }

  files <- .hmrc_cache_files(cache_dir)
  others <- .hmrc_cache_others(cache_dir)

  if (length(files) == 0) {
    cli::cli_inform("Cache is already empty.")
    return(invisible(0L))
  }

  if (!is.null(max_age_days)) {
    mtime    <- file.mtime(files)
    age_days <- as.numeric(difftime(Sys.time(), mtime, units = "days"))
    files    <- files[age_days > max_age_days]
  }

  if (length(files) == 0) {
    cli::cli_inform("No files older than {max_age_days} day{?s} found.")
    return(invisible(0L))
  }

  unlink(files)
  cli::cli_inform("Deleted {length(files)} cached file{?s}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(length(files))
}
