# The vignette and the README need files from GOV.UK, which R CMD check must not
# depend on. So they are run here, by hand, and the results are committed. After
# changing the .orig file or README.Rmd, or for new data, run from the package
# root:
#
#   Rscript vignettes/precompute.R
#
# Then read the results: text about the numbers may need changing too.

pkgload::load_all(".", quiet = TRUE, helpers = FALSE)

old <- setwd("vignettes")
knitr::knit("uk-tax-receipts.Rmd.orig", "uk-tax-receipts.Rmd", quiet = TRUE,
            envir = new.env(parent = globalenv()))
setwd(old)
knitr::knit("README.Rmd", "README.md", quiet = TRUE, envir = new.env(parent = globalenv()))
