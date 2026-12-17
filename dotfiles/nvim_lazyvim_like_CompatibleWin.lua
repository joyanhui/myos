-- winget install -e --source winget Neovim.Neovim Git.Git BurntSushi.ripgrep.MSVC sharkdp.fd tree-sitter.tree-sitter-cli JesseDuffield.lazygit LLVM.LLVM cURL.cURL

local win = vim.fn.has("win32") == 1
local missing, servers, mason = {}, {}, {}
local function has(cmd)
  return vim.fn.executable(cmd) == 1
end

local cc = has(win and "cl" or "cc")
if not (cc or vim.env.CC) then
  vim.env.CC = has("gcc") and "gcc" or (not win and has("clang") and "clang" or nil)
end

for _, dep in ipairs({
  { vim.fn.has("nvim-0.11.3") == 1 and jit ~= nil, "Neovim.Neovim", "neovim" },
  { has("git"), "Git.Git", "git" },
  { has("rg"), "BurntSushi.ripgrep.MSVC", "ripgrep" },
  { has("fd") or (not win and has("fdfind")), "sharkdp.fd", "fd" },
  { has("tree-sitter"), "tree-sitter.tree-sitter-cli", "tree-sitter" },
  { has("lazygit"), "JesseDuffield.lazygit", "lazygit" },
  { has("yazi"), "sxyazi.yazi", "yazi" },
  { has("curl"), "cURL.cURL", "curl" },
  { has("tar"), "GnuWin32.Tar", "gnutar" },
  { cc or vim.env.CC ~= nil, "BrechtSanders.WinLibs.POSIX.UCRT", "gcc" },
  { not win or (has("node") and has("npm")), "OpenJS.NodeJS.LTS" },
  { has("go"), "GoLang.Go", "go" },
}) do
  local available, winget, nix = unpack(dep)
  if not available then
    missing[#missing + 1] = win and winget or nix
  end
end

local lsps = {
  { "lua_ls", "lua-language-server" },
  { "bashls", "bash-language-server" },
  { "ts_ls", "typescript-language-server" },
  { "jsonls", "vscode-json-language-server", "vscode-langservers-extracted" },
  { "rust_analyzer", "rust-analyzer" },
  { "gopls", "gopls" },
  { "zls", "zls" },
  { "nim_langserver", "nimlangserver" },
  { "ols", "ols" },
  { "yamlls", "yaml-language-server" },
  { "taplo", "taplo" },
  { "pyright", "pyright-langserver", "pyright" },
  { "ruff", "ruff" },
  { "marksman", "marksman" },
}
if not win then
  lsps[#lsps + 1] = { "nixd", "nixd" }
end
for _, lsp in ipairs(lsps) do
  local name, cmd, nix = unpack(lsp)
  local unavailable = not has(cmd)
  servers[name] = { mason = win and unavailable }
  if unavailable then
    table.insert(win and mason or missing, win and name or nix or cmd)
  end
end
servers.jsonls.filetypes = { "json", "jsonc" }

if #missing > 0 then
  local prefix = win and "winget install --exact --source winget " or "Missing NixOS packages: "
  local message = prefix .. table.concat(missing, " ")
  if #vim.api.nvim_list_uis() == 0 then
    io.stderr:write(message .. "\n")
    vim.cmd.cquit()
  elseif vim.fn.confirm(message .. "\nStart Neovim anyway?", "&Yes\n&No", 2) ~= 1 then
    vim.cmd.cquit()
  end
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
