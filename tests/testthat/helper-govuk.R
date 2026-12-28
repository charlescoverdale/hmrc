# A stand-in for GOV.UK, so that no test needs the internet. The files are small
# extracts of the editions that HMRC published on 22 December 2026 (receipts),
# 27 November 2026 (property), 15 July 2026 (Income Tax) and 23 June 2026 (tax gap).

quiet <- function(x) suppressMessages(x)
fixture <- function(name) testthat::test_path("files", name)
bytes <- function(path) readBin(path, "raw", file.size(path))
asset <- function(name, id = "0123456789abcdef01234567") {
  paste0("https://assets.publishing.service.gov.uk/media/", id, "/", name)
}

# The Content API's record of a page that lists some files
page <- function(..., type = "national_statistics") {
  list(document_type = type, public_updated_at = "2026-12-22T07:00:03+00:00",
       details = list(attachments = lapply(c(...), function(u) list(url = u, filename = basename(u)))))
}

# `pages`: by slug, a page() or a status code. `files`: by address, the same, or
# bytes, or text. Anything else is a 404. Returns a function that gives the
# addresses asked for so far.
local_govuk <- function(pages = list(), files = list(), cache = withr::local_tempdir(.local_envir = env),
                        env = parent.frame()) {
  asked <- character()
  api <- "https://www.gov.uk/api/content/government/statistics/"
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    x <- if (startsWith(req$url, api)) pages[[substring(req$url, nchar(api) + 1L)]] else files[[req$url]]
    if (is.null(x)) httr2::response(404L, url = req$url)
    else if (is.numeric(x)) httr2::response(as.integer(x), url = req$url)
    else if (is.list(x)) httr2::response_json(200L, url = req$url, body = x)
    else httr2::response(200L, url = req$url, body = if (is.raw(x)) x else charToRaw(x))
  }, env = env)
  withr::local_options(hmrc.cache_dir = cache, .local_envir = env)
  function() asked
}

# GOV.UK with one publication, whose file is `path`
serve <- function(key, path, env = parent.frame(), ...) {
  url <- asset(basename(path))
  local_govuk(stats::setNames(list(page(url)), PUBLICATIONS[[key]]$slug),
              stats::setNames(list(bytes(path)), url), env = env, ...)
}

# A copy of a fixture in which `change` has edited the cells of one sheet
edited <- function(name, sheet, change, rename = sheet) {
  path <- fixture(name)
  sheets <- sheet_names(path)
  out <- tempfile(fileext = ".ods")
  for (s in sheets) {
    x <- read_sheet(path, s)
    if (s == sheet) x <- change(x)
    readODS::write_ods(x, out, sheet = if (s == sheet) rename else s, append = s != sheets[1L],
                       col_names = FALSE, na_as_string = FALSE)
  }
  out
}
