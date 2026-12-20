return {
  'folke/todo-comments.nvim',
  deps = { 'nvim-lua/plenary.nvim' },
  event = { 'BufReadPost', 'BufNewFile' },
  config = function() require('todo-comments').setup { signs = false } end,
}
