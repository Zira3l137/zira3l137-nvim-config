-- [[ Basic Keymaps ]]
-- See `:help vim.keymap.set()`
-- Plugin and LSP keymaps live next to their config (lua/plugins/*, lua/lsp.lua).
local map = vim.keymap.set

map('n', '<Esc>', '<Cmd>nohlsearch<CR>')
map('i', 'jk', '<Esc>')
map('n', '<C-s>', '<Cmd>write<CR>', { desc = 'Save file' })
map('n', '<C-a>', 'ggVG', { desc = 'Select all lines' })
map('n', '<C-b>', '<C-v>', { desc = 'Block selection' })

-- Diagnostics
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
map(
  'n',
  '<leader>tv',
  function() vim.diagnostic.config { virtual_lines = not vim.diagnostic.config().virtual_lines } end,
  { desc = '[T]oggle diagnostic [V]irtual lines' }
)
map(
  'n',
  'gl',
  function() vim.diagnostic.open_float { focus = false, scope = 'cursor', border = 'rounded', source = true } end,
  { desc = 'Show floating diagnostics' }
)

-- Terminal: leave terminal mode
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Windows
map('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
map('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
map('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
map('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
map('n', '<C-S-h>', '<C-w>H', { desc = 'Move window to the left' })
map('n', '<C-S-l>', '<C-w>L', { desc = 'Move window to the right' })
map('n', '<C-S-j>', '<C-w>J', { desc = 'Move window to the bottom' })
map('n', '<C-S-k>', '<C-w>K', { desc = 'Move window to the top' })
map('n', '<C-q>', '<C-w>q', { desc = 'Close window' })
map('n', '\\', '<Cmd>split<CR>', { desc = 'Split window' })
map('n', '|', '<Cmd>vsplit<CR>', { desc = 'Vertical split window' })

-- Comments (built-in `gc`)
map('n', '<leader>/', 'gcc', { remap = true, desc = 'Comment line' })
map('x', '<leader>/', 'gc', { remap = true, desc = 'Comment selection' })

-- Plugins (built-in vim.pack)
map('n', '<leader>pu', '<Cmd>packupdate<CR>', { desc = '[P]lugins [U]pdate' })
map('n', '<leader>pc', '<Cmd>packdel ++all<CR>', { desc = '[P]lugins [C]lean inactive' })
map('n', '<leader>pm', '<Cmd>Mason<CR>', { desc = '[P]lugins [M]ason' })

-- Folds: `h` at line start closes a fold, `l` on a closed fold opens it (was nvim-origami)
map('n', 'h', function()
  local col = vim.fn.col '.'
  local first = vim.fn.indent '.' + 1
  if col <= first and vim.fn.foldlevel '.' > 0 then return 'zc' end
  return 'h'
end, { expr = true, desc = 'Left / close fold at line start' })
map('n', 'l', function()
  if vim.fn.foldclosed '.' ~= -1 then return 'zo' end
  return 'l'
end, { expr = true, desc = 'Right / open fold' })
