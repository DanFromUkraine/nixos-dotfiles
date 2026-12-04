---
name: Explain Code
description: Explain what code is for, how it behaves, and where it breaks. Use when asked to explain, trace, or understand code, why it looks the way it does, or whether it works as intended.
---

# Explain Code

**Prime rule:** answer "what is this for, and is it doing that?" before "how". A mechanics tour that misses purpose or the main defect is a failed explanation.

## 1. Purpose and contract

- Find the caller and actual arguments first. Never explain a leaf function in isolation.
- Read comments, tests, docs, and commit messages. Treat `TODO`, `FIXME`, `GAME LOGIC HERE`, and `stub` as intent evidence; open the surrounding function, not just the grep line.
- State one sentence of purpose and one line of contract: inputs → expected outcome. A comment proves intent, not behavior.
- If one unknown (caller arg, config, threshold) changes the verdict, ask one question or cover both branches. Do not guess.

## 2. Cache

- Notes live in `<repo-root>/agent_data/` (or cwd if no git): flat `.md` files only, no subdirectories.
- Before searching, match note filenames and aliases; read relevant notes. Notes are leads, not evidence.
- Always open cited snippets. If cited behavior, a cited symbol, or a critical hunk changed, discard the note, research from scratch, and rewrite it fully. Otherwise revalidate it.
- Note name: lowercase repo-relative path with `/` → `__`, plus `--symbol` (e.g. `src__auth.ts--login.md`).

## 3. Explain, test, verify

- Trace caller → branches → callees → data/IO. For decision logic, use a **condition → action → consequence** table.
- Note weird details: misleading names, dead code, swallowed errors, magic constants, ordering, stale state, TODOs.
- Only form **testable uncertainties** (intent/behavior/history), each with a falsifier. No hypothesis without a question it answers.
- Build at least one **counterexample**: `N±1`, all-zeros/all-ones, just-appeared/cleared, partial match, reset, duplicate events. A passing input is not verification.
- Run the smallest safe test or harness if possible; temp files in `/tmp`, no repo edits. If not runnable, say "static analysis only" and cap confidence at **Medium**.
- Git: scoped `log -S/-G/-L` and `blame`; find when the behavior or fix appeared and which tests/docs changed with it. Read the commit yourself.

## 4. Decide and verify

- Rank: contract violation/wrong output > crash/data loss > reliability > edge case > style. An edge case that breaks a realistic scenario is the **main finding**.
- Confidence: **High** = execution/reproduction or two independent evidence paths; **Medium** = static trace; **Low** = no caller trace/ambiguous; **Unknown**. Overall confidence is the weakest claim the answer depends on.
- **Bug claims:** High only with a counterexample or failing test.
- Subagents: 2+ hypotheses → one per hypothesis (max 4); non-trivial verification → one fresh verifier. Launch in parallel. Brief: repo root, question, hypothesis, files, read-only; output ≤150 words with verdict, confidence, evidence, counterexample, falsifier. Main agent opens decisive snippets; only main writes notes.

## 5. Answer (one-minute read)

- **TL;DR** = purpose + main finding + confidence.
- Then: why it exists → contract → flow/decision table → divergence → data-evolution table (2-4 iterations) → top edge cases (✅/⚠️/❌) → unresolved alternatives (only if they change the verdict) → git (≤3 bullets).
- Prose: 250-300 words, max 350. Tables, diagrams, lists, headings, code, and refs are excluded. Density: ≤6 bullets/section, ≤6×4 table, ≤12 words/cell, ≤10 nodes, ≤8 lines of code. Aim for one screen; hard max ~80 lines.
- Prefer tables/diagrams over prose; Mermaid only if rendered, else ASCII. No duplicate flow, no decorative emojis, no wall of text.
- No preamble, no restating, no conclusion, no large code blocks. Follow-ups: delta only.

## 6. Save note

- After every explanation (unless the user opts out), write/update one note per subject in `agent_data/`.
- Include: intent, main finding, key facts (≤10), call sites, decision policy, data evolution, counterexample, edge cases, unresolved, git, confidence, verified commit/hash.
- Target 50-100 lines; the note holds details cut from chat. If writing is denied, put it in chat and say it was not saved.

**Never:** mechanics before purpose; leaf without caller; no counterexample; High without execution; bug buried in edge cases; intent comments ignored; template over thinking.
