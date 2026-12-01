# dotfiles

Personal dotfiles managed in this repository and shared across machines via git.

**Prerequisites:** `zsh` and [zprezto](https://github.com/sorin-ionescu/prezto)
installed at `~/.zprezto`. The custom prompt theme(s) under `zprezto/prompts/`
also rely on zprezto's `helper` and `git` modules being loaded — this is set
up by the `zpreztorc` shipped here.

The Claude Code config under `claude/` assumes [Claude Code](https://claude.com/claude-code)
is installed and that its config root is `~/.claude/`. A native
Windows 11 port of just the Claude Code layer lives under `claude/windows/` —
see [Windows 11 support](#windows-11-support-powershell-7-claude-code-codex-cli-antigravity-cli).

The Gemini CLI / Antigravity CLI config under `gemini/` assumes [Gemini CLI](https://github.com/google-gemini/gemini-cli)
or [Antigravity CLI](https://antigravity.google) is installed and its config root is `~/.gemini/`. Note: `~/.gemini/` also
contains a `.git/` directory used by Gemini's own checkpointing feature —
do not confuse it with this dotfiles repo.

The Codex CLI config under `codex/` assumes Codex CLI is installed and its config root is `~/.codex/`.

After install, `~/.zpreztorc` becomes a symlink to `zprezto/zpreztorc.loader`
in this repo. The loader sources the upstream `~/.zprezto/runcoms/zpreztorc`
first, then layers our overrides from `zprezto/zpreztorc.local`. The upstream
file is never edited, so `git pull` in `~/.zprezto` keeps working.

## Layout

| File in repo | Linked to     | Purpose                          |
|--------------|---------------|----------------------------------|
| `zshrc`      | `~/.zshrc`    | zsh main config (sources `aliases`, `envs`, `paths`) |
| `aliases`    | `~/.aliases`  | Shared shell aliases              |
| `envs`       | `~/.envs`     | Cross-machine environment variables (sources `~/.envs.local` at the end) |
| `envs.local.example` | _(template)_ | Copy to `~/.envs.local` for machine-specific env vars and secrets |
| `paths`      | `~/.paths`    | Cross-machine `PATH` definitions (sources `~/.paths.local` at the end) |
| `paths.local.example` | _(template)_ | Copy to `~/.paths.local` for machine-specific `PATH` (WSL, macOS, etc.) |
| `bashrc`    | `~/.bashrc`   | bash main config                  |
| `profile`    | `~/.profile`  | Login shell profile               |
| `gitconfig`  | `~/.gitconfig`| Git user/editor settings          |
| `vimrc`      | `~/.vimrc`    | Vim settings                      |
| `zprezto/zpreztorc.loader` | `~/.zpreztorc` | Two-line loader: sources upstream `zpreztorc`, then `zpreztorc.local` |
| `zprezto/zpreztorc.local` | _(sourced from loader)_ | Diff vs upstream: extra modules (`git`/`autosuggestions`/`syntax-highlighting`), `yoichiro` prompt theme, syntax-highlighting tweaks |
| `zprezto/prompts/prompt_*_setup` | `~/.zsh/prompts/prompt_*_setup` | Custom **zprezto** prompt themes (require zprezto's `helper` and `git` modules at runtime) |
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Claude Code global instructions (persona, principles) |
| `claude/settings.json` | `~/.claude/settings.json` | Claude Code settings: statusLine, enabled plugins, spinner verbs |
| `claude/statusline-command.sh` | `~/.claude/statusline-command.sh` | Claude Code status line script (seasonal/hourly emoji, git-aware path) |
| `claude/commands/back-to-main.md` | `~/.claude/commands/back-to-main.md` | Custom slash command: switch to main, pull, delete previous branch |
| `claude/skills/<name>/` | `~/.claude/skills/<name>/`, `~/.agents/skills/<name>/`, `~/.gemini/config/skills/<name>/` | Shared skills for Claude Code, Codex CLI, and Antigravity CLI (whole-directory symlinks): `adr-from-history`, `design-doc-writer`, `drawio`, `noriba-messaging`, `noriba-subagent-driven-development`, `noriba-terminal`, `noriba-guided-tour`, `noriba-list`, `noriba-viewer`. Managed by Unix `install.sh` and, on Windows, `claude/windows/install.ps1` (`~/.claude/`), `codex/install.ps1` (`~/.agents/`), and `gemini/install.ps1` (`~/.gemini/`). |
| `claude/mcp-setup.sh` | _(executed manually)_ | Bootstrap script: registers all user-scoped MCP servers via `claude mcp add-json`. Tokens read from `~/.envs.local`. Idempotent. |
| `claude/windows/settings.json` | `~/.claude/settings.json` (Windows) | Same shape as `claude/settings.json` **minus `statusLine`** (uses Claude Code's default on Windows — see `claude/windows/README.md` for why) |
| `claude/windows/mcp-setup.ps1` | _(executed manually)_ | PowerShell MCP bootstrap. Tokens read from `~/.envs.local.ps1`. Idempotent. |
| `claude/windows/install.ps1` | _(executed manually)_ | Windows installer: creates the `~/.claude/…` symlinks for the Claude Code layer only |
| `gemini/GEMINI.md` | `~/.gemini/GEMINI.md` | Gemini CLI / Antigravity global instructions (persona, principles) |
| `gemini/install.ps1` | _(executed manually)_ | Windows installer: creates `~/.gemini/` symlinks (`GEMINI.md` and shared skills) for Antigravity / Gemini CLI |
| `gemini/uninstall.ps1` | _(executed manually)_ | Windows uninstaller: removes `~/.gemini/` symlinks and restores backups |
| `gemini/mcp-setup.sh` | _(executed manually)_ | Bootstrap script: registers all user-scoped MCP servers for Gemini CLI via `gemini mcp add`. Tokens read from `~/.envs.local`. Idempotent. |
| `gemini/mcp-setup.ps1` | _(executed manually)_ | PowerShell MCP bootstrap for Gemini CLI on Windows. Registers only `activity-reporting` into `~/.gemini/settings.json`. Token read from `~/.envs.local.ps1`. Idempotent. |
| `gemini/plugin-setup.sh` | _(executed manually)_ | Bootstrap script: installs/updates Antigravity CLI plugins (e.g. `superpowers`). Idempotent. |
| `gemini/plugin-setup.ps1` | _(executed manually)_ | PowerShell version of `plugin-setup.sh` for Windows. Idempotent. |
| `gemini/statusline-command.sh` | `~/.gemini/antigravity-cli/statusline-command.sh` | Antigravity CLI status line script for Unix / WSL (seasonal theme) |
| `gemini/statusline-command.ps1` | `~/.gemini/antigravity-cli/statusline-command.ps1` | Antigravity CLI status line script for Windows (PowerShell prompt style) |
| `gemini/statusline-setup.sh` | _(executed manually)_ | Bootstrap script: symlinks `statusline-command.sh` and updates `statusLine` in `~/.gemini/antigravity-cli/settings.json`. Idempotent. |
| `gemini/statusline-setup.ps1` | _(executed manually)_ | PowerShell version of `statusline-setup.sh` for Windows. Idempotent. |
| `codex/AGENTS.md` | `~/.codex/AGENTS.md` | Codex CLI global instructions (persona, principles) |
| `codex/install.ps1` | _(executed manually)_ | Windows installer: creates `~/.codex/AGENTS.md` and `~/.agents/skills/` symlinks for Codex CLI |
| `codex/uninstall.ps1` | _(executed manually)_ | Windows uninstaller: removes `~/.codex/` and `~/.agents/skills/` symlinks and restores backups |
| `powershell/prompt.ps1` | _(sourced from $PROFILE)_ | PowerShell 7 prompt mirroring Claude Code and Antigravity CLI status line |
| `powershell/prompt-setup.ps1` | _(executed by install.ps1)_ | Injects or removes prompt block in `$PROFILE`. Idempotent. |
| `install.ps1` | _(executed manually)_ | Windows installer: configures PowerShell 7 prompt, Claude Code, Antigravity CLI, and Codex CLI |
| `uninstall.ps1` | _(executed manually)_ | Windows uninstaller: removes prompt configuration from `$PROFILE` and rolls back Antigravity / Codex CLI symlinks |

## Setup on a new machine

```sh
git clone <repo-url> ~/.dotfiles
cd ~/.dotfiles
./install.sh --dry-run   # see what would happen
./install.sh             # actually do it
```

`install.sh` creates symlinks from `$HOME` to the files in this repo. Any
existing files are moved into a fresh backup directory under
`~/.dotfiles-backups/<yyyymmdd-HHMMSS>/`, preserving their `$HOME`-relative
path. The backup directory is created lazily on the first backup of a run,
so a no-op install leaves no trace.

## Shared agent skills

The Unix installer shares the following skills across Claude Code, Codex CLI,
and Antigravity CLI. The source stays in `claude/skills/`; each CLI receives a
directory symlink, so edits and supporting references stay in sync.

| Skill | Purpose |
|-------|---------|
| `adr-from-history` | Reconstruct and maintain architecture decisions from archived Claude Code conversations |
| `design-doc-writer` | Write Japanese design documents grounded in the project source code |
| `drawio` | Create editable draw.io diagrams and optionally export PNG, SVG, or PDF |
| `noriba-messaging` | Join, discover, message, and answer other noriba terminals of the same project via `noriba-cli msg` |
| `noriba-subagent-driven-development` | Execute implementation plans using noriba terminal tabs and P2P messaging for visible, context-preserving, and LAN-distributed subagent development |
| `noriba-terminal` | Open, manage, and close terminal tabs in the noriba window via `noriba-cli terminal` |
| `noriba-guided-tour` | Present material in the noriba viewer one small stop at a time, explaining each stop and waiting for the user after each |
| `noriba-list` | Put a clickable list of files and links in the lower part of the noriba sidebar for the current terminal via `noriba-cli list` |
| `noriba-viewer` | Open or close a Markdown file in the noriba terminal's file viewer via `noriba-cli` |

Run `./install.sh --dry-run` to preview the links, then `./install.sh` to apply
them. Existing conflicting entries are backed up as usual. Only these seven
skill names are managed; other installed skills are left alone.

- **Claude Code:** `~/.claude/skills/<name>/`
- **Codex CLI:** `~/.agents/skills/<name>/`, as documented in
  [Build skills](https://learn.chatgpt.com/docs/build-skills). Use `/skills` or
  mention `$design-doc-writer`, `$adr-from-history`, or `$drawio` in a prompt.
- **Antigravity CLI:** `~/.gemini/config/skills/<name>/`, matching the installed
  CLI's customization guide and the [Skills documentation](https://antigravity.google/docs/skills/).
  Its [CLI plugins page](https://antigravity.google/docs/cli/plugins) currently
  lists a different path; this installer uses the shared configuration
  path above. Use `/skills` to inspect discovered skills.

Start a new CLI session after installing if the skills do not appear. Skill
instructions may name Claude Code tools; use the current host's equivalent
file, search, shell, or delegation tools. `adr-from-history` still requires
the archived Claude Code logs in the configured Obsidian vault; sharing the
skill does not add Codex or Antigravity conversation archives. Diagram export
still requires the draw.io desktop CLI. `noriba-viewer`, `noriba-messaging`,
`noriba-terminal`, `noriba-subagent-driven-development`, `noriba-guided-tour`, and `noriba-list` work
only when the CLI runs inside a noriba terminal, where `noriba-cli` is on `PATH`;
messaging also needs a passcode set on the noriba project.

Native Windows installers exist separately for Claude Code (`claude/windows/install.ps1`),
Codex CLI (`codex/install.ps1`), and Antigravity CLI (`gemini/install.ps1`); the shared
`install.sh` described here is for Unix, macOS, and WSL.

## Uninstall

```sh
cd ~/.dotfiles
./uninstall.sh --dry-run                  # see what would happen
./uninstall.sh                            # remove links, restore from latest backup
./uninstall.sh --list                     # list available backup directories
./uninstall.sh --from 20260426-131830     # restore from a specific backup
./uninstall.sh --from /full/path/backup   # ...or pass a full path
```

`uninstall.sh` removes symlinks that point into this repo and then restores
files from a backup directory under `~/.dotfiles-backups/`. By default it
uses the latest backup (lexicographically greatest, which works because the
directory names are timestamped). Pass `--from` to pick a specific one.

It only touches symlinks pointing into `~/.dotfiles`, so unrelated files in
`$HOME` are left alone. `~/.envs.local` and `~/.paths.local` are never
touched.

## Machine-specific overrides

Anything that depends on the OS or the individual machine (WSL paths,
macOS Homebrew, project-specific defaults, secrets, ...) goes in one of
these `*.local` files, each sourced at the end of its sibling:

| Local file        | For                                           |
|-------------------|-----------------------------------------------|
| `~/.paths.local`  | machine-specific `PATH` entries               |
| `~/.envs.local`   | environment variables, including secrets (Slack tokens, GitHub PAT, ...) — `chmod 600` when it contains secrets |

Bootstrap each from its template:

```sh
cp ~/.dotfiles/paths.local.example ~/.paths.local
cp ~/.dotfiles/envs.local.example ~/.envs.local
chmod 600 ~/.envs.local   # if it will contain secrets
$EDITOR ~/.paths.local ~/.envs.local
```

## Windows 11 support (PowerShell 7, Claude Code, Codex CLI, Antigravity CLI)

On Windows 11, the unified installer `install.ps1` configures:
- **PowerShell 7 Prompt**: Sourced from `powershell/prompt.ps1` via `$PROFILE`, displaying cwd (`~` shortened) and Git branch in a single line matching Claude Code / Antigravity CLI status lines. The leading icon follows the month (January to December: 🎍 ⛄ 🎎 🌸 🎏 ☔ 🎋 🌻 🎑 🎃 🍁 🎄) in the prompt and in both Windows status lines; `powershell/tests/monthly-icon.test.ps1` checks all three.
- **Claude Code**: Symlinks `~/.claude/` files and skills under `claude/windows/` and `claude/`.
- **Antigravity CLI**: Symlinks `~/.gemini/` files/skills via `gemini/install.ps1` and configures `statusLine` in `~/.gemini/antigravity-cli/settings.json`.
- **Codex CLI**: Symlinks `~/.codex/AGENTS.md` and `~/.agents/skills/` via `codex/install.ps1`.

```powershell
# One-time unified setup on a Windows 11 machine (Developer Mode ON, PowerShell 7 installed):
git clone <repo-url> $HOME\.dotfiles
pwsh -File $HOME\.dotfiles\install.ps1 -DryRun   # preview
pwsh -File $HOME\.dotfiles\install.ps1           # apply
pwsh -File $HOME\.dotfiles\claude\windows\mcp-setup.ps1         # optional: Claude Code MCP
pwsh -File $HOME\.dotfiles\gemini\mcp-setup.ps1                 # optional: Gemini CLI MCP (activity-reporting only)
pwsh -File $HOME\.dotfiles\gemini\plugin-setup.ps1              # optional: Antigravity CLI plugins
```

To roll back:

```powershell
pwsh -File $HOME\.dotfiles\uninstall.ps1 -DryRun         # preview rollback
pwsh -File $HOME\.dotfiles\uninstall.ps1                 # apply rollback
```

Full prerequisites, `.envs.local.ps1` template, and per-component details live in
[`claude/windows/README.md`](claude/windows/README.md) and individual scripts under `gemini/`.
Individual component installers (`claude/windows/install.ps1`, `gemini/install.ps1`, `gemini/uninstall.ps1`, `codex/install.ps1`, `codex/uninstall.ps1`) can also be run standalone.

WSL2 users should keep using the Unix `install.sh` / `uninstall.sh` — the Windows
scripts are for running tools directly against `pwsh` on the Windows host.

## Claude Code MCP servers

Claude Code stores MCP server definitions in `~/.claude.json` (the file
itself is NOT tracked — it mixes runtime state and plain-text credentials),
so we manage them imperatively via a bootstrap script:

```sh
~/.dotfiles/claude/mcp-setup.sh   # registers all servers, idempotent
claude mcp list                   # verify
```

The script reads tokens from `~/.envs.local` (variables prefixed `MCP_*`).
Add a new server by editing the script and re-running it; remove one with
`claude mcp remove --scope user <name>` and deleting its `add` line.

## Gemini CLI MCP servers

Same idea for Gemini CLI: definitions live in `~/.gemini/settings.json`
(plain-text tokens), not tracked here, but registered declaratively:

```sh
~/.dotfiles/gemini/mcp-setup.sh   # registers all servers, idempotent
gemini mcp list                   # verify
```

Differences vs the Claude version:
- `gemini mcp` has no `add-json`, so each server is added with shell-style
  `--header`, `-e KEY=value`, and positional `<name> <commandOrUrl> [args...]`.
- Default `--scope` is `project`; we always pass `--scope user`.

## Antigravity CLI plugins

Antigravity plugins (like `superpowers`) are managed via `agy plugin install`.
Run the bootstrap script to install or update them:

```sh
~/.dotfiles/gemini/plugin-setup.sh   # Unix / WSL
```

Or on Windows (PowerShell):

```powershell
pwsh -File $HOME\.dotfiles\gemini\plugin-setup.ps1
```

## Antigravity CLI statusLine

Antigravity CLI supports custom status lines by executing an external command
configured in `~/.gemini/antigravity-cli/settings.json`. The dotfiles repo
provides scripts mirroring the Claude Code status line styles.

Run the bootstrap script to create the symlink and register the configuration:

```sh
~/.dotfiles/gemini/statusline-setup.sh   # Unix / WSL
```

Or on Windows (PowerShell):

```powershell
pwsh -File $HOME\.dotfiles\gemini\statusline-setup.ps1
```

## What is NOT tracked

See `.gitignore`. In short: `*.local`, `*.bak`, editor swap files, and
`.claude/settings.local.json`.

Claude Code itself maintains a separate file at `~/.claude.json` (top-level,
not inside `~/.claude/`). It holds runtime state, OAuth account info, and
**MCP server credentials in plain text** — never link or commit it.
