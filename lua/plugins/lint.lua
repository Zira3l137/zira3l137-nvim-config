-- Linting: https://github.com/mfussenegger/nvim-lint
return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local lint = require 'lint'
    lint.linters_by_ft = {
      markdown = { 'markdownlint' },
      python = { 'ruff' },
      text = { 'vale' },
    }

    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
      group = vim.api.nvim_create_augroup('user-lint', { clear = true }),
      callback = function(args)
        -- Skip non-modifiable buffers (LSP hover popups, etc.)
        if vim.bo[args.buf].modifiable then lint.try_lint() end
      end,
    })
  end,
}
