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
#> ✖ Resolving download URL from GOV.UK Content API [514ms]
#> 
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [117ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [177ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [46ms]
#> 
#> # Corporation Tax statistics
#> # Source: https://www.gov.uk/government/statistics/corporation-tax-statistics-2025
#> # Fetched 2026-09-13 19:24:15 UTC | Vintage: latest | Cells: cash | Freq: annual | 6 rows x 4 cols
#> 
#>   tax_year                type         description receipts_gbp_m
#> 1  2019-20 all_corporate_taxes All Corporate Taxes          66025
#> 2  2020-21 all_corporate_taxes All Corporate Taxes          54238
#> 3  2021-22 all_corporate_taxes All Corporate Taxes          67548
#> 4  2022-23 all_corporate_taxes All Corporate Taxes          84595
#> 5  2023-24 all_corporate_taxes All Corporate Taxes          93675
#> 6  2024-25 all_corporate_taxes All Corporate Taxes          97161
options(op)
# }
```
