---
name: Deep Research
description: Orchestrated deep research with a unique run workspace under /tmp/opencode/deep-research. Use for multi-source reports, comparisons, technical or market surveys, and questions that need more than the five-minute quick-research pass. A lead plans and writes, up to five narrowly scoped scouts gather evidence in parallel, and one clean-context verifier audits citations before delivery.
---

# Deep research

## Contract

Produce a cited report, not a stream of consciousness. Default to 10-20 minutes
of wall-clock work. The result must be reusable after the chat ends: everything
lives in a run directory keyed by a unique ID.

Non-negotiables:

- **One writer.** The lead writes `plan.md` and `report.md`. Scouts gather
  evidence. The verifier audits. Neither scout nor verifier writes the report.
- **Flat team.** At most 5 scouts total, at most 3 running at once. No scout may
  launch another subagent. No swarms, no agent debates, no verifier-of-verifier.
- **Evidence before prose.** Do not write a finding until at least one evidence
  card exists for it.
- **Every factual claim has a citation.** Mark inference explicitly. If a claim
  cannot be sourced, say so or remove it.
- **Bounded effort.** Respect the budgets below. When the budget is spent,
  deliver verified findings plus explicit gaps instead of continuing.
- **Reuse verified work.** If the conversation already has sourced claims, reuse
  them and their citations; do not re-search what is settled.

Use `quick-research` instead when the question is a simple fact or a five-minute
answer. Do not use deep research just to look thorough.

Read the four short files under `references/` before phase 1; they are the
templates this workflow refers to.

## Preconditions

This skill needs permission to launch subagents, run shell commands, read and
edit files under `/tmp/opencode/deep-research`, and access that path as an
external directory. If the current agent denies any of these, stop and ask the
user to switch to an agent with those permissions. Do not work around them.

## Subagent roles

The workflow uses two subagent roles. Choose them before launching scouts:

- `SCOUT_AGENT` (default: `general`) — gathers evidence into `notes/`.
- `VERIFIER_AGENT` (default: `general`) — audits the report with a fresh context.

Respect an explicit user choice in the prompt ("scout: explore",
"verifier: general"). Otherwise ask one short line for both roles, and fall
back to the defaults if the user does not care. Do not silently switch roles.

Both roles must be able to write inside `RUN_DIR`. If the chosen agent cannot
write files or lacks web access, stop and ask the user to pick another agent.
Do not fall back to `general` without telling the user.

## Run workspace

Every new research run gets a unique ID and a directory:

```text
/tmp/opencode/deep-research/<RUN_ID>/
├── plan.md
├── notes/
│   └── <scout-slug>.md
├── sources/          # optional page snapshots or data files
├── report.md
└── verification.md
```

Create it once, before planning:

```sh
set -e
mkdir -p /tmp/opencode/deep-research
run_dir="$(mktemp -d "/tmp/opencode/deep-research/dr-$(date +%Y%m%d-%H%M%S)-XXXXXX")"
mkdir -p "$run_dir/notes" "$run_dir/sources"
printf 'RUN_ID=%s\nRUN_DIR=%s\n' "$(basename "$run_dir")" "$run_dir"
```

- `RUN_ID` has the form `dr-YYYYMMDD-HHMMSS-XXXXXX`.
- Copy the printed values into `plan.md`. Shell variables do not persist between
  tool calls.
- Never invent an ID and never reuse one for a new question. To resume, reuse
  the existing `RUN_DIR`.
- If the command fails or prints no `RUN_DIR`, stop and report the failure. Do
  not fall back to a shared or non-unique directory.
- Do not delete a run directory without explicit user permission.

Writes are allowed only under the run directory. Scouts must not edit the
project or any path outside the run directory. If a write is denied, stop and
report the exact path and action; do not work around permissions.

## Resume

If the user returns to an existing run, reuse the `RUN_DIR` from the
conversation or ask for the `RUN_ID`. Read `plan.md` and `verification.md`,
then continue from the first incomplete phase. Do not create a new ID for the
same question.

## Effort scaling

Pick the smallest shape that can answer the question. Scale up only when the
user asks for exhaustive coverage or the first round leaves a core subquestion
unanswered.

| Shape | Scouts | Concurrent | Fetches per scout | Rounds | Wall clock |
| --- | ---: | ---: | ---: | ---: | --- |
| Comparison, 2-3 branches | 2 | 2 | 6-8 | 1 | 8-12 min |
| Standard, 3-5 branches | 3-4 | 3 | 8-12 | 1-2 | 12-18 min |
| Exhaustive, 5+ branches | 5 | 3 | 10-15 | 2 | 20-30 min |

Hard caps: 5 scouts, 15 fetches per scout, 2 rounds, 30 minutes. If the user
wants more, explain the cost and ask before expanding.

When in doubt, use the standard shape: 3 scouts, one round, one verifier. Do not
start with the exhaustive shape.

## Workflow

### 1. Scope and plan (lead)

Ask a clarifying question only if the ambiguity changes the answer. Otherwise
proceed.

Write `<RUN_DIR>/plan.md`:

```markdown
# Plan: <short title>
- RUN_ID: ...
- RUN_DIR: ...
- Question: <one sentence>
- Deliverable: <report length, language, audience>
- Subquestions:
  1. ...
  2. ...
- Source priorities: <primary / official docs / data / papers / maintainers>
- Out of scope: ...
- Budget: <shape, scouts, fetches, wall clock>
- Stop condition: <what must be true to deliver>
```

Keep 2-5 subquestions. They must be distinct enough that two scouts will not
search for the same thing.

### 2. Launch the scout round (lead)

Launch 2-5 `SCOUT_AGENT` subagents in batches of at most 3 concurrent. Issue each
batch's calls in the same turn so they run concurrently. Give each one the full
brief from `references/scout.md`, filled in. A one-line "research X" brief is
not enough: without an objective, output format, source guidance, and
boundaries, scouts duplicate work or leave gaps.

Each brief must include:

- the absolute `RUN_DIR` and its own `OUTPUT_FILE` under `notes/`;
- one subquestion, plus what to include and exclude;
- source priorities and 1-3 starting points;
- the evidence-card format from `references/evidence-card.md` (paste it inline;
  subagents do not inherit the skill base directory);
- a budget: 3-5 minutes, 6-12 fetches (up to 15 for exhaustive), max 20 tool
  calls;
- a stop condition;
- the constraints: read-only outside the run directory, no subagents, no report
  prose, write the output file before returning.

While scouts run, the lead may do one short pass (3-5 tool calls) on the central
claim or a source the scouts are likely to miss. Record any findings in
`notes/lead-<topic>.md` using the same card format. Do not duplicate scout
scopes.

If a scout returns no file, mark it failed and either cover its scope yourself
or launch one replacement. The replacement counts toward the 5-scout cap.

### 3. Synthesize (lead, one writer)

Read every `notes/*.md` file. Then:

1. Group claims by subquestion.
2. Deduplicate identical facts and sources.
3. Resolve conflicts by source quality, date, and independence. If they cannot
   be resolved, disclose both positions instead of averaging.
4. Write `<RUN_DIR>/report.md` using `references/report-template.md`.

Report rules:

- Put `[n]` immediately after the claim it supports, not only in a source list.
- A source may support several claims, but each claim needs its own citation.
- Separate fact from inference: start inference with `Inference:`.
- Prefer 600-1500 words. Deep means verified, not long.
- Do not cite a search snippet. Open the page.
- Do not count multiple copies of one source as independent.

### 4. Verify (one independent pass)

Launch one fresh-context `VERIFIER_AGENT` subagent with `references/verifier.md`, filled
in. Give it only the question and file paths, not the lead's conclusions. It
reads `plan.md`, `report.md`, and `notes/`, then writes `verification.md`. It
must not edit `report.md`.

The verifier checks every factual claim:

- Does the cited source exist and contain the exact quote?
- Does the quote support the claim, or only the topic?
- Is the date/version current enough for the claim?
- Is the claim overstated, missing a caveat, or hiding a conflict?
- Is any part of the question unanswered?
- Did the run waste effort on duplicate sources or unnecessary calls?

Fix only the flagged items. One revision pass, then deliver. If the verifier
still fails the report, deliver with the unresolved issues stated explicitly
rather than looping.

### 5. Deliver

Answer in the user's language. Write `report.md` in the same language unless the
user asks otherwise. Keep the chat answer short; the report carries the detail.

```text
Short answer: <3-5 sentences>
Key findings:
- <claim> — "<exact quote>" [1]
- ...
Confidence: high | medium | low — <why>
Gaps: <what was not verified>
Report: <RUN_DIR>/report.md
Run: <RUN_ID>
```

Offer one useful follow-up. Do not dump the full report unless the user asks.

## Stop rules

Stop and deliver when:

- the core question is answered by primary sources;
- every key claim has a citation and the verifier has audited it;
- remaining gaps are minor and explicitly listed.

Stop earlier if:

- two independent checks fail to confirm a central claim;
- the budget is exhausted;
- a scout is blocked by permissions or a dead source and no replacement is
  worth the cost.

Do not chase every lead. Do not add a round just to use the remaining budget.

## Anti-patterns

- using deep research for a simple fact;
- spawning one scout per source instead of one per subquestion;
- letting scouts write prose reports or edit `report.md`;
- launching nested subagents, swarms, or debate loops;
- writing findings before evidence cards exist;
- citing snippets, SEO summaries, or undated copies;
- treating a closed issue or a PR title as proof;
- hiding conflicts or uncertainty;
- exceeding 5 scouts or 2 rounds without asking;
- deleting the run directory without permission.
