receipts <- quiet(read_receipts(fixture("receipts.ods")))
value <- function(tax, month) {
  receipts$receipts_gbp_m[receipts$tax_head == tax & receipts$date == as.Date(paste0(month, "-01"))]
}

test_that("figures match HMRC's table", {
  serve("receipts", fixture("receipts.ods"))
  x <- quiet(hmrc_tax_receipts(c("VAT", "income_tax"), start = "2026-10", end = as.Date("2026-11-20")))
  expect_equal(x$date, as.Date(c("2026-10-01", "2026-11-01", "2026-10-01", "2026-11-01")))
  expect_equal(x$tax_head, c("income_tax", "income_tax", "vat", "vat"))
  expect_equal(x$receipts_gbp_m, c(23373, 23134, 20172, 17361))
  expect_equal(attr(x, "source")$published, as.Date("2026-12-22"))
  expect_equal(value("sdlt", "2025-04"), 1306)
  # A cell that HMRC marks [X]
  expect_equal(value("bank_payroll_tax", "2025-04"), NA_real_)
})

test_that("the months add up to HMRC's own totals", {
  # Annual bulletin, 22 December 2026: GBP 937.8 billion in 2025 to 2026
  year <- receipts[receipts$date < as.Date("2026-04-01"), ]
  expect_equal(sum(year$receipts_gbp_m[year$tax_head == "total_receipts"]) / 1000, 937.8, tolerance = 1e-4)
  # Monthly bulletin: April to November 2026, GBP 617.3 billion, of which VAT 128.0
  since <- receipts[receipts$date >= as.Date("2026-04-01"), ]
  expect_equal(round(sum(since$receipts_gbp_m[since$tax_head == "total_receipts"]) / 1000, 1), 617.3)
  expect_equal(round(sum(since$receipts_gbp_m[since$tax_head == "vat"]) / 1000, 1), 128)

  # Every tax, against the annual table in the same file (both rounded to GBP 1m)
  annual <- read_sheet(fixture("receipts.ods"), "Receipts_Annually")
  header <- label_key(unlist(annual[annual$X1 %in% "Table 2 HMRC Receipts by financial year", ]))
  total <- unlist(annual[annual$X1 %in% "2025 to 2026", ])[match(label_key(TAX_HEADS$label), header)]
  total <- suppressWarnings(as.numeric(total))
  months <- tapply(year$receipts_gbp_m, year$tax_head, sum, na.rm = TRUE)[TAX_HEADS$tax_head]
  expect_equal(sum(is.na(total)), 2)
  expect_lt(max(abs(months - total), na.rm = TRUE), 7)
})

test_that("the list of taxes has every series in the table", {
  heads <- hmrc_list_tax_heads()
  expect_setequal(heads$tax_head, receipts$tax_head)
  expect_equal(anyDuplicated(label_key(TAX_HEADS$label)), 0)
  # The four taxes that HMRC's bulletin lists as environmental
  expect_setequal(heads$tax_head[heads$category == "environment"],
                  c("landfill_tax", "climate_change_levy", "aggregates_levy", "plastic_packaging_tax"))
  none <- tapply(is.na(receipts$receipts_gbp_m), receipts$tax_head, all)
  expect_true(all(none[heads$tax_head[is.na(heads$available_from)]]))
})

test_that("a renamed, new or missing column is never a silent gap", {
  header <- function(from, to) function(x) {
    x[x == from] <- to
    x
  }
  # Small differences in the label do not matter
  serve("receipts", edited("receipts.ods", "Receipts_Monthly", header("Wines Duties", "Wine duty [note 3]")))
  expect_equal(quiet(hmrc_tax_receipts("wine_duty", end = "2025-04"))$receipts_gbp_m, value("wine_duty", "2025-04"))

  serve("receipts", edited("receipts.ods", "Receipts_Monthly", header("Misc", "Vaping Products Duty")))
  quiet(expect_message(x <- hmrc_tax_receipts("vaping_products_duty"), "New in HMRC's table"))
  expect_equal(nrow(x), 20)
  expect_error(quiet(hmrc_tax_receipts("miscellaneous")), "Not in HMRC's current table")

  serve("receipts", edited("receipts.ods", "Receipts_Monthly", header("Beer Duties", "Ale and lager")))
  expect_warning(quiet(hmrc_tax_receipts()), "no longer has a column for \"beer_duty\"")
  expect_error(quiet(hmrc_tax_receipts("beer_duty")), "ale_and_lager")

  serve("receipts", edited("receipts.ods", "Receipts_Monthly", header("Beer Duties", "Cider Duties")))
  expect_error(quiet(hmrc_tax_receipts("vat")), "cider_duty", class = "hmrc_error_schema")

  serve("receipts", edited("receipts.ods", "Receipts_Monthly", identity, rename = "Monthly"))
  e <- expect_error(quiet(hmrc_tax_receipts("vat")), "sheet \"receipts monthly\".*Receipts_Annually", class = "hmrc_error_schema")
  # One message, and not that the file cannot be read
  expect_no_match(conditionMessage(e), "could not be read")
})

test_that("odd rows and cells are reported", {
  cell <- function(row, column, to) function(x) {
    x[which(x$X1 == row), column] <- to
    x
  }
  serve("receipts", edited("receipts.ods", "Receipts_Monthly", cell("November 2026", 1, "Novembre 2026")))
  expect_warning(x <- quiet(hmrc_tax_receipts("vat")), "Novembre 2026")
  expect_equal(max(x$date), as.Date("2026-10-01"))

  serve("receipts", edited("receipts.ods", "Receipts_Monthly", cell("June 2025", 1, "May 2025")))
  expect_error(quiet(hmrc_tax_receipts("vat")), "2025-05", class = "hmrc_error_schema")

  serve("receipts", edited("receipts.ods", "Receipts_Monthly", cell("May 2025", 3, "about 60,000")))
  expect_warning(x <- quiet(hmrc_tax_receipts("total_receipts", end = "2025-06")), "about 60,000")
  expect_equal(x$receipts_gbp_m, c(80854, NA, 67113))
})

test_that("arguments that make no sense stop at once", {
  asked <- local_govuk()
  expect_error(hmrc_tax_receipts(tax = 1), "tax.*hmrc_list_tax_heads")
  expect_error(hmrc_tax_receipts(tax = character()), "Got nothing")
  expect_error(hmrc_tax_receipts(tax = NA_character_), "Got NA")
  for (bad in list("2025-13", "2025", 2025, NA, as.Date(NA), c("2025-01", "2025-02"), mean)) {
    expect_error(hmrc_tax_receipts(start = bad), "`start` must be one month")
  }
  expect_error(hmrc_tax_receipts(start = c("2025-04", "x")), 'Got "2025-04", "x"', fixed = TRUE)
  expect_error(hmrc_tax_receipts(start = "2025-04", end = "2025-01"), "later than `end`")
  expect_error(hmrc_tax_receipts(cache = "yes"), "`cache` must be")
  expect_length(asked(), 0)
})

test_that("months outside the table give no rows, the usual columns and a warning", {
  serve("receipts", fixture("receipts.ods"))
  expect_warning(x <- quiet(hmrc_tax_receipts("vat", end = "1999-01")), "2025-04 to 2026-11")
  # Only part of the period is in the table
  expect_warning(y <- quiet(hmrc_tax_receipts("vat", start = "2010-04", end = "2025-06")),
                 "does not have all.*2025-04 to 2026-11")
  expect_equal(nrow(y), 3)
  expect_warning(y <- quiet(hmrc_tax_receipts("vat", start = "2026-04", end = "2027-03")), "does not have all")
  expect_equal(nrow(y), 8)
  expect_no_warning(quiet(hmrc_tax_receipts("vat", start = "2025-04", end = "2026-11")))
  full <- quiet(hmrc_tax_receipts("vat"))
  expect_equal(nrow(x), 0)
  expect_identical(lapply(x, class), lapply(full, class))
  expect_output(print(x), "published 2026-12-22")
})

test_that("month and year labels are read in any form and language setting", {
  expect_equal(parse_month(c("August 2026 [provisional]", "Sept. 2020", "march 2021 (revised)", "Month", NA, "13 2026")),
               as.Date(c("2026-08-01", "2020-09-01", "2021-03-01", NA, NA, NA)))
  expect_equal(parse_tax_year(c("2023 to 2024", "2023-24", "2023/24 [note 1]", "1999-00", "2023-25", "2006-2008", "x")),
               c("2023-24", "2023-24", "2023-24", "1999-00", NA, NA, NA))
  expect_equal(quiet(parse_number(c("1,234 [r]", "[X]", "<0.1", "-85", "14.1%", "\u00a312"), "x")),
               c(1234, NA, NA, -85, 14.1, 12))
})
