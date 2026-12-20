-- [[ Options ]]
-- See `:help vim.o` and `:help option-list`

-- Leader must be set before any plugin mappings are created.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = 'a'
vim.o.showmode = false -- mode is shown in the statusline

-- Sync clipboard with the OS. Scheduled because it can slow down startup.
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 250 -- also drives `current_line` diagnostics (CursorHold) in 0.13
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.inccommand = 'split'
vim.o.scrolloff = 10
vim.o.confirm = true

-- Whitespace display (0.13: `vim.o` accepts table values)
vim.o.list = true
vim.o.listchars = { tab = '» ', trail = '·', nbsp = '␣', space = '·' }

-- Indentation: 4 spaces by default (Lua overrides in after/ftplugin/lua.lua)
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true

-- [[ Folding ]] (replaces nvim-origami)
-- Treesitter folds by default; buffers with an LSP that supports
-- `textDocument/foldingRange` switch to LSP folds in lua/lsp.lua.
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldtext = '' -- show the highlighted first line of the fold
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldcolumn = '1'
vim.o.fillchars = {
  fold = ' ',
  foldopen = '\u{f107}', -- nf-fa-angle_down
  foldclose = '\u{f105}', -- nf-fa-angle_right
  foldsep = ' ',
}

-- [[ Shell: Nushell ]]
-- `executable()` returns 0/1, and 0 is truthy in Lua, so compare explicitly.
if vim.fn.executable 'nu' == 1 then
  vim.o.shell = 'nu'
  vim.o.shellcmdflag = '-c'
  vim.o.shellredir = 'o+e> %s' -- nu syntax for "stdout and stderr to file"
  vim.o.shellpipe = 'o+e> %s'
  vim.o.shellquote = ''
  vim.o.shellxquote = ''
end
