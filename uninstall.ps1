# 53Studios Gaming Mod - uninstaller
# Keeps your own data: OmniRoute and FreeLLMAPI settings and keys stay in %APPDATA%.

function Uninstall-53StudiosGamingMod {
    $ErrorActionPreference = 'Continue'
    if ((Read-Host 'Remove OmniRoute, graphify, FreeLLMAPI and the two Claude Code plugins? (y/N)') -notmatch '^[yYeE]') { return }

    if (Get-Command omniroute.cmd -ErrorAction SilentlyContinue) {
        omniroute.cmd autostart disable | Out-Null
        omniroute.cmd stop | Out-Null
        npm.cmd uninstall -g omniroute | Out-Host
    }

    $graphify = "$env:USERPROFILE\.local\bin\graphify.exe"
    if (Test-Path $graphify) {
        $env:PIPX_HOME = "$env:USERPROFILE\pipx"; $env:PIPX_BIN_DIR = "$env:USERPROFILE\.local\bin"
        & $graphify uninstall | Out-Null
        $py = if (Get-Command py -ErrorAction SilentlyContinue) { 'py' } else { 'python' }
        & $py -m pipx uninstall graphifyy | Out-Host
    }

    $claude = Get-Command claude -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
    if (-not $claude) {
        $claude = Get-ChildItem "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe" -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime | Select-Object -Last 1 -ExpandProperty FullName
    }
    if ($claude) {
        & $claude plugin uninstall 'gamedev@awesome-gamedev-agent-skills' | Out-Host
        & $claude plugin uninstall 'superpowers@superpowers-marketplace' | Out-Host
    }

    $lnk = [Environment]::GetFolderPath('Startup') + '\FreeLLMAPI.lnk'
    if (Test-Path $lnk) { Remove-Item $lnk }
    $un = Get-ChildItem "$env:LOCALAPPDATA\Programs\freellmapi-desktop\Uninstall*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($un) {
        Get-Process FreeLLMAPI -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Process $un.FullName -ArgumentList '/S' -Wait
    }

    $md = "$env:USERPROFILE\.claude\CLAUDE.md"
    if (Test-Path $md) {
        $text = [regex]::Replace([IO.File]::ReadAllText($md), '(?s)\s*<!-- 53studios-gaming-mod:start -->.*?<!-- 53studios-gaming-mod:end -->', '')
        [IO.File]::WriteAllText($md, $text.TrimEnd() + "`r`n")
    }
    Write-Host 'Done. Settings and keys were kept in %APPDATA%\omniroute and %APPDATA%\FreeLLMAPI.' -ForegroundColor Green
}

Uninstall-53StudiosGamingMod
