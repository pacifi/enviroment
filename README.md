# enviroment

Base de instalación para una terminal nueva. `install.sh` trae cada
herramienta desde su fuente oficial y enlaza (symlink) las configuraciones
de este repo sobre `$HOME`, para no repetir la configuración manual en cada
máquina.

## Uso en una máquina nueva

```sh
git clone git@github.com:pacifi/enviroment.git ~/projects/enviroment
cd ~/projects/enviroment
./install.sh
```

El script es idempotente: se puede volver a correr después de un cambio sin
duplicar instalaciones ni romper lo que ya existe (lo existente se respalda
con sufijo `.bak.<fecha>` antes de enlazar).

## Qué instala y de dónde

| Herramienta | Fuente oficial |
|---|---|
| git, curl, zsh, tmux, neovim, build-essential, etc. | `apt` (Ubuntu/Debian) |
| oh-my-zsh | `raw.githubusercontent.com/ohmyzsh/ohmyzsh` |
| zsh-autosuggestions, zsh-syntax-highlighting | `github.com/zsh-users` |
| uv | `astral.sh/uv/install.sh` |
| pnpm (+ Node vía `pnpm env use --global lts`) | `get.pnpm.io/install.sh` |
| sdkman | `get.sdkman.io` |
| Claude Code CLI | `claude.ai/install.sh` |
| tmux plugin manager (TPM) | `github.com/tmux-plugins/tpm` |

Después de instalar, en tmux: `prefix + I` instala los plugins declarados
en `tmux/tmux.conf` (tmux-sensible, tmux-yank).

## Estructura

```
zsh/zshrc                          -> ~/.zshrc
tmux/tmux.conf                     -> ~/.tmux.conf
nvim/init.lua                      -> ~/.config/nvim/init.lua
nvim/lazy-lock.json                -> ~/.config/nvim/lazy-lock.json
git/gitconfig                      -> ~/.gitconfig
git/gitignore_global                -> ~/.config/git/ignore
claude/CLAUDE.md                   -> ~/.claude/CLAUDE.md
claude/settings.json               -> ~/.claude/settings.json
claude/output-styles/redaccion-limpia.md -> ~/.claude/output-styles/redaccion-limpia.md
```

`~/.claude/settings.local.json` **no** se versiona a propósito: es la
convención de Claude Code para overrides por máquina. `install.sh` lo crea
solo si no existe todavía, activando ahí el output style `redaccion-limpia`.

## Windows

La configuración equivalente para Windows (PowerShell 7, Starship, psmux y Claude Code) está en [`windows/`](windows/README.md).

## Notas

- `sdkman` queda instalado pero sin ningún JDK: corre `sdk install java` con
  la versión que necesites en cada máquina (los candidates no se versionan,
  pesan demasiado).
- Si `apt-get` necesita contraseña de `sudo` y la sesión no es interactiva,
  esa parte se salta con una advertencia; corre el script a mano en ese caso.
- Editor por defecto: `nvim` (`$EDITOR`, `$VISUAL` y `git config core.editor`).
