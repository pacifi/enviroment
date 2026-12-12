<#
  Equivalente en Windows de install.sh.
  PowerShell 7 + Starship + zoxide + fzf/PSFzf + Terminal-Icons + psmux
  + configuracion de Claude Code.

  Uso (desde PowerShell 7, en esta carpeta):
      .\install.ps1                  # instala paquetes y copia configuraciones
      .\install.ps1 -SkipPackages    # solo copia configuraciones

  Es idempotente: si el archivo destino ya es identico no hace nada; si es
  distinto lo respalda como <archivo>.bak.<fecha> antes de reemplazarlo.
  No descarga ni ejecuta scripts remotos: solo winget y PowerShell Gallery.
#>
param(
    [switch]$SkipPackages,
    [switch]$EnableVersions,    # barra de psmux con versiones de node, java y python
    [switch]$DisableVersions,   # vuelve a la barra sin versiones
    [string]$TargetHome = $HOME  # solo para pruebas: destino alternativo
)

$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$repo = Split-Path $here -Parent
$stamp = Get-Date -Format 'yyyyMMddHHmmss'

function Write-Log($m) { Write-Host "==> $m" }

function Copy-Config($from, $to) {
    New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
    if (Test-Path $to) {
        if ((Get-FileHash $from).Hash -eq (Get-FileHash $to).Hash) {
            Write-Host "  sin cambios: $to"
            return
        }
        Copy-Item $to "$to.bak.$stamp" -Force
        Write-Host "  respaldo: $to.bak.$stamp"
    }
    Copy-Item $from $to -Force
    Write-Host "  copiado: $to"
}

if (-not $SkipPackages) {
    Write-Log 'Paquetes (winget)'
    $pkgs = 'Microsoft.PowerShell', 'Starship.Starship', 'ajeetdsouza.zoxide',
            'junegunn.fzf', 'DEVCOM.JetBrainsMonoNerdFont', 'marlocarlo.psmux',
            'astral-sh.uv', 'CoreyButler.NVMforWindows'
    foreach ($p in $pkgs) {
        Write-Host "  $p"
        winget install --id $p -e --accept-package-agreements --accept-source-agreements
    }

    Write-Log 'Modulos de PowerShell (CurrentUser)'
    foreach ($m in 'Terminal-Icons', 'PSFzf') {
        if (-not (Get-Module -ListAvailable $m)) { Install-Module $m -Scope CurrentUser -Force }
    }
}

Write-Log 'Configuraciones de terminal'
$docs = if ($TargetHome -eq $HOME) { [Environment]::GetFolderPath('MyDocuments') } else { "$TargetHome\Documents" }
Copy-Config "$here\powershell\Microsoft.PowerShell_profile.ps1" "$docs\PowerShell\Microsoft.PowerShell_profile.ps1"
Copy-Config "$here\starship\starship.toml"                      "$TargetHome\.config\starship.toml"

# psmux.conf: si las versiones estan activadas, el archivo local lleva una linea
# extra al final. Se compara sin ella para no respaldar ni reemplazar en cada corrida.
$psmuxConf   = "$TargetHome\.psmux.conf"
$blockRegex  = '(?s)\r?\n# versiones de node, java y python \(install\.ps1 -EnableVersions\)\r?\n.*$'
$hadVersions = Test-Path "$TargetHome\.psmux-versions.conf"
function Get-Norm($t) { ($t -replace "`r`n", "`n").TrimEnd() }
$repoText = Get-Norm (Get-Content "$here\psmux\psmux.conf" -Raw -Encoding utf8)
$baseText = if (Test-Path $psmuxConf) { Get-Norm ((Get-Content $psmuxConf -Raw -Encoding utf8) -replace $blockRegex, '') }
if ($baseText -ne $repoText) { Copy-Config "$here\psmux\psmux.conf" $psmuxConf }
else { Write-Host "  sin cambios: $psmuxConf" }
if ($hadVersions -and -not $DisableVersions) { $EnableVersions = $true }

# Versiones en la barra de psmux: opcional y desactivado por defecto.
# seg.ps1 (node, java) y py-hook.ps1 (python) no ejecutan nada del proyecto (ver windows/README.md).
$homeFwd   = $TargetHome -replace '\\', '/'
$srcLine   = "source-file $homeFwd/.psmux-versions.conf"
if ($EnableVersions) {
    Write-Log 'Activando versiones de node, java y python en la barra de psmux'
    Copy-Config "$here\psmux\seg.ps1"     "$TargetHome\.config\psmux\seg.ps1"
    Copy-Config "$here\psmux\py-hook.ps1" "$TargetHome\.config\psmux\py-hook.ps1"
    $tpl = (Get-Content "$here\psmux\psmux-versions.conf" -Raw -Encoding utf8).Replace('__HOME__', $homeFwd)
    [IO.File]::WriteAllText("$TargetHome\.psmux-versions.conf", $tpl, (New-Object Text.UTF8Encoding($false)))
    $cur = Get-Content $psmuxConf -Raw -Encoding utf8
    if ($cur -notmatch [regex]::Escape($srcLine)) {
        Add-Content $psmuxConf "`n# versiones de node, java y python (install.ps1 -EnableVersions)`n$srcLine" -Encoding utf8
    }
    Write-Host '  listo: recarga psmux con prefix + r'
}
elseif ($DisableVersions) {
    Write-Log 'Desactivando versiones en la barra de psmux'
    $lines = Get-Content $psmuxConf -Encoding utf8 | Where-Object { $_ -ne $srcLine -and $_ -notmatch 'install\.ps1 -EnableVersions' }
    Set-Content $psmuxConf $lines -Encoding utf8
    Remove-Item "$TargetHome\.psmux-versions.conf", "$TargetHome\.config\psmux\seg.ps1", "$TargetHome\.config\psmux\py-hook.ps1" -Force -ErrorAction SilentlyContinue
    Write-Host '  listo: recarga psmux con prefix + r'
}

Write-Log 'Configuracion de Claude Code'
Copy-Config "$here\claude\CLAUDE.md"                              "$TargetHome\.claude\CLAUDE.md"
Copy-Config "$repo\claude\output-styles\redaccion-limpia.md"      "$TargetHome\.claude\output-styles\redaccion-limpia.md"

# settings.json no se reemplaza: en Windows suele tener ajustes propios (modelo, tema).
$local = "$TargetHome\.claude\settings.local.json"
if (Test-Path $local) {
    Write-Host '  settings.local.json ya existe, no se modifica'
} else {
    Write-Host '  activando output style redaccion-limpia en settings.local.json'
    New-Item -ItemType Directory -Force (Split-Path $local) | Out-Null
    Set-Content $local "{`n  `"outputStyle`": `"redaccion-limpia`"`n}`n" -Encoding utf8
}

Write-Log 'Listo'
Write-Host 'Pendiente a mano: fusionar windows-terminal\settings-snippet.json en el settings.json de Windows Terminal'
Write-Host '(fuente Nerd Font y perfil que abre psmux). Luego reinicia Windows Terminal.'
