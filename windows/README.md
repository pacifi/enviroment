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
windows/psmux/psmux-versions.conf, seg.ps1           -> opcionales, ver "Versiones de node, java y python"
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

Una vez activado se conserva en las siguientes ejecuciones de `install.ps1`. Muestra `node -v`, la versión de `java` del PATH y la de Python.

Por qué es más seguro que la versión de Linux, que ejecuta `.venv/bin/python` de la carpeta actual:

| Riesgo | Mitigación en `psmux/seg.ps1` |
|---|---|
| Un repositorio con un `.venv\Scripts\python.exe` malicioso | Nunca se ejecuta. La versión del proyecto se lee como texto de `.venv\pyvenv.cfg` o `.python-version`. |
| Un `node.cmd` o `python.cmd` plantado en la carpeta actual | Los ejecutables se resuelven solo desde el PATH, con ruta absoluta, y se lanzan desde `%SystemRoot%`. |
| Un nombre de carpeta con `&`, `;`, `$` o `` ` `` inyectando comandos | La carpeta del panel no se pasa como argumento de línea de comandos. El script se la pide a psmux y la trata solo como dato. |
| Texto del proyecto que inyecte estilos o comandos en la barra (`#[...]`, `#(...)`) | La salida se filtra a `[0-9A-Za-z.+_-]`, máximo 20 caracteres. |

Límites que conviene conocer:

- Se siguen ejecutando `node`, `java` y `python` del PATH, es decir, programas que tú instalaste. Lo que ya no se ejecuta es nada que venga del proyecto.
- La detección de la versión del proyecto es de mejor esfuerzo: si psmux no devuelve la carpeta del panel correcto, la barra muestra la versión global de Python.
- Cada refresco de la barra lanza un `pwsh`, por eso conviene un `status-interval` de 5 segundos o más.
- Se probó el script contra una carpeta con `&` en el nombre, un `pyvenv.cfg` con texto malicioso y un `node.cmd` plantado. No se ejecutó nada y el texto quedó filtrado. No se probó con una barra real conectada.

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
