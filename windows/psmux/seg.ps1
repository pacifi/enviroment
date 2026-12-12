<#
  Segmentos opcionales de la barra de psmux: node, java, python.
  Uso: pwsh -NoProfile -NonInteractive -File seg.ps1 node|java|py

  Diseno para no ejecutar codigo de un proyecto no confiable:
  - Los ejecutables se resuelven solo desde el PATH (ruta absoluta) y se
    lanzan desde una carpeta neutra, nunca desde la carpeta del panel.
  - La version de Python del proyecto se lee como TEXTO de .venv\pyvenv.cfg
    o .python-version. No se ejecuta ningun .venv\Scripts\python.exe.
  - La carpeta del panel NO se recibe como argumento de linea de comandos
    (un nombre de carpeta con & ; $ ` podria inyectar comandos). Se consulta
    a psmux y se trata solo como dato.
  - La salida se filtra a [0-9A-Za-z.+_-] (max. 20): no puede inyectar
    secuencias de estilo (#[ ... ]) ni formatos (#( ... )) en la barra.
#>
param(
    [Parameter(Mandatory)][ValidateSet('node', 'java', 'py')][string]$What,
    # Solo para pruebas manuales. La configuracion de psmux no lo usa.
    [string]$Dir
)

$ErrorActionPreference = 'SilentlyContinue'
Set-Location $env:SystemRoot

function Clean([string]$s) {
    if ($s -match '[0-9][0-9A-Za-z.+_-]{0,19}') { $matches[0] }
}

function Find-Exe([string]$name) {
    $c = Get-Command $name -CommandType Application | Select-Object -First 1
    if ($c -and [IO.Path]::IsPathRooted($c.Source)) { $c.Source }
}

function Get-PaneDir {
    $psmux = Find-Exe 'psmux'
    if (-not $psmux) { return }
    $d = (& $psmux display-message -p '#{pane_current_path}' 2>$null | Select-Object -First 1)
    if ($d -and [IO.Path]::IsPathRooted($d) -and (Test-Path -LiteralPath $d -PathType Container)) { $d }
}

switch ($What) {
    'node' {
        $exe = Find-Exe 'node'
        if ($exe) { Clean ((& $exe -v 2>$null) -join '') }
    }
    'java' {
        $exe = Find-Exe 'java'
        if ($exe) {
            $o = (& $exe -version 2>&1 | Select-Object -First 1) -join ''
            if ($o -match '"([^"]+)"') { Clean $matches[1] }
        }
    }
    'py' {
        $dir = if ($Dir -and (Test-Path -LiteralPath $Dir -PathType Container)) { $Dir } else { Get-PaneDir }
        for ($i = 0; $dir -and $i -lt 6; $i++) {
            $cfg = Join-Path $dir '.venv\pyvenv.cfg'
            if (Test-Path -LiteralPath $cfg -PathType Leaf) {
                $line = Get-Content -LiteralPath $cfg -TotalCount 30 | Where-Object { $_ -match '^\s*version(_info)?\s*=' } | Select-Object -First 1
                if ($line) { Clean (($line -split '=', 2)[1]); return }
            }
            $pv = Join-Path $dir '.python-version'
            if (Test-Path -LiteralPath $pv -PathType Leaf) {
                $v = Get-Content -LiteralPath $pv -TotalCount 1
                if ($v) { Clean $v; return }
            }
            $dir = Split-Path $dir -Parent
        }
        $exe = Find-Exe 'python'
        if ($exe) { Clean (((& $exe --version 2>&1) -join '') -replace 'Python ', '') }
    }
}
