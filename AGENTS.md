# agent-dotfiles

Portable configuration for coding agents, organized as GNU Stow packages for
harness settings plus profile-composed skill area repositories:

- `profiles/*.conf` and `compose-skills.sh` compose modular skill area
  repositories (`skills/<name>/SKILL.md` + optional `bb/instructions.md`) into
  `~/.bb/skills/`, `~/.agents/skills/`, and `~/.claude/skills/` with GNU Stow.
- `pi/` installs common Pi settings, themes, extensions, and subagent
  definitions.
- `pi-personal/`, `pi-holistics/` and `pi-astrixion/` share `APPEND_SYSTEM.md`.
  Keep each profile's rules in its own `AGENTS.md` and its optional connectors in `mcp.json`.
- `antigravity/` installs `~/.gemini/config/AGENTS.md` for global Antigravity rules.
- `export-bb.py` / `restore-bb.sh` back up and restore portable BB preferences
  and keyboard shortcuts.

To add a harness, create another top-level package mirroring its home layout.
To add a skill, add it under `skills/<name>/SKILL.md` in the matching area repo
(`skills-software-engineering`, `skills-thinking-and-writing`, `skills-pkm`,
`Astrixion/agent-skills`, or a private work repo) and run `./compose-skills.sh <profile>`.

## Rules

- Never commit credentials, sessions, caches, package installs, or other
  runtime state. `.gitignore` lists the known Pi paths; keep it current.
- Keep paths relative and free of usernames.
- Pi profile packages may coexist because they install under distinct
  `~/.pi/profiles/<name>/` directories. Launch them with the external `ppi`
  profile manager.
- Files here are stowed into `$HOME` as symlinks, so edits take effect
  immediately. After adding or removing files, restow the affected packages.

## Committing

This repository is usually checked out as the `agents/` submodule of
`ChienNQuang/dotfiles`. Commit and push here first, then update the submodule
pointer in the parent:

```sh
git add -A && git commit -m "<summary>" && git push origin main
cd .. && git add agents && git commit -m "agents: <summary>" && git push origin main
```

If this checkout is standalone (not inside `dotfiles/`), only the first line
applies.

## Verifying

- Pi: `printf '{"type":"get_commands"}\n' | pi --mode rpc --no-session` lists
  discovered skills and prompts.
- Claude Code: `~/.claude/skills/<name>/SKILL.md` must resolve to a regular
  file through the link chain.
- Antigravity: `~/.gemini/config/AGENTS.md` must resolve to a regular file.
- Fresh-install check: stow the packages into a temporary `--target` directory
  and confirm no broken links.
