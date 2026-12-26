receipts_site <- function(..., env = parent.frame()) {
  f <- asset("NS_Table.ods")
  local_govuk(list(`hmrc-tax-and-nics-receipts-for-the-uk` = page(f)),
              stats::setNames(list(ods_bytes(list(Receipts_Monthly = list(...)))), f), env = env)
}

test_that("hmrc_tax_receipts() reads the bulletin by its headings", {
  receipts_site(
    "Table 1 HMRC Receipts by month",
    c("Month", "Value Added Tax", "Income Tax", "Pay As You Earn Income Tax (included within Income Tax)", "Bank Levy"),
    c("September 2026", "9,853", "22,927", "22,000", "[X]"),
    c("October 2026 [provisional]", "20172", "23373", "23237", "413")
  )
  out <- quiet(hmrc_tax_receipts())
  expect_equal(out$tax_head, rep(c("bank_levy", "income_tax", "vat"), each = 2))
  expect_equal(out$receipts_gbp_m, c(NA, 413, 22927, 23373, 9853, 20172))
  expect_equal(out$date, rep(as.Date(c("2026-09-01", "2026-10-01")), 3))
})

test_that("hmrc_tax_receipts() returns a head that HMRC has added, by name too", {
  receipts_site(c("Month", "Income Tax", "Vaping Products Duty"),
                c("October 2026", "23373", "12"), c("November 2026", "23134", "15"))
  out <- quiet(hmrc_tax_receipts(tax = "vaping_products_duty"))
  expect_equal(out$receipts_gbp_m, c(12, 15))
  expect_error(quiet(hmrc_tax_receipts(tax = "not_a_tax")), "Unknown tax head")
  # A head the package knows, but that has left the bulletin
  expect_warning(quiet(hmrc_tax_receipts(tax = c("income_tax", "vat"))), "vat")
})

test_that("hmrc_tax_receipts() checks its arguments before any download", {
  asked <- local_govuk()
  expect_error(hmrc_tax_receipts(tax = 1), "character")
  expect_error(hmrc_tax_receipts(tax = character(0)), "character")
  for (bad in list("January 2020", "2025-13", "2025-1", "2025-01-01", 2020, NA, c("2020-01", "2021-01"))) {
    expect_error(hmrc_tax_receipts(start = bad), "must be one month")
    expect_error(hmrc_tax_receipts(end = bad), "must be one month")
  }
  expect_error(hmrc_tax_receipts(start = "2021-01", end = "2020-01"), "later than")
  expect_length(asked(), 0L)
})

test_that("hmrc_tax_receipts() keeps the months asked for, ends included", {
  receipts_site(c("Month", "Income Tax", "Value Added Tax"),
                c("January 2026", 1, 5), c("February 2026", 2, 6), c("March 2026", 3, 7))
  got <- function(...) format(quiet(hmrc_tax_receipts(tax = "vat", ...))$date, "%Y-%m")
  expect_equal(got(start = "2026-02"), c("2026-02", "2026-03"))
  expect_equal(got(end = "2026-02"), c("2026-01", "2026-02"))
  expect_equal(got(start = as.Date("2026-02-20"), end = as.Date("2026-02-01")), "2026-02")
  expect_warning(out <- quiet(hmrc_tax_receipts(start = "2010-01", end = "2010-12")),
                 "2026-01 to 2026-03")
  expect_equal(nrow(out), 0L)
})

test_that("hmrc_tax_receipts() returns expected structure with provenance", {
  skip_on_cran()
  skip_if_offline()

  out <- hmrc_tax_receipts(tax = "vat", start = "2020-01", end = "2020-12")

  expect_s3_class(out, "hmrc_tbl")
  expect_s3_class(out, "data.frame")
  expect_named(out, c("date", "tax_head", "description", "receipts_gbp_m"))
  expect_s3_class(out$date, "Date")
  expect_type(out$tax_head, "character")
  expect_type(out$receipts_gbp_m, "double")

  m <- hmrc_meta(out)
  expect_equal(m$dataset, "tax_receipts_monthly")
  expect_equal(m$cell_methods, "cash")
  expect_equal(m$frequency, "monthly")
  expect_match(m$source_url, "hmrc-tax-and-nics-receipts")
  expect_s3_class(m$published_at, "POSIXct")
})

test_that("hmrc_tax_receipts() date range filtering works", {
  skip_on_cran()
  skip_if_offline()

  out <- hmrc_tax_receipts(tax = "income_tax", start = "2022-01", end = "2022-06")
  expect_true(all(out$date >= as.Date("2022-01-01")))
  expect_true(all(out$date <= as.Date("2022-06-30")))
})

test_that("hmrc_tax_receipts() returns every mapped head", {
  skip_on_cran()
  skip_if_offline()

  out <- hmrc_tax_receipts(start = "2024-04", end = "2025-03")
  expect_true(all(c("total_paid_over", "total_receipts", "income_tax",
                    "vat", "nics_total") %in% out$tax_head))
  expect_equal(length(unique(out$tax_head)), nrow(hmrc_list_tax_heads()))
  # A relabelled column must keep its documented key, not get an auto key
  expect_setequal(unique(out$tax_head), hmrc_list_tax_heads()$tax_head)
  vat <- out$receipts_gbp_m[out$tax_head == "vat"]
  expect_false(anyNA(vat))
})

test_that("hmrc_tax_receipts() tax filter returns only requested heads", {
  skip_on_cran()
  skip_if_offline()

  out <- hmrc_tax_receipts(tax = c("vat", "income_tax"),
                           start = "2023-01", end = "2023-03")
  expect_true(all(out$tax_head %in% c("vat", "income_tax")))
})
