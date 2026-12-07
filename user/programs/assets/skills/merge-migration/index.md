---
name: migration
description: Merge a target branch into the current branch in an isolated /tmp copy, classify and resolve conflicts, write and independently audit a migration plan for semantic conflicts, validate the merged result, and apply it to the working tree without committing. Use when the user asks to merge, migrate, port, or reconcile changes from another branch, especially when conflicts or overlapping features are expected.
---

# Branch migration

## Outcome

A target ref is merged into the current branch inside an isolated copy. Conflicts are classified and resolved. Semantic conflicts get a written migration plan and an independent audit. The result is validated, shown to the user, and only after explicit approval applied to the real working tree as uncommitted changes.

## Hard rules

1. **Merge only in the copy.** Never run `git merge` in the user's working tree.
2. **Never commit.** Do not commit, push, amend, rebase, tag, or create branches in the real tree. In the tmp copy, keep the merge uncommitted so the patch can be generated against the original `HEAD`.
3. **Two hard gates.** Wait for an explicit answer before (a) executing a migration plan for semantic conflicts and (b) applying anything to the real working tree. Silence is not approval.
4. **Newest wins is a default, not a license.** It applies to mechanical collisions. Never silently drop a feature from either branch.
5. **No guessing.** If you cannot explain why a resolution is safe in one sentence, write a plan and ask.
6. **No invented validation.** Report only commands you ran, with their real results. Mark skipped checks as skipped.
7. **No destructive commands in the real tree.** Never run `git reset --hard`, `git clean -fd`, `git checkout -- .`, or `git restore .` there.

Communicate with the user in the language they used. Keep status updates short and concrete.

## Phase 0 — Inputs and preflight

Required input: `{target}` — branch, tag, or commit to merge into the current branch. If missing, ask one question and stop. Do not infer it from recent branches.

Run:

```bash
ROOT=$(git rev-parse --show-toplevel)
CURRENT=$(git branch --show-current)
ORIG_HEAD=$(git rev-parse HEAD)
TARGET_SHA=$(git rev-parse --verify "${TARGET}^{commit}")
BASE=$(git merge-base HEAD "$TARGET_SHA")
git status --porcelain=v1
```

If `TARGET_SHA` does not resolve, ask whether to fetch. Do not fetch silently.

If `CURRENT` is empty, the repository is on a detached `HEAD`. Report it and confirm with the user before proceeding.

If `git merge-base` fails, the histories are unrelated. Stop and ask; merging unrelated histories is a product decision.

If the working tree is dirty, explain that the final patch will be applied to this tree, so local changes can mix with the migration. Offer:

1. Commit or stash, then continue (recommended).
2. Analyze now, but stop before apply until the tree is clean.
3. Abort.

Wait for the choice. Record `ORIG_HEAD`, `CURRENT`, and the initial `git status` so you can detect drift before applying.

Check for a linked worktree:

```bash
test -f "$ROOT/.git" && echo "LINKED_GITDIR"
```

If `.git` is a file, a plain copy points back to the original git directory. Do not proceed with `cp -a`; use a safe method (detached `git worktree`, clean clone plus patch) or ask the user.

## Phase 1 — Isolated copy

Copy the repository root, not just the current subdirectory.

```bash
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
TMP="/tmp/opencode/migrations/$(basename "$ROOT")-$STAMP"
mkdir -p "$TMP"
cp -a "$ROOT"/. "$TMP"/
test "$(git -C "$TMP" rev-parse --show-toplevel)" = "$TMP"
test "$(git -C "$TMP" rev-parse HEAD)" = "$ORIG_HEAD"
```

- Use a unique path. Never reuse or delete an existing migration directory without permission.
- Prefer a full copy, including `.git`. If dependency/cache directories make the copy impractical, exclude only regenerable directories and restore runnability before validation. Never exclude source, tests, configs, lockfiles, or `.git`.
- Keep analysis artifacts out of the patch:

```bash
mkdir -p "$TMP/.migration"
printf '.migration/\nMIGRATION_PLAN.md\nmigration.patch\n' >> "$TMP/.git/info/exclude"
```

- Verify the copy's `git status` matches the original (apart from intentionally excluded directories). If not, stop.

## Phase 2 — Merge and inventory

```bash
git -C "$TMP" merge --no-commit --no-ff "$TARGET_SHA"
```

`--no-ff --no-commit` gives a reviewable merge state even for a fast-forward, without creating a commit.

- **Exit 0:** merge is staged. Check whether it was already up to date:

```bash
git -C "$TMP" status --short
git -C "$TMP" rev-parse -q --verify MERGE_HEAD
```

If there is no `MERGE_HEAD` and no diff, report "already up to date" and stop.

- **Exit 1:** conflicts. Continue.
- **Any other exit:** stop and report stderr. Do not improvise.

Inventory:

```bash
git -C "$TMP" diff --name-only --diff-filter=U
git -C "$TMP" status --short
git -C "$TMP" ls-files -u
```

Classify each conflict:

- both modified, both added, deleted by one side, renamed by one or both;
- text vs binary vs submodule;
- lockfile or generated file.

Do not hand-merge binary files, lockfiles, or generated files. Choose a side deliberately or regenerate with the project's tool.

For text conflicts, extract the three stages as reference:

```bash
git -C "$TMP" show ":1:$file"   # merge base
git -C "$TMP" show ":2:$file"   # current branch (ours)
git -C "$TMP" show ":3:$file"   # target branch (theirs)
```

Store these under `$TMP/.migration/stages/`.

## Phase 3 — Goals and semantic overlap

For both sides:

```bash
git -C "$TMP" log --oneline --decorate "$BASE"..HEAD
git -C "$TMP" log --oneline --decorate "$BASE".."$TARGET_SHA"
git -C "$TMP" diff --stat "$BASE"..HEAD
git -C "$TMP" diff --stat "$BASE".."$TARGET_SHA"
```

For each conflicted file, read both diffs and the surrounding code, tests, and call sites:

```bash
git -C "$TMP" diff "$BASE"..HEAD -- "$file"
git -C "$TMP" diff "$BASE".."$TARGET_SHA" -- "$file"
```

State each branch's goal as behavior, not file names, with evidence:

- "current branch adds X endpoint and changes auth to Y";
- "target branch renames Z and updates call sites".

If a goal is unclear, say so. Do not invent it from the branch name.

Also check for **semantic conflicts that Git merged cleanly**:

```bash
git -C "$TMP" diff --name-only "$BASE"..HEAD | sort > "$TMP/.migration/ours.files"
git -C "$TMP" diff --name-only "$BASE".."$TARGET_SHA" | sort > "$TMP/.migration/theirs.files"
comm -12 "$TMP/.migration/ours.files" "$TMP/.migration/theirs.files"
```

For every file touched by both sides, check whether the changes interact through the same function, type, config key, route, schema, or invariant. A clean textual merge can still be a logic conflict.

## Phase 4 — Choose the resolution path

### Fast path — newest wins

Use only when all of these are true:

- conflicts are mechanical: formatting, imports, non-overlapping additions;
- no feature behavior is dropped;
- no same-file logic interaction;
- no binary, lockfile, or submodule hand-merge;
- you can explain the resolution safely in one sentence.

For each conflicted hunk, find the side whose change to that region is newer:

```bash
git -C "$TMP" log -1 --format='%ct %h %s' "$BASE"..HEAD -- "$file"
git -C "$TMP" log -1 --format='%ct %h %s' "$BASE".."$TARGET_SHA" -- "$file"
```

Verify with `git log -p` that the newest commit actually touches the conflicted hunk, not just the file. Then:

- if both sides only add independent code, keep both;
- if the newer side supersedes the older change and nothing still depends on it, take the newer hunk;
- regenerate generated files instead of choosing a side.

If the timestamps are equal, the history is unclear, or the result would erase behavior, switch to the plan path.

### Plan path

Use a written plan if any of these are true:

- both branches add or modify features in the same file/function and both must survive;
- the same type, interface, config key, schema, or API contract changed incompatibly;
- the conflict is about logic: conditions, loops, error handling, auth, data model, migrations;
- a modify/delete or rename/rename makes intent unclear;
- binary, submodule, or lockfile conflict;
- newest-wins would drop or disable a feature;
- more than one priority is plausible and the user should choose;
- you cannot explain why the resolution is safe in one sentence.

If a fast-path resolution stops being obvious during execution, stop and switch to the plan path. Do not guess.

## Phase 5 — Write the migration plan

Create `$TMP/MIGRATION_PLAN.md`. Keep it concrete enough for another agent to execute without re-deriving the analysis.

Template:

```markdown
# Migration plan: <current> <- <target>

## Context
- Current branch / HEAD:
- Target ref / SHA:
- Merge base:
- Tmp copy:
- User priority:

## Goals
### Current branch
- ...
### Target branch
- ...

## Conflict inventory
| File | Type | Current intent | Target intent | Decision | Confidence |
|---|---|---|---|---|---|

## Resolution
1. `<file>`
   - Keep:
   - Remove:
   - Adapt call sites:
   - Generated files:

## Cross-file impact
- Types/interfaces:
- Imports/exports:
- Config/env:
- Schema/data:
- API/contracts:
- Tests:

## Validation
- [ ] no conflict markers
- [ ] build/typecheck
- [ ] lint/format
- [ ] targeted tests:
- [ ] full test suite:
- [ ] smoke test:
- [ ] current-branch behavior preserved:
- [ ] target-branch behavior preserved:

## Risks and rollback
...

## Open questions
...
```

Rules for the plan:

- Every conflicted file must appear in the inventory.
- Every resolution step must name the file and the intended final behavior.
- Include cross-file effects: call sites, imports, types, config, schema, tests.
- Include the exact validation commands you intend to run.
- Mark uncertainty explicitly; do not hide it in confident prose.
- Never apply `MIGRATION_PLAN.md` to the real working tree.

## Phase 6 — Independent audit

Spawn one subagent with edit access and a fresh context. Do not ask it to perform the migration. Give it the tmp path, plan path, and commit SHAs, and use this prompt:

```text
You are auditing a merge migration plan. Work only in <TMP>. Do not execute the migration, do not modify source files, and do not commit.

Read <TMP>/MIGRATION_PLAN.md. For every claim:
- verify it against the actual code and the three merge stages;
- check symbols, imports, function signatures, types, call sites, config keys, schema/data migrations, and tests;
- check that every conflicted file and every cross-file dependency is covered;
- check that the validation commands exist and actually exercise the changed behavior.

Edit only MIGRATION_PLAN.md. Fix only mistakes that would definitely break the build, tests, runtime, or data. Do not make stylistic edits and do not change product decisions. If a decision is genuinely ambiguous, add it to "Open questions" instead of guessing. For each correction, add a one-line evidence note.

Return: corrections made with evidence, remaining risks, and confidence (high/medium/low).
```

If the subagent cannot edit files, have it return the corrected text and apply the corrections yourself.

After it returns:

- read the plan diff;
- verify the auditor's corrections, do not accept them blindly;
- if a product decision changed, surface it to the user;
- if the plan has a fatal flaw, revise it and re-audit before the user gate.

## Phase 7 — User decision gate

Stop. Do not execute the plan yet.

Present, in the user's language:

- current branch and target, with SHAs and merge base;
- goals of both branches;
- conflict count and a compact table;
- the proposed resolution per file;
- what behavior will be kept, changed, or removed;
- validation plan;
- known risks and open questions;
- tmp path.

If priority is genuinely unclear, offer options such as:

1. **Preserve both features** — merge both intents; more changes, lowest feature loss (recommended when both are needed).
2. **Prefer current branch** — keep current behavior on conflicting hunks; port target only where safe.
3. **Prefer target branch** — adopt target behavior; drop current behavior on conflicting hunks.
4. **Newest wins per hunk** — fastest, highest regression risk.
5. **Per-file decision** — walk through each conflict separately.

Use the question/ask tool if available; otherwise ask in plain text. Wait for an explicit confirmation or choice. A question or a priority change is not approval: update the plan and present it again.

## Phase 8 — Execute and validate in the copy

Follow the plan. For each file:

- edit the merged worktree file, using stages 1/2/3 as reference;
- never use `git checkout --ours` or `--theirs` on a whole file unless the plan explicitly says the whole file comes from one side;
- regenerate generated files with the project's tool;
- stage the resolved file with `git add`.

Then check:

```bash
git -C "$TMP" diff --name-only --diff-filter=U
git -C "$TMP" diff --check
git -C "$TMP" grep -n -E '^(<<<<<<<|=======|>>>>>>>)' -- . || true
```

The first command must be empty. Inspect any conflict-marker hits; markers in documentation or test fixtures may be legitimate. Also search untracked files if the project can create them during resolution.

### Validation

Detect the project's real commands from `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Makefile`, `justfile`, or CI config. Run the fastest checks first:

1. format check;
2. lint;
3. typecheck;
4. build;
5. targeted tests for the changed modules;
6. full test suite;
7. smoke test / app boot;
8. explicit behavior checks for both branches.

Rules:

- A migration is not validated by the absence of conflict markers.
- If a check fails, determine whether it also fails at the base commit before blaming the migration.
- Fix migration-caused failures in the tmp copy only.
- Never weaken, skip, or delete a test to make the migration pass.
- If a fix changes behavior beyond the plan, update the plan and mention it at the final gate.
- Record the exact command and result for every check. Mark skipped checks as skipped.

Clean validation artifacts before generating the patch. Review `git status --short` and ensure only intended source changes remain.

## Phase 9 — Final review gate

Stop. Do not apply anything to the real tree yet.

Show:

- merge source and target, commit range;
- files changed and the behavior that changed;
- validation commands and results;
- known risks and what was not verified;
- tmp path and patch path;
- explicit statement: "The working tree is untouched. Nothing has been committed."

Ask for the final decision:

1. Apply to the working tree.
2. Adjust the migration.
3. Discard.

Wait for an explicit answer.

## Phase 10 — Apply to the working tree and stop

Before applying, re-check the real tree:

```bash
test "$(git -C "$ROOT" rev-parse HEAD)" = "$ORIG_HEAD"
git -C "$ROOT" status --porcelain=v1
```

If `HEAD` moved or the tree changed since preflight, stop and ask. Do not overwrite or mix in new local changes.

Generate the patch from the tmp copy:

```bash
git -C "$TMP" add -A
git -C "$TMP" status --short
git -C "$TMP" diff --cached --binary HEAD -- . \
  ':(exclude)MIGRATION_PLAN.md' ':(exclude).migration/**' \
  > "$TMP/migration.patch"
```

Check and apply:

```bash
git -C "$ROOT" apply --check "$TMP/migration.patch"
git -C "$ROOT" apply "$TMP/migration.patch"
```

If `--check` fails, stop and report. Do not force, do not use `--3way` unless the user explicitly approves, and do not fall back to copying files blindly.

Verify:

```bash
git -C "$ROOT" status --short
git -C "$ROOT" diff --check
```

Compare the changed-file list with the expected list. If anything unexpected appears, report it; do not revert it without asking.

If the patch changes submodule pointers, tell the user to run `git submodule update --init --recursive` themselves. Do not do it silently.

Then:

- do not commit;
- do not push;
- do not stage in the real tree unless the user asked;
- do not delete the tmp copy;
- report the applied files, the fact that changes are uncommitted, and the tmp path;
- state clearly that the result was applied as a working-tree patch, not as a Git merge state, so the user will make a normal commit;
- stop.

## Failure handling

- **Untracked file collision during merge:** stop. Never delete user files.
- **Conflict too ambiguous:** stop, present options, do not guess.
- **Auditor finds a fatal flaw:** revise the plan, re-audit, re-present.
- **Validation fails and the fix is not obvious or safe:** stop with the failing command and output.
- **User rejects:** leave the real tree untouched; ask before deleting the tmp copy.
- **Real tree changed before apply:** abort apply and ask.
- **Need to undo in tmp:** `git -C "$TMP" merge --abort` or reset only inside `$TMP`.

## Report template

```text
Migration status
- Current: <branch> @ <sha>
- Target: <ref> @ <sha>
- Merge base: <sha>
- Conflicts: <n> files
- Strategy: <newest-wins | preserve both | prefer current | prefer target | per-file>
- Validation: <passed/failed/skipped summary>
- Risks: <known risks>
- Working tree: untouched
- Tmp: <path>
- Next: waiting for your confirmation
```
