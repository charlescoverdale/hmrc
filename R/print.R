# Every result is a data frame that also carries where it came from.
new_hmrc_tbl <- function(x, source) {
  rownames(x) <- NULL
  attr(x, "source") <- source
  class(x) <- c("hmrc_tbl", "data.frame")
  x
}

#' @export
print.hmrc_tbl <- function(x, ...) {
  s <- attr(x, "source")
  if (is.list(s)) {
    when <- if (is.na(s$published)) paste("saved copy of", s$saved) else paste("published", s$published)
    cat("# ", s$title, ", ", when, "\n# ", s$page, "\n", sep = "")
  }
  NextMethod()
}
