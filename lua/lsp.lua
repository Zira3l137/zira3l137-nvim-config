-- [[ Built-in LSP, diagnostics and inline completion ]]
-- Server configs: nvim-lspconfig ships the defaults (lsp/*.lua); local overrides
-- live in after/lsp/<server>.lua and are merged automatically by vim.lsp.config().
-- Servers are enabled in lua/plugins/lspconfig.lua.
--
-- Built-in defaults (no mapping needed): grn rename, gra code action, grr references,
-- gri implementation, grt type definition, grx codelens, gO symbols, i_CTRL-S signature.

-- [[ Diagnostics ]]
local sev = vim.diagnostic.severity
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = sev.WARN } },
  signs = {
    text = {
      [sev.ERROR] = '󰅚',
      [sev.WARN] = '󰀪',
      [sev.HINT] = '󰌶',
      [sev.INFO] = '󰋽',
    },
  },
  virtual_text = false,
  virtual_lines = true,
  -- `jump.float` is deprecated since 0.12; open the float from `on_jump` instead.
  jump = {
    on_jump = function(diagnostic, bufnr)
      if not diagnostic then return end
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}

-- [[ Inline (ghost text) completion ]]
-- Replaces windsurf.nvim (Codeium servers were shut down in Nov 2026).
-- Works with any server that supports textDocument/inlineCompletion, e.g. GitHub
-- Copilot: `:MasonInstall copilot-language-server`, then `:LspCopilotSignIn`.
vim.lsp.inline_completion.enable()

vim.keymap.set('i', '<A-l>', function()
  if not vim.lsp.inline_completion.get() then return '<A-l>' end
end, { expr = true, desc = 'Accept inline completion' })
vim.keymap.set('i', '<A-]>', function() vim.lsp.inline_completion.select { count = 1 } end, { desc = 'Next inline completion' })
vim.keymap.set('i', '<A-[>', function() vim.lsp.inline_completion.select { count = -1 } end, { desc = 'Previous inline completion' })

-- [[ Per-buffer setup on attach ]]
local attach_group = vim.api.nvim_create_augroup('user-lsp-attach', { clear = true })
local highlight_group = vim.api.nvim_create_augroup('user-lsp-highlight', { clear = false })

vim.api.nvim_create_autocmd('LspAttach', {
  group = attach_group,
  callback = function(event)
    local buf = event.buf
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))

    local function map(keys, func, desc, mode) vim.keymap.set(mode or 'n', keys, func, { buf = buf, desc = 'LSP: ' .. desc }) end

    map('<leader>lr', vim.lsp.buf.rename, '[R]ename')
    map('<leader>la', vim.lsp.buf.code_action, 'Code [A]ction', { 'n', 'x' })
    map('<leader>lD', vim.lsp.buf.declaration, 'Goto [D]eclaration')

    -- Highlight references of the symbol under the cursor
    if client:supports_method('textDocument/documentHighlight', buf) then
      vim.api.nvim_clear_autocmds { group = highlight_group, buf = buf }
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buf = buf,
        group = highlight_group,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buf = buf,
        group = highlight_group,
        callback = vim.lsp.buf.clear_references,
      })
    end

    if client:supports_method('textDocument/inlayHint', buf) then
      map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }, { bufnr = buf }) end, '[T]oggle Inlay [H]ints')
    end

    -- LSP folding with treesitter fallback (was nvim-origami)
    if client:supports_method('textDocument/foldingRange', buf) then
      local win = vim.api.nvim_get_current_win()
      if vim.api.nvim_win_get_buf(win) == buf then
        vim.wo[win][0].foldexpr = 'v:lua.vim.lsp.foldexpr()'
        vim.wo[win][0].foldtext = 'v:lua.vim.lsp.foldtext()'
      end
    end
  end,
})

vim.api.nvim_create_autocmd('LspDetach', {
  group = attach_group,
  callback = function(event)
    vim.lsp.buf.clear_references()
    vim.api.nvim_clear_autocmds { group = highlight_group, buf = event.buf }
  end,
})
