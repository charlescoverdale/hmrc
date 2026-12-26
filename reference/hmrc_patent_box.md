# Download HMRC Patent Box relief statistics

Downloads and tidies Table 1 of the HMRC Patent Box Relief Statistics:
annual number of companies claiming relief under the Patent Box and the
amount of relief (in GBP million). The Patent Box was introduced from 1
April 2013; data runs from 2013-14 to the most recent published year,
which is a projection. Published annually each September.

## Usage

``` r
hmrc_patent_box(tax_year = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/patent-box-reliefs-statistics>

## Arguments

- tax_year:

  Character vector or `NULL` (default = all years). Filter to specific
  tax years, e.g. `"2023-24"`.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns:

- tax_year:

  Character. Tax year, e.g. `"2023-24"`.

- companies:

  Numeric. Number of companies claiming the relief (rounded to nearest 5
  by HMRC).

- relief_gbp_m:

  Numeric. Total relief in millions of pounds.

- status:

  Character. HMRC's label for the year where it gives one (e.g.
  `"projection"` for the latest year), otherwise `NA`.

## Details

HMRC counts each company in the financial year in which its accounting
period ends, not when the relief is paid.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md),
[`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md),
[`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md),
[`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md),
[`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md),
[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md),
[`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  hmrc_patent_box()
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [158ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [500ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [17ms]
#> 
#> # Patent Box reliefs statistics (Table 1)
#> # Source: https://www.gov.uk/government/statistics/patent-box-reliefs-statistics
#> # Fetched 2026-12-26 10:47:09 UTC | Vintage: latest | Cells: accruals | Freq: annual | 12 rows x 4 cols
#> 
#>    tax_year companies relief_gbp_m     status
#> 1   2013-14       835          376       <NA>
#> 2   2014-15      1175          658       <NA>
#> 3   2015-16      1295          770       <NA>
#> 4   2016-17      1425         1047       <NA>
#> 5   2017-18      1545         1142       <NA>
#> 6   2018-19      1575         1164       <NA>
#> 7   2019-20      1600         1240       <NA>
#> 8   2020-21      1610         1198       <NA>
#> 9   2021-22      1635         1317       <NA>
#> 10  2022-23      1645         1428       <NA>
#> 11  2023-24      1695         1857       <NA>
#> 12  2024-25      1735         2283 projection
options(op)
# }
```
