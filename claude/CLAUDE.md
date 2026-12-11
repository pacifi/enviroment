## Gestión de paquetes y entornos

- **Python (`uv`):** Usa siempre `uv` para crear entornos, instalar dependencias y ejecutar comandos (`uv add <paquete>`, `uv pip install ...`, `uv run <comando>`). No uses `pip` ni `python -m pip` directamente salvo que el proyecto lo exija explícitamente.
  - **Creación de entornos:** Al crear un nuevo entorno virtual (`.venv`), usa por defecto la última versión estable de Python instalada mediante `uv` (`uv python install` y `uv venv --python <ultima_estable>`), salvo que el proyecto especifique otra versión en `.python-version` o `pyproject.toml`.
- **Node / JavaScript (`pnpm`):** Usa siempre `pnpm` para instalar dependencias y ejecutar scripts (`pnpm add <paquete>`, `pnpm install`, `pnpm run <script>`). Solo usa `npm` si el proyecto usa exclusivamente `npm` (`package-lock.json` sin `pnpm-lock.yaml`).
