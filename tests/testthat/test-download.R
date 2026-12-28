slug <- PUBLICATIONS$receipts$slug
ask <- function(...) quiet(hmrc_tax_receipts("vat", start = "2026-11", ...))$receipts_gbp_m

test_that("a file is downloaded once for each edition", {
  asked <- serve("receipts", fixture("receipts.ods"))
  expect_equal(ask(), 17361)
  expect_equal(ask(), 17361)
  expect_equal(sum(grepl("assets", asked())), 1)
  ask(cache = FALSE)
  expect_equal(sum(grepl("assets", asked())), 2)

  # A new address is a new edition, whatever HMRC calls the file
  new <- asset("NS_Table_final.ods", "ffffffffffffffffffffffff")
  local_govuk(stats::setNames(list(page(new)), slug),
              stats::setNames(list(bytes(edited("receipts.ods", "Receipts_Monthly", function(x) {
                x[x == "17361"] <- "17400"
                x
              }))), new), cache = cache_dir())
  expect_equal(ask(), 17400)
})

test_that("when GOV.UK is down, the saved copy is used with a warning that gives its date", {
  down <- list(503, 429, "<html>We are busy</html>", "")
  serve("receipts", fixture("receipts.ods"))
  dir <- cache_dir()
  ask()
  Sys.setFileTime(list.files(dir, full.names = TRUE), as.POSIXct("2026-12-23 12:00:00"))
  for (reply in down) {
    local_govuk(stats::setNames(list(reply), slug), cache = dir)
    expect_warning(x <- ask(), "saved on 2026-12-23", class = "hmrc_warning_saved_copy")
    expect_equal(x, 17361)
    # Without permission to use it, or with nothing saved, this is an error
    expect_error(ask(cache = FALSE), "Could not get", class = "hmrc_error_upstream")
    local_govuk(stats::setNames(list(reply), slug))
    expect_error(ask(), "try again later", class = "hmrc_error_upstream")
  }
  httr2::local_mocked_responses(function(req) stop("Could not resolve host: www.gov.uk"))
  expect_error(ask(), "Could not resolve host", class = "hmrc_error_network")
  withr::local_options(hmrc.cache_dir = dir)
  expect_warning(x <- quiet(hmrc_tax_receipts("vat")), "Could not resolve host")
  expect_output(print(x), "saved copy of 2026-12-23")
})

test_that("a copy of one table is never used for another", {
  serve("receipts", fixture("receipts.ods"))
  dir <- cache_dir()
  ask()
  local_govuk(cache = dir, pages = stats::setNames(list(503), PUBLICATIONS$property$slug))
  expect_error(quiet(hmrc_property_transactions()), class = "hmrc_error_upstream")
})

test_that("when the page or the file has gone, that is an error even with a saved copy", {
  serve("receipts", fixture("receipts.ods"))
  dir <- cache_dir()
  ask()
  gone <- list(404, 410, page(), page(asset("bulletin.pdf")), page(asset("a.ods"), asset("b.ods")))
  for (reply in gone) {
    local_govuk(stats::setNames(list(reply), slug), cache = dir)
    expect_error(ask(), "The last copy, saved on", class = "hmrc_error_not_found")
  }
})

test_that("a page that has moved is followed, and the right file is picked", {
  new <- asset("NS_table.ods")
  moved <- list(document_type = "redirect",
                redirects = list(list(path = "/x", destination = "/government/statistics/new-name")))
  pages <- stats::setNames(list(moved, page(asset("Annex.ods"), new)), c(slug, "new-name"))
  local_govuk(pages, stats::setNames(list(bytes(fixture("receipts.ods"))), new))
  x <- quiet(hmrc_tax_receipts("vat"))
  expect_equal(attr(x, "source")$page, "https://www.gov.uk/government/statistics/new-name")

  local_govuk(stats::setNames(list(list(document_type = "redirect", redirects = list(
    list(destination = "https://example.com/file")))), slug))
  expect_error(ask(), "new address", class = "hmrc_error_not_found")
  asked <- local_govuk(stats::setNames(list(list(document_type = "redirect", redirects = list(
    list(destination = paste0("/government/statistics/", slug))))), slug))
  expect_error(ask(), "new address", class = "hmrc_error_not_found")
  expect_length(asked(), 4)
})

test_that("a withdrawn page gives a warning", {
  url <- asset("NS_Table.ods")
  old <- c(page(url), list(withdrawn_notice = list(explanation = "Replaced", withdrawn_at = "2027-01-01")))
  local_govuk(stats::setNames(list(old), slug), stats::setNames(list(bytes(fixture("receipts.ods"))), url))
  expect_warning(ask(), "withdrawn")
})

test_that("a bad download is an error, and does not damage a good copy", {
  good <- bytes(fixture("receipts.ods"))
  serve("receipts", fixture("receipts.ods"))
  dir <- cache_dir()
  ask()
  url <- asset("receipts.ods")
  for (bad in list("<html>error</html>", raw(0), good[1:5000], bytes(fixture("tax-gap.xlsx")), 503, 404)) {
    local_govuk(stats::setNames(list(page(url)), slug), stats::setNames(list(bad), url), cache = dir)
    expect_error(ask(cache = FALSE), class = "hmrc_error")
    expect_length(list.files(dir), 1)
    expect_identical(bytes(list.files(dir, full.names = TRUE)), good)
  }
  # Half a file in the cache is fetched again
  writeBin(good[1:5000], list.files(dir, full.names = TRUE))
  serve("receipts", fixture("receipts.ods"), cache = dir)
  expect_equal(ask(), 17361)
})

test_that("a wait of an hour is reported, not slept through", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response(200L)
  })
  govuk_get("https://www.gov.uk/x", timeout = 5)
  again <- sent$policies$retry_is_transient
  busy <- function(...) httr2::response(503L, headers = list(...))
  expect_true(again(busy()))
  expect_true(again(busy(`Retry-After` = "5")))
  expect_false(again(busy(`Retry-After` = "3600")))
})

test_that("clearing the cache leaves the user's own files alone", {
  dir <- withr::local_tempdir()
  withr::local_options(hmrc.cache_dir = dir)
  id <- "0123456789abcdef01234567"
  saved <- c(paste0("receipts_", id, "_NS_Table.ods"), paste0("tax-gap_", id, "_tables.xlsx"),
             paste0(id, "_Receipts.ods"), "0000012345_0100.xlsx")  # the last two from earlier versions
  mine <- c("thesis.docx", "receipts_2024.ods", "download-notes.txt", "results/model.csv")
  dir.create(file.path(dir, "results"))
  for (f in c(saved, mine)) writeLines("x", file.path(dir, f))
  Sys.setFileTime(file.path(dir, saved[1]), Sys.time() - 86400 * 40)

  expect_equal(quiet(hmrc_clear_cache(max_age_days = 30)), 1)
  expect_message(n <- hmrc_clear_cache(), "Deleted 3 saved files")
  expect_equal(n, 3)
  expect_setequal(list.files(dir, recursive = TRUE), mine)
  expect_equal(quiet(hmrc_clear_cache()), 0)
  for (bad in list(-1, "a", NA, c(1, 2))) expect_error(hmrc_clear_cache(bad), "`max_age_days` must be")
  withr::local_options(hmrc.cache_dir = 1)
  expect_error(hmrc_clear_cache(), "hmrc.cache_dir")
})
