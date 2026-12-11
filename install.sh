#!/usr/bin/env bash
# Base de instalación para una terminal nueva: trae cada herramienta desde su
# fuente oficial y luego enlaza (symlink) las configuraciones de este repo.
# Idempotente: se puede re-ejecutar sin romper nada ya instalado.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '\033[1;36m==>\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$1"; }

# ---------------------------------------------------------------------------
# Paquetes base del sistema (apt)
# ---------------------------------------------------------------------------
install_apt_packages() {
  if ! command -v apt-get >/dev/null 2>&1; then
    warn "apt-get no disponible, omitiendo paquetes base del sistema"
    return
  fi
  local pkgs=(git curl zsh tmux neovim build-essential unzip fontconfig ripgrep fd-find ca-certificates)
  local missing=()
  for p in "${pkgs[@]}"; do
    dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p")
  done
  if [ "${#missing[@]}" -eq 0 ]; then
    log "Paquetes base ya instalados"
    return
  fi
  log "Instalando paquetes base: ${missing[*]}"
  sudo apt-get update -y
  sudo apt-get install -y "${missing[@]}"
}

# ---------------------------------------------------------------------------
# Shell: oh-my-zsh + plugins (fuentes oficiales en GitHub)
# ---------------------------------------------------------------------------
install_oh_my_zsh() {
  if [ -d "$HOME/.oh-my-zsh" ]; then
    log "oh-my-zsh ya instalado"
    return
  fi
  log "Instalando oh-my-zsh (fuente oficial)"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    "" --unattended
}

install_zsh_plugins() {
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  if [ ! -d "$custom/plugins/zsh-autosuggestions" ]; then
    log "Clonando zsh-autosuggestions"
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
      "$custom/plugins/zsh-autosuggestions"
  else
    log "zsh-autosuggestions ya instalado"
  fi
  if [ ! -d "$custom/plugins/zsh-syntax-highlighting" ]; then
    log "Clonando zsh-syntax-highlighting"
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
      "$custom/plugins/zsh-syntax-highlighting"
  else
    log "zsh-syntax-highlighting ya instalado"
  fi
}

# ---------------------------------------------------------------------------
# Herramientas de desarrollo (instaladores oficiales de cada proyecto)
# ---------------------------------------------------------------------------
install_uv() {
  if command -v uv >/dev/null 2>&1; then
    log "uv ya instalado"
    return
  fi
  log "Instalando uv (fuente oficial astral.sh)"
  curl -LsSf https://astral.sh/uv/install.sh | sh
}

install_pnpm() {
  if command -v pnpm >/dev/null 2>&1; then
    log "pnpm ya instalado"
  else
    log "Instalando pnpm (fuente oficial get.pnpm.io)"
    curl -fsSL https://get.pnpm.io/install.sh | sh -
  fi
  export PNPM_HOME="$HOME/.local/share/pnpm"
  case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME:$PATH" ;;
  esac
  if ! command -v node >/dev/null 2>&1; then
    log "Instalando Node LTS via pnpm env"
    pnpm env use --global lts
  fi
}

install_sdkman() {
  if [ -d "$HOME/.sdkman" ]; then
    log "sdkman ya instalado"
    return
  fi
  log "Instalando sdkman (fuente oficial sdkman.io)"
  curl -s "https://get.sdkman.io" | bash
}

install_claude_code() {
  if command -v claude >/dev/null 2>&1; then
    log "Claude Code ya instalado"
    return
  fi
  log "Instalando Claude Code (fuente oficial claude.ai)"
  curl -fsSL https://claude.ai/install.sh | bash
}

install_tpm() {
  if [ -d "$HOME/.tmux/plugins/tpm" ]; then
    log "tmux plugin manager ya instalado"
    return
  fi
  log "Clonando tmux plugin manager (TPM)"
  git clone --depth=1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
}

# ---------------------------------------------------------------------------
# Enlazar (symlink) las configuraciones versionadas en este repo
# ---------------------------------------------------------------------------
link_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
    return 0
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    warn "Respaldo: $dest -> $backup"
  fi
  ln -s "$src" "$dest"
  log "Enlazado: $dest -> $src"
}

link_dotfiles() {
  link_file "$REPO_DIR/zsh/zshrc" "$HOME/.zshrc"
  link_file "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
  link_file "$REPO_DIR/nvim/init.lua" "$HOME/.config/nvim/init.lua"
  link_file "$REPO_DIR/nvim/lazy-lock.json" "$HOME/.config/nvim/lazy-lock.json"
  link_file "$REPO_DIR/git/gitconfig" "$HOME/.gitconfig"
  link_file "$REPO_DIR/git/gitignore_global" "$HOME/.config/git/ignore"
  link_file "$REPO_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
  link_file "$REPO_DIR/claude/settings.json" "$HOME/.claude/settings.json"
  link_file "$REPO_DIR/claude/output-styles/redaccion-limpia.md" "$HOME/.claude/output-styles/redaccion-limpia.md"
}

activate_claude_output_style() {
  local f="$HOME/.claude/settings.local.json"
  if [ -f "$f" ]; then
    log "settings.local.json ya existe, no se modifica"
    return
  fi
  log "Activando output style redaccion-limpia en settings.local.json"
  printf '{\n  "outputStyle": "redaccion-limpia"\n}\n' > "$f"
}

set_default_shell() {
  local zsh_path
  zsh_path="$(command -v zsh)"
  if [ "${SHELL:-}" = "$zsh_path" ]; then
    log "zsh ya es el shell por defecto"
    return
  fi
  log "Cambiando shell por defecto a zsh"
  chsh -s "$zsh_path" "$USER" || warn "No se pudo cambiar el shell automáticamente, ejecuta: chsh -s $zsh_path"
}

main() {
  install_apt_packages
  install_oh_my_zsh
  install_zsh_plugins
  install_uv
  install_pnpm
  install_sdkman
  install_claude_code
  install_tpm
  link_dotfiles
  activate_claude_output_style
  set_default_shell
  log "Listo. Abre una terminal nueva (o corre 'exec zsh') y en tmux presiona prefix + I para instalar los plugins de TPM."
}

main "$@"
