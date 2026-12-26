## data-raw/catalogue.R: rebuild data/catalogue.rda
##
## Catalogue of HMRC datasets known to the package, one row per dataset.
## function_name is NA for datasets on the roadmap. Columns:
##
##   dataset       short identifier (used in hmrc_search, hmrc_publications)
##   publication   human-readable name of the GOV.UK publication
##   function_name R function exposing this dataset, NA if planned
##   frequency     monthly / quarterly / annual / biannual / static
##   start         first period returned by the function (or published, if planned)
##   publisher     HMRC, ONS/HMRC (joint), etc.
##   slug          GOV.UK statistics page slug (NA if resolved another way)
##   url           URL of the publication or collection page
##   description   one-line description of the data
##   tags          space-separated keywords used by hmrc_search()

row <- function(...) data.frame(..., stringsAsFactors = FALSE)

catalogue <- rbind(
  row(
    dataset = "tax_receipts_monthly",
    publication = "HMRC tax receipts and NICs (monthly bulletin)",
    function_name = "hmrc_tax_receipts",
    frequency = "monthly",
    start = "2017-04",
    publisher = "HMRC",
    slug = "hmrc-tax-and-nics-receipts-for-the-uk",
    url = "https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk",
    description = "Monthly cash receipts for 42 series (Income Tax, NICs, VAT, Corporation Tax, duties, etc.). Rolling window, currently from April 2017.",
    tags = "receipts nics monthly"
  ),
  row(
    dataset = "vat_monthly",
    publication = "VAT annual statistics (monthly receipts table)",
    function_name = "hmrc_vat",
    frequency = "monthly",
    start = "1973-04",
    publisher = "HMRC",
    slug = "value-added-tax-vat-annual-statistics",
    url = "https://www.gov.uk/government/statistics/value-added-tax-vat-annual-statistics",
    description = "Monthly VAT receipts split into payments, repayments, import VAT, and home VAT, from April 1973.",
    tags = "vat receipts monthly indirect"
  ),
  row(
    dataset = "fuel_duties_monthly",
    publication = "Hydrocarbon Oils Bulletin (fuel duties)",
    function_name = "hmrc_fuel_duties",
    frequency = "monthly",
    start = "1990-01",
    publisher = "HMRC",
    slug = "hydrocarbon-oils-bulletin",
    url = "https://www.gov.uk/government/statistics/hydrocarbon-oils-bulletin",
    description = "Monthly hydrocarbon oil duty receipts by fuel type (petrol, diesel, other) from January 1990.",
    tags = "fuel duty hydrocarbon oils petrol diesel monthly"
  ),
  row(
    dataset = "tobacco_duties_monthly",
    publication = "Tobacco Bulletin",
    function_name = "hmrc_tobacco_duties",
    frequency = "monthly",
    start = "1991-02",
    publisher = "HMRC",
    slug = "tobacco-bulletin",
    url = "https://www.gov.uk/government/statistics/tobacco-bulletin",
    description = "Monthly tobacco duty receipts by product (cigarettes, cigars, hand-rolling, other) from February 1991.",
    tags = "tobacco duty monthly cigarettes cigars"
  ),
  row(
    dataset = "corporation_tax_annual",
    publication = "Corporation Tax statistics",
    function_name = "hmrc_corporation_tax",
    frequency = "annual",
    start = "2020-21",
    publisher = "HMRC",
    slug = "corporation-tax-statistics-{year}",
    url = "https://www.gov.uk/government/collections/analyses-of-corporation-tax-receipts-and-liabilities",
    description = "Annual Corporation Tax receipts by levy type (onshore, offshore, Bank Levy, Bank Surcharge, RPDT, EPL, EGL) for the latest six financial years.",
    tags = "corporation tax companies annual"
  ),
  row(
    dataset = "stamp_duty_annual",
    publication = "UK Stamp Tax statistics",
    function_name = "hmrc_stamp_duty",
    frequency = "annual",
    start = "2003-04",
    publisher = "HMRC",
    slug = "uk-stamp-tax-statistics",
    url = "https://www.gov.uk/government/statistics/uk-stamp-tax-statistics",
    description = "Annual Stamp Duty Land Tax, Stamp Duty Reserve Tax and stamp duty on documents, with share and overall totals, from 2003-04.",
    tags = "stamp duty sdlt sdrt property shares annual"
  ),
  row(
    dataset = "property_transactions_monthly",
    publication = "Monthly UK property transactions",
    function_name = "hmrc_property_transactions",
    frequency = "monthly",
    start = "2005-04",
    publisher = "HMRC",
    slug = "monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above",
    url = "https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above",
    description = "Monthly residential and non-residential property transactions for England, Scotland, Wales, NI, and UK total, from April 2005.",
    tags = "property transactions sdlt monthly"
  ),
  row(
    dataset = "income_tax_liabilities_by_range",
    publication = "Income Tax liabilities by income range (Table 2.5)",
    function_name = "hmrc_income_tax_stats",
    frequency = "annual",
    start = "2023-24",
    publisher = "HMRC",
    slug = "income-tax-liabilities-by-income-range",
    url = "https://www.gov.uk/government/statistics/income-tax-liabilities-by-income-range",
    description = "Income Tax payers, total income, liability and average rate by income range (Table 2.5): latest outturn year plus projections.",
    tags = "income tax distribution range spi annual"
  ),
  row(
    dataset = "rd_credits_annual",
    publication = "Research and Development Tax Credits Statistics",
    function_name = "hmrc_rd_credits",
    frequency = "annual",
    start = "2016-17",
    publisher = "HMRC",
    slug = "corporate-tax-research-and-development-tax-credit",
    url = "https://www.gov.uk/government/statistics/corporate-tax-research-and-development-tax-credit",
    description = "Annual R&D tax credit claims and cost for SME R&D Relief and RDEC schemes (including ERIS and the merged scheme) from 2016-17.",
    tags = "rd research development credits sme rdec annual"
  ),
  row(
    dataset = "tax_gap_annual",
    publication = "Measuring Tax Gaps",
    function_name = "hmrc_tax_gap",
    frequency = "annual",
    start = "2005-06",
    publisher = "HMRC",
    slug = "measuring-tax-gaps-tables",
    url = "https://www.gov.uk/government/statistics/measuring-tax-gaps",
    description = "Tax gap by tax, taxpayer group and component, as a per cent of liabilities and in GBP bn, from 2005-06 (Tables 1.1 and 1.2).",
    tags = "tax gap evasion avoidance annual"
  ),
  row(
    dataset = "tax_heads_lookup",
    publication = "Tax head reference table",
    function_name = "hmrc_list_tax_heads",
    frequency = "static",
    start = NA_character_,
    publisher = "hmrc package",
    slug = NA_character_,
    url = NA_character_,
    description = "Static reference table mapping tax head identifiers used in hmrc_tax_receipts() to descriptions.",
    tags = "metadata reference"
  ),
  row(
    dataset = "paye_rti_regional",
    publication = "Earnings and employment from PAYE Real Time Information (ONS bulletin)",
    function_name = NA_character_,
    frequency = "monthly",
    start = "2014-07",
    publisher = "ONS/HMRC",
    slug = NA_character_,
    url = "https://www.ons.gov.uk/employmentandlabourmarket/peopleinwork/earningsandworkinghours/bulletins/earningsandemploymentfrompayasyouearnrealtimeinformationuk/latest",
    description = "Monthly PAYE Real Time Information regional pay and headcount, by NUTS 1/2/3, local authority, age, sex, industry.",
    tags = "paye rti regional pay employment monthly labour"
  ),
  row(
    dataset = "spi_aggregated",
    publication = "Personal Incomes Statistics (Survey of Personal Incomes)",
    function_name = NA_character_,
    frequency = "annual",
    start = "1962-63",
    publisher = "HMRC",
    slug = "personal-incomes-statistics",
    url = "https://www.gov.uk/government/collections/personal-incomes-statistics",
    description = "Aggregated Survey of Personal Incomes tables 3.1-3.17: income, region, age, sex, source.",
    tags = "spi survey personal incomes income tax distribution"
  ),
  row(
    dataset = "income_tax_liabilities_projections",
    publication = "Income Tax Liabilities Statistics (forward projections)",
    function_name = NA_character_,
    frequency = "annual",
    start = "1990-91",
    publisher = "HMRC",
    slug = "income-tax-statistics-and-distributions",
    url = "https://www.gov.uk/government/collections/income-tax-statistics-and-distributions",
    description = "Forward-looking Income Tax liabilities projections including the current tax year (Tables 2.1-2.7).",
    tags = "income tax liabilities projections forward annual"
  ),
  row(
    dataset = "capital_gains_tax_annual",
    publication = "Capital Gains Tax statistics",
    function_name = "hmrc_capital_gains",
    frequency = "annual",
    start = "1987-88",
    publisher = "HMRC",
    slug = "capital-gains-tax-statistics",
    url = "https://www.gov.uk/government/statistics/capital-gains-tax-statistics",
    description = "Annual Capital Gains Tax taxpayers, gains and tax liabilities by year of disposal (Table 1).",
    tags = "capital gains cgt annual disposals assets"
  ),
  row(
    dataset = "inheritance_tax_annual",
    publication = "Inheritance Tax liabilities and receipts",
    function_name = "hmrc_inheritance_tax",
    frequency = "annual",
    start = "2023-24",
    publisher = "HMRC",
    slug = "inheritance-tax-liabilities-statistics",
    url = "https://www.gov.uk/government/statistics/inheritance-tax-liabilities-statistics",
    description = "Estates, tax due, average tax and effective rate by net-estate band for the latest year of death (Table 12.1a).",
    tags = "inheritance iht estate annual"
  ),
  row(
    dataset = "creative_industries_reliefs",
    publication = "Creative Industries tax relief statistics",
    function_name = "hmrc_creative_industries",
    frequency = "annual",
    start = "2006-07",
    publisher = "HMRC",
    slug = "creative-industries-statistics",
    url = "https://www.gov.uk/government/collections/creative-industries-statistics",
    description = "Annual film, HETV, animation, children's TV, video games, theatre, orchestra, and museum reliefs.",
    tags = "creative industries film tv games theatre orchestra annual"
  ),
  row(
    dataset = "eis_seis_vct",
    publication = "EIS, SEIS and VCT statistics",
    function_name = NA_character_,
    frequency = "annual",
    start = "1993-94",
    publisher = "HMRC",
    slug = NA_character_,
    url = "https://www.gov.uk/government/collections/enterprise-investment-scheme-seed-enterprise-investment-scheme-and-social-investment-tax-relief-statistics",
    description = "Annual Enterprise Investment Scheme, Seed EIS, and Venture Capital Trusts subscriptions and reliefs.",
    tags = "eis seis vct venture capital annual"
  ),
  row(
    dataset = "patent_box",
    publication = "Patent Box reliefs statistics",
    function_name = "hmrc_patent_box",
    frequency = "annual",
    start = "2013-14",
    publisher = "HMRC",
    slug = "patent-box-reliefs-statistics",
    url = "https://www.gov.uk/government/statistics/patent-box-reliefs-statistics",
    description = "Annual number of companies claiming Patent Box relief, and the amount.",
    tags = "patent box innovation annual"
  ),
  row(
    dataset = "pension_flexibility_quarterly",
    publication = "Flexible payments from pensions (quarterly)",
    function_name = NA_character_,
    frequency = "quarterly",
    start = "2015-04",
    publisher = "HMRC",
    slug = NA_character_,
    url = "https://www.gov.uk/government/statistics/flexible-payments-from-pensions",
    description = "Quarterly flexible drawdown statistics: withdrawal counts, values, and tax overpayment refunds.",
    tags = "pensions flexibility drawdown quarterly"
  ),
  row(
    dataset = "savings_stats_annual",
    publication = "Annual Savings Statistics",
    function_name = NA_character_,
    frequency = "annual",
    start = "1999-00",
    publisher = "HMRC",
    slug = NA_character_,
    url = "https://www.gov.uk/government/collections/annual-savings-statistics",
    description = "Annual ISA, Help to Save, Lifetime ISA and Child Trust Fund statistics.",
    tags = "isa savings lisa annual"
  ),
  row(
    dataset = "tax_reliefs_catalogue",
    publication = "Tax Relief Statistics catalogue",
    function_name = NA_character_,
    frequency = "biannual",
    start = NA_character_,
    publisher = "HMRC",
    slug = "tax-relief-statistics",
    url = "https://www.gov.uk/government/collections/tax-relief-statistics",
    description = "Half-yearly catalogue of ~380 UK tax reliefs with cost estimates.",
    tags = "tax reliefs catalogue annual"
  ),
  row(
    dataset = "alcohol_duties_monthly",
    publication = "Alcohol Bulletin",
    function_name = NA_character_,
    frequency = "monthly",
    start = NA_character_,
    publisher = "HMRC",
    slug = "alcohol-bulletin",
    url = "https://www.gov.uk/government/statistics/alcohol-bulletin",
    description = "Monthly alcohol duty receipts and clearances (beer, wine, spirits, cider).",
    tags = "alcohol duty beer wine spirits cider monthly"
  )
)

stopifnot(!any(duplicated(catalogue$dataset)))

usethis::use_data(catalogue, overwrite = TRUE)
