# --- Starship prompt ---
Invoke-Expression (&starship init powershell)

# --- Iconos en ls ---
Import-Module Terminal-Icons -ErrorAction SilentlyContinue

# --- Autocompletado por historial ---
Import-Module PSReadLine -ErrorAction SilentlyContinue
if ((Get-Command Set-PSReadLineOption).Parameters.ContainsKey('PredictionSource')) {
    $src = if ($PSVersionTable.PSVersion -ge [version]'7.2') { 'HistoryAndPlugin' } else { 'History' }
    Set-PSReadLineOption -PredictionSource $src -PredictionViewStyle ListView
}

# --- zoxide: usa "z carpeta" para saltar entre directorios ---
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}



# --- fzf: Ctrl+R historial, Ctrl+T archivos, Alt+C carpetas ---
if (Get-Command fzf -ErrorAction SilentlyContinue) {
    Import-Module PSFzf -ErrorAction SilentlyContinue
    if (Get-Module PSFzf) {
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r' -PSReadlineChordSetLocation 'Alt+c'
    }
}

# --- Version de Python activa en la barra de psmux (opcional: install.ps1 -EnableVersions) ---
$pyHook = Join-Path $HOME '.config\psmux\py-hook.ps1'
if (Test-Path $pyHook) { . $pyHook }
