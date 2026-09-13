# Download HMRC R&D tax credit statistics

Downloads and tidies the HMRC Research and Development Tax Credits
Statistics publication, covering the SME R&D Relief and Research and
Development Expenditure Credit (RDEC) schemes. Annual data runs from
2000-01 to the most recent financial year, published annually in
September.

## Usage

``` r
hmrc_rd_credits(scheme = NULL, measure = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/corporate-tax-research-and-development-tax-credit>

## Arguments

- scheme:

  Character vector or `NULL` (default = all schemes). Valid values:
  `"sme"`, `"rdec"`, `"total"`.

- measure:

  Character vector or `NULL` (default = all measures). Valid values:
  `"claims"`, `"amount_gbp_m"`.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns `tax_year`, `scheme`, `description`,
`measure`, `value`, and `status` (HMRC's revision label, e.g.
`"Unchanged"`, `"Provisional, Revised"`, `"Provisional, Uplifted"`).

## Details

Data before 2003-04 covers only the SME scheme (RDEC was introduced in
2002). Figures for the most recent years are provisional and subject to
revision as late claims are processed; the `status` column carries
HMRC's label. `rdec` is HMRC's "LC & RDEC Total" column and `total` is
HMRC's all-schemes total.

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
  rd <- hmrc_rd_credits(measure = "amount_gbp_m")
  tail(rd)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [371ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [507ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [32ms]
#> 
#> # R&D Tax Credits Statistics
#> # Source: https://www.gov.uk/government/statistics/corporate-tax-research-and-development-tax-credit
#> # Fetched 2026-09-13 19:24:24 UTC | Vintage: latest | Cells: counts/cash | Freq: annual | 6 rows x 6 cols
#> 
#>    tax_year scheme     description      measure value                status
#> 67  2018-19  total All R&D schemes amount_gbp_m  6310             Unchanged
#> 68  2019-20  total All R&D schemes amount_gbp_m  6890             Unchanged
#> 69  2020-21  total All R&D schemes amount_gbp_m  6855               Revised
#> 70  2021-22  total All R&D schemes amount_gbp_m  7600  Provisional, Revised
#> 71  2022-23  total All R&D schemes amount_gbp_m  7690  Provisional, Revised
#> 72  2023-24  total All R&D schemes amount_gbp_m  7555 Provisional, Uplifted
options(op)
# }
```
