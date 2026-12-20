-- Requires Neovim 0.13+ (built-in plugin manager, ui2, multicursor, vim.hl.hl_op).
if vim.fn.has 'nvim-0.13' == 0 then
  vim.notify('This config requires Neovim 0.13 or newer', vim.log.levels.ERROR)
  return
end

-- Experimental redesigned message/cmdline UI: no more "Press ENTER" prompts.
pcall(function() require('vim._core.ui2').enable {} end)

require 'options'
vim.cmd.colorscheme 'kumo'
require 'keymaps'
require 'autocmds'
require 'lsp'
require('pack').setup()
