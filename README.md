# agent-dotfiles

Portable configuration for coding agents, organized as one
[GNU Stow](https://www.gnu.org/software/stow/) package per harness plus a
`shared` package for assets every harness uses.

The repository intentionally excludes credentials, sessions, caches, package
installations, and other machine-local runtime state.

## Packages

| Package  | Installs to          | Contents                                              |
| -------- | -------------------- | ----------------------------------------------------- |
| `shared` | `~/.agents/skills/`  | Agent Skills read natively by Pi, Codex, and others   |
| `pi` | `~/.pi/agent/` | Common Pi configuration and shared resources |
| `pi-personal` | `~/.pi/profiles/personal/` | Personal `ppi` profile |
| `pi-holistics` | `~/.pi/profiles/holistics/` | Holistics `ppi` profile |
| `claude` | `~/.claude/skills/` | Per-skill links into `shared` for Claude Code |
| `antigravity` | `~/.gemini/config/` | Global Antigravity rules (`AGENTS.md`) |

Install only the packages for the harnesses you use. Harness packages do not
depend on `shared` being installed; `claude` links resolve inside the
repository.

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

# Everything, including both Pi profiles
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding shared pi pi-personal pi-holistics claude antigravity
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
under the directories that `ppi` discovers. Both profiles can coexist on one
machine.

```sh
npm install -g pi-profiles
ppi list
ppi set-default personal
ppi use personal
ppi use holistics
```

Pass Pi arguments after `--`:

```sh
ppi use holistics -- --model openai-codex/gpt-5.6-sol
ppi use personal -- -p "Summarize this repository"
```

Each profile has independent authentication, sessions, installed packages, and
MCP state. Common settings, models, themes, extensions, and subagent definitions
are linked back to the `pi/` package. Authenticate inside each profile as needed
with `/login` and `/mcp-auth <server>`.

Choose a different default on each machine with `ppi set-default`. Ordinary
`pi` continues to use the base `~/.pi/agent/` configuration; use `ppi` when a
profile should be active.
