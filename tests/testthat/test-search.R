corpus <- data.frame(
  doc_id = c("a", "b", "c"),
  text = c(
    "The county granted a tax break of $5 million to the plant.",
    "Residents worry about water and the tax burden on schools.",
    "A new park opened downtown with a playground."
  )
)

test_that("search_regex returns matches with offsets into the source text", {
  out <- search_regex(corpus, query = "\\$[0-9]+ million", by = "doc_id",
                      highlight = c("", ""))
  expect_equal(out$doc_id, "a")
  expect_equal(out$pattern, "$5 million")
  expect_equal(substr(corpus$text[1], out$start, out$end), "$5 million")
})

test_that("search_regex highlights matches and finds nothing when absent", {
  out <- search_regex(corpus, query = "million", by = "doc_id")
  expect_match(out$text, "<b>million</b>", fixed = TRUE)

  none <- search_regex(corpus, query = "zebra", by = "doc_id")
  expect_equal(nrow(none), 0L)
  expect_named(none, c("id", "doc_id", "text", "start", "end", "pattern"))
})

test_that("search_dict matches single words and multi-word terms", {
  out <- search_dict(corpus, by = "doc_id",
                     terms = c("tax break", "water", "playground"))
  expect_setequal(out$term, c("tax break", "water", "playground"))

  hit <- out[out$term == "tax break", ]
  expect_equal(hit$id, "a")
  expect_equal(hit$n, 2)
  expect_equal(substr(corpus$text[1], hit$start, hit$end), "tax break")
})

test_that("search_index ranks the relevant unit first", {
  idx <- nlp_index_tokens(
    nlp_tokenize_text(corpus, by = "doc_id", include_spans = FALSE)
  )
  out <- search_index(idx, query = "water schools", n = 3)
  expect_equal(out$uid[[1]], "b")
  expect_equal(out$method[[1]], "bm25")
  expect_true(all(diff(out$score) <= 0))
})

test_that("search_vector orders rows by cosine similarity", {
  emb <- rbind(a = c(1, 0, 0), b = c(0.9, 0.1, 0), c = c(0, 0, 1))

  out <- search_vector(emb, query = c(1, 0, 0), n = 3)
  expect_equal(out$uid, c("a", "b", "c"))
  expect_equal(out$score[[1]], 1)

  by_name <- search_vector(emb, query = "c", n = 1)
  expect_equal(by_name$uid, "c")
})

test_that("mis-decoded UTF-8 is repaired and clean text is left alone", {
  repair <- textpress:::.repair_mojibake
  expect_equal(repair("governorâ\u0080\u0099s race"), "governor’s race")
  expect_equal(repair("governorâ€™s race"), "governor’s race")

  clean <- c("café—ok", "Señor", "plain", NA)
  expect_identical(repair(clean), clean)
})
