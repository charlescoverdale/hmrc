test_that("figures match HMRC's bulletin of 27 November 2026", {
  serve("property", fixture("property.ods"))
  october <- function(...) {
    x <- quiet(hmrc_property_transactions(..., start = "2026-09", end = "2026-10"))
    expect_equal(x$date, as.Date(c("2026-09-01", "2026-10-01")))
    x$transactions
  }
  expect_equal(october("residential", adjusted = TRUE), c(94420, 92310))
  expect_equal(october("residential", "UK"), c(98530, 105450))
  expect_equal(october("non_residential", "uk", adjusted = TRUE), c(10250, 11050))
  expect_equal(october("non_residential", "uk"), c(10520, 11730))
  expect_equal(october("residential", "northern_ireland"), c(2390, 2470))
})

test_that("the nations add up to the UK, and provisional months are marked", {
  x <- quiet(read_property(fixture("property.ods"), PROPERTY_NATIONS))
  expect_equal(nrow(x), 22 * 5 * 2)
  uk <- x$nation == "uk"
  nations <- tapply(x$transactions[!uk], list(x$date[!uk], x$type[!uk]), sum)
  whole <- tapply(x$transactions[uk], list(x$date[uk], x$type[uk]), sum)
  # Each figure is rounded to the nearest 10
  expect_lte(max(abs(nations - whole)), 20)
  expect_equal(unique(x$date[x$provisional]), as.Date(c("2026-08-01", "2026-09-01", "2026-10-01")))
})

test_that("adjusted and unadjusted figures are never mixed up", {
  gone <- function(x) {
    x[x == "UK (seasonally adjusted)"] <- "Something else"
    x
  }
  serve("property", edited("property.ods", "Residential_monthly", gone))
  expect_error(quiet(hmrc_property_transactions(adjusted = TRUE)), "something else", class = "hmrc_error_schema")
  expect_error(hmrc_property_transactions(nation = "wales", adjusted = TRUE), "UK only")
})

test_that("arguments that make no sense stop at once", {
  asked <- local_govuk()
  expect_error(hmrc_property_transactions("houses"), "`type` must be one of")
  expect_error(hmrc_property_transactions(NULL), "`type` must be one of")
  expect_error(hmrc_property_transactions(nation = c("uk", "cornwall")), "Got \"cornwall\"")
  expect_error(hmrc_property_transactions(nation = character()), "`nation` must be")
  expect_error(hmrc_property_transactions(adjusted = NA), "`adjusted` must be")
  expect_error(hmrc_property_transactions(end = "June"), "`end` must be one month")
  expect_length(asked(), 0)
})
