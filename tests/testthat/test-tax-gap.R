gap <- quiet(read_tax_gap(fixture("tax-gap.xlsx")))
row <- function(component, year = "2024-25") {
  unlist(gap[gap$component == component & gap$tax_year == year, c("gap_pct", "gap_gbp_bn")], use.names = FALSE)
}

test_that("figures match HMRC's Measuring tax gaps 2026", {
  # From the summary page: 6.4% or GBP 59.2 billion, down from 7.5% (GBP 32.8 billion)
  expect_equal(row("Total tax gap"), c(6.4, 59.2))
  expect_equal(row("Total tax gap", "2005-06"), c(7.5, 32.8))
  expect_equal(row("Total VAT"), c(6.6, 12.1))
  expect_equal(row("Total VAT", "2005-06")[1], 14.1)
  expect_equal(row("Total Corporation Tax")[1], 18.1)
  expect_equal(row("Total excise duty")[1], 5.5)
  # Pounds only, and below GBP 0.1bn
  expect_equal(row("Total avoidance", "2005-06"), c(NA, 1.5))
  expect_equal(row("Stamp Duty Reserve Tax", "2005-06"), c(1, NA))
})

test_that("the parts add up to the total in every year", {
  totals <- c("Total VAT", "Total excise duty", "Total Income Tax, NICs, Capital Gains Tax",
              "Total Corporation Tax", "Total other taxes")
  parts <- gap[gap$component %in% totals, ]
  whole <- gap[gap$component == "Total tax gap", ]
  expect_equal(nrow(parts), 5 * nrow(whole))
  # Six figures, each rounded to 0.1
  expect_lte(max(abs(tapply(parts$gap_gbp_bn, parts$tax_year, sum) - whole$gap_gbp_bn)), 0.301)
  expect_equal(whole$tax_year[c(1, 20)], c("2005-06", "2024-25"))
})

test_that("the rule in the help for adding up the smallest parts gives the total", {
  parts <- gap[!grepl("^Total", gap$component) | gap$component %in% c("Total VAT", "Total avoidance"), ]
  whole <- gap[gap$component == "Total tax gap", ]
  miss  <- tapply(parts$gap_gbp_bn, parts$tax_year, sum, na.rm = TRUE) - whole$gap_gbp_bn
  expect_lte(max(abs(miss)), 0.301)
  expect_lte(abs(mean(miss)), 0.05)
})

test_that("the two tables are found by title, and never swapped", {
  as_ods <- function(sheets) {
    out <- tempfile(fileext = ".ods")
    for (i in seq_along(sheets)) {
      readODS::write_ods(read_sheet(fixture("tax-gap.xlsx"), sheets[i]), out, sheet = names(sheets)[i],
                         append = i > 1L, col_names = FALSE)
    }
    out
  }
  # HMRC numbered them 1.2 and 1.3 until 2025, and 1.1 and 1.2 in 2026
  expect_equal(quiet(read_tax_gap(as_ods(c(A = "Contents", B = "Table 1.2", C = "Table 1.1")))), gap,
               ignore_attr = TRUE)
  expect_error(quiet(read_tax_gap(as_ods(c(A = "Contents", B = "Table 1.2")))),
               "percentage tax gap by type of tax", class = "hmrc_error_schema")
})

test_that("rows that do not match between the tables stop", {
  rename <- function(x) {
    x[!is.na(x) & x == "Beer duty"] <- "Beer duties"
    x
  }
  serve("tax-gap", edited("tax-gap.xlsx", "Table 1.1", rename))
  expect_error(quiet(hmrc_tax_gap()), "Beer duties", class = "hmrc_error_schema")
})

test_that("taxes and years are checked", {
  asked <- local_govuk()
  expect_error(hmrc_tax_gap(1), "`tax` must be")
  expect_error(hmrc_tax_gap(tax_year = "last"), "or \"latest\"")
  expect_length(asked(), 0)
  serve("tax-gap", fixture("tax-gap.xlsx"))
  expect_error(quiet(hmrc_tax_gap("Beer")), "Excise duty")
  x <- quiet(hmrc_tax_gap("vat", c("latest", "2005-06")))
  expect_equal(x$tax_year, c("2005-06", "2024-25"))
  expect_equal(x$gap_gbp_bn, c(11.9, 12.1))
})
