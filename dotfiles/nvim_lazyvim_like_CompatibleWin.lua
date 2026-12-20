-- Windows (winget install -e --source winget): Neovim.Neovim Git.Git BurntSushi.ripgrep.MSVC sharkdp.fd
--   tree-sitter.tree-sitter-cli JesseDuffield.lazygit sxyazi.yazi cURL.cURL GnuWin32.Tar
--   BrechtSanders.WinLibs.POSIX.UCRT OpenJS.NodeJS.LTS GoLang.Go
--   LSP 与 prettier 由 Mason 自动安装，无需手动装。
-- NixOS: neovim git ripgrep fd tree-sitter lazygit yazi curl gnutar gcc go prettier
--   lua-language-server bash-language-server typescript-language-server vscode-langservers-extracted
--   rust-analyzer gopls zls nimlangserver ols yaml-language-server taplo pyright ruff marksman nixd

local win = vim.fn.has("win32") == 1
local servers, mason = {}, {}
for _, name in ipairs({
  "lua_ls", "bashls", "ts_ls", "jsonls", "rust_analyzer", "gopls", "zls", "nim_langserver",
  "ols", "yamlls", "taplo", "pyright", "ruff", "marksman",
}) do
  servers[name] = { mason = win }
  if win then
    mason[#mason + 1] = name
  end
end
if not win then
  servers.nixd = { mason = false }
end

vim.filetype.add({ extension = { json5 = "json5" } })

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.api.nvim_create_autocmd("User", {
  pattern = "LazyVimAutocmds",
  once = true,
  callback = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
      command = "setlocal nospell",
    })
  end,
})

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    lazyrepo,
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit...", "MoreMsg" },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { "neovim/nvim-lspconfig", opts = { servers = servers, inlay_hints = { exclude = { "vue", "nim" } } } },
    {
      "saghen/blink.cmp",
      opts = function(_, opts)
        opts.enabled = function()
          return vim.bo.filetype ~= "markdown"
        end
        opts.sources = opts.sources or {}
        opts.sources.default = { "lsp" }
      end,
    },
    {
      "MeanderingProgrammer/render-markdown.nvim",
      opts = {
        code = {
          sign = false,
          width = "block",
          right_pad = 1,
        },
        heading = {
          sign = false,
          icons = {},
        },
        checkbox = {
          enabled = false,
        },
      },
      ft = { "markdown", "norg", "rmd", "org", "codecompanion" },
      config = function(_, opts)
        require("render-markdown").setup(opts)
        Snacks.toggle({
          name = "Render Markdown",
          get = require("render-markdown").get,
          set = require("render-markdown").set,
        }):map("<leader>um")
      end,
    },
    { "mason-org/mason.nvim", opts = { PATH = "append", ensure_installed = win and { "prettier" } or {} } },
    { "mason-org/mason-lspconfig.nvim", opts = { ensure_installed = mason } },
    {
      "stevearc/conform.nvim",
      opts = {
        formatters_by_ft = { json5 = { "prettier_json5", lsp_format = "never" } },
        formatters = {
          prettier_json5 = {
            inherit = "prettier",
            options = { ft_parsers = { json5 = "json5" } },
            append_args = { "--print-width", "180" },
          },
        },
      },
    },
    { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "go", "json5", "nim", "odin", "rust", "zig" } } },
    {
      "mikavilpas/yazi.nvim",
      event = "VeryLazy",
      keys = {
        { "<leader>fy", "<cmd>Yazi<cr>", mode = { "n", "x" }, desc = "Open Yazi at the current file" },
        { "<leader>fY", "<cmd>Yazi cwd<cr>", desc = "Open Yazi in the current working directory" },
      },
      opts = function()
        local editor
        return {
          open_for_directories = false,
          hooks = {
            before_opening_window = function()
              editor = vim.env.EDITOR
              vim.env.EDITOR = "nvim"
            end,
            yazi_opened = function()
              vim.env.EDITOR = editor
            end,
          },
        }
      end,
    },
  },
  defaults = {
    lazy = false,
    version = false,
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = true, notify = false },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
