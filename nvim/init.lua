-- ===================================================================
-- 1. OPCIONES BASE
-- ===================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.termguicolors = true
opt.cursorline = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 8
opt.signcolumn = "yes"
opt.updatetime = 250

-- ===================================================================
-- 2. ATAJOS DE TECLADO (Líder: Espacio)
-- ===================================================================
local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Guardar archivo" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Cerrar ventana" })
map("n", "<leader>x", "<cmd>wq<cr>", { desc = "Guardar y salir" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Limpiar búsqueda" })

-- División de pantallas (Splits)
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Dividir vertical" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Dividir horizontal" })
map("n", "<leader>se", "<C-w>=", { desc = "Igualar paneles" })
map("n", "<leader>sx", "<cmd>close<cr>", { desc = "Cerrar panel" })

-- Buffers (pestañas superiores)
map("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Siguiente buffer" })
map("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Buffer anterior" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Cerrar buffer" })

-- Mover bloques de líneas en modo visual
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Mover línea abajo" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Mover línea arriba" })

-- Diagnósticos y formateo
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Panel de diagnósticos" })
map("n", "<leader>cf", function()
  require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "Formatear código" })

-- Atajos LSP (se activan al abrir código con servidor de lenguaje)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local opts = { buffer = ev.buf }
    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "K", vim.lsp.buf.hover, opts)
    map("n", "<leader>rn", vim.lsp.buf.rename, opts)
    map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  end,
})

-- ===================================================================
-- 3. GESTOR DE PLUGINS (lazy.nvim)
-- ===================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Tema visual Dracula
  {
    "Mofiqul/dracula.nvim",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("dracula")
    end,
  },

  -- Barra inferior de estado (Powerline / Nerd Font)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          theme = "dracula",
          component_separators = { left = "\u{e0b1}", right = "\u{e0b3}" },
          section_separators = { left = "\u{e0b0}", right = "\u{e0b2}" },
        },
      })
    end,
  },

  -- Pestañas superiores de archivos abiertos
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("bufferline").setup({
        options = {
          separator_style = "thin",
        },
      })
    end,
  },

  -- Explorador lateral de archivos (<leader>e)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Explorador de archivos" },
    },
  },

  -- Buscador rápido de archivos y texto (<leader>ff / <leader>fg / <leader>fb)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Buscar archivos" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Buscar texto" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buscar buffers" },
    },
  },

  -- Treesitter (Resaltado de sintaxis para SysAdmin, Web, Python, Java y PHP)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
        ensure_installed = {
          "lua", "bash", "dockerfile", "nginx", "yaml", "json", "toml", "sql",
          "python", "javascript", "typescript", "tsx", "html", "css", "scss",
          "php", "java",
        },
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },

  -- Mason + LSPConfig (Servidores de lenguaje para todo el stack)
  {
    "williamboman/mason.nvim",
    config = true,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
    config = function()
      local servers = {
        -- SysAdmin / Infraestructura
        "bashls",
        "dockerls",
        "docker_compose_language_service",
        "yamlls",
        -- Python (Django / FastAPI)
        "pyright",
        "ruff",
        -- JavaScript / TypeScript / Angular
        "vtsls",
        "angularls",
        "html",
        "cssls",
        -- PHP
        "intelephense",
        -- Java (usa el JDK activo de SDKMAN!)
        "jdtls",
      }
      require("mason-lspconfig").setup({
        ensure_installed = servers,
        handlers = {
          function(server_name)
            local capabilities = require("blink.cmp").get_lsp_capabilities()
            require("lspconfig")[server_name].setup({
              capabilities = capabilities,
            })
          end,
        },
      })
    end,
  },

  -- Autocompletado rápido (blink.cmp)
  {
    "saghen/blink.cmp",
    version = "*",
    opts = {
      keymap = { preset = "default" },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
    },
  },

  -- Formateo automático (<leader>cf)
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        python = { "ruff_format" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        sh = { "shfmt" },
      },
    },
  },

  -- Panel de errores y advertencias (<leader>xx)
  {
    "folke/trouble.nvim",
    opts = {},
  },

  -- Indicadores de Git en el margen
  {
    "lewis6991/gitsigns.nvim",
    config = true,
  },

  -- Navegación sin fricción entre paneles de Neovim y tmux
  {
    "christoomey/vim-tmux-navigator",
    keys = {
      { "<C-h>", "<cmd>TmuxNavigateLeft<cr>" },
      { "<C-j>", "<cmd>TmuxNavigateDown<cr>" },
      { "<C-k>", "<cmd>TmuxNavigateUp<cr>" },
      { "<C-l>", "<cmd>TmuxNavigateRight<cr>" },
    },
  },
})
