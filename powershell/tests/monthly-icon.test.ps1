# Verifies that the prompt and both status line scripts lead with the icon of
# the current month. Each case runs in a child pwsh whose Get-Date is faked.
#
# Usage: pwsh -NoProfile -File .\powershell\tests\monthly-icon.test.ps1

$ErrorActionPreference = 'Stop'

# Emoji from the child processes must survive the pipe in both directions.
$utf8 = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding  = $utf8
[Console]::OutputEncoding = $utf8
$OutputEncoding           = $utf8

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$promptScript = Join-Path $repoRoot 'powershell\prompt.ps1'
$claudeScript = Join-Path $repoRoot 'claude\windows\statusline-command.ps1'
$geminiScript = Join-Path $repoRoot 'gemini\statusline-command.ps1'

# January first.
$expectedIcons = '🎍', '⛄', '🎎', '🌸', '🎏', '☔', '🎋', '🌻', '🎑', '🎃', '🍁', '🎄'

$stdinJson = '{"cwd":"C:\\Users"}'

function Invoke-WithFakedMonth {
    param([int]$Month, [string]$Body, [string]$StdinText)

    $fakeDate = "function Get-Date {{ [datetime]'2026-{0:d2}-15' }}" -f $Month
    $out = $StdinText | pwsh -NoProfile -Command "$fakeDate; $Body"
    ($out -join "`n")
}

$cases = @(
    @{ Name = 'prompt';                  Body = ". '$promptScript'; prompt"; Stdin = '' }
    @{ Name = 'claude statusline';       Body = "& '$claudeScript'";         Stdin = $stdinJson }
    @{ Name = 'antigravity statusline';  Body = "& '$geminiScript'";         Stdin = $stdinJson }
)

$checks = 0
$failures = @()

function Test-Output {
    param([string]$Name, [int]$Month, [string]$Output)

    $script:checks++
    # Icon, then exactly one space. Ordinal so that an invisible variation
    # selector after the icon cannot slip through. Colors are not asserted:
    # pwsh strips ANSI sequences from output that is captured by a parent.
    $expectedStart = "$($expectedIcons[$Month - 1]) "
    $ok = $Output.StartsWith($expectedStart, [StringComparison]::Ordinal) -and
          -not $Output.Contains('📁')
    if (-not $ok) {
        $script:failures += "FAIL: $Name month ${Month}: $Output"
    }
}

foreach ($month in 1..12) {
    foreach ($case in $cases) {
        $output = Invoke-WithFakedMonth -Month $month -Body $case.Body -StdinText $case.Stdin
        Test-Output -Name $case.Name -Month $month -Output $output
    }
}

# The Antigravity script tolerates missing JSON; the icon must still lead.
$output = Invoke-WithFakedMonth -Month 12 -Body "& '$geminiScript'" -StdinText ''
Test-Output -Name 'antigravity statusline (empty stdin)' -Month 12 -Output $output

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Host $_ }
    Write-Host "FAILED: $($failures.Count) of $checks checks"
    exit 1
}

Write-Host "PASS: $checks checks"
exit 0
