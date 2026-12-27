# Download HMRC VAT receipts

Downloads and tidies the HMRC VAT Annual Statistics bulletin, which
reports monthly VAT receipts broken down into payments, repayments,
import VAT, and home VAT. Monthly data runs from April 1973; the
bulletin is published annually (December).

## Usage

``` r
hmrc_vat(measure = NULL, start = NULL, end = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/value-added-tax-vat-annual-statistics>

## Arguments

- measure:

  Character vector or `NULL` (default = all measures). Valid values:
  `"total"`, `"payments"`, `"repayments"`, `"import_vat"`, `"home_vat"`.

- start:

  Character `"YYYY-MM"` or a `Date` object.

- end:

  Character `"YYYY-MM"` or a `Date` object.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns `date`, `measure`, `description`,
`receipts_gbp_m`. Repayments are negative.

## Details

`total` is net of repayments: it is `payments` plus `repayments` (which
are negative) plus `import_vat`, and `home_vat` is the first two
together.

Only the total goes back to April 1973. Import and home VAT start in
April 1989, and payments and repayments in August 1992. Earlier months
are `NA`. From January 2021, import VAT collected via postponed VAT
accounting is recorded within payments and repayments rather than the
import VAT column.

HMRC treats the latest financial year as provisional until its annual
accounts are published.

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
[`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md),
[`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md),
[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  vat <- hmrc_vat(measure = c("total", "repayments"), start = "2024-01")
  head(vat)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> ℹ Resolving download URL from GOV.UK Content API

#> ✔ Resolving download URL from GOV.UK Content API [2.1s]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [697ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [85ms]
#> 
#> # VAT annual statistics (monthly receipts)
#> # Source: https://www.gov.uk/government/statistics/value-added-tax-vat-annual-statistics
#> # Fetched 2026-12-27 07:29:41 UTC | Vintage: latest | Cells: cash | Freq: monthly | 6 rows x 4 cols
#> 
#>         date    measure    description receipts_gbp_m
#> 1 2024-01-01 repayments VAT repayments          -8670
#> 2 2024-02-01 repayments VAT repayments         -10033
#> 3 2024-03-01 repayments VAT repayments          -8361
#> 4 2024-04-01 repayments VAT repayments          -9241
#> 5 2024-05-01 repayments VAT repayments         -10938
#> 6 2024-06-01 repayments VAT repayments          -7887
options(op)
# }
```
