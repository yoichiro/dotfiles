# Monthly Prompt Icon Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the fixed `📁` in the PowerShell 7 prompt and the two CLI status lines with an emoji chosen by the current month.

**Architecture:** Each of the three scripts holds its own 12-element icon array and indexes it with `(Get-Date).Month - 1` on every render. No shared helper (the status line scripts are deployed as symlinks, so a sibling file cannot be located reliably). A plain PowerShell test script fakes `Get-Date` in a child `pwsh` and checks all 12 months for all three scripts.

**Tech Stack:** PowerShell 7 (`pwsh`), no test framework (only Pester 3.4.0 is installed, which is too old to rely on).

**Spec:** `docs/superpowers/specs/2026-12-01-monthly-prompt-icon-design.md`

## Global Constraints

- Icon table, January to December, exactly: `🎍 ⛄ 🎎 🌸 🎏 ☔ 🎋 🌻 🎑 🎃 🍁 🎄`
- Every icon is a single code point with default emoji presentation; never add a variation selector (U+FE0F).
- Only the leading icon changes. Colors, spacing, branch segment and arrow stay byte-for-byte the same.
- Code comments in English. Commit messages in English, one line.
- Work on branch `monthly-prompt-icon`; never commit to `main`. Do not touch the pre-existing uncommitted change in `claude/windows/settings.json`.

## Review Focus

- Month rollover in a long-lived session: the icon must be looked up on every render, not cached at load. Pinned by the test calling `prompt` after dot-sourcing with different faked months in separate processes, and by code review (no script-scope caching).
- Off-by-one at the array edges (January, December): pinned by the 12-month loop.
- Encoding: the edited files must stay UTF-8 without BOM so the supplementary-plane emoji survive. Pinned by the test reading real output from each script.
- Rendered width of `⛄` and `☔` (BMP characters) in Windows Terminal with Bizin Gothic: not testable in a script; the user checks visually once.
- Status line with missing or empty stdin JSON (Antigravity script already tolerates it): the icon must still be printed. Pinned by an empty-stdin case for `gemini/statusline-command.ps1`.

---

### Task 1: Monthly icon in the prompt and both status lines

**Files:**
- Create: `powershell/tests/monthly-icon.test.ps1`
- Modify: `powershell/prompt.ps1:34`
- Modify: `claude/windows/statusline-command.ps1:39`
- Modify: `gemini/statusline-command.ps1:55`
- Modify: `README.md:66,174`, `claude/windows/README.md:13,100`

**Interfaces:**
- Consumes: nothing.
- Produces: in each script, a local `$monthIcons` array (12 strings, January first) and the output string starting with `$($monthIcons[(Get-Date).Month - 1])` in place of `📁`.

- [ ] **Step 1: Write the failing test**

`powershell/tests/monthly-icon.test.ps1`, run as `pwsh -NoProfile -File`. It sets `[Console]::OutputEncoding` to UTF-8, then for each month 1..12 runs a child `pwsh -NoProfile -Command` that first defines `function Get-Date { [datetime]'2026-<MM>-15' }` and then:

- prompt: dot-sources `powershell/prompt.ps1` and calls `prompt`
- Claude status line: `& claude/windows/statusline-command.ps1` with `{"cwd":"C:\\Users"}` piped to the child's stdin
- Antigravity status line: `& gemini/statusline-command.ps1` with the same JSON, plus one extra case for month 12 with an empty string piped in

Assertions, with the expected table `🎍 ⛄ 🎎 🌸 🎏 ☔ 🎋 🌻 🎑 🎃 🍁 🎄`:

```powershell
# for every script and month
$out.StartsWith("$expected ", [StringComparison]::Ordinal)   # icon, then one space (captured output has no ANSI colors)
-not $out.Contains('📁')
```

Print one `FAIL: <script> month <n>: <output>` line per failure and `exit 1` if any; print `PASS: 37 checks` and `exit 0` otherwise. Resolve script paths from `$PSScriptRoot`.

- [ ] **Step 2: Run the test to verify it fails**

Run: `pwsh -NoProfile -File powershell/tests/monthly-icon.test.ps1`
Expected: exit 1, `FAIL` lines for every month (output still starts with `📁`).

- [ ] **Step 3: Implement the lookup in the three scripts**

In each script, define `$monthIcons = '🎍', '⛄', '🎎', '🌸', '🎏', '☔', '🎋', '🌻', '🎑', '🎃', '🍁', '🎄'` next to the output line (inside `prompt` for `prompt.ps1`) with a one-line English comment, and replace the literal `📁` in the output string with `$($monthIcons[(Get-Date).Month - 1])`. Update the header comment of `prompt.ps1` only if it mentions the folder icon.

- [ ] **Step 4: Run the test to verify it passes**

Run: `pwsh -NoProfile -File powershell/tests/monthly-icon.test.ps1`
Expected: `PASS: 37 checks`, exit 0.

- [ ] **Step 5: Update the docs**

Replace `📁 <cwd>` descriptions in `README.md` and `claude/windows/README.md` with a monthly-icon description and list the 12 icons once in `README.md` near line 174.

- [ ] **Step 6: Verify the live prompt**

Run: `pwsh -NoProfile -Command ". '$HOME\.dotfiles\powershell\prompt.ps1'; prompt"`
Expected: output starts with `🎄` (today is in December).

- [ ] **Step 7: Commit and push**

```bash
git add docs/superpowers powershell claude/windows/statusline-command.ps1 claude/windows/README.md gemini/statusline-command.ps1 README.md
git commit -m "Show a monthly seasonal emoji instead of the folder icon in the prompt and status lines"
git fetch && git push -u origin monthly-prompt-icon
```
