return {
  'folke/which-key.nvim',
  event = 'VeryLazy',
  config = function()
    require('which-key').setup {
      delay = 200,
      icons = { mappings = vim.g.have_nerd_font },
      spec = {
        { '<leader>s', group = '[S]earch', mode = { 'n', 'x' } },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'x' } },
        { '<leader>l', group = '[L]SP' },
        { '<leader>p', group = '[P]lugins' },
        { 'gr', group = 'LSP (built-in)' },
      },
    }
  end,
}
