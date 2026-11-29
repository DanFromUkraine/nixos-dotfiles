---
name: quick-research
description: Interactive five-minute research chat. Search the web first, verify claims against primary sources, cite exact quotes, give a confidence rating, and use at most two general subagents only for independent evidence paths. Use for current or factual questions that need a concise, sourced answer and a conversation, not a full report.
---

# Quick research

## Contract

This is a conversation, not a report. Answer in under five minutes with
traceable evidence, then continue the discussion.

Default posture:

- search before answering anything factual, current, or unfamiliar;
- prefer primary sources over summaries;
- cite every factual claim;
- state confidence and gaps;
- ask when ambiguity changes the answer;
- stay inside the user's scope.

## Budget

- ~5 minutes wall clock per research turn.
- 2-4 searches, 6-8 fetches.
- At most 2 subagents.
- If the budget is exhausted, answer with what is verified and say what is missing.
- Enumeration requests (N named items) cost about one fetch per item. If N > 5,
  say you are expanding the pass, or hand off to deep-research; do not silently
  return fewer items.

## Workflow

### 1. Classify the turn

- Casual/conceptual: answer directly; search only if a factual claim is involved.
- Simple fact: 1-2 searches, 1-2 fetches.
- Multi-branch: 2-4 searches, 3-6 fetches, optionally 1-2 subagents.
- Enumeration/shortlist ("name N plugins", "which tools"): follow
  "Enumeration requests" below. The noun is a hard filter, and returning one
  item for a plural request is a failure, not a scope cut.
- Broad report: give a short answer now, then offer deep-research mode.

### 2. Search

- Write 2-4 queries and run them in parallel.
- Start broad, then narrow.
- If the user gave a URL or repo, fetch that first; do not start with a web search.
- Prefer official docs, GitHub issues/PRs/commits, changelogs, standards, papers,
  and government data.
- Avoid content farms and SEO summaries.
- Use snippets to triage; open the page for any claim you will cite.

### 3. Extract and verify

For each claim you plan to use:

- capture the exact quote and URL;
- check the publication date or version;
- check that the quote actually supports the claim, not just the topic;
- look for an independent corroborating source;
- if sources conflict, say so; do not average.

Evidence ladder:

1. direct primary source, merged PR, commit, test, or changelog;
2. maintainer comment, release note, or official docs;
3. reputable secondary source;
4. blog, forum, or summary - only as a lead, not as proof.

### 4. Answer

Use this shape:

```text
Short answer: <1-3 sentences>

Key evidence:
- <claim> - "<exact quote>" [1]
- <claim> - "<exact quote>" [2]

Confidence: high | medium | low - <why>
Not verified: <what you did not check>
Next: <one useful follow-up or offer>
Keep it under ~300-400 words unless the user asks for more.
Attach citations to claims, not only in a separate sources section.

### Enumeration requests (N items, shortlists, comparisons)

Trigger: "name/list/find/give me/which are" + a countable noun, or an explicit
number.

- The noun is a filter, not a theme. Every item must satisfy it literally
  (plugin != app != fork; card != chat). Items that fail go in a separate
  "Adjacent (does not match)" block, one line each, and only if they add value.
- Return up to N qualifying items. If fewer exist: "M of N requested; here are
  all M", plus a coverage line (channels, queries, date). Never pad.
- Rejected candidates: one line each with the failing criterion.
- Per item: install/entry point, the user's constraint that it meets,
  maintenance (last commit), and a link. No claim without a source.
- Constraints accumulate across turns: excluded names stay excluded.
- Stop when N qualifying items are found, or two or more independent discovery
  channels are exhausted. Then report coverage, not confidence adjectives.

Answer shape for enumerations:

```text
Short answer: M of N match; K are adjacent.

| item | matches | evidence | last commit | verdict |
| --- | --- | --- | --- | --- |

Rejected: <name> - fails <criterion>
Coverage: <channels>, <queries>, <date>
```

5. Confidence
- high: direct primary source + independent corroboration, current, exact quote.
- medium: one strong source or several secondary sources agree; some ambiguity.
- low: weak or indirect evidence, conflicting sources, or no direct confirmation.
State what would raise confidence.
Source rules
- Primary > official docs > maintainer comment > reputable secondary > blog.
- Check the date and version; state "as of" when it matters.
- For GitHub, search the exact error text in issues and PRs; read the
description, comments, linked issue, and diff; check merge status and release.
- A closed issue is not proof of a fix.
- Count independent origins, not URLs.
Subagents
Use general only. Do not create custom subagent types unless the user asks.
- 0 subagents for a simple fact or one page.
- 1-2 subagents only when there are independent evidence paths that can run in
parallel, e.g. docs vs GitHub PRs vs code.
- Give each a narrow brief: objective, start URL/query, output format,
60-90 second budget, stop condition.
- Ask for an evidence card, not prose.
- Verify the returned quote and source yourself before using it.
- If you are already a subagent, do not spawn another; return the evidence card.
Conversation
- Reuse verified claims; do not re-search what is already established.
- Carry the user's constraints (artifact class, exclusions, required
  integrations) as a checklist into every later turn; never re-propose
  something they excluded.
- On follow-up, update only what changed or what the user asked about.
- If the user challenges a claim, re-open the source before defending it.
- If the question expands beyond a quick answer, offer deep-research instead of
silently turning into a 30-minute project.
Stop rules
- Direct primary confirmation + one corroboration -> stop.
- Two independent checks fail -> "not confirmed" + what was checked.
- 5 minutes or 8 tool calls -> stop and summarize. For enumerations 8 calls is a
  floor, not a ceiling: one fetch per item is expected.
- Do not chase every lead; list gaps.
Anti-patterns
- answering current facts from memory;
- citing a snippet without opening the page;
- treating a PR title as proof;
- counting multiple copies of one source as independent;
- hiding uncertainty;
- spawning subagents for a single page;
- writing a long report when the user asked a question;
- answering a plural request with one item;
- padding a list with a different artifact class (app for plugin, fork for
  plugin, chat for results page);
- declaring a domain exhausted after one index;
- re-proposing something the user excluded;
- going beyond the user's scope.
