# Finding and fetching HMRC's files. fetch_publication() is the only way in.

GOVUK <- "https://www.gov.uk"
ISSUES <- "https://github.com/charlescoverdale/hmrc/issues"

# The GOV.UK pages this package reads. `file` is only used to choose between
# spreadsheets when a page has several.
PUBLICATIONS <- list(
  "receipts" = list(
    title = "HMRC tax receipts and National Insurance contributions for the UK",
    slug  = "hmrc-tax-and-nics-receipts-for-the-uk",
    file  = "^NS_?table"
  ),
  "property" = list(
    title = "Monthly property transactions completed in the UK",
    slug  = "monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above",
    file  = "^MPT"
  ),
  "income-tax" = list(
    title = "Table 2.5 Income Tax liabilities by income range",
    slug  = "income-tax-liabilities-by-income-range",
    file  = "2[._]?5"
  ),
  "tax-gap" = list(
    title = "Measuring tax gaps tables",
    slug  = "measuring-tax-gaps-tables",
    file  = "tax_?gaps?.*table"
  )
)

#' Get the current file of a publication
#'
#' GOV.UK gives each edition's file a new address, so the address is read from
#' the publication's page every time. If GOV.UK cannot be reached, the last
#' saved copy is used, with a warning that gives its date. If GOV.UK answers
#' that the page or the file is no longer there, that is an error: a saved copy
#' would only get older.
#' @param key A name in `PUBLICATIONS`.
#' @param cache `FALSE` downloads the file again, and never uses a saved copy.
#' @return A list: `path` of the local file, and `source`, which is attached to
#'   the result.
#' @noRd
fetch_publication <- function(key, cache) {
  check_flag(cache, "cache")
  pub <- PUBLICATIONS[[key]]
  page <- paste0("/government/statistics/", pub$slug)
  tryCatch({
    file <- find_file(page, pub$file)
    path <- download_file(file$url, file$name, key, cache)
    list(path = path, source = list(
      title = pub$title, page = file$page, file = file$url,
      published = file$published, saved = as.Date(file.mtime(path))
    ))
  }, hmrc_failure = function(e) {
    page <- paste0(GOVUK, page)
    old <- saved_copy(key)
    if (cache && e$temporary && !is.null(old)) {
      cli::cli_warn(c(
        "Could not get the current file of {.emph {pub$title}} from GOV.UK. Using the copy saved on {old$date}, which may be out of date.",
        "x" = "{conditionMessage(e)}",
        "i" = "Page: {.url {page}}"
      ), class = "hmrc_warning_saved_copy", call = NULL)
      return(list(path = old$path, source = list(
        title = pub$title, page = page, file = NA_character_,
        published = as.Date(NA), saved = old$date
      )))
    }
    advice <- if (e$temporary) {
      "Check your connection and try again later."
    } else {
      c("Look for a new version of this package, or report it at {.url {ISSUES}}.",
        if (!is.null(old)) "The last copy, saved on {old$date}, is {.file {old$path}}.")
    }
    cli::cli_abort(c(
      "Could not get {.emph {pub$title}} from GOV.UK.",
      "x" = "{conditionMessage(e)}",
      "i" = "Page: {.url {page}}",
      stats::setNames(advice, rep("i", length(advice)))
    ), class = c(e$kind, "hmrc_error"), call = NULL)
  })
}

# Something went wrong between here and GOV.UK. `temporary` means that trying
# again later may help. fetch_publication() turns this into a message.
fail <- function(message, kind, temporary = TRUE) {
  stop(structure(
    class = c("hmrc_failure", "error", "condition"),
    list(message = message, call = NULL, kind = kind, temporary = temporary)
  ))
}

#' Send one request to GOV.UK
#' @return The response, or a failure that says what went wrong.
#' @noRd
govuk_get <- function(url, timeout) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, paste0(
    "hmrc R package ", utils::packageVersion("hmrc"),
    " (https://github.com/charlescoverdale/hmrc)"
  ))
  # Five requests in ten seconds. `rate =` alone would let 30 go at once.
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10)
  req <- httr2::req_timeout(req, timeout)
  req <- httr2::req_retry(
    req, max_tries = 3, retry_on_failure = TRUE, backoff = function(i) 2 * i,
    # httr2 waits as long as the server asks, which can be an hour. Report a
    # long wait instead.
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
    fail(paste0("No connection: ", reason), "hmrc_error_network")
  })
  status <- httr2::resp_status(resp)
  if (status %in% c(404L, 410L)) {
    fail(paste0("GOV.UK has nothing at ", url), "hmrc_error_not_found", temporary = FALSE)
  }
  if (status >= 400L) {
    fail(paste0("GOV.UK answered with an error (HTTP status ", status, ")"),
         "hmrc_error_upstream")
  }
  resp
}

#' Find the spreadsheet on a GOV.UK page
#'
#' Reads the page's record from the GOV.UK Content API, and follows it if the
#' page has moved. HMRC changes the names of its files (`NS_Table.ods`,
#' `NS_Table_final.ods` and `NS_table.xlsx` are the same table), so the only
#' spreadsheet on the page is taken whatever its name. What is inside is
#' checked when it is read.
#' @noRd
find_file <- function(page, pattern) {
  for (hop in 1:4) {
    resp <- govuk_get(paste0(GOVUK, "/api/content", page), timeout = 30)
    body <- tryCatch(httr2::resp_body_json(resp, check_type = FALSE), error = function(e) NULL)
    if (!is.list(body) || is.null(body$document_type)) {
      fail("GOV.UK's reply could not be read", "hmrc_error_upstream")
    }
    if (body$document_type != "redirect") break
    to <- if (length(body$redirects)) body$redirects[[1]]$destination
    if (hop == 4L || !is.character(to) || !startsWith(to, "/government/")) {
      fail("The page has moved, and its new address could not be found",
           "hmrc_error_not_found", temporary = FALSE)
    }
    page <- to
  }

  files <- Filter(function(a) {
    is.character(a$url) && is.character(a$filename) &&
      startsWith(a$url, "https://assets.publishing.service.gov.uk/") &&
      grepl("\\.(ods|xlsx)$", a$filename, ignore.case = TRUE)
  }, body$details$attachments)
  names <- vapply(files, function(a) a$filename, "")
  if (length(files) > 1L) {
    files <- files[grepl(pattern, names, ignore.case = TRUE)]
  }
  if (length(files) != 1L) {
    fail(if (length(names)) {
      paste("It is not clear which file on the page to use:", paste(names, collapse = ", "))
    } else {
      "There is no spreadsheet on the page"
    }, "hmrc_error_not_found", temporary = FALSE)
  }
  if (length(body$withdrawn_notice)) {
    cli::cli_warn("HMRC has withdrawn {.url {paste0(GOVUK, page)}}, so its figures may be out of date.", call = NULL)
  }
  list(
    page = paste0(GOVUK, page), url = files[[1]]$url, name = files[[1]]$filename,
    published = as.Date(substr(body$public_updated_at %||% NA_character_, 1L, 10L),
                        format = "%Y-%m-%d")
  )
}

#' Download a file, or use the saved copy of the same edition
#'
#' The file goes to a temporary name first, and takes its place only if it is
#' a complete spreadsheet, so a bad download never damages a good copy.
#' @noRd
download_file <- function(url, name, key, cache) {
  # The part of the address that is new for each edition
  id <- sub("^.*/media/([^/]+)/.*$", "\\1", url)
  file <- gsub("[^A-Za-z0-9._-]+", "_", paste(key, id, name, sep = "_"))
  dir <- cache_dir()
  path <- file.path(dir, file)
  if (cache && is_spreadsheet(path)) return(path)

  cli::cli_inform("Downloading {name} from GOV.UK.")
  resp <- govuk_get(url, timeout = 120)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  if (file.access(dir, 2L) != 0L) {
    cli::cli_warn("Cannot save files in {.path {dir}}, so this one will be downloaded again next time.", call = NULL)
    dir <- tempdir()
    path <- file.path(dir, file)
  }
  tmp <- tempfile("download-", tmpdir = dir, fileext = paste0(".", tools::file_ext(name)))
  on.exit(unlink(tmp))
  writeBin(if (httr2::resp_has_body(resp)) httr2::resp_body_raw(resp) else raw(), tmp)
  if (!is_spreadsheet(tmp)) {
    fail("The download is not a complete spreadsheet", "hmrc_error_upstream")
  }
  if (!file.rename(tmp, path)) file.copy(tmp, path, overwrite = TRUE)
  path
}

# Both kinds of spreadsheet are zip files, whose list of contents comes last.
# So a page, an empty file and half a file all fail here.
is_spreadsheet <- function(path) {
  inside <- tryCatch(utils::unzip(path, list = TRUE)$Name,
                     error = function(e) NULL, warning = function(w) NULL)
  switch(tolower(tools::file_ext(path)),
         ods = "content.xml", xlsx = "xl/workbook.xml", "") %in% inside
}

cache_dir <- function() {
  dir <- getOption("hmrc.cache_dir", default = tools::R_user_dir("hmrc", "cache"))
  if (!is.character(dir) || length(dir) != 1L || is.na(dir) || !nzchar(dir)) {
    cli::cli_abort("The option {.code hmrc.cache_dir} must be the path of one folder.", call = NULL)
  }
  dir
}

# The newest saved file of a publication, or NULL
saved_copy <- function(key) {
  files <- list.files(cache_dir(), paste0("^", key, "_.*\\.(ods|xlsx)$"),
                      full.names = TRUE, ignore.case = TRUE)
  files <- files[vapply(files, is_spreadsheet, NA)]
  if (!length(files)) return(NULL)
  path <- files[which.max(file.mtime(files))]
  list(path = path, date = as.Date(file.mtime(path)))
}

`%||%` <- function(x, y) if (is.null(x)) y else x
