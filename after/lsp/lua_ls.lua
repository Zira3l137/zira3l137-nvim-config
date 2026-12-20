-- Overrides merged on top of nvim-lspconfig's lsp/lua_ls.lua
---@type vim.lsp.Config
return {
  on_init = function(client)
    -- Respect a project's own .luarc.json, except in this config directory
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
    end

    -- Neovim runtime + every vim.pack plugin (they are not all on 'rtp' until lazy-loaded)
    local library = { vim.env.VIMRUNTIME, '${3rd}/luv/library', '${3rd}/busted/library' }
    for _, plugin in ipairs(vim.pack.get()) do
      table.insert(library, plugin.path)
    end

    client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua or {}, {
      runtime = {
        version = 'LuaJIT',
        path = { 'lua/?.lua', 'lua/?/init.lua' },
      },
      workspace = {
        checkThirdParty = false,
        library = library,
      },
    })
  end,
  settings = {
    Lua = {},
  },
}
