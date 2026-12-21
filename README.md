# agent-dotfiles

Portable configuration for coding agents, organized as one
[GNU Stow](https://www.gnu.org/software/stow/) package per harness plus a
`shared` package for assets every harness uses.

The repository intentionally excludes credentials, sessions, caches, package
installations, and other machine-local runtime state.

## Packages & Composed Skills

Harness configuration lives here as Stow packages:

| Package | Installs to | Contents |
| --- | --- | --- |
| `pi` | `~/.pi/agent/` | Common Pi configuration and shared resources |
| `pi-personal` | `~/.pi/profiles/personal/` | Personal `ppi` profile |
| `pi-holistics` | `~/.pi/profiles/holistics/` | Holistics `ppi` profile |
| `pi-astrixion` | `~/.pi/profiles/astrixion/` | Astrixion `ppi` profile, no bundled MCP accounts |
| `antigravity` | `~/.gemini/config/` | Global Antigravity rules (`AGENTS.md`) |

Skills live in modular **area repositories** (each with `skills/<name>/SKILL.md`
and optional `bb/instructions.md`) and are composed per profile with
`compose-skills.sh`:

| Area repo | Visibility | Scope |
| --- | --- | --- |
| `ChienNQuang/skills-software-engineering` | Public | Product discovery, decomposition, design, reverse engineering |
| `ChienNQuang/skills-thinking-and-writing` | Public | Writing style, prose editing, cutting AI tells |
| `ChienNQuang/skills-pkm` | Public | Personal knowledge management, Tana workflows, study |
| `Astrixion/agent-skills` | Private | Misanthropic, Sonar, Astrixion infra/OpenBao + `bb/instructions.md` |

Compose a profile (clones/pulls area repos into `~/.config/agent-skills/`, stows
their `skills/` into the profile's harnesses, and applies `bb/instructions.md`
when enabled):

```sh
./compose-skills.sh ezarp      # software-engineering + thinking-and-writing + pkm -> bb, agents, claude
./compose-skills.sh astrixion  # software-engineering + thinking-and-writing + astrixion -> bb, agents + bb instructions
```

Add a new harness by creating another top-level package directory that mirrors
its home-directory layout.

## Installation requirements

GNU Stow is required. This is not a skills-only package: Stow installs the
harness-specific configuration as well as the shared skills.

The optional `npx skills` CLI can distribute only `shared/.agents/skills/` to
selected agent harnesses. It does not install the rest of this repository and
therefore does not replace Stow.

## Install standalone

Clone into a directory below `$HOME`, such as `~/.config`.

```sh
mkdir -p ~/.config
git clone https://github.com/ChienNQuang/agent-dotfiles.git ~/.config/agent-dotfiles
```

Then stow the packages you want. Examples:

```sh
# Pi with the personal profile
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding shared pi pi-personal
npm install -g pi-profiles
pi update --extensions
PI_CODING_AGENT_DIR="$HOME/.pi/profiles/personal" pi update --extensions
ppi set-default personal

# Claude Code only
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding claude

# All packages
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding shared pi pi-personal pi-holistics pi-astrixion claude antigravity
```

Use `--no-folding` so credentials, sessions, caches, and other runtime state
remain in `$HOME` rather than being written into the repository.

Update an existing installation, naming the same packages you installed:

```sh
git -C ~/.config/agent-dotfiles pull --ff-only
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --restow --no-folding shared pi pi-personal pi-holistics claude antigravity
pi update --extensions
PI_CODING_AGENT_DIR="$HOME/.pi/profiles/personal" pi update --extensions
PI_CODING_AGENT_DIR="$HOME/.pi/profiles/holistics" pi update --extensions
```

Remove the managed links without deleting machine-local runtime state:

```sh
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --delete shared pi pi-personal pi-holistics claude antigravity
```

## Install through the dotfiles repository

This repository is included as the `agents` submodule of
[`ChienNQuang/dotfiles`](https://github.com/ChienNQuang/dotfiles).

```sh
git clone --recurse-submodules https://github.com/ChienNQuang/dotfiles.git ~/dotfiles
stow --dir="$HOME/dotfiles/agents" --target="$HOME" --no-folding shared pi pi-personal pi-holistics claude antigravity
npm install -g pi-profiles
pi update --extensions
PI_CODING_AGENT_DIR="$HOME/.pi/profiles/personal" pi update --extensions
PI_CODING_AGENT_DIR="$HOME/.pi/profiles/holistics" pi update --extensions
```

Existing checkout:

```sh
cd ~/dotfiles
git pull
git submodule update --init --recursive
stow --dir="$HOME/dotfiles/agents" --target="$HOME" --restow --no-folding shared pi pi-personal pi-holistics claude antigravity
```

Credentials are deliberately not synchronized. Authenticate each agent on each
machine after installation.

## Pi profiles

Profiles are managed by [`pi-profiles`](https://github.com/chaychoong/pi-profiles),
whose command is `ppi`. The Stow packages place versioned configuration directly
under the directories that `ppi` discovers. Profiles share writing preferences in
`APPEND_SYSTEM.md` and load their own `AGENTS.md`. Profiles organize configuration;
they do not isolate OS permissions or change Amp settings.

### Holistics work machine

On a clean machine with Git, Node.js 24 and GNU Stow, install only the work profile:

```sh
set -e
repo="$HOME/.config/agent-dotfiles"
git clone https://github.com/ChienNQuang/agent-dotfiles.git "$repo"
npm install -g @earendil-works/pi-coding-agent pi-profiles
stow --dir="$repo" --target="$HOME" --no-folding shared pi-holistics
PI_CODING_AGENT_DIR="$HOME/.pi/profiles/holistics" pi update --extensions
ppi set-default holistics
ppi list
ppi use holistics
```

If Stow reports a conflict, compare the existing files before replacing anything.
Sign in locally with `/login`. Open `/mcp` and sign in to `notion-holistics` and `slack-holistics`.
For another machine, substitute `personal` or `astrixion` for `holistics` throughout.

### Switching between installed profiles

```sh
npm install -g pi-profiles
ppi list
ppi set-default personal
ppi use personal
ppi use holistics
ppi use astrixion
```

Pass Pi arguments after `--`:

```sh
ppi use holistics -- --model openai-codex/gpt-5.6-sol
ppi use personal -- -p "Summarize this repository"
```

Each profile has independent authentication, sessions, installed packages, and
MCP state. Common settings, models, themes, extensions, and subagent definitions
are linked back to the `pi/` package. Authenticate inside each profile as needed
with `/login` and `/mcp login <server>`.

Choose a different default on each machine with `ppi set-default`. Ordinary
`pi` continues to use the base `~/.pi/agent/` configuration; use `ppi` when a
profile should be active.

## BB profile

From this checkout, install GNU Stow and BB, then run:

```sh
./compose-skills.sh ezarp      # or: ./compose-skills.sh astrixion
sh restore-bb.sh
```

`compose-skills.sh` clones/updates each area repo declared in `profiles/<name>.conf`
under `~/.config/agent-skills/`, stows each repo's `skills/` directory into
`~/.bb/skills/` (and other configured harnesses), and applies any
`bb/instructions.md` via `bb instructions set` when `APPLY_BB_INSTRUCTIONS=1`.

Run `python3 export-bb.py` to refresh `restore-bb.sh` from the running server.
Review the diff before committing. Restore applies the listed preferences and
shortcut overrides and leaves other settings alone. Server data, plugin state,
credentials and chats are outside this backup.
