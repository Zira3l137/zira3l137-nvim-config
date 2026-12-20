-- [[ Basic Autocommands ]]
-- See `:help lua-guide-autocommands`
local group = vim.api.nvim_create_augroup('user-basic', { clear = true })

-- Highlight yanked and put text (vim.hl.on_yank is deprecated in 0.13)
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight yanked/put text',
  group = group,
  callback = function() vim.hl.hl_op { higroup = 'IncSearch', timeout = 200 } end,
})
