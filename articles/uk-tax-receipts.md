# Getting UK tax data with hmrc

The `hmrc` package provides tidy access to statistical data published by
HM Revenue and Customs (HMRC) on GOV.UK. All functions resolve download
URLs at runtime via the GOV.UK Content API and cache files locally
between sessions. Every result is returned as an `hmrc_tbl`, a subclass
of `data.frame` carrying provenance metadata (source URL, fetch time,
vintage, cell methods) for reproducible fiscal research.

The results below are from 26 December 2026. HMRC revises its figures,
so later downloads may differ.

``` r

library(hmrc)
```

## Discovery

[`hmrc_search()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_search.md)
searches the dataset catalogue by keyword.
[`hmrc_publications()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_publications.md)
returns a tidy index of implemented and planned datasets.

``` r

# Anything in the catalogue mentioning capital gains
hmrc_search("capital gains")[, c("dataset", "function_name", "start")]
#>                    dataset      function_name   start
#> 1 capital_gains_tax_annual hmrc_capital_gains 1987-88

# Only annual datasets already implemented
hmrc_search(implemented = TRUE, frequency = "annual")[, c("dataset", "function_name", "start")]
#>                           dataset            function_name   start
#> 1        capital_gains_tax_annual       hmrc_capital_gains 1987-88
#> 2          corporation_tax_annual     hmrc_corporation_tax 2020-21
#> 3     creative_industries_reliefs hmrc_creative_industries 2006-07
#> 4 income_tax_liabilities_by_range    hmrc_income_tax_stats 2023-24
#> 5          inheritance_tax_annual     hmrc_inheritance_tax 2023-24
#> 6                      patent_box          hmrc_patent_box 2013-14
#> 7               rd_credits_annual          hmrc_rd_credits 2016-17
#> 8               stamp_duty_annual          hmrc_stamp_duty 2003-04
#> 9                  tax_gap_annual             hmrc_tax_gap 2005-06
```

## Monthly tax receipts

[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md)
downloads the monthly HMRC Tax Receipts and National Insurance
Contributions bulletin, covering 42 series. HMRC’s monthly table is a
rolling window, currently from April 2017 to the most recent published
month.

``` r

# All 42 series
receipts <- hmrc_tax_receipts()
head(receipts)
#> # HMRC tax receipts and NICs (monthly bulletin)
#> # Source: https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk
#> # Fetched 2026-12-26 10:42:34 UTC | Vintage: latest | Cells: cash | Freq: monthly | 6 rows x 4 cols
#> 
#>         date        tax_head     description receipts_gbp_m
#> 1 2017-04-01 aggregates_levy Aggregates Levy             27
#> 2 2017-05-01 aggregates_levy Aggregates Levy             44
#> 3 2017-06-01 aggregates_levy Aggregates Levy             18
#> 4 2017-07-01 aggregates_levy Aggregates Levy             12
#> 5 2017-08-01 aggregates_levy Aggregates Levy             47
#> 6 2017-09-01 aggregates_levy Aggregates Levy             18
```

Use
[`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md)
to see all available identifiers without downloading data:

``` r

head(hmrc_list_tax_heads()[, c("tax_head", "category", "available_from")], 10)
#>               tax_head category available_from
#> 1       total_receipts    total           2017
#> 2      total_paid_over    total           2017
#> 3           income_tax   income           2017
#> 4    capital_gains_tax   income           2017
#> 5      inheritance_tax   income           2017
#> 6  apprenticeship_levy   income           2017
#> 7           nics_total     nics           2017
#> 8        nics_employer     nics           2017
#> 9        nics_employee     nics           2017
#> 10  nics_self_employed     nics           2017
```

Filter to specific heads and date ranges:

``` r

big_three <- hmrc_tax_receipts(
  tax   = c("income_tax", "vat", "nics_total"),
  start = "2020-01"
)
```

Inspect the provenance metadata on any result:

``` r

m <- hmrc_meta(big_three)
m$source_url    # publication page
#> [1] "https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk"
m$published_at  # GOV.UK publication time of the edition used
#> [1] "2026-12-22 07:00:03 UTC"
```

``` r

library(ggplot2)

ggplot(big_three, aes(x = date, y = receipts_gbp_m / 1000, colour = description)) +
  geom_line(linewidth = 0.8) +
  scale_y_continuous(labels = scales::label_comma(suffix = "bn")) +
  labs(
    title   = "UK monthly tax receipts",
    x       = NULL,
    y       = "GBP billions",
    colour  = NULL,
    caption = "Source: HMRC Tax Receipts and NICs bulletin"
  ) +
  scale_colour_discrete(labels = c("Income Tax", "National Insurance", "VAT")) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
```

![Line chart of monthly UK receipts of Income Tax, National Insurance
contributions and VAT since January 2020](figure-receipts-plot-1.png)

## VAT

[`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md)
covers monthly VAT receipts from April 1973, broken into payments,
repayments, import VAT, and home VAT. Only the total goes back to 1973:
import and home VAT start in April 1989, and payments and repayments in
August 1992.

``` r

vat <- hmrc_vat(start = "2015-01")

# Repayments are negative: money going out of HMRC. The total is already net
# of them, so do not take them off again.
vat[vat$date == max(vat$date), c("measure", "receipts_gbp_m")]
#> # VAT annual statistics (monthly receipts)
#> # Source: https://www.gov.uk/government/statistics/value-added-tax-vat-annual-statistics
#> # Fetched 2026-12-26 10:42:35 UTC | Vintage: latest | Cells: cash | Freq: monthly | 5 rows x 2 cols
#> 
#>        measure receipts_gbp_m
#> 141   home_vat           9180
#> 282 import_vat            673
#> 423   payments          19026
#> 564 repayments          -9846
#> 705      total           9853
```

## Fuel duties

[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md)
covers monthly hydrocarbon oil duty receipts from January 1990, broken
down into petrol, diesel, other, and total. The `provisional` column
marks months HMRC has not yet finalised.

``` r

fuel <- hmrc_fuel_duties(fuel = "total", start = "2015-01")

# Annual totals, for years with all twelve months
fuel$year <- format(fuel$date, "%Y")
whole <- names(which(table(fuel$year) == 12))
aggregate(receipts_gbp_m ~ year, data = fuel[fuel$year %in% whole, ], FUN = sum)
#>    year receipts_gbp_m
#> 1  2015       27415.50
#> 2  2016       27986.95
#> 3  2017       27973.65
#> 4  2018       27928.94
#> 5  2019       27798.40
#> 6  2020       22630.66
#> 7  2021       24808.24
#> 8  2022       24879.27
#> 9  2023       24905.46
#> 10 2024       24348.66
#> 11 2025       24485.75
```

## Tobacco duties

[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md)
covers monthly tobacco duty receipts from February 1991, by product:
cigarettes, cigars, hand-rolling tobacco, other, and total.

``` r

tobacco <- hmrc_tobacco_duties(product = c("cigarettes", "hand_rolling"),
                               start   = "2015-01")
tail(tobacco[tobacco$product == "cigarettes", c("date", "receipts_gbp_m", "provisional")], 3)
#> # Tobacco Bulletin
#> # Source: https://www.gov.uk/government/statistics/tobacco-bulletin
#> # Fetched 2026-12-26 10:42:36 UTC | Vintage: latest | Cells: cash | Freq: monthly | 3 rows x 3 cols
#> 
#>           date receipts_gbp_m provisional
#> 137 2026-05-01       430.0653        TRUE
#> 138 2026-06-01       480.8100        TRUE
#> 139 2026-07-01       772.8739        TRUE
```

## Corporation Tax

[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md)
returns annual Corporation Tax receipts broken down by levy type:
onshore CT, offshore CT, Bank Levy, Bank Surcharge, Residential Property
Developer Tax (RPDT), Energy Profits Levy (EPL), and Electricity
Generators Levy (EGL). Covers the latest six financial years.

``` r

ct <- hmrc_corporation_tax()
ct[ct$type == "total_ct", c("tax_year", "receipts_gbp_m")]
#> # Corporation Tax statistics
#> # Source: https://www.gov.uk/government/statistics/corporation-tax-statistics-2026
#> # Fetched 2026-12-26 10:42:36 UTC | Vintage: latest | Cells: cash | Freq: annual | 6 rows x 2 cols
#> 
#>    tax_year receipts_gbp_m
#> 49  2020-21       50486.10
#> 50  2021-22       63744.65
#> 51  2022-23       77894.30
#> 52  2023-24       85657.54
#> 53  2024-25       90915.14
#> 54  2025-26       95104.89
```

## Stamp duty

[`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md)
returns annual stamp duty receipts by type from 2003-04: SDLT on
property, SDLT on new leases, SDRT on shares, stamp duty on documents,
and the share and overall totals.

``` r

sd <- hmrc_stamp_duty(type = c("sdlt_total", "total"))
tail(sd[sd$type == "total", c("tax_year", "type", "receipts_gbp_m")], 6)
#> # UK Stamp Tax statistics
#> # Source: https://www.gov.uk/government/statistics/uk-stamp-tax-statistics
#> # Fetched 2026-12-26 10:42:36 UTC | Vintage: latest | Cells: cash | Freq: annual | 6 rows x 3 cols
#> 
#>    tax_year  type receipts_gbp_m
#> 41  2020-21 total          12345
#> 42  2021-22 total          18465
#> 43  2022-23 total          19130
#> 44  2023-24 total          14815
#> 45  2024-25 total          18205
#> 46  2025-26 total          19890
```

## R&D tax credits

[`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md)
returns annual statistics on R&D tax credit claims and their cost by
scheme (SME R&D Relief and RDEC) from 2016-17. From 2024-25 the SME
group includes ERIS and the RDEC group includes the merged scheme. Most
small companies now claim under the merged scheme, so do not compare
either group in 2024-25 with earlier years. The total covers both. Each
claim is counted in the financial year in which the company’s accounting
period ended, not when the money was paid.

``` r

# Cost of R&D credits: SME vs RDEC
rd <- hmrc_rd_credits(measure = "amount_gbp_m")
rd[rd$tax_year == max(rd$tax_year), c("tax_year", "scheme", "description", "value")]
#> # R&D Tax Credits Statistics
#> # Source: https://www.gov.uk/government/statistics/corporate-tax-research-and-development-tax-credit
#> # Fetched 2026-12-26 10:42:36 UTC | Vintage: latest | Cells: accruals | Freq: annual | 3 rows x 4 cols
#> 
#>    tax_year scheme                                     description value
#> 9   2024-25   rdec R&D Expenditure Credit (RDEC) and merged scheme  5925
#> 18  2024-25    sme                         SME R&D Relief and ERIS  2275
#> 27  2024-25  total                                 All R&D schemes  8200
```

## Capital Gains Tax

[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md)
returns annual estimates of CGT taxpayers, gains, and tax liabilities
from 1987-88 (HMRC CGT Table 1). Liabilities belong to the year in which
the asset was sold. Most of the tax is paid the year after, so for cash
received use `hmrc_tax_receipts("capital_gains_tax")`.

``` r

# CGT liabilities by year of disposal
cgt <- hmrc_capital_gains(measure = "tax_total_gbp_m")
tail(cgt[, c("tax_year", "value")], 6)
#> # Capital Gains Tax statistics (Table 1)
#> # Source: https://www.gov.uk/government/statistics/capital-gains-tax-statistics
#> # Fetched 2026-12-26 10:42:36 UTC | Vintage: latest | Cells: liabilities | Freq: annual | 6 rows x 2 cols
#> 
#>    tax_year value
#> 33  2019-20 10095
#> 34  2020-21 14561
#> 35  2021-22 17035
#> 36  2022-23 14681
#> 37  2023-24 12773
#> 38  2024-25 24169
```

## Inheritance Tax

[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md)
returns IHT estate counts, tax due, average tax, and effective tax rates
(in per cent) by net-estate band for the latest published year of death
(HMRC IHT Table 12.1a). It is published about two years after the year
of death.

``` r

iht <- hmrc_inheritance_tax()
iht[iht$measure == "number_taxed" & iht$estate_band != "Total",
    c("estate_band", "value")]
#> # Inheritance Tax liabilities statistics (Table 12.1a)
#> # Source: https://www.gov.uk/government/statistics/inheritance-tax-liabilities-statistics
#> # Fetched 2026-12-26 10:42:37 UTC | Vintage: latest | Cells: liabilities | Freq: annual | 18 rows x 2 cols
#> 
#>      estate_band value
#> 4     GBP 0-100k    NA
#> 9  GBP 100k-200k    NA
#> 14 GBP 200k-300k    NA
#> 19 GBP 300k-400k  2300
#> 24 GBP 400k-500k  2470
#> 29 GBP 500k-600k  3070
#> 34 GBP 600k-700k  2450
#> 39 GBP 700k-800k  2300
#> 44 GBP 800k-900k  1910
#> 49   GBP 900k-1m  1670
#> 54   GBP 1m-1.5m  7770
#> 59   GBP 1.5m-2m  2930
#> 64     GBP 2m-3m  1860
#> 69     GBP 3m-4m   619
#> 74     GBP 4m-5m   331
#> 79   GBP 5m-7.5m   346
#> 84  GBP 7.5m-10m   144
#> 89      GBP 10m+   220
```

## Patent Box

[`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md)
returns the annual count of companies claiming relief under the Patent
Box and the amount of relief (HMRC Patent Box Table 1) from 2013-14
onwards.

``` r

hmrc_patent_box()
#> # Patent Box reliefs statistics (Table 1)
#> # Source: https://www.gov.uk/government/statistics/patent-box-reliefs-statistics
#> # Fetched 2026-12-26 10:42:37 UTC | Vintage: latest | Cells: accruals | Freq: annual | 12 rows x 4 cols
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
```

## Creative Industries reliefs

[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md)
returns annual reliefs across the eight creative industries reliefs
(film, high-end TV, animation, children’s TV, video games, theatre,
orchestra, museums and galleries).

``` r

relief <- hmrc_creative_industries()

# Film tax relief over time
tail(relief[relief$sector == "film", c("tax_year", "productions", "relief_gbp_m", "status")], 5)
#> # Creative Industries tax relief statistics (Table 1)
#> # Source: https://www.gov.uk/government/statistics/creative-industries-statistics-september-2026
#> # Fetched 2026-12-26 10:42:37 UTC | Vintage: latest | Cells: accruals | Freq: annual | 5 rows x 4 cols
#> 
#>    tax_year productions relief_gbp_m               status
#> 37  2020-21         800          418            Unchanged
#> 38  2021-22         880          521              Revised
#> 39  2022-23         995          550              Revised
#> 40  2023-24         990          504 Provisional, revised
#> 41  2024-25        1025          702          Provisional

# All eight sectors in the latest year
relief[relief$tax_year == max(relief$tax_year), c("sector", "productions", "relief_gbp_m")]
#> # Creative Industries tax relief statistics (Table 1)
#> # Source: https://www.gov.uk/government/statistics/creative-industries-statistics-september-2026
#> # Fetched 2026-12-26 10:42:37 UTC | Vintage: latest | Cells: accruals | Freq: annual | 8 rows x 3 cols
#> 
#>          sector productions relief_gbp_m
#> 12    animation         130           38
#> 22 childrens_tv         110           29
#> 41         film        1025          702
#> 53  high_end_tv         730          936
#> 61       museum        3085           41
#> 70    orchestra         710           55
#> 81      theatre        4655          258
#> 92  video_games        1185          395
```

## Tax gap

[`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md)
returns the tax gap from 2005-06 by tax and taxpayer group, as a per
cent of theoretical liabilities and in GBP billion. Each June edition
revises the whole series.

``` r

# Total tax gap over time
total <- hmrc_tax_gap(tax = "Total tax gap")
tail(total[, c("tax_year", "gap_pct", "gap_gbp_bn")])
#> # Measuring Tax Gaps
#> # Source: https://www.gov.uk/government/statistics/measuring-tax-gaps-tables
#> # Fetched 2026-12-26 10:42:37 UTC | Vintage: latest | Cells: estimates | Freq: annual | 6 rows x 3 cols
#> 
#>    tax_year gap_pct gap_gbp_bn
#> 15  2019-20     6.0       40.1
#> 16  2020-21     5.7       36.9
#> 17  2021-22     6.0       44.6
#> 18  2022-23     6.6       55.3
#> 19  2023-24     6.0       52.8
#> 20  2024-25     6.4       59.2

# Largest components in the latest year. The table holds totals and subtotals
# too, so leave those out. VAT has a total only.
latest <- hmrc_tax_gap(tax_year = "latest")
parts  <- latest[!grepl("^Total", latest$component) | latest$tax == "VAT", ]
head(parts[order(-parts$gap_gbp_bn), c("tax", "component", "gap_gbp_bn")])
#> # Measuring Tax Gaps
#> # Source: https://www.gov.uk/government/statistics/measuring-tax-gaps-tables
#> # Fetched 2026-12-26 10:42:37 UTC | Vintage: latest | Cells: estimates | Freq: annual | 6 rows x 3 cols
#> 
#>                                    tax              component gap_gbp_bn
#> 23                     Corporation Tax       Small businesses       17.3
#> 1                                  VAT              Total VAT       12.1
#> 10 Income Tax, NICs, Capital Gains Tax     Business taxpayers        9.8
#> 12 Income Tax, NICs, Capital Gains Tax Non-business taxpayers        2.4
#> 11 Income Tax, NICs, Capital Gains Tax     Large partnerships        2.3
#> 25                     Corporation Tax       Large businesses        2.3
```

## Income Tax liabilities

[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md)
returns Income Tax liabilities by income range (HMRC Table 2.5),
including taxpayer counts, total income, tax liabilities, and average
tax rates in per cent. The earliest year is outturn from the Survey of
Personal Incomes and later years are projections, marked in the
`estimate` column.

``` r

it <- hmrc_income_tax_stats()
it[it$estimate == "outturn",
   c("income_range", "taxpayers_thousands", "tax_liability_gbp_m", "average_rate_pct")]
#> # Income Tax liabilities by income range (Table 2.5)
#> # Source: https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range
#> # Fetched 2026-12-26 10:42:38 UTC | Vintage: latest | Cells: liabilities | Freq: annual | 12 rows x 4 cols
#> 
#>    income_range taxpayers_thousands tax_liability_gbp_m average_rate_pct
#> 1         12570                2850                 590              1.5
#> 2         15000                5530                4640              4.8
#> 3         20000               10200               22700              9.0
#> 4         30000               10800               51200             12.3
#> 5         50000                5710               70800             18.9
#> 6        100000                 878               30600             29.2
#> 7        150000                 294               17200             34.0
#> 8        200000                 311               33900             37.9
#> 9        500000                  54               14700             40.6
#> 10      1000000                  18                9570             40.3
#> 11     2000000+                   9               18100             39.3
#> 12   All Ranges               36700              274000             17.9
```

## Property transactions

[`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md)
returns monthly counts of residential and non-residential property
transactions by UK nation from April 2005. These are not seasonally
adjusted, so compare a month with the same month a year earlier.
`adjusted = TRUE` gives HMRC’s headline figures, which are adjusted, for
the UK only.

``` r

prop <- hmrc_property_transactions(
  type   = "residential",
  nation = "uk",
  start  = "2018-01"
)
sa <- hmrc_property_transactions(type = "residential", start = "2018-01", adjusted = TRUE)
```

``` r

ggplot(prop, aes(x = date, y = transactions / 1000)) +
  geom_line(colour = "grey75", linewidth = 0.6) +
  geom_line(data = sa, colour = "#3B82F6", linewidth = 0.8) +
  scale_y_continuous(labels = scales::label_comma(suffix = "k")) +
  labs(
    title    = "UK residential property transactions",
    subtitle = "Blue: seasonally adjusted. Grey: not adjusted.",
    x       = NULL,
    y       = "Transactions (thousands)",
    caption = "Source: HMRC Monthly Property Transactions bulletin"
  ) +
  theme_minimal(base_size = 12)
```

![Line chart of monthly UK residential property transactions since
January 2018, seasonally adjusted and not
adjusted](figure-property-plot-1.png)

## Caching

All downloads are cached in your user cache directory. Each call checks
the GOV.UK Content API for the current edition and reuses the cached
file unless HMRC has published a new one.

``` r

# Inspect the cache
hmrc_cache_info()

# Remove files older than 30 days
hmrc_clear_cache(max_age_days = 30)

# Remove everything and start fresh
hmrc_clear_cache()
```
