sents <- data.frame(
  doc_id = "a",
  sentence_id = as.character(1:7),
  text = paste0("S", 1:7, ".")
)

test_that("context includes every neighbour within context_size", {
  out <- nlp_roll_chunks(sents, by = c("doc_id", "sentence_id"),
                         chunk_size = 1, context_size = 2)
  expect_equal(out$text[[3]], "S1. S2. S3. S4. S5.")
  expect_equal(out$text[[1]], "S1. S2. S3.")
  expect_equal(out$text[[7]], "S5. S6. S7.")
})

test_that("context_size = 1 and 0 behave as expected", {
  one <- nlp_roll_chunks(sents, by = c("doc_id", "sentence_id"),
                         chunk_size = 1, context_size = 1)
  expect_equal(one$text[[4]], "S3. S4. S5.")

  zero <- nlp_roll_chunks(sents, by = c("doc_id", "sentence_id"),
                          chunk_size = 1, context_size = 0)
  expect_equal(zero$text, paste0("S", 1:7, "."))
})

test_that("multi-unit chunks add context on both sides", {
  out <- nlp_roll_chunks(sents, by = c("doc_id", "sentence_id"),
                         chunk_size = 2, context_size = 1)
  expect_equal(out$text[[2]], "S2. S3. S4. S5.")
})

test_that("context does not cross grouping boundaries", {
  two <- data.frame(
    doc_id = c("a", "a", "b", "b"),
    sentence_id = c("1", "2", "1", "2"),
    text = c("A1.", "A2.", "B1.", "B2.")
  )
  out <- nlp_roll_chunks(two, by = c("doc_id", "sentence_id"),
                         chunk_size = 1, context_size = 3)
  # identical windows are deduplicated within a document
  expect_equal(out$text, c("A1. A2.", "B1. B2."))
})
