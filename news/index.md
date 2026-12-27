# Changelog

## hmrc (development version)

### Fixes that change what is returned

- [`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md)
  and
  [`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md)
  returned last year’s edition, without a warning, if GOV.UK failed to
  answer for this year’s. They now go back a year only when GOV.UK says
  this year’s page does not exist, and stop with an error otherwise.
- [`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md)
  and
  [`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md)
  were labelled as cash (`cell_methods = "counts/cash"`). HMRC counts
  each claim in the year the company’s accounting period ended, so they
  are now labelled `"accruals"`.

### Corrections to the help pages and guides

- [`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md):
  the help said that `sme` and `rdec` stay comparable over time. They do
  not. Most small companies moved to the merged scheme in 2024-25, so
  their claims moved from `sme` to `rdec`.
- [`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md):
  import and home VAT start in April 1989, and payments and repayments
  in August 1992. The help said 1985.
- [`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md)
  starts in February 1991, not January.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md):
  `nics_employer`, `nics_employee` and `nics_self_employed` do not add
  up to `nics_total`, which includes smaller classes. The help also
  explains HMRC’s `[X]` mark, the columns that are not returned, and the
  two places where HMRC advises caution.
- [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md):
  the help did not say that the figures are not seasonally adjusted.
- [`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md)
  counts companies claiming the relief, not companies electing into the
  regime.
- [`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md)
  and
  [`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md)
  describe the breaks in their series.
- The guide took repayments off a VAT total that was already net of
  them, ranked totals among the components of the tax gap, and called
  Capital Gains Tax liabilities receipts. The guide and README are now
  built by running their code.

### New features

- `hmrc_property_transactions(adjusted = TRUE)` returns HMRC’s headline,
  seasonally adjusted figures for the UK.
- `hmrc_tax_receipts(tax = )` accepts a tax that HMRC has added to the
  bulletin since the package was released.

### Bug fixes

- A lost connection, a page that GOV.UK does not have and a GOV.UK error
  are now told apart. The error gives the reason and has class
  `hmrc_error_network`, `hmrc_error_not_found` or `hmrc_error_upstream`.
- A download that fails or is not a spreadsheet no longer replaces a
  good copy in the cache.
- Requests are limited to five in ten seconds, as intended; the first 30
  used to go at once. If GOV.UK asks for a wait of over 20 seconds, that
  is an error and not a pause that could last an hour. hmrc now needs
  httr2 1.2.2 or later.
- `start` and `end` must be a single month, and `start` cannot be after
  `end`. Values such as `"2025-13"` gave a confusing error, and reversed
  dates gave an empty table.
- All functions warn when the months or tax years asked for are not in
  the table.
  [`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md)
  and the monthly functions returned no rows without saying why.
- A file whose layout has changed is more likely to stop with an error.
  That covers a heading that fits two columns, a month, year or type
  that appears twice, and an Inheritance Tax table without all its
  columns. Cells that are not numbers, and rows whose date cannot be
  read, are reported. A figure followed by a marker, such as
  `1,234 [r]`, is kept.
- [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md)
  deletes only files that hmrc downloaded. If you had pointed
  `options(hmrc.cache_dir = )` at a folder that held your own work, it
  deleted every file in it. The default cache folder was never affected.
  [`hmrc_cache_info()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_cache_info.md)
  counts the same files.

## hmrc 0.4.1

CRAN release: 2026-11-01

HMRC changed the layout or file names of several publications between
June and August 2026. This release repairs every fetcher against the
current editions, fixes value errors that were returned without warning,
and removes the example error reported by CRAN’s `--run-donttest` check.

### Fixes that change returned values

- [`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md):
  `type = "total"` returned the “All shares” column (GBP 4,320m in
  2024-25) instead of total stamp receipts (GBP 18,205m). It now returns
  the true total. A new type, `"shares_total"`, returns stamp taxes on
  shares.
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
- [`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md):
  `effective_rate_pct` is now in per cent.
- [`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md)
  no longer drops years whose label carries a footnote marker (2008-09
  was missing).
- [`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md)
  keeps the latest projected year and adds a `status` column.
- [`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md)
  now returns `productions` for high-end TV, animation and children’s
  TV, which label the column “Number of programmes”.
- [`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md):
  the September 2026 edition splits the film, high-end TV, animation,
  children’s TV and video games tables into the legacy tax relief and
  the expenditure credits that replace it (AVEC, the Independent Film
  Tax Credit and VGEC). The function now returns HMRC’s “total” columns
  for those sectors. Without this it would have returned the legacy
  relief alone (GBP 131m for film in 2024-25 against a total of GBP
  702m).
- Monthly fetchers
  ([`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
  [`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md),
  [`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
  [`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md),
  [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md))
  returned no rows in sessions with a non-English time locale (for
  example French or German), because month names were parsed with the
  locale. Month names are now matched in English whatever the locale.

### Fixes for upstream changes

- [`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md)
  failed because HMRC retitled the monthly table. Columns are now
  matched by header, so petrol and diesel come from HMRC’s own totals
  rather than a positional sum.
- [`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md)
  failed because HMRC renamed the file to `table_12_1_final.ods`.
- Every parser now locates tables by their labels and columns by their
  header text instead of fixed rows and positions, and fails with a
  classed `hmrc_error_schema` error naming the missing column when HMRC
  changes a layout.
- [`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md)
  reads the September 2026 edition, the first to cover the merged scheme
  and Enhanced R&D Intensive Support (ERIS). HMRC renamed the RDEC total
  to “RDEC & Merged RDEC Total” and cut the tables back to start in
  2016-17 (previously 2000-01). `rdec` now includes merged-scheme claims
  and `sme` includes ERIS, as HMRC reports them, and the `description`
  labels say so. The merged scheme and ERIS are not yet returned as
  separate schemes.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md):
  HMRC relabelled “Electricity Generators Levy” as “Electricity
  Generator Levy” in the September 2026 bulletin. The series keeps its
  `electricity_generators_levy` identifier.

### Additions

- [`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
  [`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md)
  and
  [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md)
  gain a logical `provisional` column.
- [`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md)
  and
  [`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md)
  gain a `status` column.
- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md)
  returns `total_paid_over`. New series HMRC adds to the bulletin
  (Vaping Products Duty is due from October 2026) are returned under a
  snake_case `tax_head` with a one-off message instead of being dropped.
- [`hmrc_meta()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_meta.md)
  now records `published_at`, the GOV.UK publication time of the edition
  the data came from.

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

- [`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md):
  Table 1 of the Capital Gains Tax statistics: estimated number of CGT
  taxpayers, gains, and tax liabilities by year of disposal, in tidy
  long format (`tax_year`, `measure`, `value`). Series begins 1987-88;
  published annually each summer.
- [`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md):
  Table 12.1a of the Inheritance Tax Liabilities Statistics: numbers of
  estates, tax due, average tax, and average effective tax rate by
  net-estate band, for the latest year of death. Annual cross-section
  (~3-year publication lag).
- [`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md):
  Table 1 of the Patent Box reliefs statistics: annual companies
  electing into the regime and total relief claimed. Series begins
  2013-14; published annually in September.
- [`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md):
  Table 1 of the Creative Industries statistics for all eight sector
  reliefs (Film, High-end TV, Animation, Children’s TV, Video Games,
  Theatre, Orchestra, Museums and Galleries). Annual time series back to
  the relief introduction date for each sector.

The catalogue (`catalogue` data,
[`hmrc_search()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_search.md),
[`hmrc_publications()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_publications.md))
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
- New helper
  [`hmrc_meta()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_meta.md)
  extracts the metadata list for citation, audit trails, and
  reproducibility.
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

- New
  [`hmrc_cache_info()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_cache_info.md)
  returns a tidy table of cached files with size, modified time, and age
  in days. The cache directory is attached as the `"cache_dir"`
  attribute.

#### Renamed: `get_*` -\> `hmrc_*`

All exported data functions adopt the `hmrc_*` prefix to match sibling
packages and improve discoverability:

| Before | After |
|----|----|
| [`get_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md) |
| [`get_vat()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md) |
| [`get_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md) |
| [`get_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md) |
| [`get_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md) |
| [`get_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md) |
| [`get_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md) |
| [`get_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md) |
| [`get_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md) |
| [`get_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md) |
| [`list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md) |
| [`clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md) | [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md) |

The old `get_*` and
[`clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md)
/
[`list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md)
names continue to work but emit a one-time-per-session deprecation
warning via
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

- [`get_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md)
  now dynamically detects the latest publication year instead of using a
  hardcoded slug. This prevents the function from breaking when HMRC
  publishes a new annual edition.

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

- Added
  [`get_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  annual Income Tax liabilities by income range, including taxpayer
  counts, total income, tax liabilities, and average tax rates (Table
  2.5).

## hmrc 0.2.0

- Added
  [`get_vat()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  monthly VAT receipts by component (payments, repayments, import VAT,
  home VAT) from April 1973.
- Added
  [`get_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  monthly hydrocarbon oil duty receipts by fuel type (petrol, diesel,
  other) from January 1990.
- Added
  [`get_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  monthly tobacco duty receipts by product (cigarettes, cigars,
  hand-rolling, other) from January 1991.
- Added
  [`get_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  annual Corporation Tax receipts by levy type (onshore, offshore, Bank
  Levy, Bank Surcharge, RPDT, EPL, EGL) from 2019-20.
- Added
  [`get_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  annual stamp duty receipts by type (SDLT, SDRT, stamp duty on
  documents) from 2003-04.
- Added
  [`get_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  annual R&D tax credit claims and cost by scheme (SME R&D Relief and
  RDEC) from 2000-01.
- Added
  [`get_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  cross-sectional tax gap estimates by tax type, taxpayer group, and
  behaviour component for the most recent year.
- Updated DESCRIPTION to reflect full package scope.
- Updated vignette to cover all functions.

## hmrc 0.1.0

- Initial release.
- [`get_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  monthly cash receipts for 41 tax heads, April 2016 to present.
- [`list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  catalogue of available tax head identifiers.
- [`get_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  monthly residential and non-residential property transaction counts by
  UK nation, April 2005 to present.
- [`clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/deprecated.md):
  delete locally cached HMRC files.
