# Download HMRC Income Tax liabilities by income range

Downloads and tidies HMRC Table 2.5, which reports the number of Income
Tax payers and their liabilities grouped by total income range, for each
available tax year. Numbers of taxpayers are in thousands; amounts are
in millions of pounds unless otherwise noted. Published annually in
May/June.

## Usage

``` r
hmrc_income_tax_stats(tax_year = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range>

## Arguments

- tax_year:

  Character vector or `NULL` (default = all years). Filter to specific
  tax years, e.g. `"2023-24"`.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns `tax_year`, `income_range`,
`income_lower_gbp`, `taxpayers_thousands`, `total_income_gbp_m`,
`tax_liability_gbp_m`, `average_rate_pct` (in per cent),
`average_tax_gbp`, and `estimate` (`"outturn"` or `"projection"`).

## Details

The earliest tax year is outturn from the Survey of Personal Incomes;
later years are HMRC projections from that survey. The `estimate` column
marks which is which. Values suppressed for small sample sizes are
returned as `NA`.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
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
  it <- hmrc_income_tax_stats()
  it[it$income_range == "All Ranges", ]
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [178ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [767ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [56ms]
#> 
#> # Income Tax liabilities by income range (Table 2.5)
#> # Source: https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range
#> # Fetched 2026-11-01 14:05:12 UTC | Vintage: latest | Cells: liabilities | Freq: annual | 4 rows x 9 cols
#> 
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
