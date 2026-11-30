# Monthly prompt icon — design

## Intent

The icon to the left of the path in the PowerShell 7 prompt is always `📁`,
which is dull. Replace it with an emoji that represents the current month, so
the terminal carries a little seasonal flavor.

## Goals / non-goals

- Goal: the leading icon changes automatically with the calendar month.
- Goal: the Claude Code and Antigravity CLI status lines keep mirroring the
  prompt, so they show the same icon.
- Non-goal: per-day or per-holiday icons, user-configurable tables, or any
  other change to the prompt (colors, exit code display, layout).
- Anti-goal: an icon that breaks cursor alignment in Windows Terminal.

## Icon table

| Month | Icon | Month | Icon | Month | Icon | Month | Icon |
|---|---|---|---|---|---|---|---|
| 1 | 🎍 | 4 | 🌸 | 7 | 🎋 | 10 | 🎃 |
| 2 | ⛄ | 5 | 🎏 | 8 | 🌻 | 11 | 🍁 |
| 3 | 🎎 | 6 | ☔ | 9 | 🎑 | 12 | 🎄 |

Constraint: every icon is a single code point with default emoji presentation
(East Asian Wide). Emoji that need a variation selector (`☀️`, `❄️`) are
excluded because Windows Terminal can miscount their width.

## Approaches

1. **Inline 12-element array in each script, indexed by the current month**
   (chosen). Three small, identical tables in `powershell/prompt.ps1`,
   `claude/windows/statusline-command.ps1` and `gemini/statusline-command.ps1`.
   Trade-off: the table is duplicated three times.
2. Shared helper file dot-sourced by all three. Rejected: the status line
   scripts are deployed as symlinks into `~/.claude/` and `~/.gemini/`, so
   `$PSScriptRoot` points at the link directory and the helper would not be
   found without hard-coding the dotfiles path. Too much machinery for twelve
   characters.
3. Compute the icon once at profile load. Rejected: a long-lived session would
   not roll over at month end, and it does not help the status line scripts.

## Design

- Each script holds the table as a 12-element string array and picks
  `$icons[(Get-Date).Month - 1]` every time it renders, so the icon rolls over
  at midnight on the 1st even in an open session. Cost is negligible.
- The icon replaces the literal `📁` in the final output string; nothing else
  in the output changes.
- Docs that describe the output as `📁 <cwd>` (`README.md`,
  `claude/windows/README.md`) are updated to describe the monthly icon.

## Left to the builder

- Variable naming and the exact wording of the doc updates.
- Verification: render each script with the month faked to 1..12 and confirm
  the expected icon leads the output.
