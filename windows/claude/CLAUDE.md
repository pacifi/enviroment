## Gestión de paquetes y entornos (Windows)

- **Shell:** PowerShell 7 (`pwsh`), no Windows PowerShell 5.1. Usa sintaxis de PowerShell, no de bash (`$env:VAR`, `Get-ChildItem`, rutas con `\`).
- **Python (`uv`):** Usa siempre `uv` para crear entornos, instalar dependencias y ejecutar comandos (`uv add <paquete>`, `uv pip install ...`, `uv run <comando>`). No uses `pip` ni `python -m pip` directamente salvo que el proyecto lo exija explícitamente.
  - **Creación de entornos:** Al crear un nuevo entorno virtual (`.venv`), usa por defecto la última versión estable de Python instalada mediante `uv` (`uv python install` y `uv venv --python <ultima_estable>`), salvo que el proyecto especifique otra versión en `.python-version` o `pyproject.toml`.
- **Node / JavaScript (`nvm` + `npm`):** Las versiones de Node se gestionan con nvm-windows (`nvm list`, `nvm install <version>`, `nvm use <version>`). Usa `npm` para instalar dependencias y ejecutar scripts. En este equipo no hay `pnpm`: no lo uses ni lo sugieras, salvo que el proyecto tenga `pnpm-lock.yaml` y me avises antes de instalarlo.
- **Java:** Usa el `java` del PATH. SDKMAN no existe en Windows.
- **Programas del sistema:** Instálalos con `winget` y avísame antes de cambiar el PATH o instalar algo global.
