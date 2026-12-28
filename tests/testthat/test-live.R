# Run once a week by GitHub, never by CRAN: does every download still work?
# The figures are for periods that HMRC is not expected to revise.

live <- function() {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  withr::local_options(hmrc.cache_dir = file.path(tempdir(), "hmrc-live"), .local_envir = parent.frame())
}
days_old <- function(date) as.numeric(Sys.Date() - max(date))

test_that("tax receipts", {
  live()
  x <- hmrc_tax_receipts()
  expect_setequal(x$tax_head, hmrc_list_tax_heads()$tax_head)
  # The same in every edition since 2024. The table keeps about ten years, so
  # this month will be in it until about 2032. Then use a later one.
  expect_equal(x$receipts_gbp_m[x$tax_head == "vat" & x$date == as.Date("2022-03-01")], 7513)
  expect_lt(days_old(x$date), 95)
})

test_that("property transactions", {
  live()
  x <- hmrc_property_transactions("residential", "uk")
  expect_equal(x$transactions[x$date == as.Date("2005-04-01")], 107190)
  # There is no release in December
  expect_lt(days_old(x$date), 125)
  expect_equal(nrow(hmrc_property_transactions("residential", adjusted = TRUE)), nrow(x))
})

test_that("Income Tax by income range", {
  live()
  x <- hmrc_income_tax_stats()
  # Each edition starts with a new year, so check that the figures agree
  all <- x[x$income_range == "All Ranges", ]
  expect_equal(100 * all$tax_liability_gbp_m / all$total_income_gbp_m, all$average_rate_pct, tolerance = 0.01)
  expect_true(all(all$taxpayers_thousands > 30000 & all$taxpayers_thousands < 60000))
  expect_equal(all$estimate[1:2], c("outturn", "projection"))
  # A new edition each summer, with projections to the present tax year
  expect_lt(days_old(as.Date(paste0(substr(max(x$tax_year), 1, 4), "-04-06"))), 500)
})

test_that("tax gap", {
  live()
  x <- hmrc_tax_gap("Total tax gap")
  expect_equal(x$gap_pct[x$tax_year == "2005-06"], 7.5, tolerance = 0.1)
  # Published each June for the tax year that ended 14 months before
  expect_lt(days_old(as.Date(paste0(substr(max(x$tax_year), 1, 4), "-04-06"))), 1200)
})
