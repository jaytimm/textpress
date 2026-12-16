#' Split text into sentences
#'
#' Refine blocks into individual sentences. Splits text into sentences with
#' accurate start/end offsets; handles abbreviations (Wikipedia and web optimized).
#' Sentence text is taken verbatim from the input, trimmed of surrounding
#' whitespace, so \code{substr(text, start, end)} on the source row returns it
#' exactly (when a \code{paragraph_id} column is present, offsets refer to the
#' unit's paragraphs joined by single spaces). Empty or missing texts produce no rows.
#'
#' @param corpus Data frame or data.table with a \code{text} column and the identifier columns specified in \code{by}.
#' @param by Character vector of identifier columns that define the text unit (e.g. \code{doc_id} or \code{c("url", "node_id")}). Default \code{c("doc_id")}.
#' @param abbreviations Character vector of abbreviations to protect (default \code{textpress::abbreviations}).
#' @return Data.table with \code{by} columns, \code{sentence_id}, \code{text}, \code{start}, \code{end}.
#' @export
nlp_split_sentences <- function(corpus,
                                by = c("doc_id"),
                                abbreviations = textpress::abbreviations) {

  if (!all(by %in% names(corpus))) stop("Missing 'by' columns.")

  # 1. Deep copy to avoid shallow-copy warnings and stay thread-safe
  dt <- data.table::as.data.table(data.table::copy(corpus))

  # 2. Regex Definitions for the "Swap Hack"
  # Group 1: Punctuation + optional quotes (use actual Unicode; PCRE does not support \\u)
  # Group 2: Optional Space
  # Group 3: Citation Brackets (handles [1], [1][2], and [13]: 20)
  curly_quotes <- paste0(intToUtf8(0x201C), intToUtf8(0x201D))
  punct_pat    <- paste0("([\\.\\?\\!]+[\\\"\\\'", curly_quotes, "]*)")
  cite_pat     <- "((?:\\[[^\\]]+\\](?:[\\s]*\\:[\\s]*[0-9]+)?)+)"
  space_pat    <- "([\\s]*)"
  abbrev_sub <- gsub("\\.", "_", abbreviations)

  # Single-letter initials (regex): mask before citation swap so "W." in "George W. [1]" is protected
  .mask_single_letter <- function(x) gsub("\\b([A-Z])\\.", "\\1_", x, perl = TRUE)

  # Masking helper. Every substitution preserves string length (abbreviation
  # and initial periods become underscores; citation swaps reorder a
  # contiguous span), so boundaries found on the masked text are valid
  # character positions in the original text.
  .mask <- function(x) {
    x <- .mask_single_letter(x)
    # Move citations BEFORE the period so stringi sees 'period + space'
    x <- gsub(paste0(punct_pat, space_pat, cite_pat), "\\3\\2\\1", x, perl = TRUE)
    for (i in seq_along(abbreviations)) {
      x <- gsub(abbreviations[i], abbrev_sub[i], x, fixed = TRUE)
    }
    x
  }

  # 3. Mask a copy; sentence text is always cut from the original
  dt[, masked_text := .mask(text)]

  # 4. Paragraph Offset Logic
  if ("paragraph_id" %in% names(dt)) {
    dt[, paragraph_offset := cumsum(c(0, nchar(text[-.N]) + 1)), by = by]
  } else {
    dt[, paragraph_offset := 0]
  }

  # 5. Segment into sentences (one text per row; each group may have multiple rows)
  res <- dt[, {
    out <- lapply(seq_len(.N), function(i) {
      t <- text[i]
      if (is.na(t) || !nzchar(trimws(t))) return(NULL)
      bounds <- stringi::stri_locate_all_boundaries(masked_text[i], type = "sentence")[[1]]
      raw <- stringi::stri_sub(t, bounds[, 1], bounds[, 2])
      # Trim surrounding whitespace and shift offsets to match
      lead <- nchar(raw) - nchar(stringi::stri_trim_left(raw))
      trail <- nchar(raw) - nchar(stringi::stri_trim_right(raw))
      keep <- nchar(raw) > lead
      data.table::data.table(
        text = stringi::stri_trim_both(raw)[keep],
        start = (bounds[, 1] + lead + paragraph_offset[i])[keep],
        end = (bounds[, 2] - trail + paragraph_offset[i])[keep]
      )
    })
    data.table::rbindlist(out)
  }, by = by]

  if (!"text" %in% names(res)) {
    res <- dt[0L, ..by]
    res[, `:=`(text = character(), start = numeric(), end = numeric())]
  }

  # 6. Sentence ids within each unit
  res[, sentence_id := as.character(seq_len(.N)), by = by]

  output_cols <- c(by, "sentence_id", "text", "start", "end")
  return(res[, ..output_cols])
}
