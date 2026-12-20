-- nvim-lspconfig only provides server configs (lsp/*.lua); everything else is built-in.
-- Overrides: after/lsp/<server>.lua. Keymaps/attach logic: lua/lsp.lua.
return {
  'neovim/nvim-lspconfig',
  deps = {
    'mason-org/mason.nvim',
    'mason-org/mason-lspconfig.nvim',
  },
  event = { 'BufReadPre', 'BufNewFile' },
  cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonLog' },
  config = function()
    require('mason').setup()
    -- Enables every server installed through Mason (including copilot-language-server)
    require('mason-lspconfig').setup { automatic_enable = true }

    -- Servers installed outside Mason
    local external = {
      rust_analyzer = 'rust-analyzer', -- rustup component
      nushell = 'nu', -- `nu --lsp`
    }
    for server, exe in pairs(external) do
      if vim.fn.executable(exe) == 1 then vim.lsp.enable(server) end
    end
  end,
}
