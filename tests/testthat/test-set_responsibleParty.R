testthat::context("set_responsibleParty")

testthat::test_that("We can set responsible party", {
  matt <- set_responsibleParty("Matt", "Jones",
    email = "mbjones@nceas.ucsb.edu"
  )
  me <- set_responsibleParty(
    as.person("Carl Boettiger <cboettig@ropensci.org>")
  )
  eml <- list(
    dataset = list(
      title = "dataset title",
      contact = me,
      creator = list(me, matt)
    ),
    system = "doi",
    packageId = "10.xxx"
  )

  write_eml(eml, "ex.xml")
  testthat::expect_true(eml_validate("ex.xml"))
  unlink("ex.xml")
})

testthat::test_that("We can set a responsible party that's an organization", {
  # Verify this way of calling the function works
  party <- set_responsibleParty(organizationName = "Some Organization")
  testthat::expect_equal(party$organizationName, "Some Organization")

  # Also verify we create valid documents when doing so
  doc <- list(
    dataset = list(
      title = "dataset title",
      contact = party,
      creator = party
    ),
    system = "doi",
    packageId = "10.xxx"
  )

  write_eml(doc, "ex.xml")
  testthat::expect_true(eml_validate("ex.xml"))
  unlink("ex.xml")
})

testthat::test_that("reusing a person with an ORCID does not duplicate elements or fail validation", {
  me <- person(
    "Peter", "Desmet",
    email = "fakeaddress@email.com",
    role = "mdc",
    comment = c(ORCID = "0000-0002-8442-8025")
  )
  eml <- list(
    dataset = list(
      title = "A Minimal Valid EML Dataset",
      creator = as_emld(me),
      contact = as_emld(me)
    ),
    system = "doi",
    packageId = "10.xxx"
  )

  tmp <- tempfile(fileext = ".xml")
  on.exit(unlink(tmp), add = TRUE)
  write_eml(eml, tmp)

  testthat::expect_true(eml_validate(tmp))

  doc <- xml2::read_xml(tmp)
  testthat::expect_length(xml2::xml_find_all(doc, ".//creator/individualName"), 1)
  testthat::expect_length(xml2::xml_find_all(doc, ".//contact/individualName"), 1)
  testthat::expect_equal(
    xml2::xml_text(xml2::xml_find_first(doc, ".//creator/userId")),
    "https://orcid.org/0000-0002-8442-8025"
  )
  testthat::expect_equal(
    xml2::xml_attr(xml2::xml_find_first(doc, ".//creator/userId"), "directory"),
    "https://orcid.org"
  )

  no_orcid <- person("Peter", "Desmet", comment = c(note = "no orcid"))
  testthat::expect_null(as_emld(no_orcid)$userId)

  full_url <- person("Peter", "Desmet", comment = c(ORCID = "https://orcid.org/0000-0002-8442-8025"))
  testthat::expect_equal(
    as_emld(full_url)$userId$userId,
    "https://orcid.org/0000-0002-8442-8025"
  )
})
