# Evidence card format

One card per claim. Copy quotes exactly; do not paraphrase inside quotation
marks. If you shorten a quote, use `...` and keep the original wording around
it.

```markdown
## Claim
<one falsifiable sentence>

- **Source:** <title>
- **URL:** <url>
- **Quote:** "<exact quote>"
- **Published/updated:** <YYYY-MM-DD | version | "undated">
- **Source type:** primary | official docs | maintainer | data | paper | secondary | blog
- **Supports:** <what this quote proves, and what it does not>
- **Confidence:** high | medium | low
- **Caveats:** <sample size, conflict, translation, paywall, etc.>

## Open questions
- ...
```

Rules:

- Open the page before writing the card. A search snippet is not evidence.
- Record the language of the quote if it is not English.
- One URL per card. If two sources support the same claim, write two cards or a
  second card labelled `Corroboration`.
- A primary source outranks an official summary, which outranks a maintainer
  comment, which outranks a reputable secondary source. A blog is a lead, not
  proof.
- If the source is undated, write `undated` and lower confidence when currency
  matters.
- If sources conflict, record both cards; do not average them.
- If you cannot verify a claim, do not write a card for it. Put it under
  `Open questions` instead.
