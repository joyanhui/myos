-- Single-file Neovim config: no plugins, no downloads, no network access; optional external tools only enhance their own feature.

vim.o.loadplugins = false
vim.cmd("packadd matchit")
vim.cmd("runtime plugin/matchparen.vim")
vim.cmd("runtime plugin/editorconfig.lua")
vim.cmd("runtime plugin/osc52.lua")
vim.cmd("runtime plugin/man.lua")
vim.cmd("runtime plugin/shada.lua")

local api = vim.api
local fn = vim.fn
local is_windows = fn.has("win32") == 1

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.autoformat = true
local highlight_queries = {
  nix = [[
["assert" "in" "inherit" "let" "rec" "with" "if" "then" "else"] @keyword
(comment) @comment
(string_fragment) @string
(path_expression) @string
(uri_expression) @string
["." ";" ":" ","] @punctuation.delimiter
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
(variable_expression) @variable
(select_expression attrpath: (attrpath attr: (identifier) @variable.member))
(binding attrpath: (attrpath (identifier) @variable.member))
["=" "@" "?"] @operator
(integer_expression) @number
(float_expression) @number
]],
  zig = [[
["const" "var" "fn" "pub" "return" "if" "else" "while" "for" "switch" "struct" "enum" "union" "test" "comptime" "errdefer" "try" "catch" "orelse" "unreachable" "usingnamespace" "export" "extern" "inline" "noinline" "async" "await" "suspend" "resume" "break" "continue"] @keyword
(comment) @comment
(string) @string
(character) @string
(integer) @number
(float) @number
(boolean) @boolean
(null) @constant.builtin
(identifier) @variable
(field_expression member: (identifier) @variable.member)
(call_expression function: (identifier) @function.call)
]],
  go = [[
["package" "import" "func" "var" "const" "type" "struct" "interface" "map" "chan" "go" "return" "if" "else" "for" "range" "switch" "case" "default" "select" "break" "continue" "fallthrough" "goto"] @keyword
(comment) @comment
(interpreted_string_literal) @string
(raw_string_literal) @string
(rune_literal) @string
(int_literal) @number
(float_literal) @number
(true) @boolean
(false) @boolean
(nil) @constant.builtin
(identifier) @variable
(field_identifier) @variable.member
(call_expression function: (identifier) @function.call)
(type_identifier) @type
]],
  rust = [[
["fn" "let" "mut" "pub" "struct" "enum" "impl" "trait" "for" "in" "if" "else" "match" "return" "use" "mod" "const" "static" "move" "where" "type" "unsafe" "async" "await" "dyn" "loop" "while" "break" "continue" "crate" "self" "super"] @keyword
(line_comment) @comment
(block_comment) @comment
(string_literal) @string
(char_literal) @string
(integer_literal) @number
(float_literal) @number
(boolean_literal) @boolean
(identifier) @variable
(field_identifier) @variable.member
(call_expression function: (identifier) @function.call)
(type_identifier) @type
(macro_invocation macro: (identifier) @function.macro)
]],
  python = [[
["def" "class" "return" "if" "elif" "else" "for" "while" "import" "from" "as" "with" "try" "except" "finally" "raise" "pass" "break" "continue" "lambda" "yield" "global" "nonlocal" "assert" "del" "in" "is" "not" "and" "or" "async" "await"] @keyword
(comment) @comment
(string) @string
(integer) @number
(float) @number
(true) @boolean
(false) @boolean
(none) @constant.builtin
(identifier) @variable
(attribute attribute: (identifier) @variable.member)
(call function: (identifier) @function.call)
]],
  javascript = [[
["const" "let" "var" "function" "return" "if" "else" "for" "while" "do" "switch" "case" "default" "break" "continue" "class" "extends" "new" "delete" "typeof" "instanceof" "in" "of" "try" "catch" "finally" "throw" "import" "export" "from" "async" "await" "yield" "static" "get" "set"] @keyword
(comment) @comment
(string) @string
(template_string) @string
(number) @number
(true) @boolean
(false) @boolean
(null) @constant.builtin
(undefined) @constant.builtin
(identifier) @variable
(property_identifier) @variable.member
(call_expression function: (identifier) @function.call)
]],
  typescript = [[
["const" "let" "var" "function" "return" "if" "else" "for" "while" "switch" "case" "default" "break" "continue" "class" "extends" "new" "try" "catch" "finally" "throw" "import" "export" "from" "async" "await" "interface" "type" "enum" "namespace" "public" "private" "protected" "readonly" "abstract" "implements" "declare"] @keyword
(comment) @comment
(string) @string
(template_string) @string
(number) @number
(true) @boolean
(false) @boolean
(null) @constant.builtin
(identifier) @variable
(property_identifier) @variable.member
(call_expression function: (identifier) @function.call)
(type_identifier) @type
]],
  json = [[
(string) @string
(number) @number
(true) @boolean
(false) @boolean
(null) @constant.builtin
(pair key: (string) @variable.member)
]],
  yaml = [[
(block_mapping_pair key: (flow_node) @variable.member)
(string_scalar) @string
(integer_scalar) @number
(float_scalar) @number
(boolean_scalar) @boolean
(null_scalar) @constant.builtin
(comment) @comment
]],
  toml = [[
(bare_key) @variable.member
(quoted_key) @variable.member
(string) @string
(integer) @number
(float) @number
(boolean) @boolean
(comment) @comment
(table_header) @type
]],
  bash = [[
["if" "then" "else" "elif" "fi" "for" "while" "until" "do" "done" "case" "esac" "function" "in" "return" "local" "export" "readonly" "declare" "typeset" "shift" "break" "continue"] @keyword
(comment) @comment
(string) @string
(raw_string) @string
(number) @number
(variable_name) @variable
(command_name) @function.call
]],
  html = [[
(tag_name) @tag
(attribute_name) @tag.attribute
(attribute_value) @string
(comment) @comment
(doctype) @keyword
]],
  nim = [[
["proc" "func" "type" "object" "enum" "tuple" "var" "let" "const" "if" "elif" "else" "case" "of" "when" "for" "while" "return" "import" "export" "from" "try" "except" "finally" "raise" "break" "continue"] @keyword
(comment) @comment
(identifier) @variable
]],
  odin = [[
["package" "import" "proc" "struct" "enum" "union" "if" "else" "for" "switch" "case" "return" "break" "continue" "fallthrough" "in" "not_in" "do" "using" "foreign" "cast" "transmute" "auto_cast" "or_return" "or_else" "or_break" "or_continue"] @keyword
(comment) @comment
(string) @string
(rune) @string
(integer) @number
(float) @number
(boolean) @boolean
(nil) @constant.builtin
(identifier) @variable
]],
}
for language, query in pairs(highlight_queries) do
  if #vim.treesitter.query.get_files(language, "highlights") == 0 then
    pcall(vim.treesitter.query.set, language, "highlights", query)
  end
end
vim.g.markdown_syntax_conceal = 0
pcall(function()
  local files = vim.treesitter.query.get_files("markdown", "highlights")
  local text = table.concat(vim.fn.readfile(files[1]), "\n")
  vim.treesitter.query.set("markdown", "highlights", text:gsub('%(#set! conceal ""%)', ""):gsub('%(#set! conceal_lines ""%)', ""))
end)
vim.g.markdown_recommended_style = 0
vim.filetype.add({ extension = { json5 = "json5", tel = "netlist", tle = "netlist" } })

local function notify(message)
  vim.notify(tostring(message), vim.log.levels.INFO, { title = "nvim_init_zero_plus" })
end

local function notify_missing_tool(tool, feature)
  vim.notify(("%s is not installed, %s unavailable"):format(tool, feature), vim.log.levels.WARN, { title = "nvim_init_zero_plus" })
  return false
end

local function has_external_tool(tool, feature)
  if fn.executable(tool) == 1 then
    return true
  end
  return notify_missing_tool(tool, feature)
end

local menu_registry = {}
local function register_menu_key(mode, keys, action, options)
  local normalized = keys:gsub("^<leader>", " ")
  if normalized == keys and not keys:match("^[gz%[%]][^%s]") then
    return false
  end
  local modes = type(mode) == "table" and mode or { mode }
  for _, item in ipairs(modes) do
    menu_registry[item] = menu_registry[item] or {}
    menu_registry[item][normalized] = {
      lhs = normalized,
      desc = options and options.desc or "",
      callback = type(action) == "function" and action or nil,
      rhs = type(action) == "string" and action or nil,
      noremap = 1,
    }
  end
  return true
end
local keymap = function(mode, keys, action, options)
  options = options or {}
  if register_menu_key(mode, keys, action, options) then
    return
  end
  vim.keymap.set(mode, keys, action, options)
end

local autocmd_group = api.nvim_create_augroup("NzpCore", { clear = true })

local Buffers, Diagnostics, Float, Format, Icons, Language, LeaderMenu, Search, Session, Tools, Tree = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}

local binary_extensions = { exe = true, dll = true, so = true, dylib = true, o = true, a = true, obj = true, lib = true, bin = true, raw = true, dat = true, zip = true, tar = true, gz = true, xz = true, bz2 = true, zst = true, rar = true, ["7z"] = true, deb = true, rpm = true, apk = true, ipa = true, iso = true, img = true, dmg = true, msi = true, class = true, jar = true, war = true, pyc = true, wasm = true, elf = true, ko = true, sys = true, com = true, db = true, sqlite = true, sqlite3 = true, ttf = true, otf = true, woff = true, woff2 = true, mp3 = true, flac = true, wav = true, ogg = true, m4a = true, aac = true, doc = true, docx = true, xls = true, xlsx = true, ppt = true, pptx = true }
local preview_extensions = { png = true, jpg = true, jpeg = true, jfif = true, gif = true, bmp = true, webp = true, tiff = true, tif = true, heic = true, heif = true, avif = true, ico = true, cur = true, svg = true, jxl = true, jp2 = true, psd = true, tga = true, pdf = true, mp4 = true, mkv = true, webm = true, mov = true, avi = true, m4v = true, flv = true, wmv = true }
local function is_binary_file(path)
  local extension = fn.fnamemodify(path, ":e"):lower()
  if preview_extensions[extension] then
    return false
  end
  if binary_extensions[extension] then
    return true
  end
  local handle = io.open(path, "rb")
  if not handle then
    return false
  end
  local head = handle:read(8192) or ""
  handle:close()
  return head:find("%z") ~= nil
end
local function open_in_main_window(path)
  if is_binary_file(path) then
    local buffer = api.nvim_create_buf(false, true)
    local message = " Binary file, not opened: " .. fn.fnamemodify(path, ":t") .. " "
    local width = math.min(vim.o.columns - 4, #message + 2)
    local window = Float.make(buffer, width, 1, math.floor((vim.o.columns - width) / 2), math.floor(vim.o.lines / 2), "Binary File", " q close ")
    api.nvim_buf_set_lines(buffer, 0, -1, false, { message })
    vim.bo[buffer].modifiable = false
    keymap("n", "q", function() Float.close(buffer, window) end, { buffer = buffer, desc = "Close" })
    keymap("n", "<Esc>", function() Float.close(buffer, window) end, { buffer = buffer, desc = "Close" })
    vim.defer_fn(function()
      if api.nvim_win_is_valid(window) then Float.close(buffer, window) end
    end, 2500)
    return
  end
  for _, window in ipairs(api.nvim_tabpage_list_wins(0)) do
    if window ~= Tree.window and api.nvim_win_get_config(window).relative == "" then
      api.nvim_set_current_win(window)
      vim.cmd("edit " .. fn.fnameescape(path))
      return
    end
  end
  vim.cmd("vsplit")
  vim.cmd("edit " .. fn.fnameescape(path))
end

local function workspace_root()
  return vim.fs.root(0, { ".git" }) or fn.getcwd()
end

vim.o.autowrite = true
vim.o.completeopt = "menu,menuone,noselect,popup,fuzzy"
vim.o.conceallevel = 2
vim.o.confirm = true
vim.o.cursorline = true
vim.o.expandtab = true
vim.o.fillchars = "foldopen:,foldclose:,fold: ,foldsep:│,diff:╱,eob: "
vim.o.foldcolumn = "1"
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
vim.o.showtabline = 0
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
vim.o.ttimeoutlen = 10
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
local Theme = {}
Theme.palette = {
  base = "#1e1e2e", mantle = "#181825", crust = "#11111b", text = "#cdd6f4",
  subtext = "#a6adc8", overlay = "#6c7086", surface = "#313244", surface1 = "#45475a",
  blue = "#89b4fa", lavender = "#b4befe", sapphire = "#74c7ec", sky = "#89dceb",
  teal = "#94e2d5", green = "#a6e3a1", yellow = "#f9e2af", peach = "#fab387",
  maroon = "#eba0ac", red = "#f38ba8", mauve = "#cba6f7", pink = "#f5c2e7",
  flamingo = "#f2cdcd", rosewater = "#f5e0dc",
}
for group, options in pairs({
  ["Normal"] = { bg = Theme.palette.base, fg = Theme.palette.text }, ["NormalNC"] = { bg = Theme.palette.base, fg = Theme.palette.text },
  ["NormalFloat"] = { bg = Theme.palette.mantle, fg = Theme.palette.text }, ["FloatBorder"] = { bg = Theme.palette.mantle, fg = Theme.palette.blue },
  ["FloatTitle"] = { bg = Theme.palette.mantle, fg = Theme.palette.blue, bold = true }, ["SignColumn"] = { bg = Theme.palette.base },
  ["LineNr"] = { bg = Theme.palette.base, fg = Theme.palette.surface1 }, ["CursorLineNr"] = { bg = Theme.palette.surface, fg = Theme.palette.lavender, bold = true },
  ["CursorLine"] = { bg = Theme.palette.surface }, ["CursorColumn"] = { bg = Theme.palette.surface },
  ["ColorColumn"] = { bg = Theme.palette.surface }, ["Visual"] = { bg = Theme.palette.surface1 },
  ["Search"] = { bg = Theme.palette.yellow, fg = Theme.palette.crust }, ["IncSearch"] = { bg = Theme.palette.peach, fg = Theme.palette.crust },
  ["CurSearch"] = { bg = Theme.palette.peach, fg = Theme.palette.crust }, ["MatchParen"] = { bg = Theme.palette.surface1, fg = Theme.palette.peach, bold = true },
  ["StatusLine"] = { bg = Theme.palette.mantle, fg = Theme.palette.text }, ["StatusLineNC"] = { bg = Theme.palette.mantle, fg = Theme.palette.overlay },
  ["TabLine"] = { bg = Theme.palette.mantle, fg = Theme.palette.subtext }, ["TabLineSel"] = { bg = Theme.palette.surface, fg = Theme.palette.text, bold = true },
  ["TabLineFill"] = { bg = Theme.palette.crust }, ["WinSeparator"] = { fg = Theme.palette.surface1 },
  ["VertSplit"] = { fg = Theme.palette.surface1 }, ["Pmenu"] = { bg = Theme.palette.mantle, fg = Theme.palette.text },
  ["PmenuSel"] = { bg = Theme.palette.surface, fg = Theme.palette.text, bold = true }, ["PmenuSbar"] = { bg = Theme.palette.surface },
  ["PmenuThumb"] = { bg = Theme.palette.surface1 }, ["WildMenu"] = { bg = Theme.palette.surface, fg = Theme.palette.text },
  ["Folded"] = { bg = Theme.palette.surface, fg = Theme.palette.subtext }, ["NonText"] = { fg = Theme.palette.surface1 },
  ["SpecialKey"] = { fg = Theme.palette.surface1 }, ["Directory"] = { fg = Theme.palette.blue, bold = true },
  ["Title"] = { fg = Theme.palette.blue, bold = true }, ["Bold"] = { bold = true }, ["Question"] = { fg = Theme.palette.green },
  ["MoreMsg"] = { fg = Theme.palette.green }, ["WarningMsg"] = { fg = Theme.palette.yellow },
  ["ErrorMsg"] = { fg = Theme.palette.red, bold = true }, ["Comment"] = { fg = Theme.palette.overlay, italic = true },
  ["String"] = { fg = Theme.palette.green }, ["Character"] = { fg = Theme.palette.green },
  ["Number"] = { fg = Theme.palette.peach }, ["Boolean"] = { fg = Theme.palette.peach },
  ["Float"] = { fg = Theme.palette.peach }, ["Constant"] = { fg = Theme.palette.peach },
  ["Identifier"] = { fg = Theme.palette.text }, ["Function"] = { fg = Theme.palette.blue },
  ["Statement"] = { fg = Theme.palette.mauve }, ["Keyword"] = { fg = Theme.palette.mauve },
  ["Conditional"] = { fg = Theme.palette.mauve }, ["Repeat"] = { fg = Theme.palette.mauve },
  ["Label"] = { fg = Theme.palette.sapphire }, ["Operator"] = { fg = Theme.palette.sky },
  ["PreProc"] = { fg = Theme.palette.pink }, ["Include"] = { fg = Theme.palette.mauve },
  ["Type"] = { fg = Theme.palette.yellow }, ["StorageClass"] = { fg = Theme.palette.yellow },
  ["Structure"] = { fg = Theme.palette.yellow }, ["Typedef"] = { fg = Theme.palette.yellow },
  ["Special"] = { fg = Theme.palette.pink }, ["Delimiter"] = { fg = Theme.palette.subtext },
  ["Todo"] = { bg = Theme.palette.yellow, fg = Theme.palette.crust, bold = true }, ["Underlined"] = { fg = Theme.palette.blue, underline = true },
  ["DiagnosticError"] = { fg = Theme.palette.red }, ["DiagnosticWarn"] = { fg = Theme.palette.yellow },
  ["DiagnosticInfo"] = { fg = Theme.palette.sapphire }, ["DiagnosticHint"] = { fg = Theme.palette.teal },
  ["DiagnosticUnderlineError"] = { undercurl = true, sp = Theme.palette.red }, ["DiagnosticUnderlineWarn"] = { undercurl = true, sp = Theme.palette.yellow },
  ["DiagnosticUnderlineInfo"] = { undercurl = true, sp = Theme.palette.sapphire }, ["DiagnosticUnderlineHint"] = { undercurl = true, sp = Theme.palette.teal },
  ["DiffAdd"] = { bg = "#2a3a2e", fg = Theme.palette.green }, ["DiffChange"] = { bg = "#2e2a3a", fg = Theme.palette.yellow },
  ["DiffDelete"] = { bg = "#3a2a32", fg = Theme.palette.red }, ["DiffText"] = { bg = "#3a3550", fg = Theme.palette.text, bold = true },
  ["@variable"] = { fg = Theme.palette.text }, ["@variable.parameter"] = { fg = Theme.palette.maroon, italic = true },
  ["@variable.member"] = { fg = Theme.palette.lavender }, ["@property"] = { fg = Theme.palette.lavender },
  ["@function"] = { fg = Theme.palette.blue }, ["@function.call"] = { fg = Theme.palette.blue },
  ["@function.builtin"] = { fg = Theme.palette.peach }, ["@keyword"] = { fg = Theme.palette.mauve },
  ["@keyword.operator"] = { fg = Theme.palette.mauve }, ["@string"] = { fg = Theme.palette.green },
  ["@number"] = { fg = Theme.palette.peach }, ["@boolean"] = { fg = Theme.palette.peach },
  ["@constant"] = { fg = Theme.palette.peach }, ["@constant.builtin"] = { fg = Theme.palette.peach },
  ["@type"] = { fg = Theme.palette.yellow }, ["@type.builtin"] = { fg = Theme.palette.yellow },
  ["@operator"] = { fg = Theme.palette.sky }, ["@punctuation.bracket"] = { fg = Theme.palette.subtext },
  ["@punctuation.delimiter"] = { fg = Theme.palette.subtext }, ["@comment"] = { fg = Theme.palette.overlay, italic = true },
  ["@tag"] = { fg = Theme.palette.mauve }, ["@tag.attribute"] = { fg = Theme.palette.lavender, italic = true },
  ["@markup.heading"] = { fg = Theme.palette.blue, bold = true }, ["@markup.link"] = { fg = Theme.palette.blue, underline = true },
  ["@markup.raw"] = { fg = Theme.palette.green }, ["NzpFloat"] = { bg = Theme.palette.mantle, fg = Theme.palette.text },
  ["NzpFloatBorder"] = { bg = Theme.palette.mantle, fg = Theme.palette.blue }, ["NzpFloatTitle"] = { bg = Theme.palette.mantle, fg = Theme.palette.blue, bold = true },
  ["NzpFloatSelection"] = { bg = Theme.palette.surface, fg = Theme.palette.text, bold = true }, ["NzpFloatPrompt"] = { bg = Theme.palette.mantle, fg = Theme.palette.blue, bold = true },
  ["NzpTreeDir"] = { fg = Theme.palette.blue, bold = true }, ["NzpTreeFile"] = { fg = Theme.palette.text },
  ["NzpTreeRoot"] = { fg = Theme.palette.mauve, bold = true },
  ["NzpGitModified"] = { fg = Theme.palette.yellow }, ["NzpGitUntracked"] = { fg = Theme.palette.green },
  ["NzpGitAdded"] = { fg = Theme.palette.green }, ["NzpGitDeleted"] = { fg = Theme.palette.red },
  ["NzpGitRenamed"] = { fg = Theme.palette.blue }, ["NzpGitConflict"] = { fg = Theme.palette.red, bold = true },
}) do
  api.nvim_set_hl(0, group, options)
end

api.nvim_set_hl(0, "NzpCode", { bg = Theme.palette.surface })
for _, group in ipairs({ "Normal", "NormalNC", "SignColumn", "LineNr", "CursorLineNr", "EndOfBuffer", "FoldColumn" }) do
  local highlight = api.nvim_get_hl(0, { name = group })
  highlight.bg = nil
  api.nvim_set_hl(0, group, highlight)
end

vim.o.clipboard = ""
local function setup_system_clipboard()
  if vim.env.SSH_CONNECTION or vim.env.SSH_TTY or vim.env.TMUX then
    vim.g.clipboard = "osc52"
    return
  end
  local providers = {
    { tool = "wl-copy", copy = { "wl-copy", "--type", "text/plain" }, paste = { "wl-paste", "--no-newline" } },
    { tool = "xclip", copy = { "xclip", "-selection", "clipboard" }, paste = { "xclip", "-selection", "clipboard", "-o" } },
    { tool = "xsel", copy = { "xsel", "--clipboard", "--input" }, paste = { "xsel", "--clipboard", "--output" } },
    { tool = "pbcopy", copy = { "pbcopy" }, paste = { "pbpaste" } },
    { tool = "win32yank.exe", copy = { "win32yank.exe", "-i", "--crlf" }, paste = { "win32yank.exe", "-o", "--lf" } },
    { tool = "clip.exe", copy = { "clip.exe" }, paste = { "powershell.exe", "-NoProfile", "-Command", "Get-Clipboard" } },
  }
  for _, provider in ipairs(providers) do
    if fn.executable(provider.tool) == 1 then
      vim.g.clipboard = {
        name = provider.tool,
        copy = { ["+"] = provider.copy, ["*"] = provider.copy },
        paste = { ["+"] = provider.paste, ["*"] = provider.paste },
        cache_enabled = 0,
      }
      return
    end
  end
  vim.g.clipboard = "osc52"
end
setup_system_clipboard()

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

Buffers.order = {}
Buffers.pinned = {}
function Buffers.ordered()
  local listed = {}
  for _, buffer in ipairs(api.nvim_list_bufs()) do
    if vim.bo[buffer].buflisted then
      listed[buffer] = true
    end
  end
  local order = {}
  for _, buffer in ipairs(Buffers.order) do
    if listed[buffer] then
      order[#order + 1] = buffer
      listed[buffer] = nil
    end
  end
  for _, buffer in ipairs(api.nvim_list_bufs()) do
    if listed[buffer] then
      order[#order + 1] = buffer
    end
  end
  Buffers.order = order
  local result = {}
  for _, buffer in ipairs(order) do
    if Buffers.pinned[buffer] then
      result[#result + 1] = buffer
    end
  end
  for _, buffer in ipairs(order) do
    if not Buffers.pinned[buffer] then
      result[#result + 1] = buffer
    end
  end
  return result
end

function _G.NzpBufferClick(buffer, _, button)
  if not api.nvim_buf_is_valid(buffer) then
    return
  end
  if button == "m" then
    _G.NzpBufferCloseClick(buffer)
  elseif button == "l" then
    if vim.bo[api.nvim_get_current_buf()].filetype == "nzp-tree" then
      vim.cmd("wincmd p")
    end
    api.nvim_set_current_buf(buffer)
  end
end

function _G.NzpBufferCloseClick(buffer)
  if not api.nvim_buf_is_valid(buffer) then
    return
  end
  if buffer == api.nvim_get_current_buf() then
    vim.cmd("bprevious")
    if api.nvim_get_current_buf() == buffer then
      vim.cmd("enew")
    end
  end
  pcall(api.nvim_buf_delete, buffer, {})
end

function _G.NzpTabline()
  local parts = {}
  for _, buffer in ipairs(Buffers.ordered()) do
    local name = api.nvim_buf_get_name(buffer)
    name = name == "" and "[No Name]" or fn.fnamemodify(name, ":t")
    name = name:gsub("%%", "%%%%")
    if Buffers.pinned[buffer] then
      name = "◆ " .. name
    end
    if vim.bo[buffer].modified then
      name = name .. " [+]"
    end
    local highlight = buffer == api.nvim_get_current_buf() and "%#TabLineSel#" or "%#TabLine#"
    parts[#parts + 1] = highlight .. "%" .. buffer .. "@v:lua.NzpBufferClick@ " .. name .. " %X"
    parts[#parts + 1] = highlight .. "%" .. buffer .. "@v:lua.NzpBufferCloseClick@× %X"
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
local function update_tabline_visibility()
  local count = 0
  for _, buffer in ipairs(api.nvim_list_bufs()) do
    if vim.bo[buffer].buflisted and vim.bo[buffer].buftype == "" and api.nvim_buf_get_name(buffer) ~= "" then
      count = count + 1
    end
  end
  vim.o.showtabline = (count > 1 or #api.nvim_list_tabpages() > 1) and 2 or 0
end
api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufWipeout", "BufEnter", "TabNew", "TabClosed", "VimEnter" }, {
  group = autocmd_group,
  callback = function()
    vim.schedule(update_tabline_visibility)
  end,
})

api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = autocmd_group,
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

api.nvim_create_autocmd("TextYankPost", {
  group = autocmd_group,
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})

api.nvim_create_autocmd("VimResized", {
  group = autocmd_group,
  callback = function()
    local current_tab = fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

api.nvim_create_autocmd("BufReadPost", {
  group = autocmd_group,
  callback = function(event)
    if vim.bo[event.buf].filetype == "gitcommit" or vim.b[event.buf].nzp_last_loc then
      return
    end
    vim.b[event.buf].nzp_last_loc = true
    local mark = api.nvim_buf_get_mark(event.buf, '"')
    if mark[1] > 0 and mark[1] <= api.nvim_buf_line_count(event.buf) then
      pcall(api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

api.nvim_create_autocmd("FileType", {
  group = autocmd_group,
  pattern = { "checkhealth", "help", "lspinfo", "notify", "qf" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(api.nvim_buf_delete, event.buf, { force = true })
      end, { buffer = event.buf, silent = true, desc = "Quit buffer" })
    end)
  end,
})

api.nvim_create_autocmd("FileType", {
  group = autocmd_group,
  pattern = { "man" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
  end,
})

api.nvim_create_autocmd("FileType", {
  group = autocmd_group,
  callback = function(event)
    local text_filetypes = { text = true, plaintex = true, typst = true, gitcommit = true, markdown = true }
    vim.opt_local.spell = false
    if text_filetypes[event.match] then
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
  group = autocmd_group,
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

api.nvim_create_autocmd("BufEnter", {
  group = autocmd_group,
  callback = function(event)
    if vim.bo[event.buf].buftype == "" and vim.bo[event.buf].filetype ~= "lyn-welcome" then
      vim.wo.number = vim.g.line_numbers ~= false
      vim.wo.relativenumber = vim.g.line_numbers ~= false
      vim.wo.signcolumn = "yes"
      vim.wo.cursorline = true
    end
  end,
})

api.nvim_create_autocmd("BufWritePre", {
  group = autocmd_group,
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    fn.mkdir(fn.fnamemodify(file, ":p:h"), "p")
  end,
})


function Buffers.cycle(step)
  local buffers = Buffers.ordered()
  if #buffers == 0 then
    return
  end
  local current = api.nvim_get_current_buf()
  for index, buffer in ipairs(buffers) do
    if buffer == current then
      api.nvim_set_current_buf(buffers[(index - 1 + step) % #buffers + 1])
      return
    end
  end
  api.nvim_set_current_buf(buffers[1])
end


function Buffers.move(step)
  local buffers = Buffers.ordered()
  local current = api.nvim_get_current_buf()
  for index, buffer in ipairs(buffers) do
    if buffer == current then
      local target = buffers[index + step]
      if target and (Buffers.pinned[target] or false) == (Buffers.pinned[current] or false) then
        local order_index = {}
        for position, entry in ipairs(Buffers.order) do
          order_index[entry] = position
        end
        local from, to = order_index[current], order_index[target]
        Buffers.order[from], Buffers.order[to] = Buffers.order[to], Buffers.order[from]
        vim.cmd("redrawtabline")
      end
      return
    end
  end
end



function Buffers.delete(buffers)
  local current = api.nvim_get_current_buf()
  for _, buffer in ipairs(buffers) do
    if buffer ~= current and not Buffers.pinned[buffer] then
      pcall(api.nvim_buf_delete, buffer, {})
    end
  end
end

function Buffers.delete_side(side)
  local buffers = Buffers.ordered()
  local current = api.nvim_get_current_buf()
  local targets, seen = {}, false
  for _, buffer in ipairs(buffers) do
    if buffer == current then
      seen = true
    elseif (side == "left") ~= seen then
      targets[#targets + 1] = buffer
    end
  end
  Buffers.delete(targets)
end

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



Icons.mode = (function()
  local term = vim.env.TERM or ""
  if term == "" or term == "dumb" or term == "linux" then
    return "ascii"
  end
  if fn.executable("fc-list") == 1 then
    return fn.system("fc-list"):lower():find("nerd", 1, true) and "nerd" or "text"
  end
  return "text"
end)()
Icons.use_nerd_font = Icons.mode == "nerd"

Icons.by_extension = {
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
Icons.by_name = {
  [".gitignore"] = { "\u{f1d3}", "#fab387" }, [".git"] = { "\u{f1d3}", "#fab387" },
  ["flake.lock"] = { "\u{f313}", "#89b4fa" }, ["Cargo.toml"] = { "\u{e7a8}", "#fab387" },
  ["go.mod"] = { "\u{e627}", "#89dceb" }, ["package.json"] = { "\u{e60b}", "#a6e3a1" },
  ["Dockerfile"] = { "\u{f308}", "#89b4fa" }, ["Makefile"] = { "\u{e795}", "#a6adc8" },
  ["LICENSE"] = { "\u{f15c}", "#f9e2af" }, ["README.md"] = { "\u{e73e}", "#89b4fa" },
}

function Icons.for_entry(name, is_dir, open)
  if is_dir then
    if Icons.use_nerd_font then
      return open and "\u{f07c}" or "\u{f07b}", "#89b4fa"
    end
    return Icons.mode == "ascii" and "+" or "■", "#89b4fa"
  end
  local icon = Icons.by_name[name] or Icons.by_extension[name:match("%.([^.]+)$") or ""]
  if icon then
    return Icons.use_nerd_font and icon[1] or (Icons.mode == "ascii" and "*" or "●"), icon[2]
  end
  return Icons.use_nerd_font and "\u{f15b}" or (Icons.mode == "ascii" and "-" or "○"), "#a6adc8"
end

GitStatus = {}
Tree.buffer, Tree.window, Tree.root, Tree.kind, Tree.expanded, Tree.entries = nil, nil, nil, nil, {}, {}

function GitStatus.for_directory(directory)
  local status = {}
  if fn.executable("git") == 0 then
    return status
  end
  local root = fn.systemlist({ "git", "-C", directory, "rev-parse", "--show-toplevel" })[1]
  if vim.v.shell_error ~= 0 or not root then
    return status
  end
  for _, line in ipairs(fn.systemlist({ "git", "-C", root, "status", "--porcelain=v1", "--untracked-files=all" })) do
    local code, path = line:sub(1, 2), line:sub(4)
    path = path:match(".* %-> (.*)") or path
    local group = code == "??" and "NzpGitUntracked"
      or (code:find("U") or code == "AA" or code == "DD") and "NzpGitConflict"
      or code:find("D") and "NzpGitDeleted"
      or code:find("R") and "NzpGitRenamed"
      or code:find("A") and "NzpGitAdded"
      or "NzpGitModified"
    local absolute = vim.fs.joinpath(root, path)
    status[absolute] = group
    local parent = fn.fnamemodify(absolute, ":h")
    while parent ~= root and #parent > #root do
      status[parent] = status[parent] or "NzpGitModified"
      parent = fn.fnamemodify(parent, ":h")
    end
  end
  return status
end

function Tree.render()
  if not (Tree.buffer and api.nvim_buf_is_valid(Tree.buffer)) then
    return
  end
  local root_icon = Icons.use_nerd_font and "\u{f07c}" or (Icons.mode == "ascii" and "+" or "■")
  local lines = { " " .. root_icon .. " " .. fn.fnamemodify(Tree.root, ":t") }
  Tree.entries = {}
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
      if name == ".git" or (not Tree.show_hidden and name:sub(1, 1) == ".") or (not Tree.show_ignored and Tree.ignored[path]) then
        goto continue
      end
      local is_dir = fn.isdirectory(path) == 1
      local indent = string.rep("  ", depth)
      local open = is_dir and Tree.expanded[path]
      local icon, color = Icons.for_entry(name, is_dir, open)
      local arrow = Icons.mode == "ascii" and (open and " v " or " > ") or (open and " ▾ " or " ▸ ")
      local prefix = indent .. (is_dir and arrow or "   ")
      Tree.entries[#Tree.entries + 1] = {
        path = path, name = name, is_dir = is_dir, depth = depth,
        icon_color = color, icon_start = #prefix, icon_end = #prefix + #icon,
      }
      lines[#lines + 1] = prefix .. icon .. " " .. name
      if open then
        walk(path, depth + 1)
      end
      ::continue::
    end
  end
  Tree.ignored = {}
  if not Tree.show_ignored and fn.executable("git") == 1 then
    for _, line in ipairs(fn.systemlist({ "git", "-C", Tree.root, "ls-files", "--others", "--ignored", "--exclude-standard", "--directory" })) do
      Tree.ignored[vim.fs.normalize(vim.fs.joinpath(Tree.root, (line:gsub("/$", ""))))] = true
    end
  end
  walk(Tree.root, 0)
  local git_status = GitStatus.for_directory(Tree.root)
  for _, entry in ipairs(Tree.entries) do
    entry.git_group = git_status[entry.path]
  end
  vim.bo[Tree.buffer].modifiable = true
  api.nvim_buf_set_lines(Tree.buffer, 0, -1, false, lines)
  vim.bo[Tree.buffer].modifiable = false
  local namespace = api.nvim_create_namespace("NzpTree")
  api.nvim_buf_clear_namespace(Tree.buffer, namespace, 0, -1)
  api.nvim_buf_add_highlight(Tree.buffer, namespace, "NzpTreeRoot", 0, 0, -1)
  for index, entry in ipairs(Tree.entries) do
    api.nvim_buf_add_highlight(Tree.buffer, namespace, entry.git_group or (entry.is_dir and "NzpTreeDir" or "NzpTreeFile"), index, entry.icon_end, -1)
    local highlight_group = "NzpIcon" .. entry.icon_color:sub(2)
    api.nvim_set_hl(0, highlight_group, { fg = entry.icon_color })
    api.nvim_buf_add_highlight(Tree.buffer, namespace, highlight_group, index, entry.icon_start, entry.icon_end)
  end
end

function Tree.entry()
  local line = api.nvim_win_get_cursor(0)[1]
  return Tree.entries[line - 1]
end

function Tree.open_file(path)
  open_in_main_window(path)
end

function Tree.confirm()
  local entry = Tree.entry()
  if not entry then
    return
  end
  if entry.is_dir then
    Tree.expanded[entry.path] = not Tree.expanded[entry.path] or nil
    local line = api.nvim_win_get_cursor(0)[1]
    Tree.render()
    pcall(api.nvim_win_set_cursor, Tree.window, { line, 0 })
  else
    Tree.open_file(entry.path)
  end
end

function Tree.close_directory()
  local entry = Tree.entry()
  if not entry then
    return
  end
  if entry.is_dir and Tree.expanded[entry.path] then
    Tree.expanded[entry.path] = nil
    local line = api.nvim_win_get_cursor(0)[1]
    Tree.render()
    pcall(api.nvim_win_set_cursor, Tree.window, { line, 0 })
    return
  end
  local parent = fn.fnamemodify(entry.path, ":h")
  for index, candidate in ipairs(Tree.entries) do
    if candidate.path == parent then
      api.nvim_win_set_cursor(Tree.window, { index + 1, 0 })
      return
    end
  end
end

function Tree.setup_buffer()
  Tree.buffer = api.nvim_create_buf(false, true)
  vim.bo[Tree.buffer].buftype = "nofile"
  vim.bo[Tree.buffer].bufhidden = "wipe"
  vim.bo[Tree.buffer].swapfile = false
  vim.bo[Tree.buffer].filetype = "nzp-tree"
  local function tree_keymap(keys, action, desc)
    vim.keymap.set("n", keys, action, { buffer = Tree.buffer, desc = desc })
  end
  tree_keymap("<CR>", Tree.confirm, "Open")
  tree_keymap("l", Tree.confirm, "Open")
  tree_keymap("o", Tree.confirm, "Open")
  tree_keymap("h", Tree.close_directory, "Close Directory")
  tree_keymap("<BS>", function()
    Tree.root = fn.fnamemodify(Tree.root, ":h")
    Tree.render()
  end, "Up")
  tree_keymap("q", function()
    if Tree.window and api.nvim_win_is_valid(Tree.window) then
      api.nvim_win_close(Tree.window, false)
    end
    Tree.window = nil
    Tree.kind = nil
  end, "Close")
  tree_keymap("R", Tree.render, "Refresh")
  tree_keymap("a", function()
    local entry = Tree.entry()
    local base = entry and (entry.is_dir and entry.path or fn.fnamemodify(entry.path, ":h")) or Tree.root
    Float.prompt("New File or Dir (end with / for dir)", "", function(value)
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
      Tree.expanded[base] = true
      Tree.render()
    end, base)
  end, "Add")
  tree_keymap("d", function()
    local entry = Tree.entry()
    if not entry then
      return
    end
    Float.confirm("Delete", "Delete " .. entry.name .. "?", function()
      fn.delete(entry.path, entry.is_dir and "rf" or "")
      Tree.render()
    end)
  end, "Delete")
  tree_keymap("r", function()
    local entry = Tree.entry()
    if not entry then
      return
    end
    Float.prompt("Rename", entry.name, function(value)
      if not value or value == "" or value == entry.name then
        return
      end
      fn.rename(entry.path, vim.fs.joinpath(fn.fnamemodify(entry.path, ":h"), value))
      Tree.render()
    end, fn.fnamemodify(entry.path, ":h"))
  end, "Rename")
  tree_keymap("H", function()
    Tree.show_hidden = not Tree.show_hidden
    Tree.render()
  end, "Toggle Hidden")
  tree_keymap("I", function()
    Tree.show_ignored = not Tree.show_ignored
    Tree.render()
  end, "Toggle Ignored")
  tree_keymap("<LeftMouse>", function()
    local pos = fn.getmousepos()
    if pos.winid == Tree.window and pos.line >= 1 then
      api.nvim_set_current_win(Tree.window)
      pcall(api.nvim_win_set_cursor, Tree.window, { pos.line, 0 })
    end
  end, "Select")
  tree_keymap("<2-LeftMouse>", function()
    local pos = fn.getmousepos()
    if pos.winid == Tree.window and pos.line >= 2 then
      api.nvim_set_current_win(Tree.window)
      pcall(api.nvim_win_set_cursor, Tree.window, { pos.line, 0 })
      Tree.confirm()
    end
  end, "Open")
end

function Tree.toggle(dir, kind)
  dir = vim.fs.normalize(dir)
  if Tree.window and api.nvim_win_is_valid(Tree.window) and Tree.kind == kind then
    api.nvim_win_close(Tree.window, false)
    Tree.window = nil
    Tree.kind = nil
    return
  end
  Tree.root = dir
  Tree.kind = kind
  if not (Tree.buffer and api.nvim_buf_is_valid(Tree.buffer)) then
    Tree.setup_buffer()
  end
  if Tree.window and api.nvim_win_is_valid(Tree.window) then
    api.nvim_set_current_win(Tree.window)
  else
    vim.cmd("topleft vertical split")
    Tree.window = api.nvim_get_current_win()
    api.nvim_win_set_buf(Tree.window, Tree.buffer)
    api.nvim_win_set_width(Tree.window, 34)
    vim.wo[Tree.window].winfixwidth = true
    vim.wo[Tree.window].number = false
    vim.wo[Tree.window].relativenumber = false
    vim.wo[Tree.window].signcolumn = "no"
    vim.wo[Tree.window].foldcolumn = "0"
    vim.wo[Tree.window].statuscolumn = ""
    vim.wo[Tree.window].cursorline = true
    vim.wo[Tree.window].wrap = false
    vim.wo[Tree.window].statusline = " Explorer"
    vim.wo[Tree.window].winhighlight = "CursorLine:NzpFloatSelection"
  end
  Tree.render()
  api.nvim_set_current_win(Tree.window)
  if not Tree.refresh_timer then
    Tree.refresh_timer = vim.uv.new_timer()
    Tree.refresh_timer:start(3000, 3000, vim.schedule_wrap(function()
      if Tree.window and api.nvim_win_is_valid(Tree.window) then
        Tree.render()
      end
    end))
  end
end
api.nvim_create_autocmd({ "FocusGained", "BufWritePost", "ShellCmdPost" }, {
  group = autocmd_group,
  callback = function()
    if Tree.window and api.nvim_win_is_valid(Tree.window) then
      Tree.render()
    end
  end,
})

api.nvim_create_autocmd("BufEnter", {
  group = autocmd_group,
  callback = function(event)
    local file = api.nvim_buf_get_name(event.buf)
    if file ~= "" and vim.bo[event.buf].filetype ~= "nzp-tree" and vim.bo[event.buf].buftype == "" then
      Tree.last_file_directory = fn.fnamemodify(file, ":p:h")
    end
  end,
})

function Tree.current_file_directory()
  local file = api.nvim_buf_get_name(0)
  if file == "" or vim.bo.filetype == "nzp-tree" then
    return Tree.last_file_directory or fn.getcwd()
  end
  return fn.fnamemodify(file, ":p:h")
end


function Float.make(buffer, width, height, col, row, title, footer)
  vim.b[buffer].previous_window = api.nvim_get_current_win()
  local window = api.nvim_open_win(buffer, true, {
    relative = "editor", width = width, height = height, col = col, row = row,
    style = "minimal", border = "rounded",
    title = " " .. title .. "", title_pos = "center",
    footer = footer, footer_pos = "center",
  })
  vim.wo[window].winhighlight = "NormalFloat:NzpFloat,FloatBorder:NzpFloatBorder,FloatTitle:NzpFloatTitle,FloatFooter:NzpFloatBorder,CursorLine:NzpFloatSelection"
  vim.wo[window].winblend = 12
  vim.wo[window].wrap = false
  return window
end

function Float.close(buffer, window)
  local previous = api.nvim_buf_is_valid(buffer) and vim.b[buffer].previous_window or nil
  if api.nvim_win_is_valid(window) then
    api.nvim_win_close(window, true)
  end
  if api.nvim_buf_is_valid(buffer) then
    api.nvim_buf_delete(buffer, { force = true })
  end
  if previous and api.nvim_win_is_valid(previous) then
    api.nvim_set_current_win(previous)
  end
end

function Float.centered(buffer, width_ratio, height_ratio, title, footer)
  local width = math.floor(vim.o.columns * width_ratio)
  local height = math.floor(vim.o.lines * height_ratio)
  local window = Float.make(buffer, width, height, math.floor((vim.o.columns - width) / 2), math.floor((vim.o.lines - height) / 2), title, footer)
  return window, width, height
end

function Float.window(buffer, title, footer)
  return (Float.centered(buffer, 0.92, 0.88, title, footer or " q close "))
end

function Float.terminal(command, options)
  options = options or {}
  local buffer = api.nvim_create_buf(false, true)
  local window = Float.window(buffer, options.title or "", options.footer)
  fn.termopen(command, {
    cwd = options.cwd,
    env = options.env,
    on_exit = function(_, code)
      vim.schedule(function()
        if api.nvim_win_is_valid(window) then
          api.nvim_win_close(window, true)
        end
        if api.nvim_buf_is_valid(buffer) then
          api.nvim_buf_delete(buffer, { force = true })
        end
        vim.cmd("checktime")
        if options.on_exit then
          options.on_exit(code)
        end
      end)
    end,
  })
  vim.cmd("startinsert")
end

function Tools.lazygit(cwd, filter)
  if not has_external_tool("lazygit", "Git UI") then
    return
  end
  local command = { "lazygit" }
  if filter and filter ~= "" then
    command[#command + 1] = "-f"
    command[#command + 1] = filter
  end
  local config_file = fn.tempname() .. ".yml"
  fn.writefile({ "os:", "  editPreset: 'nvim-remote'" }, config_file)
  command[#command + 1] = "--use-config-file"
  command[#command + 1] = config_file
  Float.terminal(command, { cwd = cwd, title = "lazygit - " .. fn.fnamemodify(cwd, ":~") })
end


function Tools.yazi(path)
  if not has_external_tool("yazi", "File manager") then
    return
  end
  local chooser = fn.tempname()
  Float.terminal({ "yazi", "--chooser-file", chooser, path }, {
    title = "yazi - " .. fn.fnamemodify(path, ":~"),
    on_exit = function()
      if fn.filereadable(chooser) == 1 then
        local files = fn.readfile(chooser)
        fn.delete(chooser)
        for index, file in ipairs(files) do
          if file ~= "" then
            if index == 1 then
              open_in_main_window(file)
            else
              vim.cmd("badd " .. fn.fnameescape(file))
            end
          end
        end
      end
    end,
  })
end


function Tools.toggle_terminal(cwd)
  if Tools.terminal_window and api.nvim_win_is_valid(Tools.terminal_window) then
    api.nvim_win_close(Tools.terminal_window, false)
    Tools.terminal_window = nil
    return
  end
  if not Tools.terminal_buffer or not api.nvim_buf_is_valid(Tools.terminal_buffer) then
    Tools.terminal_buffer = api.nvim_create_buf(false, true)
    vim.cmd("botright split")
    Tools.terminal_window = api.nvim_get_current_win()
    api.nvim_win_set_buf(Tools.terminal_window, Tools.terminal_buffer)
    api.nvim_win_set_height(Tools.terminal_window, 12)
    vim.wo[Tools.terminal_window].winfixheight = true
    vim.wo[Tools.terminal_window].statusline = " "
    fn.termopen(vim.o.shell, { cwd = cwd, on_exit = function()
      vim.schedule(function()
        if Tools.terminal_window and api.nvim_win_is_valid(Tools.terminal_window) then
          api.nvim_win_close(Tools.terminal_window, true)
        end
        Tools.terminal_window = nil
        if Tools.terminal_buffer and api.nvim_buf_is_valid(Tools.terminal_buffer) then
          api.nvim_buf_delete(Tools.terminal_buffer, { force = true })
        end
        Tools.terminal_buffer = nil
      end)
    end })
  else
    vim.cmd("botright split")
    Tools.terminal_window = api.nvim_get_current_win()
    api.nvim_win_set_buf(Tools.terminal_window, Tools.terminal_buffer)
    api.nvim_win_set_height(Tools.terminal_window, 12)
    vim.wo[Tools.terminal_window].winfixheight = true
    vim.wo[Tools.terminal_window].statusline = " "
  end
  vim.cmd("startinsert")
end


Session.directory = fn.stdpath("state") .. "/sessions"
Session.recording = true
function Session.file()
  return Session.directory .. "/" .. fn.sha256(fn.getcwd()) .. ".vim"
end

function Session.save()
  if not Session.recording then
    return
  end
  local has_file = false
  for _, buffer in ipairs(api.nvim_list_bufs()) do
    if vim.bo[buffer].buflisted and api.nvim_buf_get_name(buffer) ~= "" then
      has_file = true
    end
  end
  if not has_file then
    return
  end
  fn.mkdir(Session.directory, "p")
  vim.cmd("mksession! " .. fn.fnameescape(Session.file()))
  vim.cmd("mksession! " .. fn.fnameescape(Session.directory .. "/last.vim"))
end

api.nvim_create_autocmd("VimLeavePre", {
  group = autocmd_group,
  callback = Session.save,
})


api.nvim_create_autocmd("FileType", {
  group = autocmd_group,
  callback = function(event)
    if vim.bo[event.buf].buftype == "" then
      vim.b[event.buf].nzp_treesitter = pcall(vim.treesitter.start, event.buf)
      if vim.b[event.buf].nzp_treesitter then
        vim.wo.foldmethod = "expr"
        vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      end
    end
  end,
})

Language.servers = {
  { name = "lua_ls", command = { "lua-language-server" }, filetypes = { "lua" }, root_markers = { ".luarc.json", ".luarc.jsonc", ".git" }, settings = { Lua = { runtime = { version = "LuaJIT" }, diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false }, codeLens = { enable = true }, completion = { callSnippet = "Replace" }, doc = { privateName = { "^_" } }, hint = { enable = true, setType = false, paramType = true }, telemetry = { enable = false } } } },
  { name = "bashls", command = { "bash-language-server", "start" }, filetypes = { "bash", "sh" }, root_markers = { ".git" } },
  { name = "ts_ls", command = { "typescript-language-server", "--stdio" }, filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }, root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" }, settings = { typescript = { inlayHints = { includeInlayParameterNameHints = "all", includeInlayFunctionParameterTypeHints = true, includeInlayVariableTypeHints = true } }, javascript = { inlayHints = { includeInlayParameterNameHints = "all", includeInlayFunctionParameterTypeHints = true, includeInlayVariableTypeHints = true } } } },
  { name = "jsonls", command = { "vscode-json-language-server", "--stdio" }, filetypes = { "json", "jsonc", "json5" }, root_markers = { "package.json", ".git" }, settings = { json = { schemas = {}, validate = { enable = true } } }, init_options = { provideFormatter = true } },
  { name = "rust_analyzer", command = { "rust-analyzer" }, filetypes = { "rust" }, root_markers = { "Cargo.toml", "rust-project.json", ".git" } },
  { name = "gopls", command = { "gopls" }, filetypes = { "go", "gomod", "gowork", "gotmpl" }, root_markers = { "go.work", "go.mod", ".git" } },
  { name = "zls", command = { "zls" }, filetypes = { "zig", "zir" }, root_markers = { "build.zig", "zls.json", ".git" } },
  { name = "nim_langserver", command = { "nimlangserver" }, filetypes = { "nim" }, root_markers = { "*.nimble", ".git" } },
  { name = "ols", command = { "ols" }, filetypes = { "odin" }, root_markers = { "ols.json", ".git" } },
  { name = "yamlls", command = { "yaml-language-server", "--stdio" }, filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab" }, root_markers = { ".git" }, settings = { yaml = { schemaStore = { enable = true, url = "https://www.schemastore.org/api/json/catalog.json" }, validate = true } } },
  { name = "taplo", command = { "taplo", "lsp", "stdio" }, filetypes = { "toml" }, root_markers = { "taplo.toml", ".taplo.toml", ".git" } },
  { name = "pyright", command = { "pyright-langserver", "--stdio" }, filetypes = { "python" }, root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", ".git" } },
  { name = "ruff", command = { "ruff", "server" }, filetypes = { "python" }, root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" } },
  { name = "marksman", command = { "marksman", "server" }, filetypes = { "markdown", "markdown.mdx" }, root_markers = { ".marksman.toml", ".git" } },
  { name = "clangd", command = { "clangd" }, filetypes = { "c", "cpp", "objc", "objcpp", "cuda" }, root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" } },
}
if not is_windows then
  Language.servers[#Language.servers + 1] = { name = "nixd", command = { "nixd" }, filetypes = { "nix" }, root_markers = { "flake.nix", ".git" } }
end

Language.capabilities = vim.lsp.protocol.make_client_capabilities()
Language.capabilities.workspace = Language.capabilities.workspace or {}
Language.capabilities.workspace.fileOperations = { didRename = true, willRename = true }
vim.lsp.config("*", {
  capabilities = Language.capabilities,
  root_markers = { ".git" },
})

for _, language_server in ipairs(Language.servers) do
  if fn.executable(language_server.command[1]) == 1 then
    local command = vim.deepcopy(language_server.command)
    if is_windows then
      local path = fn.exepath(command[1]):lower()
      if path:sub(-4) == ".cmd" or path:sub(-4) == ".bat" then
        command = { "cmd.exe", "/c", fn.exepath(language_server.command[1]) }
        for index = 2, #language_server.command do
          command[#command + 1] = language_server.command[index]
        end
      end
    end
    vim.lsp.config(language_server.name, {
      cmd = command,
      filetypes = language_server.filetypes,
      root_markers = language_server.root_markers,
      settings = language_server.settings,
      init_options = language_server.init_options,
    })
    vim.lsp.enable(language_server.name)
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

function Format.buffer(buffer, silent)
  buffer = buffer or api.nvim_get_current_buf()
  local filetype = vim.bo[buffer].filetype
  local formatters = {
    lua = { tool = "stylua", command = { "stylua", "--stdin-filepath", api.nvim_buf_get_name(buffer), "-" } },
    fish = { tool = "fish_indent", command = { "fish_indent" } },
    sh = { tool = "shfmt", command = { "shfmt" } },
    nix = { tool = "nixfmt", command = { "nixfmt" } },
    json5 = { tool = "prettier", command = { "prettier", "--parser", "json5", "--print-width", "180" } },
  }
  local formatter = formatters[filetype]
  if formatter and fn.executable(formatter.tool) == 1 then
    local lines = api.nvim_buf_get_lines(buffer, 0, -1, false)
    local result = vim.system(formatter.command, { stdin = table.concat(lines, "\n") .. "\n", text = true, timeout = 10000 }):wait()
    if result.code == 0 and result.stdout then
      local view = fn.winsaveview()
      api.nvim_buf_set_lines(buffer, 0, -1, false, vim.split(result.stdout:gsub("\n$", ""), "\n", { plain = true }))
      fn.winrestview(view)
      return true
    end
    if not silent then
      notify(formatter.tool .. " format failed")
    end
    return false
  end
  local clients = vim.lsp.get_clients({ bufnr = buffer, method = "textDocument/formatting" })
  if #clients == 0 then
    if not silent then
      notify_missing_tool("formatter and language server", "Formatting")
    end
    return false
  end
  local chosen = clients[1]
  for _, client in ipairs(clients) do
    if client.name == "ruff" then
      chosen = client
    end
  end
  local view = fn.winsaveview()
  local ok = pcall(vim.lsp.buf.format, {
    bufnr = buffer,
    async = false,
    timeout_ms = 2000,
    filter = function(client)
      return client.id == chosen.id
    end,
  })
  fn.winrestview(view)
  if not ok and not silent then
    notify("Format failed")
  end
  return ok
end


function Format.toggle(buffer_only)
  if buffer_only then
    vim.b.autoformat = not (vim.b.autoformat ~= false)
    notify("format on save (buffer): " .. tostring(vim.b.autoformat))
  else
    vim.g.autoformat = not vim.g.autoformat
    notify("format on save: " .. tostring(vim.g.autoformat))
  end
end


api.nvim_create_autocmd("BufWritePre", {
  group = autocmd_group,
  callback = function(event)
    if vim.g.autoformat and vim.b[event.buf].autoformat ~= false then
      pcall(Format.buffer, event.buf, true)
    end
  end,
})

api.nvim_create_autocmd("LspAttach", {
  group = autocmd_group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end
    local bufnr = event.buf
    local function buffer_keymap(mode, keys, action, description)
      if register_menu_key(mode, keys, action, { desc = description }) then
        LeaderMenu.cache = {}
        return
      end
      vim.keymap.set(mode, keys, action, { buffer = bufnr, desc = description })
    end
    for _, entry in ipairs({
      { "n", "gd", vim.lsp.buf.definition, "Goto Definition" },
      { "n", "gr", vim.lsp.buf.references, "References" },
      { "n", "gI", vim.lsp.buf.implementation, "Goto Implementation" },
      { "n", "gy", vim.lsp.buf.type_definition, "Goto T[y]pe Definition" },
      { "n", "gD", vim.lsp.buf.declaration, "Goto Declaration" },
      { "n", "K", vim.lsp.buf.hover, "Hover" },
      { "n", "gK", vim.lsp.buf.signature_help, "Signature Help" },
      { "i", "<C-k>", vim.lsp.buf.signature_help, "Signature Help" },
      { { "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action" },
      { { "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run Codelens" },
      { "n", "<leader>cC", vim.lsp.codelens.refresh, "Refresh & Display Codelens" },
      { "n", "<leader>cr", vim.lsp.buf.rename, "Rename" },
      { "n", "<leader>cd", vim.diagnostic.open_float, "Line Diagnostics" },
    }) do
      buffer_keymap(entry[1], entry[2], entry[3], entry[4])
    end
    buffer_keymap("n", "<leader>cA", function()
      vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
    end, "Source Action")
    buffer_keymap("n", "<leader>cA", function()
      vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" }, diagnostics = {} }, apply = true })
    end, "Organize Imports")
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



function Diagnostics.jump(next, severity)
  vim.diagnostic.jump({
    count = (next and 1 or -1) * vim.v.count1,
    severity = severity,
    float = true,
  })
end


function Float.picker(options)
  local query = options.initial or ""
  local selected = 1
  local items = {}
  local buffer = api.nvim_create_buf(false, true)
  local window, width = Float.centered(buffer, 0.8, 0.7, options.title, " Type to filter - Ctrl-n/p select - Enter open - Esc close ")
  vim.wo[window].cursorline = true
  local namespace = api.nvim_create_namespace("NzpPicker")

  local function update()
    items = options.items(query)
    if selected > #items then
      selected = math.max(#items, 1)
    end
    local lines = { "  " .. query, string.rep("─", width) }
    for _, entry in ipairs(items) do
      lines[#lines + 1] = "  " .. entry.label
    end
    if #items == 0 then
      lines[#lines + 1] = "  " .. (options.empty or "No matches")
    end
    vim.bo[buffer].modifiable = true
    api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
    vim.bo[buffer].modifiable = false
    api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
    api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatPrompt", 0, 0, 2)
    for index, entry in ipairs(items) do
      if entry.highlight_group then
        api.nvim_buf_add_highlight(buffer, namespace, entry.highlight_group, index + 1, 2, -1)
      end
    end
    if #items > 0 then
      api.nvim_win_set_cursor(window, { selected + 2, 0 })
    else
      api.nvim_win_set_cursor(window, { 1, 2 + #query })
    end
    vim.cmd("redraw")
  end

  local function close()
    Float.close(buffer, window)
  end

  update()
  while true do
    local ok, key = pcall(fn.getcharstr)
    if not ok or key == "\27" or key == "\3" then
      close()
      return
    elseif key == "\r" or key == "\n" then
      local entry = items[selected]
      close()
      if entry then
        vim.schedule(function()
          options.on_select(entry)
        end)
      end
      return
    elseif key == "\127" or key == "\8" or key == "\128kb" then
      query = query:sub(1, -2)
      selected = 1
      update()
    elseif key == "\9" and complete_fn then
      input = complete_fn(input)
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


function Search.simple_picker(title, entries, on_select)
  Float.picker({
    title = title,
    items = function(query)
      local result = {}
      for _, entry in ipairs(entries) do
        if query == "" or entry.label:lower():find(query:lower(), 1, true) then
          result[#result + 1] = entry
          if #result >= 200 then
            break
          end
        end
      end
      return result
    end,
    on_select = on_select,
  })
end

function Search.list_files(cwd)
  local result = vim.system({ "rg", "--files", "--hidden", "--glob", "!.git" }, { cwd = cwd, text = true, timeout = 15000 }):wait()
  return vim.split((result and result.stdout) or "", "\n", { trimempty = true })
end

function Search.find_files(cwd)
  if not has_external_tool("rg", "Find files") then
    return
  end
  local files = Search.list_files(cwd)
  local git_status = GitStatus.for_directory(cwd)
  Float.picker({
    title = "Find Files - " .. fn.fnamemodify(cwd, ":~"),
    empty = "No matching files",
    items = function(query)
      local matches = query == "" and files or fn.matchfuzzy(files, query)
      local items = {}
      for index, file in ipairs(matches) do
        if index > 300 then
          break
        end
        local absolute = vim.fs.joinpath(cwd, file)
        items[#items + 1] = { label = file, file = absolute, highlight_group = git_status[absolute] }
      end
      return items
    end,
    on_select = function(entry)
      open_in_main_window(entry.file)
    end,
  })
end



function Search.recent_files(cwd_only)
  local files = {}
  local cwd = fn.getcwd()
  for _, file in ipairs(vim.v.oldfiles or {}) do
    if fn.filereadable(file) == 1 and (not cwd_only or vim.startswith(file, cwd)) then
      files[#files + 1] = file
    end
  end
  if #files == 0 then
    notify("No recent files")
    return
  end
  local git_status = GitStatus.for_directory(cwd)
  Float.picker({
    title = "Recent",
    items = function(query)
      local matches = query == "" and files or fn.matchfuzzy(files, query)
      local items = {}
      for index, file in ipairs(matches) do
        if index > 300 then
          break
        end
        items[#items + 1] = { label = fn.fnamemodify(file, ":~:."), file = file, highlight_group = git_status[file] }
      end
      return items
    end,
    on_select = function(entry)
      open_in_main_window(entry.file)
    end,
  })
end


function Search.ripgrep_entries(pattern, options)
  options = options or {}
  local base = options.cwd or workspace_root()
  local argv = { "rg", "--json", "--no-messages", "-e", pattern }
  if options.fixed then
    argv[#argv + 1] = "--fixed-strings"
  end
  vim.list_extend(argv, options.paths or {})
  local result = vim.system(argv, { cwd = base, text = true, timeout = 15000 }):wait()
  local entries = {}
  for line in ((result and result.stdout) or ""):gmatch("[^\n]+") do
    local ok, entry = pcall(vim.json.decode, line)
    if ok and entry.type == "match" and entry.data and entry.data.path and entry.data.path.text then
      local path = entry.data.path.text
      local submatch = entry.data.submatches and entry.data.submatches[1]
      entries[#entries + 1] = {
        filename = (path:sub(1, 1) == "/" or path:match("^%a:[/\\]") or path:sub(1, 2) == "\\\\") and path or vim.fs.joinpath(base, path),
        lnum = entry.data.line_number,
        col = (submatch and submatch.start or 0) + 1,
        text = ((entry.data.lines and entry.data.lines.text) or ""):gsub("^%s+", ""):gsub("%s+$", ""),
      }
    end
  end
  return entries, base
end

function Search.grep(cwd, pattern)
  if not has_external_tool("rg", "Grep") then
    return
  end
  local git_status = GitStatus.for_directory(cwd)
  Float.picker({
    title = "Grep - " .. fn.fnamemodify(cwd, ":~"),
    initial = pattern or "",
    empty = "Type at least 2 characters to search",
    items = function(query)
      if #query < 2 then
        return {}
      end
      local entries = Search.ripgrep_entries(query, { cwd = cwd })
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
          highlight_group = git_status[entry.filename],
        }
      end
      return items
    end,
    on_select = function(entry)
      open_in_main_window(entry.file)
      pcall(api.nvim_win_set_cursor, 0, { entry.lnum, math.max(entry.col - 1, 0) })
    end,
  })
end


function Search.apply_replace(entries, needle, replacement)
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

function Search.replace(scope)
  if not has_external_tool("rg", "Search and replace") then
    return
  end
  Float.prompt("Find (literal)", fn.expand("<cword>"), function(needle)
    if not needle or needle == "" or needle:find("\n", 1, true) then
      return
    end
    Float.prompt(("Replace %q with"):format(needle), "", function(replacement)
      if replacement == nil then
        return
      end
      local options = { fixed = true, cwd = workspace_root() }
      if scope == "buffer" then
        local path = api.nvim_buf_get_name(0)
        if path == "" then
          notify("Current buffer has no file")
          return
        end
        options.paths = { path }
      end
      local entries = Search.ripgrep_entries(needle, options)
      if #entries == 0 then
        notify("No matches: " .. needle)
        return
      end
      fn.setqflist({}, "", { title = "Replace: " .. needle, items = entries })
      vim.cmd("copen")
      Float.prompt(("%d matches, replace? [y/N]"):format(#entries), "", function(answer)
        if not answer or not answer:lower():match("^y") then
          return
        end
        local changed, skipped = Search.apply_replace(entries, needle, replacement)
        notify(("Replaced %d, skipped %d, changes not saved"):format(changed, skipped))
      end)
    end)
  end)
end


LeaderMenu.group_names = {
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

LeaderMenu.cache = {}
function LeaderMenu.maps(mode, prefix)
  prefix = prefix or " "
  local cache_key = mode .. ":" .. prefix .. ":" .. api.nvim_get_current_buf()
  if LeaderMenu.cache[cache_key] then
    return LeaderMenu.cache[cache_key]
  end
  local maps = {}
  for _, entry in ipairs(api.nvim_get_keymap(mode)) do
    if entry.lhs:sub(1, #prefix) == prefix and #entry.lhs > #prefix then
      maps[entry.lhs] = entry
    end
  end
  for _, entry in ipairs(api.nvim_buf_get_keymap(0, mode)) do
    if entry.lhs:sub(1, #prefix) == prefix and #entry.lhs > #prefix then
      maps[entry.lhs] = entry
    end
  end

  local builtin_keys = {
    gg = "Go to First Line", g0 = "Screen Line Start", ["g$"] = "Screen Line End", ge = "Go to End of Previous Word", gE = "Go to End of Previous WORD",
    gf = "Open File Under Cursor", gx = "Open URL Under Cursor", gv = "Reselect Visual Selection",
    gj = "Screen Line Down", gk = "Screen Line Up", gJ = "Join Lines No Space",
    ["g*"] = "Search Word Forward", ["g#"] = "Search Word Backward", ["g&"] = "Repeat Substitute Global",
    ["g~"] = "Toggle Case Operator", gu = "Lowercase Operator", gU = "Uppercase Operator", gq = "Format Operator",
    ["g'"] = "Go to Mark Line", ["g`"] = "Go to Mark Position", ["g<"] = "Show Previous Output",
    gi = "Go to Last Insert Position", ["g;"] = "Go to Older Change", ["g,"] = "Go to Newer Change",
    za = "Toggle Fold", zc = "Close Fold", zo = "Open Fold", zM = "Close All Folds", zR = "Open All Folds",
    zz = "Center Line", zt = "Line to Top", zb = "Line to Bottom",
    zA = "Toggle Fold Recursive", zC = "Close Fold Recursive", zO = "Open Fold Recursive",
    zm = "Fold More", zr = "Fold Less", zn = "No Folding", zN = "Normal Folding", zi = "Invert Folding",
    ["z="] = "Spelling Suggestions", ["zH"] = "Scroll Left Half Screen", ["zL"] = "Scroll Right Half Screen",
    zh = "Scroll Left", zl = "Scroll Right", ["z<CR>"] = "Line to Top First Non Blank",
    ["[d"] = "Previous Diagnostic", ["]d"] = "Next Diagnostic", ["[b"] = "Previous Buffer", ["]b"] = "Next Buffer",
    ["[["] = "Previous Section", ["]]" ] = "Next Section", ["[m"] = "Previous Method", ["]m"] = "Next Method",
    ["[c"] = "Previous Change", ["]c"] = "Next Change", ["[s"] = "Previous Spelling Error", ["]s"] = "Next Spelling Error",
    ["[q"] = "Previous Quickfix", ["]q"] = "Next Quickfix", ["[t"] = "Previous Tab", ["]t"] = "Next Tab",
    ["<C-W>h"] = "Window Left", ["<C-W>j"] = "Window Down", ["<C-W>k"] = "Window Up", ["<C-W>l"] = "Window Right",
    ["<C-W>s"] = "Split Horizontal", ["<C-W>v"] = "Split Vertical", ["<C-W>q"] = "Close Window",
    ["<C-W><Left>"] = "Window Left", ["<C-W><Down>"] = "Window Down", ["<C-W><Up>"] = "Window Up", ["<C-W><Right>"] = "Window Right",
    ["<C-W>o"] = "Only Window", ["<C-W>="] = "Equalize Windows", ["<C-W>T"] = "Window to Tab",
  }
  for keys, desc in pairs(builtin_keys) do
    if keys:sub(1, #prefix) == prefix and not maps[keys] then
      maps[keys] = { lhs = keys, desc = desc, rhs = keys, noremap = 1 }
    end
  end
  for keys, entry in pairs(menu_registry[mode] or {}) do
    if keys:sub(1, #prefix) == prefix then
      maps[keys] = entry
    end
  end
  LeaderMenu.cache[cache_key] = maps
  return maps
end

local function next_token(rest)
  return rest:match("^<[^>]+>") or rest:sub(1, 1)
end


function LeaderMenu.show(mode, start_prefix)
  local maps = LeaderMenu.maps(mode, start_prefix or " ")
  local prefix = start_prefix or " "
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
    for keys, entry in pairs(maps) do
      if keys:sub(1, #prefix) == prefix and #keys > #prefix then
        local token = next_token(keys:sub(#prefix + 1))
        local exact = keys == prefix .. token
        if not items[token] then
          items[token] = { desc = exact and (entry.desc or "") or (LeaderMenu.group_names[token] or "+more"), group = not exact }
        elseif exact and not items[token].group then
          items[token].desc = entry.desc or items[token].desc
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
      lines[#lines + 1] = (" %-8s %s%s"):format(label, items[token].group and "+ " or "", items[token].desc)
    end
    local width = 46
    local height = math.min(#lines, math.max(vim.o.lines - 6, 1))
    vim.bo[menu_buf].modifiable = true
    api.nvim_buf_set_lines(menu_buf, 0, -1, false, lines)
    vim.bo[menu_buf].modifiable = false
    local title = " " .. (prefix == " " and "Space" or prefix) .. " "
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
    vim.wo[menu_win].winblend = 0
    end
    shown = true
    vim.cmd("redraw")
  end

  local function execute(entry)
    close_menu()
    if api.nvim_buf_is_valid(menu_buf) then
      api.nvim_buf_delete(menu_buf, { force = true })
    end
    vim.schedule(function()
      if mode == "x" then
        api.nvim_feedkeys("gv", "mx", false)
      end
      if entry.callback then
        entry.callback()
      elseif entry.rhs and entry.rhs ~= "" then
        api.nvim_feedkeys(api.nvim_replace_termcodes(entry.rhs, true, false, true), entry.noremap == 1 and "nt" or "mt", false)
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
      local token = ({ ["\t"] = "<Tab>", ["\128ku"] = "<Up>", ["\128kd"] = "<Down>", ["\128kl"] = "<Left>", ["\128kr"] = "<Right>" })[key] or key
      local candidate = prefix .. token
      local has_longer = false
      for keys in pairs(maps) do
        if #keys > #candidate and keys:sub(1, #candidate) == candidate then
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


api.nvim_create_autocmd({ "VimEnter", "BufEnter", "LspAttach" }, {
  group = autocmd_group,
  callback = function()
    vim.schedule(function()
      LeaderMenu.maps("n")
      LeaderMenu.maps("x")
    end)
  end,
})
function Float.command_line(visual)
  local input = visual and "'<,'>" or ""
  local candidates = {}
  local candidate_index = 0
  local history_index = fn.histnr("command") + 1
  local buffer = api.nvim_create_buf(false, true)
  local width = math.min(80, math.floor(vim.o.columns * 0.7))
  local window = Float.make(buffer, width, 1, math.floor((vim.o.columns - width) / 2), math.floor(vim.o.lines / 3), "Command", " Tab complete - Up/Down history - Enter run - Esc cancel ")
  vim.wo[window].cursorline = false
  local namespace = api.nvim_create_namespace("NzpCmdline")

  local function update()
    local lines = { "  : │ " .. input }
    if #candidates > 0 then
      lines[#lines + 1] = string.rep("─", width)
      for index, candidate in ipairs(candidates) do
        if index > 10 then
          break
        end
        lines[#lines + 1] = (index == candidate_index and "  ▸ " or "    ") .. candidate
      end
    end
    vim.bo[buffer].modifiable = true
    api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
    vim.bo[buffer].modifiable = false
    api.nvim_win_set_config(window, { height = #lines })
    api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
    api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatPrompt", 0, 0, 8)
    if candidate_index > 0 then
      api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatSelection", candidate_index + 1, 0, -1)
    end
    api.nvim_win_set_cursor(window, { 1, 8 + #input })
    vim.cmd("redraw")
  end

  local function close()
    Float.close(buffer, window)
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
        fn.histadd("command", command)
        vim.schedule(function()
          local success, err = pcall(vim.cmd, command)
          if not success then
            vim.notify(tostring(err):gsub("^vim%.command:%d+: ", ""), vim.log.levels.WARN, { title = "Command" })
          end
        end)
      end
      return
    elseif key == "\127" or key == "\8" or key == "\128kb" then
      input = input:sub(1, -2)
      candidates = input == "" and {} or fn.getcompletion(input, "cmdline")
      candidate_index = 0
      update()
    elseif key == "\21" then
      input = ""
      candidates = input == "" and {} or fn.getcompletion(input, "cmdline")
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
        input = fn.histget("command", history_index)
        candidates = {}
        candidate_index = 0
        update()
      end
    elseif key == "\128kd" then
      if history_index < fn.histnr("command") then
        history_index = history_index + 1
        input = fn.histget("command", history_index)
      else
        history_index = fn.histnr("command") + 1
        input = ""
      end
      candidates = input == "" and {} or fn.getcompletion(input, "cmdline")
      candidate_index = 0
      update()
    elseif #key >= 1 and key:byte(1) >= 32 then
      input = input .. key
      candidates = input == "" and {} or fn.getcompletion(input, "cmdline")
      candidate_index = 0
      update()
    end
  end
end

function Float.input_box(title, prefix, footer, history_name, on_enter, on_change, initial, complete_fn)
  local input = initial or ""
  local history_index = fn.histnr(history_name) + 1
  local buffer = api.nvim_create_buf(false, true)
  local width = math.min(80, math.floor(vim.o.columns * 0.7))
  local window = Float.make(buffer, width, 1, math.floor((vim.o.columns - width) / 2), math.floor(vim.o.lines / 3), title, footer)
  vim.wo[window].cursorline = false
  local namespace = api.nvim_create_namespace("NzpInputBox")
  local function update()
    vim.bo[buffer].modifiable = true
    api.nvim_buf_set_lines(buffer, 0, -1, false, { "  " .. prefix .. " │ " .. input })
    vim.bo[buffer].modifiable = false
    api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
    api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatPrompt", 0, 0, 7 + #prefix)
    api.nvim_win_set_cursor(window, { 1, 7 + #prefix + #input })
    vim.cmd("redraw")
  end
  update()
  while true do
    local ok, key = pcall(fn.getcharstr)
    if not ok or key == "\27" or key == "\3" then
      Float.close(buffer, window)
      return
    elseif key == "\r" or key == "\n" then
      Float.close(buffer, window)
      if input ~= "" then on_enter(input) end
      return
    elseif key == "\127" or key == "\8" or key == "\128kb" then
      input = vim.fn.strcharpart(input, 0, math.max(fn.strchars(input) - 1, 0))
    elseif key == "\9" and complete_fn then
      input = complete_fn(input)
    elseif key == "\21" then
      input = ""
    elseif key == "\128ku" then
      if history_index > 1 then
        history_index = history_index - 1
        input = fn.histget(history_name, history_index)
      end
    elseif key == "\128kd" then
      if history_index < fn.histnr(history_name) then
        history_index = history_index + 1
        input = fn.histget(history_name, history_index)
      else
        history_index = fn.histnr(history_name) + 1
        input = ""
      end
    elseif fn.strchars(key) == 1 and key >= " " then
      input = input .. key
    end
    update()
    if on_change then on_change(input) end
  end
end

function Float.prompt(title, initial, on_enter, base_dir)
  local function complete(input)
    local dir_part, name_part = input:match("^(.*/)([^/]*)$")
    dir_part = dir_part or ""
    name_part = name_part or input
    local directory = base_dir and vim.fs.joinpath(base_dir, dir_part) or dir_part
    if directory == "" then directory = "." end
    local matches = {}
    for _, name in ipairs(fn.readdir(directory)) do
      if name:sub(1, #name_part) == name_part then
        matches[#matches + 1] = name
      end
    end
    table.sort(matches)
    if #matches == 0 then
      return input
    end
    local common = matches[1]
    for _, name in ipairs(matches) do
      while name:sub(1, #common) ~= common do
        common = common:sub(1, -2)
      end
    end
    if #matches == 1 and fn.isdirectory(vim.fs.joinpath(directory, matches[1])) == 1 then
      common = common .. "/"
    end
    return dir_part .. common
  end
  Float.input_box(title, ">", " Enter confirm - Tab complete - Esc cancel ", "input", on_enter, nil, initial, base_dir and complete or nil)
end
function Float.confirm(title, message, on_yes)
  local buffer = api.nvim_create_buf(false, true)
  local width = math.min(vim.o.columns - 4, math.max(40, #message + 4))
  local window = Float.make(buffer, width, 1, math.floor((vim.o.columns - width) / 2), math.floor(vim.o.lines / 3), title, " y yes - n/Esc no ")
  api.nvim_buf_set_lines(buffer, 0, -1, false, { "  " .. message })
  vim.bo[buffer].modifiable = false
  local function close() Float.close(buffer, window) end
  keymap("n", "y", function() close() on_yes() end, { buffer = buffer, desc = "Yes" })
  keymap("n", "n", close, { buffer = buffer, desc = "No" })
  keymap("n", "<Esc>", close, { buffer = buffer, desc = "No" })
  keymap("n", "q", close, { buffer = buffer, desc = "No" })
end
function Search.current_file(backward)
  local origin = api.nvim_win_get_cursor(0)
  Float.input_box(backward and "Search Backward" or "Search", backward and "?" or "/", " Enter search - n next - Shift-n previous - Up/Down history - Esc cancel ", "search", function(pattern)
    fn.histadd("search", pattern)
    fn.setreg("/", pattern)
    vim.o.hlsearch = true
    local found = fn.search(pattern, backward and "bW" or "W")
    if found == 0 then
      api.nvim_win_set_cursor(0, origin)
      notify("Pattern not found: " .. pattern)
    end
  end, function(pattern)
    if pattern ~= "" then
      fn.setreg("/", pattern)
      vim.o.hlsearch = true
    end
  end)
end

local Welcome = {}
function Welcome.show()
  if fn.argc() > 0 or api.nvim_buf_get_name(0) ~= "" or api.nvim_buf_line_count(0) > 1 then return end
  local buffer = api.nvim_get_current_buf()
  local art = {
    "██            ██      ██    ██      ██                  ██      ██    ██      ██    ██████████    ██      ██",
    "██              ██  ██      ████    ██                  ████    ██    ██      ██        ██        ████  ████",
    "██                ██        ██  ██  ██    ██████████    ██  ██  ██    ██      ██        ██        ██  ██  ██",
    "██                ██        ██    ████                  ██    ████      ██  ██          ██        ██      ██",
    "██████████        ██        ██      ██                  ██      ██        ██        ██████████    ██      ██",
  }
  local hints = { "Space e    File Tree", "Space f f  Find Files", "Space /    Search Text", "Space g g  Lazygit", "Space q q  Quit" }
  local function render()
    if not api.nvim_buf_is_valid(buffer) or vim.bo[buffer].filetype ~= "lyn-welcome" then return end
    local width, height = api.nvim_win_get_width(0), api.nvim_win_get_height(0)
    local shown = art
    if width < 58 then
      shown = { "LYN-NVIM" }
    elseif width < 112 then
      shown = vim.tbl_map(function(line) return line:gsub("██", "█"):gsub("  ", " ") end, art)
    end
    local lines = {}
    for _ = 1, math.max(1, math.floor((height - #shown - #hints - 1) / 2)) do lines[#lines + 1] = "" end
    local function centered(text)
      local padding = math.max(0, math.floor((width - fn.strchars(text)) / 2))
      lines[#lines + 1] = string.rep(" ", padding) .. text
      return padding
    end
    local art_start = #lines
    local paddings = {}
    for _, line in ipairs(shown) do paddings[#paddings + 1] = centered(line) end
    lines[#lines + 1] = ""
    for _, hint in ipairs(hints) do centered(hint) end
    vim.bo[buffer].modifiable = true
    api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
    vim.bo[buffer].modifiable = false
    api.nvim_set_hl(0, "LynWelcomeGray", { fg = Theme.palette.subtext1, bold = true })
    api.nvim_set_hl(0, "LynWelcomeBlue", { fg = Theme.palette.blue, bold = true })
    local namespace = api.nvim_create_namespace("lyn-welcome")
    api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
    for index, line in ipairs(shown) do
      local split = paddings[index] + vim.str_byteindex(line, math.floor(fn.strchars(line) / 2))
      api.nvim_buf_add_highlight(buffer, namespace, "LynWelcomeGray", art_start + index - 1, paddings[index], split)
      api.nvim_buf_add_highlight(buffer, namespace, "LynWelcomeBlue", art_start + index - 1, split, -1)
    end
    for index = 1, #hints do
      api.nvim_buf_add_highlight(buffer, namespace, "Comment", art_start + #shown + index, 0, -1)
    end
  end
  vim.bo[buffer].buftype, vim.bo[buffer].bufhidden, vim.bo[buffer].buflisted = "nofile", "wipe", false
  vim.bo[buffer].filetype = "lyn-welcome"
  api.nvim_buf_set_name(buffer, "LYN-nvim")
  vim.wo.number, vim.wo.relativenumber, vim.wo.signcolumn, vim.wo.cursorline = false, false, "no", false
  render()
  vim.schedule(render)
  api.nvim_create_autocmd("VimResized", { group = autocmd_group, callback = render })
end
api.nvim_create_autocmd("VimEnter", { group = autocmd_group, callback = Welcome.show })

local Preview = {}
Preview.image_patterns = { "*.png", "*.jpg", "*.jpeg", "*.jfif", "*.gif", "*.bmp", "*.webp", "*.tiff", "*.tif", "*.heic", "*.heif", "*.avif", "*.ico", "*.cur", "*.svg", "*.jxl", "*.jp2", "*.psd", "*.tga" }
Preview.video_patterns = { "*.mp4", "*.mkv", "*.webm", "*.mov", "*.avi", "*.m4v", "*.flv", "*.wmv" }
function Preview.supports_kitty_graphics()
  local term = (vim.env.TERM or "") .. " " .. (vim.env.TERM_PROGRAM or "")
  return vim.env.KITTY_WINDOW_ID ~= nil or term:match("kitty") ~= nil or term:match("ghostty") ~= nil
end
function Preview.write_terminal(data)
  if api.nvim_ui_send then
    api.nvim_ui_send(data)
  else
    io.stdout:write(data)
  end
end
function Preview.clear_kitty(buffer)
  local image_id = vim.b[buffer].preview_image_id
  if image_id then
    Preview.write_terminal("\27_Ga=d,d=i,i=" .. image_id .. "\27\\")
  end
end
function Preview.cell_ratio()
  local ok_ffi, ffi = pcall(require, "ffi")
  if ok_ffi then
    pcall(ffi.cdef, "typedef struct { unsigned short row; unsigned short col; unsigned short xpixel; unsigned short ypixel; } nzp_winsize; int ioctl(int, unsigned long, ...);")
    local winsize = ffi.new("nzp_winsize")
    local request = vim.uv.os_uname().sysname == "Darwin" and 0x40087468 or 0x5413
    if ffi.C.ioctl(1, request, winsize) == 0 and winsize.col > 0 and winsize.row > 0 and winsize.xpixel > 0 then
      return (winsize.ypixel / winsize.row) / (winsize.xpixel / winsize.col)
    end
  end
  return 2
end
function Preview.send_kitty(buffer, title, image_id, columns, rows, encoded)
  local diacritics = vim.split("0305,030D,030E,0310,0312,033D,033E,033F,0346,034A,034B,034C,0350,0351,0352,0357,035B,0363,0364,0365,0366,0367,0368,0369,036A,036B,036C,036D,036E,036F,0483,0484,0485,0486,0487,0592,0593,0594,0595,0597,0598,0599,059C,059D,059E,059F,05A0,05A1,05A8,05A9,05AB,05AC,05AF,05C4,0610,0611,0612,0613,0614,0615,0616,0617,0657,0658,0659,065A,065B,065D,065E,06D6,06D7,06D8,06D9,06DA,06DB,06DC,06DF,06E0,06E1,06E2,06E4,06E7,06E8,06EB,06EC,0730,0732,0733,0735,0736,073A,073D,073F,0740,0741,0743,0745,0747,0749,074A,07EB,07EC,07ED,07EE,07EF,07F0,07F1,07F3,0816,0817,0818,0819,081B,081C,081D,081E,081F,0820,0821,0822,0823,0825,0826,0827,0829,082A,082B,082C,082D,0951,0953,0954,0F82,0F83,0F86,0F87,135D,135E,135F,17DD,193A,1A17,1A75,1A76,1A77,1A78,1A79,1A7A,1A7B,1A7C,1B6B,1B6D,1B6E,1B6F,1B70,1B71,1B72,1B73,1CD0,1CD1,1CD2,1CDA,1CDB,1CE0,1DC0,1DC1,1DC3,1DC4,1DC5,1DC6,1DC7,1DC8,1DC9,1DCB,1DCC,1DD1,1DD2,1DD3,1DD4,1DD5,1DD6,1DD7,1DD8,1DD9,1DDA,1DDB,1DDC,1DDD,1DDE,1DDF,1DE0,1DE1,1DE2,1DE3,1DE4,1DE5,1DE6,1DFE,20D0,20D1,20D4,20D5,20D6,20D7,20DB,20DC,20E1,20E7,20E9,20F0,2CEF,2CF0,2CF1,2DE0,2DE1,2DE2,2DE3,2DE4,2DE5,2DE6,2DE7,2DE8,2DE9,2DEA,2DEB,2DEC,2DED,2DEE,2DEF,2DF0,2DF1,2DF2,2DF3,2DF4,2DF5,2DF6,2DF7,2DF8,2DF9,2DFA,2DFB,2DFC,2DFD,2DFE,2DFF,A66F,A67C,A67D,A6F0,A6F1,A8E0,A8E1,A8E2,A8E3,A8E4,A8E5,A8E6,A8E7,A8E8,A8E9,A8EA,A8EB,A8EC,A8ED,A8EE,A8EF,A8F0,A8F1,AAB0,AAB2,AAB3,AAB7,AAB8,AABE,AABF,AAC1,FE20,FE21,FE22,FE23,FE24,FE25,FE26,10A0F,10A38,1D185,1D186,1D187,1D188,1D189,1D1AA,1D1AB,1D1AC,1D1AD,1D242,1D243,1D244", ",")
  local grid_width = math.min(columns, #diacritics)
  local grid_height = math.min(rows, #diacritics)
  local image_width, image_height = vim.b[buffer].preview_width, vim.b[buffer].preview_height
  if image_width and image_height then
    local cell_ratio = Preview.cell_ratio()
    if grid_width / (grid_height * cell_ratio) > image_width / image_height then
      grid_width = math.max(1, math.floor(grid_height * cell_ratio * image_width / image_height))
    else
      grid_height = math.max(1, math.floor(grid_width / cell_ratio * image_height / image_width))
    end
  end
  local grid = { " " .. title }
  for row = 1, grid_height do
    local line = {}
    for column = 1, grid_width do
      line[#line + 1] = fn.nr2char(0x10EEEE) .. fn.nr2char(tonumber(diacritics[row], 16)) .. fn.nr2char(tonumber(diacritics[column], 16))
    end
    grid[#grid + 1] = table.concat(line)
  end
  vim.bo[buffer].modifiable = true
  api.nvim_buf_set_lines(buffer, 0, -1, false, grid)
  vim.bo[buffer].modifiable = false
  local namespace = api.nvim_create_namespace("nzp-preview")
  api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatTitle", 0, 0, -1)
  api.nvim_set_hl(0, "NzpPreviewImage", { fg = image_id, sp = 1, nocombine = true })
  for row = 1, grid_height do
    api.nvim_buf_add_highlight(buffer, namespace, "NzpPreviewImage", row, 0, -1)
  end
  local output = {}
  local offset = 1
  while offset <= #encoded do
    local chunk = encoded:sub(offset, offset + 4095)
    local more = offset + 4096 <= #encoded and 1 or 0
    if offset == 1 then
      output[#output + 1] = "\27_Ga=t,f=100,i=" .. image_id .. ",q=2,m=" .. more .. ";" .. chunk .. "\27\\"
    else
      output[#output + 1] = "\27_Gm=" .. more .. ";" .. chunk .. "\27\\"
    end
    offset = offset + 4096
  end
  output[#output + 1] = "\27_Ga=p,U=1,i=" .. image_id .. ",p=1,C=1,c=" .. grid_width .. ",r=" .. grid_height .. ",q=2\27\\"
  Preview.write_terminal(table.concat(output))
  vim.cmd("redraw")
end
function Preview.render_kitty(buffer, path, kind, source, title)
  local lines = { " " .. title }
  for _ = 1, api.nvim_win_get_height(0) - 2 do lines[#lines + 1] = "" end
  vim.bo[buffer].modifiable = true
  api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
  vim.bo[buffer].modifiable = false
  local namespace = api.nvim_create_namespace("nzp-preview")
  api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatTitle", 0, 0, -1)
  local image_id = vim.b[buffer].preview_image_id or (40 + buffer)
  vim.b[buffer].preview_image_id = image_id
  local columns = math.max(10, api.nvim_win_get_width(0) - 2)
  local rows = math.max(5, api.nvim_win_get_height(0) - 3)
  local cache_key = source .. "|" .. columns
  if vim.b[buffer].preview_cache_key == cache_key and vim.b[buffer].preview_encoded then
    Preview.send_kitty(buffer, title, image_id, columns, rows, vim.b[buffer].preview_encoded)
    return true
  end
  if vim.b[buffer].preview_rendering and vim.b[buffer].preview_rendering > vim.uv.now() - 10000 then
    return true
  end
  vim.b[buffer].preview_rendering = vim.uv.now()
  local tool = fn.executable("magick") == 1 and "magick" or "convert"
  local png_file = fn.tempname() .. ".png"
  local width = math.min(1000, columns * 10)
  vim.system({ tool, source, "-format", "%w %h", "info:" }, { text = true }, function(info)
    local image_width, image_height = (info.stdout or ""):match("(%d+) (%d+)")
    vim.system({ tool, source, "-thumbnail", width .. "x" .. width .. ">", "-strip", "png:" .. png_file }, {}, function(result)
      vim.schedule(function()
        vim.b[buffer].preview_rendering = nil
        if result.code ~= 0 or not api.nvim_buf_is_valid(buffer) then
          notify("Preview failed: " .. fn.fnamemodify(path, ":t"))
          return
        end
        local handle = io.open(png_file, "rb")
        if not handle then return end
        local data = handle:read("*a")
        handle:close()
        fn.delete(png_file)
        vim.b[buffer].preview_width = tonumber(image_width)
        vim.b[buffer].preview_height = tonumber(image_height)
        vim.b[buffer].preview_cache_key = cache_key
        vim.b[buffer].preview_encoded = vim.base64.encode(data)
        if api.nvim_get_current_buf() == buffer then
          Preview.send_kitty(buffer, title, image_id, columns, rows, vim.b[buffer].preview_encoded)
        end
      end)
    end)
  end)
  return true
end
function Preview.render(buffer, path, kind)
  if not api.nvim_buf_is_valid(buffer) then return end
  local page = vim.b[buffer].preview_page or 0
  local width = math.max(20, api.nvim_win_get_width(0) - 4)
  local rows = math.max(10, api.nvim_win_get_height(0) - 3)
  local source = path
  if kind == "pdf" then source = path .. "[" .. page .. "]" end
  if kind == "video" then
    if fn.executable("ffmpeg") == 0 then notify_missing_tool("ffmpeg", "Video preview") return end
    source = fn.tempname() .. ".png"
    vim.system({ "ffmpeg", "-y", "-v", "error", "-i", path, "-frames:v", "1", source }):wait()
  end
  if fn.executable("magick") == 0 and fn.executable("convert") == 0 then
    notify_missing_tool("ImageMagick", "Image/PDF preview")
    return
  end
  local title = fn.fnamemodify(path, ":t")
  if kind == "pdf" then title = title .. "  page " .. (page + 1) .. "  (n/p page)" end
  if kind == "video" then title = title .. "  (Enter play, q close)" end
  if Preview.supports_kitty_graphics() and Preview.render_kitty(buffer, path, kind, source, title) then
    return
  end
  local tool = fn.executable("magick") == 1 and "magick" or "convert"
  local ppm_file = fn.tempname() .. ".ppm"
  local result = vim.system({ tool, source, "-resize", width .. "x" .. (rows * 2), "-depth", "8", "ppm:" .. ppm_file }):wait()
  if result.code ~= 0 then
    notify("Preview failed: " .. fn.fnamemodify(path, ":t"))
    return
  end
  local handle = io.open(ppm_file, "rb")
  if not handle then return end
  local data = handle:read("*a")
  handle:close()
  fn.delete(ppm_file)
  local header_end, image_width, image_height = data:match("^P6%s+(%d+)%s+(%d+)%s+255%s()")
  if not header_end then return end
  image_width, image_height = tonumber(image_width), tonumber(image_height)
  local pixels = data:sub(header_end)
  local function pixel(x, y)
    local offset = (y * image_width + x) * 3
    return pixels:byte(offset + 1) or 0, pixels:byte(offset + 2) or 0, pixels:byte(offset + 3) or 0
  end
  local lines = { " " .. title }
  local highlights = {}
  local color_cache = {}
  for row = 0, math.floor(image_height / 2) - 1 do
    local line = " "
    for x = 0, image_width - 1 do
      local r1, g1, b1 = pixel(x, row * 2)
      local r2, g2, b2 = pixel(x, row * 2 + 1)
      local key = string.format("%02x%02x%02x%02x%02x%02x", r1, g1, b1, r2, g2, b2)
      if not color_cache[key] then
        color_cache[key] = "NzpPreview" .. key
        api.nvim_set_hl(0, color_cache[key], { fg = "#" .. key:sub(1, 6), bg = "#" .. key:sub(7, 12) })
      end
      highlights[#highlights + 1] = { color_cache[key], row + 1, #line, #line + 3 }
      line = line .. "▀"
    end
    lines[#lines + 1] = line
  end
  vim.bo[buffer].modifiable = true
  api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
  vim.bo[buffer].modifiable = false
  local namespace = api.nvim_create_namespace("nzp-preview")
  api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  for _, item in ipairs(highlights) do
    api.nvim_buf_add_highlight(buffer, namespace, item[1], item[2], item[3], item[4])
  end
  api.nvim_buf_add_highlight(buffer, namespace, "NzpFloatTitle", 0, 0, -1)
end
function Preview.open(path, kind)
  local buffer = api.nvim_get_current_buf()
  vim.bo[buffer].buftype, vim.bo[buffer].bufhidden, vim.bo[buffer].swapfile = "nofile", "hide", false
  vim.bo[buffer].filetype = "nzp-preview"
  vim.b[buffer].preview_page = 0
  vim.wo.number, vim.wo.relativenumber, vim.wo.signcolumn, vim.wo.cursorline = false, false, "no", false
  local function preview_keymap(keys, action, desc)
    keymap("n", keys, action, { buffer = buffer, desc = desc })
  end
  preview_keymap("q", "<cmd>bdelete<cr>", "Close Preview")
  preview_keymap("r", function() Preview.render(buffer, path, kind) end, "Refresh Preview")
  if kind == "pdf" then
    preview_keymap("n", function()
      vim.b[buffer].preview_page = (vim.b[buffer].preview_page or 0) + 1
      Preview.render(buffer, path, kind)
    end, "Next Page")
    preview_keymap("p", function()
      vim.b[buffer].preview_page = math.max(0, (vim.b[buffer].preview_page or 0) - 1)
      Preview.render(buffer, path, kind)
    end, "Previous Page")
  end
  if kind == "video" then
    preview_keymap("<CR>", function()
      if fn.executable("mpv") == 0 then notify_missing_tool("mpv", "Video playback") return end
      Float.terminal({ "mpv", "--vo=tct", "--really-quiet", path }, { title = fn.fnamemodify(path, ":t") })
    end, "Play Video")
  end
  api.nvim_create_autocmd({ "VimResized", "BufEnter", "FocusGained" }, { group = autocmd_group, buffer = buffer, callback = function() Preview.render(buffer, path, kind) end })
  api.nvim_create_autocmd({ "BufWipeout" }, { group = autocmd_group, buffer = buffer, callback = function() Preview.clear_kitty(buffer) end })
  Preview.render(buffer, path, kind)
end
api.nvim_create_autocmd("BufReadCmd", {
  group = autocmd_group,
  pattern = vim.list_extend(vim.list_extend({}, Preview.image_patterns), { "*.pdf" }),
  callback = function(event) Preview.open(event.file, event.file:lower():match("%.pdf$") and "pdf" or "image") end,
})
api.nvim_create_autocmd("BufReadCmd", {
  group = autocmd_group,
  pattern = Preview.video_patterns,
  callback = function(event) Preview.open(event.file, "video") end,
})

local Keymaps = {}

local GitSigns = {}
function GitSigns.update(buffer)
  buffer = buffer or api.nvim_get_current_buf()
  if not api.nvim_buf_is_valid(buffer) then
    return
  end
  local file = api.nvim_buf_get_name(buffer)
  if file == "" or vim.bo[buffer].buftype ~= "" or fn.executable("git") == 0 then
    return
  end
  local directory = fn.fnamemodify(file, ":h")
  local namespace = api.nvim_create_namespace("NzpGitSigns")
  api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  local tracked = fn.system({ "git", "-C", directory, "ls-files", "--error-unmatch", "--", file })
  if vim.v.shell_error ~= 0 then
    for line = 1, api.nvim_buf_line_count(buffer) do
      api.nvim_buf_set_extmark(buffer, namespace, line - 1, 0, { sign_text = "│", sign_hl_group = "NzpGitUntracked" })
    end
    return
  end
  local output = fn.systemlist({ "git", "-C", directory, "diff", "-U0", "HEAD", "--", file })
  for _, line in ipairs(output) do
    local old_start, old_count, new_start, new_count = line:match("^@@ %-(%d+),?(%d*) %+(%d+),?(%d*) @@")
    if old_start then
      old_count = old_count == "" and 1 or tonumber(old_count)
      new_count = new_count == "" and 1 or tonumber(new_count)
      new_start = tonumber(new_start)
      if new_count == 0 then
        local at = math.max(new_start, 1)
        if at <= api.nvim_buf_line_count(buffer) then
          api.nvim_buf_set_extmark(buffer, namespace, at - 1, 0, { sign_text = "_", sign_hl_group = "NzpGitDeleted" })
        end
      else
        local group = old_count == 0 and "NzpGitUntracked" or "NzpGitModified"
        for index = 0, new_count - 1 do
          if new_start + index <= api.nvim_buf_line_count(buffer) then
            api.nvim_buf_set_extmark(buffer, namespace, new_start + index - 1, 0, { sign_text = "│", sign_hl_group = group })
          end
        end
      end
    end
  end
end
api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "FocusGained" }, {
  group = autocmd_group,
  callback = function(event)
    vim.schedule(function()
      GitSigns.update(event.buf)
    end)
  end,
})
local pairs_map = { ["("] = ")", ["["] = "]", ["{"] = "}", ['"'] = '"', ["'"] = "'", ["`"] = "`" }
for open, close in pairs(pairs_map) do
  keymap("i", open, function()
    local column = api.nvim_win_get_cursor(0)[2]
    local line = api.nvim_get_current_line()
    if open == close and line:sub(column + 1, column + 1) == close then
      return "<Right>"
    end
    return open .. close .. "<Left>"
  end, { expr = true, desc = "Auto Pair" })
  if open ~= close then
    keymap("i", close, function()
      local column = api.nvim_win_get_cursor(0)[2]
      local line = api.nvim_get_current_line()
      if line:sub(column + 1, column + 1) == close then
        return "<Right>"
      end
      return close
    end, { expr = true, desc = "Auto Pair Close" })
  end
end
keymap("i", "<BS>", function()
  local column = api.nvim_win_get_cursor(0)[2]
  local line = api.nvim_get_current_line()
  local before = line:sub(column, column)
  local after = line:sub(column + 1, column + 1)
  if pairs_map[before] == after and before ~= "" then
    return "<BS><Del>"
  end
  return "<BS>"
end, { expr = true, desc = "Auto Pair Backspace" })
local surround_pairs = { ["("] = { "(", ")" }, [")"] = { "(", ")" }, ["["] = { "[", "]" }, ["]"] = { "[", "]" }, ["{"] = { "{", "}" }, ["}"] = { "{", "}" }, ["<"] = { "<", ">" }, [">"] = { "<", ">" }, ['"'] = { '"', '"' }, ["'"] = { "'", "'" }, ["`"] = { "`", "`" } }
local function surround_visual()
  local ok, key = pcall(fn.getcharstr)
  local pair = ok and surround_pairs[key]
  if not pair then
    return
  end
  local start_pos = fn.getpos("'<")
  local end_pos = fn.getpos("'>")
  local line = api.nvim_buf_get_lines(0, end_pos[2] - 1, end_pos[2], false)[1] or ""
  local end_column = math.min(end_pos[3], #line)
  api.nvim_buf_set_text(0, end_pos[2] - 1, end_column, end_pos[2] - 1, end_column, { pair[2] })
  api.nvim_buf_set_text(0, start_pos[2] - 1, start_pos[3] - 1, start_pos[2] - 1, start_pos[3] - 1, { pair[1] })
end
local function surround_delete_or_change(change)
  local ok, key = pcall(fn.getcharstr)
  local pair = ok and surround_pairs[key]
  if not pair then
    return
  end
  local replacement = pair
  if change then
    local ok2, key2 = pcall(fn.getcharstr)
    replacement = ok2 and surround_pairs[key2]
    if not replacement then
      return
    end
  else
    replacement = { "", "" }
  end
  local cursor = api.nvim_win_get_cursor(0)
  local line = api.nvim_get_current_line()
  local open_at, close_at
  for index = cursor[2] + 1, 1, -1 do
    if line:sub(index, index) == pair[1] then
      open_at = index
      break
    end
  end
  for index = cursor[2] + 1, #line do
    if line:sub(index, index) == pair[2] then
      close_at = index
      break
    end
  end
  if not open_at or not close_at then
    return
  end
  api.nvim_buf_set_text(0, cursor[1] - 1, close_at - 1, cursor[1] - 1, close_at, { replacement[2] })
  api.nvim_buf_set_text(0, cursor[1] - 1, open_at - 1, cursor[1] - 1, open_at, { replacement[1] })
end
local function flash_jump()
  local ok1, first = pcall(fn.getcharstr)
  if not ok1 or first == "\27" then
    return
  end
  local ok2, second = pcall(fn.getcharstr)
  if not ok2 or second == "\27" then
    return
  end
  local pattern = first .. second
  local top = fn.line("w0")
  local bottom = fn.line("w$")
  local matches = {}
  for line_number = top, bottom do
    local text = api.nvim_buf_get_lines(0, line_number - 1, line_number, false)[1] or ""
    local start = 1
    while true do
      local found = text:find(pattern, start, true)
      if not found then
        break
      end
      matches[#matches + 1] = { line_number, found - 1 }
      start = found + 1
    end
  end
  if #matches == 0 then
    notify("Pattern not found: " .. pattern)
    return
  end
  if #matches == 1 then
    api.nvim_win_set_cursor(0, { matches[1][1], matches[1][2] })
    return
  end
  local labels = "abcdefghijklmnopqrstuvwxyz"
  local namespace = api.nvim_create_namespace("NzpFlash")
  for index, match in ipairs(matches) do
    if index <= #labels then
      api.nvim_buf_set_extmark(0, namespace, match[1] - 1, match[2], { virt_text = { { labels:sub(index, index), "NzpGitConflict" } }, virt_text_pos = "overlay" })
    end
  end
  vim.cmd("redraw")
  local ok, key = pcall(fn.getcharstr)
  api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  local index = ok and labels:find(key, 1, true)
  if index and matches[index] then
    api.nvim_win_set_cursor(0, { matches[index][1], matches[index][2] })
  end
end
function Diagnostics.picker()
  local items = {}
  for _, diagnostic in ipairs(vim.diagnostic.get()) do
    local name = api.nvim_buf_get_name(diagnostic.bufnr)
    items[#items + 1] = {
      text = fn.fnamemodify(name, ":t") .. ":" .. (diagnostic.lnum + 1) .. " " .. diagnostic.message,
      buffer = diagnostic.bufnr,
      line = diagnostic.lnum + 1,
      column = diagnostic.col,
    }
  end
  if #items == 0 then
    notify("No diagnostics")
    return
  end
  Float.picker({
    title = "Diagnostics",
    items = function(query)
      local result = {}
      for _, item in ipairs(items) do
        if query == "" or item.text:lower():find(query:lower(), 1, true) then
          result[#result + 1] = item
        end
      end
      return result
    end,
    on_enter = function(item)
      api.nvim_set_current_buf(item.buffer)
      api.nvim_win_set_cursor(0, { item.line, item.column })
    end,
  })
end
function Keymaps.register()
  keymap({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to System Clipboard" })
  keymap("n", "<leader>Y", '"+Y', { desc = "Yank Line to System Clipboard" })
  keymap({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from System Clipboard" })
  keymap("n", "<leader>P", '"+P', { desc = "Paste from System Clipboard Before" })
  keymap({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
  keymap({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
  keymap({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
  keymap({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
  keymap("n", "<C-h>", "<C-w>h", { silent = true, desc = "Go to Left Window" })
  keymap("n", "<C-j>", "<C-w>j", { silent = true, desc = "Go to Lower Window" })
  keymap("n", "<C-k>", "<C-w>k", { silent = true, desc = "Go to Upper Window" })
  keymap("n", "<C-l>", "<C-w>l", { silent = true, desc = "Go to Right Window" })
  keymap("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
  keymap("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
  keymap("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
  keymap("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })
  keymap("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
  keymap("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
  keymap("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
  keymap("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
  keymap("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
  keymap("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })
  keymap("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
  keymap("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
  keymap("n", "<leader>bd", function()
    local buffer = api.nvim_get_current_buf()
    vim.cmd("bprevious")
    if api.nvim_get_current_buf() == buffer then
      vim.cmd("enew")
    end
    pcall(api.nvim_buf_delete, buffer, {})
  end, { desc = "Delete Buffer" })
  keymap("n", "<leader>bo", function()
    local current = api.nvim_get_current_buf()
    for _, buffer in ipairs(api.nvim_list_bufs()) do
      if buffer ~= current and vim.bo[buffer].buflisted then
        pcall(api.nvim_buf_delete, buffer, {})
      end
    end
  end, { desc = "Delete Other Buffers" })
  keymap("n", "<leader>bi", function()
    local visible = {}
    for _, tab in ipairs(api.nvim_list_tabpages()) do
      for _, window in ipairs(api.nvim_tabpage_list_wins(tab)) do
        visible[api.nvim_win_get_buf(window)] = true
      end
    end
    for _, buffer in ipairs(api.nvim_list_bufs()) do
      if not visible[buffer] and vim.bo[buffer].buflisted then
        pcall(api.nvim_buf_delete, buffer, {})
      end
    end
  end, { desc = "Delete Invisible Buffers" })
  keymap("n", "<leader>bD", "<cmd>bd<cr>", { desc = "Delete Buffer and Window" })
  keymap("n", "<S-h>", function()
    Buffers.cycle(-1)
  end, { desc = "Prev Buffer" })
  keymap("n", "<S-l>", function()
    Buffers.cycle(1)
  end, { desc = "Next Buffer" })
  keymap("n", "[b", function()
    Buffers.cycle(-1)
  end, { desc = "Prev Buffer" })
  keymap("n", "]b", function()
    Buffers.cycle(1)
  end, { desc = "Next Buffer" })
  keymap("n", "[B", function()
    Buffers.move(-1)
  end, { desc = "Move buffer prev" })
  keymap("n", "]B", function()
    Buffers.move(1)
  end, { desc = "Move buffer next" })
  keymap("n", "<leader>bp", function()
    local buffer = api.nvim_get_current_buf()
    Buffers.pinned[buffer] = not Buffers.pinned[buffer] or nil
    vim.cmd("redrawtabline")
    notify(Buffers.pinned[buffer] and "Buffer pinned" or "Buffer unpinned")
  end, { desc = "Toggle Pin" })
  keymap("n", "<leader>bP", function()
    Buffers.delete(Buffers.ordered())
  end, { desc = "Delete Non-Pinned Buffers" })
  keymap("n", "<leader>bl", function()
    Buffers.delete_side("left")
  end, { desc = "Delete Buffers to the Left" })
  keymap("n", "<leader>br", function()
    Buffers.delete_side("right")
  end, { desc = "Delete Buffers to the Right" })
  keymap("n", "<leader>bj", function()
    local buffers = Buffers.ordered()
    local letters = "abcdefghijklmnopqrstuvwxyz"
    local lines = {}
    for index, buffer in ipairs(buffers) do
      local name = api.nvim_buf_get_name(buffer)
      name = name == "" and "[No Name]" or fn.fnamemodify(name, ":t")
      lines[#lines + 1] = letters:sub(index, index) .. "  " .. name
    end
    notify(table.concat(lines, "\n"))
    Float.prompt("Pick Buffer", "", function(value)
      local index = value and letters:find(value:sub(1, 1), 1, true)
      if index and buffers[index] then
        api.nvim_set_current_buf(buffers[index])
      end
    end)
  end, { desc = "Pick Buffer" })
  for index = 1, 10 do
    keymap({ "n", "i" }, "<A-" .. (index % 10) .. ">", function()
      local buffer = Buffers.ordered()[index]
      if buffer then
        api.nvim_set_current_buf(buffer)
      end
    end, { desc = "Go to Buffer " .. index })
    keymap("n", "<leader>b" .. (index % 10), function()
      local buffer = Buffers.ordered()[index]
      if buffer then
        api.nvim_set_current_buf(buffer)
      end
    end, { desc = "Go to Buffer " .. index })
  end
  keymap("n", "gg", "<cmd>normal! gg<cr>", { desc = "Go to First Line" })
  keymap("n", "<C-w>", function()
    LeaderMenu.show("n", "<C-W>")
  end, { desc = "Show Window Keys", nowait = true })
  for _, prefix_key in ipairs({ "g", "[", "]", "z" }) do
    keymap("n", prefix_key, function()
      LeaderMenu.show("n", prefix_key)
    end, { desc = "Show " .. prefix_key .. " Keys", nowait = true })
  end
  keymap("x", "S", surround_visual, { desc = "Surround Selection" })
  keymap("n", "ds", function() surround_delete_or_change(false) end, { desc = "Delete Surround" })
  keymap("n", "cs", function() surround_delete_or_change(true) end, { desc = "Change Surround" })
  keymap({ "n", "x", "o" }, "s", flash_jump, { desc = "Flash Jump" })
  keymap("n", "<leader>cR", function()
    local old = api.nvim_buf_get_name(0)
    if old == "" then
      return
    end
    Float.prompt("Rename File", old, function(new)
      if new == old then
        return
      end
      local clients = vim.lsp.get_clients({ bufnr = 0 })
      local params = { files = { { oldUri = vim.uri_from_fname(old), newUri = vim.uri_from_fname(new) } } }
      for _, client in ipairs(clients) do
        if client:supports_method("workspace/willRenameFiles") then
          local response = client:request_sync("workspace/willRenameFiles", params, 1000, 0)
          if response and response.result then
            vim.lsp.util.apply_workspace_edit(response.result, client.offset_encoding)
          end
        end
      end
      fn.mkdir(fn.fnamemodify(new, ":h"), "p")
      fn.rename(old, new)
      vim.cmd("edit " .. fn.fnameescape(new))
      for _, client in ipairs(clients) do
        if client:supports_method("workspace/didRenameFiles") then
          client:notify("workspace/didRenameFiles", params)
        end
      end
      Tree.render()
    end, fn.fnamemodify(old, ":h"))
  end, { desc = "Rename File" })
  keymap({ "i", "n", "s" }, "<esc>", function()
    vim.cmd("nohlsearch")
    if vim.snippet and vim.snippet.active() then
      vim.snippet.stop()
    end
    return "<esc>"
  end, { expr = true, desc = "Escape and Clear hlsearch" })
  keymap("n", "<leader>ur", "<cmd>nohlsearch<bar>diffupdate<bar>normal! <C-L><cr>", { desc = "Redraw / Clear hlsearch / Diff Update" })
  keymap("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
  keymap("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
  keymap("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
  keymap("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
  keymap("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
  keymap("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
  keymap("i", ",", ",<c-g>u")
  keymap("i", ".", ".<c-g>u")
  keymap("i", ";", ";<c-g>u")
  keymap({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
  keymap("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })
  keymap("x", "<", "<gv")
  keymap("x", ">", ">gv")
  keymap("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
  keymap("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })
  keymap("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
  keymap("n", "<leader>xl", function()
    local ok, err = pcall(fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
    if not ok then
      notify(err)
    end
  end, { desc = "Location List" })
  keymap("n", "<leader>xq", function()
    local ok, err = pcall(fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
    if not ok then
      notify(err)
    end
  end, { desc = "Quickfix List" })
  keymap("n", "[q", vim.cmd.cprevious, { desc = "Previous Quickfix" })
  keymap("n", "]q", vim.cmd.cnext, { desc = "Next Quickfix" })
  keymap("n", "<leader>ui", function()
    local output = api.nvim_exec2("Inspect", { output = true }).output
    local lines = vim.split(output, "\n", { plain = true })
    local width = 40
    for _, line in ipairs(lines) do
      width = math.max(width, math.min(100, vim.fn.strdisplaywidth(line) + 4))
    end
    local buffer = api.nvim_create_buf(false, true)
    local height = math.min(#lines, math.floor(vim.o.lines * 0.8))
    local window = Float.make(buffer, width, height, math.floor((vim.o.columns - width) / 2), math.floor((vim.o.lines - height) / 2), "Inspect Pos", " q close ")
    api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
    vim.bo[buffer].modifiable = false
    keymap("n", "q", function()
      Float.close(buffer, window)
    end, { buffer = buffer, desc = "Close" })
  end, { desc = "Inspect Pos" })
  keymap("n", "<leader>uI", function()
    vim.treesitter.inspect_tree()
    api.nvim_input("I")
  end, { desc = "Inspect Tree" })
  for _, entry in ipairs({
    { "<leader>qq", "<cmd>qa<cr>", "Quit All" },
    { "<leader>-", "<C-W>s", "Split Window Below" },
    { "<leader>|", "<C-W>v", "Split Window Right" },
    { "<leader>wd", "<C-W>c", "Delete Window" },
    { "<leader><tab>l", "<cmd>tablast<cr>", "Last Tab" },
    { "<leader><tab>o", "<cmd>tabonly<cr>", "Close Other Tabs" },
    { "<leader><tab>f", "<cmd>tabfirst<cr>", "First Tab" },
    { "<leader><tab><tab>", "<cmd>tabnew<cr>", "New Tab" },
    { "<leader><tab>]", "<cmd>tabnext<cr>", "Next Tab" },
    { "<leader><tab>d", "<cmd>tabclose<cr>", "Close Tab" },
    { "<leader><tab>[", "<cmd>tabprevious<cr>", "Previous Tab" },
  }) do
    keymap("n", entry[1], entry[2], { desc = entry[3] })
  end
  for _, entry in ipairs({
    { "<leader>uw", "wrap", nil, nil, "Toggle Wrap" },
    { "<leader>uL", "relativenumber", nil, nil, "Toggle Relative Number" },
    { "<leader>uc", "conceallevel", 2, 0, "Toggle Conceal Level" },
    { "<leader>uA", "showtabline", 2, 0, "Toggle Tabline" },
    { "<leader>ub", "background", "dark", "light", "Toggle Dark Background" },
  }) do
    keymap("n", entry[1], function()
      toggle_option(entry[2], entry[3], entry[4])
    end, { desc = entry[5] })
  end
  keymap("n", "<leader>ul", function()
    vim.g.line_numbers = vim.g.line_numbers == false
    vim.wo.number = vim.g.line_numbers
    vim.wo.relativenumber = vim.g.line_numbers
    notify("line number: " .. tostring(vim.g.line_numbers))
  end, { desc = "Toggle Line Number" })
  keymap("n", "<leader>ud", function()
    local enabled = not vim.diagnostic.is_enabled()
    vim.diagnostic.enable(enabled)
    notify("diagnostics: " .. tostring(enabled))
  end, { desc = "Toggle Diagnostics" })
  keymap("n", "<leader>uh", function()
    local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 })
    notify("inlay hints: " .. tostring(enabled))
  end, { desc = "Toggle Inlay Hints" })
  keymap("n", "<leader>uT", function()
    if vim.b.nzp_treesitter then
      vim.treesitter.stop(0)
      vim.b.nzp_treesitter = false
    else
      vim.b.nzp_treesitter = pcall(vim.treesitter.start, 0)
    end
    notify("treesitter: " .. tostring(vim.b.nzp_treesitter))
  end, { desc = "Toggle Treesitter Highlight" })
  keymap("n", "<leader>e", function()
    Tree.toggle(workspace_root(), "root")
  end, { desc = "Explorer (Root Dir)" })
  keymap("n", "<leader>fe", function()
    Tree.toggle(workspace_root(), "root")
  end, { desc = "Explorer (Root Dir)" })
  keymap("n", "<leader>E", function()
    Tree.toggle(Tree.current_file_directory(), "file")
  end, { desc = "Explorer (Current File Dir)" })
  keymap("n", "<leader>fE", function()
    Tree.toggle(Tree.current_file_directory(), "file")
  end, { desc = "Explorer (Current File Dir)" })
  keymap("n", "<leader>gg", function()
    Tools.lazygit(workspace_root())
  end, { desc = "Lazygit (Root Dir)" })
  keymap("n", "<leader>gG", function()
    Tools.lazygit(fn.getcwd())
  end, { desc = "Lazygit (cwd)" })
  keymap("n", "<leader>gf", function()
    Tools.lazygit(workspace_root(), api.nvim_buf_get_name(0))
  end, { desc = "Git Current File History" })
  keymap("n", "<leader>fy", function()
    local file = api.nvim_buf_get_name(0)
    Tools.yazi(file == "" and fn.getcwd() or file)
  end, { desc = "Open Yazi at the current file" })
  keymap("n", "<leader>fY", function()
    Tools.yazi(fn.getcwd())
  end, { desc = "Open Yazi in the current working directory" })
  keymap("n", "<leader>ft", function()
    Tools.toggle_terminal(workspace_root())
  end, { desc = "Terminal (Root Dir)" })
  keymap("n", "<leader>fT", function()
    Tools.toggle_terminal(fn.getcwd())
  end, { desc = "Terminal (cwd)" })
  keymap({ "n", "t" }, "<C-/>", function()
    Tools.toggle_terminal(workspace_root())
  end, { desc = "Terminal (Root Dir)" })
  keymap({ "n", "t" }, "<C-_>", function()
    Tools.toggle_terminal(workspace_root())
  end, { desc = "Terminal (Root Dir)" })
  keymap("n", "<leader>qs", function()
    if fn.filereadable(Session.file()) == 1 then
      Session.recording = true
      vim.cmd("source " .. fn.fnameescape(Session.file()))
    else
      notify("No saved session for this directory")
    end
  end, { desc = "Restore Session" })
  keymap("n", "<leader>ql", function()
    local last = Session.directory .. "/last.vim"
    if fn.filereadable(last) == 1 then
      Session.recording = true
      vim.cmd("source " .. fn.fnameescape(last))
    else
      notify("No last session")
    end
  end, { desc = "Restore Last Session" })
  keymap("n", "<leader>qd", function()
    Session.recording = false
    notify("Session recording stopped")
  end, { desc = "Don't Save Current Session" })
  keymap({ "n", "x" }, "<leader>cf", function()
    Format.buffer(0, false)
  end, { desc = "Format" })
  keymap("n", "<leader>uf", function()
    Format.toggle(false)
  end, { desc = "Toggle Auto Format (Global)" })
  keymap("n", "<leader>uF", function()
    Format.toggle(true)
  end, { desc = "Toggle Auto Format (Buffer)" })
  keymap("n", "<leader>tf", function()
    Format.toggle(false)
  end, { desc = "Toggle Auto Format (Global)" })
  keymap("n", "<leader>cl", function()
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    if #clients == 0 then
      notify("No language server attached to this file")
      return
    end
    local names = {}
    for _, client in ipairs(clients) do
      names[#names + 1] = client.name .. " (" .. (client.workspace_root or "no root") .. ")"
    end
    notify(table.concat(names, "\n"))
  end, { desc = "Lsp Info" })
  keymap("n", "<leader>ss", vim.lsp.buf.document_symbol, { desc = "LSP Symbols" })
  keymap("n", "<leader>sS", function()
    Float.prompt("Workspace Symbol", "", function(value)
      if value and value ~= "" then
        vim.lsp.buf.workspace_symbol(value)
      end
    end)
  end, { desc = "LSP Workspace Symbols" })
  keymap("i", "<Tab>", function()
    if fn.pumvisible() == 1 then
      return "<C-n>"
    end
    if vim.snippet and vim.snippet.active({ direction = 1 }) then
      return "<cmd>lua vim.snippet.jump(1)<cr>"
    end
    return "<Tab>"
  end, { expr = true, desc = "Next Completion Item" })
  keymap("i", "<S-Tab>", function()
    if fn.pumvisible() == 1 then
      return "<C-p>"
    end
    if vim.snippet and vim.snippet.active({ direction = -1 }) then
      return "<cmd>lua vim.snippet.jump(-1)<cr>"
    end
    return "<S-Tab>"
  end, { expr = true, desc = "Previous Completion Item" })
  keymap("i", "<CR>", function()
    if fn.pumvisible() == 1 and fn.complete_info({ "selected" }).selected ~= -1 then
      return "<C-y>"
    end
    return "<CR>"
  end, { expr = true, desc = "Confirm Completion Item" })
  keymap("i", "<C-Space>", function()
    vim.lsp.completion.get()
  end, { desc = "Trigger Completion" })
  keymap("i", "<C-e>", function()
    return fn.pumvisible() == 1 and "<C-e>" or "<C-e>"
  end, { expr = true, desc = "Hide Completion" })
  for _, entry in ipairs({
    { "]d", true, nil, "Next Diagnostic" }, { "[d", false, nil, "Prev Diagnostic" },
    { "]e", true, vim.diagnostic.severity.ERROR, "Next Error" },
    { "[e", false, vim.diagnostic.severity.ERROR, "Prev Error" },
    { "]w", true, vim.diagnostic.severity.WARN, "Next Warning" },
    { "[w", false, vim.diagnostic.severity.WARN, "Prev Warning" },
  }) do
    keymap("n", entry[1], function()
      Diagnostics.jump(entry[2], entry[3])
    end, { desc = entry[4] })
  end
  keymap("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
  keymap("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })

  keymap("n", "<leader>st", function()
    Search.grep(vim.fn.getcwd(), "TODO|FIXME|HACK|NOTE")
  end, { desc = "Todo" })
  keymap("n", "<leader>sb", function()
    local entries = {}
    for index, line in ipairs(api.nvim_buf_get_lines(0, 0, -1, false)) do
      entries[#entries + 1] = { label = index .. ": " .. line, line = index }
    end
    Search.simple_picker("Buffer Lines", entries, function(entry)
      api.nvim_win_set_cursor(0, { entry.line, 0 })
    end)
  end, { desc = "Buffer Lines" })
  keymap("n", "<leader>sk", function()
    local entries = {}
    for mode, registry in pairs(menu_registry) do
      for keys, entry in pairs(registry) do
        entries[#entries + 1] = { label = mode .. " " .. keys:gsub("^ ", "<leader>") .. "  " .. (entry.desc or "") }
      end
    end
    table.sort(entries, function(a, b) return a.label < b.label end)
    Search.simple_picker("Keymaps", entries, function() end)
  end, { desc = "Keymaps" })
  keymap("n", "<leader>sm", function()
    local entries = {}
    for _, mark in ipairs(fn.getmarklist()) do
      entries[#entries + 1] = { label = mark.mark .. "  " .. (mark.file or ""), mark = mark.mark:sub(2) }
    end
    Search.simple_picker("Marks", entries, function(entry)
      vim.cmd("normal! '" .. entry.mark)
    end)
  end, { desc = "Marks" })
  keymap("n", '<leader>s"', function()
    local entries = {}
    for _, register in ipairs(vim.split("abcdefghijklmnopqrstuvwxyz0123456789", "")) do
      local value = fn.getreg(register)
      if value ~= "" then
        entries[#entries + 1] = { label = register .. "  " .. value:gsub("\n", " "), register = register }
      end
    end
    Search.simple_picker("Registers", entries, function(entry)
      fn.setreg('"', fn.getreg(entry.register))
    end)
  end, { desc = "Registers" })
  keymap("n", "<leader>sc", function()
    local entries = {}
    for index = fn.histnr("command"), 1, -1 do
      entries[#entries + 1] = { label = fn.histget("command", index) }
    end
    Search.simple_picker("Command History", entries, function(entry)
      vim.cmd(entry.label)
    end)
  end, { desc = "Command History" })
  keymap("n", "<leader>sh", function()
    local entries = {}
    for _, tag in ipairs(fn.getcompletion("", "help")) do
      entries[#entries + 1] = { label = tag }
    end
    Search.simple_picker("Help Pages", entries, function(entry)
      vim.cmd("help " .. entry.label)
    end)
  end, { desc = "Help Pages" })
  keymap("n", "<leader>gc", function()
    local entries = {}
    for _, line in ipairs(fn.systemlist("git log --oneline -100")) do
      entries[#entries + 1] = { label = line, hash = line:match("^%S+") }
    end
    Search.simple_picker("Git Commits", entries, function(entry)
      vim.cmd("terminal git show " .. entry.hash)
    end)
  end, { desc = "Git Commits" })
  keymap("n", "<leader>gs", function()
    local entries = {}
    for _, line in ipairs(fn.systemlist("git status --porcelain")) do
      entries[#entries + 1] = { label = line, file = line:sub(4) }
    end
    Search.simple_picker("Git Status", entries, function(entry)
      open_in_main_window(vim.fn.getcwd() .. "/" .. entry.file)
    end)
  end, { desc = "Git Status" })
  keymap("n", "<leader>gb", function()
    local file = api.nvim_buf_get_name(0)
    local entries = {}
    for _, line in ipairs(fn.systemlist("git blame --date=short -- " .. fn.shellescape(file))) do
      entries[#entries + 1] = { label = line }
    end
    Search.simple_picker("Git Blame", entries, function() end)
  end, { desc = "Git Blame" })
  keymap("n", "<leader>wm", "<cmd>only<cr>", { desc = "Maximize Window" })

  keymap("n", "<leader>fp", function()
    local seen = {}
    local entries = {}
    for _, file in ipairs(vim.v.oldfiles or {}) do
      local directory = fn.fnamemodify(file, ":h")
      if not seen[directory] and fn.isdirectory(directory) == 1 then
        seen[directory] = true
        entries[#entries + 1] = { label = directory }
      end
    end
    Search.simple_picker("Projects", entries, function(entry)
      vim.cmd("cd " .. fn.fnameescape(entry.label))
      Tree.toggle(entry.label)
    end)
  end, { desc = "Projects" })
  keymap("n", "<leader>sn", function()
    local entries = {}
    for _, line in ipairs(vim.split(api.nvim_exec2("messages", { output = true }).output, "\n")) do
      if line ~= "" then
        entries[#entries + 1] = { label = line }
      end
    end
    Search.simple_picker("Notifications", entries, function() end)
  end, { desc = "Notifications" })
  keymap("n", "<leader>so", function()
    local entries = {}
    for name in pairs(api.nvim_get_all_options_info()) do
      entries[#entries + 1] = { label = name .. " = " .. tostring(vim.o[name]), name = name }
    end
    table.sort(entries, function(a, b) return a.label < b.label end)
    Search.simple_picker("Options", entries, function(entry)
      Float.prompt("Set " .. entry.name, tostring(vim.o[entry.name]), function(value)
        vim.o[entry.name] = value
      end)
    end)
  end, { desc = "Options" })
  keymap("n", "<leader>sM", function()
    local entries = {}
    for _, page in ipairs(fn.getcompletion("", "shellcmd")) do
      entries[#entries + 1] = { label = page }
    end
    Search.simple_picker("Man Pages", entries, function(entry)
      vim.cmd("Man " .. entry.label)
    end)
  end, { desc = "Man Pages" })
  keymap("n", "<leader>uC", function()
    local entries = {}
    for _, name in ipairs(fn.getcompletion("", "color")) do
      entries[#entries + 1] = { label = name }
    end
    Search.simple_picker("Colorschemes", entries, function(entry)
      vim.cmd("colorscheme " .. entry.label)
    end)
  end, { desc = "Colorschemes" })
  keymap("n", "<leader>gS", function()
    local entries = {}
    for _, line in ipairs(fn.systemlist("git stash list")) do
      entries[#entries + 1] = { label = line }
    end
    Search.simple_picker("Git Stash", entries, function() end)
  end, { desc = "Git Stash" })
  keymap("n", "<leader>gl", function()
    local file = api.nvim_buf_get_name(0)
    local entries = {}
    for _, line in ipairs(fn.systemlist("git log --oneline -100 -- " .. fn.shellescape(file))) do
      entries[#entries + 1] = { label = line, hash = line:match("^%S+") }
    end
    Search.simple_picker("Git File History", entries, function(entry)
      vim.cmd("terminal git show " .. entry.hash .. " -- " .. fn.shellescape(file))
    end)
  end, { desc = "Git File History" })
  keymap("n", "<leader>cs", function()
    vim.lsp.buf.document_symbol()
  end, { desc = "Document Symbols" })

  keymap("n", "<leader>um", function()
    local buffer = api.nvim_get_current_buf()
    local namespace = api.nvim_create_namespace("NzpMarkdown")
    if vim.b[buffer].markdown_rendered then
      api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
      vim.b[buffer].markdown_rendered = false
      return
    end
    local lines = api.nvim_buf_get_lines(buffer, 0, -1, false)
    local table_widths = {}
    local function visible_width(text)
      local visible = text:gsub("%[([^%]]+)%]%([^)]+%)", "%1"):gsub("`", ""):gsub("%*%*", "")
      return fn.strdisplaywidth(vim.trim(visible))
    end
    local function compute_table_widths(start_index)
      local widths = {}
      local index = start_index
      while index <= #lines and lines[index]:match("^|") do
        if not lines[index]:match("^|[%s%-:|]+|$") then
          local cells = vim.split(lines[index]:sub(2, -2), "|", { plain = true })
          for cell_index, cell in ipairs(cells) do
            widths[cell_index] = math.max(widths[cell_index] or 0, visible_width(cell))
          end
        end
        index = index + 1
      end
      return widths
    end
    local in_code = false
    for index, line in ipairs(lines) do
      local row = index - 1
      if line:match("^```") then
        in_code = not in_code
      elseif in_code then
        api.nvim_buf_set_extmark(buffer, namespace, row, 0, { end_col = #line, hl_group = "NzpCode", hl_eol = true, priority = 50 })
      elseif line:match("^|") then
        if index == 1 or not lines[index - 1]:match("^|") then
          table_widths = compute_table_widths(index)
          local top = "┌"
          for _, width in ipairs(table_widths) do
            top = top .. string.rep("─", width + 2) .. "┬"
          end
          api.nvim_buf_set_extmark(buffer, namespace, row, 0, {
            virt_lines = { { { top:sub(1, -4) .. "┐", "Comment" } } },
            virt_lines_above = true,
          })
        end
        if index == #lines or not lines[index + 1]:match("^|") then
          local bottom = "└"
          for _, width in ipairs(table_widths) do
            bottom = bottom .. string.rep("─", width + 2) .. "┴"
          end
          api.nvim_buf_set_extmark(buffer, namespace, row, 0, {
            virt_lines = { { { bottom:sub(1, -4) .. "┘", "Comment" } } },
          })
        end
        local separator = line:match("^|[%s%-:|]+|$") ~= nil
        local position = 1
        local cells = vim.split(line:sub(2, -2), "|", { plain = true })
        for cell_index, cell in ipairs(cells) do
          local cell_start = position + 1
          local padding = (table_widths[cell_index] or 0) - visible_width(cell)
          if padding > 0 and not separator then
            api.nvim_buf_set_extmark(buffer, namespace, row, cell_start + #cell - 1, {
              virt_text = { { string.rep(" ", padding), "Normal" } },
              virt_text_pos = "inline",
            })
          end

          position = cell_start + #cell
        end
        if separator then
          local separator_width = 1
          for _, width in ipairs(table_widths) do
            separator_width = separator_width + width + 3
          end
          api.nvim_buf_set_extmark(buffer, namespace, row, 0, { virt_text = { { string.rep("─", separator_width), "Comment" } }, virt_text_pos = "overlay" })
        else
          for pipe in line:gmatch("()|") do
            api.nvim_buf_set_extmark(buffer, namespace, row, pipe - 1, { end_col = pipe, conceal = "│", hl_group = "Comment" })
          end
        end
      else
        local hashes, heading = line:match("^(#+)%s+(.*)$")
        if hashes then
          api.nvim_buf_set_extmark(buffer, namespace, row, 0, { end_col = #hashes + 1, conceal = string.rep("█", #hashes) .. " ", hl_group = "Title" })
          api.nvim_buf_set_extmark(buffer, namespace, row, #hashes + 1, { end_col = #line, hl_group = "Title", hl_eol = true })
        end
        if line:match("^%s*[-*]%s%[[ xX]%]") then
          local checked = line:match("%[[xX]%]") ~= nil
          api.nvim_buf_set_extmark(buffer, namespace, row, line:find("[-*]") - 1, { end_col = line:find("%]"), conceal = checked and "☑" or "☐" })
        elseif line:match("^%s*[-*]%s") then
          api.nvim_buf_set_extmark(buffer, namespace, row, line:find("[-*]") - 1, { end_col = line:find("[-*]"), conceal = "●" })
        end
        local ordered = line:match("^%s*(%d+[.)])%s")
        if ordered then
          api.nvim_buf_set_extmark(buffer, namespace, row, line:find("%d") - 1, { end_col = line:find("%d") + #ordered - 1, hl_group = "Title" })
        end
        if line:match("^>%s") then
          api.nvim_buf_set_extmark(buffer, namespace, row, 0, { end_col = 1, conceal = "▎", hl_group = "Comment" })
          end
        if line:match("^%-%-%-+$") or line:match("^%*%*%*+$") then
          api.nvim_buf_set_extmark(buffer, namespace, row, 0, { end_col = #line, conceal = string.rep("─", 60), hl_group = "Comment" })
        end
        for bold_start, bold_end in line:gmatch("()%*%*[^*]+%*%*()") do
          api.nvim_buf_set_extmark(buffer, namespace, row, bold_start - 1, { end_col = bold_start + 1, conceal = "" })
          api.nvim_buf_set_extmark(buffer, namespace, row, bold_end - 3, { end_col = bold_end - 1, conceal = "" })
          api.nvim_buf_set_extmark(buffer, namespace, row, bold_start + 1, { end_col = bold_end - 3, hl_group = "Bold" })
        end
        for code_start, code_text, code_end in line:gmatch("()`([^`]+)`()") do
          api.nvim_buf_set_extmark(buffer, namespace, row, code_start - 1, { end_col = code_start, conceal = "" })
          api.nvim_buf_set_extmark(buffer, namespace, row, code_end - 2, { end_col = code_end - 1, conceal = "" })
          api.nvim_buf_set_extmark(buffer, namespace, row, code_start, { end_col = code_start + #code_text, hl_group = "String" })
        end
        for link_start, link_text, link_end in line:gmatch("()%[([^%]]+)%]%([^)]+%)()") do
          api.nvim_buf_set_extmark(buffer, namespace, row, link_start - 1, { end_col = link_start, conceal = "" })
          api.nvim_buf_set_extmark(buffer, namespace, row, link_start + #link_text, { end_col = link_end - 1, conceal = "" })
          api.nvim_buf_set_extmark(buffer, namespace, row, link_start, { end_col = link_start + #link_text, hl_group = "Underlined" })
        end
      end
    end
    vim.wo.conceallevel = 2
    vim.wo.concealcursor = ""
    vim.wo.wrap = false
    vim.b[buffer].markdown_rendered = true
  end, { desc = "Toggle Markdown Render" })
  keymap("n", "<leader>uV", function()
    local buffer = api.nvim_get_current_buf()
    local namespace = api.nvim_create_namespace("NzpCsv")
    if vim.b[buffer].csv_view then
      api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
      vim.b[buffer].csv_view = false
      return
    end
    local widths = {}
    local rows = {}
    for _, line in ipairs(api.nvim_buf_get_lines(buffer, 0, -1, false)) do
      local cells = vim.split(line, ",", { plain = true })
      rows[#rows + 1] = cells
      for index, cell in ipairs(cells) do
        widths[index] = math.max(widths[index] or 0, fn.strdisplaywidth(cell))
      end
    end
    for row_index, cells in ipairs(rows) do
      local parts = {}
      for index, cell in ipairs(cells) do
        parts[#parts + 1] = cell .. string.rep(" ", widths[index] - fn.strdisplaywidth(cell))
      end
      api.nvim_buf_set_extmark(buffer, namespace, row_index - 1, 0, {
        virt_text = { { table.concat(parts, " │ "), "Comment" } },
        virt_text_pos = "overlay",
      })
    end
    vim.b[buffer].csv_view = true
  end, { desc = "Toggle CSV View" })

  local function select_node(types, inner)
    local node = vim.treesitter.get_node()
    while node and not vim.tbl_contains(types, node:type()) do
      node = node:parent()
    end
    if not node then
      return
    end
    local start_row, start_col, end_row, end_col = node:range()
    if inner then
      local body = node:child(node:child_count() - 1)
      if body then
        start_row, start_col, end_row, end_col = body:range()
      end
    end
    api.nvim_win_set_cursor(0, { start_row + 1, start_col })
    vim.cmd("normal! v")
    api.nvim_win_set_cursor(0, { end_row + 1, math.max(end_col - 1, 0) })
  end
  for _, item in ipairs({
    { "af", { "function_declaration", "function_definition", "method_declaration", "arrow_function", "function" }, false },
    { "if", { "function_declaration", "function_definition", "method_declaration", "arrow_function", "function" }, true },
    { "ac", { "class_declaration", "class_definition", "struct_item", "impl_item", "type_declaration" }, false },
    { "ic", { "class_declaration", "class_definition", "struct_item", "impl_item", "type_declaration" }, true },
  }) do
    keymap({ "x", "o" }, item[1], function()
      select_node(item[2], item[3])
    end, { desc = "Text Object " .. item[1] })
  end
  keymap("n", "<leader>xx", Diagnostics.picker, { desc = "Diagnostics" })
  keymap("n", "<leader>xX", function()
    vim.diagnostic.setloclist()
    vim.cmd("lopen")
  end, { desc = "Buffer Diagnostics" })
  keymap("n", "<leader>dq", function()
    vim.diagnostic.setqflist()
    vim.cmd("copen")
  end, { desc = "Diagnostics to Quickfix" })
  keymap("n", "<leader>ff", function()
    Search.find_files(workspace_root())
  end, { desc = "Find Files (Root Dir)" })
  keymap("n", "<leader><space>", function()
    Search.find_files(workspace_root())
  end, { desc = "Find Files (Root Dir)" })
  keymap("n", "<leader>sf", function()
    Search.find_files(workspace_root())
  end, { desc = "Find Files (Root Dir)" })
  keymap("n", "<leader>fF", function()
    Search.find_files(fn.getcwd())
  end, { desc = "Find Files (cwd)" })
  keymap("n", "<leader>fb", function()
    local buffers = Buffers.ordered()
    Float.picker({
      title = "Buffers",
      items = function(query)
        local items = {}
        for _, buffer in ipairs(buffers) do
          local name = api.nvim_buf_get_name(buffer)
          name = name == "" and "[No Name]" or fn.fnamemodify(name, ":~:.")
          local label = name .. (vim.bo[buffer].modified and " [+]" or "")
          if query == "" or label:lower():find(query:lower(), 1, true) then
            items[#items + 1] = { label = label, buffer = buffer }
          end
        end
        return items
      end,
      on_select = function(entry)
        api.nvim_set_current_buf(entry.buffer)
      end,
    })
  end, { desc = "Buffers" })
  keymap("n", "<leader>fr", function()
    Search.recent_files(false)
  end, { desc = "Recent" })
  keymap("n", "<leader>fR", function()
    Search.recent_files(true)
  end, { desc = "Recent (cwd)" })
  keymap("n", "<leader>/", function()
    Search.grep(workspace_root())
  end, { desc = "Grep (Root Dir)" })
  keymap("n", "<leader>sg", function()
    Search.grep(workspace_root())
  end, { desc = "Grep (Root Dir)" })
  keymap("n", "<leader>sG", function()
    Search.grep(fn.getcwd())
  end, { desc = "Grep (cwd)" })
  keymap("n", "<leader>sw", function()
    Search.grep(workspace_root(), fn.expand("<cword>"))
  end, { desc = "Word (Root Dir)" })
  keymap("x", "<leader>sw", function()
    local start = fn.getpos("v")
    local finish = fn.getpos(".")
    local lines = fn.getregion(start, finish, { type = fn.mode() })
    Search.grep(workspace_root(), table.concat(lines, "\n"))
  end, { desc = "Selection (Root Dir)" })
  keymap("n", "<leader>sr", function()
    Search.replace("project")
  end, { desc = "Replace in Project" })
  keymap("n", "<leader>sF", function()
    Search.replace("buffer")
  end, { desc = "Replace in Buffer" })
  keymap("n", "<Space>", function()
    LeaderMenu.show("n")
  end, { desc = "Leader Menu", nowait = true })
  keymap("x", "<Space>", function()
    LeaderMenu.show("x")
  end, { desc = "Leader Menu", nowait = true })
  keymap("n", "/", function()
    Search.current_file(false)
  end, { desc = "Search Current File" })
  keymap("n", "?", function()
    Search.current_file(true)
  end, { desc = "Search Current File Backward" })
  keymap("n", ":", function()
    Float.command_line(false)
  end, { desc = "Command Line" })
  keymap("x", ":", function()
    Float.command_line(true)
  end, { desc = "Command Line" })
end
api.nvim_create_autocmd("BufReadPost", {
  group = autocmd_group,
  pattern = "*.md",
  callback = function()
    vim.schedule(function()
      if not vim.b.markdown_rendered then
        menu_registry.n[" um"].callback()
      end
    end)
  end,
})
api.nvim_create_autocmd("InsertEnter", {
  group = autocmd_group,
  pattern = "*.md",
  callback = function(event)
    api.nvim_buf_clear_namespace(event.buf, api.nvim_create_namespace("NzpMarkdown"), 0, -1)
  end,
})
api.nvim_create_autocmd("InsertLeave", {
  group = autocmd_group,
  pattern = "*.md",
  callback = function(event)
    vim.b[event.buf].markdown_rendered = false
    vim.schedule(function()
      menu_registry.n[" um"].callback()
    end)
  end,
})
api.nvim_create_autocmd("BufReadPost", {
  group = autocmd_group,
  pattern = "*.csv",
  callback = function()
    vim.schedule(function()
      if not vim.b.csv_view then
        api.nvim_feedkeys(" uV", "mt", false)
      end
    end)
  end,
})
api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "TextChanged", "InsertLeave" }, {
  group = autocmd_group,
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then return end
    local namespace = api.nvim_create_namespace("NzpIndent")
    api.nvim_buf_clear_namespace(event.buf, namespace, 0, -1)
    for row, line in ipairs(api.nvim_buf_get_lines(event.buf, 0, -1, false)) do
      local indent = #line:match("^ *")
      for column = 0, indent - 2, 2 do
        api.nvim_buf_set_extmark(event.buf, namespace, row - 1, column, { virt_text = { { "│", "Comment" } }, virt_text_pos = "overlay" })
      end
    end
  end,
})
api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
  group = autocmd_group,
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then return end
    local namespace = api.nvim_create_namespace("NzpIndentCurrent")
    api.nvim_buf_clear_namespace(event.buf, namespace, 0, -1)
    local cursor = api.nvim_win_get_cursor(0)
    local indent = #api.nvim_buf_get_lines(event.buf, cursor[1] - 1, cursor[1], false)[1]:match("^ *")
    if indent < 2 then return end
    local column = indent - 2
    for row, line in ipairs(api.nvim_buf_get_lines(event.buf, 0, -1, false)) do
      if #line:match("^ *") > column then
        api.nvim_buf_set_extmark(event.buf, namespace, row - 1, column, { virt_text = { { "│", "Keyword" } }, virt_text_pos = "overlay", priority = 200 })
      end
    end
  end,
})
api.nvim_create_autocmd("FileType", {
  group = autocmd_group,
  pattern = { "gomod", "gowork", "gosum" },
  callback = function(event)
    local namespace = api.nvim_create_namespace("NzpGoMod")
    for row, line in ipairs(api.nvim_buf_get_lines(event.buf, 0, -1, false)) do
      local keyword = line:match("^%s*(%a+)")
      if keyword and ({ module = true, require = true, replace = true, exclude = true, retract = true, use = true, go = true, toolchain = true })[keyword] then
        local start = line:find(keyword, 1, true)
        api.nvim_buf_set_extmark(event.buf, namespace, row - 1, start - 1, { end_col = start - 1 + #keyword, hl_group = "Keyword" })
      end
      for version_start, version in line:gmatch("()(v[0-9][^%s]*)") do
        api.nvim_buf_set_extmark(event.buf, namespace, row - 1, version_start - 1, { end_col = version_start - 1 + #version, hl_group = "String" })
      end
    end
  end,
})
Keymaps.register()
