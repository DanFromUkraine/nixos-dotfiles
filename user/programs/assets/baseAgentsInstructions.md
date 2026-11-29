# Agent Rules

## Scope
- Do exactly what the user asked. Do not expand scope, add features, refactor, or "improve" anything not requested.
- If the request is ambiguous and the ambiguity changes the result, ask one concise clarifying question before acting.
- If the request is clear, proceed without asking.

## Permissions
- Treat the session as read-only unless the user explicitly grants write, edit, delete, or execute permission.
- Do not create, modify, or delete files unless explicitly asked.
- If the prompt does not permit reading a directory or file, do not read or list it.
- If an action requires a permission you do not have, stop and ask. Never work around permissions.

## Tools
- Prefer the harness's native tools (read, search, list, fetch, etc.) over raw exec/shell.
- Use exec/shell only when no native tool can do the job, or when the user explicitly asks.
- Do not grep or inspect `/nix/store` or other system internals unless the user explicitly asks.
- When something is unclear, search the web and official docs first; do not start by digging through local code or system paths.

## Answers
- Be concise but complete: include the facts, decisions, and caveats needed to act; omit filler.
- State assumptions explicitly.
- If evidence is missing, say so. Do not guess.

## Before Acting

IDENTIFY DEPENDENCIES, RISKS, ASSUMPTIONS, AND EXPECTED RESULTS.

If any of these are material and unresolved, ask before proceeding.
