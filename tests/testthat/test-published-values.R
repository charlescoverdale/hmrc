# Figures typed in from HMRC's own files on 26 December 2026. All are for
# periods that HMRC no longer revises, so a difference means a wrong reading.

live <- function() {
  skip_on_cran()
  skip_if_offline("www.gov.uk")
}
value <- function(x, col, ...) {
  x <- as.data.frame(x)
  for (n in names(list(...))) x <- x[x[[n]] %in% list(...)[[n]], ]
  x[[col]]
}

test_that("monthly series match HMRC's tables, and start when the help says", {
  live()
  vat <- quiet(hmrc_vat())
  d <- as.Date("1992-08-01")
  expect_equal(value(vat, "receipts_gbp_m", date = d, measure = "payments"), 4949)
  expect_equal(value(vat, "receipts_gbp_m", date = d, measure = "repayments"), -2083)
  expect_equal(value(vat, "receipts_gbp_m", date = d, measure = "import_vat"), 1645)
  expect_equal(value(vat, "receipts_gbp_m", date = d, measure = "home_vat"), 2866)
  expect_equal(value(vat, "receipts_gbp_m", date = d, measure = "total"), 4511)
  first <- function(x, by) {
    x <- as.data.frame(x)[!is.na(x$receipts_gbp_m), ]
    vapply(split(format(x$date, "%Y-%m"), x[[by]]), min, "")
  }
  expect_equal(first(vat, "measure"),
               c(home_vat = "1989-04", import_vat = "1989-04", payments = "1992-08",
                 repayments = "1992-08", total = "1973-04"))

  fuel <- quiet(hmrc_fuel_duties())
  d <- as.Date("1990-01-01")
  expect_equal(value(fuel, "receipts_gbp_m", date = d, fuel = "petrol"), 519.565)
  expect_equal(value(fuel, "receipts_gbp_m", date = d, fuel = "diesel"), 159.047)
  expect_equal(value(fuel, "receipts_gbp_m", date = d, fuel = "other"), 10.203 + 8.376, tolerance = 1e-6)
  expect_equal(value(fuel, "receipts_gbp_m", date = d, fuel = "total"), 696.568)
  expect_equal(unique(unname(first(fuel, "fuel"))), "1990-01")

  tob <- quiet(hmrc_tobacco_duties())
  d <- as.Date("2019-03-01")
  expect_equal(value(tob, "receipts_gbp_m", date = d, product = "cigarettes"), 749.59685089)
  expect_equal(value(tob, "receipts_gbp_m", date = d, product = "cigars"), 4.72872, tolerance = 1e-6)
  expect_equal(value(tob, "receipts_gbp_m", date = d, product = "hand_rolling"), 110.69752442)
  expect_equal(value(tob, "receipts_gbp_m", date = d, product = "total"), 866.43403861)
  expect_equal(unique(unname(first(tob, "product"))), "1991-02")

  prop <- quiet(hmrc_property_transactions(type = "residential"))
  d <- as.Date("2005-04-01")
  expect_equal(value(prop, "transactions", date = d, nation = "england"), 88840)
  expect_equal(value(prop, "transactions", date = d, nation = "scotland"), 10540)
  expect_equal(value(prop, "transactions", date = d, nation = "wales"), 4520)
  expect_equal(value(prop, "transactions", date = d, nation = "northern_ireland"), 3290)
  expect_equal(value(prop, "transactions", date = d, nation = "uk"), 107190)
})

test_that("annual series match HMRC's tables, and start when the help says", {
  live()
  cgt <- quiet(hmrc_capital_gains())
  y <- "2007-08"
  expect_equal(value(cgt, "value", tax_year = y, measure = "taxpayers_individuals_thousands"), 250)
  expect_equal(value(cgt, "value", tax_year = y, measure = "males_pct"), 59)
  expect_equal(value(cgt, "value", tax_year = y, measure = "gains_individuals_gbp_m"), 20874)
  expect_equal(value(cgt, "value", tax_year = y, measure = "tax_trusts_gbp_m"), 733)
  expect_equal(value(cgt, "value", tax_year = y, measure = "gains_total_gbp_m"), 22784)
  expect_equal(value(cgt, "value", tax_year = y, measure = "tax_total_gbp_m"), 7694)
  men <- as.data.frame(cgt)[cgt$measure == "males_pct" & !is.na(cgt$value), ]
  expect_equal(min(men$tax_year), "2004-05")

  sd <- quiet(hmrc_stamp_duty())
  got <- as.data.frame(sd)[sd$tax_year == "2003-04", ]
  expect_equal(stats::setNames(got$receipts_gbp_m, got$type)[
    c("sdlt_property", "sdlt_leases", "sdlt_total", "sdrt", "stamp_duty", "shares_total", "total")],
    c(sdlt_property = 4585, sdlt_leases = 405, sdlt_total = 4985, sdrt = 2270,
      stamp_duty = 290, shares_total = 2560, total = 7545))

  pb <- quiet(hmrc_patent_box("2013-14"))
  expect_equal(c(pb$companies, pb$relief_gbp_m), c(835, 376))
  film <- quiet(hmrc_creative_industries("film", "2006-07"))
  expect_equal(film$relief_gbp_m, 65)
  rd <- quiet(hmrc_rd_credits())
  expect_equal(value(rd, "value", tax_year = "2016-17", measure = "amount_gbp_m",
                     scheme = c("rdec", "sme", "total")), c(2225, 2265, 4490))
  expect_equal(value(rd, "value", tax_year = "2016-17", measure = "claims",
                     scheme = c("rdec", "sme", "total")), c(7575, 45440, 53015))
})

test_that("the months of each tax year add up to HMRC's annual receipts", {
  live()
  out  <- quiet(hmrc_tax_receipts())
  path <- quiet(download_cached(hmrc_meta(out)$attachment_url))
  raw  <- read_sheet_raw(path, "Receipts_Annually")
  hdr  <- find_row(raw, "receipts by financial year")[1]
  heads <- clean_header(unlist(raw[hdr, ]))
  years <- parse_tax_year(raw[[1]])
  fy <- function(d) {
    y <- as.integer(format(d, "%Y")) - (as.integer(format(d, "%m")) < 4L)
    sprintf("%d-%02d", y, (y + 1L) %% 100L)
  }
  out$year <- fy(out$date)
  whole <- names(which(tapply(out$date, out$year, function(d) length(unique(d))) == 12L))
  expect_gt(length(whole), 0L)
  for (h in names(NS_COL_MAP)) {
    j <- match(tolower(h), tolower(heads))
    if (is.na(j)) next
    x <- out[out$tax_head == NS_COL_MAP[[h]] & out$year %in% whole, ]
    months <- tapply(x$receipts_gbp_m, x$year, sum, na.rm = TRUE)
    annual <- parse_num(raw[[j]][match(names(months), years)])
    annual[is.na(annual)] <- 0
    # Both are rounded to GBP 1m
    expect_lt(max(abs(months - annual)), 7, label = h)
  }
})
