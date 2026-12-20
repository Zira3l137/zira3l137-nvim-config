-- Parser + query installer. Highlighting, folding and selection are built into Neovim.
-- https://github.com/nvim-treesitter/nvim-treesitter (main branch; does not support lazy-loading)
local parsers = {
  'bash',
  'c',
  'html',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'nu',
  'python',
  'query',
  'rust',
  'toml',
  'vim',
  'vimdoc',
}

return {
  'nvim-treesitter/nvim-treesitter',
  version = 'main',
  build = ':TSUpdate',
  config = function()
    local ts = require 'nvim-treesitter'

    -- Install only what is missing (install() is async)
    local installed = {}
    local get_installed = ts.get_installed or require('nvim-treesitter.config').get_installed
    for _, lang in ipairs(get_installed()) do
      installed[lang] = true
    end
    local missing = vim.tbl_filter(function(lang) return not installed[lang] end, parsers)
    if #missing > 0 then ts.install(missing) end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('user-treesitter', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang or not vim.treesitter.language.add(lang) then return end
        pcall(vim.treesitter.start, args.buf, lang)
        if vim.treesitter.query.get(lang, 'indents') then vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
      end,
    })
  end,
}
