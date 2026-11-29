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
| `pi` | `~/.pi/agent/`, `~/.local/bin/` | Common Pi configuration and profile test helper |
| `pi-personal` | `~/.pi/agent/`, `~/.config/mcp/` | Personal instructions and MCP servers |
| `pi-holistics` | `~/.pi/agent/`, `~/.config/mcp/` | Holistics instructions and MCP servers |
| `claude` | `~/.claude/skills/` | Per-skill links into `shared` for Claude Code |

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
# Pi only
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding shared pi pi-personal
pi update --extensions

# Claude Code only
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding claude

# Everything
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --no-folding shared pi pi-personal claude
```

Use `--no-folding` so credentials, sessions, caches, and other runtime state
remain in `$HOME` rather than being written into the repository.

Update an existing installation, naming the same packages you installed:

```sh
git -C ~/.config/agent-dotfiles pull --ff-only
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --restow --no-folding shared pi pi-personal claude
pi update --extensions
```

Remove the managed links without deleting machine-local runtime state:

```sh
stow --dir="$HOME/.config/agent-dotfiles" --target="$HOME" --delete shared pi pi-personal claude
```

## Install through the dotfiles repository

This repository is included as the `agents` submodule of
[`ChienNQuang/dotfiles`](https://github.com/ChienNQuang/dotfiles).

```sh
git clone --recurse-submodules https://github.com/ChienNQuang/dotfiles.git ~/dotfiles
stow --dir="$HOME/dotfiles/agents" --target="$HOME" --no-folding shared pi pi-personal claude
pi update --extensions
```

Existing checkout:

```sh
cd ~/dotfiles
git pull
git submodule update --init --recursive
stow --dir="$HOME/dotfiles/agents" --target="$HOME" --restow --no-folding shared pi pi-personal claude
```

Credentials are deliberately not synchronized. Authenticate each agent on each
machine after installation.

## Pi profiles

Install `pi/` plus exactly one profile package on a machine. Replace
`pi-personal` with `pi-holistics` in the commands above for a Holistics machine.
The profile packages intentionally overlap at `~/.pi/agent/AGENTS.md` and
`~/.config/mcp/mcp.json`, so they must not be installed together. When migrating
an existing machine, move any servers still needed from the machine-local
`~/.pi/agent/mcp.json` into the selected profile, then remove that legacy file;
the MCP adapter otherwise merges both configurations.

Use the common `pi-profile` helper to test either profile without changing the
live configuration:

```sh
pi-profile list
pi-profile inspect personal
pi-profile update personal
pi-profile run personal
pi-profile prompt personal
```

Test sandboxes live under `~/.cache/pi-profile-tests/`. Managed configuration is
copied into each sandbox so Pi cannot rewrite the repository while testing;
authentication, installed packages, caches, and sessions remain isolated in the
sandbox.
