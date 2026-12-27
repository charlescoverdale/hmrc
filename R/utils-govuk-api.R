# utils-govuk-api.R: internal helpers for the GOV.UK Content API and caching

GOVUK_BASE              <- "https://www.gov.uk"
GOVUK_CONTENT_API       <- "https://www.gov.uk/api/content/government/statistics/"
GOVUK_PUBLICATION_PATH  <- "/government/statistics/"

#' User agent sent with every request
#' @noRd
hmrc_user_agent <- function() {
  paste0("hmrc R package ", utils::packageVersion("hmrc"),
         " (https://github.com/charlescoverdale/hmrc)")
}

#' Perform a request, and say plainly what went wrong
#'
#' Every error has class `hmrc_error`, and one of `hmrc_error_not_found` (GOV.UK
#' says there is no such page), `hmrc_error_network` (no answer) or
#' `hmrc_error_upstream` (GOV.UK answered with an error). Only the first says
#' anything about whether a page exists.
#' @param url Address.
#' @param timeout Seconds allowed for the whole request.
#' @return An httr2 response with a status below 400.
#' @noRd
govuk_perform <- function(url, timeout) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, hmrc_user_agent())
  # Five requests in ten seconds. `rate =` alone would let 30 go at once.
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10)
  req <- httr2::req_timeout(req, timeout)
  req <- httr2::req_retry(
    req, max_tries = 3,
    # httr2 sleeps for as long as the server asks, which can be an hour. Report
    # a long wait instead.
    is_transient = function(r) {
      wait <- httr2::resp_retry_after(r)
      httr2::resp_status(r) %in% c(429L, 500L, 502L, 503L, 504L) &&
        (is.na(wait) || wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(r) FALSE)

  resp <- tryCatch(httr2::req_perform(req), error = function(e) {
    # httr2 wraps the reason that curl gives
    reason <- conditionMessage(if (inherits(e$parent, "error")) e$parent else e)
    cli::cli_abort(c("Could not connect to GOV.UK.", "x" = "{reason}"),
                   class = c("hmrc_error_network", "hmrc_error"), call = NULL)
  })

  status <- httr2::resp_status(resp)
  if (status %in% c(404L, 410L)) {
    cli::cli_abort(c("GOV.UK has no page at {.url {url}}.",
                     "i" = "HMRC may have moved or renamed the publication."),
                   class = c("hmrc_error_not_found", "hmrc_error_upstream", "hmrc_error"),
                   call = NULL)
  }
  if (status >= 400L) {
    cli::cli_abort(c("GOV.UK could not answer (HTTP status {status}). Try again later.",
                     "x" = "URL: {.url {url}}"),
                   class = c("hmrc_error_upstream", "hmrc_error"), call = NULL)
  }
  resp
}

#' Resolve the current download URL for a GOV.UK statistics attachment
#'
#' HMRC files are hosted on `assets.publishing.service.gov.uk` with a media
#' hash in the path that changes each publication cycle. This function queries
#' the GOV.UK Content API and returns a list with both the publication page
#' URL and the resolved attachment URL.
#'
#' @param slug GOV.UK statistics page slug. Some publications have a new page
#'   for each edition: give the possible slugs, newest first, and the first
#'   that exists is used. A page that could not be read for any other reason is
#'   an error, because the edition before it would be out of date.
#' @param filename_pattern Regex pattern to identify the correct attachment.
#' @return A list with `page_url`, `attachment_url`, `attachment_name`,
#'   `slug`, and (when present) `public_updated_at`.
#' @noRd
resolve_govuk_attachment <- function(slug, filename_pattern) {
  cli::cli_progress_step("Resolving download URL from GOV.UK Content API")

  resp <- NULL
  for (s in slug) {
    resp <- tryCatch(
      govuk_perform(paste0(GOVUK_CONTENT_API, s), timeout = 30),
      hmrc_error_not_found = function(e) if (length(slug) == 1L) stop(e)
    )
    if (!is.null(resp)) break
  }
  if (is.null(resp)) {
    cli::cli_abort(c(
      "GOV.UK has none of the pages where this publication is usually found.",
      "x" = "Tried: {.val {slug}}",
      "i" = "HMRC may have renamed it. Please report it at {.url https://github.com/charlescoverdale/hmrc/issues}."
    ), class = c("hmrc_error_not_found", "hmrc_error_upstream", "hmrc_error"), call = NULL)
  }
  slug <- s

  body <- tryCatch(httr2::resp_body_json(resp, check_type = FALSE), error = function(e) NULL)
  if (!is.list(body)) {
    cli::cli_abort("GOV.UK sent a reply that could not be read. Try again later.",
                   class = c("hmrc_error_upstream", "hmrc_error"), call = NULL)
  }
  attachments <- Filter(function(a) is.character(a$url) && length(a$url) == 1L,
                        body$details$attachments)

  if (length(attachments) == 0L) {
    cli::cli_abort("No attachments found for GOV.UK slug: {.val {slug}}",
                   class = c("hmrc_error_upstream", "hmrc_error"), call = NULL)
  }

  matches <- Filter(
    function(a) grepl(filename_pattern, a$filename %||% "", ignore.case = TRUE),
    attachments
  )

  if (length(matches) == 0L) {
    filenames <- vapply(attachments, function(a) a$filename %||% "(unnamed)", character(1))
    cli::cli_abort(c(
      "No attachment matching {.val {filename_pattern}} found.",
      "i" = "Available files: {.val {filenames}}"
    ), class = c("hmrc_error_upstream", "hmrc_error"), call = NULL)
  }

  page_url <- paste0(GOVUK_BASE, GOVUK_PUBLICATION_PATH, slug)

  list(
    slug              = slug,
    page_url          = page_url,
    attachment_url    = matches[[1]]$url,
    attachment_name   = matches[[1]]$filename %||% NA_character_,
    public_updated_at = body$public_updated_at %||% NA_character_
  )
}

#' Get the cache directory, respecting the `hmrc.cache_dir` option
#' @noRd
hmrc_cache_dir <- function() {
  getOption("hmrc.cache_dir", default = tools::R_user_dir("hmrc", "cache"))
}

#' Cache file name for a URL
#'
#' GOV.UK asset URLs have the form `.../media/<media id>/<filename>`. The
#' media id changes with every edition, so `<media id>_<filename>` is unique
#' per file and readable. Other URLs fall back to their sanitised path.
#' @noRd
hmrc_cache_key <- function(url, vintage_key = NULL) {
  path <- sub("^[a-z]+://[^/]+/", "", url)
  path <- sub("^media/", "", path)
  path <- sub("[?#].*$", "", path)
  key  <- gsub("[^A-Za-z0-9._-]+", "_", path)
  if (!is.null(vintage_key)) {
    ext <- tools::file_ext(key)
    key <- paste0(tools::file_path_sans_ext(key), "@", vintage_key,
                  if (nzchar(ext)) paste0(".", ext))
    key <- gsub("[^A-Za-z0-9._@-]+", "_", key)
  }
  if (nchar(key) > 180L) key <- substring(key, nchar(key) - 179L)
  key
}

#' Compute the cache path for a URL
#' @noRd
hmrc_cache_path <- function(url, vintage_key = NULL) {
  file.path(hmrc_cache_dir(), hmrc_cache_key(url, vintage_key = vintage_key))
}

#' Download a file with local caching
#'
#' Downloads to a temporary file in the cache directory, checks that
#' spreadsheet files are real zip containers, then renames into place, so an
#' interrupted or failed download never leaves a truncated file in the cache.
#'
#' @param url URL to download.
#' @param cache Logical: use cached file if available?
#' @param vintage_key Optional string mixed into the cache key so vintage
#'   downloads do not collide with the latest version.
#' @return Path to the local (cached) file.
#' @noRd
download_cached <- function(url, cache = TRUE, vintage_key = NULL) {
  if (!is.logical(cache) || length(cache) != 1L || is.na(cache)) {
    cli::cli_abort("{.arg cache} must be {.code TRUE} or {.code FALSE}.", call = NULL)
  }
  cache_file <- hmrc_cache_path(url, vintage_key = vintage_key)
  sheet <- tolower(tools::file_ext(cache_file)) %in% c("ods", "xlsx")

  if (cache && file.exists(cache_file) && (!sheet || is_zip_file(cache_file))) {
    cli::cli_progress_step("Using cached file")
    return(cache_file)
  }

  cli::cli_progress_step("Downloading data file")
  resp <- govuk_perform(url, timeout = 120)
  body <- if (httr2::resp_has_body(resp)) httr2::resp_body_raw(resp) else raw()

  if (length(body) == 0L || (sheet && !is_zip_bytes(body))) {
    cli::cli_abort(c(
      "The downloaded file is not a valid spreadsheet.",
      "i" = "GOV.UK may have returned an error page. Try again later.",
      "x" = "URL: {.url {url}}"
    ), class = c("hmrc_error_upstream", "hmrc_error"), call = NULL)
  }

  cache_dir <- dirname(cache_file)
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  if (file.access(cache_dir, 2L) != 0L) {
    cli::cli_warn("Could not write to the cache folder {.path {cache_dir}}.")
    cache_file <- file.path(tempdir(), basename(cache_file))
    cache_dir  <- tempdir()
  }
  tmp <- tempfile("download-", tmpdir = cache_dir)
  on.exit(unlink(tmp), add = TRUE)
  writeBin(body, tmp)
  if (!file.rename(tmp, cache_file)) {
    file.copy(tmp, cache_file, overwrite = TRUE)
  }
  cache_file
}

#' Does a file start with the zip signature? (ODS and XLSX are zip files)
#' @noRd
is_zip_file <- function(path) {
  is_zip_bytes(tryCatch(readBin(path, "raw", n = 2L), error = function(e) raw(0)))
}

#' @noRd
is_zip_bytes <- function(x) {
  length(x) >= 2L && identical(x[1:2], charToRaw("PK"))
}

#' Parse a GOV.UK timestamp such as "2026-08-21T07:00:03+01:00" to POSIXct UTC
#' @noRd
parse_govuk_time <- function(x) {
  if (is.null(x) || length(x) != 1L || is.na(x)) return(as.POSIXct(NA))
  x <- sub("([+-]\\d{2}):(\\d{2})$", "\\1\\2", x)
  x <- sub("Z$", "+0000", x)
  out <- as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%S%z", tz = "UTC")
  if (is.na(out)) as.POSIXct(NA) else out
}

#' Null coalescing operator
#' @noRd
`%||%` <- function(x, y) if (is.null(x)) y else x
