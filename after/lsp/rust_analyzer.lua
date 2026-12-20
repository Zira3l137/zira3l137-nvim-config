-- Overrides merged on top of nvim-lspconfig's lsp/rust_analyzer.lua
---@type vim.lsp.Config
return {
  settings = {
    ['rust-analyzer'] = {
      check = { command = 'clippy' },
    },
  },
}
