# Download HMRC stamp duty receipts

Downloads and tidies the HMRC Annual Stamp Tax Statistics, covering
Stamp Duty Land Tax (SDLT), Stamp Duty Reserve Tax (SDRT) on shares, and
other stamp duties. Annual data from 2003-04 to the most recent
financial year, published each December.

## Usage

``` r
hmrc_stamp_duty(type = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/uk-stamp-tax-statistics>

## Arguments

- type:

  Character vector or `NULL` (default = all types). Valid values:
  `"sdlt_property"`, `"sdlt_leases"`, `"sdlt_total"`, `"sdrt"`,
  `"stamp_duty"`, `"shares_total"`, `"total"`.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns `tax_year`, `type`, `description`,
`receipts_gbp_m` (rounded to nearest GBP 5m by HMRC).

## Details

`sdlt_total` is SDLT on all property; `shares_total` is Stamp Duty
Reserve Tax plus Stamp Duty on share documents; `total` is all stamp
taxes. Land transaction taxes were devolved to Scotland (LBTT) in April
2015 and Wales (LTT) in April 2018, so SDLT after those dates covers
England and Northern Ireland only.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md),
[`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md),
[`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md),
[`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md),
[`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md),
[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md),
[`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  sd <- hmrc_stamp_duty(type = c("sdlt_total", "total"))
  tail(sd)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [156ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [1000ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [208ms]
#> 
#> # UK Stamp Tax statistics
#> # Source: https://www.gov.uk/government/statistics/uk-stamp-tax-statistics
#> # Fetched 2026-12-26 10:47:13 UTC | Vintage: latest | Cells: cash | Freq: annual | 6 rows x 4 cols
#> 
#>    tax_year  type       description receipts_gbp_m
#> 41  2020-21 total Total stamp taxes          12345
#> 42  2021-22 total Total stamp taxes          18465
#> 43  2022-23 total Total stamp taxes          19130
#> 44  2023-24 total Total stamp taxes          14815
#> 45  2024-25 total Total stamp taxes          18205
#> 46  2025-26 total Total stamp taxes          19890
options(op)
# }
```
