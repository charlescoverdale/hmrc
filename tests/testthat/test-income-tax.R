test_that("figures match HMRC's Table 2.5", {
  serve("income-tax", fixture("income-tax.ods"))
  x <- quiet(hmrc_income_tax_stats("2023-24"))
  expect_equal(nrow(x), 12)
  row <- function(range) unlist(x[x$income_range == range, 3:8], use.names = FALSE)
  expect_equal(row("12570"), c(12570, 2850, 39000, 590, 1.5, 207))
  expect_equal(row("2000000+"), c(2000000, 9, 46200, 18100, 39.3, 2030000))
  expect_equal(row("All Ranges"), c(NA, 36700, 1530000, 274000, 17.9, 7470))
  expect_equal(unique(x$estimate), "outturn")
  expect_equal(unique(quiet(hmrc_income_tax_stats("2024/25"))$estimate), "projection")
})

test_that("the ranges add up, and the rate is tax over income", {
  x <- quiet(read_income_tax(fixture("income-tax.ods")))
  for (y in split(x, x$tax_year)) {
    all <- y$income_range == "All Ranges"
    for (v in c("taxpayers_thousands", "total_income_gbp_m", "tax_liability_gbp_m")) {
      expect_equal(sum(y[[v]][!all]), y[[v]][all], tolerance = 0.01)
    }
    # HMRC rounds the amounts to three figures
    expect_lt(max(abs(100 * y$tax_liability_gbp_m / y$total_income_gbp_m - y$average_rate_pct)), 0.3)
  }
})

test_that("a changed file stops, or says what is missing", {
  swap <- function(from, to) function(x) {
    x[] <- lapply(x, function(v) sub(from, to, v))
    x
  }
  sheet <- "2_5_IT_Liabilities_2024-25"
  serve("income-tax", edited("income-tax.ods", sheet, swap("Total income$", "Income")))
  expect_error(quiet(hmrc_income_tax_stats()), "total_income_gbp_m", class = "hmrc_error_schema")
  # The heading and the sheet name give different years
  serve("income-tax", edited("income-tax.ods", sheet, swap("2024 to 2025", "2025 to 2026")))
  expect_error(quiet(hmrc_income_tax_stats()), "2024-25", class = "hmrc_error_schema")
  serve("income-tax", edited("income-tax.ods", "Contents", swap("^Source.*", "")))
  expect_warning(x <- quiet(hmrc_income_tax_stats()), "which years are projections")
  expect_equal(unique(x$estimate), NA_character_)
  expect_equal(nrow(x), 24)
})

test_that("tax years are checked", {
  asked <- local_govuk()
  for (bad in list(2024, "2024", "2023-25", NA, character(), "latest")) {
    expect_error(hmrc_income_tax_stats(bad), "`tax_year` must be")
  }
  expect_length(asked(), 0)
  serve("income-tax", fixture("income-tax.ods"))
  expect_warning(x <- quiet(hmrc_income_tax_stats(c("2010-11", "2023-24"))), "2010-11")
  expect_equal(unique(x$tax_year), "2023-24")
  expect_warning(x <- quiet(hmrc_income_tax_stats("2010-11")), "2010-11")
  expect_equal(dim(x), c(0, 9))
})
