# user-config/

Everything here goes into `~/.gemini/`. Install once per machine.

## What's in here

```
user-config/
├── install.sh                  Safe installer: backs up existing files, then copies
├── settings.json               → ~/.gemini/settings.json
├── GEMINI.md                   → ~/.gemini/GEMINI.md (global working agreement)
├── agents/                     → ~/.gemini/agents/ (6 subagents)
└── skills/                     → ~/.gemini/skills/ (domain-rules skill)
```

## Install

```sh
./install.sh
```

The script:
1. Creates `~/.gemini/`, `~/.gemini/agents/`, and `~/.gemini/skills/` if missing.
2. For every file it would overwrite, first backs it up with a timestamp suffix (e.g. `settings.json.backup.20260424-163045`).
3. Copies the new files into place.

Nothing gets deleted. If you already had a setup, everything is preserved as `*.backup.<timestamp>`.

## Manual install (if you don't want to run the script)

```sh
mkdir -p ~/.gemini/agents ~/.gemini/skills

# Back up anything you want to keep first!
cp settings.json    ~/.gemini/settings.json
cp GEMINI.md        ~/.gemini/GEMINI.md
cp -R agents/*      ~/.gemini/agents/
cp -R skills/*      ~/.gemini/skills/
```

## After installing

1. Start a new Gemini CLI session (existing ones won't pick up the changes).
2. Run `/agents` to confirm the 6 subagents are loaded.
3. Run `/skills list` to confirm `domain-rules` appears.
4. Optional: open `~/.gemini/settings.json` and set `model.name` if you want to pin a specific model (otherwise Gemini CLI uses its default with automatic Pro/Flash routing via plan mode).

## Warning about settings.json

If you had an existing `~/.gemini/settings.json` with auth configuration, the installer backs it up but then overwrites with the one from this repo. You will need to re-authenticate, or manually merge auth fields from the backup into the new file.

To re-authenticate interactively:

```sh
gemini  # will prompt on first run
```

## Updating later

To update to a newer version of this starter's user config, pull the latest from the repo and run `./install.sh` again. Your previous versions get backed up. Review the diffs and decide what to keep.

## Uninstall

There's no uninstall script because the right thing to uninstall depends on what you want to keep. To remove everything this installed:

```sh
rm -rf ~/.gemini/agents/{requirements-analyst,tech-planner,logic-reviewer,code-reviewer,researcher,test-runner}.md
rm -rf ~/.gemini/skills/domain-rules
# Restore settings.json and GEMINI.md from your backups if you want your old ones back
```
