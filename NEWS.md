# textpress 1.1.3

## Bug fixes

- `nlp_roll_chunks()` now includes every unit within `context_size` of a
  chunk. Previously, for `context_size` greater than 1, it added only the
  units exactly `context_size` positions away and skipped those in between
  (with `context_size = 2`, sentence 3 got sentences 1 and 5 but not 2 and 4).
  Results for `context_size = 1` are unchanged.
- `nlp_split_sentences()` now returns sentence text verbatim from the input.
  A citation marker placed before end punctuation (`"well [1]."`) was
  previously returned reordered (`"well .[1]"`). Sentences are also trimmed
  of surrounding whitespace, with `start` and `end` adjusted so that
  `substr(text, start, end)` on the source row reproduces each sentence
  exactly. Empty or missing texts now produce no rows.
- `read_urls()` repairs text from sites that serve UTF-8 under the wrong
  charset label, so `don’t` no longer arrives as `donâ€™t`. Only strings with
  that signature are changed, and only when the repair yields valid UTF-8.
- `search_regex()` returns an empty table with the usual columns when nothing
  matches, as `search_dict()` already did. It previously returned `NULL`.
- Added tests for `nlp_split_sentences()`, `nlp_roll_chunks()`, and the four
  `search_*()` functions.

## Other changes

- Vignettes are now site-only articles on the pkgdown website and are no
  longer shipped with the package. `knitr`, `rmarkdown`, `DT` and `dplyr` are
  no longer suggested dependencies.
- News examples draw on outlets from the bundled `rss_politics` catalog.

# textpress 1.1.2

## Fetch

- `fetch_urls()` and its DuckDuckGo scraping implementation have been removed.
- `fetch_rss()` adds publisher-supported RSS and Atom discovery. It returns a
  flat table of article URLs and feed-supplied metadata that can be filtered
  before the selected URLs are passed to `read_urls()`.
- `fetch_rss()` assigns stable `doc_id` values. Passing its result table
  directly to `read_urls()` preserves discovery metadata in the returned
  `meta` table.
- `rss_politics` adds a verified collection of 67 active, non-government US
  politics feeds from 61 sources. The exported catalog and its canonical CSV
  cover general political news, Congress, elections, polling, public opinion,
  and state politics; it is available directly as `textpress::rss_politics`.
- `rss_local_rags` adds a pinned Local Rags RSS snapshot with the shared feed
  fields plus Census division, state, county, five-character FIPS geography,
  2023 Rural-Urban Continuum Codes, and metro status. The local catalog omits
  the politics-specific `category` and `source_type` fields. Detailed discovery
  and 3DLNews provenance remain in the source repository.
- `fetch_wiki_refs()` now always returns one flat table for single or multiple
  Wikipedia URLs, allowing its results to pass directly to `read_urls()`.
- Wikipedia requests now identify textpress with a package User-Agent.

## Process

- `nlp_tokenize_text(method = "biber")` now returns spans that point into the
  original text. Previously, start/end positions drifted after intra-word
  hyphens and contractions. Tokens are unchanged.

## Search

- `util_find_abbreviations()` finds in-text abbreviation definitions and
  returns one row per unique `short_form`/`long_form` pair per text unit.
  Parenthetical definitions use the Schwartz & Hearst (2003) algorithm in
  either direction ("tumor necrosis factor (TNF)", "TNF (tumor necrosis
  factor)"); taxonomic abbreviations such as "E. coli" are matched to full
  names such as "Escherichia coli". A new "Abbreviations" vignette walks
  through it.
- `util_fetch_embeddings()` now calls any OpenAI-compatible `/embeddings`
  endpoint and defaults to a local Ollama server with the small `all-minilm`
  model, so no account or API key is needed. Hugging Face's hosted inference
  now requires paid credits. **Breaking:** `api_token` and `api_url` are
  replaced by `model`, `base_url`, and `api_key`. Requests are sent in batches
  (`batch_size`, default 64), and texts longer than `max_chars` (default 1000)
  are cut before sending, since small models such as `all-minilm` reject long
  input.

## Documentation

- Vignettes now run all of their code and render every table, including
  semantic search, rank fusion and the LLM example. Results from network
  steps (feeds, Wikipedia, embeddings, LLM calls) are saved once to
  `vignettes/data/`, so builds and checks run offline. News examples now use
  openly reusable sources (Pew Research Center and The Conversation) and
  follow coverage of the 2026 midterm elections.
- The dictionary search vignette has been removed.

---

# textpress 1.1.1

## Documentation

- Six vignettes added covering the full pipeline: web data, Wikipedia data, regex search, dictionary search, semantic search (RAG), and basic NLP processing.
- Basic NLP vignette walks through `nlp_split_sentences()`, `nlp_tokenize_text()` (word and Biber methods), and `nlp_cast_tokens()` stepwise and as a single pipe.
- README revamped: tighter intro, API map, RAG/agent positioning, vignette links.

## Changes

- `util_fetch_embeddings()` re-added for embedding generation via Hugging Face inference endpoints (reversed 1.1.0 removal; now calls the HF inference API rather than loading models locally).
- `nlp_cast_tokens()` documented and surfaced -- flattens the token list from `nlp_tokenize_text()` into a long-format data frame with optional character spans.
- Suggests trimmed: `ellmer` and unused packages removed.

---

# textpress 1.1.0

## API and naming

- Package is now organized around a **four-stage pipeline**: Fetch → Read → Process → Search. All functions use a consistent verb_noun pattern.
- **Acquire:** `fetch_urls()` (from web search), `fetch_wiki_urls()`, `fetch_wiki_refs()` — return URLs or metadata, not full text.
- **Ingest:** `read_urls()` — read content from URLs into R (replaces `web_scrape_urls`).
- **Process:** `nlp_split_*`, `nlp_tokenize_text()`, `nlp_index_tokens()` (and `nlp_roll_chunks()` for rolling windows).
- **Search:** Four retrieval options — `search_regex()` (regex/KWIC), `search_index()` (BM25), `search_vector()` (cosine over your own embeddings), `search_dict()` (dictionary match; replaces `ner_extract_entities`).
- Common parameters standardized: `corpus` (replaces `tif`), `by` (replaces `text_hierarchy`).

## Removed

- In-package embedding generation (e.g. Hugging Face API). Use your own embedding pipeline and pass your embedding matrix as the \code{embeddings} argument to \code{search_vector()}.
- Legacy names: `web_search`, `wiki_search`, `wiki_find_references`, `web_scrape_urls`, `ner_extract_entities`, `sem_nearest_neighbors` / `sem_search_corpus` (replaced by `search_vector` and `search_regex`).

## Docs

- README revamped around the API map and a single “golden path” workflow.
- DESCRIPTION and package help updated for the four-stage pipeline; version set to 1.1.0.

---

# textpress 1.0.0

- Initial release: URL fetching, URL content reading, NLP processing (split, tokenize, index), and corpus/search utilities.
