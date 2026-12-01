#Requires -Version 7.0
# Register user-scoped MCP servers for Gemini CLI on Windows by merging
# entries into $HOME\.gemini\settings.json's `mcpServers` object.
#
# Unlike gemini/mcp-setup.sh, this script manages only `activity-reporting`.
# Other entries already present in `mcpServers` (and every other setting) are
# preserved.
#
# Tokens come from $HOME\.envs.local.ps1 (a PowerShell file that sets $env:*).
# The script dot-sources it so it works even when invoked from a non-shell
# context. Idempotent: re-running converges to the declared state.
#
# Note: the file is round-tripped through ConvertFrom-Json / ConvertTo-Json,
# so whitespace is normalized. Key order is preserved on PowerShell 7.3+.
#
# Usage:
#   pwsh -NoProfile -File $HOME\.dotfiles\gemini\mcp-setup.ps1
#
# After running, verify with:
#   gemini mcp list

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# Load machine-specific tokens.
$localEnv = Join-Path $HOME '.envs.local.ps1'
if (Test-Path $localEnv) {
    . $localEnv
}

function Require-Env {
    param([string]$Name)
    if (-not (Get-Item "env:$Name" -ErrorAction SilentlyContinue) -or -not (Get-Item "env:$Name").Value) {
        throw "$Name is not set. Define it in $localEnv (e.g. `$env:${Name} = '...')."
    }
}
Require-Env 'MCP_ADVOCU_TOKEN'

$settingsPath = Join-Path $HOME '.gemini\settings.json'
if (-not (Test-Path -LiteralPath $settingsPath)) {
    throw "$settingsPath not found."
}

$settings = Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json -AsHashtable -Depth 100
if ($null -eq $settings) {
    $settings = [ordered]@{}
}
if (-not $settings.Contains('mcpServers') -or $null -eq $settings['mcpServers']) {
    $settings['mcpServers'] = [ordered]@{}
}

# Launched through npx so the package does not need a prior global install.
$settings['mcpServers']['activity-reporting'] = [ordered]@{
    command = 'npx'
    args    = @('-y', 'advocu-mcp-server')
    env     = [ordered]@{ ADVOCU_ACCESS_TOKEN = $env:MCP_ADVOCU_TOKEN }
}

# Write to a temp file first, then replace, so a failure cannot leave a
# half-written settings.json. UTF-8 without BOM, matching what the CLI writes.
$json = $settings | ConvertTo-Json -Depth 100
$tmpPath = "$settingsPath.tmp"
[System.IO.File]::WriteAllText($tmpPath, $json + "`n", [System.Text.UTF8Encoding]::new($false))
Move-Item -LiteralPath $tmpPath -Destination $settingsPath -Force

Write-Host "Updated mcpServers in $settingsPath"
Write-Host 'Done. Verify with: gemini mcp list'
