# Download HMRC R&D tax credit statistics

Downloads and tidies the HMRC Research and Development Tax Credits
Statistics publication, covering the SME R&D Relief and Research and
Development Expenditure Credit (RDEC) schemes and, from 2024-25, the
merged scheme and Enhanced R&D Intensive Support (ERIS). Annual data
runs from 2016-17 to the most recent financial year, published annually
in September.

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

HMRC counts each claim in the financial year in which the company's
accounting period ends, not when the money is paid.

Figures for the most recent years are provisional and subject to
revision as late claims are processed; the `status` column carries
HMRC's label.

For accounting periods beginning on or after 1 April 2024 the SME and
RDEC schemes were replaced by the merged scheme and ERIS. `sme` is
HMRC's "SME Total" column, which includes SME intensives and ERIS;
`rdec` is HMRC's "RDEC & Merged RDEC Total" column ("LC & RDEC Total" in
editions before September 2026), which includes merged-scheme claims by
large companies and SMEs; and `total` is HMRC's all-schemes total.

Do not compare `sme` or `rdec` in 2024-25 with earlier years. Most small
companies now claim under the merged scheme, so their claims moved from
`sme` to `rdec`, and HMRC says its figures for SMEs in 2024-25 are not
comparable with previous years. The merged scheme and ERIS are not
returned as separate schemes.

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
#> ✔ Resolving download URL from GOV.UK Content API [626ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [583ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [34ms]
#> 
#> # R&D Tax Credits Statistics
#> # Source: https://www.gov.uk/government/statistics/corporate-tax-research-and-development-tax-credit
#> # Fetched 2026-12-26 10:47:11 UTC | Vintage: latest | Cells: accruals | Freq: annual | 6 rows x 6 cols
#> 
#>    tax_year scheme     description      measure value                status
#> 22  2019-20  total All R&D schemes amount_gbp_m  6890             Unchanged
#> 23  2020-21  total All R&D schemes amount_gbp_m  6855             Unchanged
#> 24  2021-22  total All R&D schemes amount_gbp_m  7680               Revised
#> 25  2022-23  total All R&D schemes amount_gbp_m  7760  Provisional, Revised
#> 26  2023-24  total All R&D schemes amount_gbp_m  7795  Provisional, Revised
#> 27  2024-25  total All R&D schemes amount_gbp_m  8200 Provisional, Uplifted
options(op)
# }
```
