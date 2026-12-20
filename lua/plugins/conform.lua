-- Formatting: https://github.com/stevearc/conform.nvim
return {
  'stevearc/conform.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  cmd = 'ConformInfo',
  keys = {
    {
      '<leader>f',
      function() require('conform').format { async = true, lsp_format = 'fallback' } end,
      mode = { 'n', 'x' },
      desc = '[F]ormat buffer',
    },
  },
  config = function()
    require('conform').setup {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- No format-on-save for languages without a standard style
        local disable_filetypes = { c = true, cpp = true }
        if disable_filetypes[vim.bo[bufnr].filetype] then return nil end
        return { timeout_ms = 500, lsp_format = 'fallback' }
      end,
      formatters = {
        rustfmt_nightly = {
          command = 'rustup',
          args = { 'run', 'nightly', 'rustfmt', '--edition', '2024' },
        },
      },
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'isort', 'pyink' },
        rust = { 'rustfmt_nightly' },
        nu = { 'nufmt' },
      },
    }
    -- `gq` uses conform too
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
}
