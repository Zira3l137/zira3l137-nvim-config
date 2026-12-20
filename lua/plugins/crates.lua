-- Cargo.toml helper. The in-process LSP feeds completion (blink.cmp), hover
-- and code actions through the regular LSP keymaps.
return {
  'saecki/crates.nvim',
  version = 'stable',
  ft = 'toml',
  config = function()
    require('crates').setup {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    }
  end,
}
