# Download HMRC Inheritance Tax liabilities by estate band

Downloads and tidies HMRC Table 12.1a of the Inheritance Tax Liabilities
Statistics: numbers of estates, tax due, average tax, and average
effective tax rate, broken down by net-estate band, for the latest
published year of death. Published annually in July, about two years
after the end of the year of death because estates take time to settle.

## Usage

``` r
hmrc_inheritance_tax(cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/inheritance-tax-liabilities-statistics>

## Arguments

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` (long format) with columns:

- tax_year:

  Character. Year of death, e.g. `"2022-23"`.

- estate_band_lower_gbp:

  Numeric. Lower limit of the net-estate band in pounds.

- estate_band:

  Character. Plain-English label, e.g. `"GBP 0-100k"`, `"Total"`.

- measure:

  Character. One of `"number_not_taxed"`, `"number_taxed"`,
  `"tax_due_gbp_m"`, `"avg_tax_gbp"`, `"effective_rate_pct"` (in per
  cent).

- value:

  Numeric. Value, with `[z]` (no tax due to NRB) and `[c]` (disclosure
  suppression) returned as `NA`.

## Details

The table covers estates reported to HMRC. Since January 2022 many
estates that owe no tax need not be reported, so `number_not_taxed` is
not a count of all untaxed estates, and is not comparable with years
before 2021-22.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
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
  iht <- hmrc_inheritance_tax()
  iht[iht$estate_band == "Total", ]
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [158ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [327ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [24ms]
#> 
#> # Inheritance Tax liabilities statistics (Table 12.1a)
#> # Source: https://www.gov.uk/government/statistics/inheritance-tax-liabilities-statistics
#> # Fetched 2026-12-26 10:47:07 UTC | Vintage: latest | Cells: liabilities | Freq: annual | 5 rows x 5 cols
#> 
#>    tax_year estate_band_lower_gbp estate_band            measure  value
#> 91  2023-24                    NA       Total        avg_tax_gbp 231000
#> 92  2023-24                    NA       Total effective_rate_pct     13
#> 93  2023-24                    NA       Total   number_not_taxed  38000
#> 94  2023-24                    NA       Total       number_taxed  30400
#> 95  2023-24                    NA       Total      tax_due_gbp_m   7030
options(op)
# }
```
