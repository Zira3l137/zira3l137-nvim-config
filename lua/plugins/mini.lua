-- https://github.com/nvim-mini/mini.nvim
return {
  'nvim-mini/mini.nvim',
  priority = 900, -- icons must exist before UI plugins load
  config = function()
    -- Icons for every plugin (snacks, lualine, render-markdown, ...).
    -- Replaces nvim-web-devicons; the mock keeps plugins that require it working.
    require('mini.icons').setup()
    MiniIcons.mock_nvim_web_devicons()

    -- Better around/inside textobjects: va), yinq, ci'
    require('mini.ai').setup { n_lines = 500 }

    -- Surround: S (add), ds (delete), cs (replace), fs/Fs (find)
    require('mini.surround').setup {
      mappings = {
        add = 'S',
        delete = 'ds',
        find = 'fs',
        find_left = 'Fs',
        replace = 'cs',
      },
    }

    require('mini.move').setup()
    require('mini.splitjoin').setup()
    require('mini.tabline').setup()
  end,
}
