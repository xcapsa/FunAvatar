<#
.SYNOPSIS
FunAvatar Windows workstation setup. See setup/README.md.

.DESCRIPTION
Without switches it only reports what is present and what is missing; it
changes nothing. -Install installs missing entries of toolchain.json with
winget, npm and the listed publisher installers. -AcceptAgreements is the
user's own acceptance of package licenses (winget agreements, Unity Android
SDK/NDK). -ConnectAgents installs the FunAvatar skill for Codex, Gemini CLI
and Claude Code and registers the Unity MCP server with the agent CLIs found.
-Avatar NAME creates a per-avatar folder with a delivery contract, a 0-credit
ledger and, when Unity and vrc-get are present, the VRChat Unity project.

It never handles passwords or API keys, never signs in and never uploads.
#>
[CmdletBinding()]
param(
    [switch]$Install,
    [switch]$AcceptAgreements,
    [switch]$ConnectAgents,
    [string]$Avatar,
    [string]$Root = (Join-Path $HOME 'FunAvatar'),
    [switch]$Json
)

Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'toolchain.json') | ConvertFrom-Json
$changes = $Install -or $ConnectAgents -or [bool]$Avatar
$stateDir = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA 'funavatar' } else { Join-Path $HOME '.local/share/funavatar' }
$logFile = Join-Path $stateDir 'setup-log.txt'
$results = New-Object System.Collections.Generic.List[object]
$licenseHint = 'needs your license acceptance: read it, then rerun with -AcceptAgreements'

function Add-Result([string]$item, [string]$status, [string]$detail = '') {
    $results.Add([pscustomobject]@{ item = $item; status = $status; detail = $detail })
    if ($changes) {
        New-Item -ItemType Directory -Force -Path $stateDir | Out-Null
        Add-Content -Path $logFile -Encoding UTF8 -Value ('{0:u} {1} {2} {3}' -f (Get-Date), $item, $status, $detail)
    }
}

function Find-Installed($entry) {
    if ($entry.PSObject.Properties['command']) {
        $command = Get-Command $entry.command -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($command) { return $command.Source }
    }
    if ($entry.PSObject.Properties['paths']) {
        foreach ($pattern in $entry.paths) {
            $hit = Get-ChildItem -Path ([Environment]::ExpandEnvironmentVariables($pattern)) -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($hit) { return $hit.FullName }
        }
    }
    return $null
}

function Update-SessionPath {
    if ($env:OS -eq 'Windows_NT') {
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    }
}

# Runs a native command; the result is 'done' only for exit code 0.
function Invoke-Native([string]$item, [scriptblock]$action, [string]$failHint = '') {
    $global:LASTEXITCODE = 0
    try {
        & $action | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "exit code $LASTEXITCODE" }
        Add-Result $item 'done'
        return $true
    } catch {
        Add-Result $item 'failed' (($_.Exception.Message + ' ' + $failHint).Trim())
        return $false
    }
}

# True when a native command exits 0; output and stderr are discarded.
function Test-NativeQuiet([scriptblock]$action) {
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = 0
    try { & $action *> $null } catch { return $false }
    return ($LASTEXITCODE -eq 0)
}

# Standard output of a native command as one string; errors are ignored.
function Get-NativeText([scriptblock]$action) {
    $ErrorActionPreference = 'Continue'
    try { return ((& $action 2>$null) | Out-String) } catch { return '' }
}

function Get-Python {
    $launcher = Get-Command py -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($launcher) { return @($launcher.Source, '-3') }
    # Skip the Microsoft Store alias, which opens the Store instead of running Python.
    $python = Get-Command python -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch 'WindowsApps' } | Select-Object -First 1
    if ($python) { return @($python.Source) }
    return $null
}

function Read-JsonFile([string]$path) {
    if (Test-Path $path) { return (Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json) }
    return [pscustomobject]@{}
}

function Write-JsonFile([string]$path, $value) {
    if (Test-Path $path) { Copy-Item $path "$path.funavatar-backup" -Force }
    [IO.File]::WriteAllText($path, ($value | ConvertTo-Json -Depth 20), (New-Object Text.UTF8Encoding $false))
}

function Set-JsonMember($object, [string]$name, $value) {
    if ($object.PSObject.Properties[$name]) { $object.$name = $value }
    else { $object | Add-Member -NotePropertyName $name -NotePropertyValue $value }
}

# 1. Tools from winget, npm and publisher installers
$winget = Get-Command winget -ErrorAction SilentlyContinue
foreach ($entry in $manifest.winget) {
    $found = Find-Installed $entry
    if ($found) { Add-Result $entry.id 'present' $found; continue }
    if (-not $Install) { Add-Result $entry.id 'missing' $entry.for; continue }
    if (-not $winget) { Add-Result $entry.id 'blocked' 'winget is not available on this computer'; continue }
    $wingetArgs = @('install', '--id', $entry.id, '--exact', '--source', 'winget', '--silent', '--disable-interactivity')
    if ($AcceptAgreements) { $wingetArgs += @('--accept-package-agreements', '--accept-source-agreements') }
    $hint = if ($AcceptAgreements) { '' } else { "If winget mentions agreements: $licenseHint" }
    $ok = Invoke-Native $entry.id { & winget @wingetArgs } $hint
    # 0x8A15002B: winget found it installed with no newer version.
    if (-not $ok -and $LASTEXITCODE -eq -1978335189) { $results.RemoveAt($results.Count - 1); Add-Result $entry.id 'present' 'already installed (winget)' }
}
Update-SessionPath

foreach ($entry in $manifest.npm) {
    $found = Find-Installed $entry
    if ($found) { Add-Result $entry.package 'present' $found; continue }
    if (-not $Install) { Add-Result $entry.package 'missing' $entry.for; continue }
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { Add-Result $entry.package 'blocked' 'install OpenJS.NodeJS.LTS first'; continue }
    Invoke-Native $entry.package { & npm install --global $entry.package } | Out-Null
}

foreach ($entry in $manifest.vendor_installers) {
    $found = Find-Installed $entry
    if ($found) { Add-Result $entry.name 'present' $found; continue }
    if (-not $Install) { Add-Result $entry.name 'missing' $entry.url; continue }
    if (-not (Get-Command $entry.requires -ErrorAction SilentlyContinue)) { Add-Result $entry.name 'blocked' "needs $($entry.requires) first"; continue }
    if (-not $entry.url.StartsWith('https://')) { Add-Result $entry.name 'blocked' 'installer URL must be HTTPS'; continue }
    $installerFile = Join-Path ([IO.Path]::GetTempPath()) ('funavatar-' + [guid]::NewGuid().ToString() + '.ps1')
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $entry.url -OutFile $installerFile
        Add-Result "$($entry.name) installer" 'downloaded' ('sha256 ' + (Get-FileHash $installerFile -Algorithm SHA256).Hash + ' from ' + $entry.url)
        Invoke-Native $entry.name { & powershell -NoProfile -ExecutionPolicy Bypass -File $installerFile } | Out-Null
    } catch {
        Add-Result $entry.name 'failed' $_.Exception.Message
    } finally {
        Remove-Item $installerFile -Force -ErrorAction SilentlyContinue
    }
}
Update-SessionPath

# 2. Unity editor supported by VRChat, with Android build support for Quest
$env:UNITY_HUB_CLI_NO_DEPRECATION_WARNING = '1'
$unity = $manifest.unity
$editor = [Environment]::ExpandEnvironmentVariables($unity.editor)
$androidSdk = Join-Path (Split-Path $editor) 'Data\PlaybackEngines\AndroidPlayer\SDK'
if (Test-Path $editor) {
    Add-Result "Unity $($unity.version)" 'present' $editor
} elseif (-not $Install) {
    Add-Result "Unity $($unity.version)" 'missing' $unity.source
} else {
    $hub = Find-Installed ($manifest.winget | Where-Object { $_.id -eq 'Unity.UnityHub' })
    if (-not $hub) {
        Add-Result "Unity $($unity.version)" 'blocked' 'Unity Hub is missing'
    } else {
        $hubArgs = @('--', '--headless', 'install', '--version', $unity.version, '--changeset', $unity.changeset, '--module') + @($unity.modules)
        if ($AcceptAgreements) { $hubArgs += '--childModules' }
        $process = Start-Process -FilePath $hub -ArgumentList $hubArgs -Wait -PassThru -NoNewWindow
        if ($process.ExitCode -eq 0 -and (Test-Path $editor)) { Add-Result "Unity $($unity.version)" 'done' $editor }
        else { Add-Result "Unity $($unity.version)" 'failed' "Unity Hub exit code $($process.ExitCode); sign in to Unity Hub once if it asks for a license" }
    }
}
if ((Test-Path $editor) -and -not (Test-Path $androidSdk)) {
    $hub = Find-Installed ($manifest.winget | Where-Object { $_.id -eq 'Unity.UnityHub' })
    if ($Install -and $AcceptAgreements -and $hub) {
        # An editor that is already installed only gets its missing Android modules.
        $moduleArgs = @('--', '--headless', 'install-modules', '--version', $unity.version, '--module') + @($unity.modules)
        if ($AcceptAgreements) { $moduleArgs += '--childModules' }
        $process = Start-Process -FilePath $hub -ArgumentList $moduleArgs -Wait -PassThru -NoNewWindow
        if ($process.ExitCode -eq 0 -and (Test-Path $androidSdk)) { Add-Result 'Unity Android SDK/NDK' 'done' $androidSdk }
        else { Add-Result 'Unity Android SDK/NDK' 'failed' "Unity Hub exit code $($process.ExitCode). Hub adds modules only to editors it installed: uninstall $($unity.version) in Unity Hub, then install it from unityhub://$($unity.version)/$($unity.changeset) with Android Build Support and its sub-items" }
    } else {
        Add-Result 'Unity Android SDK/NDK' 'needs-agreement' "Quest builds need it; $licenseHint, or add it in Unity Hub"
    }
}

# 3. FunAvatar skill and MCP registration for the agents
$python = Get-Python
if ($ConnectAgents) {
    if (-not $python) {
        Add-Result 'FunAvatar skill' 'blocked' 'Python 3.10+ is missing'
    } else {
        $skillArgs = @($python | Select-Object -Skip 1) + @((Join-Path $repo 'install.py'), '--target', 'both')
        if ((Test-Path (Join-Path $HOME '.agents\skills\funavatar')) -or (Test-Path (Join-Path $HOME '.claude\skills\funavatar'))) { $skillArgs += '--update' }
        Invoke-Native 'FunAvatar skill (Codex, Gemini, Claude Code)' { & $python[0] @skillArgs } | Out-Null
    }
    $mcp = $manifest.mcp.unity
    $envPairs = @($mcp.env.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" })
    if (Get-Command claude -ErrorAction SilentlyContinue) {
        # The server name must not follow --env directly, or Claude Code reads it as another KEY=value.
        $claudeArgs = @('mcp', 'add')
        foreach ($pair in $envPairs) { $claudeArgs += @('--env', $pair) }
        $claudeArgs += @('--transport', 'stdio', '--scope', 'user', 'unity', '--', $mcp.command) + @($mcp.args)
        if (Test-NativeQuiet { & claude mcp get unity }) { Add-Result 'Claude Code: unity MCP' 'present' }
        else { Invoke-Native 'Claude Code: unity MCP' { & claude @claudeArgs } | Out-Null }
    } else { Add-Result 'Claude Code: unity MCP' 'skipped' 'claude CLI not found' }
    # Prefer npm's .cmd shim: PowerShell drops a literal -- passed to the .ps1 shim.
    $codex = Get-Command codex.cmd, codex -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($codex) {
        $codexArgs = @('mcp', 'add', 'unity')
        foreach ($pair in $envPairs) { $codexArgs += @('--env', $pair) }
        $codexArgs += @('--', $mcp.command) + @($mcp.args)
        if (Test-NativeQuiet { & $codex.Source mcp get unity }) { Add-Result 'Codex: unity MCP' 'present' }
        else { Invoke-Native 'Codex: unity MCP' { & $codex.Source @codexArgs } | Out-Null }
    } else { Add-Result 'Codex: unity MCP' 'skipped' 'codex CLI not found' }
    $geminiDir = Join-Path $HOME '.gemini'
    if ((Get-Command gemini -ErrorAction SilentlyContinue) -or (Test-Path $geminiDir)) {
        try {
            New-Item -ItemType Directory -Force -Path $geminiDir | Out-Null
            $settingsPath = Join-Path $geminiDir 'settings.json'
            $settings = Read-JsonFile $settingsPath
            if (-not $settings.PSObject.Properties['mcpServers']) { Set-JsonMember $settings 'mcpServers' ([pscustomobject]@{}) }
            Set-JsonMember $settings.mcpServers 'unity' ([pscustomobject]@{ command = $mcp.command; args = @($mcp.args); env = $mcp.env })
            Write-JsonFile $settingsPath $settings
            Add-Result 'Gemini CLI: unity MCP' 'done' $settingsPath
        } catch { Add-Result 'Gemini CLI: unity MCP' 'failed' "edit $geminiDir\settings.json by hand: $($_.Exception.Message)" }
    } else { Add-Result 'Gemini CLI: unity MCP' 'skipped' 'gemini CLI not found' }
    if (Get-Command kimi -ErrorAction SilentlyContinue) {
        Add-Result 'Kimi Code: unity MCP and skill' 'manual' 'in Kimi Code run /mcp-config and add the "unity" server from setup/toolchain.json; install the skill from skills/funavatar'
    } else { Add-Result 'Kimi Code: unity MCP and skill' 'skipped' 'kimi CLI not found' }
}

# 4. Per-avatar workspace
if ($Avatar) {
    if ($Avatar -notmatch '^[A-Za-z0-9][A-Za-z0-9 _-]{0,63}$') { throw 'Avatar name: letters, digits, spaces, _ or - only' }
    $avatarDir = Join-Path (Join-Path $Root 'avatars') $Avatar
    New-Item -ItemType Directory -Force -Path $avatarDir | Out-Null
    $contract = Join-Path $avatarDir 'avatar-contract.json'
    if (Test-Path $contract) { Add-Result 'Avatar contract' 'present' $contract } else {
        $template = Get-Content -Raw -Encoding UTF8 (Join-Path $repo 'skills\funavatar\assets\avatar-contract.template.json')
        [IO.File]::WriteAllText($contract, $template.Replace('REPLACE_WITH_CHARACTER_NAME', $Avatar), (New-Object Text.UTF8Encoding $false))
        Add-Result 'Avatar contract' 'done' $contract
    }
    $ledger = Join-Path $avatarDir 'ledger'
    if (Test-Path (Join-Path $ledger 'workflow.json')) { Add-Result 'Avatar ledger' 'present' $ledger }
    elseif (-not $python) { Add-Result 'Avatar ledger' 'blocked' 'Python 3.10+ is missing' }
    else {
        $ledgerArgs = @($python | Select-Object -Skip 1) + @((Join-Path $repo 'skills\funavatar\scripts\tripo_workflow.py'), 'init', '--out', $ledger, '--name', $Avatar, '--platform', 'both', '--budget-credits', '0')
        Invoke-Native 'Avatar ledger (0 credits)' { & $python[0] @ledgerArgs } | Out-Null
    }
    $project = Join-Path $avatarDir 'unity'
    if (Test-Path (Join-Path $project 'ProjectSettings')) {
        Add-Result 'Unity project' 'present' $project
    } elseif (-not (Test-Path $editor)) {
        Add-Result 'Unity project' 'blocked' "Unity $($unity.version) is missing"
    } else {
        $createLog = Join-Path $avatarDir 'unity-create.log'
        $createArgs = @('-batchmode', '-quit', '-nographics', '-createProject', ('"{0}"' -f $project), '-logFile', ('"{0}"' -f $createLog))
        $process = Start-Process -FilePath $editor -ArgumentList $createArgs -Wait -PassThru -NoNewWindow
        if ($process.ExitCode -eq 0) { Add-Result 'Unity project' 'done' $project }
        else { Add-Result 'Unity project' 'failed' "see $createLog; sign in to Unity Hub once for a Personal license" }
    }
    if (Test-Path (Join-Path $project 'Packages')) {
        $vpmManifest = Join-Path $project 'Packages\vpm-manifest.json'
        if (-not (Test-Path $vpmManifest)) { [IO.File]::WriteAllText($vpmManifest, '{"dependencies":{},"locked":{}}', (New-Object Text.UTF8Encoding $false)) }
        if (Get-Command vrc-get -ErrorAction SilentlyContinue) {
            $knownRepositories = Get-NativeText { & vrc-get repo list }
            foreach ($repository in $manifest.vpm.repositories) {
                if ($knownRepositories -match [regex]::Escape($repository.url)) { Add-Result "VPM repository $($repository.for)" 'present' }
                else { Invoke-Native "VPM repository $($repository.for)" { & vrc-get repo add $repository.url } | Out-Null }
            }
            $locked = (Read-JsonFile $vpmManifest).PSObject.Properties['locked']
            foreach ($package in $manifest.vpm.packages) {
                if ($locked -and $locked.Value.PSObject.Properties[$package.id]) { Add-Result "VPM $($package.id)" 'present' $locked.Value.($package.id).version }
                else { Invoke-Native "VPM $($package.id)" { & vrc-get install --project $project --yes $package.id } | Out-Null }
            }
        } else { Add-Result 'VPM packages' 'blocked' 'vrc-get is missing' }
        $upmPath = Join-Path $project 'Packages\manifest.json'
        $upm = Read-JsonFile $upmPath
        if (-not $upm.PSObject.Properties['dependencies']) { Set-JsonMember $upm 'dependencies' ([pscustomobject]@{}) }
        foreach ($package in $manifest.unity_packages) { Set-JsonMember $upm.dependencies $package.id $package.url }
        Write-JsonFile $upmPath $upm
        Add-Result 'Unity MCP package' 'done' 'opens with the project; then Window > MCP for Unity > Start'
    }
}

# 5. Report
$mode = if ($changes) { 'changes' } else { 'plan' }
$summary = [pscustomobject]@{
    schema = 'funavatar.windows-setup-report.v1'
    mode = $mode
    repository = $repo
    results = $results
    still_for_the_user = @(
        'Sign in yourself: Codex (ChatGPT), Claude Code, Gemini CLI (Google), Kimi Code (/login), Unity Hub, VRChat SDK panel',
        'Decide on licenses: rerun with -AcceptAgreements only after reading them',
        'Upload to VRChat yourself after the SDK build and tests'
    )
}
if ($Json) { $summary | ConvertTo-Json -Depth 6 }
else {
    $results | Format-Table -AutoSize | Out-Host
    $summary.still_for_the_user | ForEach-Object { Write-Host "- $_" }
    if ($changes) { Write-Host "Log: $logFile" }
}
