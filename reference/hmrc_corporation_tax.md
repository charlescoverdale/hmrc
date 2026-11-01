# Download HMRC Corporation Tax receipts by type

Downloads and tidies the HMRC Corporation Tax Statistics annual
publication, reporting receipts broken down by tax type for the most
recent six financial years. Published annually in September.

## Usage

``` r
hmrc_corporation_tax(cache = TRUE)
```

## Source

<https://www.gov.uk/government/collections/analyses-of-corporation-tax-receipts-and-liabilities>

## Arguments

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns `tax_year`, `type`, `description`,
`receipts_gbp_m`.

## Details

Some levies (e.g. Residential Property Developer Tax, Electricity
Generators Levy) were introduced mid-series and have `NA` values for
earlier years.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md),
[`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md),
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
  ct <- hmrc_corporation_tax()
  ct[ct$type == "all_corporate_taxes", ]
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [177ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [940ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [66ms]
#> 
#> # Corporation Tax statistics
#> # Source: https://www.gov.uk/government/statistics/corporation-tax-statistics-2026
#> # Fetched 2026-11-01 14:05:08 UTC | Vintage: latest | Cells: cash | Freq: annual | 6 rows x 4 cols
#> 
#>   tax_year                type         description receipts_gbp_m
#> 1  2020-21 all_corporate_taxes All Corporate Taxes       54238.08
#> 2  2021-22 all_corporate_taxes All Corporate Taxes       67548.22
#> 3  2022-23 all_corporate_taxes All Corporate Taxes       84595.59
#> 4  2023-24 all_corporate_taxes All Corporate Taxes       93694.90
#> 5  2024-25 all_corporate_taxes All Corporate Taxes       96917.48
#> 6  2025-26 all_corporate_taxes All Corporate Taxes      100410.65
options(op)
# }
```
