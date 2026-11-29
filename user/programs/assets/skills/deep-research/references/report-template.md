# Deep research report template

The lead writes `<RUN_DIR>/report.md` using this shape. Keep the structure, drop
empty sections, and do not add filler.

```markdown
# <Title>

**Question:** <one sentence>
**Run:** <RUN_ID>
**Date:** <YYYY-MM-DD>
**Short answer:** <3-5 sentences>

## Findings

### 1. <Finding>
<claim> [1]
<claim> [2]

### 2. <Finding>
<claim> [3]

## Conflicts and gaps

- **Conflict:** <source A says X; source B says Y>. Resolution: <why one wins,
  or why it remains unresolved>.
- **Gap:** <what was not verified and why>.

## Confidence

**high | medium | low** — <why>. What would raise confidence: <specific check>.

## Sources

[1] <Author or organization>. "<Title>." <URL>. <Published/updated>. <Source type>.
[2] ...
```

Rules:

- Put `[n]` immediately after the claim it supports. A source list alone is not
  a citation.
- Every factual sentence needs a citation. Mark reasoning with `Inference:`.
- Prefer primary sources; state the source type in the source list.
- Disclose conflicts instead of smoothing them over.
- If a subquestion has no verified evidence, write `No verified evidence` and
  explain what was checked.
- Keep the report to 600-1500 words unless the user asks for more.
