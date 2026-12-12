<#
  Segmentos opcionales de la barra de psmux: node y java.
  Uso: pwsh -NoProfile -NonInteractive -File seg.ps1 node|java

  (La version de Python no pasa por aqui: la publica el propio shell con
  py-hook.ps1 y la barra la lee con #{@py}.)

  - node: lo que dejo el ultimo `nvm use` (nvm-windows cambia el global).
  - java: el `java` del PATH.

  Diseno para no ejecutar codigo de un proyecto no confiable:
  - Los ejecutables se resuelven solo desde el PATH (ruta absoluta) y se
    lanzan desde una carpeta neutra, nunca desde la carpeta del panel.
  - No recibe carpetas ni datos del proyecto como argumento.
  - La salida se filtra a [0-9A-Za-z.+_-] (max. 20): no puede inyectar
    secuencias de estilo (#[ ... ]) ni formatos (#( ... )) en la barra.
#>
param([Parameter(Mandatory)][ValidateSet('node', 'java')][string]$What)

$ErrorActionPreference = 'SilentlyContinue'
Set-Location $env:SystemRoot

function Clean([string]$s) {
    if ($s -match '[0-9][0-9A-Za-z.+_-]{0,19}') { $matches[0] }
}

function Find-Exe([string]$name) {
    $c = Get-Command $name -CommandType Application | Select-Object -First 1
    if ($c -and [IO.Path]::IsPathRooted($c.Source)) { $c.Source }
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
}
