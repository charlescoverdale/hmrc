# Files that HMRC could send one day: a changed layout must stop with an error
# that names the problem, never return figures under the wrong label.

site <- function(slug, file, sheets, env = parent.frame()) {
  f <- asset(file)
  local_govuk(stats::setNames(list(page(f)), slug),
              stats::setNames(list(ods_bytes(sheets)), f), env = env)
}
ct_slug <- function() paste0("corporation-tax-statistics-", this_year())

test_that("Corporation Tax rows are read by name, and a repeated one stops", {
  site(ct_slug(), "Corporation_Tax_Data_Tables.ods", list(Table_1A = list(
    "Corporation Tax receipts", c("Type", "2024-25", "2025-26"),
    c("Bank Levy", 1320, 1442), c("Onshore Corporation Tax", 88953, 92895), "End of worksheet")))
  out <- quiet(hmrc_corporation_tax())
  expect_equal(out$type, rep(c("bank_levy", "onshore_ct"), each = 2))
  expect_equal(out$receipts_gbp_m, c(1320, 1442, 88953, 92895))

  site(ct_slug(), "Corporation_Tax_Data_Tables.ods", list(Table_1A = list(
    c("Type", "2024-25", "2025-26"),
    c("Onshore Corporation Tax", 1, 2), c("Onshore Corporation Tax: refunds", 3, 4))))
  expect_error(quiet(hmrc_corporation_tax()), "refunds", class = "hmrc_error_schema")
})

iht <- function(header = NULL, ...) {
  if (is.null(header)) {
    header <- c("Net estate (lower limits)", "2023 to 2024 number not taxed", "2023 to 2024 number taxed",
                "2023 to 2024 tax due (£ million)", "2023 to 2024 average tax (£)",
                "2023 to 2024 average effective tax rate of taxpaying estates (per cent)")
  }
  list(`12_1a` = list("12.1a", header, ...))
}

test_that("Inheritance Tax bands take their limits from the table", {
  slug <- "inheritance-tax-liabilities-statistics"
  site(slug, "table_12_1_final.ods", iht(NULL,
    c("0", 741, "[z]", "[z]", "[z]", "[z]"), c("250,000", 5270, 2300, 32, 13800, 0.04),
    c("1500000", 10, "[c]", 5, 6, 0.2), c("Total estates notified", 6021, 2300, 37, 9, 0.13)))
  out <- quiet(hmrc_inheritance_tax())
  expect_equal(unique(out$estate_band), c("GBP 0-250k", "GBP 250k-1.5m", "GBP 1.5m+", "Total"))
  expect_equal(unique(out$tax_year), "2023-24")
  get <- function(b, m) out$value[out$estate_band == b & out$measure == m]
  expect_equal(get("GBP 250k-1.5m", "effective_rate_pct"), 4)
  expect_equal(get("Total", "effective_rate_pct"), 13)
  expect_equal(get("Total", "number_taxed"), 2300)
  expect_equal(get("GBP 1.5m+", "number_taxed"), NA_real_)
})

test_that("an Inheritance Tax table that has lost a column stops", {
  site("inheritance-tax-liabilities-statistics", "table_12_1_final.ods",
       iht(c("Net estate (lower limits)", "2023 to 2024 number not taxed", "2023 to 2024 number taxed"),
           c("0", 1, 2), c("Total estates notified", 1, 2)))
  expect_error(quiet(hmrc_inheritance_tax()), class = "hmrc_error_schema")
})

test_that("a sheet that has been renamed stops, and lists what is there", {
  site(ct_slug(), "Corporation_Tax_Data_Tables.ods", list(Receipts = list(c("a", "b"))))
  expect_error(quiet(hmrc_corporation_tax()), "Receipts", class = "hmrc_error_schema")
})

mpt <- function(adjusted = "UK (seasonally adjusted)") {
  head <- c("Month and year", "England", "Scotland", "Wales", "Northern Ireland", "UK", adjusted)
  list(Residential_monthly = list(head, c("September 2026", 82850, 8870, 4420, 2390, 98530, 94420),
                                  c("October 2026 [provisional]", 89770, 8360, 4850, 2470, 105450, 92310)),
       `Non-residential_monthly` = list(head, c("September 2026", 9020, 720, 500, 280, 10520, 10250),
                                        c("October 2026 [provisional]", 10150, 660, 560, 360, 11730, 11050)))
}
mpt_slug <- "monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above"

test_that("adjusted and unadjusted transactions are never mixed up", {
  site(mpt_slug, "MPT_Tab.ods", mpt())
  raw <- quiet(hmrc_property_transactions(type = "residential", nation = "uk"))
  adj <- quiet(hmrc_property_transactions(type = "residential", adjusted = TRUE))
  expect_equal(raw$transactions, c(98530, 105450))
  expect_equal(adj$transactions, c(94420, 92310))
  expect_equal(adj$nation, c("uk", "uk"))
  expect_equal(adj$provisional, c(FALSE, TRUE))
  expect_equal(quiet(hmrc_property_transactions(adjusted = TRUE, type = "non_residential"))$transactions,
               c(10250, 11050))
  expect_error(hmrc_property_transactions(nation = "wales", adjusted = TRUE), "UK only")
  expect_error(hmrc_property_transactions(adjusted = NA), "TRUE")
  # Without the adjusted column, stop: do not return the unadjusted one
  site(mpt_slug, "MPT_Tab.ods", mpt("Something else"))
  expect_error(quiet(hmrc_property_transactions(adjusted = TRUE)), class = "hmrc_error_schema")
})
