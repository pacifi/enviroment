<#
  Publica la version de Python ACTIVA de este shell en la opcion de panel @py
  de psmux. La barra la muestra con #{@py}: no ejecuta ningun comando.

  - Con un entorno activado ($env:VIRTUAL_ENV): version leida como TEXTO de
    <entorno>\pyvenv.cfg. No se ejecuta nada del entorno.
  - Sin entorno activo: version del `python` instalado por defecto (el del
    PATH). Se consulta una sola vez por sesion y se guarda en memoria.
  - Solo actua dentro de psmux ($env:TMUX_PANE) y solo llama a psmux cuando
    cambia el entorno activo, no en cada prompt.
  - El valor se filtra a [0-9A-Za-z.+_-] (max. 20 caracteres).

  Se carga desde el perfil de PowerShell si existe ~\.config\psmux\py-hook.ps1
  (lo copia install.ps1 -EnableVersions).
#>
if ($env:TMUX_PANE -and (Get-Command psmux -CommandType Application -ErrorAction SilentlyContinue)) {
    $global:PsmuxPyLastKey = $null
    $global:PsmuxPyDefault = $null

    function global:ConvertTo-PsmuxPyVersion([string]$s) {
        if ($s -match '[0-9][0-9A-Za-z.+_-]{0,19}') { $matches[0] }
    }

    function global:Update-PsmuxPy {
        $ve  = $env:VIRTUAL_ENV
        $key = if ($ve) { $ve } else { '<default>' }
        if ($key -eq $global:PsmuxPyLastKey) { return }
        $global:PsmuxPyLastKey = $key

        $savedExit = $global:LASTEXITCODE
        $v = $null
        if ($ve) {
            $cfg = Join-Path $ve 'pyvenv.cfg'
            if (Test-Path -LiteralPath $cfg -PathType Leaf) {
                $line = Get-Content -LiteralPath $cfg -TotalCount 30 |
                    Where-Object { $_ -match '^\s*version(_info)?\s*=' } | Select-Object -First 1
                if ($line) { $v = ConvertTo-PsmuxPyVersion (($line -split '=', 2)[1]) }
            }
        }
        else {
            if (-not $global:PsmuxPyDefault) {
                $py = Get-Command python -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($py) {
                    $global:PsmuxPyDefault = ConvertTo-PsmuxPyVersion (((& $py.Source --version 2>&1) -join '') -replace 'Python ', '')
                }
            }
            $v = $global:PsmuxPyDefault
        }
        psmux set-option -p '@py' ([string]$v) 2>$null | Out-Null
        $global:LASTEXITCODE = $savedExit
    }

    # Se envuelve el prompt DESPUES de ejecutar el original, para no alterar
    # $? ni $LASTEXITCODE que Starship lee al inicio.
    $global:PsmuxPyOrigPrompt = $function:prompt
    function global:prompt {
        $r = & $global:PsmuxPyOrigPrompt
        Update-PsmuxPy
        $r
    }
}
