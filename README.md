# Dotfiles

Personal dotfiles and machine setup for Ubuntu-based Linux systems (mainly Pop!_OS) and Windows (Scoop + PowerShell).

This repository is used to rebuild a development environment after a clean install and to keep terminal, editor, shell, and tool configuration under version control—across both Linux and Windows.

## Start here

Read these documents in order (for Linux). For Windows, see [`docs/install-windows.md`](docs/install-windows.md):

1. [`docs/install.md`](docs/install.md) — Linux: prerequisites, first-boot steps, GitHub SSH, repo cloning.
2. [`docs/install-windows.md`](docs/install-windows.md) — Windows: prerequisites and full setup for Scoop, PowerShell, fonts, and CLI tools.
3. [`docs/secrets.md`](docs/secrets.md) — secrets, API keys, git identity, and backup checklist.
4. [`docs/strategy.md`](docs/strategy.md) — package-manager philosophy, install order, and decision framework.
5. [`docs/terminal.md`](docs/terminal.md) — terminal, prompt, and shell-specific setup notes.

## Fresh install flow

After installing Pop!_OS:

1. Follow [`docs/install.md`](docs/install.md) to get online, access email and the password manager, create an SSH key, add it to GitHub, and clone this repo.
2. Change into the repo directory.
3. Run the main installer.

```bash
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

## Install steps

The installer runs the setup in stages so the machine can be rebuilt in a predictable order.

```text
apt → stow → agent-links → fish → fonts → ohmyposh → rustup → nix → flatpak → mise-runtimes → opencode → code-health → zsa-wally
```

For the reasoning behind that order, see [`docs/strategy.md`](docs/strategy.md).

After lazy.nvim installs the Neovim plugins for the first time, run
`:TSInstallConfigured` for Tree-sitter parsers and `:DapInstallAdapters` for
debug adapters. These downloads are explicit and do not run during ordinary
Neovim startup.

### Run individual steps

```bash
./install.sh apt
./install.sh stow
./install.sh agent-links
./install.sh fish
./install.sh fonts
./install.sh ohmyposh
./install.sh rustup
./install.sh nix
./install.sh flatpak
./install.sh mise-runtimes
./install.sh opencode
./install.sh code-health
./install.sh zsa-wally
```

## Common tasks

| Task | Action |
|------|--------|
| Add an apt package | Edit `packages/apt-packages.txt`, then run `./install.sh apt` |
| Add a Flatpak app | Edit `packages/flatpak-packages.txt`, then run `./install.sh flatpak` |
| Add a CLI tool via Nix | Edit `nix/.config/nix/home.nix`, then run `home-manager switch --flake ~/.config/nix` |
| Change runtime versions | Edit `mise/.config/mise/config.toml`, then run `mise install` |
| Add a new dotfile config | Add a new stow package and run `./install.sh stow` |
| Add a shared agent skill | Add `agents/.agents/skills/<name>/SKILL.md`, then run `./install.sh agent-links` and `./install/check-agent-config.sh` (on Windows: `install\windows\link-agent-skills.ps1`, no admin needed), then `/reload-skills` in Claude Code |
| Install OpenCode only | Run `./install.sh opencode` |
| Validate Neovim config | Run `nvim --headless -u NONE -l nvim/.config/nvim/tests/smoke.lua` |

## Repository layout

```text
.
├── docs/                      # Install guide, secrets, strategy, terminal notes
├── install/                   # Ordered install scripts (Linux + install/windows/)
├── lib/                       # Shared shell helpers
├── install.sh                 # Main installer entry point
├── packages/                  # apt, Flatpak, Scoop, and npm package lists
├── git/.config/git/           # Git config and global ignore
├── nix/.config/nix/           # Nix + Home Manager config
├── mise/.config/mise/         # Runtime versions
├── nvim/.config/nvim/         # Neovim config
├── ohmyposh/.config/ohmyposh/ # Prompt config
├── agents/.agents/            # Shared agent instructions and skills (stow-managed); README.md explains copying them
├── antigravity/.gemini/config/# Antigravity lifecycle hooks (stow-managed)
├── claude/.claude/            # Claude Code settings and hooks (stow-managed)
├── opencode/.config/opencode/ # OpenCode config (stow-managed)
└── wezterm/                   # WezTerm config
```

## Notes

- Secrets and credentials are not stored in this repo. See [`docs/secrets.md`](docs/secrets.md).
- The SSH key creation and clone flow is intentionally documented in `docs/install.md` instead of being part of `install.sh`.
- OpenCode config should live in `opencode/.config/opencode/` and be linked into `~/.config/opencode` via the stow step.
- OpenCode provider authentication should still be configured manually after install.
- This setup is mainly for Pop!_OS, but most of it should work on other Ubuntu-based systems.
