# What the package does when GOV.UK fails, moves a page or sends rubbish.

ct_file <- function(year, onshore) {
  ods_bytes(list(Table_1A = list(
    "Corporation Tax receipts",
    c("Financial Year", "2024-25", "2025-26"),
    c("Total Corporation Tax", onshore, onshore + 1)
  )))
}

test_that("a failed page is never replaced by last year's edition", {
  new <- paste0("corporation-tax-statistics-", this_year())
  old <- paste0("corporation-tax-statistics-", this_year(1L))
  f <- asset("Corporation_Tax_Data_Tables.ods")
  for (status in c(403, 429, 500, 503)) {
    asked <- local_govuk(stats::setNames(list(status, page(f)), c(new, old)),
                         stats::setNames(list(raw(1)), f))
    expect_error(quiet(hmrc_corporation_tax()), as.character(status), class = "hmrc_error_upstream")
    expect_length(asked(), 1L)
  }
})

test_that("last year's edition is used when this year's does not exist yet", {
  new <- paste0("corporation-tax-statistics-", this_year())
  old <- paste0("corporation-tax-statistics-", this_year(1L))
  f <- asset("Corporation_Tax_Data_Tables.ods")
  local_govuk(stats::setNames(list(page(f)), old))
  loc <- quiet(resolve_govuk_attachment(c(new, old), "Corporation_Tax"))
  expect_equal(loc$slug, old)
  expect_equal(loc$attachment_url, f)
  expect_equal(loc$page_url, paste0("https://www.gov.uk/government/statistics/", old))
})

test_that("creative industries editions are tried newest first", {
  asked <- local_govuk()
  expect_error(quiet(hmrc_creative_industries()), "none of the pages", class = "hmrc_error_not_found")
  years <- as.integer(sub(".*-", "", asked()))
  expect_false(is.unsorted(-years))
  expect_equal(max(years), this_year())
  # September comes after August
  y <- basename(asked()[years == this_year()])
  expect_lt(grep("september", y), grep("august", y))
})

test_that("a page without the expected file is an error, not a reason to go back", {
  new <- paste0("creative-industries-statistics-september-", this_year())
  old <- paste0("creative-industries-statistics-august-", this_year(1L))
  local_govuk(stats::setNames(
    list(page(asset("something_else.ods")), page(asset("Creative_industries_tables.ods"))),
    c(new, old)))
  expect_error(quiet(hmrc_creative_industries()), "something_else.ods", class = "hmrc_error_upstream")
})

test_that("a lost connection is reported with its reason", {
  httr2::local_mocked_responses(function(req) stop("Could not resolve host: www.gov.uk"))
  err <- expect_error(quiet(hmrc_vat()), class = "hmrc_error_network")
  expect_match(conditionMessage(err), "Could not connect to GOV.UK")
  expect_match(conditionMessage(err), "Could not resolve host")
})

test_that("a missing page, an unreadable reply and an empty page all say so", {
  slug <- "value-added-tax-vat-annual-statistics"
  local_govuk()
  expect_error(quiet(hmrc_vat()), "no page", class = "hmrc_error_not_found")
  local_govuk(stats::setNames(list("<html>busy</html>"), slug))
  expect_error(quiet(hmrc_vat()), "could not be read", class = "hmrc_error_upstream")
  local_govuk(stats::setNames(list(list(details = list(attachments = list()))), slug))
  expect_error(quiet(hmrc_vat()), "No attachments", class = "hmrc_error_upstream")
})

test_that("a bad download is not kept, and does not damage a good copy", {
  f <- asset("tables.ods")
  good <- ods_bytes(list(A = list(c("a", "b"))))
  local_govuk(files = stats::setNames(list(good), f))
  path <- quiet(download_cached(f))
  expect_identical(readBin(path, "raw", 1e6), good)

  dir <- dirname(path)
  for (bad in list("<html>error</html>", raw(0), 503)) {
    httr2::local_mocked_responses(function(req) {
      if (is.numeric(bad)) httr2::response(bad, url = req$url)
      else httr2::response(200L, url = req$url, body = if (is.raw(bad)) bad else charToRaw(bad))
    })
    expect_error(quiet(download_cached(f, cache = FALSE)), class = "hmrc_error_upstream")
    expect_identical(readBin(path, "raw", 1e6), good)
    expect_equal(list.files(dir), basename(path))
  }
})

test_that("a file is downloaded once, unless asked for again", {
  f <- asset("tables.ods")
  asked <- local_govuk(files = stats::setNames(list(ods_bytes(list(A = list("a")))), f))
  quiet(download_cached(f))
  quiet(download_cached(f))
  expect_length(asked(), 1L)
  quiet(download_cached(f, cache = FALSE))
  expect_length(asked(), 2L)
  expect_error(download_cached(f, cache = NA), "TRUE")
  expect_error(download_cached(f, cache = "yes"), "TRUE")
})

test_that("a damaged file in the cache is fetched again", {
  f <- asset("tables.ods")
  good <- ods_bytes(list(A = list("a")))
  local_govuk(files = stats::setNames(list(good), f))
  path <- quiet(download_cached(f))
  writeLines("half a file", path)
  expect_identical(readBin(quiet(download_cached(f)), "raw", 1e6), good)
})

test_that("a wait of an hour is reported, not slept through", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response(200L, body = charToRaw("{}"))
  })
  govuk_perform("https://www.gov.uk/x", timeout = 5)
  worth <- sent$policies$retry_is_transient
  busy <- function(...) httr2::response(503L, headers = list(...))
  expect_true(worth(busy()))
  expect_true(worth(busy(`Retry-After` = "5")))
  expect_false(worth(busy(`Retry-After` = "3600")))
})
