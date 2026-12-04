-- Compile Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-05
]]

local t2s = request('!.convert.table_to_str')

return
  function(ast)
    return t2s(ast)
  end

--[[
  2026-12-05
]]
