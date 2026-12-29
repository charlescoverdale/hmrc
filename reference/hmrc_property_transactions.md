# Monthly property sales in the UK

The number of property transactions completed each month, residential
and non-residential, for the UK and each nation since April 2005. HMRC
counts the tax returns that buyers send: Stamp Duty Land Tax in England
and Northern Ireland, and its counterparts in Scotland and Wales.

## Usage

``` r
hmrc_property_transactions(
  type = "all",
  nation = NULL,
  start = NULL,
  end = NULL,
  cache = TRUE,
  adjusted = FALSE
)
```

## Source

HMRC, [monthly property transactions completed in the UK with value of
GBP 40,000 or
above](https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above).
Open Government Licence v3.0.

## Arguments

- type:

  `"all"` for both types, `"residential"` or `"non_residential"`.

- nation:

  One or more of `"uk"`, `"england"`, `"scotland"`, `"wales"` and
  `"northern_ireland"`, or `NULL` for all of them.

- start, end:

  First and last month: text like `"2024-04"`, or a `Date`. `NULL` means
  the start or end of the table.

- cache:

  `TRUE` uses the saved file if HMRC has not published a newer one.
  `FALSE` downloads it again. See
  [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md).

- adjusted:

  `TRUE` for the seasonally adjusted figures for the UK.

## Value

A data frame with one row for each month, nation and type:

- date:

  First day of the month (`Date`)

- nation:

  As in the `nation` argument

- type:

  `"residential"` or `"non_residential"`

- transactions:

  Number of transactions

- provisional:

  `TRUE` if HMRC marks the month as provisional

`attr(x, "source")` holds the address of the file and the date HMRC
published it.

## Details

Sales of GBP 40,000 or more are counted, in the month they were
completed. HMRC says that is on average two to four months after an
offer is made. Numbers are rounded to the nearest 10.

**Provisional months.** The latest month is an estimate, made before all
returns are in, and HMRC says figures settle after about three months.
`provisional` marks the months that HMRC marks.

**Seasonal adjustment.** Sales rise in summer and fall in winter. By
default the figures are not adjusted for this, so compare a month with
the same month a year before. `adjusted = TRUE` gives HMRC's headline
figures, which are adjusted. HMRC publishes those for the UK only.

**Comparisons over time.** Since 1 March 2019 buyers in England and
Northern Ireland have had 14 days to send the return, not 30. HMRC says
that their figures from before and after that date are not directly
comparable.

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  x <- hmrc_property_transactions("residential", nation = "scotland", start = "2025-01")
  head(x)
})
#> Downloading MPT_Tab_Nov_26.ods from GOV.UK.
#> # Monthly property transactions completed in the UK, published 2026-11-27
#> # https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above
#>         date   nation        type transactions provisional
#> 1 2025-01-01 scotland residential         7030       FALSE
#> 2 2025-02-01 scotland residential         6260       FALSE
#> 3 2025-03-01 scotland residential         7820       FALSE
#> 4 2025-04-01 scotland residential         7780       FALSE
#> 5 2025-05-01 scotland residential         9150       FALSE
#> 6 2025-06-01 scotland residential         9790       FALSE
options(op)
# }
```
