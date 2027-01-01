-- nvim_init_zero_plus.lua
-- Simple single-file IDE config for Neovim >= 0.12, no third-party plugins.
--
-- keys:
--   gd / gD / gr / K / <leader>ca / <leader>cr / <leader>cf   lsp: definition, declaration, references, hover, action, rename, format
--   [d / ]d / <leader>dd / <leader>dq                          diagnostics
--   <leader>sg / <leader>sr / <leader>sF                       grep project, replace project, replace buffer

vim.o.loadplugins = false
vim.cmd("packadd matchit")
vim.cmd("runtime plugin/editorconfig.lua")
vim.cmd("runtime plugin/osc52.lua")
vim.cmd("runtime plugin/man.lua")
vim.cmd("runtime plugin/shada.lua")

local api = vim.api
local fn = vim.fn
local win = fn.has("win32") == 1

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.autoformat = true
vim.g.markdown_recommended_style = 0
vim.filetype.add({ extension = { json5 = "json5", tel = "netlist", tle = "netlist" } })

local function notify(msg)
  vim.notify(tostring(msg), vim.log.levels.INFO, { title = "nvim_init_zero_plus" })
end

local function notify_missing(tool, feature)
  vim.notify(("未安装 %s，%s不可用"):format(tool, feature), vim.log.levels.WARN, { title = "nvim_init_zero_plus" })
  return false
end

local function has_tool(tool, feature)
  if fn.executable(tool) == 1 then
    return true
  end
  return notify_missing(tool, feature)
end

local map = function(mode, lhs, rhs, opts)
  opts = opts or {}
  vim.keymap.set(mode, lhs, rhs, opts)
end

local group = api.nvim_create_augroup("NzpCore", { clear = true })

local function root_dir()
  return vim.fs.root(0, { ".git" }) or fn.getcwd()
end

vim.o.autowrite = true
vim.o.completeopt = "menu,menuone,noselect,popup,fuzzy"
vim.o.conceallevel = 2
vim.o.confirm = true
vim.o.cursorline = true
vim.o.expandtab = true
vim.o.fillchars = "foldopen:,foldclose:,fold: ,foldsep: ,diff:╱,eob: "
vim.o.foldlevel = 99
vim.o.foldmethod = "indent"
vim.o.foldtext = ""
vim.o.formatoptions = "jcroqlnt"
vim.o.grepformat = "%f:%l:%c:%m"
if fn.executable("rg") == 1 then
  vim.o.grepprg = "rg --vimgrep --no-heading --smart-case --no-messages"
end
vim.o.hidden = true
vim.o.ignorecase = true
vim.o.inccommand = "nosplit"
vim.o.jumpoptions = "view"
vim.o.laststatus = 3
vim.o.linebreak = true
vim.o.list = true
vim.o.listchars = "tab:» ,trail:·,nbsp:␣"
vim.o.mouse = "a"
vim.o.number = true
vim.o.pumblend = 10
vim.o.pumheight = 10
vim.o.relativenumber = true
vim.o.ruler = false
vim.o.scrolloff = 4
vim.o.sessionoptions = "buffers,curdir,tabpages,winsize,help,globals,skiprtp,folds"
vim.o.shiftround = true
vim.o.shiftwidth = 2
vim.o.shortmess = vim.o.shortmess .. "WIcC"
vim.o.showmode = false
vim.o.showtabline = 2
vim.o.sidescrolloff = 8
vim.o.signcolumn = "yes"
vim.o.smartcase = true
vim.o.smartindent = true
vim.o.smoothscroll = true
vim.o.spell = false
vim.o.splitbelow = true
vim.o.splitkeep = "screen"
vim.o.splitright = true
vim.o.tabstop = 2
vim.o.termguicolors = true
vim.o.timeoutlen = 1000
vim.o.undofile = true
vim.o.undodir = fn.stdpath("state") .. "/undo"
fn.mkdir(vim.o.undodir, "p")
vim.o.undolevels = 10000
vim.o.updatetime = 200
vim.o.virtualedit = "block"
vim.o.wildmode = "longest:full,full"
vim.o.wildoptions = "pum,fuzzy"
vim.o.winminwidth = 5
vim.o.wrap = false
local palette = {
  base = "#1e1e2e", mantle = "#181825", crust = "#11111b", text = "#cdd6f4",
  subtext = "#a6adc8", overlay = "#6c7086", surface = "#313244", surface1 = "#45475a",
  blue = "#89b4fa", lavender = "#b4befe", sapphire = "#74c7ec", sky = "#89dceb",
  teal = "#94e2d5", green = "#a6e3a1", yellow = "#f9e2af", peach = "#fab387",
  maroon = "#eba0ac", red = "#f38ba8", mauve = "#cba6f7", pink = "#f5c2e7",
  flamingo = "#f2cdcd", rosewater = "#f5e0dc",
}
local function hl(group, opts)
  api.nvim_set_hl(0, group, opts)
end
hl("Normal", { bg = palette.base, fg = palette.text })
hl("NormalNC", { bg = palette.base, fg = palette.text })
hl("NormalFloat", { bg = palette.mantle, fg = palette.text })
hl("FloatBorder", { bg = palette.mantle, fg = palette.blue })
hl("FloatTitle", { bg = palette.mantle, fg = palette.blue, bold = true })
hl("SignColumn", { bg = palette.base })
hl("LineNr", { bg = palette.base, fg = palette.surface1 })
hl("CursorLineNr", { bg = palette.surface, fg = palette.lavender, bold = true })
hl("CursorLine", { bg = palette.surface })
hl("CursorColumn", { bg = palette.surface })
hl("ColorColumn", { bg = palette.surface })
hl("Visual", { bg = palette.surface1 })
hl("Search", { bg = palette.yellow, fg = palette.crust })
hl("IncSearch", { bg = palette.peach, fg = palette.crust })
hl("CurSearch", { bg = palette.peach, fg = palette.crust })
hl("MatchParen", { bg = palette.surface1, fg = palette.peach, bold = true })
hl("StatusLine", { bg = palette.mantle, fg = palette.text })
hl("StatusLineNC", { bg = palette.mantle, fg = palette.overlay })
hl("TabLine", { bg = palette.mantle, fg = palette.subtext })
hl("TabLineSel", { bg = palette.surface, fg = palette.text, bold = true })
hl("TabLineFill", { bg = palette.crust })
hl("WinSeparator", { fg = palette.surface1 })
hl("VertSplit", { fg = palette.surface1 })
hl("Pmenu", { bg = palette.mantle, fg = palette.text })
hl("PmenuSel", { bg = palette.surface, fg = palette.text, bold = true })
hl("PmenuSbar", { bg = palette.surface })
hl("PmenuThumb", { bg = palette.surface1 })
hl("WildMenu", { bg = palette.surface, fg = palette.text })
hl("Folded", { bg = palette.surface, fg = palette.subtext })
hl("NonText", { fg = palette.surface1 })
hl("SpecialKey", { fg = palette.surface1 })
hl("Directory", { fg = palette.blue, bold = true })
hl("Title", { fg = palette.blue, bold = true })
hl("Question", { fg = palette.green })
hl("MoreMsg", { fg = palette.green })
hl("WarningMsg", { fg = palette.yellow })
hl("ErrorMsg", { fg = palette.red, bold = true })
hl("Comment", { fg = palette.overlay, italic = true })
hl("String", { fg = palette.green })
hl("Character", { fg = palette.green })
hl("Number", { fg = palette.peach })
hl("Boolean", { fg = palette.peach })
hl("Float", { fg = palette.peach })
hl("Constant", { fg = palette.peach })
hl("Identifier", { fg = palette.text })
hl("Function", { fg = palette.blue })
hl("Statement", { fg = palette.mauve })
hl("Keyword", { fg = palette.mauve })
hl("Conditional", { fg = palette.mauve })
hl("Repeat", { fg = palette.mauve })
hl("Label", { fg = palette.sapphire })
hl("Operator", { fg = palette.sky })
hl("PreProc", { fg = palette.pink })
hl("Include", { fg = palette.mauve })
hl("Type", { fg = palette.yellow })
hl("StorageClass", { fg = palette.yellow })
hl("Structure", { fg = palette.yellow })
hl("Typedef", { fg = palette.yellow })
hl("Special", { fg = palette.pink })
hl("Delimiter", { fg = palette.subtext })
hl("Todo", { bg = palette.yellow, fg = palette.crust, bold = true })
hl("Underlined", { fg = palette.blue, underline = true })
hl("DiagnosticError", { fg = palette.red })
hl("DiagnosticWarn", { fg = palette.yellow })
hl("DiagnosticInfo", { fg = palette.sapphire })
hl("DiagnosticHint", { fg = palette.teal })
hl("DiagnosticUnderlineError", { undercurl = true, sp = palette.red })
hl("DiagnosticUnderlineWarn", { undercurl = true, sp = palette.yellow })
hl("DiagnosticUnderlineInfo", { undercurl = true, sp = palette.sapphire })
hl("DiagnosticUnderlineHint", { undercurl = true, sp = palette.teal })
hl("DiffAdd", { bg = "#2a3a2e", fg = palette.green })
hl("DiffChange", { bg = "#2e2a3a", fg = palette.yellow })
hl("DiffDelete", { bg = "#3a2a32", fg = palette.red })
hl("DiffText", { bg = "#3a3550", fg = palette.text, bold = true })
hl("@variable", { fg = palette.text })
hl("@variable.parameter", { fg = palette.maroon, italic = true })
hl("@variable.member", { fg = palette.lavender })
hl("@property", { fg = palette.lavender })
hl("@function", { fg = palette.blue })
hl("@function.call", { fg = palette.blue })
hl("@function.builtin", { fg = palette.peach })
hl("@keyword", { fg = palette.mauve })
hl("@keyword.operator", { fg = palette.mauve })
hl("@string", { fg = palette.green })
hl("@number", { fg = palette.peach })
hl("@boolean", { fg = palette.peach })
hl("@constant", { fg = palette.peach })
hl("@constant.builtin", { fg = palette.peach })
hl("@type", { fg = palette.yellow })
hl("@type.builtin", { fg = palette.yellow })
hl("@operator", { fg = palette.sky })
hl("@punctuation.bracket", { fg = palette.subtext })
hl("@punctuation.delimiter", { fg = palette.subtext })
hl("@comment", { fg = palette.overlay, italic = true })
hl("@tag", { fg = palette.mauve })
hl("@tag.attribute", { fg = palette.lavender, italic = true })
hl("@markup.heading", { fg = palette.blue, bold = true })
hl("@markup.link", { fg = palette.blue, underline = true })
hl("@markup.raw", { fg = palette.green })
hl("NzpFloat", { bg = palette.mantle, fg = palette.text })
hl("NzpFloatBorder", { bg = palette.mantle, fg = palette.blue })
hl("NzpFloatTitle", { bg = palette.mantle, fg = palette.blue, bold = true })
hl("NzpFloatSelection", { bg = palette.surface, fg = palette.text, bold = true })
hl("NzpFloatPrompt", { bg = palette.mantle, fg = palette.blue, bold = true })
hl("NzpTreeDir", { fg = palette.blue, bold = true })
hl("NzpTreeFile", { fg = palette.text })
hl("NzpTreeRoot", { fg = palette.mauve, bold = true })

if vim.env.SSH_CONNECTION then
  vim.o.clipboard = ""
else
  local providers = { "wl-copy", "xclip", "xsel", "pbcopy", "clip.exe", "win32yank.exe" }
  local has_clipboard = fn.has("clipboard") == 1
  for _, provider in ipairs(providers) do
    if fn.executable(provider) == 1 then
      has_clipboard = true
    end
  end
  if has_clipboard then
    vim.o.clipboard = "unnamedplus"
  end
end

function _G.NzpStatusline()
  local name = api.nvim_buf_get_name(0)
  name = name == "" and "[No Name]" or fn.fnamemodify(name, ":~:.")
  name = name:gsub("%%", "%%%%")
  local modified = vim.bo.modified and " [+]" or ""
  local readonly = vim.bo.readonly and " [RO]" or ""
  local counts = vim.diagnostic.count(0)
  local errors = counts[vim.diagnostic.severity.ERROR] or 0
  local warnings = counts[vim.diagnostic.severity.WARN] or 0
  local diagnostics = ""
  if errors > 0 then
    diagnostics = diagnostics .. " E:" .. errors
  end
  if warnings > 0 then
    diagnostics = diagnostics .. " W:" .. warnings
  end
  local filetype = vim.bo.filetype == "" and "" or " " .. vim.bo.filetype
  return (" %s%s%s%s%s %%= %d:%d  %d%%%% "):format(name, modified, readonly, diagnostics, filetype, fn.line("."), fn.col("."), math.floor(fn.line(".") * 100 / math.max(fn.line("$"), 1)))
end
vim.o.statusline = "%!v:lua.NzpStatusline()"

local buffer_order = {}
local pinned_buffers = {}
local function ordered_buffers()
  local listed = {}
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      listed[buf] = true
    end
  end
  local order = {}
  for _, buf in ipairs(buffer_order) do
    if listed[buf] then
      order[#order + 1] = buf
      listed[buf] = nil
    end
  end
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if listed[buf] then
      order[#order + 1] = buf
    end
  end
  buffer_order = order
  local result = {}
  for _, buf in ipairs(order) do
    if pinned_buffers[buf] then
      result[#result + 1] = buf
    end
  end
  for _, buf in ipairs(order) do
    if not pinned_buffers[buf] then
      result[#result + 1] = buf
    end
  end
  return result
end

function _G.NzpBufferClick(buf, _, button)
  if not api.nvim_buf_is_valid(buf) then
    return
  end
  if button == "m" then
    _G.NzpBufferCloseClick(buf)
  elseif button == "l" then
    if vim.bo[api.nvim_get_current_buf()].filetype == "nzp-tree" then
      vim.cmd("wincmd p")
    end
    api.nvim_set_current_buf(buf)
  end
end

function _G.NzpBufferCloseClick(buf)
  if not api.nvim_buf_is_valid(buf) then
    return
  end
  if buf == api.nvim_get_current_buf() then
    vim.cmd("bprevious")
    if api.nvim_get_current_buf() == buf then
      vim.cmd("enew")
    end
  end
  pcall(api.nvim_buf_delete, buf, {})
end

function _G.NzpTabline()
  local parts = {}
  for _, buf in ipairs(ordered_buffers()) do
    local name = api.nvim_buf_get_name(buf)
    name = name == "" and "[No Name]" or fn.fnamemodify(name, ":t")
    name = name:gsub("%%", "%%%%")
    if pinned_buffers[buf] then
      name = "◆ " .. name
    end
    if vim.bo[buf].modified then
      name = name .. " [+]"
    end
    local highlight = buf == api.nvim_get_current_buf() and "%#TabLineSel#" or "%#TabLine#"
    parts[#parts + 1] = highlight .. "%" .. buf .. "@v:lua.NzpBufferClick@ " .. name .. " %X"
    parts[#parts + 1] = highlight .. "%" .. buf .. "@v:lua.NzpBufferCloseClick@× %X"
  end
  local tabs = api.nvim_list_tabpages()
  if #tabs > 1 then
    parts[#parts + 1] = "%#TabLineFill#%="
    for index, tab in ipairs(tabs) do
      local highlight = tab == api.nvim_get_current_tabpage() and "%#TabLineSel#" or "%#TabLine#"
      parts[#parts + 1] = highlight .. "%" .. index .. "T " .. index .. " %T"
    end
  end
  return table.concat(parts) .. "%#TabLineFill#"
end
vim.o.tabline = "%!v:lua.NzpTabline()"

api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group,
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})

api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()
    local current_tab = fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "gitcommit" or vim.b[ev.buf].nzp_last_loc then
      return
    end
    vim.b[ev.buf].nzp_last_loc = true
    local mark = api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= api.nvim_buf_line_count(ev.buf) then
      pcall(api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "checkhealth", "help", "lspinfo", "notify", "qf" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(api.nvim_buf_delete, ev.buf, { force = true })
      end, { buffer = ev.buf, silent = true, desc = "Quit buffer" })
    end)
  end,
})

api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "man" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
  end,
})

api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    local text_filetypes = { text = true, plaintex = true, typst = true, gitcommit = true, markdown = true }
    vim.opt_local.spell = false
    if text_filetypes[ev.match] then
      vim.opt_local.wrap = true
      vim.opt_local.linebreak = true
      vim.opt_local.list = false
    else
      vim.opt_local.wrap = false
      vim.opt_local.list = true
    end
  end,
})

api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(ev.match) or ev.match
    fn.mkdir(fn.fnamemodify(file, ":p:h"), "p")
  end,
})

map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
map("n", "<C-h>", "<C-w>h", { silent = true, desc = "Go to Left Window" })
map("n", "<C-j>", "<C-w>j", { silent = true, desc = "Go to Lower Window" })
map("n", "<C-k>", "<C-w>k", { silent = true, desc = "Go to Upper Window" })
map("n", "<C-l>", "<C-w>l", { silent = true, desc = "Go to Right Window" })
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>bd", function()
  local buf = api.nvim_get_current_buf()
  vim.cmd("bprevious")
  if api.nvim_get_current_buf() == buf then
    vim.cmd("enew")
  end
  pcall(api.nvim_buf_delete, buf, {})
end, { desc = "Delete Buffer" })
map("n", "<leader>bo", function()
  local current = api.nvim_get_current_buf()
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted then
      pcall(api.nvim_buf_delete, buf, {})
    end
  end
end, { desc = "Delete Other Buffers" })
map("n", "<leader>bi", function()
  local visible = {}
  for _, tab in ipairs(api.nvim_list_tabpages()) do
    for _, window in ipairs(api.nvim_tabpage_list_wins(tab)) do
      visible[api.nvim_win_get_buf(window)] = true
    end
  end
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if not visible[buf] and vim.bo[buf].buflisted then
      pcall(api.nvim_buf_delete, buf, {})
    end
  end
end, { desc = "Delete Invisible Buffers" })
map("n", "<leader>bD", "<cmd>bd<cr>", { desc = "Delete Buffer and Window" })

local function cycle_buffer(step)
  local buffers = ordered_buffers()
  if #buffers == 0 then
    return
  end
  local current = api.nvim_get_current_buf()
  for index, buf in ipairs(buffers) do
    if buf == current then
      api.nvim_set_current_buf(buffers[(index - 1 + step) % #buffers + 1])
      return
    end
  end
  api.nvim_set_current_buf(buffers[1])
end

map("n", "<S-h>", function()
  cycle_buffer(-1)
end, { desc = "Prev Buffer" })
map("n", "<S-l>", function()
  cycle_buffer(1)
end, { desc = "Next Buffer" })
map("n", "[b", function()
  cycle_buffer(-1)
end, { desc = "Prev Buffer" })
map("n", "]b", function()
  cycle_buffer(1)
end, { desc = "Next Buffer" })

local function move_buffer(step)
  local buffers = ordered_buffers()
  local current = api.nvim_get_current_buf()
  for index, buf in ipairs(buffers) do
    if buf == current then
      local target = buffers[index + step]
      if target and (pinned_buffers[target] or false) == (pinned_buffers[current] or false) then
        local order_index = {}
        for position, item in ipairs(buffer_order) do
          order_index[item] = position
        end
        local from, to = order_index[current], order_index[target]
        buffer_order[from], buffer_order[to] = buffer_order[to], buffer_order[from]
        vim.cmd("redrawtabline")
      end
      return
    end
  end
end

map("n", "[B", function()
  move_buffer(-1)
end, { desc = "Move buffer prev" })
map("n", "]B", function()
  move_buffer(1)
end, { desc = "Move buffer next" })

map("n", "<leader>bp", function()
  local buf = api.nvim_get_current_buf()
  pinned_buffers[buf] = not pinned_buffers[buf] or nil
  vim.cmd("redrawtabline")
  notify(pinned_buffers[buf] and "标签已固定" or "标签已取消固定")
end, { desc = "Toggle Pin" })

local function delete_buffers(buffers)
  local current = api.nvim_get_current_buf()
  for _, buf in ipairs(buffers) do
    if buf ~= current and not pinned_buffers[buf] then
      pcall(api.nvim_buf_delete, buf, {})
    end
  end
end

map("n", "<leader>bP", function()
  delete_buffers(ordered_buffers())
end, { desc = "Delete Non-Pinned Buffers" })
map("n", "<leader>bl", function()
  local buffers = ordered_buffers()
  local current = api.nvim_get_current_buf()
  local left = {}
  for _, buf in ipairs(buffers) do
    if buf == current then
      break
    end
    left[#left + 1] = buf
  end
  delete_buffers(left)
end, { desc = "Delete Buffers to the Left" })
map("n", "<leader>br", function()
  local buffers = ordered_buffers()
  local current = api.nvim_get_current_buf()
  local right = {}
  local after = false
  for _, buf in ipairs(buffers) do
    if after then
      right[#right + 1] = buf
    end
    if buf == current then
      after = true
    end
  end
  delete_buffers(right)
end, { desc = "Delete Buffers to the Right" })
map("n", "<leader>bj", function()
  local buffers = ordered_buffers()
  local letters = "abcdefghijklmnopqrstuvwxyz"
  local lines = {}
  for index, buf in ipairs(buffers) do
    local name = api.nvim_buf_get_name(buf)
    name = name == "" and "[No Name]" or fn.fnamemodify(name, ":t")
    lines[#lines + 1] = letters:sub(index, index) .. "  " .. name
  end
  notify(table.concat(lines, "\n"))
  vim.ui.input({ prompt = "Pick Buffer: " }, function(value)
    local index = value and letters:find(value:sub(1, 1), 1, true)
    if index and buffers[index] then
      api.nvim_set_current_buf(buffers[index])
    end
  end)
end, { desc = "Pick Buffer" })
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd("nohlsearch")
  if vim.snippet and vim.snippet.active() then
    vim.snippet.stop()
  end
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })
map("n", "<leader>ur", "<cmd>nohlsearch<bar>diffupdate<bar>normal! <C-L><cr>", { desc = "Redraw / Clear hlsearch / Diff Update" })
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })
map("x", "<", "<gv")
map("x", ">", ">gv")
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>xl", function()
  local ok, err = pcall(fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
  if not ok then
    notify(err)
  end
end, { desc = "Location List" })
map("n", "<leader>xq", function()
  local ok, err = pcall(fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
  if not ok then
    notify(err)
  end
end, { desc = "Quickfix List" })
map("n", "[q", vim.cmd.cprevious, { desc = "Previous Quickfix" })
map("n", "]q", vim.cmd.cnext, { desc = "Next Quickfix" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
map("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
  api.nvim_input("I")
end, { desc = "Inspect Tree" })
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below" })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right" })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window" })
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First Tab" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })

local function toggle_option(name, on_value, off_value)
  if on_value == nil then
    vim.o[name] = not vim.o[name]
  elseif vim.o[name] == on_value then
    vim.o[name] = off_value
  else
    vim.o[name] = on_value
  end
  notify(name .. ": " .. tostring(vim.o[name]))
end

map("n", "<leader>uw", function()
  toggle_option("wrap")
end, { desc = "Toggle Wrap" })
map("n", "<leader>uL", function()
  toggle_option("relativenumber")
end, { desc = "Toggle Relative Number" })
map("n", "<leader>ul", function()
  vim.o.number = not vim.o.number
  vim.o.relativenumber = vim.o.number
  notify("line number: " .. tostring(vim.o.number))
end, { desc = "Toggle Line Number" })
map("n", "<leader>uc", function()
  toggle_option("conceallevel", 2, 0)
end, { desc = "Toggle Conceal Level" })
map("n", "<leader>uA", function()
  toggle_option("showtabline", 2, 0)
end, { desc = "Toggle Tabline" })
map("n", "<leader>ub", function()
  toggle_option("background", "dark", "light")
end, { desc = "Toggle Dark Background" })
map("n", "<leader>ud", function()
  local enabled = not vim.diagnostic.is_enabled()
  vim.diagnostic.enable(enabled)
  notify("diagnostics: " .. tostring(enabled))
end, { desc = "Toggle Diagnostics" })
map("n", "<leader>uh", function()
  local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 })
  notify("inlay hints: " .. tostring(enabled))
end, { desc = "Toggle Inlay Hints" })
map("n", "<leader>uT", function()
  if vim.b.nzp_treesitter then
    vim.treesitter.stop(0)
    vim.b.nzp_treesitter = false
  else
    vim.b.nzp_treesitter = pcall(vim.treesitter.start, 0)
  end
  notify("treesitter: " .. tostring(vim.b.nzp_treesitter))
end, { desc = "Toggle Treesitter Highlight" })


local icon_mode = (function()
  local override = vim.env.NZP_ICONS
  if override == "nerd" or override == "text" or override == "ascii" then
    return override
  end
  local term = vim.env.TERM or ""
  if term == "" or term == "dumb" or term == "linux" then
    return "ascii"
  end
  if fn.executable("fc-list") == 1 then
    return fn.system("fc-list"):lower():find("nerd", 1, true) and "nerd" or "text"
  end
  return "text"
end)()
local use_nerd_icons = icon_mode == "nerd"

local file_icons = {
  lua = { "\u{e620}", "#89b4fa" }, py = { "\u{e606}", "#f9e2af" }, js = { "\u{e74e}", "#f9e2af" },
  ts = { "\u{e628}", "#89b4fa" }, tsx = { "\u{e7ba}", "#89dceb" }, jsx = { "\u{e7ba}", "#89dceb" },
  json = { "\u{e60b}", "#f9e2af" }, json5 = { "\u{e60b}", "#f9e2af" }, md = { "\u{e73e}", "#89b4fa" },
  nix = { "\u{f313}", "#89b4fa" }, go = { "\u{e627}", "#89dceb" }, rs = { "\u{e7a8}", "#fab387" },
  zig = { "\u{e6a9}", "#fab387" }, toml = { "\u{e6b2}", "#fab387" }, yaml = { "\u{e6a8}", "#f38ba8" },
  yml = { "\u{e6a8}", "#f38ba8" }, html = { "\u{e736}", "#fab387" }, css = { "\u{e749}", "#89b4fa" },
  sh = { "\u{e795}", "#a6e3a1" }, bash = { "\u{e795}", "#a6e3a1" }, fish = { "\u{e795}", "#a6e3a1" },
  png = { "\u{f1c5}", "#cba6f7" }, jpg = { "\u{f1c5}", "#cba6f7" }, jpeg = { "\u{f1c5}", "#cba6f7" },
  gif = { "\u{f1c5}", "#cba6f7" }, svg = { "\u{f1c5}", "#f9e2af" }, pdf = { "\u{f1c1}", "#f38ba8" },
  zip = { "\u{f1c6}", "#f9e2af" }, gz = { "\u{f1c6}", "#f9e2af" }, tar = { "\u{f1c6}", "#f9e2af" },
  txt = { "\u{f15c}", "#a6adc8" }, lock = { "\u{f023}", "#a6adc8" }, c = { "\u{e61e}", "#89b4fa" },
  h = { "\u{e61e}", "#89b4fa" }, cpp = { "\u{e61d}", "#89b4fa" }, java = { "\u{e738}", "#f38ba8" },
  vue = { "\u{e6a0}", "#a6e3a1" }, nim = { "\u{e677}", "#f9e2af" }, odin = { "\u{e6b7}", "#89b4fa" },
  sql = { "\u{e706}", "#89dceb" }, db = { "\u{e706}", "#89dceb" }, mp3 = { "\u{f1c7}", "#cba6f7" },
  mp4 = { "\u{f1c8}", "#cba6f7" }, exe = { "\u{f013}", "#a6adc8" }, dll = { "\u{f013}", "#a6adc8" },
}
local name_icons = {
  [".gitignore"] = { "\u{f1d3}", "#fab387" }, [".git"] = { "\u{f1d3}", "#fab387" },
  ["flake.lock"] = { "\u{f313}", "#89b4fa" }, ["Cargo.toml"] = { "\u{e7a8}", "#fab387" },
  ["go.mod"] = { "\u{e627}", "#89dceb" }, ["package.json"] = { "\u{e60b}", "#a6e3a1" },
  ["Dockerfile"] = { "\u{f308}", "#89b4fa" }, ["Makefile"] = { "\u{e795}", "#a6adc8" },
  ["LICENSE"] = { "\u{f15c}", "#f9e2af" }, ["README.md"] = { "\u{e73e}", "#89b4fa" },
}

local function tree_icon(name, is_dir, open)
  if is_dir then
    if use_nerd_icons then
      return open and "\u{f07c}" or "\u{f07b}", "#89b4fa"
    end
    return icon_mode == "ascii" and "+" or "■", "#89b4fa"
  end
  local icon = name_icons[name] or file_icons[name:match("%.([^.]+)$") or ""]
  if icon then
    return use_nerd_icons and icon[1] or (icon_mode == "ascii" and "*" or "●"), icon[2]
  end
  return use_nerd_icons and "\u{f15b}" or (icon_mode == "ascii" and "-" or "○"), "#a6adc8"
end

local tree = { buf = nil, win = nil, root = nil, kind = nil, expanded = {}, entries = {} }

local function tree_render()
  if not (tree.buf and api.nvim_buf_is_valid(tree.buf)) then
    return
  end
  local root_icon = use_nerd_icons and "\u{f07c}" or (icon_mode == "ascii" and "+" or "■")
  local lines = { " " .. root_icon .. " " .. fn.fnamemodify(tree.root, ":t") }
  tree.entries = {}
  local function walk(dir, depth)
    local names = fn.readdir(dir)
    table.sort(names, function(a, b)
      local a_dir = fn.isdirectory(vim.fs.joinpath(dir, a)) == 1
      local b_dir = fn.isdirectory(vim.fs.joinpath(dir, b)) == 1
      if a_dir ~= b_dir then
        return a_dir
      end
      return a:lower() < b:lower()
    end)
    for _, name in ipairs(names) do
      local path = vim.fs.joinpath(dir, name)
      local is_dir = fn.isdirectory(path) == 1
      local indent = string.rep("  ", depth)
      local open = is_dir and tree.expanded[path]
      local icon, color = tree_icon(name, is_dir, open)
      local arrow = icon_mode == "ascii" and (open and " v " or " > ") or (open and " ▾ " or " ▸ ")
      local prefix = indent .. (is_dir and arrow or "   ")
      tree.entries[#tree.entries + 1] = {
        path = path, name = name, is_dir = is_dir, depth = depth,
        icon_color = color, icon_start = #prefix, icon_end = #prefix + #icon,
      }
      lines[#lines + 1] = prefix .. icon .. " " .. name
      if open then
        walk(path, depth + 1)
      end
    end
  end
  walk(tree.root, 0)
  vim.bo[tree.buf].modifiable = true
  api.nvim_buf_set_lines(tree.buf, 0, -1, false, lines)
  vim.bo[tree.buf].modifiable = false
  local namespace = api.nvim_create_namespace("NzpTree")
  api.nvim_buf_clear_namespace(tree.buf, namespace, 0, -1)
  api.nvim_buf_add_highlight(tree.buf, namespace, "NzpTreeRoot", 0, 0, -1)
  for index, entry in ipairs(tree.entries) do
    api.nvim_buf_add_highlight(tree.buf, namespace, entry.is_dir and "NzpTreeDir" or "NzpTreeFile", index, entry.icon_end, -1)
    local group = "NzpIcon" .. entry.icon_color:sub(2)
    api.nvim_set_hl(0, group, { fg = entry.icon_color })
    api.nvim_buf_add_highlight(tree.buf, namespace, group, index, entry.icon_start, entry.icon_end)
  end
end

local function tree_entry()
  local line = api.nvim_win_get_cursor(0)[1]
  return tree.entries[line - 1]
end

local function tree_open_file(path)
  local target = nil
  for _, window in ipairs(api.nvim_tabpage_list_wins(0)) do
    if window ~= tree.win then
      target = window
      break
    end
  end
  if target then
    api.nvim_set_current_win(target)
  else
    vim.cmd("vsplit")
  end
  vim.cmd("edit " .. fn.fnameescape(path))
end

local function tree_confirm()
  local entry = tree_entry()
  if not entry then
    return
  end
  if entry.is_dir then
    tree.expanded[entry.path] = not tree.expanded[entry.path] or nil
    local line = api.nvim_win_get_cursor(0)[1]
    tree_render()
    pcall(api.nvim_win_set_cursor, tree.win, { line, 0 })
  else
    tree_open_file(entry.path)
  end
end

local function tree_close_dir()
  local entry = tree_entry()
  if not entry then
    return
  end
  if entry.is_dir and tree.expanded[entry.path] then
    tree.expanded[entry.path] = nil
    local line = api.nvim_win_get_cursor(0)[1]
    tree_render()
    pcall(api.nvim_win_set_cursor, tree.win, { line, 0 })
    return
  end
  local parent = fn.fnamemodify(entry.path, ":h")
  for index, candidate in ipairs(tree.entries) do
    if candidate.path == parent then
      api.nvim_win_set_cursor(tree.win, { index + 1, 0 })
      return
    end
  end
end

local function tree_setup_buffer()
  tree.buf = api.nvim_create_buf(false, true)
  vim.bo[tree.buf].buftype = "nofile"
  vim.bo[tree.buf].bufhidden = "wipe"
  vim.bo[tree.buf].swapfile = false
  vim.bo[tree.buf].filetype = "nzp-tree"
  local function tmap(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = tree.buf, desc = desc })
  end
  tmap("<CR>", tree_confirm, "Open")
  tmap("l", tree_confirm, "Open")
  tmap("o", tree_confirm, "Open")
  tmap("h", tree_close_dir, "Close Directory")
  tmap("<BS>", function()
    tree.root = fn.fnamemodify(tree.root, ":h")
    tree_render()
  end, "Up")
  tmap("q", function()
    if tree.win and api.nvim_win_is_valid(tree.win) then
      api.nvim_win_close(tree.win, false)
    end
    tree.win = nil
    tree.kind = nil
  end, "Close")
  tmap("R", tree_render, "Refresh")
  tmap("a", function()
    local entry = tree_entry()
    local base = entry and (entry.is_dir and entry.path or fn.fnamemodify(entry.path, ":h")) or tree.root
    vim.ui.input({ prompt = "New file or dir/ : " }, function(value)
      if not value or value == "" then
        return
      end
      local path = vim.fs.joinpath(base, value)
      if value:sub(-1) == "/" then
        fn.mkdir(path, "p")
      else
        fn.mkdir(fn.fnamemodify(path, ":h"), "p")
        if fn.filereadable(path) == 0 then
          fn.writefile({}, path)
        end
      end
      tree.expanded[base] = true
      tree_render()
    end)
  end, "Add")
  tmap("d", function()
    local entry = tree_entry()
    if not entry then
      return
    end
    if fn.confirm("Delete " .. entry.name .. "?", "&Yes\n&No", 2) == 1 then
      fn.delete(entry.path, entry.is_dir and "rf" or "")
      tree_render()
    end
  end, "Delete")
  tmap("r", function()
    local entry = tree_entry()
    if not entry then
      return
    end
    vim.ui.input({ prompt = "Rename: ", default = entry.name }, function(value)
      if not value or value == "" or value == entry.name then
        return
      end
      fn.rename(entry.path, vim.fs.joinpath(fn.fnamemodify(entry.path, ":h"), value))
      tree_render()
    end)
  end, "Rename")
  tmap("<LeftMouse>", function()
    local pos = fn.getmousepos()
    if pos.winid == tree.win and pos.line >= 1 then
      api.nvim_set_current_win(tree.win)
      pcall(api.nvim_win_set_cursor, tree.win, { pos.line, 0 })
    end
  end, "Select")
  tmap("<2-LeftMouse>", function()
    local pos = fn.getmousepos()
    if pos.winid == tree.win and pos.line >= 2 then
      api.nvim_set_current_win(tree.win)
      pcall(api.nvim_win_set_cursor, tree.win, { pos.line, 0 })
      tree_confirm()
    end
  end, "Open")
end

local function explorer(dir, kind)
  dir = vim.fs.normalize(dir)
  if tree.win and api.nvim_win_is_valid(tree.win) and tree.kind == kind then
    api.nvim_win_close(tree.win, false)
    tree.win = nil
    tree.kind = nil
    return
  end
  tree.root = dir
  tree.kind = kind
  if not (tree.buf and api.nvim_buf_is_valid(tree.buf)) then
    tree_setup_buffer()
  end
  if tree.win and api.nvim_win_is_valid(tree.win) then
    api.nvim_set_current_win(tree.win)
  else
    vim.cmd("topleft vertical split")
    tree.win = api.nvim_get_current_win()
    api.nvim_win_set_buf(tree.win, tree.buf)
    api.nvim_win_set_width(tree.win, 34)
    vim.wo[tree.win].winfixwidth = true
    vim.wo[tree.win].number = false
    vim.wo[tree.win].relativenumber = false
    vim.wo[tree.win].signcolumn = "no"
    vim.wo[tree.win].cursorline = true
    vim.wo[tree.win].wrap = false
    vim.wo[tree.win].statusline = " Explorer"
    vim.wo[tree.win].winhighlight = "Normal:NzpFloat,CursorLine:NzpFloatSelection"
  end
  tree_render()
  api.nvim_set_current_win(tree.win)
end

map("n", "<leader>e", function()
  explorer(root_dir(), "root")
end, { desc = "Explorer (Root Dir)" })
map("n", "<leader>fe", function()
  explorer(root_dir(), "root")
end, { desc = "Explorer (Root Dir)" })
local last_file_dir = nil
api.nvim_create_autocmd("BufEnter", {
  group = group,
  callback = function(ev)
    local file = api.nvim_buf_get_name(ev.buf)
    if file ~= "" and vim.bo[ev.buf].filetype ~= "nzp-tree" and vim.bo[ev.buf].buftype == "" then
      last_file_dir = fn.fnamemodify(file, ":p:h")
    end
  end,
})

local function current_file_dir()
  local file = api.nvim_buf_get_name(0)
  if file == "" or vim.bo.filetype == "nzp-tree" then
    return last_file_dir or fn.getcwd()
  end
  return fn.fnamemodify(file, ":p:h")
end

map("n", "<leader>E", function()
  explorer(current_file_dir(), "file")
end, { desc = "Explorer (Current File Dir)" })
map("n", "<leader>fE", function()
  explorer(current_file_dir(), "file")
end, { desc = "Explorer (Current File Dir)" })

local function float_window(buf, title, footer)
  local width = math.floor(vim.o.columns * 0.92)
  local height = math.floor(vim.o.lines * 0.88)
  local window = api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = "minimal",
    border = "rounded",
    title = " " .. title .. " ",
    title_pos = "center",
    footer = footer or " q 关闭 ",
    footer_pos = "center",
  })
  vim.wo[window].winhighlight = "NormalFloat:NzpFloat,FloatBorder:NzpFloatBorder,FloatTitle:NzpFloatTitle,FloatFooter:NzpFloatBorder"
  return window
end

local function float_term(cmd, opts)
  opts = opts or {}
  local buf = api.nvim_create_buf(false, true)
  local window = float_window(buf, opts.title or "", opts.footer)
  fn.termopen(cmd, {
    cwd = opts.cwd,
    env = opts.env,
    on_exit = function(_, code)
      vim.schedule(function()
        if api.nvim_win_is_valid(window) then
          api.nvim_win_close(window, true)
        end
        if api.nvim_buf_is_valid(buf) then
          api.nvim_buf_delete(buf, { force = true })
        end
        vim.cmd("checktime")
        if opts.on_exit then
          opts.on_exit(code)
        end
      end)
    end,
  })
  vim.cmd("startinsert")
end

local function lazygit(cwd, filter)
  if not has_tool("lazygit", "Git 界面") then
    return
  end
  local cmd = { "lazygit" }
  if filter and filter ~= "" then
    cmd[#cmd + 1] = "-f"
    cmd[#cmd + 1] = filter
  end
  float_term(cmd, { cwd = cwd, title = "lazygit · " .. fn.fnamemodify(cwd, ":~") })
end

map("n", "<leader>gg", function()
  lazygit(root_dir())
end, { desc = "Lazygit (Root Dir)" })
map("n", "<leader>gG", function()
  lazygit(fn.getcwd())
end, { desc = "Lazygit (cwd)" })
map("n", "<leader>gf", function()
  lazygit(root_dir(), api.nvim_buf_get_name(0))
end, { desc = "Git Current File History" })

local function yazi(path)
  if not has_tool("yazi", "文件管理") then
    return
  end
  local chooser = fn.tempname()
  float_term({ "yazi", "--chooser-file", chooser, path }, {
    title = "yazi · " .. fn.fnamemodify(path, ":~"),
    env = { EDITOR = "nvim" },
    on_exit = function()
      if fn.filereadable(chooser) == 1 then
        local files = fn.readfile(chooser)
        fn.delete(chooser)
        for index, file in ipairs(files) do
          if file ~= "" then
            if index == 1 then
              vim.cmd("edit " .. fn.fnameescape(file))
            else
              vim.cmd("badd " .. fn.fnameescape(file))
            end
          end
        end
      end
    end,
  })
end

map("n", "<leader>fy", function()
  local file = api.nvim_buf_get_name(0)
  yazi(file == "" and fn.getcwd() or file)
end, { desc = "Open Yazi at the current file" })
map("n", "<leader>fY", function()
  yazi(fn.getcwd())
end, { desc = "Open Yazi in the current working directory" })

local terminal_buf = nil
local terminal_win = nil
local function toggle_terminal(cwd)
  if terminal_win and api.nvim_win_is_valid(terminal_win) then
    api.nvim_win_close(terminal_win, false)
    terminal_win = nil
    return
  end
  if not terminal_buf or not api.nvim_buf_is_valid(terminal_buf) then
    terminal_buf = api.nvim_create_buf(false, true)
    terminal_win = float_window(terminal_buf, "terminal · " .. fn.fnamemodify(cwd or fn.getcwd(), ":~"), " Ctrl-/ 关闭 ")
    fn.termopen(vim.o.shell, { cwd = cwd })
  else
    terminal_win = float_window(terminal_buf, "terminal · " .. fn.fnamemodify(cwd or fn.getcwd(), ":~"), " Ctrl-/ 关闭 ")
  end
  vim.cmd("startinsert")
end

map("n", "<leader>ft", function()
  toggle_terminal(root_dir())
end, { desc = "Terminal (Root Dir)" })
map("n", "<leader>fT", function()
  toggle_terminal(fn.getcwd())
end, { desc = "Terminal (cwd)" })
map({ "n", "t" }, "<C-/>", function()
  toggle_terminal(root_dir())
end, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<C-_>", function()
  toggle_terminal(root_dir())
end, { desc = "Terminal (Root Dir)" })

local session_dir = fn.stdpath("state") .. "/sessions"
local session_recording = true
local function session_file()
  return session_dir .. "/" .. fn.sha256(fn.getcwd()) .. ".vim"
end

local function save_session()
  if not session_recording then
    return
  end
  local has_file = false
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and api.nvim_buf_get_name(buf) ~= "" then
      has_file = true
    end
  end
  if not has_file then
    return
  end
  fn.mkdir(session_dir, "p")
  vim.cmd("mksession! " .. fn.fnameescape(session_file()))
  vim.cmd("mksession! " .. fn.fnameescape(session_dir .. "/last.vim"))
end

api.nvim_create_autocmd("VimLeavePre", {
  group = group,
  callback = save_session,
})

map("n", "<leader>qs", function()
  if fn.filereadable(session_file()) == 1 then
    session_recording = true
    vim.cmd("source " .. fn.fnameescape(session_file()))
  else
    notify("当前目录没有已保存的会话")
  end
end, { desc = "Restore Session" })
map("n", "<leader>ql", function()
  local last = session_dir .. "/last.vim"
  if fn.filereadable(last) == 1 then
    session_recording = true
    vim.cmd("source " .. fn.fnameescape(last))
  else
    notify("没有上次会话")
  end
end, { desc = "Restore Last Session" })
map("n", "<leader>qd", function()
  session_recording = false
  notify("已停止记录会话")
end, { desc = "Don't Save Current Session" })

api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "" then
      vim.b[ev.buf].nzp_treesitter = pcall(vim.treesitter.start, ev.buf)
      if vim.b[ev.buf].nzp_treesitter then
        vim.wo.foldmethod = "expr"
        vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        if vim.treesitter.indentexpr then
          vim.bo[ev.buf].indentexpr = "v:lua.vim.treesitter.indentexpr()"
        end
      end
    end
  end,
})

local servers = {
  { name = "lua_ls", cmd = { "lua-language-server" }, filetypes = { "lua" }, root_markers = { ".luarc.json", ".luarc.jsonc", ".git" }, settings = { Lua = { runtime = { version = "LuaJIT" }, diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false }, codeLens = { enable = true }, completion = { callSnippet = "Replace" }, doc = { privateName = { "^_" } }, hint = { enable = true, setType = false, paramType = true }, telemetry = { enable = false } } } },
  { name = "bashls", cmd = { "bash-language-server", "start" }, filetypes = { "bash", "sh" }, root_markers = { ".git" } },
  { name = "ts_ls", cmd = { "typescript-language-server", "--stdio" }, filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }, root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" }, settings = { typescript = { inlayHints = { includeInlayParameterNameHints = "all", includeInlayFunctionParameterTypeHints = true, includeInlayVariableTypeHints = true } }, javascript = { inlayHints = { includeInlayParameterNameHints = "all", includeInlayFunctionParameterTypeHints = true, includeInlayVariableTypeHints = true } } } },
  { name = "jsonls", cmd = { "vscode-json-language-server", "--stdio" }, filetypes = { "json", "jsonc", "json5" }, root_markers = { "package.json", ".git" }, settings = { json = { schemas = {}, validate = { enable = true } } }, init_options = { provideFormatter = true } },
  { name = "rust_analyzer", cmd = { "rust-analyzer" }, filetypes = { "rust" }, root_markers = { "Cargo.toml", "rust-project.json", ".git" } },
  { name = "gopls", cmd = { "gopls" }, filetypes = { "go", "gomod", "gowork", "gotmpl" }, root_markers = { "go.work", "go.mod", ".git" } },
  { name = "zls", cmd = { "zls" }, filetypes = { "zig", "zir" }, root_markers = { "build.zig", "zls.json", ".git" } },
  { name = "nim_langserver", cmd = { "nimlangserver" }, filetypes = { "nim" }, root_markers = { "*.nimble", ".git" } },
  { name = "ols", cmd = { "ols" }, filetypes = { "odin" }, root_markers = { "ols.json", ".git" } },
  { name = "yamlls", cmd = { "yaml-language-server", "--stdio" }, filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab" }, root_markers = { ".git" }, settings = { yaml = { schemaStore = { enable = true, url = "https://www.schemastore.org/api/json/catalog.json" }, validate = true } } },
  { name = "taplo", cmd = { "taplo", "lsp", "stdio" }, filetypes = { "toml" }, root_markers = { "taplo.toml", ".taplo.toml", ".git" } },
  { name = "pyright", cmd = { "pyright-langserver", "--stdio" }, filetypes = { "python" }, root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", ".git" } },
  { name = "ruff", cmd = { "ruff", "server" }, filetypes = { "python" }, root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" } },
  { name = "marksman", cmd = { "marksman", "server" }, filetypes = { "markdown", "markdown.mdx" }, root_markers = { ".marksman.toml", ".git" } },
  { name = "clangd", cmd = { "clangd" }, filetypes = { "c", "cpp", "objc", "objcpp", "cuda" }, root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" } },
}
if not win then
  servers[#servers + 1] = { name = "nixd", cmd = { "nixd" }, filetypes = { "nix" }, root_markers = { "flake.nix", ".git" } }
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.workspace = capabilities.workspace or {}
capabilities.workspace.fileOperations = { didRename = true, willRename = true }
vim.lsp.config("*", {
  capabilities = capabilities,
  root_markers = { ".git" },
})

for _, server in ipairs(servers) do
  if fn.executable(server.cmd[1]) == 1 then
    local cmd = vim.deepcopy(server.cmd)
    if win then
      local path = fn.exepath(cmd[1]):lower()
      if path:sub(-4) == ".cmd" or path:sub(-4) == ".bat" then
        cmd = { "cmd.exe", "/c", fn.exepath(server.cmd[1]) }
        for index = 2, #server.cmd do
          cmd[#cmd + 1] = server.cmd[index]
        end
      end
    end
    vim.lsp.config(server.name, {
      cmd = cmd,
      filetypes = server.filetypes,
      root_markers = server.root_markers,
      settings = server.settings,
      init_options = server.init_options,
    })
    vim.lsp.enable(server.name)
  end
end

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  underline = true,
  signs = { text = { "✘", "▲", "●", "◆" } },
  virtual_text = { spacing = 4, prefix = "●", source = "if_many" },
  float = { border = "rounded", source = true },
})

local function format_buffer(buf, silent)
  buf = buf or api.nvim_get_current_buf()
  local filetype = vim.bo[buf].filetype
  local formatters = {
    lua = { tool = "stylua", cmd = { "stylua", "--stdin-filepath", api.nvim_buf_get_name(buf), "-" } },
    fish = { tool = "fish_indent", cmd = { "fish_indent" } },
    sh = { tool = "shfmt", cmd = { "shfmt" } },
    json5 = { tool = "prettier", cmd = { "prettier", "--parser", "json5", "--print-width", "180" } },
  }
  local formatter = formatters[filetype]
  if formatter and fn.executable(formatter.tool) == 1 then
    local lines = api.nvim_buf_get_lines(buf, 0, -1, false)
    local result = vim.system(formatter.cmd, { stdin = table.concat(lines, "\n") .. "\n", text = true, timeout = 10000 }):wait()
    if result.code == 0 and result.stdout then
      local view = fn.winsaveview()
      api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(result.stdout:gsub("\n$", ""), "\n", { plain = true }))
      fn.winrestview(view)
      return true
    end
    if not silent then
      notify(formatter.tool .. " 格式化失败")
    end
    return false
  end
  local clients = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/formatting" })
  if #clients == 0 then
    if not silent then
      notify_missing("格式化工具和语言服务器", "格式化")
    end
    return false
  end
  local chosen = clients[1]
  for _, client in ipairs(clients) do
    if client.name == "ruff" then
      chosen = client
    end
  end
  local ok = pcall(vim.lsp.buf.format, {
    bufnr = buf,
    async = false,
    timeout_ms = 2000,
    filter = function(client)
      return client.id == chosen.id
    end,
  })
  if not ok and not silent then
    notify("格式化失败")
  end
  return ok
end

map({ "n", "x" }, "<leader>cf", function()
  format_buffer(0, false)
end, { desc = "Format" })

local function toggle_format(buffer_only)
  if buffer_only then
    vim.b.autoformat = not (vim.b.autoformat ~= false)
    notify("format on save (buffer): " .. tostring(vim.b.autoformat))
  else
    vim.g.autoformat = not vim.g.autoformat
    notify("format on save: " .. tostring(vim.g.autoformat))
  end
end

map("n", "<leader>uf", function()
  toggle_format(false)
end, { desc = "Toggle Auto Format (Global)" })
map("n", "<leader>uF", function()
  toggle_format(true)
end, { desc = "Toggle Auto Format (Buffer)" })
map("n", "<leader>tf", function()
  toggle_format(false)
end, { desc = "Toggle Auto Format (Global)" })

api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(ev)
    if vim.g.autoformat and vim.b[ev.buf].autoformat ~= false then
      pcall(format_buffer, ev.buf, true)
    end
  end,
})

api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end
    local bufnr = ev.buf
    local function m(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end
    m("n", "gd", vim.lsp.buf.definition, "Goto Definition")
    m("n", "gr", vim.lsp.buf.references, "References")
    m("n", "gI", vim.lsp.buf.implementation, "Goto Implementation")
    m("n", "gy", vim.lsp.buf.type_definition, "Goto T[y]pe Definition")
    m("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    m("n", "K", vim.lsp.buf.hover, "Hover")
    m("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
    m("i", "<C-k>", vim.lsp.buf.signature_help, "Signature Help")
    m({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
    m("n", "<leader>cA", function()
      vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
    end, "Source Action")
    m("n", "<leader>co", function()
      vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" }, diagnostics = {} }, apply = true })
    end, "Organize Imports")
    m({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run Codelens")
    m("n", "<leader>cC", vim.lsp.codelens.refresh, "Refresh & Display Codelens")
    m("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
    m("n", "<leader>cd", vim.diagnostic.open_float, "Line Diagnostics")
    if vim.bo[bufnr].filetype == "markdown" then
      vim.bo[bufnr].omnifunc = ""
    elseif client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
    end
    if client:supports_method("textDocument/inlayHint") and not vim.tbl_contains({ "vue", "nim" }, vim.bo[bufnr].filetype) then
      pcall(vim.lsp.inlay_hint.enable, true, { bufnr = bufnr })
    end
    if client:supports_method("textDocument/foldingRange") then
      vim.wo.foldmethod = "expr"
      vim.wo.foldexpr = "v:lua.vim.lsp.foldexpr()"
    end
  end,
})

map("n", "<leader>cl", function()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    notify("当前文件没有挂上的语言服务器")
    return
  end
  local names = {}
  for _, client in ipairs(clients) do
    names[#names + 1] = client.name .. " (" .. (client.root_dir or "no root") .. ")"
  end
  notify(table.concat(names, "\n"))
end, { desc = "Lsp Info" })
map("n", "<leader>ss", vim.lsp.buf.document_symbol, { desc = "LSP Symbols" })
map("n", "<leader>sS", function()
  vim.ui.input({ prompt = "Workspace Symbol: " }, function(value)
    if value and value ~= "" then
      vim.lsp.buf.workspace_symbol(value)
    end
  end)
end, { desc = "LSP Workspace Symbols" })

map("i", "<Tab>", function()
  if fn.pumvisible() == 1 then
    return "<C-n>"
  end
  if vim.snippet and vim.snippet.active({ direction = 1 }) then
    return "<cmd>lua vim.snippet.jump(1)<cr>"
  end
  return "<Tab>"
end, { expr = true, desc = "Next Completion Item" })
map("i", "<S-Tab>", function()
  if fn.pumvisible() == 1 then
    return "<C-p>"
  end
  if vim.snippet and vim.snippet.active({ direction = -1 }) then
    return "<cmd>lua vim.snippet.jump(-1)<cr>"
  end
  return "<S-Tab>"
end, { expr = true, desc = "Previous Completion Item" })
map("i", "<CR>", function()
  if fn.pumvisible() == 1 and fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true, desc = "Confirm Completion Item" })
map("i", "<C-Space>", function()
  vim.lsp.completion.get()
end, { desc = "Trigger Completion" })
map("i", "<C-e>", function()
  return fn.pumvisible() == 1 and "<C-e>" or "<C-e>"
end, { expr = true, desc = "Hide Completion" })

local function diagnostic_jump(next, severity)
  vim.diagnostic.jump({
    count = (next and 1 or -1) * vim.v.count1,
    severity = severity,
    float = true,
  })
end

map("n", "]d", function()
  diagnostic_jump(true)
end, { desc = "Next Diagnostic" })
map("n", "[d", function()
  diagnostic_jump(false)
end, { desc = "Prev Diagnostic" })
map("n", "]e", function()
  diagnostic_jump(true, vim.diagnostic.severity.ERROR)
end, { desc = "Next Error" })
map("n", "[e", function()
  diagnostic_jump(false, vim.diagnostic.severity.ERROR)
end, { desc = "Prev Error" })
map("n", "]w", function()
  diagnostic_jump(true, vim.diagnostic.severity.WARN)
end, { desc = "Next Warning" })
map("n", "[w", function()
  diagnostic_jump(false, vim.diagnostic.severity.WARN)
end, { desc = "Prev Warning" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "<leader>xx", function()
  vim.diagnostic.setqflist()
  vim.cmd("copen")
end, { desc = "Diagnostics" })
map("n", "<leader>xX", function()
  vim.diagnostic.setloclist()
  vim.cmd("lopen")
end, { desc = "Buffer Diagnostics" })
map("n", "<leader>dq", function()
  vim.diagnostic.setqflist()
  vim.cmd("copen")
end, { desc = "Diagnostics to Quickfix" })

local function float_picker(opts)
  local query = opts.initial or ""
  local selected = 1
  local items = {}
  local buf = api.nvim_create_buf(false, true)
  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.7)
  local window = api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = "minimal",
    border = "rounded",
    title = " " .. opts.title .. " ",
    title_pos = "center",
    footer = " 输入筛选 · ↑↓/Ctrl-n/p 选择 · Enter 打开 · Esc 关闭 ",
    footer_pos = "center",
  })
  vim.wo[window].winhighlight = "NormalFloat:NzpFloat,FloatBorder:NzpFloatBorder,FloatTitle:NzpFloatTitle,FloatFooter:NzpFloatBorder,CursorLine:NzpFloatSelection"
  vim.wo[window].cursorline = true
  vim.wo[window].wrap = false
  local namespace = api.nvim_create_namespace("NzpPicker")

  local function update()
    items = opts.items(query)
    if selected > #items then
      selected = math.max(#items, 1)
    end
    local lines = { "  " .. query, string.rep("─", width) }
    for _, item in ipairs(items) do
      lines[#lines + 1] = "  " .. item.label
    end
    if #items == 0 then
      lines[#lines + 1] = "  " .. (opts.empty or "没有匹配")
    end
    vim.bo[buf].modifiable = true
    api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
    api.nvim_buf_add_highlight(buf, namespace, "NzpFloatPrompt", 0, 0, 2)
    if #items > 0 then
      api.nvim_win_set_cursor(window, { selected + 2, 0 })
    else
      api.nvim_win_set_cursor(window, { 1, 2 + #query })
    end
    vim.cmd("redraw")
  end

  local function close()
    if api.nvim_win_is_valid(window) then
      api.nvim_win_close(window, true)
    end
    if api.nvim_buf_is_valid(buf) then
      api.nvim_buf_delete(buf, { force = true })
    end
  end

  update()
  while true do
    local ok, key = pcall(fn.getcharstr)
    if not ok or key == "\27" or key == "\3" then
      close()
      return
    elseif key == "\r" or key == "\n" then
      local item = items[selected]
      close()
      if item then
        vim.schedule(function()
          opts.on_select(item)
        end)
      end
      return
    elseif key == "\127" or key == "\8" or key == "\128kb" then
      query = query:sub(1, -2)
      selected = 1
      update()
    elseif key == "\21" then
      query = ""
      selected = 1
      update()
    elseif key == "\14" or key == "\128kd" then
      selected = math.min(selected + 1, math.max(#items, 1))
      update()
    elseif key == "\16" or key == "\128ku" then
      selected = math.max(selected - 1, 1)
      update()
    elseif #key >= 1 and key:byte(1) >= 32 then
      query = query .. key
      selected = 1
      update()
    end
  end
end

local function list_files(cwd)
  local result = vim.system({ "rg", "--files", "--hidden", "--glob", "!.git" }, { cwd = cwd, text = true, timeout = 15000 }):wait()
  return vim.split((result and result.stdout) or "", "\n", { trimempty = true })
end

local function find_files(cwd)
  if not has_tool("rg", "找文件") then
    return
  end
  local files = list_files(cwd)
  float_picker({
    title = "Find Files · " .. fn.fnamemodify(cwd, ":~"),
    empty = "没有匹配的文件",
    items = function(query)
      local matches = query == "" and files or fn.matchfuzzy(files, query)
      local items = {}
      for index, file in ipairs(matches) do
        if index > 300 then
          break
        end
        items[#items + 1] = { label = file, file = vim.fs.joinpath(cwd, file) }
      end
      return items
    end,
    on_select = function(item)
      vim.cmd("edit " .. fn.fnameescape(item.file))
    end,
  })
end

map("n", "<leader>ff", function()
  find_files(root_dir())
end, { desc = "Find Files (Root Dir)" })
map("n", "<leader><space>", function()
  find_files(root_dir())
end, { desc = "Find Files (Root Dir)" })
map("n", "<leader>sf", function()
  find_files(root_dir())
end, { desc = "Find Files (Root Dir)" })
map("n", "<leader>fF", function()
  find_files(fn.getcwd())
end, { desc = "Find Files (cwd)" })

map("n", "<leader>fb", function()
  local buffers = ordered_buffers()
  float_picker({
    title = "Buffers",
    items = function(query)
      local items = {}
      for _, buf in ipairs(buffers) do
        local name = api.nvim_buf_get_name(buf)
        name = name == "" and "[No Name]" or fn.fnamemodify(name, ":~:.")
        local label = name .. (vim.bo[buf].modified and " [+]" or "")
        if query == "" or label:lower():find(query:lower(), 1, true) then
          items[#items + 1] = { label = label, buf = buf }
        end
      end
      return items
    end,
    on_select = function(item)
      api.nvim_set_current_buf(item.buf)
    end,
  })
end, { desc = "Buffers" })

local function recent_files(cwd_only)
  local files = {}
  local cwd = fn.getcwd()
  for _, file in ipairs(vim.v.oldfiles or {}) do
    if fn.filereadable(file) == 1 and (not cwd_only or vim.startswith(file, cwd)) then
      files[#files + 1] = file
    end
  end
  if #files == 0 then
    notify("没有最近打开的文件")
    return
  end
  float_picker({
    title = "Recent",
    items = function(query)
      local matches = query == "" and files or fn.matchfuzzy(files, query)
      local items = {}
      for index, file in ipairs(matches) do
        if index > 300 then
          break
        end
        items[#items + 1] = { label = fn.fnamemodify(file, ":~:."), file = file }
      end
      return items
    end,
    on_select = function(item)
      vim.cmd("edit " .. fn.fnameescape(item.file))
    end,
  })
end

map("n", "<leader>fr", function()
  recent_files(false)
end, { desc = "Recent" })
map("n", "<leader>fR", function()
  recent_files(true)
end, { desc = "Recent (cwd)" })

local function rg_entries(pattern, opts)
  opts = opts or {}
  local base = opts.cwd or root_dir()
  local argv = { "rg", "--json", "--no-messages", "-e", pattern }
  if opts.fixed then
    argv[#argv + 1] = "--fixed-strings"
  end
  vim.list_extend(argv, opts.paths or {})
  local result = vim.system(argv, { cwd = base, text = true, timeout = 15000 }):wait()
  local entries = {}
  for line in ((result and result.stdout) or ""):gmatch("[^\n]+") do
    local ok, item = pcall(vim.json.decode, line)
    if ok and item.type == "match" and item.data and item.data.path and item.data.path.text then
      local path = item.data.path.text
      local submatch = item.data.submatches and item.data.submatches[1]
      entries[#entries + 1] = {
        filename = (path:sub(1, 1) == "/" or path:match("^%a:[/\\]") or path:sub(1, 2) == "\\\\") and path or vim.fs.joinpath(base, path),
        lnum = item.data.line_number,
        col = (submatch and submatch.start or 0) + 1,
        text = ((item.data.lines and item.data.lines.text) or ""):gsub("^%s+", ""):gsub("%s+$", ""),
      }
    end
  end
  return entries, base
end

local function grep(cwd, pattern)
  if not has_tool("rg", "全文搜索") then
    return
  end
  float_picker({
    title = "Grep · " .. fn.fnamemodify(cwd, ":~"),
    initial = pattern or "",
    empty = "输入至少 2 个字符开始搜索",
    items = function(query)
      if #query < 2 then
        return {}
      end
      local entries = rg_entries(query, { cwd = cwd })
      local items = {}
      for index, entry in ipairs(entries) do
        if index > 300 then
          break
        end
        local relative = entry.filename:sub(#cwd + 2)
        items[#items + 1] = {
          label = ("%s:%d: %s"):format(relative, entry.lnum, entry.text),
          file = entry.filename,
          lnum = entry.lnum,
          col = entry.col,
        }
      end
      return items
    end,
    on_select = function(item)
      vim.cmd("edit " .. fn.fnameescape(item.file))
      pcall(api.nvim_win_set_cursor, 0, { item.lnum, math.max(item.col - 1, 0) })
    end,
  })
end

map("n", "<leader>/", function()
  grep(root_dir())
end, { desc = "Grep (Root Dir)" })
map("n", "<leader>sg", function()
  grep(root_dir())
end, { desc = "Grep (Root Dir)" })
map("n", "<leader>sG", function()
  grep(fn.getcwd())
end, { desc = "Grep (cwd)" })
map("n", "<leader>sw", function()
  grep(root_dir(), fn.expand("<cword>"))
end, { desc = "Word (Root Dir)" })
map("x", "<leader>sw", function()
  local start = fn.getpos("v")
  local finish = fn.getpos(".")
  local lines = fn.getregion(start, finish, { type = fn.mode() })
  grep(root_dir(), table.concat(lines, "\n"))
end, { desc = "Selection (Root Dir)" })

local function apply_replace(entries, needle, replacement)
  local by_file = {}
  for _, entry in ipairs(entries) do
    by_file[entry.filename] = by_file[entry.filename] or {}
    table.insert(by_file[entry.filename], entry)
  end
  local changed, skipped = 0, 0
  for file, list in pairs(by_file) do
    table.sort(list, function(a, b)
      if a.lnum ~= b.lnum then
        return a.lnum > b.lnum
      end
      return a.col > b.col
    end)
    local bufnr = fn.bufadd(file)
    fn.bufload(bufnr)
    local edited = false
    api.nvim_buf_call(bufnr, function()
      for _, entry in ipairs(list) do
        local line = api.nvim_buf_get_lines(bufnr, entry.lnum - 1, entry.lnum, false)[1]
        if line and line:sub(entry.col, entry.col + #needle - 1) == needle then
          if edited then
            pcall(vim.cmd, "undojoin")
          end
          api.nvim_buf_set_text(bufnr, entry.lnum - 1, entry.col - 1, entry.lnum - 1, entry.col - 1 + #needle, { replacement })
          changed = changed + 1
          edited = true
        else
          skipped = skipped + 1
        end
      end
    end)
  end
  return changed, skipped
end

local function replace(scope)
  if not has_tool("rg", "查找替换") then
    return
  end
  vim.ui.input({ prompt = "Find (literal): ", default = fn.expand("<cword>") }, function(needle)
    if not needle or needle == "" or needle:find("\n", 1, true) then
      return
    end
    vim.ui.input({ prompt = ("Replace %q with: "):format(needle), default = "" }, function(replacement)
      if replacement == nil then
        return
      end
      local opts = { fixed = true, cwd = root_dir() }
      if scope == "buffer" then
        local path = api.nvim_buf_get_name(0)
        if path == "" then
          notify("当前缓冲区没有对应文件")
          return
        end
        opts.paths = { path }
      end
      local entries = rg_entries(needle, opts)
      if #entries == 0 then
        notify("没有匹配：" .. needle)
        return
      end
      fn.setqflist({}, " ", { title = "Replace: " .. needle, items = entries })
      vim.cmd("copen")
      vim.ui.input({ prompt = ("%d matches, replace? [y/N]: "):format(#entries) }, function(answer)
        if not answer or not answer:lower():match("^y") then
          return
        end
        local changed, skipped = apply_replace(entries, needle, replacement)
        notify(("已替换 %d 处，跳过 %d 处，改动未保存"):format(changed, skipped))
      end)
    end)
  end)
end

map("n", "<leader>sr", function()
  replace("project")
end, { desc = "Replace in Project" })
map("n", "<leader>sF", function()
  replace("buffer")
end, { desc = "Replace in Buffer" })

local leader_group_names = {
  b = "Buffer",
  c = "Code",
  d = "Diagnostics",
  f = "File / Find",
  g = "Git",
  q = "Quit / Session",
  s = "Search",
  t = "Toggle",
  u = "UI / Toggle",
  w = "Window",
  x = "Diagnostics / Quickfix",
  ["<Tab>"] = "Tabs",
}

local function leader_maps(mode)
  local maps = {}
  for _, item in ipairs(api.nvim_get_keymap(mode)) do
    if item.lhs:sub(1, 1) == " " and #item.lhs > 1 then
      maps[item.lhs] = item
    end
  end
  for _, item in ipairs(api.nvim_buf_get_keymap(0, mode)) do
    if item.lhs:sub(1, 1) == " " and #item.lhs > 1 then
      maps[item.lhs] = item
    end
  end
  return maps
end

local function next_token(rest)
  return rest:match("^<[^>]+>") or rest:sub(1, 1)
end

local function leader_menu(mode)
  local maps = leader_maps(mode)
  local prefix = " "
  local menu_buf = api.nvim_create_buf(false, true)
  local menu_win = nil
  local shown = false

  local function close_menu()
    if menu_win and api.nvim_win_is_valid(menu_win) then
      api.nvim_win_close(menu_win, true)
    end
    menu_win = nil
  end

  local function show_menu()
    local items = {}
    for lhs, item in pairs(maps) do
      if lhs:sub(1, #prefix) == prefix and #lhs > #prefix then
        local token = next_token(lhs:sub(#prefix + 1))
        local exact = lhs == prefix .. token
        if not items[token] then
          items[token] = { desc = exact and (item.desc or "") or (leader_group_names[token] or "+more"), group = not exact }
        elseif exact and not items[token].group then
          items[token].desc = item.desc or items[token].desc
        end
      end
    end
    local tokens = {}
    for token in pairs(items) do
      tokens[#tokens + 1] = token
    end
    table.sort(tokens, function(a, b)
      return a:lower() < b:lower()
    end)
    local lines = {}
    for _, token in ipairs(tokens) do
      local label = token == " " and "<Space>" or token
      lines[#lines + 1] = (" %-8s %s%s"):format(label, items[token].group and "+ " or "  ", items[token].desc)
    end
    local width = 46
    local height = math.min(#lines, math.max(vim.o.lines - 6, 1))
    vim.bo[menu_buf].modifiable = true
    api.nvim_buf_set_lines(menu_buf, 0, -1, false, lines)
    vim.bo[menu_buf].modifiable = false
    local title = " Space" .. (prefix == " " and "" or " " .. prefix:sub(2)) .. " "
    local row = math.max(vim.o.lines - height - 3, 0)
    if menu_win and api.nvim_win_is_valid(menu_win) then
      api.nvim_win_set_config(menu_win, {
        relative = "editor",
        width = width,
        height = height,
        col = math.max(vim.o.columns - width - 1, 0),
        row = row,
        title = title,
      })
    else
      menu_win = api.nvim_open_win(menu_buf, false, {
        relative = "editor",
        width = width,
        height = height,
        col = math.max(vim.o.columns - width - 1, 0),
        row = row,
        style = "minimal",
        border = "rounded",
        title = title,
        focusable = false,
        zindex = 200,
      })
      vim.wo[menu_win].wrap = false
      vim.wo[menu_win].cursorline = false
      vim.wo[menu_win].winhighlight = "NormalFloat:NzpFloat,FloatBorder:NzpFloatBorder,FloatTitle:NzpFloatTitle"
    end
    shown = true
    vim.cmd("redraw")
  end

  local function execute(item)
    close_menu()
    if api.nvim_buf_is_valid(menu_buf) then
      api.nvim_buf_delete(menu_buf, { force = true })
    end
    vim.schedule(function()
      if mode == "x" then
        api.nvim_feedkeys("gv", "mx", false)
      end
      if item.callback then
        item.callback()
      elseif item.rhs and item.rhs ~= "" then
        api.nvim_feedkeys(api.nvim_replace_termcodes(item.rhs, true, false, true), item.noremap == 1 and "nt" or "mt", false)
      end
    end)
  end

  while true do
    show_menu()
    local ok, key = pcall(fn.getcharstr)
    if not ok or key == "\27" or key == "\3" then
      break
    end
    if key == "\127" or key == "\8" or key == "\128kb" then
      if #prefix > 1 then
        local rest = prefix:sub(2)
        local last = rest:match("<[^>]+>$") or rest:sub(-1)
        prefix = prefix:sub(1, #prefix - #last)
        shown = true
      else
        break
      end
    else
      local token = key == "\t" and "<Tab>" or key
      local candidate = prefix .. token
      local has_longer = false
      for lhs in pairs(maps) do
        if #lhs > #candidate and lhs:sub(1, #candidate) == candidate then
          has_longer = true
        end
      end
      if maps[candidate] and not has_longer then
        execute(maps[candidate])
        return
      elseif has_longer then
        prefix = candidate
        shown = true
      else
        break
      end
    end
  end
  close_menu()
  if api.nvim_buf_is_valid(menu_buf) then
    api.nvim_buf_delete(menu_buf, { force = true })
  end
end

map("n", "<Space>", function()
  leader_menu("n")
end, { desc = "Leader Menu", nowait = true })
map("x", "<Space>", function()
  leader_menu("x")
end, { desc = "Leader Menu", nowait = true })

local function float_cmdline(visual)
  local input = visual and "'<,'>" or ""
  local candidates = {}
  local candidate_index = 0
  local history_index = fn.histnr("cmd") + 1
  local buf = api.nvim_create_buf(false, true)
  local width = math.min(80, math.floor(vim.o.columns * 0.7))
  local window = api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = 1,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor(vim.o.lines / 3),
    style = "minimal",
    border = "rounded",
    title = " Command ",
    title_pos = "center",
    footer = " Tab 补全 · ↑↓ 历史 · Enter 执行 · Esc 取消 ",
    footer_pos = "center",
  })
  vim.wo[window].winhighlight = "NormalFloat:NzpFloat,FloatBorder:NzpFloatBorder,FloatTitle:NzpFloatTitle,FloatFooter:NzpFloatBorder,CursorLine:NzpFloatSelection"
  vim.wo[window].cursorline = false
  vim.wo[window].wrap = false
  local namespace = api.nvim_create_namespace("NzpCmdline")

  local function update()
    local lines = { "  : " .. input }
    if #candidates > 0 then
      lines[#lines + 1] = string.rep("─", width)
      for index, candidate in ipairs(candidates) do
        if index > 10 then
          break
        end
        lines[#lines + 1] = (index == candidate_index and "  ▸ " or "    ") .. candidate
      end
    end
    vim.bo[buf].modifiable = true
    api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    api.nvim_win_set_config(window, { height = #lines })
    api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
    api.nvim_buf_add_highlight(buf, namespace, "NzpFloatPrompt", 0, 0, 4)
    if candidate_index > 0 then
      api.nvim_buf_add_highlight(buf, namespace, "NzpFloatSelection", candidate_index + 1, 0, -1)
    end
    api.nvim_win_set_cursor(window, { 1, 4 + #input })
    vim.cmd("redraw")
  end

  local function close()
    if api.nvim_win_is_valid(window) then
      api.nvim_win_close(window, true)
    end
    if api.nvim_buf_is_valid(buf) then
      api.nvim_buf_delete(buf, { force = true })
    end
  end

  update()
  while true do
    local ok, key = pcall(fn.getcharstr)
    if not ok or key == "\27" or key == "\3" then
      close()
      return
    elseif key == "\r" or key == "\n" then
      local command = input
      close()
      if command ~= "" then
        fn.histadd("cmd", command)
        vim.schedule(function()
          local success, err = pcall(vim.cmd, command)
          if not success then
            vim.notify(tostring(err):gsub("^vim%.cmd:%d+: ", ""), vim.log.levels.WARN, { title = "Command" })
          end
        end)
      end
      return
    elseif key == "\127" or key == "\8" or key == "\128kb" then
      input = input:sub(1, -2)
      candidates = {}
      candidate_index = 0
      update()
    elseif key == "\21" then
      input = ""
      candidates = {}
      candidate_index = 0
      update()
    elseif key == "\t" then
      if #candidates == 0 then
        candidates = fn.getcompletion(input, "cmdline")
        candidate_index = 0
      end
      if #candidates == 1 then
        local prefix = input:match("^(.*[%s=])") or ""
        input = prefix .. candidates[1]
        candidates = {}
        candidate_index = 0
      elseif #candidates > 1 then
        candidate_index = candidate_index % math.min(#candidates, 10) + 1
        local prefix = input:match("^(.*[%s=])") or ""
        input = prefix .. candidates[candidate_index]
      end
      update()
    elseif key == "\128ku" then
      if history_index > 1 then
        history_index = history_index - 1
        input = fn.histget("cmd", history_index)
        candidates = {}
        candidate_index = 0
        update()
      end
    elseif key == "\128kd" then
      if history_index < fn.histnr("cmd") then
        history_index = history_index + 1
        input = fn.histget("cmd", history_index)
      else
        history_index = fn.histnr("cmd") + 1
        input = ""
      end
      candidates = {}
      candidate_index = 0
      update()
    elseif #key >= 1 and key:byte(1) >= 32 then
      input = input .. key
      candidates = {}
      candidate_index = 0
      update()
    end
  end
end

map("n", ":", function()
  float_cmdline(false)
end, { desc = "Command Line" })
map("x", ":", function()
  float_cmdline(true)
end, { desc = "Command Line" })
