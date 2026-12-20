-- Completion: https://github.com/saghen/blink.cmp
return {
  'saghen/blink.cmp',
  version = vim.version.range '1', -- release tags ship the prebuilt Rust fuzzy matcher
  deps = { 'bydlw98/blink-cmp-env' },
  event = { 'InsertEnter', 'CmdlineEnter' },
  config = function()
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    local opts = {
      keymap = {
        preset = 'enter',
        ['<S-Tab>'] = { 'select_prev', 'fallback' },
        ['<Tab>'] = { 'select_next', 'fallback' },
      },
      appearance = { nerd_font_variant = 'mono' },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 500 },
      },
      sources = {
        default = { 'lsp', 'path', 'buffer', 'env' },
        providers = {
          env = {
            name = 'Env',
            module = 'blink-cmp-env',
            opts = {
              show_braces = false,
              show_documentation_window = true,
            },
          },
        },
      },
      cmdline = {
        keymap = { preset = 'inherit' },
        completion = { menu = { auto_show = true } },
      },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
      signature = { enabled = true },
    }
    require('blink.cmp').setup(opts)
  end,
}
