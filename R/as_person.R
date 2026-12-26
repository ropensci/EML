
#' @importFrom emld as_emld
#' @export
emld::as_emld

#' @importFrom emld as_emld
#' @method as_emld person
#' @export
as_emld.person <- function(x, from = "list") {
  tmp <- function(x) {
    orcid <- if ("ORCID" %in% names(x$comment)) x$comment[["ORCID"]] else NULL
    out <-
      list(
        individualName = list(
          givenName = x$given,
          surName = x$family
        ),
        electronicMailAddress = x$email
      )
    if (!is.null(orcid) && !is.na(orcid) && nzchar(orcid)) {
      if (!grepl("^https?://", orcid)) {
        orcid <- paste0("https://orcid.org/", orcid)
      }
      out$userId <- list(
        directory = "https://orcid.org",
        userId = orcid
      )
    }

    class(out) <- c("emld", "list")
    out
  }

  if (length(x) > 1) {
    lapply(x, tmp)
  } else {
    tmp(x)
  }
}
