-- Serialize Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-11
]]

local compile = request('!.concepts.codec_graphviz.compile')

return
  function(ast, margin)
    return compile(ast, margin)
  end

--[[
  2026-12-05
]]
