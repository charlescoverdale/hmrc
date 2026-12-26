# Download HMRC tax gap estimates

Downloads and tidies the HMRC Measuring Tax Gaps tables: estimates of
the difference between the tax that should in theory be paid and the tax
actually collected, by tax, taxpayer type and component. Since the 2026
edition HMRC publishes a consistent time series from 2005-06, and every
edition revises earlier years. Published annually in June.

## Usage

``` r
hmrc_tax_gap(tax = NULL, tax_year = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/measuring-tax-gaps>

## Arguments

- tax:

  Character vector or `NULL` (default = all taxes). Filter on the `tax`
  column: `"VAT"`, `"Excise duty"`,
  `"Income Tax, NICs, Capital Gains Tax"`, `"Corporation Tax"`,
  `"Other taxes"`, `"Total tax gap"`.

- tax_year:

  Character vector, `"latest"`, or `NULL` (default = all years). Filter
  to specific tax years, e.g. `"2024-25"`.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns:

- tax_year:

  Character. Tax year, e.g. `"2024-25"`.

- tax:

  Character. Tax group, e.g. `"VAT"`, `"Corporation Tax"`.

- type:

  Character. Sub-group, e.g. `"Self Assessment"`, `"Tobacco duty"`, or
  the group total.

- component:

  Character. Taxpayer group or duty, e.g. `"Small businesses"`,
  `"Cigarette duty"`.

- gap_pct:

  Numeric. Tax gap as a per cent of theoretical liabilities (Table 1.1).

- gap_gbp_bn:

  Numeric. Tax gap in GBP billion (Table 1.2).

## Details

Rows that appear only in the GBP table (avoidance and hidden economy
components) have `gap_pct` of `NA`. Estimates HMRC shows as `<0.1`
(below GBP 0.05bn) are returned as `NA`. Each June edition revises the
whole series, so results change between editions;
[`hmrc_meta()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_meta.md)
records the edition's publication date. HMRC says about two thirds of
the tax gap in 2023-24 and 2024-25 is projected, not measured.

Totals and subtotals are rows too, with a `component` that starts with
"Total". Leave them out before adding up or ranking components, but keep
VAT, which has a total only.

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
[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md),
[`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  gap <- hmrc_tax_gap(tax = "Total tax gap")
  tail(gap)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [154ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [179ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [152ms]
#> 
#> # Measuring Tax Gaps
#> # Source: https://www.gov.uk/government/statistics/measuring-tax-gaps-tables
#> # Fetched 2026-12-26 10:47:14 UTC | Vintage: latest | Cells: estimates | Freq: annual | 6 rows x 6 cols
#> 
#>    tax_year           tax          type     component gap_pct gap_gbp_bn
#> 15  2019-20 Total tax gap Total tax gap Total tax gap     6.0       40.1
#> 16  2020-21 Total tax gap Total tax gap Total tax gap     5.7       36.9
#> 17  2021-22 Total tax gap Total tax gap Total tax gap     6.0       44.6
#> 18  2022-23 Total tax gap Total tax gap Total tax gap     6.6       55.3
#> 19  2023-24 Total tax gap Total tax gap Total tax gap     6.0       52.8
#> 20  2024-25 Total tax gap Total tax gap Total tax gap     6.4       59.2
options(op)
# }
```
