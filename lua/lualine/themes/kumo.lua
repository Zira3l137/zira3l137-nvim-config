local p = require 'kumo.palette'

local function mode(accent)
  return {
    a = { fg = p.ink, bg = accent, gui = 'bold' },
    b = { fg = p.ivory, bg = p.pine },
    c = { fg = p.leaf, bg = p.panel },
  }
end

return {
  normal = mode(p.gold),
  insert = mode(p.jade),
  visual = mode(p.rose),
  replace = mode(p.coral),
  command = mode(p.honey),
  terminal = mode(p.moss),
  inactive = {
    a = { fg = p.sage, bg = p.panel },
    b = { fg = p.sage, bg = p.panel },
    c = { fg = p.quiet, bg = p.shadow },
  },
}
