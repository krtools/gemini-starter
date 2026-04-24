# Project context

<!--
  Replace the <placeholders> with your project's specifics, then delete
  this comment. Keep this file tight — under ~2k tokens. The global
  GEMINI.md (in ~/.gemini/) already covers general working agreement
  and TypeScript style. This file is only for project-specific things.
-->

## Stack

- Language: <e.g. TypeScript 5.x>
- Runtime: <e.g. Node 22.x>
- Package manager: <pnpm | npm | yarn | bun>
- Framework: <e.g. Next.js 15 | Fastify | none>
- Database: <e.g. Postgres via Prisma | none>
- Test runner: <e.g. Vitest | Jest>

## Commands

- Install: `<command>`
- Dev: `<command>`
- Build: `<command>`
- Typecheck: `<command>`
- Lint: `<command>`
- Test: `<command>`
- Test single file: `<command>`

## Entry points

- `<path>` — <purpose>
- `<path>` — <purpose>

## Project-specific conventions

Anything that deviates from or extends the global working agreement.

- <e.g. Route handlers live in `src/routes/` and follow the `handleX` naming pattern>
- <e.g. All DB access goes through `src/db/queries/`, never direct ORM calls from routes>

## Non-obvious things

Things that would surprise a new engineer. The classic "we don't use X because of Y."

- <e.g. We don't use Axios; `fetch` with a thin wrapper in `src/http/` handles everything>
- <e.g. Dates are always stored as ISO strings, never Date objects, because of timezone bugs in 2024>

## Business logic areas

Modules where the `domain-rules` skill should activate. List them here so the agent knows.

- `<path>` — <what domain>
- `<path>` — <what domain>
