# Changelog

## hmrc (development version)

### Adding up the tax gap, and months that are missing

- The help and the README said how to add up the parts of the tax gap,
  and the rule left out avoidance: GBP 0.2bn in 2024-25, and GBP 1.6bn
  in 2006-07. Keep `"Total avoidance"` as well as `"Total VAT"`. The
  figures that
  [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md)
  returns were right.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md)
  and
  [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md)
  warn if the table lacks some of the months you ask for. Before, eight
  years could come back as one without a word.
- The help says that the parts of National Insurance can add up to more
  than the total from April 2026, as they do in May and August.
- The help says that the Office for Budget Responsibility counts
  receipts when tax is due, so the two do not match.

### Cut to six functions

The package had 32 functions. It now reads four tables: monthly tax
receipts, property sales, Income Tax by income, and the tax gap. Ten
functions that have gone each read a different GOV.UK spreadsheet with a
layout of its own, and HMRC often changes those layouts. A wrong column
gives a wrong number with no warning, so it is better to read a few
tables carefully.

| Removed | Use instead |
|----|----|
| `hmrc_vat()` | [Value Added Tax annual statistics](https://www.gov.uk/government/statistics/value-added-tax-vat-annual-statistics). For monthly receipts, `hmrc_tax_receipts("vat")` |
| `hmrc_fuel_duties()` | [Hydrocarbon Oils Bulletin](https://www.gov.uk/government/statistics/hydrocarbon-oils-bulletin). For the monthly total, `hmrc_tax_receipts("fuel_duty")` |
| `hmrc_tobacco_duties()` | [Tobacco Bulletin](https://www.gov.uk/government/statistics/tobacco-bulletin). For the monthly total, `hmrc_tax_receipts("tobacco_duty")` |
| `hmrc_corporation_tax()` | [Corporation Tax statistics](https://www.gov.uk/government/collections/analyses-of-corporation-tax-receipts-and-liabilities). For monthly receipts, `hmrc_tax_receipts("corporation_tax")` |
| `hmrc_stamp_duty()` | [Annual Stamp Tax statistics](https://www.gov.uk/government/statistics/uk-stamp-tax-statistics). For monthly receipts, `hmrc_tax_receipts(c("sdlt", "stamp_duty_shares"))` |
| `hmrc_capital_gains()` | [Capital Gains Tax statistics](https://www.gov.uk/government/statistics/capital-gains-tax-statistics) |
| `hmrc_inheritance_tax()` | [Inheritance Tax liabilities statistics](https://www.gov.uk/government/statistics/inheritance-tax-liabilities-statistics) |
| `hmrc_rd_credits()` | [Research and Development tax credits statistics](https://www.gov.uk/government/statistics/corporate-tax-research-and-development-tax-credit) |
| `hmrc_patent_box()` | [Patent Box relief statistics](https://www.gov.uk/government/statistics/patent-box-reliefs-statistics) |
| `hmrc_creative_industries()` | [Creative industries statistics](https://www.gov.uk/government/collections/creative-industries-statistics) |
| `hmrc_search()`, `hmrc_publications()`, the `catalogue` data | [All statistics from HMRC](https://www.gov.uk/government/organisations/hm-revenue-customs/about/statistics) |
| `hmrc_meta()` | `attr(x, "source")` |
| `hmrc_cache_info()` | `list.files(tools::R_user_dir("hmrc", "cache"))` |
| The `tax_heads` data | [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md) |
| `clear_cache()`, `list_tax_heads()`, `get_tax_receipts()`, `get_property_transactions()`, `get_income_tax_stats()`, `get_tax_gap()` | The same names starting with `hmrc_`, such as [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md) |
| `get_vat()`, `get_fuel_duties()`, `get_tobacco_duties()`, `get_corporation_tax()`, `get_stamp_duty()`, `get_rd_credits()` | See the matching `hmrc_` function above |

The guide has gone too. Its examples used the removed functions, and the
README has new ones.

### Results that change

No figure changes in the four tables that stay. These things do:

- If GOV.UK cannot be reached, you get the last saved copy of the table,
  with a warning that gives its date. It was an error. With
  `cache = FALSE`, or if no copy was saved, it still is.
- [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md)
  stops if you ask for a tax that is not in the table.
  `hmrc_tax_gap(c("VAT", "Beer"))` gave a warning and returned VAT only.
- Results carry less with them: `attr(x, "source")` has the title, the
  page, the file, the date HMRC published it and the date it was saved.
  The old `hmrc_meta` attribute has gone.
- [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md)
  puts Plastic Packaging Tax in the group `"environment"`, as HMRC does,
  and not in `"consumption"`. The description of `penalties` is “Fines
  and penalties”, in HMRC’s words. It said “Penalties and interest”.
  `nics_employer` covers Class 1A as well as Class 1, and its
  description now says so.

### New features

- `hmrc_property_transactions(adjusted = TRUE)` returns HMRC’s headline,
  seasonally adjusted figures for the UK. The help did not say that the
  other figures are not adjusted. They are not.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md)
  accepts the name of a tax that HMRC has just added to its table.
  Before, you got it only by asking for every tax.

### Fixes

- Files are found on the GOV.UK page whatever HMRC calls them. The
  monthly receipts were `NS_table.xlsx` in 2024 and `NS_Table_final.ods`
  in 2025, and the package looked only for `NS_Table.ods`. A page that
  has moved to a new address is followed.
- The tax gap tables are found by their titles, not their numbers, which
  HMRC changed in 2026.
- A changed layout stops with one message that says what is missing and
  what was found: a sheet or column that has gone, two columns with one
  meaning, a month or year that appears twice. Cells that are not
  numbers and dates that cannot be read give a warning. A figure
  followed by a mark, such as `1,234 [r]`, is kept.
- [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md)
  deletes only files that this package saved. If you had pointed
  `options(hmrc.cache_dir = )` at a folder with your own work in it, it
  deleted every file there. The default folder was never affected.
- A file that was cut short no longer replaces a good copy. Only its
  first two bytes were checked.
- Requests are limited to five in ten seconds, as intended. The first 30
  used to go at once. If GOV.UK asks for a wait of over 20 seconds, that
  is an error and not a pause that could last an hour.
- `start` and `end` must each be one month, and `start` cannot be after
  `end`. `"2025-13"` gave a confusing error, and reversed dates gave an
  empty table. Months that are not in the table give a warning, also if
  only some are missing.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md):
  the help says that `nics_employer`, `nics_employee` and
  `nics_self_employed` do not add up to `nics_total`, which includes
  smaller classes. It also explains HMRC’s `[X]` mark, and the two
  places where HMRC advises caution.
- `rlang` is now listed as a package that this one needs, because its
  error messages use it. `lifecycle` is no longer listed.

### If you used a removed function

These faults are in version 0.4.1:

- `hmrc_corporation_tax()` and `hmrc_creative_industries()` returned
  last year’s edition, without a warning, if GOV.UK failed to answer for
  this year’s.
- `hmrc_rd_credits()` and `hmrc_patent_box()` were labelled as cash.
  HMRC counts each claim in the year the company’s accounting period
  ended.
- `hmrc_rd_credits()`: the help said that `sme` and `rdec` stay
  comparable over time. They do not. In 2024-25 many small companies
  began to claim under the new merged scheme, and those claims are in
  `rdec`.
- `hmrc_vat()`: import and home VAT start in April 1989, and payments
  and repayments in August 1992. The help said 1985. The guide said that
  net VAT is the total minus repayments, but the total is already net of
  them.
- `hmrc_tobacco_duties()` starts in February 1991, not January.
- `hmrc_capital_gains()` gives liabilities. The guide called them
  receipts.
- `hmrc_creative_industries()` returned no rows, without saying why, for
  a year that is not in the table.

## hmrc 0.4.1

CRAN release: 2026-11-01

HMRC changed the layout or file names of several publications between
June and August 2026. This release repairs every fetcher against the
current editions, fixes value errors that were returned without warning,
and removes the example error reported by CRAN’s `--run-donttest` check.

### Fixes that change returned values

- `hmrc_stamp_duty()`: `type = "total"` returned the “All shares” column
  (GBP 4,320m in 2024-25) instead of total stamp receipts (GBP 18,205m).
  It now returns the true total. A new type, `"shares_total"`, returns
  stamp taxes on shares.
- [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md)
  returned unusable values after HMRC moved the Measuring Tax Gaps
  tables to a time series in June 2026. It is rewritten to return every
  year from 2005-06, with columns `tax_year`, `tax`, `type`,
  `component`, `gap_pct` and `gap_gbp_bn`, and gains a `tax_year`
  argument (`"latest"` is accepted). The `taxpayer_type` column is now
  `type`, and `uncertainty` is dropped because HMRC no longer publishes
  it in these tables.
- [`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md):
  `average_rate_pct` held proportions (0.179) rather than per cent
  (17.9). It is now in per cent. A new `estimate` column marks outturn
  and projected years.
- `hmrc_inheritance_tax()`: `effective_rate_pct` is now in per cent.
- `hmrc_capital_gains()` no longer drops years whose label carries a
  footnote marker (2008-09 was missing).
- `hmrc_patent_box()` keeps the latest projected year and adds a
  `status` column.
- `hmrc_creative_industries()` now returns `productions` for high-end
  TV, animation and children’s TV, which label the column “Number of
  programmes”.
- `hmrc_creative_industries()`: the September 2026 edition splits the
  film, high-end TV, animation, children’s TV and video games tables
  into the legacy tax relief and the expenditure credits that replace it
  (AVEC, the Independent Film Tax Credit and VGEC). The function now
  returns HMRC’s “total” columns for those sectors. Without this it
  would have returned the legacy relief alone (GBP 131m for film in
  2024-25 against a total of GBP 702m).
- Monthly fetchers
  ([`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
  `hmrc_vat()`, `hmrc_fuel_duties()`, `hmrc_tobacco_duties()`,
  [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md))
  returned no rows in sessions with a non-English time locale (for
  example French or German), because month names were parsed with the
  locale. Month names are now matched in English whatever the locale.

### Fixes for upstream changes

- `hmrc_fuel_duties()` failed because HMRC retitled the monthly table.
  Columns are now matched by header, so petrol and diesel come from
  HMRC’s own totals rather than a positional sum.
- `hmrc_inheritance_tax()` failed because HMRC renamed the file to
  `table_12_1_final.ods`.
- Every parser now locates tables by their labels and columns by their
  header text instead of fixed rows and positions, and fails with a
  classed `hmrc_error_schema` error naming the missing column when HMRC
  changes a layout.
- `hmrc_rd_credits()` reads the September 2026 edition, the first to
  cover the merged scheme and Enhanced R&D Intensive Support (ERIS).
  HMRC renamed the RDEC total to “RDEC & Merged RDEC Total” and cut the
  tables back to start in 2016-17 (previously 2000-01). `rdec` now
  includes merged-scheme claims and `sme` includes ERIS, as HMRC reports
  them, and the `description` labels say so. The merged scheme and ERIS
  are not yet returned as separate schemes.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md):
  HMRC relabelled “Electricity Generators Levy” as “Electricity
  Generator Levy” in the September 2026 bulletin. The series keeps its
  `electricity_generators_levy` identifier.

### Additions

- `hmrc_fuel_duties()`, `hmrc_tobacco_duties()` and
  [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md)
  gain a logical `provisional` column.
- `hmrc_rd_credits()` and `hmrc_capital_gains()` gain a `status` column.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md)
  returns `total_paid_over`. New series HMRC adds to the bulletin
  (Vaping Products Duty is due from October 2026) are returned under a
  snake_case `tax_head` with a one-off message instead of being dropped.
- `hmrc_meta()` now records `published_at`, the GOV.UK publication time
  of the edition the data came from.

### Internals

- Cache files are named `<media id>_<filename>`. The previous checksum
  key could give two different files the same name and silently serve
  the wrong one. Files cached by earlier versions are no longer used;
  [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md)
  removes them.
- Downloads are written to a temporary file, checked to be a valid
  spreadsheet, then moved into the cache, so an interrupted download no
  longer leaves a truncated file behind.
- readODS no longer prints “New names” messages for every sheet read.
- Network errors carry the classes `hmrc_error_network` and
  `hmrc_error_upstream`.
- Examples run inside [`try()`](https://rdrr.io/r/base/try.html) and
  cache to a subdirectory of
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html).
- Tests check values as well as structure, including internal totals,
  and never touch the user’s cache.

### Documentation

- Monthly tax receipts start in April 2017 (HMRC’s table is a rolling
  window), not April 2008 as previously documented. The catalogue’s
  start years, dead links and descriptions are corrected, and README
  outputs are regenerated from live data.

## hmrc 0.4.0

CRAN release: 2026-04-26

### New data fetchers (Phase 2 of the v1.0.0 roadmap, partial)

- `hmrc_capital_gains()`: Table 1 of the Capital Gains Tax statistics:
  estimated number of CGT taxpayers, gains, and tax liabilities by year
  of disposal, in tidy long format (`tax_year`, `measure`, `value`).
  Series begins 1987-88; published annually each summer.
- `hmrc_inheritance_tax()`: Table 12.1a of the Inheritance Tax
  Liabilities Statistics: numbers of estates, tax due, average tax, and
  average effective tax rate by net-estate band, for the latest year of
  death. Annual cross-section (~3-year publication lag).
- `hmrc_patent_box()`: Table 1 of the Patent Box reliefs statistics:
  annual companies electing into the regime and total relief claimed.
  Series begins 2013-14; published annually in September.
- `hmrc_creative_industries()`: Table 1 of the Creative Industries
  statistics for all eight sector reliefs (Film, High-end TV, Animation,
  Children’s TV, Video Games, Theatre, Orchestra, Museums and
  Galleries). Annual time series back to the relief introduction date
  for each sector.

The catalogue (`catalogue` data, `hmrc_search()`, `hmrc_publications()`)
now reflects 14 implemented datasets (out of 23 known publications).

### Architecture refresh (Phase 1 of the v1.0.0 roadmap)

This release brings the package up to feature parity with sibling
Coverdale packages (`boe`, `fred`, `ons`, `obr`) on infrastructure: a
provenance-aware S3 class, a searchable dataset catalogue, and cache
inspection.

#### New: `hmrc_tbl` S3 class with provenance metadata

- All `hmrc_*` data fetchers now return an `hmrc_tbl` (a subclass of
  `data.frame`) with a `"hmrc_meta"` attribute containing the source
  URL, attachment URL, fetch time, vintage, cell methods (cash /
  accruals / liabilities / counts), frequency, and package version.
- New generic `print.hmrc_tbl()` shows a 2-line provenance header
  followed by the data, e.g. `Source:`,
  `Fetched: ... | Vintage: latest | Cells: cash | Freq: monthly | 1,234 rows x 4 cols`.
- New helper `hmrc_meta()` extracts the metadata list for citation,
  audit trails, and reproducibility.
- [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) strips
  the class and metadata cleanly for downstream tidyverse use;
  subsetting via `[` preserves the class and provenance.

#### New: dataset catalogue and discovery

- New exported data frame `catalogue` describes every HMRC dataset known
  to the package, including those on the development roadmap (where
  `function_name` is `NA`).
- New `hmrc_search(query, implemented, frequency)` for fuzzy keyword
  search across publication name, description, tags, and dataset
  identifier.
- New `hmrc_publications(status)` returns a tidy index of implemented
  versus planned publications.

#### New: cache inspection

- New `hmrc_cache_info()` returns a tidy table of cached files with
  size, modified time, and age in days. The cache directory is attached
  as the `"cache_dir"` attribute.

#### Renamed: `get_*` -\> `hmrc_*`

All exported data functions adopt the `hmrc_*` prefix to match sibling
packages and improve discoverability:

| Before | After |
|----|----|
| `get_tax_receipts()` | [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md) |
| `get_vat()` | `hmrc_vat()` |
| `get_fuel_duties()` | `hmrc_fuel_duties()` |
| `get_tobacco_duties()` | `hmrc_tobacco_duties()` |
| `get_corporation_tax()` | `hmrc_corporation_tax()` |
| `get_stamp_duty()` | `hmrc_stamp_duty()` |
| `get_property_transactions()` | [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md) |
| `get_income_tax_stats()` | [`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md) |
| `get_rd_credits()` | `hmrc_rd_credits()` |
| `get_tax_gap()` | [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md) |
| `list_tax_heads()` | [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md) |
| `clear_cache()` | [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md) |

The old `get_*` and `clear_cache()` / `list_tax_heads()` names continue
to work but emit a one-time-per-session deprecation warning via
[`lifecycle::deprecate_warn()`](https://lifecycle.r-lib.org/reference/deprecate_soft.html).
They will be removed in v0.6.0.

#### Citation infrastructure

- New `inst/CITATION` so `citation("hmrc")` returns a structured
  citation.
- New `CITATION.cff` at the repo root for the GitHub citation widget and
  Zenodo DOI deposit.

#### Internals

- `resolve_govuk_url()` is now a thin wrapper around new
  `resolve_govuk_attachment()`, which returns both the publication page
  URL and the attachment URL plus public-update timestamp. This enables
  every `hmrc_*` function to record a stable source URL on every result.
- New `Imports`: `lifecycle` (for deprecation warnings), `utils`.

## hmrc 0.3.3

- `get_corporation_tax()` now dynamically detects the latest publication
  year instead of using a hardcoded slug. This prevents the function
  from breaking when HMRC publishes a new annual edition.

## hmrc 0.3.2

CRAN release: 2026-03-17

- Removed non-existent pkgdown URL from DESCRIPTION.

## hmrc 0.3.1

- Examples now cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) instead of the
  user’s home directory, fixing CRAN policy compliance for `\donttest`
  examples.
- Cache directory is now configurable via
  `options(hmrc.cache_dir = ...)`.

## hmrc 0.3.0

CRAN release: 2026-03-12

- Added `get_income_tax_stats()`: annual Income Tax liabilities by
  income range, including taxpayer counts, total income, tax
  liabilities, and average tax rates (Table 2.5).

## hmrc 0.2.0

- Added `get_vat()`: monthly VAT receipts by component (payments,
  repayments, import VAT, home VAT) from April 1973.
- Added `get_fuel_duties()`: monthly hydrocarbon oil duty receipts by
  fuel type (petrol, diesel, other) from January 1990.
- Added `get_tobacco_duties()`: monthly tobacco duty receipts by product
  (cigarettes, cigars, hand-rolling, other) from January 1991.
- Added `get_corporation_tax()`: annual Corporation Tax receipts by levy
  type (onshore, offshore, Bank Levy, Bank Surcharge, RPDT, EPL, EGL)
  from 2019-20.
- Added `get_stamp_duty()`: annual stamp duty receipts by type (SDLT,
  SDRT, stamp duty on documents) from 2003-04.
- Added `get_rd_credits()`: annual R&D tax credit claims and cost by
  scheme (SME R&D Relief and RDEC) from 2000-01.
- Added `get_tax_gap()`: cross-sectional tax gap estimates by tax type,
  taxpayer group, and behaviour component for the most recent year.
- Updated DESCRIPTION to reflect full package scope.
- Updated vignette to cover all functions.

## hmrc 0.1.0

- Initial release.
- `get_tax_receipts()`: monthly cash receipts for 41 tax heads, April
  2016 to present.
- `list_tax_heads()`: catalogue of available tax head identifiers.
- `get_property_transactions()`: monthly residential and non-residential
  property transaction counts by UK nation, April 2005 to present.
- `clear_cache()`: delete locally cached HMRC files.
