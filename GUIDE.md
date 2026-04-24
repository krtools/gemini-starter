# Guide

The how and why behind this starter.

## The workflow

For **small, obvious tasks**: just prompt the main agent. Fix a typo, add a trivial helper, wire up a button. No ceremony.

For **ambitious or ambiguous work**, follow the three-step rhythm:

### 1. Requirements

```
@requirements-analyst I want to <broad goal>
```

The analyst asks clarifying questions, surfaces hidden assumptions, and produces a spec. Iterate until you confirm, then the agent saves it to `docs/specs/<nnn>-<slug>.md`.

Key property: the analyst has **no code-reading tools**, which prevents drift into implementation. It can only ask questions and write specs.

### 2. Plan

```
@tech-planner plan the work described in docs/specs/001-<slug>.md
```

The planner reads the codebase, identifies affected files, and breaks work into phases. Each phase must be **independently verifiable** — you could stop after any phase and have working, shippable code.

Review the phases. Push back on any that feel too big or too vague. Once confirmed, the plan is saved to `docs/plans/001-<slug>.md`.

### 3. Execute phase by phase

```
execute phase 1 of docs/plans/001-<slug>.md, then stop
```

After each phase: run `@test-runner` to verify, then `@code-reviewer` to check for type safety, error handling, and convention drift. Fix issues. Move to the next phase.

## Business logic — extra discipline

UI scaffolding is forgiving — buttons either appear or they don't. Business logic fails silently. Code compiles, tests pass, outputs look plausible, and the bug surfaces weeks later when someone's invoice is off by a cent.

For anything that touches money, state machines, regulated data, or irreversible actions, add three extra steps:

### Before implementation

Activate the `domain-rules` skill. The agent produces a `.rules.md` file next to the target implementation file, enumerating every rule (`R1`, `R2`, ...), invariant (`I1`, `I2`, ...), and edge case (`E1`, `E2`, ...) with stable IDs and source citations. Assumptions are called out as `A1`, `A2`, awaiting your confirmation.

**You review the rules doc yourself.** This is the step only a human can do — mapping your domain knowledge onto explicit rules. Everything downstream (tests, implementation, review) checks against this doc.

### Types enforce what they can

Two techniques the global `GEMINI.md` instructs agents to use:

**Branded types** for IDs and money, so the compiler catches mixed-up arguments and unit confusion:

```typescript
type UserId = string & { readonly __brand: "UserId" };
type Cents = number & { readonly __brand: "Cents" };
type Dollars = number & { readonly __brand: "Dollars" };
```

**Discriminated unions** for anything with states, so illegal states are unrepresentable:

```typescript
type Charge =
  | { status: "pending"; id: ChargeId; amount: Cents }
  | { status: "settled"; id: ChargeId; amount: Cents; settledAt: Date }
  | { status: "refunded"; id: ChargeId; amount: Cents; refundedAt: Date };
```

### After implementation

```
@logic-reviewer audit src/refunds.ts against src/refunds.rules.md
```

The reviewer goes through the rules doc ID by ID, classifying each as IMPLEMENTED/SUSPECT/NOT IMPLEMENTED/NOT TESTED. It flags undocumented assumptions (rules the code enforces that aren't in the doc) and invariant risks (code paths that could violate `I*`). Fix blockers before shipping.

## Agent reference

Six agents, deliberately minimal. See `user-config/agents/*.md` for the actual definitions.

| Agent | Purpose | Tools | Writes files? |
|---|---|---|---|
| `requirements-analyst` | Clarify what to build | read, glob | Yes, to `docs/specs/` |
| `tech-planner` | Break spec into phases | read, glob, grep, git log | Yes, to `docs/plans/` |
| `logic-reviewer` | Audit business logic against rules | read, glob, grep | No |
| `code-reviewer` | Generic code review | read, glob, grep, git diff | No |
| `researcher` | Deep codebase investigation | read, glob, grep, git log/blame | No |
| `test-runner` | Run typecheck/lint/tests | npm/pnpm/yarn/bun | No |

The critical separations:

- **`requirements-analyst` cannot read source code.** Forces it to focus on the problem, not jump to implementations.
- **`tech-planner` cannot write implementation code.** Forces it to produce a plan, not sneak in edits.
- **`logic-reviewer` is separate from `code-reviewer`.** Domain correctness and style concerns are different jobs. Combining them produces lazy reviews on both fronts.

## Why no orchestrator

Some public subagent collections automate the chain: orchestrator → analyst → architect → planner → dev → tester → validator, with "quality gates" grading each phase. In practice, the grader and the grade-ee have the same biases — the gates rubber-stamp almost everything.

This starter keeps humans in the loop between each phase. It's slower than auto-chaining, but you actually catch problems.

## Why no YOLO mode

`--yolo` auto-approves every tool call. It's how production gets deleted. The `settings.json` here keeps `defaultApprovalMode` at `"default"` (prompts for approval) and leaves `disableYoloMode` off so you can still opt in explicitly when you really want to.

For tools you want to skip approval on (read-only things, safe git commands), use the project-level settings to allow-list them specifically, not YOLO globally.

## When to skip all this

- Hacking on a throwaway script
- Fixing typos or renaming a variable
- Adding a button to a UI
- Anywhere the consequences of a subtle bug are nil

For those: just prompt the main agent. The workflow above is overhead that pays off on non-trivial work, not on everything.

## Honest limits

Gemini CLI and Claude Code have different strengths. This setup closes most of the quality gap for structured engineering work. It does not:

- Guarantee correctness. For load-bearing code, a human domain expert still needs to read the final implementation.
- Replace version control. Use git and small commits; the checkpointing feature is a convenience, not a VCS.
- Work forever without maintenance. The Gemini CLI schema evolves — when a new major version lands, re-verify `settings.json` keys and agent frontmatter fields.
