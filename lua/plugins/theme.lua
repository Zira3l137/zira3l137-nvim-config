return {
  'Zira3l137/ultraviolet.nvim',
  priority = 1000, -- load before every other eager plugin
  config = function() vim.cmd.colorscheme 'ultraviolet' end,
}
