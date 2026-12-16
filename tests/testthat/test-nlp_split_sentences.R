test_that("sentence text matches the source at its offsets", {
  text <- "Dr. Smith met the U.S. team.  It went well [1]. E. coli was found!   Then  more."
  s <- nlp_split_sentences(data.frame(doc_id = "1", text = text), by = "doc_id")

  expect_equal(
    s$text,
    c("Dr. Smith met the U.S. team.", "It went well [1].",
      "E. coli was found!", "Then  more.")
  )
  expect_equal(substring(text, s$start, s$end), s$text)
})

test_that("Wikipedia-style citations after punctuation stay in place", {
  text <- "It was attacked.[32][33] Debate exists.[34] Done."
  s <- nlp_split_sentences(data.frame(doc_id = "1", text = text), by = "doc_id")

  expect_equal(s$text, c("It was attacked.[32][33]", "Debate exists.[34]", "Done."))
  expect_equal(substring(text, s$start, s$end), s$text)
})

test_that("empty and missing texts produce no rows", {
  corpus <- data.frame(doc_id = c("a", "b", "c"), text = c("One. Two.", "", NA))
  s <- nlp_split_sentences(corpus, by = "doc_id")
  expect_equal(s$doc_id, c("a", "a"))

  none <- nlp_split_sentences(data.frame(doc_id = "a", text = ""), by = "doc_id")
  expect_equal(nrow(none), 0L)
  expect_named(none, c("doc_id", "sentence_id", "text", "start", "end"))
})
