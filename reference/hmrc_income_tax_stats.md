# Income Tax by income range

How many people pay Income Tax, what their income is and how much tax
they owe, by range of income, from HMRC's Table 2.5. A new edition comes
out each summer.

## Usage

``` r
hmrc_income_tax_stats(tax_year = NULL, cache = TRUE)
```

## Source

HMRC, [Table 2.5 Income Tax liabilities by income
range](https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range).
Open Government Licence v3.0.

## Arguments

- tax_year:

  One or more tax years, such as `"2023-24"`, or `NULL` for all in the
  table.

- cache:

  `TRUE` uses the saved file if HMRC has not published a newer one.
  `FALSE` downloads it again. See
  [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md).

## Value

A data frame with one row for each tax year and income range:

- tax_year:

  Such as `"2023-24"`, April to April

- income_range:

  Lower limit of the range in pounds, as text. `"2000000+"` is the top
  range and `"All Ranges"` the total

- income_lower_gbp:

  The lower limit as a number, `NA` for the total

- taxpayers_thousands:

  People who pay Income Tax, in thousands

- total_income_gbp_m:

  Their total income, GBP million

- tax_liability_gbp_m:

  Income Tax due, GBP million

- average_rate_pct:

  Income Tax as a per cent of total income

- average_tax_gbp:

  Average Income Tax for each taxpayer, in pounds

- estimate:

  `"outturn"` if measured, `"projection"` if projected

`attr(x, "source")` holds the address of the file and the date HMRC
published it.

## Details

The first year in the table is measured, from the Survey of Personal
Incomes, a sample of HMRC's records. The later years are HMRC's
projections from that survey. `estimate` says which is which. The July
2026 edition covers 2023-24 to 2026-27, and only 2023-24 is measured.

These are liabilities: the tax due on a year's income, whenever it is
paid. They will not match the cash in
[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md).
Only people who pay Income Tax are counted, and income is their total
income before tax. HMRC rounds the figures, so the ranges may not add up
exactly to `"All Ranges"`.

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  x <- hmrc_income_tax_stats()
  x[x$income_range == "All Ranges", ]
})
#> Downloading Table_2.5_Income_Tax_liabilites_by_income_range.ods from GOV.UK.
#> # Table 2.5 Income Tax liabilities by income range, published 2026-07-15
#> # https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range
#>    tax_year income_range income_lower_gbp taxpayers_thousands
#> 12  2023-24   All Ranges               NA               36700
#> 24  2024-25   All Ranges               NA               38600
#> 36  2025-26   All Ranges               NA               39800
#> 48  2026-27   All Ranges               NA               40800
#>    total_income_gbp_m tax_liability_gbp_m average_rate_pct average_tax_gbp
#> 12            1530000              274000             17.9            7470
#> 24            1660000              304000             18.3            7870
#> 36            1760000              329000             18.7            8260
#> 48            1830000              347000             19.0            8510
#>      estimate
#> 12    outturn
#> 24 projection
#> 36 projection
#> 48 projection
options(op)
# }
```
