
<!-- README.md is made from README.Rmd: install the package, then run rmarkdown::render("README.Rmd"). -->

# hmrc

<!-- badges: start -->

[![CRAN
status](https://www.r-pkg.org/badges/version/hmrc)](https://CRAN.R-project.org/package=hmrc)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/hmrc)](https://cran.r-project.org/package=hmrc)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/hmrc)](https://CRAN.R-project.org/package=hmrc)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

Download UK tax receipts, property sales, Income Tax statistics and tax
gap estimates from HM Revenue and Customs (HMRC) into R.

## HMRC reports what its taxes bring in every month. Using the numbers is another matter.

HMRC collected GBP 938bn in 2025-26. The Treasury sets tax policy, and
the Office for Budget Responsibility forecasts what it will raise. HMRC
reports what actually arrived: each month, for each tax. It also
publishes who pays Income Tax, how many homes are sold, and how much tax
it thinks goes unpaid.

All of this is free, but it was made to be read, not to be used in code:

- **The file moves.** Each edition has a new address, and sometimes a
  new name. An old address may lead to the new file or, like last year’s
  tax gap file, to an error. The table of receipts was `NS_table.xlsx`
  in March 2024, `NS_Table_final.ods` in May 2025 and `NS_Table.ods` in
  December 2026
- **The tables change places.** In the 2025 tax gap workbook, Table 1.2
  held percentages. In the 2026 one it holds billions of pounds
- **Marks sit among the numbers.** `[X]` means that a tax was not in
  force, or that the figure could show what one taxpayer paid. `<0.1`
  means less than GBP 0.1bn
- **The past drops off.** In May 2025 the monthly table went back to
  April 2008. In December 2026 it starts in April 2017

`hmrc` looks up the current file on every call, finds tables and columns
by their labels, and returns a data frame. If a label has gone, it says
so and does not guess, because a wrong number is worse than no number.

## How is this different from what already exists?

If you need one table once, download it from GOV.UK. If you need it
again next month, this is the difference:

``` r
# Without hmrc
# Find this month's address on the page. An old one may stop working.
url <- "https://assets.publishing.service.gov.uk/media/6b28f573963d6bb841d0cb3c/NS_Table.ods"
download.file(url, "receipts.ods", mode = "wb")
raw <- readODS::read_ods("receipts.ods", sheet = "Receipts_Monthly", skip = 5)  # 47 columns
vat <- raw[c("Table 1 HMRC Receipts by month", "Value Added Tax")]
# ... turn "April 2017" into a date, "[X]" into NA, and drop the last row ...

# With hmrc
vat <- hmrc_tax_receipts("vat")
```

A search of CRAN on 28 December 2026 found no other package that
downloads these statistics.
[Fiscal](https://CRAN.R-project.org/package=Fiscal) works out the Income
Tax on a given income in England, Wales and Northern Ireland. For HMRC’s
trade statistics there is
[uktrade](https://github.com/pvdmeulen/uktrade), on GitHub.

## Installation

``` r
install.packages("hmrc")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/hmrc")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/hmrc/news/) lists what differs
from the version on CRAN.

## Examples

Where does the money come from, who pays it, and what does tax do to
behaviour?

### 1. Which taxes bring in the most?

``` r
library(hmrc)

receipts <- hmrc_tax_receipts(start = "2025-04", end = "2026-03")

# Leave out the totals, and the three parts of National Insurance
parts <- c("total_receipts", "total_paid_over", "nics_employer", "nics_employee", "nics_self_employed")
taxes <- receipts[!receipts$tax_head %in% parts, ]
year <- sort(tapply(taxes$receipts_gbp_m, taxes$description, sum, na.rm = TRUE) / 1000)

par(mar = c(4, 17, 2.5, 3), las = 1)
top <- tail(year, 10)
names(top) <- sub(" [(].*", "", names(top))
bars <- barplot(top, horiz = TRUE, col = "#1f4e79", border = NA, xlim = c(0, 350), xlab = "GBP billion")
text(top, bars, round(top), pos = 4, xpd = TRUE)
title("Tax receipts, April 2025 to March 2026", adj = 0, font.main = 1)
```

<img src="man/figures/README-taxes-1.png" alt="Bar chart of the ten taxes with the largest receipts in 2025-26"  />

Three taxes bring in 75 per cent of the total: Income Tax, National
Insurance and VAT.

### 2. When does the money arrive?

``` r
three <- receipts[receipts$tax_head %in% c("income_tax", "vat", "capital_gains_tax"), ]
three$month <- factor(format(three$date, "%m"), c("04", "05", "06", "07", "08", "09", "10", "11", "12", "01", "02", "03"))

# Per cent of the year's receipts, April to March
share <- xtabs(receipts_gbp_m ~ tax_head + month, three)
round(100 * prop.table(share, 1))
#>                    month
#> tax_head            04 05 06 07 08 09 10 11 12 01 02 03
#>   capital_gains_tax  1  1  1  1  1  1  1  1  1 78 12  2
#>   income_tax         9  6  6 12  7  7  7  7  8 16  9  8
#>   vat               11  8  6 11  7  5 11  8  6 12  9  6
```

January is the biggest month for Income Tax, with 16 per cent of the
year’s receipts, because Self Assessment is due on the 31st. For Capital
Gains Tax it is nearly everything: 90 per cent arrives in January and
February. So compare a month with the same month a year before, not with
the month before it. Take care from April 2026: HMRC changed the timing
of its figures for Income Tax, National Insurance and VAT then, and
[advises
caution](https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk)
when comparing them with earlier years.

### 3. Who pays Income Tax?

``` r
income <- hmrc_income_tax_stats("2023-24")
total <- income[income$income_range == "All Ranges", ]
ranges <- income[income$income_range != "All Ranges", ]

data.frame(
  income_from_gbp  = format(ranges$income_lower_gbp, big.mark = ","),
  taxpayers_pct    = round(100 * ranges$taxpayers_thousands / total$taxpayers_thousands, 1),
  tax_pct          = round(100 * ranges$tax_liability_gbp_m / total$tax_liability_gbp_m, 1),
  average_rate_pct = ranges$average_rate_pct
)
#>    income_from_gbp taxpayers_pct tax_pct average_rate_pct
#> 1           12,570           7.8     0.2              1.5
#> 2           15,000          15.1     1.7              4.8
#> 3           20,000          27.8     8.3              9.0
#> 4           30,000          29.4    18.7             12.3
#> 5           50,000          15.6    25.8             18.9
#> 6          100,000           2.4    11.2             29.2
#> 7          150,000           0.8     6.3             34.0
#> 8          200,000           0.8    12.4             37.9
#> 9          500,000           0.1     5.4             40.6
#> 10       1,000,000           0.0     3.5             40.3
#> 11       2,000,000           0.0     6.6             39.3
```

People with an income of GBP 100,000 or more were 4.3 per cent of Income
Tax payers in 2023-24, and owed 45 per cent of the tax. That is the
latest year HMRC has measured. Later years in the table are projections,
and `estimate` marks them.

### 4. How much tax goes unpaid?

``` r
gap <- hmrc_tax_gap(tax_year = "latest")

# Leave out totals and subtotals, but keep the two that have no parts
parts <- gap[!grepl("^Total", gap$component) |
               gap$component %in% c("Total VAT", "Total avoidance"), ]
head(parts[order(-parts$gap_gbp_bn), c("tax", "component", "gap_pct", "gap_gbp_bn")], 5)
#>                                    tax              component gap_pct gap_gbp_bn
#> 23                     Corporation Tax       Small businesses    44.6       17.3
#> 1                                  VAT              Total VAT     6.6       12.1
#> 10 Income Tax, NICs, Capital Gains Tax     Business taxpayers    29.2        9.8
#> 12 Income Tax, NICs, Capital Gains Tax Non-business taxpayers     6.5        2.4
#> 11 Income Tax, NICs, Capital Gains Tax     Large partnerships    11.0        2.3
```

HMRC puts the gap at GBP 59.2bn in 2024-25, or 6.4 per cent of what
should have been paid. The largest piece is Corporation Tax from small
businesses, at GBP 17.3bn. These are estimates: HMRC revises the whole
series each year, and says about two thirds of the latest figure is
projected.

### 5. Did buyers rush to beat a tax deadline?

From 8 July 2020 to 30 June 2021, homes in England and Northern Ireland
that cost up to GBP 500,000 were [free of Stamp Duty Land
Tax](https://www.gov.uk/guidance/stamp-duty-land-tax-temporary-reduced-rates),
apart from surcharges such as the one on second homes. The limit then
fell to GBP 250,000, and on 1 October 2021 to the usual GBP 125,000. The
tax break was first due to end on 31 March 2021, before it was extended.

``` r
sales <- hmrc_property_transactions("residential", start = "2019-01", end = "2023-12", adjusted = TRUE)

par(mar = c(2.5, 4, 2.5, 2), las = 1, bty = "l")
plot(sales$date, sales$transactions / 1000, type = "l", lwd = 2, col = "#1f4e79", xaxt = "n",
     ylim = c(0, 220), yaxs = "i", xlab = "", ylab = "Thousand a month")
axis.Date(1, at = as.Date(paste0(2019:2024, "-01-01")), format = "%Y")
last_month <- sales[format(sales$date, "%Y-%m") %in% c("2021-03", "2021-06", "2021-09"), ]
points(last_month$date, last_month$transactions / 1000, pch = 19, col = "#c0504d")
text(last_month$date, last_month$transactions / 1000, c("March 2021", "June 2021", "September 2021"),
     pos = c(2, 4, 4), col = "#c0504d")
title("Homes sold in the UK, seasonally adjusted", adj = 0, font.main = 1)
```

<img src="man/figures/README-deadline-1.png" alt="Line chart of monthly home sales in the UK from 2019 to 2023, with peaks in March, June and September 2021, the last months before each Stamp Duty deadline"  />

Yes. After seasonal adjustment, 204,520 homes were sold in June 2021,
the most in these five years, and 76,170 in July. March and September
show smaller rushes. Best and Kleven (2018) found the same kind of
response to an earlier tax holiday.

## Functions

### Tax receipts

| Function | Description | From |
|----|----|----|
| `hmrc_tax_receipts()` | What each tax brings in, by month, in GBP million | April 2017 |
| `hmrc_list_tax_heads()` | The 42 series you can ask for |  |

### Who pays, what is sold and what is missing

| Function | Description | From |
|----|----|----|
| `hmrc_income_tax_stats()` | Income Tax payers, their income and tax, by range of income | 2023-24, with projections to 2026-27 |
| `hmrc_property_transactions()` | Residential and non-residential sales by month, for the UK and each nation | April 2005 |
| `hmrc_tax_gap()` | Tax that should have been paid and was not, by tax and type of taxpayer | 2005-06 |

### Saved files

| Function             | Description                            |
|----------------------|----------------------------------------|
| `hmrc_clear_cache()` | Delete the files the package has saved |

### Good to know

- **Cash or liabilities.** Receipts are counted in the month HMRC gets
  the money. The Income Tax table shows the tax due on a year’s income,
  whenever it is paid. The two do not match
- **Don’t add up a month.** The receipts include totals, and three parts
  of National Insurance as well as the whole
- **Figures change.** Receipts for the latest tax year are provisional
  until the summer after it ends. The latest three months of property
  sales are marked `provisional`. A new tax gap edition revises every
  year
- **Older receipts.** HMRC’s file has totals by tax year from 2006-07,
  on the sheet “Receipts_Annually”. Older months are in earlier
  editions, in the [National
  Archives](https://webarchive.nationalarchives.gov.uk/)
- **Where a figure came from.** `attr(x, "source")` gives the address of
  the file and the date HMRC published it
- **Saved files.** Every call asks GOV.UK whether there is a new
  edition, and downloads the file only if there is. Files are kept in
  `tools::R_user_dir("hmrc", "cache")`, or in a folder you choose with
  `options(hmrc.cache_dir = "path")`
- **When GOV.UK is down,** you get the saved copy and a warning with its
  date. With `cache = FALSE`, or no saved copy, you get an error

## Academic references

- Best, M. C. and Kleven, H. J. (2018). Housing market responses to
  transaction taxes: evidence from notches and stimulus in the U.K. *The
  Review of Economic Studies*, 85(1), 157-193.
  [doi:10.1093/restud/rdx032](https://doi.org/10.1093/restud/rdx032).
  Uses records of all UK property transactions from 2004 to 2012. The
  tax holiday of 2008 and 2009 raised sales of the homes it covered by
  up to 20 per cent in the short run, and less than half of that was
  reversed afterwards.
- Burkhauser, R. V., Hérault, N., Jenkins, S. P. and Wilkins, R. (2018).
  Survey under-coverage of top incomes and estimation of inequality:
  what is the role of the UK’s SPI adjustment? *Fiscal Studies*, 39(2),
  213-240.
  [doi:10.1111/1475-5890.12158](https://doi.org/10.1111/1475-5890.12158).
  Household surveys miss some of the richest people. This explains how
  UK statistics use tax records, the source of the Income Tax table, to
  make up for it.
- Gemmell, N. and Hasseldine, J. (2014). Taxpayers’ behavioural
  responses and measures of tax compliance ‘gaps’: a critique and a new
  measure. *Fiscal Studies*, 35(3), 275-296.
  [doi:10.1111/j.1475-5890.2014.12031.x](https://doi.org/10.1111/j.1475-5890.2014.12031.x).
  Argues that the usual tax gap overstates what could be collected,
  because people would change what they do if the tax were enforced.
  Read it before you quote the tax gap.

## Related packages

| Package | What it adds |
|----|----|
| [obr](https://github.com/charlescoverdale/obr) | Forecasts of the same taxes, from the Office for Budget Responsibility, counted when the tax is due and not when it is paid |
| [ukhousing](https://github.com/charlescoverdale/ukhousing) | House prices, single sales and rents |
| [ons](https://github.com/charlescoverdale/ons) | GDP, prices and earnings from the Office for National Statistics |
| [boe](https://github.com/charlescoverdale/boe) | Interest rates, mortgages and exchange rates from the Bank of England |
| [inflateR](https://github.com/charlescoverdale/inflateR) | Receipts in real terms |
| [ato](https://github.com/charlescoverdale/ato) | Tax statistics for Australia |
| [Fiscal](https://CRAN.R-project.org/package=Fiscal) | The Income Tax due on a given income, except in Scotland |

## Licence

The package is under the MIT licence. HMRC’s statistics are Crown
copyright and published under the [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
If you publish them, say where they came from:

> Contains public sector information licensed under the Open Government
> Licence v3.0.

This package is not made or endorsed by HMRC. Please report problems at
[GitHub Issues](https://github.com/charlescoverdale/hmrc/issues).

## Keywords

HMRC, UK tax receipts, tax revenue, Income Tax, VAT, National Insurance,
Corporation Tax, Stamp Duty, tax gap, property transactions, public
finances
