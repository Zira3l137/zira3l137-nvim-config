-- [[ Plugin loading on top of the built-in plugin manager ]]
-- See `:help vim.pack`. vim.pack installs/updates plugins and keeps the lockfile
-- (nvim-pack-lock.json); this module adds lazy-loading triggers so startup stays fast.
--
-- Each file in lua/plugins/ returns one spec or a list of specs:
--   {
--     'owner/repo',                 -- or a full git URL
--     name = 'dir-name',            -- optional, defaults to the repo name
--     version = 'main' | vim.version.range('1'),
--     deps = { 'owner/dep' },       -- loaded before this plugin
--     priority = 1000,              -- load order for eager plugins (higher first)
--     event = 'BufReadPre' | { ... } | 'VeryLazy',
--     ft = 'markdown' | { ... },
--     cmd = 'Mason' | { ... },
--     keys = { { lhs, fn, mode = 'n', desc = '...' } },
--     build = ':TSUpdate' | function(path) end,  -- after install/update
--     config = function() end,
--   }
-- A spec without event/ft/cmd/keys is loaded at startup.

local M = {}

---@type table<string, table>
local specs = {}
---@type string[]
local order = {}
---@type table<string, boolean>
local loaded = {}

local function src_of(id) return id:match '^%a+://' and id or ('https://github.com/' .. id) end

local function name_of(spec)
  if spec.name then return spec.name end
  local name = spec[1]:match '([^/]+)$'
  return (name:gsub('%.git$', ''))
end

local function list(v)
  if v == nil then return {} end
  return type(v) == 'table' and v or { v }
end

local function notify_err(name, err) vim.notify(('[pack] %s: %s'):format(name, err), vim.log.levels.ERROR) end

---@return string name
local function register(spec, is_dep)
  if type(spec) == 'string' then spec = { spec } end
  local name = name_of(spec)
  local existing = specs[name]
  if existing then
    -- A plugin declared as a dependency and also on its own: keep the richer spec.
    if not is_dep and existing._dep_only then
      spec._deps = existing._deps
      specs[name] = spec
    else
      return name
    end
  else
    specs[name] = spec
    table.insert(order, name)
  end
  spec._name = name
  spec._dep_only = is_dep or nil
  spec._deps = spec._deps or {}
  for _, dep in ipairs(list(spec.deps)) do
    table.insert(spec._deps, register(dep, true))
  end
  spec._lazy = spec.event ~= nil or spec.ft ~= nil or spec.cmd ~= nil or spec.keys ~= nil
  return name
end

--- Load a plugin (and its dependencies) once.
function M.load(name)
  if loaded[name] then return end
  local spec = specs[name]
  if not spec then return end
  loaded[name] = true
  for _, dep in ipairs(spec._deps) do
    M.load(dep)
  end
  local ok, err = pcall(vim.cmd.packadd, name)
  if not ok then return notify_err(name, err) end
  if spec.config then
    ok, err = pcall(spec.config)
    if not ok then notify_err(name, err) end
  end
end

-- After lazy-loading for a buffer whose filetype is already set, replay FileType
-- so the new plugins (LSP, linters, ...) see the buffer.
local function replay_filetype(buf)
  if buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype ~= '' then
    vim.api.nvim_exec_autocmds('FileType', { buf = buf, pattern = vim.bo[buf].filetype, modeline = false })
  end
end

-- Events where a buffer may already have its filetype when plugins load
local buffer_events = { BufReadPre = true, BufReadPost = true, BufRead = true, BufNewFile = true, BufEnter = true, BufWinEnter = true }

local function load_all(names)
  for _, name in ipairs(names) do
    M.load(name)
  end
end

local function setup_triggers(group)
  local by_event, by_ft = {}, {}

  for _, name in ipairs(order) do
    local spec = specs[name]
    if spec._lazy and not spec._dep_only then
      for _, ev in ipairs(list(spec.event)) do
        by_event[ev] = by_event[ev] or {}
        table.insert(by_event[ev], name)
      end
      for _, ft in ipairs(list(spec.ft)) do
        by_ft[ft] = by_ft[ft] or {}
        table.insert(by_ft[ft], name)
      end
      for _, key in ipairs(list(spec.keys)) do
        local lhs, rhs = key[1], key[2]
        vim.keymap.set(key.mode or 'n', lhs, function()
          M.load(name)
          rhs()
        end, { desc = key.desc, silent = true })
      end
      for _, cmd in ipairs(list(spec.cmd)) do
        vim.api.nvim_create_user_command(cmd, function(args)
          pcall(vim.api.nvim_del_user_command, cmd)
          M.load(name)
          vim.cmd(('%s%s %s'):format(cmd, args.bang and '!' or '', args.args))
        end, { nargs = '*', bang = true, desc = 'Load ' .. name })
      end
    end
  end

  for ev, names in pairs(by_event) do
    if ev == 'VeryLazy' then
      vim.api.nvim_create_autocmd('UIEnter', {
        group = group,
        once = true,
        callback = function()
          vim.schedule(function() load_all(names) end)
        end,
      })
    else
      vim.api.nvim_create_autocmd(ev, {
        group = group,
        once = true,
        callback = function(args)
          load_all(names)
          if buffer_events[ev] then replay_filetype(args.buf) end
        end,
      })
    end
  end

  for ft, names in pairs(by_ft) do
    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = ft,
      once = true,
      callback = function(args)
        load_all(names)
        replay_filetype(args.buf)
      end,
    })
  end
end

local function setup_build_hooks(group)
  vim.api.nvim_create_autocmd('PackChanged', {
    group = group,
    callback = function(ev)
      local kind, name = ev.data.kind, ev.data.spec.name
      local spec = specs[name]
      if not (spec and spec.build) or (kind ~= 'install' and kind ~= 'update') then return end
      if type(spec.build) == 'function' then
        local ok, err = pcall(spec.build, ev.data.path)
        if not ok then notify_err(name, err) end
      else
        -- Ex command builds need the plugin loaded first
        if not ev.data.active or not loaded[name] then pcall(vim.cmd.packadd, name) end
        local ok, err = pcall(vim.cmd, (spec.build:gsub('^:', '')))
        if not ok then notify_err(name, err) end
      end
    end,
  })
end

function M.setup()
  local group = vim.api.nvim_create_augroup('user-pack', { clear = true })

  -- Collect specs from lua/plugins/*.lua (sorted for a stable order)
  local dir = vim.fn.stdpath 'config' .. '/lua/plugins'
  local files = {}
  for file, kind in vim.fs.dir(dir) do
    if kind == 'file' and file:match '%.lua$' then table.insert(files, file:sub(1, -5)) end
  end
  table.sort(files)
  for _, file in ipairs(files) do
    local ok, mod = pcall(require, 'plugins.' .. file)
    if not ok then
      notify_err('plugins.' .. file, mod)
    elseif type(mod) == 'table' then
      if type(mod[1]) == 'string' then
        register(mod)
      else
        for _, spec in ipairs(mod) do
          register(spec)
        end
      end
    end
  end

  setup_build_hooks(group)

  -- Install missing plugins; do not load anything yet (we load on demand).
  local pack_specs = {}
  for _, name in ipairs(order) do
    local spec = specs[name]
    table.insert(pack_specs, { src = src_of(spec[1]), name = name, version = spec.version })
  end
  vim.pack.add(pack_specs, { load = function() end })

  -- Eager plugins, highest priority first
  local eager = {}
  for i, name in ipairs(order) do
    local spec = specs[name]
    if not spec._lazy and not spec._dep_only then table.insert(eager, { name = name, prio = spec.priority or 50, idx = i }) end
  end
  table.sort(eager, function(a, b)
    if a.prio ~= b.prio then return a.prio > b.prio end
    return a.idx < b.idx
  end)
  for _, item in ipairs(eager) do
    M.load(item.name)
  end

  setup_triggers(group)
end

return M
