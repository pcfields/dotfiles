# Dotfiles Strategy & Philosophy

> This document explains the reasoning behind the major decisions in this dotfiles
> setup. It exists because full OS rebuilds happen rarely and the details are
> easy to forget.

## Overview

This dotfiles repo manages a full development environment for Ubuntu-based Linux
systems, mainly Pop!_OS, using four package managers with distinct roles.

**Each tool has one job. Avoid overlapping responsibilities.**

```text
install.sh
  apt → stow → agent-links → fish → fonts → ohmyposh → rustup → nix → flatpak → mise-runtimes → opencode → code-health → zsa-wally
```

## Package managers

### APT

Use apt for system libraries, drivers, build tools, desktop apps that need deep
OS integration, and anything required before Nix is installed.

Examples: `build-essential`, `cmake`, `git`, `curl`, `stow`, `code`,
`slack-desktop`, `vivaldi-stable`, `ffmpeg`, `gnome-tweaks`.

Config file: `packages/apt-packages.txt`

### Nix + Home Manager

Use Nix and Home Manager for CLI dev tools where you want latest versions,
especially the editor (Neovim).

Examples: `ripgrep`, `fd`, `bat`, `eza`, `neovim`.

Config files:
- `nix/.config/nix/flake.nix`
- `nix/.config/nix/home.nix`

### Flatpak

Use Flatpak for sandboxed GUI apps that are better maintained there and do not
need tight system integration.

Examples: OBS Studio, Inkscape, GIMP, Postman, Insomnia.

Config file: `packages/flatpak-packages.txt`

### mise

Use mise for programming language runtimes that need version switching between
projects.

Examples: Node.js, Python, Erlang, Elixir, Zig.

Config file: `mise/.config/mise/config.toml`

Used on both platforms. On Windows mise comes from scoop, so runtimes are
managed the same way everywhere.

### Scoop and npm (Windows only)

Windows has no Nix, so its tooling comes from two places rather than one.

Scoop is the default and covers standalone tools such as `lua-language-server`,
`marksman`, `biome`, `shellcheck`, `shfmt`, and `stylua`. Developer tools
distributed as Node packages instead come from npm: TypeScript, extracted VS
Code language servers, Emmet, Tailwind, GraphQL, YAML, Bash, Dockerfile, Taplo,
and Prettier.

Windows installs what Scoop has and takes the Node-based tools from npm, with
Node supplied by mise.

Config files: `packages/scoop-packages.txt`, `packages/npm-global-packages.txt`,
`packages/pip-packages.txt` (Python-based tools, with Python supplied by mise;
empty at the moment)

**Why not Mason for language servers?** Mason would cover all of them from
inside Neovim and is the obvious alternative. It is rejected here because its
state lives in a gitignored directory with no lockfile, so a rebuilt machine
silently gets whatever is latest and nothing in the repo records what should be
there. Keeping the list in `packages/npm-global-packages.txt` costs one manual
step and keeps every dependency declared in the repo -- the same reason Linux
uses Nix rather than Mason.

### Mason (DAP adapters only)

Mason installs `js-debug-adapter`, `codelldb`, and `netcoredbg`, and nothing
else. The install list lives in the `:DapInstallAdapters` command in
`nvim/.config/nvim/lua/pcf/plugins/debugging/dap.lua`. Installation is explicit,
so ordinary Neovim startup never refreshes the Mason registry or downloads an
adapter.

All three adapters are packaged in nixpkgs (`vscode-js-debug`,
`vscode-extensions.vadimcn.vscode-lldb`, and `netcoredbg`), so on Linux alone
Mason would be unnecessary. The reason it stays is Windows: Scoop/npm do not
provide one consistent source for all three release formats and executable
layouts. Mason handles those downloads and paths on both platforms.

The pinning argument that makes Nix right for language servers is also weaker
here. A drifting language server changes diagnostics and completions every day;
a debug adapter is a protocol bridge that only matters when a breakpoint is set,
and version drift rarely breaks it. Using Mason on both platforms keeps one code
path instead of two, and lets rustaceanvim auto-detect codelldb with no
configuration.

If reproducibility of *everything* ever matters more than that simplicity, the
Linux side can move to nixpkgs -- at the cost of platform-conditional adapter
paths in `dap.lua` and an explicit `vim.g.rustaceanvim.dap.adapter`.

**The tradeoff, stated plainly:** the npm step is manual and easy to forget. Skip
it and Neovim starts perfectly, then silently offers no TypeScript completion,
no go-to-definition and no diagnostics, with nothing in the UI explaining why.
`docs/install-windows.md` therefore makes it an explicit numbered step with a
`where.exe` verification.

## Directory structure

```text
~/dotfiles/
├── install.sh
├── install/
│   ├── install-apt.sh
│   ├── stow-dotfiles.sh
│   ├── install-agent-links.sh
│   ├── install-fish.sh
│   ├── install-fonts.sh
│   ├── install-ohmyposh.sh
│   ├── install-rustup.sh
│   ├── install-nix.sh
│   ├── install-flatpak.sh
│   ├── install-mise-runtimes.sh
│   ├── install-opencode.sh
│   ├── install-code-health.sh
│   ├── install-zsa-wally.sh
│   └── windows/
├── lib/
│   └── common.sh
├── packages/
├── docs/
├── git/.config/git/
├── nix/.config/nix/
├── mise/.config/mise/
├── nvim/.config/nvim/
├── ohmyposh/.config/ohmyposh/
├── agents/.agents/
├── antigravity/.gemini/config/
├── claude/.claude/
├── opencode/.config/opencode/
├── powershell/
└── wezterm/
```

## Stow model

GNU Stow creates symlinks from each top-level config directory into `$HOME`.
The directory structure inside each package mirrors the target location in the
home directory.

```text
nvim/.config/nvim/init.lua           → ~/.config/nvim/init.lua
nix/.config/nix/flake.nix            → ~/.config/nix/flake.nix
mise/.config/mise/config.toml        → ~/.config/mise/config.toml
opencode/.config/opencode/opencode.json  → ~/.config/opencode/opencode.json
agents/.agents/AGENTS.md             → ~/.agents/AGENTS.md
```

To add a new config package:

1. Create the directory structure, for example `myapp/.config/myapp/`.
2. Add the config files.
3. Add `myapp` to `STOW_PACKAGES` in `install/stow-dotfiles.sh`.
4. Run `./install.sh stow`.

## Shared agent config

One source of truth for AI agent instructions and skills lives in the `agents`
stow package, stowed to `~/.agents/`:

```text
agents/.agents/AGENTS.md          global instructions for every harness
agents/.agents/skills/<name>/     shared skills (SKILL.md format)
```

How each harness picks it up:

| Harness     | Instructions | Skills |
|-------------|--------------|--------|
| Claude      | `claude/.claude/CLAUDE.md` imports `@~/.agents/AGENTS.md` | per-skill links into `~/.claude/skills` (`agent-links` step; on Windows, `install/windows/link-agent-skills.ps1`) |
| OpenCode    | `instructions` in `opencode.json` loads `~/.agents/AGENTS.md`; its own `AGENTS.md` holds OpenCode-only rules | scans `~/.agents/skills` itself |
| Codex       | `~/.codex/AGENTS.md` links to the shared file (`agent-links` step) | reads `~/.agents/skills` natively |
| Antigravity | `~/.gemini/config/AGENTS.md` links to the shared file (`agent-links` step) | reads `~/.agents/skills` natively (hooks live in `antigravity/.gemini/config/hooks.json`) |

### Local-only config (work, clients)

This repo is public, so anything about an employer or client stays out of it,
in a plain folder beside it. Make it a private git repo if it needs backup or
syncing; nothing here depends on that. `AGENTS_LOCAL_DIR` moves it.

```text
~/.agents-local/contexts.txt                    <pattern> <context> [<key>=<value> ...]
~/.agents-local/overlays/<skill>/<context>.md   extra rules for a shared skill
```

A skill's state script names the context from the first `contexts.txt` line
whose pattern occurs in the origin URL (`dev.example.com work base=origin/dev`), and
prints an `overlay:` line when that context has a file for the skill. With no
folder or no match the context is `default` and the skill runs as written.
`pr-draft` and `commit` do this through `agents/.agents/lib/local-context.sh`,
which any skill script can source.

Where a fact goes:

| The fact is true of | Put it in |
|---------------------|-----------|
| Every project | `AGENTS.md`, or the body of a shared skill |
| One language or stack | A reference file in the shared skill (`dotnet.md`), linked from its `SKILL.md`. Add it after a real failure, not before |
| One employer or client | `~/.agents-local/overlays/<skill>/<context>.md` |
| One repo | That repo's own `AGENTS.md` or `.claude/skills/`, where the team allows it |

Edit the shared files once; `./install/check-agent-config.sh` verifies the
wiring. Hooks stay per harness (`claude/.claude/hooks/`); sharing them is
deferred, see `docs/agent-config-plan.md`.

## Install order

```text
1.  apt           — System packages, apt repos, Docker.
2.  stow          — Symlink configs into $HOME.
3.  agent-links   — Link shared agent skills/instructions into Claude, Codex, and Antigravity.
4.  fish          — Install Fish shell from PPA.
5.  fonts         — Install user fonts.
6.  ohmyposh      — Install Oh My Posh (curl script).
7.  rustup        — Install Rustup (official installer).
8.  nix           — Install Nix and run Home Manager (requires shell restart).
9.  flatpak       — Install sandboxed GUI apps.
10. mise-runtimes — Install language runtimes.
11. opencode      — Install the OpenCode binary.
12. code-health   — Install pinned code-health binary from private release.
13. zsa-wally     — Set up ZSA keyboard flashing (udev rules, plugdev group).
```

This order matters because each later step depends on tools or config provided
by earlier steps.

## How to run

### Full install

```bash
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

### Individual steps

```bash
./install.sh apt
./install.sh stow
./install.sh fonts
./install.sh ohmyposh
./install.sh rustup
./install.sh nix
./install.sh flatpak
./install.sh mise-runtimes
./install.sh opencode
```

## Day-to-day changes

| Task | Command |
|------|---------|
| Add an apt package | Add to `packages/apt-packages.txt`, run `./install.sh apt` |
| Add a Flatpak app | Add to `packages/flatpak-packages.txt`, run `./install.sh flatpak` |
| Add a CLI tool via Nix | Edit `nix/.config/nix/home.nix`, run `home-manager switch --flake ~/.config/nix` |
| Change a language version | Edit `mise/.config/mise/config.toml`, run `mise install` |
| Add a new dotfile config | Add a new package and run `./install.sh stow` |
| Update Nix packages | `cd ~/.config/nix && nix flake update && home-manager switch --flake .` |

## Notes

- The SSH key creation and clone process is documented in `docs/install.md` and
  intentionally sits outside the main install chain.
- Windows setup lives separately under `install/windows/` and `powershell/` rather than mixing with Linux install scripts.
