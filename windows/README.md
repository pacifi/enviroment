# Windows

Equivalente en Windows de `install.sh`: PowerShell 7 con prompt Starship, psmux (tmux nativo) y la misma configuración de Claude Code.

## Uso en una máquina nueva

Desde PowerShell 7:

```powershell
git clone git@github.com:pacifi/enviroment.git ~\projects\enviroment
cd ~\projects\enviroment\windows
.\install.ps1
```

`install.ps1` es idempotente. Si un archivo destino ya es idéntico no hace nada; si es distinto lo respalda como `<archivo>.bak.<fecha>` antes de reemplazarlo. Con `-SkipPackages` solo copia configuraciones.

Después de instalar con `winget`, abre una ventana nueva: el PATH solo se actualiza en ventanas nuevas.

## Qué instala y de dónde

| Herramienta | Fuente |
|---|---|
| PowerShell 7 | `winget` `Microsoft.PowerShell` |
| Starship | `winget` `Starship.Starship` |
| JetBrainsMono Nerd Font | `winget` `DEVCOM.JetBrainsMonoNerdFont` |
| zoxide | `winget` `ajeetdsouza.zoxide` |
| fzf | `winget` `junegunn.fzf` |
| uv | `winget` `astral-sh.uv` |
| nvm-windows | `winget` `CoreyButler.NVMforWindows` |
| psmux | `winget` `marlocarlo.psmux` |
| Terminal-Icons, PSFzf | PowerShell Gallery, `-Scope CurrentUser` |

## Estructura

```
windows/powershell/Microsoft.PowerShell_profile.ps1  -> Documents\PowerShell\
windows/starship/starship.toml                       -> ~\.config\starship.toml
windows/psmux/psmux.conf                             -> ~\.psmux.conf
windows/psmux/psmux-versions.conf, seg.ps1, py-hook.ps1 -> opcionales, ver "Versiones de node, java y python"
windows/claude/CLAUDE.md                             -> ~\.claude\CLAUDE.md
claude/output-styles/redaccion-limpia.md             -> ~\.claude\output-styles\  (compartido con Linux)
windows/windows-terminal/settings-snippet.json       -> fusionar a mano en settings.json
```

## Perfil de PowerShell

Carga en este orden: Starship, Terminal-Icons, predicciones del historial (PSReadLine), zoxide y fzf. Cada pieza está protegida con comprobaciones: si falta alguna se omite sin error.

Atajos de fzf: `Ctrl+R` historial, `Ctrl+T` archivos, `Alt+C` carpetas. `z carpeta` salta con zoxide.

## psmux

Mismo diseño que `tmux/tmux.conf`: prefijo `Ctrl+A`, mouse, tema Dracula con powerline, `prefix r` recarga. Windows Terminal abre PowerShell 7 con `psmux` y la opción `-NoExit`, así que al desconectarse con `Ctrl+A d` queda un PowerShell normal.

| Atajo | Acción |
|---|---|
| `Ctrl+A "` | Dividir en horizontal |
| `Ctrl+A %` | Dividir en vertical |
| `Ctrl+A z` | Zoom del panel |
| `Ctrl+A d` | Desconectar |
| `Ctrl+A r` | Recargar configuración |

### Versiones de node, java y python en la barra (opcional)

Desactivado por defecto. Para activarlo o quitarlo:

```powershell
.\install.ps1 -SkipPackages -EnableVersions     # luego prefix + r dentro de psmux
.\install.ps1 -SkipPackages -DisableVersions
```

Una vez activado se conserva en las siguientes ejecuciones de `install.ps1`. Qué muestra cada versión:

| Versión | De dónde sale |
|---|---|
| node | `node -v` del PATH. nvm-windows cambia el node global con `nvm use`, así que es el último que activaste. No se mira `.nvmrc`. |
| java | `java -version` del PATH. |
| python | La del **shell de ese panel en ese momento**: si activaste un entorno (`.venv\Scripts\Activate.ps1`), la versión de ese entorno; si no hay ninguno activo, la del `python` instalado por defecto en el PATH. |

Cómo funciona Python: `psmux/py-hook.ps1`, cargado desde el perfil de PowerShell, envuelve el prompt y guarda la versión en la opción de panel `@py` de psmux (`psmux set-option -p @py ...`). La barra solo muestra `#{@py}`, sin ejecutar nada. Solo llama a psmux cuando cambia el entorno activo, y la versión por defecto se consulta una vez por sesión.

Por qué es más seguro que la versión de Linux, que ejecuta `.venv/bin/python` de la carpeta actual:

| Riesgo | Mitigación |
|---|---|
| Un repositorio con un `.venv\Scripts\python.exe` malicioso | Nunca se ejecuta. La versión de un entorno activado se lee como texto de su `pyvenv.cfg`. |
| Un `node.cmd` plantado en la carpeta actual | `seg.ps1` resuelve los ejecutables solo desde el PATH, con ruta absoluta, y los lanza desde `%SystemRoot%`. |
| Un nombre de carpeta con `&`, `;`, `$` o `` ` `` inyectando comandos | Ninguna carpeta del proyecto se pasa como argumento de línea de comandos. |
| Texto del proyecto que inyecte estilos o comandos en la barra (`#[...]`, `#(...)`) | Todo valor se filtra a `[0-9A-Za-z.+_-]`, máximo 20 caracteres. |
| El hook alterando `$?` o `$LASTEXITCODE` que lee Starship | El hook corre después del prompt original y restaura `$LASTEXITCODE`. |

Límites que conviene conocer:

- Se siguen ejecutando `node`, `java` y `python` del PATH, es decir, programas que tú instalaste. Lo que ya no se ejecuta es nada que venga del proyecto.
- Python solo se actualiza al mostrarse un prompt. Si activas un entorno, el cambio aparece cuando vuelve el prompt.
- Si el panel no tiene el perfil cargado (por ejemplo `pwsh -NoProfile`), `@py` queda vacío.
- node y java lanzan un `pwsh` en cada refresco de la barra, por eso conviene un `status-interval` de 5 segundos o más. Python no lanza nada.
- Se probó dentro de un panel real de psmux: sin entorno, con entorno activado (con texto malicioso en `pyvenv.cfg`), al desactivarlo, y que `$LASTEXITCODE` se conserve. No se probó con la barra dibujada en una ventana conectada.

## Claude Code

- `claude/CLAUDE.md` es la variante de Windows del de Linux: `uv` igual, `nvm` y `npm` en lugar de `pnpm`, y sin SDKMAN.
- El output style `redaccion-limpia` es el mismo archivo que usa Linux. `install.ps1` lo activa en `~\.claude\settings.local.json` solo si ese archivo no existe.
- `settings.json` no se reemplaza en Windows, porque ahí suele haber ajustes propios del equipo (modelo, tema).

## Diferencias con Linux

- Las versiones de node, java y python en la barra de psmux son opcionales y usan un script que no ejecuta nada del proyecto (ver arriba). En Linux la barra ejecuta comandos en la carpeta actual, incluido `.venv/bin/python`.
- Sin SDKMAN: no existe en Windows. Java sale del PATH.
- Sin TPM ni plugins de tmux.
- Sin `pnpm`: Node se gestiona con nvm-windows.

## Seguridad

- `install.ps1` no descarga ni ejecuta scripts remotos. Revisa la lista de paquetes antes de correrlo.
- El perfil usa `Invoke-Expression` sobre la salida de `starship init` y `zoxide init`, que es el método documentado de ambos. Implica confiar en esos binarios.
- psmux es un proyecto joven y mucho menos probado que tmux. Revisa su repositorio antes de instalarlo en un equipo sensible.

## Problemas conocidos

| Síntoma | Causa y solución |
|---|---|
| Un comando recién instalado no se reconoce | PATH sin actualizar: abre una ventana nueva |
| Cuadros en lugar de iconos | Falta la fuente: usa `JetBrainsMono Nerd Font` en Windows Terminal |
| Error de `PredictionSource` | Estás en PowerShell 5.1: usa PowerShell 7 |
| `winget list` no muestra psmux | La instalación no terminó: repite `winget install marlocarlo.psmux` |
| `git clone` por SSH falla en Windows | Git pasa mal las rutas con `\`: usa `GIT_SSH_COMMAND` con barras `/` o un `~/.ssh/config` con `IdentityFile` |
