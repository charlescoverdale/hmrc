# A stand-in for GOV.UK, so that what happens on a bad day can be tested.

quiet <- function(expr) suppressMessages(expr)

# An .ods file as bytes. `sheets` is a named list; each sheet is a list of rows.
ods_bytes <- function(sheets) {
  path <- tempfile(fileext = ".ods")
  on.exit(unlink(path))
  for (i in seq_along(sheets)) {
    rows <- sheets[[i]]
    width <- max(lengths(rows))
    m <- t(vapply(rows, function(r) c(as.character(r), rep(NA_character_, width - length(r))),
                  character(width)))
    readODS::write_ods(as.data.frame(m, stringsAsFactors = FALSE), path,
                       sheet = names(sheets)[i], append = i > 1L, col_names = FALSE)
  }
  readBin(path, "raw", file.size(path))
}

asset <- function(name, id = "0123456789abcdef01234567") {
  paste0("https://assets.publishing.service.gov.uk/media/", id, "/", name)
}

# A publication page that lists one or more files
page <- function(...) {
  urls <- c(...)
  att <- lapply(urls, function(u) list(url = u, filename = basename(u)))
  list(public_updated_at = "2026-09-24T09:30:00+01:00", details = list(attachments = att))
}

# `pages`: by slug, a page() or a status code. Any other slug is a 404.
# `files`: by address, raw bytes or a status code.
# Returns a function that gives the addresses asked for so far.
local_govuk <- function(pages = list(), files = list(), env = parent.frame()) {
  asked <- character(0)
  answer <- function(url, x) {
    if (is.null(x)) return(httr2::response(404L, url = url))
    if (is.numeric(x)) return(httr2::response(as.integer(x), url = url))
    if (is.raw(x)) return(httr2::response(200L, url = url, body = x))
    if (is.character(x)) return(httr2::response(200L, url = url, body = charToRaw(x)))
    httr2::response_json(200L, url = url, body = x)
  }
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    if (startsWith(req$url, GOVUK_CONTENT_API)) {
      answer(req$url, pages[[substring(req$url, nchar(GOVUK_CONTENT_API) + 1L)]])
    } else {
      answer(req$url, files[[req$url]])
    }
  }, env = env)
  withr::local_options(hmrc.cache_dir = withr::local_tempdir(.local_envir = env),
                       .local_envir = env)
  function() asked
}

this_year <- function(back = 0L) as.integer(format(Sys.Date(), "%Y")) - back
