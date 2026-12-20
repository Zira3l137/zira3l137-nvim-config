return {
  'MeanderingProgrammer/render-markdown.nvim',
  ft = 'markdown',
  -- Icons come from mini.icons (set up in lua/plugins/mini.lua)
  config = function() require('render-markdown').setup {} end,
}
