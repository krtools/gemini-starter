# gemini-cli-starter

A production-oriented starter for Gemini CLI projects. Does two things:

1. **Project template.** Clone this as the starting point for a new TypeScript/Node project that uses Gemini CLI. You get a sane `.gemini/`, `.geminiignore`, and `docs/` structure with example specs, plans, and rules docs.
2. **User-level config.** The `user-config/` folder contains everything that goes in `~/.gemini/` — global working agreement, subagents, skills, and settings. Install once per machine.

See [GUIDE.md](./GUIDE.md) for the workflow, agent reference, and rationale. The TL;DR is: clear requirements → phased plan → phase-by-phase execution, with human checkpoints between each phase and extra discipline for business logic.

## Quickstart

```sh
# Clone as starter for a new project
git clone <this-repo> my-new-project
cd my-new-project
rm -rf .git && git init

# Install the user-level config (one time per machine)
cd user-config && ./install.sh
cd ..

# Fill in the project-level context file
$EDITOR .gemini/GEMINI.md

# Start Gemini CLI in your project
gemini
```

## What's in here

```
gemini-cli-starter/
├── README.md                   You are here
├── GUIDE.md                    Workflow, agents, philosophy
├── LICENSE
│
├── .gitignore                  Project-level git ignore
├── .geminiignore               Project-level Gemini ignore (tightens context)
├── .gemini/
│   └── GEMINI.md               Project context TEMPLATE — fill in per-project
│
├── docs/
│   ├── README.md               Explains the three doc folders
│   ├── specs/                  Written by requirements-analyst agent
│   ├── plans/                  Written by tech-planner agent
│   ├── rules/                  Written via domain-rules skill (optional, for complex logic)
│   └── examples/               Reference examples of spec/plan/rules docs
│
└── user-config/                Everything for ~/.gemini/
    ├── README.md               Install instructions
    ├── install.sh              Copy into ~/.gemini/ (with backups)
    ├── settings.json
    ├── GEMINI.md               Global working agreement
    ├── agents/                 6 subagents: analyst, planner, reviewers, etc.
    └── skills/
        └── domain-rules/       On-demand skill for business logic rules docs
```

## Philosophy in one paragraph

Agents are good at typing and remembering APIs. They are bad at knowing what you actually want, at enforcing invariants over time, and at catching subtle business logic errors. This starter is built around that asymmetry: split requirements gathering from planning (two agents, structurally separated), split generic code review from domain-logic review (ditto), and make rules explicit in versioned markdown before code gets written. Every phase has a human checkpoint. No orchestrator grades another agent's work.

For the full explanation see [GUIDE.md](./GUIDE.md).

## License

MIT. See [LICENSE](./LICENSE).
