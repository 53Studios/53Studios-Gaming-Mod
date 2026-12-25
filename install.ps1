# 53Studios Gaming Mod - automatic installer for Windows (PowerShell 5.1 and 7)
# Usage:  irm https://raw.githubusercontent.com/53Studios/53Studios-Gaming-Mod/main/install.ps1 | iex
# Every tool is downloaded from its own official source. Safe to run again.
# This file is ASCII on purpose, so that every PowerShell version reads it correctly.

function Install-53StudiosGamingMod {
    $ErrorActionPreference = 'Continue'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $results = [ordered]@{}
    try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
    $env:PYTHONUTF8 = '1'  # pipx prints emoji, which fails on some Windows code pages

    function Step($text) { Write-Host "`n==> $text" -ForegroundColor Cyan }
    function Note($text) { Write-Host "    $text" -ForegroundColor DarkGray }
    function Update-SessionPath {
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                    [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + $env:Path
    }
    function Test-Node {
        if (-not (Get-Command node -ErrorAction SilentlyContinue)) { return $false }
        try { $v = [version]((node -v) -replace '^v', '' -replace '-.*$', '') } catch { return $false }
        return (($v -ge [version]'22.22.2' -and $v.Major -eq 22) -or ($v.Major -ge 24 -and $v.Major -lt 27))
    }
    function Get-Python {
        foreach ($c in @(@('py', '-3'), @('python'))) {
            if (-not (Get-Command $c[0] -ErrorAction SilentlyContinue)) { continue }
            $pre = @($c | Select-Object -Skip 1)
            $exe = & $c[0] @pre -c "import sys; print(sys.executable if (3,11,5) <= sys.version_info[:3] < (3,15) else '')" 2>$null
            if ($LASTEXITCODE -eq 0 -and $exe) { return "$exe".Trim() }
        }
        return $null
    }
    function Install-Requirement($name, $id) {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            Write-Warning "$name is missing and winget is not available. Install $name by hand, then run this again."
            return
        }
        Note "$name is missing, installing it with winget. Windows may ask you to accept its terms."
        winget install --id $id --exact --source winget | Out-Host
        Update-SessionPath
    }
    function Get-ClaudeExe {
        $cmd = Get-Command claude -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) { return $cmd.Source }
        $roots = @("$env:USERPROFILE\.local\bin\claude.exe",
                   "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe",
                   "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\claude.exe",
                   "$env:APPDATA\Claude\claude-code\*\claude.exe")
        $f = Get-ChildItem $roots -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
        if ($f) { return $f.FullName }
        return $null
    }

    Write-Host "`n  53Studios Gaming Mod" -ForegroundColor Magenta
    Write-Host "  OmniRoute + graphify + gamedev skills + superpowers + FreeLLMAPI"

    Step '1/6 Requirements (Git, Node.js, Python)'
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Install-Requirement 'Git' 'Git.Git' }
    if (-not (Test-Node)) { Install-Requirement 'Node.js LTS' 'OpenJS.NodeJS.LTS' }
    $python = Get-Python
    if (-not $python) { Install-Requirement 'Python 3.12' 'Python.Python.3.12'; $python = Get-Python }

    Step '2/6 OmniRoute'
    $omniDir = "$env:APPDATA\omniroute"
    if (Test-Node) {
        $omni = "$(npm.cmd config get prefix)".Trim() + '\omniroute.cmd'
        if (Test-Path $omni) { Note 'Already installed.' }
        else {
            Note 'This is the slow one: it can take up to 10 minutes.'
            npm.cmd install -g --ignore-scripts --include=optional --no-audit --no-fund --loglevel=error omniroute | Out-Host
        }
        if (Test-Path $omni) {
            # Only this computer may reach OmniRoute (its own default is the whole network).
            New-Item -ItemType Directory -Force $omniDir | Out-Null
            $envFile = "$omniDir\.env"
            $lines = @(); if (Test-Path $envFile) { $lines = @([IO.File]::ReadAllLines($envFile)) }
            if (-not ($lines -match '^\s*OMNIROUTE_SERVER_HOST=')) {
                [IO.File]::WriteAllLines($envFile, [string[]]($lines + 'OMNIROUTE_SERVER_HOST=127.0.0.1'))
            }
            & $omni autostart enable --no-tray | Out-Null
            if (-not (Get-NetTCPConnection -State Listen -LocalPort 20128 -ErrorAction SilentlyContinue)) {
                & $omni serve --daemon --no-open --no-tray | Out-Null
            }
            $up = $false
            for ($i = 0; $i -lt 30 -and -not $up; $i++) {
                try { $up = (Invoke-WebRequest 'http://127.0.0.1:20128/' -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200 } catch { Start-Sleep 1 }
            }
            if ($up) {
                # AI Horde needs no account, so "auto" can answer right away.
                if (-not ((& $omni providers list | Out-String) -match 'aihorde')) {
                    & $omni providers add aihorde --no-credential --yes | Out-Null
                }
                $results['OmniRoute'] = 'OK - http://localhost:20128'
            } else { $results['OmniRoute'] = 'Installed, but it did not start. Run: omniroute' }
        } else { $results['OmniRoute'] = 'FAILED (npm install)' }
    } else { $results['OmniRoute'] = 'SKIPPED (Node.js 22.22+, 24, 25 or 26 needed)' }

    Step '3/6 graphify'
    if ($python) {
        $oldHome = $env:PIPX_HOME; $oldBin = $env:PIPX_BIN_DIR
        $env:PIPX_HOME = "$env:USERPROFILE\pipx"; $env:PIPX_BIN_DIR = "$env:USERPROFILE\.local\bin"
        $graphify = "$env:PIPX_BIN_DIR\graphify.exe"
        if (Test-Path $graphify) { Note 'Already installed.' }
        else {
            & $python -m pip install --user --quiet --disable-pip-version-check pipx | Out-Host
            & $python -m pipx install graphifyy | Out-Host
            & $python -m pipx ensurepath | Out-Null
            Update-SessionPath
        }
        if (Test-Path $graphify) {
            & $graphify install | Out-Null
            $results['graphify'] = if ($LASTEXITCODE -eq 0) { 'OK' } else { 'Installed, but the Claude Code skill was not added. Run: graphify install' }
        } else { $results['graphify'] = 'FAILED (pipx install)' }
        $env:PIPX_HOME = $oldHome; $env:PIPX_BIN_DIR = $oldBin
    } else { $results['graphify'] = 'SKIPPED (Python 3.11.5 - 3.14 needed)' }

    Step '4/6 Claude Code plugins (gamedev skills, superpowers)'
    $claude = Get-ClaudeExe
    if ($claude) {
        $have = & $claude plugin list | Out-String
        foreach ($p in @(@('gamedev', 'awesome-gamedev-agent-skills', 'gamedev-skills/awesome-gamedev-agent-skills'),
                         @('superpowers', 'superpowers-marketplace', 'obra/superpowers-marketplace'))) {
            $full = "$($p[0])@$($p[1])"
            if ($have -match [regex]::Escape($full)) { Note "$($p[0]): already installed."; $results[$p[0]] = 'OK'; continue }
            & $claude plugin marketplace add $p[2] | Out-Host
            & $claude plugin install $full | Out-Host
            $results[$p[0]] = if ($LASTEXITCODE -eq 0) { 'OK' } else { 'FAILED (plugin install)' }
        }
    } else {
        $results['gamedev'] = 'SKIPPED (install Claude Code, then run this again)'
        $results['superpowers'] = 'SKIPPED (install Claude Code, then run this again)'
    }

    Step '5/6 FreeLLMAPI'
    $freeExe = "$env:LOCALAPPDATA\Programs\freellmapi-desktop\FreeLLMAPI.exe"
    if (Test-Path $freeExe) { Note 'Already installed.' }
    else {
        $tmp = Join-Path $env:TEMP ('53studios-' + [guid]::NewGuid().ToString('N'))
        try {
            New-Item -ItemType Directory -Force $tmp -ErrorAction Stop | Out-Null
            $rel = Invoke-RestMethod 'https://api.github.com/repos/tashfeenahmed/freellmapi/releases/latest' -Headers @{ 'User-Agent' = 'installer' } -ErrorAction Stop
            $asset = $rel.assets | Where-Object { $_.name -like 'FreeLLMAPI-Setup-*.exe' } | Select-Object -First 1
            if (-not $asset -or -not $asset.digest) { throw 'No installer with a published SHA-256 was found.' }
            $setup = Join-Path $tmp $asset.name
            Note "Downloading $($asset.name)"
            Invoke-WebRequest $asset.browser_download_url -OutFile $setup -UseBasicParsing -ErrorAction Stop
            $hash = 'sha256:' + (Get-FileHash $setup -Algorithm SHA256).Hash.ToLower()
            if ($hash -ne $asset.digest) { throw 'The SHA-256 of the download does not match. It was not run.' }
            Start-Process $setup -ArgumentList '/S' -Wait -ErrorAction Stop
        } catch { Write-Warning "FreeLLMAPI: $_" }
        finally { if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue } }
    }
    if (Test-Path $freeExe) {
        $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Startup') + '\FreeLLMAPI.lnk')
        $lnk.TargetPath = $freeExe; $lnk.WorkingDirectory = Split-Path $freeExe; $lnk.Save()
        # Started through Explorer, so it keeps running after this window is closed.
        if (-not (Get-Process FreeLLMAPI -ErrorAction SilentlyContinue)) { Start-Process explorer.exe "`"$freeExe`"" }
        $results['FreeLLMAPI'] = 'OK - in the system tray'
    } else { $results['FreeLLMAPI'] = 'FAILED - https://github.com/tashfeenahmed/freellmapi/releases/latest' }

    Step '6/6 Automatic use in Claude Code'
    $md = "$env:USERPROFILE\.claude\CLAUDE.md"
    New-Item -ItemType Directory -Force (Split-Path $md) | Out-Null
    $block = @(
        '<!-- 53studios-gaming-mod:start -->',
        '# 53Studios Gaming Mod',
        'Use these tools on your own when they fit. The user should not have to type commands.',
        '- For any game-development task, load the `gamedev:router` skill first and follow the skill it points to.',
        '- For questions about a large codebase, use `graphify query` if `graphify-out/` exists. If it does not, build it locally with `graphify update .` (no LLM needed).',
        '- Save tokens: read only the parts of files you need, keep output short, load only the skill the task needs.',
        '<!-- 53studios-gaming-mod:end -->') -join "`r`n"
    $text = ''; if (Test-Path $md) { $text = [IO.File]::ReadAllText($md) }
    $text = [regex]::Replace($text, '(?s)\s*<!-- 53studios-gaming-mod:start -->.*?<!-- 53studios-gaming-mod:end -->', '').TrimEnd()
    if ($text) { $text += "`r`n`r`n" }
    [IO.File]::WriteAllText($md, $text + $block + "`r`n")
    $results['Automatic rules'] = 'OK'

    Write-Host "`n  Result" -ForegroundColor Magenta
    foreach ($k in $results.Keys) {
        $color = if ($results[$k] -like 'OK*') { 'Green' } else { 'Yellow' }
        Write-Host ('  {0,-16} {1}' -f $k, $results[$k]) -ForegroundColor $color
    }
    Write-Host "`n  Start a new Claude Code session to use the skills.`n"
}

Install-53StudiosGamingMod
